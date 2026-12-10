"""R45 controlled stop/restart with a retained external transcript tip.

No live reconfiguration while a worker is running. The trusted host retains
the exact current transcript tip separately from the durable file. Each
boot replays the existing R35 policy and R37 handovers, before exposing
the R44 read port. This is not recovery after loss of the trusted host.
"""
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
import json,os,sqlite3,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r44'))
from bounded_service import (ReadPort,Channel,GraveArchive,activate,TIP,OPS,
    MAX_MESSAGE,parse,fields,string,request_args,read_result,_state,verify_prior)
from coordinator_transfer import CoordinatorFence
from monotone_read import Projection,domain_for,validate_history,successor,decode as epoch_decode
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
from bound_archive import Held,Missing,need,seal,sha

def root(domain,profile):
    return seal(dict(version='r45_stopped_transcript_v1',domain=domain.identity,
                     grave=TIP,profile=profile))

def verify_log(raw,domain,profile,expected_tip):
    if expected_tip is None:raise Missing('NO_DATA:retained_restart_tip')
    need(type(raw) is bytes and raw.endswith(b'\n'),'restart_log_encoding')
    lines=tuple(raw.splitlines())
    need(raw==b'\n'.join(lines)+b'\n','restart_log_encoding')
    need(bool(lines) and lines[0]==root(domain,profile),'restart_domain')
    if sha(lines[-1])!=expected_tip:raise Held('HOLD:restart_tip_mismatch')
    policy=(domain.genesis(),);boots=0
    for i,line in enumerate(lines[1:],1):
        q=json.loads(line)
        need(type(q) is dict and set(q)=={'seq','parent','kind','data'} and seal(q)==line
             and type(q['seq']) is int and q['seq']==i and q['parent']==sha(lines[i-1]),'restart_chain')
        if q['kind']=='configure':
            d=q['data'];fields(d,('contexts','revoked'))
            policy+=(successor(domain,policy[-1],d['contexts'],d['revoked']),)
        elif q['kind']=='boot':
            boots+=1;need(q['data']=={'incarnation':boots},'restart_incarnation')
        else:raise ValueError('restart_operation')
    return lines,policy,boots

class Transcript:
    """The retained tip is in the trusted host, not reconstructed from disk."""
    def __init__(self,path,domain,profile):
        self.path=Path(path);self.domain=domain;self.profile=profile
        first=root(domain,profile)
        with self.path.open('xb') as f:
            f.write(first+b'\n');f.flush();os.fsync(f.fileno())
        self.tip=sha(first)
    def checked(self):
        if not self.path.is_file():raise Missing('NO_DATA:restart_log')
        raw=self.path.read_bytes()
        return raw,verify_log(raw,self.domain,self.profile,self.tip)
    def append(self,kind,data):
        raw,(lines,_,_)=self.checked()
        line=seal(dict(seq=len(lines),parent=self.tip,kind=kind,data=data))
        candidate=raw+line+b'\n';tip=sha(line)
        verify_log(candidate,self.domain,self.profile,tip)
        # Only the trusted single host writes this file. A failed/partial
        # append is HOLD; no automatic repair or rollback from disk.
        with self.path.open('ab') as f:
            f.write(line+b'\n');f.flush();os.fsync(f.fileno())
        self.tip=tip
        need(self.checked()[0]==candidate,'restart_append_exact')
        return tip

