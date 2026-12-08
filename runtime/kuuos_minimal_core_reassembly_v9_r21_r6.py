"""R21 R6: a fenced live cycle transition over the exact R5 authority log.
Retain R52 legacy worker state, R5 checkpoint validation and R21 read kernel.
Trusted single host, serialized reader/admin operations; no live legacy
policy change, production authority or external supervisor-loss recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from multiprocessing import get_context
from multiprocessing.connection import wait
from threading import RLock
from pathlib import Path
import json,os,secrets,tempfile,sqlite3
import common_service as common
from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
    verify_log,UnpublishedFence,CoordinatorFence,Projection,provision_research_copy,
    NEW_LABELS,measure_boot,boot,ReadKernel,verify_report,_state,MODES)
from recovery_service import GroupWorker,RecoveryOwner,live_group
from bounded_service import Channel,MAX_MESSAGE,fields,parse,string
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21 import CycleReadKernel
from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import DomainReadPort,domain_operation
from runtime.kuuos_minimal_core_reassembly_v9_r21_r5 import (
    Authority,Owner as R5Owner,EVENT,verify,worker_point,combined_report)

def exact_disk(path,raw):
    p=Path(path)
    if not p.is_file():raise Missing('NO_DATA:unified_log')
    need(not p.is_symlink() and p.read_bytes()==raw,'live_disk_bytes')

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
        with tempfile.TemporaryDirectory(prefix='r21-r6-common-') as tmp,factory(domain) as fence:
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
            frozen=None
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
                                if op=='freeze_cycle':
                                    need(type(args) is list and len(args)==2,'freeze_args')
                                    need(frozen is None and args[0]==unified_tip,'freeze_current_tip')
                                    target=string(args[1]);need(len(target)==64 and target!=unified_tip,'freeze_target')
                                    exact_disk(path,unified)
                                    frozen=target
                                    result=dict(phase='frozen',target=target,observation=report())
                                elif op=='publish_cycle':
                                    need(type(args) is list and len(args)==1 and frozen is not None
                                         and args[0]==frozen,'publish_target')
                                    raw_next=Path(path).read_bytes()
                                    need(raw_next.startswith(unified) and len(raw_next)>len(unified),'live_history_prefix')
                                    suffix=raw_next[len(unified):]
                                    need(len(suffix.splitlines())==1 and json.loads(suffix)['kind']==EVENT,'live_single_event')
                                    nxt=verify(raw_next,domain,profile,base,frozen)
                                    need(nxt.legacy==s.legacy and nxt.legacy_tip==s.legacy_tip and nxt.boots==s.boots and
                                         nxt.sequence==s.sequence+1 and nxt.generated_adoptions==s.generated_adoptions+1,
                                         'live_cycle_only')
                                    np=worker_point(nxt,frozen,legacy_report())
                                    # Validate the replacement while both domains are frozen.
                                    nc=new_kernel(np,nxt.plan)
                                    try:cycle.close()
                                    except BaseException:
                                        nc.close();raise
                                    cycle=nc;point=np;s=nxt;unified=raw_next;unified_tip=frozen
                                    result=report();frozen=None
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
        self.ready=None;self.confirmed=False;self.reservation=legacy_tip;self.pgid=self.process.pid

class LivePort:
    """Serializes exposed read calls against the trusted owner's fence."""
    def __init__(self,owner,worker):self._owner=owner;self._worker=worker
    def call(self,domain,op,*args):
        o=self._owner;w=self._worker
        with o._gate:
            if o.worker is not w or not w.confirmed:raise Held('HOLD:inactive_generation')
            if o._live is not None:raise Held('HOLD:live_policy_frozen')
            need(o._selected_tip==o.authority.tip,'live_selected_tip')
            return w.read.call(domain,op,*args)

class Owner(R5Owner):
    """One retained trusted owner. No live GRAVE mutation.
    A failed or ambiguous transition remains fenced until exact recovery.
    """
    def __init__(self,inputs,authority,mode='direct'):
        super().__init__(inputs,authority,mode);self._gate=RLock();self._live=None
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
            need(ready==combined_report(old,s,tip),'R6_worker_history_binding')
            need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
            w.confirmed=True;self._selected_tip=tip
            return LivePort(self,w),ready
    def _running(self):
        need(self.worker is not None and self.worker.confirmed and self._live is None,'live_owner_state')
        self._check_selected()
    def prepare_live(self,active,revoked):
        with self._gate:
            self._running();return self.authority.generate(active,revoked)
    def freeze_live(self,proposal):
        with self._gate:
            self._running()
            raw,_=self.authority.checked();q=self.authority.prepare(EVENT,proposal)
            w=self.worker
            # Store exact validated intent before any uncertain RPC.
            self._live=dict(intent=q,base=raw,target=raw+q.suffix,
                            proposal=json.loads(seal(proposal)),phase='freeze_requested')
            observed=w.admin.request('freeze_cycle',[q.parent,q.tip])
            need(observed==dict(phase='frozen',target=q.tip,observation=w.ready),'freeze_ack')
            self._live['phase']='frozen'
            return q.tip
    def commit_live(self,*,fixture_cut=None):
        with self._gate:
            p=self._live;need(p is not None and p['phase']=='frozen','live_not_frozen')
            q=p['intent']
            if self.authority.pending is None:
                need(self.authority.prepare(EVENT,p['proposal'])==q,'live_intent_changed')
                self.authority.append(EVENT,p['proposal'],fixture_cut=fixture_cut)
            else:
                need(fixture_cut is None and self.authority.pending==q,'live_pending_intent')
                self.authority.recover()
            need(self.authority.tip==q.tip and self.authority.checked()[0]==p['target'],'live_commit_exact')
            p['phase']='committed';return q.tip
    def publish_live(self):
        with self._gate:
            p=self._live;need(p is not None and p['phase']=='committed','live_not_committed')
            raw,s=self.authority.checked();q=p['intent']
            need(raw==p['target'] and self.authority.tip==q.tip,'live_commit_exact')
            ready=self.worker.admin.request('publish_cycle',[q.tip])
            old={k:v for k,v in self.worker.ready.items() if k not in ('cycle','r5')}
            need(ready==combined_report(old,s,q.tip),'live_publish_ack')
            self.worker.ready=ready;self._selected_tip=q.tip;self._live=None
            return ready
    def stop(self):
        with self._gate:
            need(self._live is None,'live_policy_frozen')
            return super().stop()
    def recover_dead(self):
        with self._gate:
            p=self._live
            if p is None:return super().recover_dead()
            w=self.worker;need(w is not None and w.confirmed,'worker_identity_unconfirmed')
            w.process.join(0)
            need(w.process.exitcode is not None and w.process.exitcode<0 and not live_group(w.pgid),'live_death_unconfirmed')
            q=p['intent'];seen=self._selected_tip
            if self.authority.pending is not None:
                need(self.authority.pending==q,'live_pending_intent')
                self.authority.recover()
            raw,_=self.authority.checked()
            need((raw,self.authority.tip) in ((p['base'],q.parent),(p['target'],q.tip)),'live_recovery_bytes')
            record=RecoveryOwner.recover_dead(self)
            result=dict(**record,worker_seen_tip=seen,unified_tip=self.authority.tip,
                        committed=self.authority.tip==q.tip,phase=p['phase'])
            self._selected_tip=None;self._live=None
            return result
