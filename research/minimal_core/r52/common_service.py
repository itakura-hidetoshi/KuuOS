"""R52 common stopped-service kernel with explicit trusted boot selection.

R49/R50/R51 boot algorithms, R41 reads, R44 wire codec, R46 death and
stop semantics are reused unchanged. No route-selection monkeypatch,
new persistent authority or live policy update. Selection is private
host configuration, not a wire operation.
"""
from pathlib import Path
from contextlib import contextmanager
from multiprocessing import get_context
from multiprocessing.connection import wait
import json,os,sqlite3,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r51'))
import direct_boot as direct
import seeded_boot as seed
import batch_boot as batch
from direct_boot import UnpublishedFence,images_for,verify_log,TIP,need,seal,sha,Held
from monotone_read import Projection,Writer,domain_for
from witness_handover import WitnessGroup
from coordinator_transfer import CoordinatorFence,Controller
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS,r22
from grave_transfer import GraveArchive
from read_kernel import ReadKernel
from bounded_service import Channel,ReadPort,OPS,MAX_MESSAGE,parse,fields,string,request_args,read_result,_state
from recovery_service import GroupWorker,RecoveryOwner

RECEIPT='research/minimal_core/evidence/r51/independent-ci-47634271284-job-146033654525.json'
PIN='d74ec642d0f2319a3d7fadf9c0de5e7797728064'
RESULT='e5cbc1e7af7c90913b8b85d5166d8990c869bd4296441287706426286e751d9c'
PRIOR_TIP='b0d72f3e19c10081fa045324af0662e821fdcd416bb4093b8411494566f73cde'
MODES=('sequential','batch','seed','direct')

def expected_counts(mode,n):
    need(type(mode) is str and mode in MODES,'boot_mode')
    return dict(handovers=1 if mode=='direct' else 2,
        group_updates=n if mode=='sequential' else 0,
        witness_updates=3*n if mode in ('sequential','batch') else 0,
        projection_syncs=n if mode=='sequential' else int(n>0))

def verify_report(ready,domain,profile,raw,tip,mode,previous=None):
    # One exact comparison contract for the four stopped boot routes.
    # Derivation is not authority; actual witness/projection pins occur
    # separately inside each existing bootstrap and report.
    d,images=images_for(domain,profile,raw,tip)
    expected=dict(state=d['state'],policy_history=d['policy_history'],
        term_records=d['term_records'],image_sha256=[sha(x) for x in images],
        incarnations=d['incarnation'],transcript_tip=tip,grave_tip=TIP,
        profile_sha=profile,terminal_bytes_unchanged=True,execution_permission=False,
        counts=expected_counts(mode,len(d['policy_history'])-1))
    need(type(ready) is dict and seal(ready)==seal(expected),'current_boot_observation')
    if previous is not None:
        need(ready['term_records'][:len(previous['term_records'])]==previous['term_records'] and
             ready['state']['term']!=previous['state']['term'],'term_continuity')
    return ready