def _worker(repo,r21,r23,r42,raw,expected_tip,read_pipe,admin_pipe):
    try:
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP)
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        lines,policy,boots=verify_log(raw,domain,profile['sha256'],expected_tip)
        need(boots>0 and json.loads(lines[-1])['kind']=='boot','boot_event_required')
        with tempfile.TemporaryDirectory(prefix='r45-replay-') as tmp,CoordinatorFence(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(p.read_bytes()) for k,p in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            old=fence.controller();term,state=old.checkpoint()
            controller,port=activate(repo,archive,TIP,auth,paths,projection,old,term,state)
            need(port.transfer_term==verify_prior(repo)['result']['final_coordinator_term'],'R43_base_term')
            for line in lines[1:]:
                q=json.loads(line)
                if q['kind']=='configure':
                    d=q['data'];controller.submit(controller.prepare(d['contexts'],d['revoked']))
                    projection.synchronize(controller.reader)
                else:
                    term,state=controller.checkpoint()
                    controller=controller.handover('r45:'+sha(line),term,state)
            from read_kernel import ReadKernel
            kernel=ReadKernel(auth,paths,projection,controller)
            def report():
                with controller.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(controller),transcript_tip=expected_tip,
                    incarnations=boots,policy_history=[json.loads(x) for x in policy],
                    term_records=[json.loads(x) for x in fence.records],
                    grave_tip=TIP,profile_sha=profile['sha256'],
                    terminal_bytes_unchanged=originals=={k:sha(v.read_bytes()) for k,v in paths.items()},
                    execution_permission=False)
            admin_pipe.send_bytes(seal(dict(ok=report())))
            running=True
            while running:
                for pipe in wait((read_pipe,admin_pipe)):
                    try:msg=pipe.recv_bytes(MAX_MESSAGE)
                    except (EOFError,OSError):return
                    try:
                        x=parse(msg);fields(x,('op','args'));op=string(x['op'])
                        if pipe is read_pipe:
                            need(op in OPS,'read_operation_not_allowed')
                            args=request_args(op,x['args'])
                            result=read_result(op,args,getattr(kernel,op)(*args))
                        else:
                            need(op in ('status','stop') and x['args']==[],'stopped_policy_only')
                            result=report()
                            if op=='stop':running=False
                        reply=seal(dict(ok=result));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
                        reply=seal(dict(error=[type(ex).__name__,str(ex)]))
                    pipe.send_bytes(reply)
                    if not running:break
    finally:read_pipe.close();admin_pipe.close()

class Worker:
    """No automatic replacement. The caller must hold the current transcript."""
    def __init__(self,inputs,raw,tip):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=_worker,args=(*inputs,raw,tip,rs,as_))
        self.process.start();rs.close();as_.close()
        self.ready=None
    def observe_ready(self):
        self.ready=self.admin._receive()
        return self.ready
    def disconnect(self):
        self.read._channel.close();self.admin.close()
    def stop(self):
        result=self.admin.request('stop',[])
        self.process.join(15)
        need(not self.process.is_alive() and self.process.exitcode==0,'worker_stop_unconfirmed')
        self.disconnect();return result

class Owner:
    """Single-threaded trusted host. No operation returned to the consumer.

    A failed startup observation retains the selected worker handle and
    blocks new starts. Recovery of ambiguous worker death is not supplied.
    """
    def __init__(self,inputs,log):
        self.inputs=inputs;self.log=log;self.worker=None;self.last=None
    def stopped(self):
        need(self.worker is None,'worker_still_selected')
    def configure(self,contexts,revoked):
        self.stopped()
        return self.log.append('configure',dict(contexts=contexts,revoked=revoked))
    def start(self):
        self.stopped()
        _,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1))
        raw,(_,policy,boots)=self.log.checked()
        self.worker=Worker(self.inputs,raw,self.log.tip)
        ready=self.worker.observe_ready()
        q=validate_history(self.log.domain,policy)
        need(ready['state']['contexts']==q['contexts'] and ready['state']['revoked']==q['revoked'],'restart_policy_state')
        need(ready['transcript_tip']==self.log.tip and ready['incarnations']==boots and
             ready['policy_history']==[json.loads(x) for x in policy] and
             ready['state']['checkpoint']==sha(policy[-1]) and
             ready['grave_tip']==TIP and ready['profile_sha']==self.log.profile and
             ready['execution_permission'] is False and ready['terminal_bytes_unchanged'],'restart_observation')
        records=ready['term_records']
        need(len(records)==boots+2 and all(
             r['parent']==sha(seal(records[i-1])) and r['generation']==i for i,r in enumerate(records) if i),
             'term_lineage')
        events=[line for line in raw.splitlines()[1:] if json.loads(line)['kind']=='boot']
        need([r['new'] for r in records[2:]]==['r45:'+sha(e) for e in events],'term_boot_binding')
        need(ready['state']['term']==sha(seal(records[-1])),'term_tip')
        if self.last is not None:
            need(records[:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        return self.worker.read,ready
    def stop(self):
        need(self.worker is not None,'worker_not_selected')
        r=self.worker.stop()
        need(r==self.worker.ready,'unexpected_stopped_state')
        self.last=r;self.worker=None;return r
