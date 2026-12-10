"""R49: checked unpublished batch policy bootstrap, no new witness protocol.

Every real R35 witness still executes every successor. Only coordinator
round trips and intermediate projection synchronization are consolidated.
Use the existing R48 compact term reconstruction. An interrupted batch
is not a recoverable R36 single-step pending update; discard the entire
unpublished fixture. Never call this on an active public fence.
"""
from pathlib import Path
from multiprocessing import get_context
from multiprocessing.connection import wait
import json,os,sqlite3,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r48'))
from compact_boot import (images_for,install_unpublished_history,bootstrap,
    CoordinatorFence,Controller,WitnessGroup,Projection,ReadKernel,GroupWorker,
    verify_log,verify_prior,TIP,GraveArchive,AuthenticatedArchive,domain_for,
    provision_research_copy,NEW_LABELS,validate_history,Channel,ReadPort,OPS,
    MAX_MESSAGE,parse,fields,string,request_args,read_result,_state,r22,need,seal,sha,Held)
from monotone_read import Writer,successor
from recovery_service import RecoveryOwner

RECEIPT='research/minimal_core/evidence/r48/r2-independent-ci-47628724504-job-146016052648.json'
PIN='b8070beac54b78fd3541c3114371302e3fc2975c'
RESULT='61e8d2e09886d48eb5d3e19ec29c645d11b3ac493742a2264c2a0e4c6cdcc2af'
PRIOR_TIP='469d102b865936c001a54abcac745d03e969361fac2bfbef06785eaaa96c7b0b'