def certified_inputs(repo,directory,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R51_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and ev['result']['result_sha256']==RESULT and
         ev['result']['final_transcript_tip']==PRIOR_TIP,'prior_identity')
    names=('comparisons.json','interruption-cuts.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'prior_inventory')
    data={}
    for n in names:
        b=(Path(directory)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'prior_member:'+n)
        data[n]=b
    raw=data['continuation.jsonl'];obs=json.loads(data['continuation-observation.json']);lines=raw.splitlines()
    need(len(lines)==25 and [v['incarnations'] for v in obs]==[17,18],'prior_observations')
    for v in obs:
        i=[i for i,row in enumerate(lines) if sha(row)==v['transcript_tip']]
        need(len(i)==1,'prior_tip_binding')
        verify_report(v,domain,profile,b''.join(row+b'\n' for row in lines[:i[0]+1]),v['transcript_tip'],'direct')
    need(obs[-1]['transcript_tip']==PRIOR_TIP,'prior_terminal')
    return data,obs[-1]

@contextmanager
def measure_boot():
    # Instrumentation only, never used to choose or replace boot logic.
    counts=dict(handovers=0,group_updates=0,witness_updates=0,projection_syncs=0)
    entries=[(Controller,'handover','handovers'),(WitnessGroup,'advance','group_updates'),
             (Writer,'advance','witness_updates'),(Projection,'synchronize','projection_syncs')]
    saved=[(cls,name,getattr(cls,name)) for cls,name,_ in entries]
    def wrap(fn,key):
        def measured(obj,*args,**kwargs):
            counts[key]+=1;return fn(obj,*args,**kwargs)
        return measured
    try:
        for (cls,name,key),(_,_,fn) in zip(entries,saved):setattr(cls,name,wrap(fn,key))
        yield counts
    finally:
        for cls,name,fn in saved:setattr(cls,name,fn)

def boot(mode,repo,archive,auth,paths,projection,fence,raw,tip):
    args=(repo,archive,auth,paths,projection,fence,raw,tip)
    if mode=='sequential':return batch.bootstrap(*args,'compact')
    if mode=='batch':return batch.batch_bootstrap(*args)
    if mode=='seed':return seed.seed_bootstrap(*args)
    need(mode=='direct','boot_mode')
    return direct.direct_bootstrap(*args)

def respond(raw,read_channel,kernel,report):
    """Preserve R49 stopped-wire operation and error order."""
    stop=False
    try:
        x=parse(raw);fields(x,('op','args'));op=string(x['op'])
        if read_channel:
            need(op in OPS,'read_operation_not_allowed')
            args=request_args(op,x['args']);result=read_result(op,args,getattr(kernel,op)(*args))
        else:
            need(op in ('status','stop') and x['args']==[],'stopped_policy_only')
            result=report();stop=op=='stop'
        reply=seal(dict(ok=result));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
        reply=seal(dict(error=[type(ex).__name__,str(ex)]))
    return reply,stop

def serve(inputs,raw,tip,mode,read_pipe,admin_pipe):
    os.setsid()
    try:
        need(type(mode) is str and mode in MODES,'boot_mode')
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        _,policy,boots=verify_log(raw,domain,profile,tip)
        factory=UnpublishedFence if mode=='direct' else CoordinatorFence
        with tempfile.TemporaryDirectory(prefix='r52-boot-') as tmp,factory(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(p.read_bytes()) for k,p in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            with measure_boot() as counts:
                c,_=boot(mode,repo,archive,auth,paths,projection,fence,raw,tip)
            kernel=ReadKernel(auth,paths,projection,c)
            def report():
                with c.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(c),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,grave_tip=TIP,
                    profile_sha=profile,terminal_bytes_unchanged=originals=={k:sha(p.read_bytes()) for k,p in paths.items()},
                    execution_permission=False)
            first=verify_report(report(),domain,profile,raw,tip,mode)
            admin_pipe.send_bytes(seal(dict(ok=first)))
            running=True
            while running:
                for pipe in wait((read_pipe,admin_pipe)):
                    try:msg=pipe.recv_bytes(MAX_MESSAGE)
                    except (EOFError,OSError):return
                    reply,stop=respond(msg,pipe is read_pipe,kernel,report)
                    pipe.send_bytes(reply)
                    if stop:running=False;break
    finally:read_pipe.close();admin_pipe.close()

class CommonWorker(GroupWorker):
    def __init__(self,inputs,raw,tip,mode):
        need(type(mode) is str and mode in MODES,'boot_mode')
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,raw,tip,mode,rs,as_))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

def confirm(w,domain,profile,raw,tip,mode,previous=None):
    ready=verify_report(w.observe_ready(),domain,profile,raw,tip,mode,previous)
    need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
    w.confirmed=True
    return ready

class CommonOwner(RecoveryOwner):
    """R46 stop and observed-death behavior is inherited, not duplicated."""
    def __init__(self,inputs,log,mode='direct'):
        need(type(mode) is str and mode in MODES,'boot_mode')
        super().__init__(inputs,log);self._mode=mode
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        self.worker=CommonWorker(self.inputs,raw,self.log.tip,self._mode)
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
