"""Exploratory distinction between agreement, reselection and new options."""
import sys,json
from pathlib import Path
from collections import Counter
from itertools import product,combinations
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bc_candidate as C
import r85bc_reference as R

def compare(m):
    z=Counter()
    for n,h in product((4,6,8),(0,1)):
        for t,d in product(range(4),range(1<<n)):
            g=m.bb.optimum(m.bb.graph(n,h,t,d,-1),h)
            mask=m.people(g)
            ids=[i for i in range(n) if mask>>i&1]
            plans={p:m.bb.optimum(m.bb.graph(n,h,t,d,p),h,mask) for p in set(g)-{n}}
            for p,q in combinations(sorted(p for p in plans if plans[p] is not None),2):
                e=m.after(n,h,t,d,{p,q})
                a,b=plans[p],plans[q]
                equal=all(a[i]==b[i] for i in ids)
                valid=any(all(f[i] in e[i] for i in ids) for f in (a,b))
                u=tuple(tuple(sorted({a[i],b[i]}&set(e[i]))) for i in range(n))
                if equal and valid:z['agree_valid']+=1
                elif valid:z['one_plan_survives']+=1
                elif m.feasible(u,mask):z['mix_required']+=1
                elif m.feasible(e,mask):z['new_link_required']+=1
                else:z['impossible']+=1
    return z
a=compare(C)
C.check(a==compare(R) and sum(a.values())==5960)
print(json.dumps(a,sort_keys=True))
