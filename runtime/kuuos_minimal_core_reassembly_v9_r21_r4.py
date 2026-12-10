"""R21 R4: one stopped, externally pinned, typed authority transcript.
R45 is a read-only deterministic projection; R46 retains append recovery,
R2 validates immutable checkpoint admission and R3/R52 do the real boot.
Finite fixture: one certified R2 successor, no live update or authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict, dataclass, replace
from pathlib import Path
import json, os
from bound_archive import Held, Missing, need, seal, sha
from bounded_service import fields
from restart_service import root, verify_log
from recovery_service import RecoveryLog, Intent
from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import (
    CycleInputs, Owner as CommonOwner, cycle_policy)

SCHEMA='r21-r4-stopped-typed-authority-v1'

def unified_root(domain,profile,base):
    need(type(base) is CycleInputs and base.anchor==base.genesis,'initial_cycle_anchor')
    cycle_policy(base,domain)
    return seal(dict(schema=SCHEMA,legacy_root=json.loads(root(domain,profile)),
        cycle_genesis=asdict(base.genesis),cycle_history_sha256=sha(base.history),
        cycle_history_tip=base.history_tip,cycle_profile=base.profile,
        archive=sha(base.archive),inventory=sha(base.inventory)))

@dataclass(frozen=True)
class State:
    lines: tuple
    legacy: bytes
    legacy_tip: str
    selected: CycleInputs
    boots: int
    transitions: int

def admit(domain,selected,data):
    fields(data,('previous','anchor'))
    need(data['previous']==selected.anchor.pin,'cycle_parent')
    fields(data['anchor'],('pin','sequence','parent','reservation','transcript_sha256'))
    a=Anchor(**data['anchor'])
    need(selected.anchor==selected.genesis and a.parent==selected.anchor.pin
         and type(a.sequence) is int and a.sequence==selected.anchor.sequence+1,
         'cycle_successor_only')
    candidate=replace(selected,anchor=a)
    old,plan=cycle_policy(selected,domain)
    new,new_plan=cycle_policy(candidate,domain)
    need(new.previous==old.identity() and new.epoch==old.epoch+1 and
         set(old.revoked)<set(new.revoked) and new.active==old.active and
         seal(plan)==seal(new_plan),'cycle_monotone_admission')
    return candidate

def verify(raw,domain,profile,base,tip):
    if tip is None:raise Missing('NO_DATA:retained_unified_tip')
    need(type(raw) is bytes and raw.endswith(b'\n'),'unified_encoding')
    lines=tuple(raw.splitlines())
    need(bool(lines) and raw==b'\n'.join(lines)+b'\n' and
         lines[0]==unified_root(domain,profile,base),'unified_root')
    need(sha(lines[-1])==tip,'unified_tip_mismatch')
    projected=[root(domain,profile)];selected=base;transitions=0
    for i,line in enumerate(lines[1:],1):
        q=json.loads(line);fields(q,('seq','parent','kind','data'))
        need(seal(q)==line and type(q['seq']) is int and q['seq']==i and
             q['parent']==sha(lines[i-1]),'unified_chain')
        k=q['kind'];d=q['data'];old=None
        if k in ('configure','boot'):old=(k,d)
        elif k=='cycle_accept':
            selected=admit(domain,selected,d);transitions+=1
        elif k=='configure_both':
            fields(d,('legacy','cycle'))
            selected=admit(domain,selected,d['cycle']);transitions+=1
            old=('configure',d['legacy'])
        else:raise Held('HOLD:unified_operation')
        if old is not None:
            projected.append(seal(dict(seq=len(projected),parent=sha(projected[-1]),
                                       kind=old[0],data=old[1])))
    legacy=b'\n'.join(projected)+b'\n';legacy_tip=sha(projected[-1])
    _,_,boots=verify_log(legacy,domain,profile,legacy_tip)
    return State(lines,legacy,legacy_tip,selected,boots,transitions)

class Authority(RecoveryLog):
    """One durable writer; R45 projection is never written as another log.
    Retain R46's Intent, append sequencing and fsync append primitive.
    Typed validation is extended here because R45 has a closed grammar.
    """
    def __init__(self,path,domain,profile,base):
        self.path=Path(path);self.domain=domain;self.profile=profile
        self.base=base;self.pending=None
        first=unified_root(domain,profile,base);self.tip=sha(first)
        with self.path.open('xb') as f:
            f.write(first+b'\n');f.flush();os.fsync(f.fileno())
        self.checked()
    @classmethod
    def reopen(cls,path,domain,profile,base,retained_tip):
        if retained_tip is None:raise Missing('NO_DATA:retained_unified_tip')
        a=cls.__new__(cls);a.path=Path(path);a.domain=domain;a.profile=profile
        a.base=base;a.pending=None;a.tip=retained_tip
        a.checked();return a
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
        # Same exact-prefix rule as R46, with the extended validator.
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

class LegacyProjection:
    """R3 receives the exact R45 view, never a second persistent writer."""
    def __init__(self,authority):
        self._authority=authority;self.domain=authority.domain;self.profile=authority.profile
    @property
    def tip(self):
        return self._authority.checked()[1].legacy_tip
    def checked(self):
        s=self._authority.checked()[1]
        return s.legacy,verify_log(s.legacy,self.domain,self.profile,s.legacy_tip)
    def append(self,kind,data):
        need(kind in ('boot','configure'),'legacy_projection_operation')
        self._authority.append(kind,data)
        return self.tip

class Owner(CommonOwner):
    """R3/R52 real worker with one retained typed authority owner.
    Host-side canonical-tip binding is scoped; no new wire authority.
    """
    def __init__(self,inputs,authority,mode='direct'):
        self.authority=authority;self._selected_tip=None
        super().__init__(inputs,authority.checked()[1].selected,LegacyProjection(authority),mode)
    def cycle_accept(self,previous,anchor):
        self.stopped();need(type(anchor) is Anchor,'anchor_type')
        return self.authority.append('cycle_accept',dict(previous=previous,anchor=asdict(anchor)))
    def configure_both(self,contexts,revoked,previous,anchor,*,fixture_cut=None):
        self.stopped();need(type(anchor) is Anchor,'anchor_type')
        data=dict(legacy=dict(contexts=contexts,revoked=revoked),
                  cycle=dict(previous=previous,anchor=asdict(anchor)))
        return self.authority.append('configure_both',data,fixture_cut=fixture_cut)
    def start(self):
        self.stopped();self._cycle=self.authority.checked()[1].selected
        port,ready=super().start()
        _,s=self.authority.checked()
        need(s.selected==self._cycle and ready['cycle']['anchor']==asdict(s.selected.anchor)
             and ready['transcript_tip']==s.legacy_tip and ready['incarnations']==s.boots,
             'unified_boot_binding')
        self._selected_tip=self.authority.tip
        return port,dict(worker=ready,unified_tip=self._selected_tip,
                         legacy_tip=s.legacy_tip,transitions=s.transitions,
                         execution_permission=False)
    def _check_selected(self):
        self.authority.checked()
        need(self._selected_tip==self.authority.tip,'unified_selected_tip')
    def stop(self):
        self._check_selected()
        ready=super().stop();self._selected_tip=None
        return ready
    def recover_dead(self):
        self._check_selected();tip=self._selected_tip
        record=super().recover_dead();self._selected_tip=None
        return dict(**record,unified_tip=tip)
