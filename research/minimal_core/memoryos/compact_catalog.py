"""R32 independently recoverable, mode-local catalog; retain original semantics.

Reuse Model.read/proposal/commit/guard unchanged. Only storage and cold open
are specialized. No production authority or implicit promotion of a view.
"""
import json
from collections import Counter
from itertools import product,permutations
from pathlib import Path
from . import r32,distill_grid as grid
from .inputs import h,seal

def raw(o):return seal(o)+b'\n'
def need(ok,why):r32.need(ok,why)
def labels():return sorted([f'pair/{i}/{j}' for i,j in product(range(9),repeat=2)]+[f'face/{i}' for i in range(9)]+['defect','commutator','commutator_cube'])
PERMS=list(permutations(range(3)))
def intern(seq):
    table=[];ids={};indexes=[]
    for v in seq:
        k=seal(v)
        if k not in ids:ids[k]=len(table);table.append(v)
        indexes.append(ids[k])
    return table,indexes
def at(xs,i):
    need(type(i) is int and 0<=i<len(xs),'index_range')
    return xs[i]
def decode(mode,part):
    fmt=part['encoding'];ls=labels()
    if mode=='exact':
        if fmt=='words':ws=part['words']
        elif fmt=='word_table':ws=[at(part['table'],i) for i in part['index']]
        else:raise r32.Invalid('encoding')
        need(len(ws)==len(ls),'word_count')
        return dict(zip(ls,ws,strict=True))
    need(mode=='coarse','mode')
    idx=part['index']
    if fmt=='dense':dec=part['decoder']
    elif fmt=='sparse':dec=[[grid.dense(v),p,p,t] for v,p,t in part['decoder']]
    elif fmt in ('perm_code','factored'):
        dec=[]
        for v,i in part['decoder']:
            vec=grid.dense(at(part['vectors'],v) if fmt=='factored' else v)
            p=list(at(PERMS,i));dec.append([vec,p,p,sum(j==x for j,x in enumerate(p))])
    else:raise r32.Invalid('encoding')
    need(len(idx)==len(ls),'row_count')
    return dict(active=['abelian','trace'],decoder=dec,rows={k:[at(dec,i)[0],at(dec,i)[3]] for k,i in zip(ls,idx,strict=True)})

def candidates(mode,o):
    ls=labels()
    if mode=='exact':
        need(list(o)==ls,'exact_labels')
        ws=list(o.values());tab,ix=intern(ws)
        return [dict(encoding='words',words=ws),dict(encoding='word_table',table=tab,index=ix)]
    need(o['active']==['abelian','trace'] and list(o['rows'])==ls,'coarse_labels')
    d=o['decoder'];need(all(p==q for v,p,q,t in d),'duplicate_sensor')
    lookup={seal([v,t]):i for i,(v,p,q,t) in enumerate(d)}
    need(len(lookup)==len(d),'decoder_function')
    ix=[lookup[seal(o['rows'][k])] for k in ls]
    sparse=[grid.sparse(v) for v,p,q,t in d]
    result=[dict(encoding='dense',decoder=d,index=ix),dict(encoding='sparse',decoder=[[v,p,t] for v,(_,p,q,t) in zip(sparse,d,strict=True)],index=ix)]
    if all(tuple(p) in PERMS and t==sum(j==x for j,x in enumerate(p)) for _,p,q,t in d):
        ps=[PERMS.index(tuple(p)) for _,p,q,t in d]
        result.append(dict(encoding='perm_code',decoder=[[v,p] for v,p in zip(sparse,ps,strict=True)],index=ix))
        vs,vi=intern(sparse);result.append(dict(encoding='factored',vectors=vs,decoder=[[v,p] for v,p in zip(vi,ps,strict=True)],index=ix))
    return result

