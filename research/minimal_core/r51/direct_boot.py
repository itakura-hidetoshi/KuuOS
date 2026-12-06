"""R51 direct unpublished boot from validated R50 read-only witnesses.

Historical genesis and R43 records are reconstructed, not new live
observations. No genesis process or historical activation is executed.
Only the current R37 handover creates an exposed coordinator term.
The retained host still owns the exact trusted transcript and privilege.
"""
from pathlib import Path
from threading import RLock
from multiprocessing import get_context
import json,os,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r50'))
import seeded_boot as old
from seeded_boot import (SeedWitness,receipt,images_for,verify_log,verify_prior,
    TIP,domain_for,GroupWorker,RecoveryOwner,ReadPort,Channel,r22,need,seal,sha,Held)
from coordinator_transfer import CoordinatorFence,state_image
from witness_handover import WitnessGroup
from monotone_read import ReadBoundary
from terminal_read import TerminalReadBoundary
from grave_transfer import GraveArchive

RECEIPT='research/minimal_core/evidence/r50/independent-ci-47632778057-job-146028898470.json'
PIN='f3e2927611356d1e2ecfba5ba940bf46a2f07e00'
RESULT='5f4fe771e711d457b1f696c15e901ea9e225824bb280bf5b13e0630d816f843e'
PRIOR_TIP='3fbe2b72c197f89ef1fba629927534e27857089f1c4feaaca853b31121085ab0'