def certified_inputs(repo,directory,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R48_R2_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and ev['result']['result_sha256']==RESULT and
         ev['result']['r1_failure_preserved'] and ev['result']['final_transcript_tip']==PRIOR_TIP,'prior_identity')
    names=('comparisons.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'prior_inventory')
    data={}
    for n in names:
        b=(Path(directory)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'prior_member:'+n)
        data[n]=b
    raw=data['continuation.jsonl'];old=json.loads(data['continuation-observation.json'])
    need([v['incarnations'] for v in old]==[11,12] and len(raw.splitlines())==17,'prior_observations')
    for v in old:
        lines=raw.splitlines()
        pos=[i for i,row in enumerate(lines) if sha(row)==v['transcript_tip']]
        need(len(pos)==1,'prior_tip_binding')
        prefix=b''.join(x+b'\n' for x in lines[:pos[0]+1])
        d,images=images_for(domain,profile,prefix,v['transcript_tip'])
        need(v['state']==d['state'] and v['term_records']==d['term_records'] and
             v['policy_history']==d['policy_history'] and v['image_sha256']==[sha(x) for x in images],
             'prior_state')
    need(old[-1]['transcript_tip']==PRIOR_TIP,'prior_latest_tip')
    return data,old[-1]

def apply_unpublished_policy_batch(fence,controller,projection,domain,profile,raw,tip,
                                   *,fixture_interrupt_after=None):
    """Apply every validated successor to every fresh existing witness.

    The caller must own a fresh unpublished R43-activated fence. Check
    its exact two-record/image prefix, full retained transcript, genesis
    roster, unanimous genesis and exact genesis projection before writes.
    A pending multirow batch blocks ordinary read or single-step recovery.
    On any exception after staging, the fence remains unusable; the owner
    must discard it. No public RPC or general live batch update is added.
    """
    lines,history,_=verify_log(raw,domain,profile,tip)
    d,images=images_for(domain,profile,raw,tip)
    records=[seal(x) for x in d['term_records']]
    need(fence.records==records[:2] and fence.images==images[:2] and
         fence.name==d['term_records'][1]['new'],'batch_bootstrap_base')
    if fixture_interrupt_after is not None:
        need(type(fixture_interrupt_after) is int and
             1<=fixture_interrupt_after<=3*(len(history)-1),'batch_cut')
    with fence.use(controller._token) as g, g.lock:
        need(g.pending is None and g.history==(domain.genesis(),) and
             set(g.members)=={'a','b','c'} and not g.retired and
             len(g.records)==1 and g.membership_tip==d['state']['membership'],'batch_genesis_group')
        with g.pin() as before:
            with projection.tx() as db:
                projection.exact(db,before)
                need(before==(domain.genesis(),),'batch_genesis_history')
        if len(history)==1:return 0
        g.pending=history
        count=0
        try:
            for name,w in sorted(g.members.items()):
                for old,new in zip(history,history[1:]):
                    q=json.loads(new)
                    need(w.writer.advance(sha(old),q['contexts'],q['revoked'])==sha(new),'batch_witness_append')
                    count+=1
                    if fixture_interrupt_after==count:raise Held('HOLD:injected_batch_interruption')
            with g._pins() as current:
                need(set(current)==set(g.members) and all(h==history for h in current.values()),
                     'batch_final_unanimity')
                g.history=history
            # The private fence is still held. R35's exact-prefix
            # synchronizer acquires the real current unanimous pin.
            # Only one projection transaction commits the complete suffix.
            g.pending=None
            need(projection.synchronize(g.reader)==len(history)-1,'batch_projection_count')
            with g.pin() as rows:
                with projection.tx() as db:projection.exact(db,rows)
                need(rows==history,'batch_final_history')
        except BaseException:
            # Deliberately poison this unpublished group with a pending
            # multirow intent; do NOT roll back any real witness.
            g.pending=history
            raise
        return count

def batch_bootstrap(repo,archive,auth,paths,projection,fence,raw,tip):
    domain=domain_for(auth.archive);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
    lines,policy,boots=verify_log(raw,domain,profile,tip)
    need(boots>0 and json.loads(lines[-1])['kind']=='boot','boot_event_required')
    expected,images=images_for(domain,profile,raw,tip)
    from grave_transfer import activate
    old=fence.controller();term,state=old.checkpoint()
    c,port=activate(repo,archive,TIP,auth,paths,projection,old,term,state)
    need(port.transfer_term==verify_prior(repo)['result']['final_coordinator_term'],'R43_base_term')
    parent_raw=b''.join(x+b'\n' for x in lines[:-1]);parent_tip=sha(lines[-2])
    apply_unpublished_policy_batch(fence,c,projection,domain,profile,parent_raw,parent_tip)
    before=c
    c=install_unpublished_history(fence,c,projection,domain,profile,parent_raw,parent_tip)
    try:before.checkpoint()
    except Held as ex:need(str(ex)=='HOLD:inactive_coordinator','bootstrap_token_refusal')
    else:raise RuntimeError('bootstrap_token_retained')
    term,state=c.checkpoint()
    c=c.handover('r45:'+sha(lines[-1]),term,state)
    with c.reader.pin() as rows:
        need(rows==policy,'replayed_policy_exact')
        with projection.tx() as db:projection.exact(db,rows)
    need(fence.records==[seal(x) for x in expected['term_records']] and fence.images==images and
         _state(c)==expected['state'],'bootstrap_full_identity')
    return c,expected

def _serve(inputs,raw,tip,mode,read_pipe,admin_pipe):
    os.setsid()
    try:
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        _,policy,boots=verify_log(raw,domain,profile,tip)
        with tempfile.TemporaryDirectory(prefix='r49-boot-') as tmp,CoordinatorFence(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(v.read_bytes()) for k,v in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            counts=dict(handovers=0,group_updates=0,witness_updates=0,projection_syncs=0)
            handover=Controller.handover;advance=WitnessGroup.advance;write=Writer.advance;sync=Projection.synchronize
            def h(c,*args,**kwargs):
                counts['handovers']+=1;return handover(c,*args,**kwargs)
            def u(g,*args,**kwargs):
                counts['group_updates']+=1;return advance(g,*args,**kwargs)
            def w(c,*args,**kwargs):
                counts['witness_updates']+=1;return write(c,*args,**kwargs)
            def p(x,*args,**kwargs):
                counts['projection_syncs']+=1;return sync(x,*args,**kwargs)
            Controller.handover=h;WitnessGroup.advance=u;Writer.advance=w;Projection.synchronize=p
            try:
                if mode=='batch':c,expected=batch_bootstrap(repo,archive,auth,paths,projection,fence,raw,tip)
                else:
                    need(mode=='sequential','boot_mode')
                    c,expected=bootstrap(repo,archive,auth,paths,projection,fence,raw,tip,'compact')
            finally:
                Controller.handover=handover;WitnessGroup.advance=advance;Writer.advance=write;Projection.synchronize=sync
            kernel=ReadKernel(auth,paths,projection,c)
            def report():
                with c.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(c),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,
                    grave_tip=TIP,profile_sha=profile,terminal_bytes_unchanged=originals=={k:sha(v.read_bytes()) for k,v in paths.items()},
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
                            args=request_args(op,x['args']);result=read_result(op,args,getattr(kernel,op)(*args))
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

class BatchWorker(GroupWorker):
    def __init__(self,inputs,raw,tip,mode):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=_serve,args=(inputs,raw,tip,mode,rs,as_))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

def confirm(w,domain,profile,raw,tip,mode):
    ready=w.observe_ready();expected,images=images_for(domain,profile,raw,tip)
    need(ready['state']==expected['state'] and ready['term_records']==expected['term_records'] and
         ready['policy_history']==expected['policy_history'] and ready['image_sha256']==[sha(x) for x in images] and
         ready['incarnations']==expected['incarnation'] and ready['transcript_tip']==tip and
         ready['grave_tip']==TIP and ready['profile_sha']==profile and
         ready['execution_permission'] is False and ready['terminal_bytes_unchanged'],'current_boot_observation')
    n=len(expected['policy_history'])-1
    need(ready['counts']==dict(handovers=2,group_updates=n if mode=='sequential' else 0,
          witness_updates=3*n,projection_syncs=n if mode=='sequential' else int(n>0)),'actual_boot_counts')
    need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
    w.confirmed=True
    return ready

class BatchOwner(RecoveryOwner):
    def start(self):
        self.stopped()
        _,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1))
        raw,_=self.log.checked()
        self.worker=BatchWorker(self.inputs,raw,self.log.tip,'batch')
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,'batch')
        if self.last is not None:
            need(ready['term_records'][:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        return self.worker.read,ready
