"""R42 scoped profile retirement using the unchanged R22 lifecycle.

Targets are logical ingress identities, not imported modules or source
files. The R41 successor still depends on old modules. The retained tip,
fixture keys and private process state are trusted. No live cutover.
"""
from pathlib import Path
from contextlib import contextmanager
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r41'))
from read_kernel import ReadKernel
from coordinator_transfer import CoordinatorRead
from stream_read import StreamRead
from immediate_observation import observe_now
from terminal_read import core
from bound_archive import need,seal,sha

OPS=('scalar_validate','scalar_read','batch_validate','batch_read','immediate')
BASE=Path('research/minimal_core')

def profile_identities(repo):
    repo=Path(repo)
    source={k:sha((repo/BASE/p).read_bytes()) for k,p in (
        ('scalar','r37/coordinator_transfer.py'),('batch','r39/stream_read.py'),
        ('immediate','r40/immediate_observation.py'),('kernel','r41/read_kernel.py'))}
    old=[]
    for name,ops in [('scalar',OPS[:2]),('batch',OPS[2:4]),('immediate',OPS[4:])]:
        body=dict(contract=name,operations=list(ops),source_sha256=source[name],
                  execution_permission=False,authority_granted=False)
        old.append(dict(path='profile:r42/legacy/'+name,sha256=sha(seal(body)),
                        kind='logical_ingress_profile',**body))
    body=dict(contract='shared_read_kernel',operations=list(OPS),source_sha256=source['kernel'],
              execution_permission=False,authority_granted=False)
    new=dict(path='profile:r42/successor/read_kernel',sha256=sha(seal(body)),
             kind='logical_ingress_profile',**body)
    return old,new,source

class ScopedSelector:
    """An isolated read-only dispatch experiment over a fixed R22 ledger.

    Lifecycle and calls share the ledger transaction lock. A current
    external tip supplied by the trusted fixture is mandatory for every
    call. No cached success, self-selected expected tip or missing-data
    fallback. R22's select methods themselves confer no execution rights.
    """
    def __init__(self,store,auth,paths,projection,controller,old,new):
        need(store.b['old_targets']==old and store.b['successor_entries']==[new],
             'selector_basis')
        self.store=store;self.old=old;self.new=new
        self._kernel=ReadKernel(auth,paths,projection,controller)
        self._scalar=CoordinatorRead(auth,paths,projection,controller)
        self._batch=StreamRead(auth,paths,projection,controller)

    @contextmanager
    def _state(self,expected_tip):
        need(type(expected_tip) is str and core.hex64(expected_tip),'trusted_tip_required')
        with self.store.tx() as db:
            state,tip,_,_=self.store.replay(db)
            need(tip==expected_tip,'external_checkpoint_mismatch')
            yield state

    def legacy(self,expected_tip,profile,lease,op,*args):
        with self._state(expected_tip) as state:
            need(state['phase'] in ('ACTIVE','FADE'),'old_ingress_closed')
            need(profile in self.old and state['leases'].get(lease)==profile,
                 'old_lease_binding')
            need(op in profile['operations'],'profile_contract')
            if op=='scalar_validate':return self._scalar.revalidate(*args)
            if op=='scalar_read':return self._scalar.read(*args)
            if op=='batch_validate':return self._batch.revalidate(*args)
            if op=='batch_read':return self._batch.read(*args)
            if op=='immediate':return observe_now(self._batch,*args)
            raise ValueError('unknown_operation')

    def successor(self,expected_tip,profile,op,*args):
        with self._state(expected_tip) as state:
            need(state['phase'] in ('OBSERVED','GRAVE') and state['successor_selected'] is True,
                 'successor_not_selected')
            need(profile==self.new and op in OPS,'successor_profile')
            return getattr(self._kernel,op)(*args)

    def diagnostic(self,expected_tip,profile,op,*args):
        with self._state(expected_tip) as state:
            need(state['phase'] in ('QUARANTINE','ALERT','OBSERVED'),'diagnostic_not_available')
            need(profile==self.new and op in OPS,'successor_profile')
            return getattr(self._kernel,op)(*args)
