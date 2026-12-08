"""R21 R2: finite external-anchor recovery of the cycle read boundary.
Reuse R16 immutable checkpoints, R46 boot reservations/death observation
and R44 bounded byte channels. One retained fixture supervisor selects
the accepted pin; no canonical policy writer or production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import asdict, dataclass, replace
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
import json, os, secrets

from runtime.kuuos_minimal_core_reassembly_v9_r16 import make_record, persist, load
from runtime.kuuos_minimal_core_reassembly_v9_r21 import (
    CycleReadKernel, CyclePoint, CycleEvidence, CYCLE, ARCHIVE, INVENTORY, h, seal)
from recovery_service import RecoveryLog, RecoveryOwner, live_group, verify_log
from restart_service import root
from bounded_service import Channel, MAX_MESSAGE, parse, fields, string
from bound_archive import Held, Missing, need

POLICY_HOST='r21-r2-fixture-policy'
SCHEMA='r21-r2-cycle-checkpoint-v1'
REVOKE='source-divergent'

@dataclass(frozen=True)
class Anchor:
    pin: str
    sequence: int
    parent: object
    reservation: str
    transcript_sha256: str

def reserved(raw,domain,profile,tip):
    lines,policy,n=verify_log(raw,domain,profile,tip)
    need(policy==(domain.genesis(),) and
         all(json.loads(x)['kind']=='boot' for x in lines[1:]),'cycle_boot_only')
    return lines,n

def scope(profile,reservation):
    return dict(schema=SCHEMA,cycle=CYCLE,archive=ARCHIVE,inventory=INVENTORY,
                policy_host=POLICY_HOST,reservation_profile=profile,reservation=reservation)

def point_from(v):
    fields(v,('host','epoch','previous','active','revoked','plan','domain','archive','inventory'))
    need(type(v['active']) is list and type(v['revoked']) is list,'point_lists')
    return CyclePoint(**{**v,'active':tuple(v['active']),'revoked':tuple(v['revoked'])})

def record(store,point,plan,seq,parent,profile,raw,tip):
    need(point.plan==h(seal(plan)),'policy_plan')
    a=make_record(seq,parent,scope(profile,tip),h(raw),
                  dict(point=asdict(point),plan=plan),[],[])
    pin=persist(store,a)
    return Anchor(pin,seq,parent,tip,h(raw))

def _decode(store,a,lines,profile):
    if a is None:raise Missing('NO_DATA:external_cycle_anchor')
    need(type(a) is Anchor,'anchor_schema')
    matches=[i for i,x in enumerate(lines) if h(x)==a.reservation]
    need(len(matches)==1,'anchor_reservation')
    prefix=b'\n'.join(lines[:matches[0]+1])+b'\n'
    need(h(prefix)==a.transcript_sha256,'anchor_transcript')
    v=load(store,a.pin,a.sequence,a.parent)
    need(v['scope']==scope(profile,a.reservation) and
         v['transcript_sha256']==a.transcript_sha256 and
         v['receipts']==[] and v['rows']==[],'checkpoint_scope')
    fields(v['state'],('point','plan'))
    p=point_from(v['state']['point']);plan=v['state']['plan']
    need(p.host==POLICY_HOST and p.domain==CYCLE and
         (p.archive,p.inventory)==(ARCHIVE,INVENTORY) and
         type(p.epoch) is int and p.epoch==a.sequence and
         p.plan==h(seal(plan)),'durable_point')
    return p,plan

def restore_anchor(store,a,genesis,domain,profile,raw,tip):
    lines,n=reserved(raw,domain,profile,tip)
    if a is None or genesis is None:raise Missing('NO_DATA:external_cycle_anchor')
    need(type(genesis) is Anchor and genesis.sequence==0 and genesis.parent is None
         and genesis.reservation==h(lines[0]),'external_genesis')
    first,plan0=_decode(store,genesis,lines,profile)
    need(first.previous=='genesis' and first.revoked==() and first.epoch==0,'genesis_policy')
    if a==genesis:return first,plan0
    need(type(a) is Anchor and a.sequence==1 and a.parent==genesis.pin,'anchor_lineage')
    p,plan=_decode(store,a,lines,profile)
    need(p==replace(first,epoch=1,previous=first.identity(),revoked=(REVOKE,)) and
         seal(plan)==seal(plan0),'monotone_cycle_successor')
    return p,plan

def boot_point(durable,raw,domain,profile,tip):
    _,n=reserved(raw,domain,profile,tip)
    need(n>0,'cycle_boot_required')
    return replace(durable,host='r21-r2-boot:'+tip,epoch=durable.epoch+n,
                   previous=durable.identity())

def ready_for(durable,point,anchor,raw,domain,profile,tip):
    _,n=reserved(raw,domain,profile,tip)
    return dict(transcript_tip=tip,incarnations=n,state=dict(term=point.identity()),
                anchor=asdict(anchor),durable_policy=durable.identity(),
                active=list(point.active),revoked=list(point.revoked),
                execution_permission=False)

def _worker(archive,inventory,store,anchor,genesis,domain,profile,raw,tip,reader,admin):
    os.setsid()
    kernel=None
    try:
        durable,plan=restore_anchor(store,anchor,genesis,domain,profile,raw,tip)
        p=boot_point(durable,raw,domain,profile,tip)
        @contextmanager
        def provider():yield p,plan
        kernel=CycleReadKernel(archive,inventory,provider,p.identity(),secrets.token_bytes(32))
        with kernel.frame():pass
        ready=ready_for(durable,p,anchor,raw,domain,profile,tip)
        admin.send_bytes(seal(dict(ok=ready)))
        running=True;candidate=None
        while running:
            for pipe in wait((reader,admin)):
                try:message=pipe.recv_bytes(MAX_MESSAGE)
                except (EOFError,OSError):return
                try:
                    x=parse(message);fields(x,('op','args'));op=string(x['op'])
                    args=x['args'];need(type(args) is list,'wire_args')
                    if pipe is reader:
                        need(candidate is None,'prepared_read_host_frozen')
                        if op=='scalar_validate':
                            need(len(args)==1,'wire_arity')
                            result=asdict(kernel.scalar_validate(string(args[0])))
                        elif op=='scalar_read':
                            need(len(args)==2,'wire_arity')
                            key=string(args[0]);e=args[1]
                            fields(e,('point','address','content','mac','domain','execution_permission'))
                            result=kernel.scalar_read(key,CycleEvidence(**e)).hex()
                        else:raise Held('HOLD:read_operation_not_allowed')
                    else:
                        need(args==[],'admin_args')
                        if op=='prepare_candidate':
                            need(anchor==genesis and candidate is None,'candidate_once')
                            nxt=replace(durable,epoch=1,previous=durable.identity(),revoked=(REVOKE,))
                            candidate=record(store,nxt,plan,1,anchor.pin,profile,raw,tip)
                            result=asdict(candidate)
                        elif op=='status':result=ready
                        elif op=='stop':result=ready;running=False
                        else:raise Held('HOLD:admin_operation_not_allowed')
                    reply=seal(dict(ok=result));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                except (ValueError,TypeError,KeyError) as ex:
                    name=type(ex).__name__
                    if name not in ('Held','Missing','Conflict','ValueError','TypeError','KeyError'):name='ValueError'
                    reply=seal(dict(error=[name,str(ex)]))
                pipe.send_bytes(reply)
                if not running:break
    finally:
        if kernel is not None:kernel.close()
        reader.close();admin.close()

class Worker:
    def __init__(self,archive,inventory,store,anchor,genesis,domain,profile,raw,tip):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,ats=ctx.Pipe()
        self.reader=Channel(r);self.admin=Channel(a)
        self.reservation=tip;self.confirmed=False;self.ready=None
        self.process=ctx.Process(target=_worker,
            args=(archive,inventory,store,anchor,genesis,domain,profile,raw,tip,rs,ats))
        self.process.start();rs.close();ats.close();self.pgid=self.process.pid
    def disconnect(self):
        self.reader.close();self.admin.close()

class Port:
    def __init__(self,owner,worker):
        self._owner=owner;self._worker=worker
        self.reservation=worker.reservation
    def _check(self):
        o=self._owner;w=self._worker
        if o.worker is not w or not w.confirmed or o.log.tip!=self.reservation:
            raise Held('HOLD:inactive_cycle_generation')
        if o.frozen:raise Held('HOLD:cycle_candidate_pending')
    def validate(self,key):
        self._check()
        return self._worker.reader.request('scalar_validate',[key])
    def read(self,key,ticket):
        self._check()
        return bytes.fromhex(self._worker.reader.request('scalar_read',[key,ticket]))

class Owner(RecoveryOwner):
    """R46 retained supervisor with R16 external accepted pin.
    Single-threaded, local fixture only. Candidate object is never accepted
    by directory scan. A frozen generation cannot serve reads after prepare.
    """
    def __init__(self,archive,inventory,store,log,initial,plan):
        super().__init__((),log)
        self.archive=archive;self.inventory=inventory;self.store=Path(store)
        raw,_=self.log.checked()
        self.genesis=record(self.store,initial,plan,0,None,self.log.profile,raw,self.log.tip)
        self.anchor=self.genesis;self.candidate=None;self.frozen=False;self.unresolved=False
    def configure(self,*args):
        raise Held('HOLD:cycle_boot_only')
    def start(self):
        self.stopped()
        if self.unresolved:raise Held('HOLD:cycle_candidate_unresolved')
        raw,(_,_,n)=self.log.checked()
        durable,plan=restore_anchor(self.store,self.anchor,self.genesis,
            self.log.domain,self.log.profile,raw,self.log.tip)
        self.log.append('boot',dict(incarnation=n+1))
        raw,_=self.log.checked()
        p=boot_point(durable,raw,self.log.domain,self.log.profile,self.log.tip)
        w=Worker(self.archive,self.inventory,self.store,self.anchor,self.genesis,
                 self.log.domain,self.log.profile,raw,self.log.tip)
        self.worker=w
        w.ready=w.admin._receive()
        need(w.ready==ready_for(durable,p,self.anchor,raw,self.log.domain,
                               self.log.profile,self.log.tip),'cycle_ready_exact')
        need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
        w.confirmed=True;self.frozen=False;self.candidate=None
        return Port(self,w),w.ready
    def prepare_candidate(self):
        w=self.worker
        need(w is not None and w.confirmed and not self.frozen,'prepare_scope')
        self.frozen=True;self.unresolved=True
        a=Anchor(**w.admin.request('prepare_candidate',[]))
        raw,_=self.log.checked()
        restore_anchor(self.store,a,self.genesis,self.log.domain,self.log.profile,raw,self.log.tip)
        self.candidate=a;self.unresolved=False
        return a
    def accept_candidate(self,a):
        need(self.frozen and not self.unresolved and self.candidate is not None and
             a==self.candidate and self.anchor==self.genesis,'external_acceptance')
        raw,_=self.log.checked()
        restore_anchor(self.store,a,self.genesis,self.log.domain,self.log.profile,raw,self.log.tip)
        self.anchor=a
    def recover_dead(self):
        if self.unresolved:raise Held('HOLD:cycle_candidate_unresolved')
        return super().recover_dead()
    def stop(self):
        w=self.worker
        need(w is not None and w.confirmed and not self.unresolved,'stop_scope')
        r=w.admin.request('stop',[])
        w.process.join(15)
        need(w.process.exitcode==0 and not live_group(w.pgid),'worker_group_stop_unconfirmed')
        need(r==w.ready,'cycle_stop_exact')
        w.disconnect();self.last=r;self.worker=None
        return r
    def dispose_fixture(self):
        w=self.worker
        if w is None:return
        if w.process.is_alive():w.process.kill()
        w.process.join(10);w.disconnect()
