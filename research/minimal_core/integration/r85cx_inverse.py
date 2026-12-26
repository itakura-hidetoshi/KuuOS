"""All positive raw predecessors, starting at (1,1,1,0). Never identify histories."""
from pathlib import Path
import sys
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("chain=[")[0])
from functools import lru_cache
def preds(z):
    a,b,c,k=z
    for on in (False,True):
        for bit in [0,1]:
            weights=((1,2,3) if bit else (3,2,1)) if on else (1,1,1)
            if sys.argv[1]=='candidate':
                m=(a+b+c)//24
                p=tuple(((v-m)//21)//w for v,w in zip(z[:3],weights))
            else:
                # Cramer's numerators for 21 I + ones, then divide out column weights
                nums=[24*v-(a+b+c) for v in z[:3]]
                if any(t%(504*w) for t,w in zip(nums,weights)):continue
                p=tuple(t//(504*w) for t,w in zip(nums,weights))
            if min(p)<1:continue
            for j in range(4):
                u=p+(j,)
                if slow(u)==on and move(u,bit,on)==z:
                    check(24*sum(p)<=sum(z[:3]))
                    yield u,bit
@lru_cache(None)
def histories(z):
    if z==(1,1,1,0):return 1,1
    a=b=0
    for u,bit in preds(z):
        c,d=histories(u)
        a+=c
        if bit==0 or slow(u):b+=d
    return a,b
def follow(x,w):
    for b in w:x=move(x,b,slow(x))
    return x
def audit(l):
    z=(1,1,1,0)
    skipped=0
    for b in l+w:
        u=z
        skipped+=not slow(u)
        z=move(u,b,slow(u))
        check((u,int(b)) in list(preds(z)))
        check(histories(z)==(2**skipped,1))
    parents=[(a,b) for a,b in preds(reach(l)) if histories(a)[0]]
    check(parents==[(reach(l[:-1]),0)])
    return dict(bits=len(l+w),ignored=skipped,counts=histories(z),entryParents=len(parents))
results=[audit(l) for l in (left,right)]
other='1110101100000111100'
a,b=reach(left[:-1]),reach(right[:-1])
check(slow(a) and slow(b))
check(slow(follow(a,other))!=slow(follow(b,other)))
check(slow(follow(x,w))!=slow(follow(y,w)))
print(json.dumps(dict(entries=results,other=other,suffix=w),sort_keys=True))
