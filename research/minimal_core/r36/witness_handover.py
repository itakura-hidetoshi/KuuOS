"""R36 finite unanimous witness and joint handover fixture.

R35's process witnesses, projection and read boundary are reused verbatim.
The retained coordinator is a trust assumption, not a distributed consensus
protocol or durable membership authority. Exclusive control channels assumed.
"""
from contextlib import ExitStack, contextmanager
from dataclasses import dataclass
from pathlib import Path
from threading import RLock
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r35'))
from monotone_read import (ProcessWitness, ReadBoundary, validate_history,
    successor, Held, Missing, need, seal, sha, digest)

class WitnessGroup:
    def __init__(self,domain,labels=('a','b','c')):
        need(len(labels)==len(set(labels))==3 and all(type(x) is str and x for x in labels),'roster')
        self.domain=domain;self.lock=RLock();self.members={};self.retired=set()
        self.history=(domain.genesis(),);self.pending=None
        self.records=[seal(dict(domain=domain.identity,generation=0,
            parent=None,old=[],new=sorted(labels),configuration=sha(self.history[-1]),retired=[]))]
        try:
            for k in sorted(labels):self.members[k]=ProcessWitness(domain)
        except BaseException:
            self.close();raise
    @property
    def membership_tip(self):return sha(self.records[-1])
    @property
    def reader(self):return self
    def close(self):
        with self.lock:
            for w in self.members.values():w.close()
            self.members.clear()
    def __enter__(self):return self
    def __exit__(self,*args):self.close()

    @contextmanager
    def _pins(self):
        with ExitStack() as stack:
            need(len(self.members)==3,'roster_unavailable')
            histories={k:stack.enter_context(w.reader.pin()) for k,w in sorted(self.members.items())}
            for rows in histories.values():validate_history(self.domain,rows)
            yield histories

    @contextmanager
    def pin(self):
        with self.lock:
            if self.pending is not None:raise Held('HOLD:pending_witness_update')
            with self._pins() as rows:
                if any(h!=self.history for h in rows.values()):
                    raise Held('HOLD:witness_disagreement')
                yield self.history

    def advance(self,expected,contexts,revoked,*,fixture_interrupt_after=None):
        with self.lock:
            with self.pin() as old:
                if expected!=sha(old[-1]):raise Held('HOLD:stale_group_tip')
                self.pending=old+(successor(self.domain,old[-1],contexts,revoked),)
            return self.recover(fixture_interrupt_after=fixture_interrupt_after)

    def recover(self,*,fixture_interrupt_after=None):
        with self.lock:
            if self.pending is None:
                with self.pin():return 0
            old,new=self.history,self.pending
            validate_history(self.domain,new)
            need(new[:-1]==old,'pending_chain')
            with self._pins() as rows:
                if any(h not in (old,new) for h in rows.values()):
                    raise Held('HOLD:pending_fork')
                lagging=[k for k,h in rows.items() if h==old]
            q=validate_history(self.domain,new);count=0
            for k in lagging:
                tip=self.members[k].writer.advance(sha(old[-1]),q['contexts'],q['revoked'])
                need(tip==sha(new[-1]),'witness_append_identity');count+=1
                if fixture_interrupt_after==count:raise Held('HOLD:injected_partial_update')
            with self._pins() as rows:
                if any(h!=new for h in rows.values()):raise Held('HOLD:witness_disagreement')
                self.history=new;self.pending=None
            return count

    def rotate(self,old_id,new_id,expected_roster,*,fixture_interrupt_before_commit=False):
        with self.lock:
            need(type(new_id) is str and bool(new_id),'new_identity')
            if expected_roster!=self.membership_tip:raise Held('HOLD:stale_membership')
            need(old_id in self.members and new_id not in self.members and
                 new_id not in self.retired,'membership_identity')
            candidate=None;committed=False
            try:
                # All three old witnesses remain pinned while the new witness
                # independently replays the exact sequence, never just the tip.
                with self.pin() as old:
                    candidate=ProcessWitness(self.domain)
                    for i in range(1,len(old)):
                        q=validate_history(self.domain,old[:i+1])
                        need(candidate.writer.advance(sha(old[i-1]),q['contexts'],q['revoked'])==sha(old[i]),'handover_replay')
                    with candidate.reader.pin() as copied:
                        need(copied==old,'handover_history')
                        if fixture_interrupt_before_commit:raise Held('HOLD:injected_handover_interruption')
                        former=self.members[old_id]
                        before=sorted(self.members);after=sorted((set(before)-{old_id})|{new_id})
                        need(len(set(before)&set(after))==2,'handover_overlap')
                        record=seal(dict(domain=self.domain.identity,generation=len(self.records),
                            parent=self.membership_tip,old=before,new=after,
                            configuration=sha(old[-1]),retired=sorted(self.retired|{old_id})))
                        self.members={k:w for k,w in self.members.items() if k!=old_id}
                        self.members[new_id]=candidate;self.retired.add(old_id)
                        self.records.append(record);committed=True
                # Pins released before closing the old process. The membership
                # has already changed; a shutdown failure must not revive it.
                former.close()
                return self.membership_tip
            finally:
                if candidate is not None and not committed:candidate.close()

@dataclass(frozen=True)
class GroupEvidence:
    membership: str
    inner: object

class GroupRead:
    def __init__(self,auth,paths,projection,group):
        self.group=group
        self.boundary=ReadBoundary(auth,paths,projection,group.reader)
    def revalidate(self,key):
        with self.group.lock:
            return GroupEvidence(self.group.membership_tip,self.boundary.revalidate(key))
    def read(self,key,evidence):
        with self.group.lock:
            if type(evidence) is not GroupEvidence or evidence.membership!=self.group.membership_tip:
                raise Held('HOLD:stale_membership_evidence')
            return self.boundary.read(key,evidence.inner)