def certified_inputs(repo,directory,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R50_INDEPENDENT_MATCH_SCOPED_ONLY' and ev['independent']['conclusion']=='success'
         and ev['result']['result_sha256']==RESULT and ev['result']['final_transcript_tip']==PRIOR_TIP,
         'prior_identity')
    names=('comparisons.json','interruption-cuts.json','seed-receipts.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'prior_inventory')
    data={}
    for n in names:
        raw=(Path(directory)/n).read_bytes()
        need(sha(raw)==ev['independent']['artifact']['members']['normal-replay/'+n],'prior_member:'+n)
        data[n]=raw
    raw=data['continuation.jsonl'];obs=json.loads(data['continuation-observation.json']);lines=raw.splitlines()
    need(len(lines)==22 and [v['incarnations'] for v in obs]==[15,16],'prior_observations')
    for v in obs:
        i=[i for i,row in enumerate(lines) if sha(row)==v['transcript_tip']]
        need(len(i)==1,'prior_tip_binding')
        d,images=images_for(domain,profile,b''.join(row+b'\n' for row in lines[:i[0]+1]),v['transcript_tip'])
        need(v['state']==d['state'] and v['policy_history']==d['policy_history'] and
             v['term_records']==d['term_records'] and v['image_sha256']==[sha(x) for x in images],'prior_state')
    need(obs[-1]['transcript_tip']==PRIOR_TIP,'prior_terminal')
    return data,obs[-1]

class UnpublishedFence(CoordinatorFence):
    """An empty, closed construction shell; no genesis process or token.

    Inherited fence/use/close and Controller.handover are unchanged.
    Only the trusted bootstrap can populate this shell once.
    """
    def __init__(self,domain):
        self.domain=domain;self.lock=RLock();self.busy=False;self.closed=True
        self._group=None;self._token=None;self._attempted=False
        self.name=None;self.retired=set();self.records=[];self.images=[]
        self._created=[]

def direct_bootstrap(repo,archive,auth,paths,projection,fence,raw,tip,
                     *,fixture_interrupt_after=None,fixture_interrupt_current=False):
    need(type(fence) is UnpublishedFence and fence.closed and not fence._attempted and
         fence._group is None and fence._token is None,'direct_unpublished_only')
    domain=domain_for(auth.archive)
    need(domain==fence.domain and projection.domain==domain,'direct_domain')
    need(type(archive) is GraveArchive,'grave_archive_type')
    profile,_=archive.verify(repo,TIP);profile=profile['sha256']
    lines,policy,boots=verify_log(raw,domain,profile,tip)
    need(boots>0 and json.loads(lines[-1])['kind']=='boot','boot_event_required')
    expected,images=images_for(domain,profile,raw,tip)
    parent_raw=b''.join(x+b'\n' for x in lines[:-1]);parent_tip=sha(lines[-2])
    historical,prior_images=images_for(domain,profile,parent_raw,parent_tip)
    rows,ready=receipt(domain,profile,parent_raw,parent_tip)
    need(rows==policy and historical['policy_history']==expected['policy_history'],'direct_policy')
    records=[seal(x) for x in historical['term_records']]
    need(len(records)>=2 and sha(records[1])==verify_prior(repo)['result']['final_coordinator_term'],
         'certified_R43_base')
    need(fixture_interrupt_after is None or
         (type(fixture_interrupt_after) is int and 1<=fixture_interrupt_after<=3),'direct_cut')
    membership=seal(dict(domain=domain.identity,generation=0,parent=None,old=[],
                         new=['a','b','c'],configuration=sha(domain.genesis()),retired=[]))
    need(sha(membership)==expected['state']['membership'],'fixed_genesis_roster')
    # Existing path and projection validation. No read is performed.
    ReadBoundary(auth,paths,projection,None)
    TerminalReadBoundary(auth,paths,lambda _:None)
    with projection.tx() as db:projection.exact(db,(domain.genesis(),))
    candidates={}
    fence._attempted=True
    try:
        # Instantiate the already existing R36 group representation
        # with only independently verified current child endpoints.
        for k in ('a','b','c'):
            w=SeedWitness(domain,profile,parent_raw,parent_tip)
            candidates[k]=w;fence._created.append(w)
            need(w.ready==ready,'direct_child_receipt')
            if fixture_interrupt_after==len(candidates):raise Held('HOLD:injected_direct_interruption')
        need(len({w.process.pid for w in candidates.values()})==3 and
             all(w.process.is_alive() for w in candidates.values()),'direct_child_identity')
        g=WitnessGroup.__new__(WitnessGroup)
        g.domain=domain;g.lock=RLock();g.members=dict(candidates);g.retired=set()
        g.history=rows;g.pending=None;g.records=[membership]
        # This is the first actual current pin, not a historical event.
        with g.pin() as h:need(h==rows,'direct_unanimity')
        if len(rows)>1:need(projection.synchronize(g.reader)==len(rows)-1,'direct_projection')
        with g.pin() as h:
            with projection.tx() as db:
                projection.exact(db,h)
                need(h==rows and g.membership_tip==historical['state']['membership'],'direct_overlap')
                need(sha(state_image(g))==sha(images[-1]),'direct_current_image')
                last=historical['term_records'][-1]
                # Only now allocate a private bootstrap token.
                fence._group=g;fence.records=list(records);fence.images=list(prior_images)
                fence.name=last['new'];fence.retired=set(last['retired'])
                fence._token=object();fence.closed=False
        c=fence.controller();te,st=c.checkpoint()
        before=c
        c=c.handover('r45:'+sha(lines[-1]),te,st,fixture_interrupt=fixture_interrupt_current)
        try:before.checkpoint()
        except Held as ex:need(str(ex)=='HOLD:inactive_coordinator','direct_bootstrap_token_refusal')
        else:raise RuntimeError('direct_bootstrap_token_retained')
        with c.reader.pin() as h:
            with projection.tx() as db:projection.exact(db,h)
            need(h==policy,'direct_policy_exact')
        need(fence.records==[seal(x) for x in expected['term_records']] and fence.images==images and
             old.prior._state(c)==expected['state'],'direct_full_identity')
        return c,expected
    except BaseException:
        try:fence.close()
        finally:
            for w in candidates.values():
                if w.process.is_alive():w.close()
                else:w.process.join(5)
        raise

def _serve(inputs,raw,tip,read_pipe,admin_pipe):
    # Reuse the already verified R49 service harness in this fresh
    # worker only. Neither constructor nor bootstrap becomes a wire op.
    m=old.prior;factory=m.CoordinatorFence;boot=m.batch_bootstrap
    m.CoordinatorFence=UnpublishedFence;m.batch_bootstrap=direct_bootstrap
    try:m._serve(inputs,raw,tip,'batch',read_pipe,admin_pipe)
    finally:m.CoordinatorFence=factory;m.batch_bootstrap=boot

class DirectWorker(GroupWorker):
    def __init__(self,inputs,raw,tip):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=_serve,args=(inputs,raw,tip,rs,as_))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

def confirm(w,domain,profile,raw,tip):
    ready=w.observe_ready();expected,images=images_for(domain,profile,raw,tip)
    need(ready['state']==expected['state'] and ready['term_records']==expected['term_records'] and
         ready['policy_history']==expected['policy_history'] and ready['image_sha256']==[sha(x) for x in images] and
         ready['incarnations']==expected['incarnation'] and ready['transcript_tip']==tip and
         ready['grave_tip']==TIP and ready['profile_sha']==profile and ready['execution_permission'] is False and
         ready['terminal_bytes_unchanged'],'current_boot_observation')
    need(ready['counts']==dict(handovers=1,group_updates=0,witness_updates=0,
        projection_syncs=int(len(expected['policy_history'])>1)),'direct_actual_counts')
    need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
    w.confirmed=True;return ready

class DirectOwner(RecoveryOwner):
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        self.worker=DirectWorker(self.inputs,raw,self.log.tip)
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip)
        if self.last is not None:
            need(ready['term_records'][:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        return self.worker.read,ready
