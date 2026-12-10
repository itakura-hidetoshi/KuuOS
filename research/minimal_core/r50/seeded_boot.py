"""R50: verified-history witness provisioning for unpublished stopped boot.

Each new child independently verifies the entire retained transcript and
R35 policy chain before serving pins. No mutable import or advance method
on the new read-only witness. R43 genesis activation and the current R37
handover are retained. This is a restricted stopped-service contract.
"""
from pathlib import Path
from contextlib import ExitStack
from multiprocessing import get_context
from multiprocessing.connection import wait
import json,os,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r49'))
import batch_boot as prior
from batch_boot import (images_for,install_unpublished_history,verify_log,
    validate_history,verify_prior,TIP,domain_for,GroupWorker,RecoveryOwner,
    ReadPort,Channel,r22,need,seal,sha,Held)
from monotone_read import ProcessWitness,Reader,Writer,Missing,Conflict
from grave_transfer import activate

RECEIPT='research/minimal_core/evidence/r49/independent-ci-47631218217-job-146023966512.json'
PIN='8915fcb0137e8a933d89809d181c806d6190a4cf'
RESULT='f77a7b34d7bbf9e0910b043218c203fdd79db3b1a9eb304f6e55488b9c9b2d9e'
PRIOR_TIP='92af30a0542d16925fd195eaeeb309877cf7bd4505a35a1f449015029866c962'

