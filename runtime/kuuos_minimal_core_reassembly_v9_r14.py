"""R14: scoped native organization paired with R13 view transaction.

Trusted local research coordinator only. Its input computation is the
fixed R31 adapter, with a live R11 gate, in the R14 probe. The native
provisional state is not published until R13 returns a successful local
commit. This is not external atomicity or global revocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from threading import Lock
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,need

@dataclass(frozen=True)
class NativeTicket:
    source_digest:str
    provisional:object
    receipts:tuple
    view_ticket:object

class NativeScopedCoordinator:
    def __init__(self,native_state,view_transaction):
        self._native=native_state
        self._views=view_transaction
        self._lock=Lock()
        self._pending=None
    def snapshot(self):
        with self._lock:return self._native,self._views.snapshot()
    def prepare(self,root,mode,compute):
        with self._lock:
            need(self._pending is None,'native_pending_ticket')
            old=self._native
            after,receipts,obs=compute(old)
            need(bool(receipts) and receipts[0]['source_digest']==old.digest and receipts[-1]['final_digest']==after.digest,'native_source_and_result')
            need(all(a['final_digest']==b['source_digest'] for a,b in zip(receipts,receipts[1:])),'native_receipt_chain')
            for r in receipts:
                need(h(seal({k:v for k,v in r.items() if k!='receipt_sha256'}))==r['receipt_sha256'],'native_receipt_digest')
                need(all(r[k] is False for k in ('authority_granted','host_state_write','writeback')),'native_nonpromotion')
            need(obs['root']==root and obs['mode']==mode and obs['authority'] is False and obs['execution_permission'] is False,'native_live_scope')
            final=receipts[-1]['status']
            need(all(r['status']=='ADOPTED' for r in receipts[:-1]),'native_bounded_prefix')
            if final=='ROLLED_BACK':
                need(len(receipts)==1 and after.digest==old.digest and receipts[-1]['source_restored'] is True,'native_rollback_source')
                return 'HOLD:native_rollback',None
            if final=='HOLD':
                need(after.digest==old.digest and not obs['view_accepted_indices'],'native_empty_hold')
            else:
                need(final=='NO_CHANGE' and bool(obs['view_accepted_indices']),'native_terminal_gate')
            view=self._views.prepare(root,mode)
            need(view.observation==seal(obs),'native_view_observation_binding')
            ticket=NativeTicket(old.digest,after,tuple(seal(r) for r in receipts),view)
            self._pending=ticket
            return 'PREPARED_LOCAL',ticket
    def commit(self,ticket):
        with self._lock:
            if ticket is None or ticket is not self._pending:return 'HOLD:foreign_or_consumed_native_ticket',(),None
            self._pending=None
            need(ticket.source_digest==self._native.digest,'native_source_changed')
            status,rows,obs=self._views.commit(ticket.view_ticket)
            if status!='COMMITTED_LOCAL':return status,(),None
            self._native=ticket.provisional
            return status,rows,obs
    def transfer(self,port,ready,root,mode):
        with self._lock:
            return self._views.transfer(port,ready,root,mode)
