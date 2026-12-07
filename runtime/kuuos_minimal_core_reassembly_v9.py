"""KuuOS reassembly v9: shared native entry and exact historical evidence.

Research integration candidate. Preserve each source path/obligation and the
native v0.1 transition/retained-tip contract. The catalog indexes original
ordinary files, not a second ledger. Historical bytes are not NativeTip,
read evidence, or launch capability. No arbitrary import or host execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from hashlib import sha256,sha1
from pathlib import Path,PurePosixPath
import copy,json

SCHEMA='kuuos_reassembly_v9_r8_catalog_v1'
PREFIX='research/minimal_core/'
SOURCE_ANCHOR='a2c93d8b84412da7375aff92a42f45e666a131d8'
SOURCE_TREE='10eeb3c40d0b8a992ee4e5f0f51dff7cd358cf5b'
MAIN='dce57c3ac431a4d6b27ebcad2e156bc770198515'
MAIN_TREE='66ad849656591a8b396ddf22c6d30a584d8ba5da'
HISTORY=PREFIX+'memoryos/evidence/adaptive-v1/history.json'
INVENTORY=PREFIX+'memoryos/data/r23/root-inventory.json'
R23_RECEIPT=PREFIX+'evidence/r23/independent-ci-47580801634-job-145864556067.json'
R23_RECEIPT_BLOB='603453a8fd2e7c673a9815a95665d4c85b7499a9'
DISTILL_RECEIPT=PREFIX+'memoryos/evidence/adaptive-v1/run_receipt.json'
DISTILL_RECEIPT_BLOB='f6a8c80d002eeb70ae80277b01ad44a8a8cab334'
def seal(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
class HistoricalMissing(ValueError):pass
class HistoricalConflict(ValueError):pass
def need(ok,msg):
    if not ok:raise HistoricalConflict(msg)
def safe(p):
    return type(p) is str and bool(p) and not p.startswith('/') and p==PurePosixPath(p).as_posix() and all(x not in ('.','..') for x in PurePosixPath(p).parts) and '\\' not in p
@dataclass(frozen=True)
class HistoricalBytes:
    kind:str
    name:str
    content_sha256:str
    source_identity:str
    data:bytes
    authority:bool=False

class ReassemblySession:
    """An externally pinned historical catalog beside the original native API.

    One path is one provenance-bearing member even if bytes are shared.
    No fallback to a different alias. Restore only the requested root;
    cache only original decoded templates through the existing R23 codec.
    """
    def __init__(self,repo,manifest,expected_sha256,*,budget=0):
        if expected_sha256 is None:raise HistoricalMissing('NO_DATA:retained_catalog_pin')
        need(type(manifest) is bytes and h(manifest)==expected_sha256,'catalog_pin')
        m=json.loads(manifest)
        need(seal(m)+b'\n'==manifest and m['schema']==SCHEMA,'catalog_schema')
        need(m['source_anchor']==SOURCE_ANCHOR and m['source_tree']==SOURCE_TREE and m['main_anchor']==MAIN and m['main_tree']==MAIN_TREE,'catalog_anchors')
        need(m['full_integration'] is False and m['production_authority'] is False and m['execution_permission'] is False,'catalog_scope')
        stages=m['stages'];need([x['stage'] for x in stages]==list(range(1,57)) and all(x['integration_status']=='HOLD' and x['authority'] is False for x in stages),'stage_obligations')
        need(len(m['remaining_obstructions'])==11 and [x['stage'] for x in stages if x['primary_source'] is None]==[24,25],'missing_originals')
        files=m['files'];objects=m['objects'];paths=[x[0] for x in files]
        need(paths==sorted(set(paths)) and all(safe(p) for p in paths),'catalog_paths')
        need([x[0] for x in objects]==sorted(set(x[0] for x in objects)) and all(type(x[2]) is int and x[2]>=0 for x in objects),'content_inventory')
        need(all(len(x)==3 and x[1] in ('100644','100755') and type(x[2]) is int and 0<=x[2]<len(objects) for x in files),'file_index')
        need({x[2] for x in files}==set(range(len(objects))),'unreferenced_content')
        self._repo=Path(repo).resolve(strict=True);self._pin=expected_sha256
        self._stages=tuple(stages);self._objects=tuple(tuple(x) for x in objects)
        self._files={p:(mode,i) for p,mode,i in files};self._obstructions=m['remaining_obstructions']
        need(type(budget) is int and 0<=budget<=16384,'template_budget')
        self._budget=budget;self._history=None;self._history_identity=None
    def stage(self,n):
        need(type(n) is int and 1<=n<=56,'stage_range')
        return copy.deepcopy(self._stages[n-1])
    def obstructions(self):return copy.deepcopy(self._obstructions)
    def member(self,path):
        if type(path) is not str or path not in self._files:raise HistoricalMissing('NO_DATA:unindexed_member')
        mode,i=self._files[path];want,oid,size=self._objects[i]
        p=self._repo/path
        try:
            q=p.resolve(strict=True)
            need(q==p and q.is_relative_to(self._repo) and q.is_file(),'unsafe_member:'+path)
            raw=q.read_bytes()
        except (FileNotFoundError,OSError) as ex:raise HistoricalMissing('NO_DATA:member:'+path) from ex
        need(len(raw)==size and h(raw)==want and blob(raw)==oid,'member_pin:'+path)
        return HistoricalBytes('source_member',path,want,h(seal([self._pin,path,mode,oid,want])),raw)
    def stage_member(self,n,path):
        s=self.stage(n)
        allowed=set(s['tracked_paths'])|{x['path'] for x in s['workflows']}
        if s['primary_source'] is not None:allowed.add(s['primary_source']['path'])
        if path not in allowed:raise HistoricalMissing('NO_DATA:stage_member')
        return self.member(path)
    def historical_root(self,key):
        if type(key) is not str:raise HistoricalMissing('NO_DATA:historical_root')
        if self._history is None:
            # Only fixed original modules are used, never module names
            # supplied by evidence or callers.
            from research.minimal_core.memoryos.lazy_history import History
            r23=self.member(R23_RECEIPT);distill=self.member(DISTILL_RECEIPT)
            need(blob(r23.data)==R23_RECEIPT_BLOB and blob(distill.data)==DISTILL_RECEIPT_BLOB,'original_memory_receipts')
            p=json.loads(r23.data)['artifact']['member_sha256']
            rec=json.loads(distill.data);b=self.member(HISTORY);inv=self.member(INVENTORY)
            need(b.content_sha256==rec['files']['history.json'] and inv.content_sha256==p['root-inventory.json'],'memory_source_pins')
            self._history=History(b.data,b.content_sha256,json.loads(inv.data),budget=self._budget)
            self._history_identity=h(seal([r23.source_identity,distill.source_identity,b.source_identity,inv.source_identity]))
        try:raw=self._history.restore(key)
        except self._history.codec.Missing as ex:raise HistoricalMissing('NO_DATA:historical_root:'+key) from ex
        return HistoricalBytes('historical_root',key,h(raw),h(seal([self._history_identity,key,h(raw)])),raw)
    def retire_memory(self):
        if self._history is not None:self._history.retire()
        self._history=None;self._history_identity=None
    def memory_status(self):
        return dict(active=self._history is not None,stats=None if self._history is None else self._history.report(),authority=False)
    def observe_native(self,os_name,root):
        from runtime.kuuos_minimal_core_v0_1 import observe_native
        return observe_native(os_name,root)
    def commit_native(self,os_name,root,event,*,expected_tip):
        # Do not reinterpret a historical record or automatically observe
        # a fresh tip after a failed check. Native v0.1 enforces its type.
        from runtime.kuuos_minimal_core_v0_1 import commit_native
        return commit_native(os_name,root,event,expected_tip=expected_tip)
