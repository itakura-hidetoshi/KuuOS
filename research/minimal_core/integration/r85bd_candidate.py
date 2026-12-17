"""R85BD. Transport of votes on frozen paths and staged withdrawals."""
from collections import Counter
from functools import lru_cache
from itertools import product, permutations, combinations
from pathlib import Path
from time import process_time_ns as cpu
import hashlib, json, sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import r85bc_candidate as bc
bb, check = bc.bb, bc.check

def survivors(g,p):
    return bb.people(tuple(len(g) if x==p else x for x in g))

def rotate(paths,n,origin):
    relabel=[tuple((x+1)%n for x in q) for q in paths]
    return [tuple((x-1)%n for x in q) for q in bc.ballot(relabel,n,origin)]

def solve(e,h,mask,first):
    n=len(e)
    @lru_cache(None)
    def search(i,used):
        if i==n:return (0,0,())
        best=None
        for p in (e[i] if mask>>i&1 else (n,)):
            if p<n and used>>p&1:continue
            tail=search(i+1,used|(1<<p))
            if tail is None:continue
            a,b,g=tail
            v=(a+int(p!=first[i]),b+bb.cost(i,p,n,h),(p,)+g)
            if best is None or v<best:best=v
        return best
    result=search(0,0)
    search.cache_clear()
    return None if result is None else result[2]

def compare(a,b,h,z,sample,key):
    n=len(a)
    z['compared']+=1
    if a==b:return
    z['allocation']+=1
    sample.setdefault('allocation',(key,a,b))
    if bb.price(a,h)!=bb.price(b,h):z['price']+=1
    else:z['equal_price']+=1
    if bb.people(a)!=bb.people(b):
        z['recipients']+=1
        return
    z['same_people']+=1
    losses=[p for p in range(n) if survivors(a,p)!=survivors(b,p)]
    if losses:
        z['fragile']+=1
        sample.setdefault('fragile',(key,a,b,losses))

def panel(n,h):
    z=Counter()
    trace=hashlib.sha256()
    sample={}
    for t,d,f in product(range(4),range(1<<n),range(-1,n)):
        e=bb.graph(n,h,t,d,f)
        cold=tuple(i if i in row else n for i,row in enumerate(e))
        m=bb.optimum(e,h)
        ends=[]
        for origin in (1,0):
            g=cold
            for _ in range(n+1):
                paths,hops=bc.propose(e,g)
                if not paths:break
                wins=rotate(paths,n,origin)
                check(wins and not bc.conflict(wins))
                new=bc.patch(g,wins)
                if origin:
                    check(wins==bc.ballot(paths,n,0))
                    z['transport']+=1
                    if len(wins)>=3:z['triple_plus']+=1
                    for seq in permutations(wins):
                        v=g
                        for q in seq:v=bc.patch(v,[q])
                        check(v==new)
                        z['orders']+=1
                bb.validate(e,new)
                check(new.count(n)==g.count(n)-len(wins))
                trace.update(str((t,d,f,origin,g,paths,wins,new,hops)).encode())
                g=new
            else:raise ValueError('cycle')
            check(g.count(n)==m.count(n))
            ends.append(g)
        compare(*ends,h,z,sample,(t,d,f))
        trace.update(str((t,d,f,ends)).encode())
    return dict(counts=z,sample=sample,digest=trace.hexdigest())

def retreat(n,h):
    z=Counter()
    sample={}
    trace=hashlib.sha256()
    for t,d in product(range(4),range(1<<n)):
        g=bb.optimum(bb.graph(n,h,t,d,-1),h)
        mask=bb.people(g)
        plans={}
        for p in sorted(set(g)-{n}):
            first=bb.optimum(bb.graph(n,h,t,d,p),h,mask)
            if first is not None:plans[p]=first
        for p,q in combinations(plans,2):
            e=bc.after(n,h,t,d,{p,q})
            key=(t,d,g,p,q,plans[p],plans[q])
            a,b=(solve(e,h,mask,plans[i]) for i in (p,q))
            check((a is None)==(b is None)==(not bc.feasible(e,mask)))
            trace.update(str((key,a,b)).encode())
            if a is None:
                z['impossible']+=1
                sample.setdefault('impossible',key)
                continue
            for v in (a,b):
                bb.validate(e,v)
                check(bb.people(v)==mask)
            compare(a,b,h,z,sample,key)
    return dict(counts=z,sample=sample,digest=trace.hexdigest())

if __name__=='__main__':
    start=cpu()
    data={}
    costs={}
    for n in (4,6,8):
        for h,tag in enumerate('UH'):
            key=str(n)+tag
            s=cpu()
            a=panel(n,h)
            mid=cpu()
            b=retreat(n,h)
            costs[key]=[mid-s,cpu()-mid]
            data[key]=[a,b]
    check(sum(v[1]['counts']['compared'] for v in data.values())==4906)
    check(sum(v[1]['counts']['impossible'] for v in data.values())==1054)
    print(json.dumps(data,sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,panel_ns=costs)))
