"""R20 bounded historical archive working-set boundary.
Reuse the original R23 codec and dependency residency engine. The host
retains the archive and root inventory pins; local scope is not a live read
credential, approval, or production authority. No effects or source deletion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from hashlib import sha256
import json
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import dependency_residency as dep

class Missing(ValueError):pass
class Conflict(ValueError):pass
class Held(ValueError):pass
def need(ok,k):
    if not ok:raise Conflict(k)
def h(b):return sha256(b).hexdigest()
def seal(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()

class ScopedArchiveSession:
    def __init__(self,archive,pin,inventory,inventory_pin):
        if pin is None or inventory_pin is None:raise Missing('NO_DATA:retained_pins')
        need(type(archive) is bytes and h(archive)==pin,'archive_pin')
        need(type(inventory) is bytes and h(inventory)==inventory_pin,'inventory_pin')
        x=json.loads(inventory)
        need(seal(x)+b'\n'==inventory and set(x)=={'roots','case_roots','case_parents','authority'} and x['authority'] is False,'inventory_schema')
        self._roots=x['roots'];self._cases=x['case_roots'];self._parents=x['case_parents']
        need(set(self._cases)==set(self._parents),'case_domain')
        flat=[r for n,rs in self._cases.items() for r in rs]
        need(len(flat)==len(set(flat)) and set(flat)==set(self._roots),'root_domain')
        need(all(k.startswith(n+'/') for n,rs in self._cases.items() for k in rs),'root_address')
        codec.affected(self._parents,set())
        self._archive=archive;self._pin=pin;self._active=set();self._revoked=set();self._reader=None
    def switch(self,active,plan):
        active=set(active)
        need(active<=set(self._cases) and all(set(self._parents[n])<=active for n in active),'context_not_closed')
        reader=dep.History(self._archive,self._pin,self._roots,budget=0);reader.configure(plan)
        self.retire()
        self._reader=reader;self._active=active
    def revoke(self,case):
        need(case in self._cases,'unknown_revocation')
        self._revoked.add(case)
    def require_route(self,source,target):
        if target not in self._parents or source not in self._parents:raise Missing('NO_DATA:route')
        need(self._parents[target]==[source],'cross_context_route')
        held=codec.affected(self._parents,self._revoked)
        if source in held or target in held:raise Held('HOLD:revoked_dependency')
        if source not in self._active or target not in self._active:raise Held('HOLD:inactive_context')
    def read(self,case,key):
        address=case+'/'+key
        if address not in self._roots:raise Missing('NO_DATA:root')
        if case in codec.affected(self._parents,self._revoked):raise Held('HOLD:revoked_dependency')
        if case not in self._active:raise Held('HOLD:inactive_context')
        if self._reader is None:raise Missing('NO_DATA:reader')
        try:raw=self._reader.restore(address)
        except codec.Missing as e:raise Missing(str(e)) from e
        except codec.Conflict as e:raise Conflict(str(e)) from e
        need(h(raw)==self._roots[address]['sha256'],'restored_root_pin')
        return raw
    def report(self):
        return {} if self._reader is None else self._reader.report()
    def retire(self):
        if self._reader is not None:
            self._reader.retire()
            need(self._reader.report()['resident_bytes']==0,'cache_not_retired')
        self._reader=None;self._active=set()
