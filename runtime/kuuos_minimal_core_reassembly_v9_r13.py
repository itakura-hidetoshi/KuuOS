"""R13: opt-in host-local bound representation transaction.

Separate state and lock per trusted host session. Tickets are not read
credentials or authority. Rebind to an observed forward fixture scope
invalidates pending tickets; it does not revoke other live workers.
No production writeback or global atomicity claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from dataclasses import asdict,dataclass
from threading import Lock
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,need

def digest(v):return h(seal(v))

@dataclass(frozen=True)
class ViewTicket:
    generation:int
    root:int
    mode:str
    observation:bytes
    source:str
    proposals:tuple

class ScopedViewTransaction:
    def __init__(self,session,view,requests,port,ready):
        need(type(requests) is tuple and tuple(x[0] for x in requests)==tuple(range(920)),'bound_domain')
        self._session=session;self._view=view;self._requests=requests
        self._port=port;self._ready=deepcopy(ready)
        self._states=tuple(view.start(i,b,r) for i,b,r in requests)
        self._lock=Lock();self._generation=0;self._pending=None
    def _observe(self,root,mode):
        return self._session.observe_bound(self._port,self._ready,self._view,self._requests,root,mode)
    def _source(self):return digest([asdict(s) for s in self._states])
    def snapshot(self):
        with self._lock:return self._states
    def prepare(self,root,mode):
        with self._lock:
            need(self._pending is None,'pending_ticket')
            obs=self._observe(root,mode);rev=tuple(obs['revoked'])
            eligible=set(obs['view_accepted_indices'])
            need(len(eligible)+len(obs['view_held_indices'])==920 and not eligible.intersection(obs['view_held_indices']),'scope_partition')
            proposals=tuple((i,self._view.proposal(self._states[i],b,r,root,mode,rev)) for i,b,r in self._requests if i in eligible)
            t=ViewTicket(self._generation,root,mode,seal(obs),self._source(),proposals)
            self._pending=t
            return t
    def commit(self,ticket):
        with self._lock:
            if ticket is not self._pending or ticket is None:return 'HOLD:foreign_or_consumed_ticket',(),None
            self._pending=None
            if ticket.generation!=self._generation:return 'HOLD:scope_generation_changed',(),None
            if ticket.source!=self._source():return 'HOLD:source_changed',(),None
            obs=self._observe(ticket.root,ticket.mode)
            if seal(obs)!=ticket.observation:return 'HOLD:observation_changed',(),None
            rev=tuple(obs['revoked']);p=dict(ticket.proposals)
            need(set(p)==set(obs['view_accepted_indices']),'proposal_partition')
            staged=[];rows=[]
            for i,b,r in self._requests:
                s=self._states[i]
                if i in p:
                    v,status=self._view.commit(s,b,r,p[i],ticket.mode,rev)
                    if status not in ('ADOPTED_LOCAL_VIEW','NO_CHANGE'):return status,(),None
                else:v,status=s,'HOLD:revoked_dependency'
                need((v.index,v.binding_sha256,v.record_sha256,v.inner.origin)==(s.index,s.binding_sha256,s.record_sha256,s.inner.origin),'binding_identity')
                staged.append(v)
                rows.append(dict(index=i,source=digest(asdict(s)),result=digest(asdict(v)),status=status,revision=v.inner.revision,authority=False))
            after=self._observe(ticket.root,ticket.mode)
            if seal(after)!=ticket.observation:return 'HOLD:observation_changed',(),None
            self._states=tuple(staged)
            return 'COMMITTED_LOCAL',tuple(rows),after
    def transfer(self,port,ready,root,mode):
        with self._lock:
            # This is an explicit trusted-host rebind to a forward observed
            # fixture, not a globally synchronized worker policy update.
            old=self._ready;new=deepcopy(ready)
            need(new['term_records'][:len(old['term_records'])]==old['term_records'] and len(new['term_records'])>len(old['term_records']),'nonforward_term')
            need(new['policy_history'][:len(old['policy_history'])]==old['policy_history'] and set(old['state']['revoked'])<=set(new['state']['revoked']),'nonforward_policy')
            obs=self._session.observe_bound(port,new,self._view,self._requests,root,mode)
            self._port=port;self._ready=new;self._generation+=1
            return obs
