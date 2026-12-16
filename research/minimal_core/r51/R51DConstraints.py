"""Conditional generation assignments, not a full lineage certificate.
Requires authenticated replay, no rename/relink/inode recycling, single-link files,
serialized samples, same private mount throughout. Unknown order stays unknown.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from itertools import permutations
from collections import defaultdict,Counter
from math import prod
import json,zipfile,sys,hashlib

def check(ok,msg):
    if not ok:raise ValueError(msg)

def solve(events,count):
    # Every distinct inode already observed precedes a later still-linked
    # inode at the same name. An unlinked observation alone gives no order.
    observed=set()
    before=set()
    for i,linked in events:
        check(type(linked) is int and linked in (0,1),'flag')
        if linked:
            before.update((j,i) for j in observed if j!=i)
        observed.add(i)
    check(len(observed)==count and 1<count<=7,'coverage')
    orders=[p for p in permutations(sorted(observed)) if all(p.index(a)<p.index(b) for a,b in before)]
    check(orders,'inconsistent')
    return len(orders),[sorted(set(col)) for col in zip(*orders)]

def review(row,d):
    a=row['r50']['access']
    births=Counter();live=set();by=defaultdict(list);ids={};linked_ids=set()
    for t,p,op,k in d['events']:
        h=d['domain'][k]
        check(op in ('create','exclusive','remove','mkdir','open'),'operation')
        if op=='remove':live.discard(h)
        if op in ('create','exclusive') and h not in live:
            births[h]+=1;live.add(h)
    check(sorted(v for v in births.values() if v>1)==[2]*8+[6,7],'profile')
    for (h,i,p,m,n,s),flag in zip(a['samples'],a['linked'],strict=True):
        check(h in births and ids.setdefault(i,h)==h and type(flag) is int and flag in (0,1),'sample')
        check(not flag or s!='-','unstable')
        if s=='-':continue
        if flag:linked_ids.add(i)
        by[h].append((i,flag))
    out={}
    for h,count in births.items():
        if count>1:
            out[h]=solve(by[h],count)
    return dict(mode=row['mode'],stable_while_linked=len(linked_ids),
        candidate_assignments=prod(n for n,c in out.values()),
        singleton_positions=sum(len(v)==1 for n,c in out.values() for v in c),
        reused_linked=len({i for h in out for i,f in by[h] if f}),
        per_path=out,emit_ns=a['emit_cpu_ns'],batches=a['batches'],full_closure='HOLD')

def tests():
    check(solve([(2,0),(1,0)],2)[0]==2,'reverse')
    check(solve([(9,0),(4,1)],2)==(1,[[9],[4]]),'linked')
    check(solve([(1,1),(2,0)],2)[0]==2,'delayed')
    for data,key in [([(1,0)],'coverage'),([(1,1),(2,1),(1,1)],'inconsistent'),([(1,2),(2,0)],'flag')]:
        try:solve(data,2)
        except ValueError as e:check(str(e)==key,'reason')
        else:raise ValueError('corruption')
if __name__=='__main__':
    tests()
    for name in sys.argv[1:]:
        with zipfile.ZipFile(name) as z:
            check(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
            r=json.loads(z.read('resident.json'))
            check(r['head']=='8442e513c78d91a440014605cb7b1319f04ff8da' and r['main']=='37ce7a0a32d4ba4cff4b826d4202e1e32b2c9025' and r['stopped'] is True and r['production'] is False,'pin')
            check([x['mode'] for x in r['cycles']]==['normal','optimized'],'modes')
            for row in r['cycles']:
                raw=z.read('lineage-'+row['mode']+'.json')
                check(hashlib.sha256(raw).hexdigest()==row['lineage_sha256'],'lineage')
                check(row['r50']['access']==json.loads(z.read('r50-access-'+row['mode']+'.json')),'collector')
                print(json.dumps(review(row,json.loads(raw)),sort_keys=True))
