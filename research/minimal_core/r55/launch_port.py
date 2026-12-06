"""R55: bounded process request port for R54's stopped launch boundary.

Reuse R44 byte Channel and parser, R37 capability transfer, R54 launch,
and R52 common worker. No new credential manager. The host/worker owner
is trusted; the protocol alone is not an OS privilege boundary.
"""
from pathlib import Path
from multiprocessing import get_context
from multiprocessing.connection import wait
import json,sqlite3,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r54'))
import launch_admission as admission
from launch_selector import certified_inputs,identities,MODES,TIP,GraveArchive,r22,need,seal,sha,common
from terminal_read import AuthenticatedArchive
from monotone_read import domain_for
from coordinator_transfer import CoordinatorFence
from bounded_service import Channel,MAX_MESSAGE,parse,fields,string
from bound_archive import Held

RECEIPT='research/minimal_core/evidence/r54/independent-ci-47644723543-job-146066898071.json'
PIN='0c5dcc7000bd64cc9f673d81b492546d124eaffc'
RESULT='ff05bfdc83d54e7a6be6909c96ce7b5d41fb647b77a5b30485828d85b03673a5'
TERM='b757208b675dc8181319f5574a969551b5329da2e52a47d7dbbbce61d0fdb7a8'
NAMES=('transfer.json','comparisons.json','boundary.json')

def prior(repo,r54):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R54_INDEPENDENT_MATCH_SCOPED_ONLY' and ev['independent']['conclusion']=='success' and
         ev['result']['result_sha256']==RESULT and ev['result']['transfer_tip']==TERM and
         ev['result']['old_coordinator_credential_revoked'] and ev['result']['raw_owner_outside_gate_obstruction'] and
         not ev['result']['global_old_route_revocation'],'R54_prior_scope')
    need({p.name for p in Path(r54).iterdir()}==set(NAMES),'R54_inventory')
    d={}
    for n in NAMES:
        b=(Path(r54)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'R54_member:'+n)
        d[n]=json.loads(b)
    t=d['transfer.json'];b=d['boundary.json']
    need(len(t)==2 and sha(seal(t[0]))==t[1]['parent']==b['prior_term'] and
         sha(seal(t[1]))==b['transfer_tip']==TERM and t[0]['state']==t[1]['state']==b['state_sha256'] and
         b['grave_tip']==admission.TIP and b['raw_owner_obstruction']==d['comparisons.json'][-1],
         'R54_term_chain')
    return d

def setup(repo,r21,r23,r42,r52,r53,r54):
    d=prior(repo,r54)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last,_=certified_inputs(repo,r52,domain,profile)
    lines=data['continuation.jsonl'].splitlines()
    transcripts={1:(b'\n'.join(lines[:2])+b'\n',sha(lines[1])),20:(data['continuation.jsonl'],last['transcript_tip'])}
    old,new,source,comparison,_=admission.verify_archive(repo,r53,admission.TIP)
    need(comparison['baseline']==d['comparisons.json'],'R54_R53_comparison')
    return d,a,domain,profile,probe,transcripts,old,new,source

def serve(inputs,client,admin):
    try:
        repo,r21,r23,r42,r52,r53,r54=inputs
        d,a,domain,profile,probe,transcripts,old,new,source=setup(*inputs)
        methods=[(common.batch.BatchWorker,'__init__'),(common.seed.SeedWorker,'__init__'),
                 (common.direct.DirectWorker,'__init__')]
        saved=[getattr(cls,n) for cls,n in methods];old_calls=[]
        def forbidden(*args,**kwargs):
            old_calls.append('old_entry');raise RuntimeError('old_entry')
        try:
            for cls,n in methods:setattr(cls,n,forbidden)
            with CoordinatorFence(domain,name='r54-legacy-launch-owner') as fence:
                former=fence.controller();term,image=former.checkpoint()
                current=admission.activate(repo,r53,admission.TIP,domain,former,term,image)
                tip,state=current.checkpoint()
                need(tip==TERM and state==image and [json.loads(x) for x in fence.records]==d['transfer.json'],'R54_actual_transfer')
                try:former.checkpoint()
                except Held as ex:need('inactive_coordinator' in str(ex),'old_credential_refusal')
                else:raise RuntimeError('old_credential_still_active')
                del former
                count=0;denied=0
                def status():
                    need(current.checkpoint()==(tip,image),'retained_checkpoint')
                    return dict(term=tip,grave_tip=admission.TIP,profile=new['sha256'],
                        modes=list(MODES),completed=count,denied=denied,old_entry_calls=len(old_calls),
                        old_credential_revoked=True,execution_permission=False,authority_granted=False)
                admin.send_bytes(seal(dict(ok=status())))
                running=True
                while running:
                    for pipe in wait((client,admin)):
                        try:raw=pipe.recv_bytes(MAX_MESSAGE)
                        except (EOFError,OSError):return
                        try:
                            q=parse(raw);fields(q,('op','args'));op=string(q['op']);args=q['args']
                            if pipe is client:
                                need(op in ('status','launch'),'launch_operation_not_allowed')
                                if op=='status':
                                    need(args==[],'wire_arity');v=status()
                                else:
                                    fields(args,('term','profile','mode','incarnation'))
                                    need(type(args['term']) is str and args['term']==tip,'launch_term_mismatch')
                                    need(type(args['profile']) is str and args['profile']==new['sha256'],'launch_profile_retired_or_unknown')
                                    mode=string(args['mode']);inc=args['incarnation']
                                    need(mode in MODES and type(inc) is int and inc in transcripts,'launch_scope')
                                    v=admission.launch(repo,r53,admission.TIP,current,tip,new,mode,inc,
                                        (repo,r21,r23,r42),a,domain,profile,transcripts,probe)
                                    count+=1
                            else:
                                need(op in ('status','stop'),'admin_operation_not_allowed')
                                need(args==[],'admin_arity');v=status()
                                if op=='stop':running=False
                            reply=seal(dict(ok=v));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
                            if pipe is client:denied+=1
                            reply=seal(dict(error=[type(ex).__name__,str(ex)]))
                        pipe.send_bytes(reply)
                        if not running:break
                need(identities(repo)[2]==source and not old_calls,'source_and_retired_entry')
        finally:
            for (cls,n),v in zip(methods,saved):setattr(cls,n,v)
    finally:client.close();admin.close()

class LaunchService:
    """Trusted fixture host owns the worker and separate management channel."""
    def __init__(self,inputs):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.client=r;self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,rs,as_))
        self.process.start();rs.close();as_.close()
        try:self.ready=self.admin._receive()
        except BaseException:self.close();raise
    def stop(self):
        result=self.admin.request('stop',[])
        self.process.join(15)
        need(not self.process.is_alive() and self.process.exitcode==0,'service_stop')
        return result
    def close(self):
        try:
            if self.process.is_alive():
                try:self.stop()
                except (ValueError,OSError):
                    self.process.terminate();self.process.join(10)
        finally:self.client.close();self.admin.close()
    def __enter__(self):return self
    def __exit__(self,*args):self.close()