def compile_catalog(old,pin,inv_pin,expected,out):
    old_files=grid.restore(old,pin,inv_pin)
    need(grid.inventory(old_files)==expected,'external_file_inventory')
    c=json.loads(old);out=Path(out);out.mkdir(parents=True,exist_ok=False)
    parts={};audit={}
    for mode in sorted(c['modes']):
        p=c['modes'][mode];o=json.loads(old_files['objects/'+p+'.json']);poss=[]
        for part in candidates(mode,o):
            b=raw(part);decoded=decode(mode,json.loads(b))
            ok=raw(decoded)==raw(o)
            poss.append((part,b,ok))
        accepted=[(x,b) for x,b,ok in poss if ok]
        need(bool(accepted),'no_exact_candidate')
        part,b=min(accepted,key=lambda p:(len(p[1]),p[0]['encoding']))
        (out/(mode+'.json')).write_bytes(b);parts[mode]=h(b)
        audit[mode]=dict(selected=part['encoding'],bytes=len(b),candidates=[dict(encoding=x['encoding'],bytes=len(b0),exact=ok) for x,b0,ok in poss])
    idx=dict(schema='r32_mode_local_v1',common=c['common'],roots=c['roots'],modes=c['modes'],parts=parts,inventory_sha256=inv_pin,authority=False)
    b=raw(idx);(out/'index.json').write_bytes(b)
    return dict(index_sha256=h(b),source_bytes=len(old),mode_bytes={m:audit[m]['bytes'] for m in audit},index_bytes=len(b),stored_bytes=len(b)+sum(x['bytes'] for x in audit.values()),audit=audit)

class Model(r32.Model):
    """Cold open is index-only. Each mode is fetched separately.
    Inherited semantic and authority checks remain the admission boundary.
    No memoized successful decision; every access rechecks the file bytes.
    """
    def __init__(self,e,directory,index_pin,expected):
        self.e=e;self.d=Path(directory);self.index_pin=index_pin;self.expected=dict(expected);self.io=Counter()
        self.catalog={};self.manifests={};self.anc=r32.ancestors(e.graph);self.fwd={n:r32.forward(e.graph,n) for n in e.graph};self.count=Counter()
        self.targets={m:tuple(v['active']) for m,v in e.r31['best'].items()}
        for m,a in self.targets.items():need(e.r1.table_for(e.rows,a,m)[0] is not None,'inexact_prior_support')
        self.idx=self._index()
        i=self.idx
        need(i['common']==dict(version='r32_view_v1',atlas=e.root,graph=e.graph_hash,prior_r31=r32.PINS['r31_local/normal_r2/r31_r2_result.json'],authority=False),'manifest_scope')
        for root,mode in product(i['roots'],sorted(i['modes'])):
            m=dict(i['common'],root=root,mode=mode,data=i['modes'][mode]);pin=h(seal(m))
            need(self.expected.get('manifests/'+pin+'.json')==h(raw(m)),'manifest_inventory')
            self.manifests[pin]=m;self.catalog[root,mode]=r32.View(root,mode,pin)
        need(set(self.expected)=={'manifests/'+p+'.json' for p in self.manifests}|{'objects/'+p+'.json' for p in i['modes'].values()},'external_inventory')
    def _file(self,name,pin):
        p=self.d/name
        if not p.is_file():raise r32.Missing('NO_DATA:'+name)
        need(not p.is_symlink(),'unsafe_file')
        try:b=p.read_bytes()
        except OSError as exc:raise r32.Missing('NO_DATA:'+name) from exc
        self.io[name+'_reads']+=1;self.io[name+'_bytes']+=len(b)
        need(h(b)==pin,'object_hash')
        try:o=json.loads(b)
        except (ValueError,UnicodeError) as exc:raise r32.Invalid('object_encoding') from exc
        need(raw(o)==b,'object_encoding')
        return o
    def _index(self):
        i=self._file('index.json',self.index_pin)
        need(i['schema']=='r32_mode_local_v1' and i['authority'] is False and i['roots']==list(range(9)) and set(i['modes'])==set(i['parts'])=={'coarse','exact'},'index_schema')
        need(i['inventory_sha256']==h(seal(self.expected)),'external_inventory_pin')
        return i
    def fetch(self,folder,pin):
        i=self._index()
        if folder=='manifests':
            if pin not in self.manifests:raise r32.Missing('NO_DATA:manifest')
            obj=self.manifests[pin]
        elif folder=='objects':
            ms=[m for m,p in i['modes'].items() if p==pin]
            if len(ms)!=1:raise r32.Missing('NO_DATA:object')
            mode=ms[0];part=self._file(mode+'.json',i['parts'][mode])
            try:obj=decode(mode,part)
            except (ValueError,KeyError,TypeError,IndexError) as exc:raise r32.Invalid('object_encoding') from exc
        else:raise r32.Missing('NO_DATA:folder')
        need(h(seal(obj))==pin and self.expected.get(folder+'/'+pin+'.json')==h(raw(obj)),'object_hash')
        return obj
