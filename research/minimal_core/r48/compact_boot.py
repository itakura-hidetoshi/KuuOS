"""R48: bootstrap from exact derived history, without historical port creation.

All old policy rows are still replayed through real witnesses. Only the
historical coordinator handovers are replaced by a checked reconstruction.
Trusted, unpublished, same-host bootstrap. No authority from archive data.
"""
from pathlib import Path
from multiprocessing import get_context
from multiprocessing.connection import wait
from types import SimpleNamespace
import json,os,sqlite3,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r47'))
from historical_image import derive,Image,TIP
from recovery_service import RecoveryOwner,GroupWorker,live_group,verify_log
from bounded_service import (Channel,ReadPort,GraveArchive,activate,OPS,MAX_MESSAGE,
    parse,fields,string,request_args,read_result,_state,verify_prior)
from coordinator_transfer import CoordinatorFence,Controller,state_image
from witness_handover import WitnessGroup
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS,r22
from read_kernel import ReadKernel
from bound_archive import Held,Missing,need,seal,sha

RECEIPT='research/minimal_core/evidence/r47/independent-ci-47627126476-job-146011019789.json'
PIN='90729b75c7ae8a85ffc9f3665692027c7caabce1'
RESULT='808ad02409889d72f957a2e22c578d3b665b9b3c8ed3224a617c553437f0c123'
MANIFEST='dfd490055261eb0219065adbbe9bb015d6b534f8ba3fd1a7868c092786cdbc6b'