def certified_inputs(repo,directory,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R49_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and
         ev['result']['result_sha256']==RESULT and ev['result']['final_transcript_tip']==PRIOR_TIP,
         'prior_identity')
    names=('comparisons.json','interruption-cuts.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'prior_inventory')
    data={}
    for n in names:
        b=(Path(directory)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'prior_member:'+n)
        data[n]=b
    raw=data['continuation.jsonl'];obs=json.loads(data['continuation-observation.json'])
    need(len(raw.splitlines())==19 and [v['incarnations'] for v in obs]==[13,14],'prior_observations')
    lines=raw.splitlines()
    for v in obs:
        i=[i for i,row in enumerate(lines) if sha(row)==v['transcript_tip']]
        need(len(i)==1,'prior_tip_binding')
        d,images=images_for(domain,profile,b''.join(row+b'\n' for row in lines[:i[0]+1]),v['transcript_tip'])
        need(v['state']==d['state'] and v['policy_history']==d['policy_history'] and
             v['term_records']==d['term_records'] and v['image_sha256']==[sha(x) for x in images],'prior_state')
    need(obs[-1]['transcript_tip']==PRIOR_TIP,'prior_terminal')
    return data,obs[-1]

def receipt(domain,profile,raw,tip):
    _,rows,_=verify_log(raw,domain,profile,tip)
    q=validate_history(domain,rows)
    return rows,dict(domain=domain.identity,profile=profile,transcript_tip=tip,
        history_sha256=sha(seal([json.loads(x) for x in rows])),
        rows=len(rows),checkpoint=sha(rows[-1]),generation=q['generation'],
        writable=False)

def _seed_worker(domain,profile,raw,tip,start,read_pipe,write_pipe):
    # The immutable transcript and expected tip arrive through trusted
    # process provisioning, never through a public or live import method.
    try:
        try:
            rows,ready=receipt(domain,profile,raw,tip)
            start.send(('ok',ready))
        except (ValueError,TypeError,KeyError) as ex:
            code='held' if isinstance(ex,Held) else 'missing' if isinstance(ex,Missing) else 'conflict'
            start.send((code,str(ex)));return
        finally:start.close()
        active=None;counter=0;running=True
        while running:
            for pipe in wait((read_pipe,write_pipe)):
                try:op,args=pipe.recv()
                except EOFError:return
                try:
                    if pipe is read_pipe:
                        if op=='pin':
                            if active is not None:raise Held('HOLD:read_pin_active')
                            counter+=1;active=counter;answer=(active,rows)
                        elif op=='release':
                            need(active is not None and args==(active,),'read_pin_identity')
                            active=None;answer=None
                        else:raise Conflict('read_channel_operation')
                    else:
                        if op=='stop':
                            need(not args,'stop_schema');answer=None;running=False
                        else:raise Conflict('seed_witness_read_only')
                    pipe.send(('ok',answer))
                except (ValueError,TypeError,KeyError) as ex:
                    code='held' if isinstance(ex,Held) else 'missing' if isinstance(ex,Missing) else 'conflict'
                    pipe.send((code,str(ex)))
                if not running:break
    finally:read_pipe.close();write_pipe.close()

class SeedWitness(ProcessWitness):
    """Fresh restricted witness. Same trusted internal pin/stop protocol."""
    def __init__(self,domain,profile,raw,tip):
        ctx=get_context('spawn');r,rs=ctx.Pipe();w,ws=ctx.Pipe();a,at=ctx.Pipe(duplex=False)
        self.reader=Reader(r);self.writer=Writer(w)
        self.process=ctx.Process(target=_seed_worker,args=(domain,profile,raw,tip,at,rs,ws),daemon=True)
        self.process.start();rs.close();ws.close();at.close()
        try:
            if not a.poll(15):raise Missing('NO_DATA:seed_ready_timeout')
            try:status,payload=a.recv()
            except EOFError as ex:raise Missing('NO_DATA:seed_unavailable') from ex
            if status!='ok':raise {'held':Held,'missing':Missing,'conflict':Conflict}[status](payload)
            _,expected=receipt(domain,profile,raw,tip)
            need(payload==expected,'seed_receipt')
            self.ready=payload
        except BaseException:
            self.close();raise
        finally:a.close()

def install_seed_witnesses(fence,controller,projection,domain,profile,raw,tip,
                           *,fixture_interrupt_after=None):
    """Only on fresh private R43 genesis. On failure after provisioning
    begins, close the entire unpublished fence. No general roster update.
    """
    history,expected=receipt(domain,profile,raw,tip)
    d,images=images_for(domain,profile,raw,tip)
    records=[seal(x) for x in d['term_records']]
    need(fixture_interrupt_after is None or
         (type(fixture_interrupt_after) is int and 1<=fixture_interrupt_after<=3),'seed_cut')
    need(fence.records==records[:2] and fence.images==images[:2],'seed_base')
    candidates={};former={};committed=False;started=False
    try:
        with fence.use(controller._token) as g,g.lock:
            need(g.pending is None and g.history==(domain.genesis(),) and
                 set(g.members)=={'a','b','c'} and not g.retired and len(g.records)==1 and
                 g.membership_tip==d['state']['membership'],'seed_genesis')
            need(all(type(w) is ProcessWitness for w in g.members.values()),'seed_fresh_processes')
            with g.pin() as before:
                with projection.tx() as db:projection.exact(db,before)
                need(before==(domain.genesis(),),'seed_genesis_history')
                former=dict(g.members);started=True
                # Old and candidate processes coexist only within this
                # private bootstrap. None is a historical capability.
                for name in sorted(former):
                    w=SeedWitness(domain,profile,raw,tip);candidates[name]=w
                    need(w.ready==expected,'seed_independent_receipt')
                    if fixture_interrupt_after==len(candidates):raise Held('HOLD:injected_seed_interruption')
                pids=[w.process.pid for w in (*former.values(),*candidates.values())]
                need(len(set(pids))==6 and all(w.process.is_alive() for w in candidates.values()),'seed_process_identity')
                with ExitStack() as stack:
                    current={k:stack.enter_context(w.reader.pin()) for k,w in sorted(candidates.items())}
                    need(all(h==history for h in current.values()),'seed_unanimity')
                    g.members=dict(candidates);g.history=history;committed=True
            # Former group pins have released. Candidate group is now
            # checked by the unchanged R36 pin and R35 projection logic.
            for w in former.values():w.close()
            need(all(not w.process.is_alive() for w in former.values()),'seed_former_stopped')
            if len(history)>1:need(projection.synchronize(g.reader)==len(history)-1,'seed_projection_count')
            with g.pin() as rows:
                with projection.tx() as db:projection.exact(db,rows)
                need(rows==history,'seed_final_history')
            return tuple((k,w.ready) for k,w in sorted(candidates.items()))
    except BaseException:
        if started:
            # Always fail closed after a candidate has been attempted.
            # Close outside fence.use; don't resurrect old endpoints.
            try:fence.close()
            finally:
                for w in (*former.values(),*candidates.values()):
                    if w.process.is_alive():w.close()
                    else:w.process.join(5)
        raise

def seed_bootstrap(repo,archive,auth,paths,projection,fence,raw,tip):
    domain=domain_for(auth.archive);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
    lines,policy,boots=verify_log(raw,domain,profile,tip)
    need(boots>0 and json.loads(lines[-1])['kind']=='boot','boot_event_required')
    expected,images=images_for(domain,profile,raw,tip)
    old=fence.controller();term,state=old.checkpoint()
    c,port=activate(repo,archive,TIP,auth,paths,projection,old,term,state)
    need(port.transfer_term==verify_prior(repo)['result']['final_coordinator_term'],'R43_base_term')
    prefix=b''.join(x+b'\n' for x in lines[:-1]);parent=sha(lines[-2])
    receipts=install_seed_witnesses(fence,c,projection,domain,profile,prefix,parent)
    need(len(receipts)==3 and all(r['rows']==len(policy) for _,r in receipts),'seed_receipts')
    before=c;c=install_unpublished_history(fence,c,projection,domain,profile,prefix,parent)
    try:before.checkpoint()
    except Held as ex:need(str(ex)=='HOLD:inactive_coordinator','bootstrap_token_refusal')
    else:raise RuntimeError('bootstrap_token_retained')
    term,state=c.checkpoint();c=c.handover('r45:'+sha(lines[-1]),term,state)
    with c.reader.pin() as rows:
        need(rows==policy,'seed_policy_exact')
        with projection.tx() as db:projection.exact(db,rows)
    need(fence.records==[seal(x) for x in expected['term_records']] and fence.images==images and
         prior._state(c)==expected['state'],'seed_full_identity')
    return c,expected

def _serve(inputs,raw,tip,read_pipe,admin_pipe):
    # Child-local adaptation of the existing R49 service harness only.
    # No caller can select this bootstrap through the read/admin protocol.
    original=prior.batch_bootstrap
    prior.batch_bootstrap=seed_bootstrap
    try:prior._serve(inputs,raw,tip,'batch',read_pipe,admin_pipe)
    finally:prior.batch_bootstrap=original

class SeedWorker(GroupWorker):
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
    need(ready['counts']==dict(handovers=2,group_updates=0,witness_updates=0,
         projection_syncs=int(len(expected['policy_history'])>1)),'seed_actual_counts')
    need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
    w.confirmed=True;return ready

class SeedOwner(RecoveryOwner):
    def start(self):
        self.stopped()
        _,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        self.worker=SeedWorker(self.inputs,raw,self.log.tip)
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip)
        if self.last is not None:
            need(ready['term_records'][:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        return self.worker.read,ready
