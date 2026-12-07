"""Exact reversible R32 catalog encoding. Not a new runtime or authority."""
import json,hashlib,sys
from pathlib import Path
from itertools import product,combinations

def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def raw(x):return seal(x)+b'\n'
def h(x):return hashlib.sha256(x).hexdigest()
def need(x,m):
    if not x:raise ValueError(m)
def inventory(files):return {k:h(v) for k,v in sorted(files.items())}
def sparse(v):
    need(len(v)==21 and all(type(x) is int for x in v),'vector')
    return [[i,x] for i,x in enumerate(v) if x]
def dense(v):
    a=[0]*21;prev=-1
    for i,x in v:
        need(type(i) is int and prev<i<21 and type(x) is int and x!=0,'sparse_vector');a[i]=x;prev=i
    return a

def restore(b,pin,inv_pin):
    need(h(b)==pin,'capsule_hash');c=json.loads(b)
    need(raw(c)==b and c['schema']=='r32_reversible_grid_v1' and c['authority'] is False,'capsule_schema')
    need(c['inventory_sha256']==inv_pin,'external_inventory_pin')
    enc=c['encoding'];common=c['common'];roots=c['roots'];modes=c['modes']
    need(roots==list(range(9)) and set(modes)=={'coarse','exact'} and common['authority'] is False,'manifest_grid')
    if enc=='grid_objects':exact,coarse=c['exact'],c['coarse']
    else:
        labels=c['labels'];need(labels==sorted(set(labels)) and len(labels)==93,'labels');need(len(c['words'])==len(labels),'words');exact=dict(zip(labels,c['words'],strict=True))
        a=c['active'];dec=c['decoder'];idx=c['row_index'];need(a==['abelian','trace'] and len(idx)==len(labels),'active')
        if enc=='grid_sparse':dec=[[dense(v),p,p,t] for v,p,t in dec]
        else:need(enc=='grid_index','encoding')
        need(all(type(i) is int and 0<=i<len(dec) for i in idx),'row_index')
        coarse=dict(active=a,decoder=dec,rows={k:[dec[i][0],dec[i][3]] for k,i in zip(labels,idx,strict=True)})
    objs={'exact':exact,'coarse':coarse};files={}
    for m,o in objs.items():
        key=h(seal(o));need(key==modes[m],'object_digest');files['objects/'+key+'.json']=raw(o)
    for r,m in product(roots,sorted(modes)):
        v={**common,'root':r,'mode':m,'data':modes[m]};files['manifests/'+h(seal(v))+'.json']=raw(v)
    need(len(files)==20 and h(seal(inventory(files)))==inv_pin,'inventory');return files

def distill(source):
    files={str(p.relative_to(source)):p.read_bytes() for p in sorted(source.rglob('*.json'))};need(len(files)==20,'source_members')
    vals={k:json.loads(v) for k,v in files.items()};need(all(raw(vals[k])==v for k,v in files.items()),'source_canonical')
    mans=[v for k,v in vals.items() if k.startswith('manifests/')];objs=[v for k,v in vals.items() if k.startswith('objects/')];need(len(mans)==18 and len(objs)==2,'source_shape')
    common={k:v for k,v in mans[0].items() if k not in ('root','mode','data')};need(common['authority'] is False,'authority')
    modes={m['mode']:m['data'] for m in mans};need(set(modes)=={'coarse','exact'} and {(m['root'],m['mode']) for m in mans}==set(product(range(9),modes)),'grid_complete')
    need(all(m==dict(common,root=m['root'],mode=m['mode'],data=modes[m['mode']]) for m in mans),'grid_identity')
    byhash={h(seal(o)):o for o in objs};exact=byhash[modes['exact']];coarse=byhash[modes['coarse']];labels=sorted(exact);need(labels==sorted(coarse['rows']) and len(labels)==93,'label_identity')
    inv_pin=h(seal(inventory(files)));base=dict(schema='r32_reversible_grid_v1',common=common,roots=list(range(9)),modes=modes,inventory_sha256=inv_pin,authority=False)
    dec=coarse['decoder'];need(coarse['active']==['abelian','trace'],'support');need(all(p==q for _,p,q,_ in dec),'duplicate_sensor')
    table={seal([v,t]):i for i,(v,p,q,t) in enumerate(dec)};need(len(table)==len(dec),'decoder_function')
    idx=[table[seal(coarse['rows'][k])] for k in labels]
    common_data=dict(base,labels=labels,words=[exact[k] for k in labels],active=coarse['active'],row_index=idx)
    options={'grid_objects':dict(base,encoding='grid_objects',exact=exact,coarse=coarse),'grid_index':dict(common_data,encoding='grid_index',decoder=dec),'grid_sparse':dict(common_data,encoding='grid_sparse',decoder=[[sparse(v),p,t] for v,p,q,t in dec])}
    audits={}
    for name,obj in options.items():
        b=raw(obj);need(restore(b,h(b),inv_pin)==files,'candidate_roundtrip:'+name);audits[name]={'bytes':len(b),'restored':20,'accepted':True}
    selected=min(audits,key=lambda n:(audits[n]['bytes'],n));b=raw(options[selected]);need(restore(b,h(b),inv_pin)==files,'selected_roundtrip')
    faults=[]
    def refuse(name,x,pin,ip):
        try:restore(x,pin,ip)
        except (ValueError,KeyError,TypeError,IndexError):faults.append(name)
        else:raise ValueError('fault_accepted:'+name)
    refuse('tampered_bytes',b+b' ',h(b),inv_pin);refuse('wrong_external_inventory',b,h(b),'0'*64)
    for name,change in [('authority_injection',{'authority':True}),('missing_root',{'roots':list(range(8))}),('wrong_mode_binding',{'modes':dict(modes,exact=modes['coarse'])}),('changed_exact_word',{'words':[[]]*93})]:
        x=raw(dict(options[selected],**change));refuse(name,x,h(x),inv_pin)
    need({k:(source/k).read_bytes() for k in files}==files,'source_unchanged')
    return b,dict(schema='R32_GRID_DISTILLATION_V1',source_bytes=sum(map(len,files.values())),selected=selected,candidate_audit=audits,capsule_bytes=len(b),capsule_sha256=h(b),inventory_sha256=inv_pin,restored_files=len(files),faults=faults,authority=False,original_deleted=False,scope='reversible finite R32 catalog; no new production or native geometry proof')

def main():
    b,report=distill(Path(sys.argv[1]));out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=False);(out/'catalog.json').write_bytes(b);(out/'report.json').write_bytes(raw(report));print(json.dumps(report,indent=2))
if __name__=='__main__':main()
