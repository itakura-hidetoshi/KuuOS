"""Exploratory after primary results. Two simultaneous used reader withdrawals."""
import sys,json,hashlib
from pathlib import Path
from itertools import combinations
from collections import Counter
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bb_candidate as A
import r85bb_reference as B

def after(n,h,t,d,dead):
    own={i for i in range(n) if d>>i&1 and i not in dead and (i+t)%4<2}
    return tuple((i,) if i in own else tuple(p for p in range(n) if p not in own and
           p not in dead and (i-p)%n in (1,n-1) and not (h and i==n-1 and p==0))
           if d>>i&1 else () for i in range(n))

def audit(n,h):
    z=Counter()
    sample=None
    digest=hashlib.sha256()
    for t in range(4):
        for d in range(1<<n):
            base=after(n,h,t,d,set())
            A.check(base==A.graph(n,h,t,d,-1)==B.graph(n,h,t,d,-1))
            g=A.optimum(base,h)
            A.check(g==B.optimum(base,h))
            mask=A.people(g)
            eligible=[]
            for p in sorted(set(g)-{n}):
                e=after(n,h,t,d,{p})
                A.check(e==A.graph(n,h,t,d,p)==B.graph(n,h,t,d,p))
                if not A.witness(e,mask):eligible.append(p)
            for p,q in combinations(eligible,2):
                e=after(n,h,t,d,{p,q})
                u=A.optimum(e,h,mask)
                v=B.optimum(e,h,mask)
                cut=A.witness(e,mask)
                A.check(u==v and (u is None)==(cut is not None) and cut==B.witness(e,mask))
                z['both_individual']+=1
                z['joint_failed']+=int(u is None)
                case=(t,d,g,p,q,cut,u)
                if cut and (sample is None or len(cut[0])>len(sample[5][0])):sample=case
                digest.update(str(case).encode())
    return dict(counts=z,example=sample,digest=digest.hexdigest())
print(json.dumps({str(n)+tag:audit(n,h) for n in (4,6,8) for h,tag in enumerate("UH")},sort_keys=True))
