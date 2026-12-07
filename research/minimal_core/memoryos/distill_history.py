"""R23 byte-exact representation distillation, not causal quotienting.

Dictionary ids refer to content only; original root and object digests and
the separately pinned provenance graph remain untouched.
"""
import json
from collections import Counter
from .inputs import seal,h,need
from research.minimal_core.r23 import memory_image as mi

def raw(x):return seal(x)+b'\n'
def walk(x,f):
    v=f(x)
    if v is not x:return v
    if type(x) is dict:return {k:walk(y,f) for k,y in x.items()}
    if type(x) is list:return [walk(y,f) for y in x]
    return x
def enc_refs(image):
    hashes=sorted(image['objects']);ids={v:i for i,v in enumerate(hashes)}
    def f(x):
        if type(x) is dict:
            need('@r' not in x and '@s' not in x,'reserved_key')
            if mi.MARK in x:
                need(set(x)=={mi.MARK} and x[mi.MARK] in ids,'source_reference')
                return {'@r':ids[x[mi.MARK]]}
        return x
    return dict(schema='r23_ref_index_v1',hashes=hashes,roots=walk(image['roots'],f),objects=[walk(image['objects'][k],f) for k in hashes])
def enc_strings(index,threshold):
    counts=Counter()
    def scan(x):
        if type(x) is str and len(x)>=threshold:counts[x]+=1
        return x
    walk(index,scan)
    # Include a dictionary only where a short marker can plausibly save bytes.
    words=sorted(x for x,n in counts.items() if n>=2)
    ids={s:i for i,s in enumerate(words)}
    return dict(schema='r23_ref_string_v1',threshold=threshold,strings=words,body=walk(index,lambda x:{'@s':ids[x]} if type(x) is str and x in ids else x))
def at(xs,i):
    need(type(i) is int and 0<=i<len(xs),'index_range');return xs[i]
def restore(b,pin,original_pin):
    need(h(b)==pin,'capsule_hash');z=json.loads(b);need(raw(z)==b,'canonical_encoding')
    if z['schema']=='r23_ref_string_v1':
        words=z['strings'];need(words==sorted(set(words)),'string_table')
        def f(x):
            if type(x) is dict and '@s' in x:
                need(set(x)=={'@s'},'string_schema');return at(words,x['@s'])
            return x
        z=walk(z['body'],f)
    if z['schema']=='r23_original_v1':image=z['image']
    else:
        need(z['schema']=='r23_ref_index_v1','schema');hashes=z['hashes']
        need(hashes==sorted(set(hashes)) and len(hashes)==len(z['objects']),'object_index')
        def f(x):
            if type(x) is dict and '@r' in x:
                need(set(x)=={'@r'},'ref_schema');return {mi.MARK:at(hashes,x['@r'])}
            return x
        image=dict(version='r23_exact_memory_image_v1',roots=walk(z['roots'],f),objects={k:walk(v,f) for k,v in zip(hashes,z['objects'],strict=True)})
    need(h(raw(image))==original_pin,'original_image_pin')
    return image
def distill(original,root_inventory):
    image=json.loads(original);need(raw(image)==original and image['version']=='r23_exact_memory_image_v1','image_schema')
    need(set(image)=={'version','roots','objects'} and set(image['roots'])==set(root_inventory),'root_inventory')
    pin=h(original);i=enc_refs(image);options={'original':dict(schema='r23_original_v1',image=image),'ref_index':i}
    for t in (8,16,32,64):options['ref_strings_'+str(t)]=enc_strings(i,t)
    audit={};passed={}
    for name,v in options.items():
        b=raw(v);z=restore(b,h(b),pin)
        need(z==image,'image_roundtrip')
        need(all(h(mi.unpack(z,k,r['sha256']))==r['sha256'] for k,r in root_inventory.items()),'root_roundtrip')
        audit[name]=dict(bytes=len(b),roots=len(root_inventory),exact=True);passed[name]=b
    key=min(passed,key=lambda x:(len(passed[x]),x));b=passed[key]
    faults=[]
    for name,p,op in [('changed_bytes',b+b' ',pin),('wrong_original_pin',b,'0'*64)]:
        try:restore(p,h(b),op)
        except ValueError:faults.append(name)
        else:raise ValueError('fault_accepted:'+name)
    bad=json.loads(b)
    if bad['schema']=='r23_ref_string_v1':
        bad['strings'][0]='changed'
    elif bad['schema']=='r23_ref_index_v1':bad['hashes'][0]='0'*64
    else:bad['image']['version']='wrong'
    p=raw(bad)
    try:restore(p,h(p),pin)
    except (ValueError,KeyError,TypeError,IndexError):faults.append('rehashed_content_change')
    else:raise ValueError('fault_accepted:rehashed_content_change')
    return b,dict(schema='R23_REVERSIBLE_DISTILLATION_V1',source_bytes=len(original),stored_bytes=len(b),selected=key,sha256=h(b),original_sha256=pin,objects=len(image['objects']),root_count=len(root_inventory),candidate_audit=audit,faults=faults,authority=False)
