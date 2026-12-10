"""Adaptive v2 R2: do not retain the old full Archive through a closure.

R34 authenticates the entire original domain first. Only the representation
of its exact read-only roots changes. The native R41 scope and all admission
checks remain unchanged. No production authority or global cache issuer.
"""
from .inputs import h,need
from .lazy_history import History,choose_budget

CAP=16384

class ResidentHistory(History):
    def reconfigure(self,budget):
        need(type(budget) is int and 0<=budget<=CAP,'resident_budget')
        self.budget=budget
        while self._cache and self._resident>budget:
            _,(_,n)=self._cache.popitem(last=False)
            self._resident-=n;self.stats['evictions']+=1
        need(self._resident<=budget,'resident_limit')
        self.stats['reconfigurations']+=1

def bind_nonretaining(legacy,history,archive_type):
    # The class methods capture neither legacy nor history. In R1, the
    # inner __init__ closed over legacy and prevented its collection.
    need(type(legacy) is archive_type,'legacy_archive_type')
    class Bound(archive_type):
        def restore(self,key):
            self.binding(key) # original unbound_object contract
            return self._history.restore(key)
    obj=Bound.__new__(Bound)
    obj.codec=legacy.codec
    for name in ('_graph_bytes','_inventory_bytes','_bindings','_tips','_successors','_memorials'):
        value=getattr(legacy,name)
        need(type(value) is bytes,'authenticated_metadata')
        setattr(obj,name,value)
    need({k:v['sha256'] for k,v in obj.inventory().items()}==history._root_pins,'history_root_binding')
    obj._history=history
    need(Bound.restore.__closure__ is None and '__init__' not in Bound.__dict__,'retained_legacy_closure')
    return obj

def adopt_authenticated(auth,b,pin,inv,original_pin,*,budget=0):
    from terminal_read import AuthenticatedArchive
    from bound_archive import Archive
    need(type(auth) is AuthenticatedArchive and type(auth.archive) is Archive,'actual_authenticated_archive')
    legacy=auth.archive
    need(h(legacy._image_bytes)==original_pin,'authenticated_original_pin')
    hist=ResidentHistory(b,pin,inv,budget=budget,original_codec=legacy.codec)
    need(all(hist.restore(k)==legacy.restore(k) for k in sorted(inv)),'all_roots_before_adoption')
    hist.retire()
    auth.archive=bind_nonretaining(legacy,hist,Archive)
    return hist

def propose_budget(factory,keys,expected):
    # An empty actual read domain requires no resident templates.
    keys=tuple(keys)
    if not keys:return 0, []
    return choose_budget(factory,keys*3,expected,CAP)
