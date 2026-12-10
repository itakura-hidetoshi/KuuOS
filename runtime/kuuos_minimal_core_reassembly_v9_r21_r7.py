"""R21 R7: live cycle and writable legacy transitions, one R5 history.
R6 fence/port, R35/R36/R37 actual witness update, R41/R52 reused.
Seed/direct read-only witnesses are not silently upgraded. Their legacy
transition requires stopped replay. Trusted retained single host only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
import json,os,secrets,tempfile,sqlite3
import common_service as common
from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
    verify_log,UnpublishedFence,CoordinatorFence,Projection,provision_research_copy,
    NEW_LABELS,measure_boot,boot,ReadKernel,verify_report,_state,MODES)
from monotone_read import ProcessWitness
from recovery_service import GroupWorker,live_group
from bounded_service import Channel,MAX_MESSAGE,fields,parse,string
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21 import CycleReadKernel
from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import DomainReadPort,domain_operation
from runtime.kuuos_minimal_core_reassembly_v9_r21_r5 import (
    Authority,EVENT,verify,worker_point,combined_report)
from runtime.kuuos_minimal_core_reassembly_v9_r21_r6 import (
    Owner as R6Owner,LivePort,exact_disk)

WRITABLE=('sequential','batch')
DELTA=dict(handovers=0,group_updates=1,witness_updates=3,projection_syncs=1)

def projected_legacy_report(previous,s,domain,profile):
    """Derived comparison only. Worker separately pins actual witnesses."""
    d,images=common.images_for(domain,profile,s.legacy,s.legacy_tip)
    need(d['incarnation']==previous['incarnations'] and
         d['term_records']==previous['term_records'] and
         [sha(x) for x in images]==previous['image_sha256'] and
         d['state']['term']==previous['state']['term'] and
         d['state']['membership']==previous['state']['membership'] and
         d['policy_history'][:-1]==previous['policy_history'],'live_legacy_lineage')
    return dict(**{**previous,'state':d['state'],'policy_history':d['policy_history'],
                   'transcript_tip':s.legacy_tip,
                   'counts':{k:previous['counts'][k]+v for k,v in DELTA.items()}})

def serve(inputs,base,path,unified,unified_tip,mode,read_pipe,admin_pipe):
    os.setsid()
    try:
        need(type(mode) is str and mode in MODES,'boot_mode')
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        exact_disk(path,unified)
        s=verify(unified,domain,profile,base,unified_tip)
        raw,tip=s.legacy,s.legacy_tip
        _,policy,boots=verify_log(raw,domain,profile,tip)
        plan=s.plan
        factory=UnpublishedFence if mode=='direct' else CoordinatorFence
        with tempfile.TemporaryDirectory(prefix='r21-r7-common-') as tmp,factory(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(p.read_bytes()) for k,p in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            with measure_boot() as counts:
                c,_=boot(mode,repo,archive,auth,paths,projection,fence,raw,tip)
            legacy=ReadKernel(auth,paths,projection,c)
            def legacy_report():
                with c.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(c),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,grave_tip=TIP,
                    profile_sha=profile,terminal_bytes_unchanged=originals=={k:sha(p.read_bytes()) for k,p in paths.items()},
                    execution_permission=False)
            first=verify_report(legacy_report(),domain,profile,raw,tip,mode)
            point=worker_point(s,unified_tip,first)
            def new_kernel(p,plan):
                @contextmanager
                def provider():yield p,plan
                k=CycleReadKernel(base.archive,base.inventory,provider,p.identity(),secrets.token_bytes(32))
                try:
                    with k.frame():pass
                except BaseException:
                    k.close();raise
                return k
            cycle=new_kernel(point,plan)
            frozen=None;frozen_kind=None
            try:
                def report():return combined_report(legacy_report(),s,unified_tip)
                admin_pipe.send_bytes(seal(dict(ok=report())))
                running=True
                while running:
                    for pipe in wait((read_pipe,admin_pipe)):
                        try:message=pipe.recv_bytes(MAX_MESSAGE)
                        except (EOFError,OSError):return
                        stop=False
                        if pipe is read_pipe:
                            if frozen is not None:
                                reply=seal(dict(error=['Held','HOLD:live_policy_frozen']))
                            else:
                                reply=domain_operation(message,legacy,cycle,point,report)
                        else:
                            try:
                                x=parse(message);fields(x,('op','args'))
                                op=string(x['op']);args=x['args']
                                if op in ('freeze_cycle','freeze_legacy'):
                                    need(type(args) is list and len(args)==2,'freeze_args')
                                    need(frozen is None and args[0]==unified_tip,'freeze_current_tip')
                                    target=string(args[1]);need(len(target)==64 and target!=unified_tip,'freeze_target')
                                    if op=='freeze_legacy':
                                        if mode not in WRITABLE:raise Held('HOLD:read_only_witness_route')
                                        with c._fence.use(c._token) as group:
                                            need(all(type(w) is ProcessWitness for w in group.members.values()),'actual_writable_witnesses')
                                    exact_disk(path,unified)
                                    frozen=target;frozen_kind=EVENT if op=='freeze_cycle' else 'configure'
                                    result=dict(phase='frozen',target=target,observation=report())
                                elif op in ('publish_cycle','publish_legacy'):
                                    need(type(args) is list and len(args)==1 and frozen is not None
                                         and args[0]==frozen,'publish_target')
                                    need(frozen_kind==(EVENT if op=='publish_cycle' else 'configure'),'publish_kind')
                                    raw_next=Path(path).read_bytes()
                                    need(raw_next.startswith(unified) and len(raw_next)>len(unified),'live_history_prefix')
                                    suffix=raw_next[len(unified):]
                                    need(len(suffix.splitlines())==1 and json.loads(suffix)['kind']==frozen_kind,'live_single_event')
                                    nxt=verify(raw_next,domain,profile,base,frozen)
                                    previous=legacy_report()
                                    if frozen_kind==EVENT:
                                        need(nxt.legacy==s.legacy and nxt.legacy_tip==s.legacy_tip and nxt.boots==s.boots and
                                             nxt.sequence==s.sequence+1 and nxt.generated_adoptions==s.generated_adoptions+1,
                                             'live_cycle_only')
                                    else:
                                        need(mode in WRITABLE and nxt.boots==s.boots and
                                             nxt.anchor_pin==s.anchor_pin and nxt.durable==s.durable and
                                             nxt.generated_adoptions==s.generated_adoptions,'live_legacy_only')
                                        _,new_policy,_=verify_log(nxt.legacy,domain,profile,nxt.legacy_tip)
                                        body=json.loads(suffix)['data']
                                        need(new_policy[:-1]==policy and body['contexts']==previous['state']['contexts'] and
                                             set(previous['state']['revoked'])<set(body['revoked']),'live_legacy_tighten_only')
                                        expected=projected_legacy_report(previous,nxt,domain,profile)
                                        with measure_boot() as delta:
                                            need(c.submit(c.prepare(body['contexts'],body['revoked']))==3,'live_witness_updates')
                                            need(projection.synchronize(c.reader)==1,'live_projection_sync')
                                        need(delta==DELTA,'actual_live_update_counts')
                                        policy=new_policy;tip=nxt.legacy_tip
                                        counts={k:counts[k]+v for k,v in delta.items()}
                                        need(legacy_report()==expected,'actual_live_legacy_report')
                                    np=worker_point(nxt,frozen,legacy_report())
                                    # Validate the replacement while both domains are frozen.
                                    nc=new_kernel(np,nxt.plan)
                                    try:cycle.close()
                                    except BaseException:
                                        nc.close();raise
                                    cycle=nc;point=np;s=nxt;unified=raw_next;unified_tip=frozen
                                    result=report();frozen=None;frozen_kind=None
                                elif op=='status' and args==[]:
                                    result=report()
                                elif op=='stop' and args==[]:
                                    need(frozen is None,'live_policy_frozen')
                                    result=report();stop=True
                                else:raise Held('HOLD:admin_operation_not_allowed')
                                reply=seal(dict(ok=result));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                            except (ValueError,TypeError,KeyError,OSError,sqlite3.DatabaseError) as ex:
                                name=type(ex).__name__
                                if name not in ('Held','Missing','Conflict','ValueError','TypeError','KeyError','DatabaseError','OperationalError'):
                                    name='ValueError'
                                reply=seal(dict(error=[name,str(ex)]))
                        pipe.send_bytes(reply)
                        if stop:running=False;break
            finally:cycle.close()
    finally:read_pipe.close();admin_pipe.close()

class Worker(GroupWorker):
    def __init__(self,inputs,base,path,raw,tip,legacy_tip,mode):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,ats=ctx.Pipe()
        self.read=DomainReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,base,path,raw,tip,mode,rs,ats))
        self.process.start();rs.close();ats.close()
        self.ready=None;self.confirmed=False;self.reservation=legacy_tip;self.pgid=self.process.pid;self.boot_reservation=legacy_tip

class Owner(R6Owner):
    """Fenced legacy revocation on actual writable witnesses only."""
    def start(self):
        with self._gate:
            self.stopped();need(self._live is None,'pending_live_transition')
            _,s=self.authority.checked()
            self.authority.append('boot',dict(incarnation=s.boots+1))
            raw,s=self.authority.checked();tip=self.authority.tip
            w=Worker(self.inputs,self.authority.base,self.authority.path,raw,tip,s.legacy_tip,self._mode)
            self.worker=w;ready=w.observe_ready()
            old={k:v for k,v in ready.items() if k not in ('cycle','r5')}
            previous=None if self.last is None else {k:v for k,v in self.last.items() if k not in ('cycle','r5')}
            verify_report(old,self.log.domain,self.log.profile,s.legacy,s.legacy_tip,self._mode,previous)
            need(ready==combined_report(old,s,tip),'R7_worker_history_binding')
            need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
            w.confirmed=True;self._selected_tip=tip
            return LivePort(self,w),ready
    def freeze_legacy(self,contexts,revoked):
        with self._gate:
            self._running()
            if self._mode not in WRITABLE:raise Held('HOLD:read_only_witness_route')
            old=self.worker.ready['state']
            need(contexts==old['contexts'] and set(old['revoked'])<set(revoked),'live_legacy_tighten_only')
            raw,_=self.authority.checked()
            body=dict(contexts=contexts,revoked=revoked)
            q=self.authority.prepare('configure',body)
            self._live=dict(intent=q,base=raw,target=raw+q.suffix,
                            proposal=json.loads(seal(body)),kind='configure',phase='freeze_requested')
            seen=self.worker.admin.request('freeze_legacy',[q.parent,q.tip])
            need(seen==dict(phase='frozen',target=q.tip,observation=self.worker.ready),'freeze_ack')
            self._live['phase']='frozen';return q.tip
    def commit_live(self,*,fixture_cut=None):
        with self._gate:
            p=self._live
            if p is None or p.get('kind')!='configure':
                return super().commit_live(fixture_cut=fixture_cut)
            need(p['phase']=='frozen','live_not_frozen')
            q=p['intent']
            if self.authority.pending is None:
                need(self.authority.prepare('configure',p['proposal'])==q,'live_intent_changed')
                self.authority.append('configure',p['proposal'],fixture_cut=fixture_cut)
            else:
                need(fixture_cut is None and self.authority.pending==q,'live_pending_intent')
                self.authority.recover()
            need(self.authority.tip==q.tip and self.authority.checked()[0]==p['target'],'live_commit_exact')
            p['phase']='committed';return q.tip
    def publish_live(self):
        with self._gate:
            p=self._live
            if p is None or p.get('kind')!='configure':return super().publish_live()
            need(p['phase']=='committed','live_not_committed')
            raw,s=self.authority.checked();q=p['intent']
            need(raw==p['target'] and self.authority.tip==q.tip,'live_commit_exact')
            w=self.worker;old={k:v for k,v in w.ready.items() if k not in ('cycle','r5')}
            expected=projected_legacy_report(old,s,self.log.domain,self.log.profile)
            ready=w.admin.request('publish_legacy',[q.tip])
            need(ready==combined_report(expected,s,q.tip),'live_legacy_ack')
            # R46 reservation field tracks the confirmed projected tip.
            # Preserve the original boot reservation separately.
            w.ready=ready;w.reservation=s.legacy_tip;self._selected_tip=q.tip;self._live=None
            return ready
    def recover_dead(self):
        with self._gate:
            p=self._live
            if p is None or p.get('kind')!='configure':return super().recover_dead()
            # R46's original equality assumes no live change to legacy tip.
            # Reconcile the two exact projected histories instead; no guessed
            # current reservation or authority from an unconfirmed worker.
            w=self.worker;need(w is not None and w.confirmed,'worker_identity_unconfirmed')
            w.process.join(0)
            need(w.process.exitcode is not None and w.process.exitcode<0 and not live_group(w.pgid),'live_death_unconfirmed')
            q=p['intent'];seen=self._selected_tip
            if self.authority.pending is not None:
                need(self.authority.pending==q,'live_pending_intent')
                self.authority.recover()
            raw,nxt=self.authority.checked()
            need((raw,self.authority.tip) in ((p['base'],q.parent),(p['target'],q.tip)),'live_recovery_bytes')
            prev=verify(p['base'],self.log.domain,self.log.profile,self.authority.base,q.parent)
            need(seen==q.parent and prev.legacy_tip==w.reservation==w.ready['transcript_tip'] and
                 w.ready['r5']['unified_tip']==seen and nxt.boots==prev.boots,'legacy_death_binding')
            committed=self.authority.tip==q.tip
            need(nxt.legacy.startswith(prev.legacy) and
                 len(nxt.legacy.splitlines())-len(prev.legacy.splitlines())==int(committed) and
                 nxt.anchor_pin==prev.anchor_pin,'legacy_death_projection')
            w.disconnect()
            record=dict(incarnation=w.ready['incarnations'],reserved_tip=w.reservation,
                        boot_reservation=w.boot_reservation,term=w.ready['state']['term'],
                        exitcode=w.process.exitcode,group_nonrunning=True,ready_observed=True,
                        worker_seen_tip=seen,unified_tip=self.authority.tip,committed=committed,
                        durable_legacy_tip=nxt.legacy_tip,phase=p['phase'])
            self.deaths.append(record);self.last=w.ready;self.worker=None
            self._selected_tip=None;self._live=None;return record
