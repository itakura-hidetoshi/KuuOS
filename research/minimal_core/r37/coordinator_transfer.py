"""R37 controlled coordinator transfer with a retained fencing boundary.

R36 and R35 remain unchanged. One same-process trusted fence serializes
all exposed coordinator ports. This is not a distributed or durable
fencing service; exclusive raw witness endpoints remain an assumption.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
from threading import RLock
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r36'))
from witness_handover import WitnessGroup, GroupRead, Held, need, seal, sha, validate_history

def state_image(group):
    """Canonical full transfer image; not an independent authorization."""
    need(group.pending is None,'pending_transfer')
    validate_history(group.domain,group.history)
    return seal(dict(domain=group.domain.identity,
        history=[json.loads(x) for x in group.history],
        membership=[json.loads(x) for x in group.records],
        active=sorted(group.members),retired=sorted(group.retired)))

def adopt_group(old,image):
    # No constructor/genesis provisioning and no new witness process.
    # Transfer the existing authenticated process endpoints under the fence.
    new=WitnessGroup.__new__(WitnessGroup)
    new.domain=old.domain;new.lock=RLock()
    new.members=dict(old.members);new.retired=set(old.retired)
    new.history=tuple(old.history);new.pending=None
    new.records=list(old.records)
    need(state_image(new)==image,'handover_state_image')
    return new

@dataclass(frozen=True)
class AdvanceRequest:
    term: str
    membership: str
    checkpoint: str
    payload: bytes

@dataclass(frozen=True)
class TermEvidence:
    term: str
    inner: object

class CoordinatorFence:
    """Fixture-owned retained lock, active capability, and transfer records.

    No old controller can invoke a port after a successful transfer. This
    does not revoke raw IPC access outside the fixture or survive loss of
    the retained fence. Tokens are process-local opaque objects.
    """
    def __init__(self,domain,name='coordinator-0'):
        need(type(name) is str and bool(name),'coordinator_identity')
        self.lock=RLock();self.busy=False;self.closed=False
        self._group=WitnessGroup(domain);self._token=object()
        self.name=name;self.retired=set()
        image=state_image(self._group)
        self.records=[seal(dict(domain=domain.identity,generation=0,parent=None,
            old=None,new=name,state=sha(image),retired=[]))]
        self.images=[image]
    @property
    def tip(self):return sha(self.records[-1])
    def controller(self):
        # Fixture owner, not an API available to retired controllers.
        with self.lock:
            need(not self.closed,'fence_closed')
            return Controller(self,self._token)
    @contextmanager
    def use(self,token):
        with self.lock:
            if self.closed or token is not self._token:
                raise Held('HOLD:inactive_coordinator')
            if self.busy:raise Held('HOLD:fence_busy')
            self.busy=True
            try:yield self._group
            finally:self.busy=False
    def close(self):
        with self.lock:
            if self.busy:raise Held('HOLD:fence_busy')
            if not self.closed:
                self.closed=True;self._token=None;self._group.close()
    def __enter__(self):return self
    def __exit__(self,*args):self.close()

class ReaderPort:
    def __init__(self,fence,token):self._fence=fence;self._token=token
    @contextmanager
    def pin(self):
        with self._fence.use(self._token) as group:
            with group.pin() as rows:yield rows

class Controller:
    def __init__(self,fence,token):self._fence=fence;self._token=token
    @property
    def reader(self):return ReaderPort(self._fence,self._token)
    def checkpoint(self):
        with self._fence.use(self._token) as group:
            with group.pin():
                return self._fence.tip,sha(state_image(group))
    def prepare(self,contexts,revoked):
        with self._fence.use(self._token) as group:
            with group.pin() as rows:
                return AdvanceRequest(self._fence.tip,group.membership_tip,
                    sha(rows[-1]),seal(dict(contexts=contexts,revoked=revoked)))
    def submit(self,request,*,fixture_interrupt_after=None):
        with self._fence.use(self._token) as group:
            need(type(request) is AdvanceRequest,'request_schema')
            if request.term!=self._fence.tip:raise Held('HOLD:stale_coordinator_request')
            if request.membership!=group.membership_tip:raise Held('HOLD:stale_membership_request')
            body=json.loads(request.payload)
            need(type(body) is dict and set(body)=={'contexts','revoked'} and
                 seal(body)==request.payload,'request_payload')
            return group.advance(request.checkpoint,body['contexts'],body['revoked'],
                                 fixture_interrupt_after=fixture_interrupt_after)
    def recover(self):
        with self._fence.use(self._token) as group:return group.recover()
    def rotate_member(self,old,new,expected):
        with self._fence.use(self._token) as group:return group.rotate(old,new,expected)
    def handover(self,new_name,expected_term,expected_state,*,fixture_interrupt=False):
        f=self._fence
        with f.use(self._token) as old:
            if expected_term!=f.tip:raise Held('HOLD:stale_coordinator_tip')
            need(type(new_name) is str and bool(new_name) and
                 new_name!=f.name and new_name not in f.retired,'coordinator_identity')
            committed=False
            try:
                with old.pin() as rows:
                    image=state_image(old)
                    if expected_state!=sha(image):raise Held('HOLD:stale_transfer_state')
                    candidate=adopt_group(old,image)
                    need(candidate.history==rows and
                         all(candidate.members[k] is w for k,w in old.members.items()),
                         'endpoint_transfer')
                    if fixture_interrupt:raise Held('HOLD:injected_transfer_interruption')
                    record=seal(dict(domain=old.domain.identity,generation=len(f.records),
                        parent=f.tip,old=f.name,new=new_name,state=sha(image),
                        retired=sorted(f.retired|{f.name})))
                    # Commit while the exact old witness histories are pinned.
                    # Never close the transferred endpoints.
                    token=object()
                    f.records.append(record);f.images.append(image)
                    f.retired.add(f.name);f.name=new_name
                    f._group=candidate;f._token=token;committed=True
                return Controller(f,token)
            finally:
                if committed:old.members.clear()

class CoordinatorRead:
    """Read evidence is bound to current term + R36 roster + R35 epoch."""
    def __init__(self,auth,paths,projection,controller):
        self.auth=auth;self.paths=paths;self.projection=projection
        self._fence=controller._fence;self._token=controller._token
    def revalidate(self,key):
        with self._fence.use(self._token) as group:
            return TermEvidence(self._fence.tip,
                GroupRead(self.auth,self.paths,self.projection,group).revalidate(key))
    def read(self,key,evidence):
        with self._fence.use(self._token) as group:
            if type(evidence) is not TermEvidence or evidence.term!=self._fence.tip:
                raise Held('HOLD:stale_coordinator_evidence')
            return GroupRead(self.auth,self.paths,self.projection,group).read(key,evidence.inner)