def certified_inputs(repo,directory,auth,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R47_INDEPENDENT_MATCH_SCOPED_ONLY' and ev['independent']['conclusion']=='success'
         and ev['result']['result_sha256']==RESULT and ev['result']['manifest_sha256']==MANIFEST,'prior_identity')
    names=('image.json','restore-report.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'prior_inventory')
    data={}
    for n in names:
        b=(Path(directory)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'prior_member:'+n)
        data[n]=b
    image=Image(auth.archive,domain,profile,data['image.json'],MANIFEST)
    raw=data['continuation.jsonl'];old=json.loads(data['continuation-observation.json'])
    d=derive(domain,profile,raw,old['transcript_tip'])
    need(old['incarnations']==10 and old['state']==d['state'] and old['term_records']==d['term_records']
         and old['policy_history']==d['policy_history'] and raw.startswith(image.session().document('r46/transcript.jsonl')),
         'certified_continuation')
    return data,old,image

def images_for(domain,profile,raw,tip):
    d=derive(domain,profile,raw,tip)
    rows,policy,_=verify_log(raw,domain,profile,tip)
    membership=seal(dict(domain=domain.identity,generation=0,parent=None,old=[],
                         new=['a','b','c'],configuration=sha(policy[0]),retired=[]))
    def image(n):
        group=SimpleNamespace(domain=domain,pending=None,history=policy[:n],
            records=[membership],members={k:None for k in ('a','b','c')},retired=set())
        return state_image(group)
    images=[image(1),image(1)]
    n=1
    for rawrow in rows[1:]:
        e=json.loads(rawrow)
        if e['kind']=='configure':n+=1
        else:images.append(image(n))
    need(len(images)==len(d['term_records']) and
         [sha(x) for x in images]==[x['state'] for x in d['term_records']],'historical_images')
    return d,images

def install_unpublished_history(fence,controller,projection,domain,profile,raw,tip):
    """Owner-only bootstrap substitution, never an exposed read/update API.

    Caller has already verified the current retained transcript and has
    freshly replayed each policy update into all real witnesses. No port
    has been published. Preserve the exact R37 records AND state images.
    Replace the bootstrap token, not the policy or witness membership.
    """
    d,images=images_for(domain,profile,raw,tip)
    records=[seal(x) for x in d['term_records']]
    with fence.use(controller._token) as group:
        need(len(fence.records)==2 and fence.records==records[:2] and
             fence.images==images[:2],'bootstrap_base')
        with group.pin() as rows:
            with projection.tx() as db:
                projection.exact(db,rows)
                need([json.loads(x) for x in rows]==d['policy_history'] and
                     group.membership_tip==d['state']['membership'] and
                     set(group.members)=={'a','b','c'} and not group.retired and group.pending is None,
                     'historical_live_overlap')
                last=d['term_records'][-1]
                # The final historical term image need not equal the
                # current policy: stopped configuration may follow it.
                fence.records=list(records);fence.images=list(images)
                fence.name=last['new'];fence.retired=set(last['retired'])
                fence._token=object()
    return fence.controller()

def bootstrap(repo,archive,auth,paths,projection,fence,raw,tip,mode):
    domain=domain_for(auth.archive);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
    lines,policy,boots=verify_log(raw,domain,profile,tip)
    need(boots>0 and json.loads(lines[-1])['kind']=='boot','boot_event_required')
    expected,images=images_for(domain,profile,raw,tip)
    old=fence.controller();term,state=old.checkpoint()
    controller,port=activate(repo,archive,TIP,auth,paths,projection,old,term,state)
    need(port.transfer_term==verify_prior(repo)['result']['final_coordinator_term'],'R43_base_term')
    for line in (lines[1:] if mode=='full' else lines[1:-1]):
        q=json.loads(line)
        if q['kind']=='configure':
            d=q['data'];controller.submit(controller.prepare(d['contexts'],d['revoked']))
            projection.synchronize(controller.reader)
        elif mode=='full':
            term,state=controller.checkpoint()
            controller=controller.handover('r45:'+sha(line),term,state)
    if mode=='compact':
        parent_raw=b''.join(x+b'\n' for x in lines[:-1])
        bootstrap_controller=controller
        controller=install_unpublished_history(fence,controller,projection,domain,profile,
                                              parent_raw,sha(lines[-2]))
        try:bootstrap_controller.checkpoint()
        except Held as ex:need(str(ex)=='HOLD:inactive_coordinator','bootstrap_token_refusal')
        else:raise RuntimeError('bootstrap_token_retained')
        term,state=controller.checkpoint()
        controller=controller.handover('r45:'+sha(lines[-1]),term,state)
    else:need(mode=='full','bootstrap_mode')
    with controller.reader.pin() as rows:
        need(rows==policy,'replayed_policy_exact')
        with projection.tx() as db:projection.exact(db,rows)
    need(fence.records==[seal(x) for x in expected['term_records']] and
         fence.images==images and _state(controller)==expected['state'],'bootstrap_full_identity')
    return controller,expected

def _serve(inputs,raw,tip,mode,read_pipe,admin_pipe):
    # R46 group boundary; all processes are fresh cooperative fixtures.
    os.setsid()
    try:
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        lines,policy,boots=verify_log(raw,domain,profile,tip)
        with tempfile.TemporaryDirectory(prefix='r48-boot-') as tmp,CoordinatorFence(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(v.read_bytes()) for k,v in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            counts=dict(handovers=0,policy_updates=0,projection_syncs=0)
            handover=Controller.handover;advance=WitnessGroup.advance;sync=Projection.synchronize
            def h(c,*args,**kwargs):
                counts['handovers']+=1;return handover(c,*args,**kwargs)
            def u(g,*args,**kwargs):
                counts['policy_updates']+=1;return advance(g,*args,**kwargs)
            def p(x,*args,**kwargs):
                counts['projection_syncs']+=1;return sync(x,*args,**kwargs)
            Controller.handover=h;WitnessGroup.advance=u;Projection.synchronize=p
            try:controller,expected=bootstrap(repo,archive,auth,paths,projection,fence,raw,tip,mode)
            finally:Controller.handover=handover;WitnessGroup.advance=advance;Projection.synchronize=sync
            kernel=ReadKernel(auth,paths,projection,controller)
            def report():
                with controller.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(controller),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],
                    term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,
                    grave_tip=TIP,profile_sha=profile,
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

class ReplayWorker(GroupWorker):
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
    n=expected['incarnation'];updates=len(expected['policy_history'])-1
    need(ready['counts']==dict(handovers=n+1 if mode=='full' else 2,
         policy_updates=updates,projection_syncs=updates),'actual_boot_counts')
    need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
    w.confirmed=True
    return ready

class CompactOwner(RecoveryOwner):
    def start(self):
        self.stopped()
        _,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1))
        raw,_=self.log.checked()
        self.worker=ReplayWorker(self.inputs,raw,self.log.tip,'compact')
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,'compact')
        if self.last is not None:
            need(ready['term_records'][:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        return self.worker.read,ready
