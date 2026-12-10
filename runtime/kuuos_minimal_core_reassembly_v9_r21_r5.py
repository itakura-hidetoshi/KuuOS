"""R21 R5: generated monotone cycle-policy checkpoints over exact R4 history.
R4 prefix is retained byte for byte. R16 immutable persistence/load, R46
exact-prefix append, R52 boot, R41 and R21 reads, R3 wire are reused.
The new explicit worker verifies the retained unified bytes and tip itself.
Stopped single trusted host only; no production or effect authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import asdict, dataclass, replace
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
import json, os, secrets, tempfile
import common_service as common
from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
    verify_log,UnpublishedFence,CoordinatorFence,Projection,provision_research_copy,
    NEW_LABELS,measure_boot,boot,ReadKernel,verify_report,_state,MODES)
from recovery_service import GroupWorker,RecoveryOwner,Intent
from bounded_service import Channel,MAX_MESSAGE,fields
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist,load,SCHEMA as RECORD_SCHEMA
from runtime.kuuos_minimal_core_reassembly_v9_r21 import CycleReadKernel,CYCLE,ARCHIVE,INVENTORY
from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import (
    CycleInputs,cycle_policy,DomainReadPort,domain_operation)
from runtime.kuuos_minimal_core_reassembly_v9_r21_r4 import (
    Authority as PriorAuthority,LegacyProjection,verify as verify_r4)

EVENT='cycle_adopt_v5'
SCOPE='r21-r5-generated-stopped-policy-v1'

@dataclass(frozen=True)
class State:
    lines: tuple
    legacy: bytes
    legacy_tip: str
    boots: int
    anchor_pin: str
    sequence: int
    durable: object
    plan: object
    generated_adoptions: int

def checked_names(value,known):
    need(type(value) is list and all(type(n) is str for n in value),'policy_names')
    need(value==sorted(set(value)) and set(value)<=known,'unknown_or_duplicate_case')
    return tuple(value)

def candidate_record(base,raw,s,active,revoked):
    parents=json.loads(base.inventory)['case_parents'];known=set(parents)
    a=checked_names(active,known);r=checked_names(revoked,known)
    need(set(a)<=set(s.durable.active),'context_widening')
    need(all(set(parents[n])<=set(a) for n in a),'context_not_closed')
    need(set(s.durable.revoked)<=set(r),'revocation_rollback')
    need(a!=s.durable.active or r!=s.durable.revoked,'policy_no_change')
    need(s.durable.epoch==s.sequence and s.durable.plan==sha(seal(s.plan)),'parent_policy')
    point=replace(s.durable,epoch=s.sequence+1,previous=s.durable.identity(),active=a,revoked=r)
    return dict(schema=RECORD_SCHEMA,sequence=s.sequence+1,parent=s.anchor_pin,
        scope=dict(schema=SCOPE,cycle=CYCLE,archive=ARCHIVE,inventory=INVENTORY,
                   authority_tip=sha(raw.splitlines()[-1]),prior_policy=s.durable.identity()),
        transcript_sha256=sha(raw),state=dict(point=asdict(point),plan=s.plan),
        receipts=[],rows=[],authority=False,execution_permission=False),point

def check_candidate(base,raw,s,data):
    fields(data,('parent','base_tip','active','revoked','pin'))
    need(data['base_tip']==sha(raw.splitlines()[-1]),'stale_candidate_base')
    need(data['parent']==s.anchor_pin,'candidate_parent')
    record,point=candidate_record(base,raw,s,data['active'],data['revoked'])
    actual=load(base.store,data['pin'],s.sequence+1,s.anchor_pin)
    need(seal(actual)==seal(record),'candidate_record')
    need(sha(seal(record)+b'\n')==data['pin'],'candidate_pin')
    return point

def verify(raw,domain,profile,base,tip):
    if tip is None:raise Missing('NO_DATA:retained_unified_tip')
    need(type(raw) is bytes and raw.endswith(b'\n'),'unified_encoding')
    lines=tuple(raw.splitlines())
    need(bool(lines) and raw==b'\n'.join(lines)+b'\n','unified_encoding')
    need(sha(lines[-1])==tip,'unified_tip_mismatch')
    parsed=[json.loads(line) for line in lines]
    start=next((i for i,x in enumerate(parsed) if x.get('kind')==EVENT),len(lines))
    need(start>0,'R4_prefix_required')
    prefix=b'\n'.join(lines[:start])+b'\n'
    prior=verify_r4(prefix,domain,profile,base,sha(lines[start-1]))
    point,plan=cycle_policy(prior.selected,domain)
    projected=list(prior.legacy.splitlines());anchor=prior.selected.anchor.pin
    seq=prior.selected.anchor.sequence;generated=0;boots=prior.boots
    for i in range(start,len(lines)):
        q=parsed[i];fields(q,('seq','parent','kind','data'))
        need(seal(q)==lines[i] and type(q['seq']) is int and q['seq']==i and
             q['parent']==sha(lines[i-1]),'unified_chain')
        k=q['kind'];d=q['data']
        if k==EVENT:
            p=b'\n'.join(projected)+b'\n'
            prev=State(lines[:i],p,sha(projected[-1]),boots,anchor,seq,point,plan,generated)
            point=check_candidate(base,b'\n'.join(lines[:i])+b'\n',prev,d)
            anchor=d['pin'];seq+=1;generated+=1
        elif k in ('configure','boot'):
            projected.append(seal(dict(seq=len(projected),parent=sha(projected[-1]),kind=k,data=d)))
            if k=='boot':boots+=1
        else:raise Held('HOLD:operation_after_generated_policy')
    legacy=b'\n'.join(projected)+b'\n';legacy_tip=sha(projected[-1])
    _,_,n=verify_log(legacy,domain,profile,legacy_tip)
    need(n==boots and point.epoch==seq,'replayed_sequence')
    return State(lines,legacy,legacy_tip,boots,anchor,seq,point,plan,generated)

class Authority(PriorAuthority):
    """Same single log and R46 append primitive, extended event grammar."""
    def checked(self):
        if self.pending is not None:raise Held('HOLD:pending_transcript_append')
        if not self.path.is_file():raise Missing('NO_DATA:unified_log')
        raw=self.path.read_bytes()
        return raw,verify(raw,self.domain,self.profile,self.base,self.tip)
    def prepare(self,kind,data):
        raw,state=self.checked()
        line=seal(dict(seq=len(state.lines),parent=self.tip,kind=kind,data=data))
        suffix=line+b'\n';tip=sha(line)
        verify(raw+suffix,self.domain,self.profile,self.base,tip)
        return Intent(len(raw),sha(raw),self.tip,suffix,tip)
    def recover(self):
        if self.pending is None:
            self.checked();return self.tip
        q=self.pending;need(self.tip==q.parent,'pending_parent')
        if not self.path.is_file():raise Missing('NO_DATA:unified_log')
        raw=self.path.read_bytes();base=raw[:q.base_size];tail=raw[q.base_size:]
        need(len(base)==q.base_size and sha(base)==q.base_hash,'pending_base_mismatch')
        verify(base,self.domain,self.profile,self.base,q.parent)
        need(q.suffix.startswith(tail),'pending_suffix_mismatch')
        full=base+q.suffix
        verify(full,self.domain,self.profile,self.base,q.tip)
        self._append_bytes(q.suffix[len(tail):])
        need(self.path.read_bytes()==full,'pending_recovery_bytes')
        self.tip=q.tip;self.pending=None
        return self.tip
    def generate(self,active,revoked):
        raw,s=self.checked();record,_=candidate_record(self.base,raw,s,active,revoked)
        expected=sha(seal(record)+b'\n')
        try:pin=persist(self.base.store,record)
        except FileExistsError:
            existing=load(self.base.store,expected,s.sequence+1,s.anchor_pin)
            need(seal(existing)==seal(record),'existing_candidate_bytes')
            pin=expected
        need(pin==expected,'generated_pin')
        result=dict(parent=s.anchor_pin,base_tip=self.tip,active=list(active),revoked=list(revoked),pin=pin)
        check_candidate(self.base,raw,s,result)
        return result

def worker_point(s,tip,legacy):
    ident=sha(seal([SCOPE,s.anchor_pin,tip,s.legacy_tip,legacy['profile_sha'],
                    legacy['state']['term'],legacy['state']['checkpoint']]))
    return replace(s.durable,host='r21-r5-boot:'+ident,
                   epoch=s.sequence+legacy['incarnations'],previous=s.durable.identity())

def combined_report(legacy,s,tip):
    p=worker_point(s,tip,legacy)
    return dict(**legacy,cycle=dict(domain=CYCLE,anchor_pin=s.anchor_pin,sequence=s.sequence,
        durable_policy=s.durable.identity(),point=p.identity(),active=list(p.active),
        revoked=list(p.revoked),execution_permission=False),
        r5=dict(unified_tip=tip,unified_sha256=sha(b'\n'.join(s.lines)+b'\n'),
                generated_adoptions=s.generated_adoptions,execution_permission=False))

def serve(inputs,base,unified,unified_tip,mode,read_pipe,admin_pipe):
    os.setsid()
    try:
        need(type(mode) is str and mode in MODES,'boot_mode')
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        s=verify(unified,domain,profile,base,unified_tip)
        raw,tip=s.legacy,s.legacy_tip
        _,policy,boots=verify_log(raw,domain,profile,tip)
        plan=s.plan
        factory=UnpublishedFence if mode=='direct' else CoordinatorFence
        with tempfile.TemporaryDirectory(prefix='r21-r5-common-') as tmp,factory(domain) as fence:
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
            @contextmanager
            def provider():yield point,plan
            cycle=CycleReadKernel(base.archive,base.inventory,
                provider,point.identity(),secrets.token_bytes(32))
            try:
                with cycle.frame():pass
                def report():return combined_report(legacy_report(),s,unified_tip)
                admin_pipe.send_bytes(seal(dict(ok=report())))
                running=True
                while running:
                    for pipe in wait((read_pipe,admin_pipe)):
                        try:message=pipe.recv_bytes(MAX_MESSAGE)
                        except (EOFError,OSError):return
                        if pipe is read_pipe:
                            reply=domain_operation(message,legacy,cycle,point,report);stop=False
                        else:reply,stop=common.respond(message,False,legacy,report)
                        pipe.send_bytes(reply)
                        if stop:running=False;break
            finally:cycle.close()
    finally:read_pipe.close();admin_pipe.close()

class Worker(GroupWorker):
    def __init__(self,inputs,base,raw,tip,legacy_tip,mode):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,ats=ctx.Pipe()
        self.read=DomainReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,base,raw,tip,mode,rs,ats))
        self.process.start();rs.close();ats.close()
        self.ready=None;self.confirmed=False;self.reservation=legacy_tip;self.pgid=self.process.pid

class Owner(RecoveryOwner):
    """Trusted stopped owner. Proposal creation is not an adoption."""
    def __init__(self,inputs,authority,mode='direct'):
        need(type(mode) is str and mode in MODES,'boot_mode')
        super().__init__(inputs,LegacyProjection(authority))
        self.authority=authority;self._mode=mode;self._selected_tip=None
    def prepare_policy(self,active,revoked):
        self.stopped()
        return self.authority.generate(active,revoked)
    def adopt_policy(self,proposal,*,fixture_cut=None):
        self.stopped()
        return self.authority.append(EVENT,proposal,fixture_cut=fixture_cut)
    def start(self):
        self.stopped()
        _,s=self.authority.checked()
        self.authority.append('boot',dict(incarnation=s.boots+1))
        raw,s=self.authority.checked();tip=self.authority.tip
        w=Worker(self.inputs,self.authority.base,raw,tip,s.legacy_tip,self._mode);self.worker=w
        ready=w.observe_ready()
        old={k:v for k,v in ready.items() if k not in ('cycle','r5')}
        previous=None if self.last is None else {k:v for k,v in self.last.items() if k not in ('cycle','r5')}
        verify_report(old,self.log.domain,self.log.profile,s.legacy,s.legacy_tip,self._mode,previous)
        need(ready==combined_report(old,s,tip),'R5_worker_history_binding')
        need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
        w.confirmed=True;self._selected_tip=tip
        return w.read,ready
    def _check_selected(self):
        self.authority.checked()
        need(self._selected_tip==self.authority.tip,'unified_selected_tip')
    def stop(self):
        self._check_selected()
        r=super().stop();self._selected_tip=None;return r
    def recover_dead(self):
        self._check_selected();tip=self._selected_tip
        r=super().recover_dead();self._selected_tip=None
        return dict(**r,unified_tip=tip)
