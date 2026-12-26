def check(v):
    if not v:raise ValueError('R85CD invariant')

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def predict(w):
    p=.5+(w[2]-w[0])/(4*sum(w))
    gain=sum((v/sum(w))*(x*log2(x/p)+(1-x)*log2((1-x)/(1-p))) for x,v in zip((.25,.5,.75),w))
    return p,gain

def update(w,y):
    a=w if y is None else tuple(x*m for x,m in zip(w,((1,2,3) if y else (3,2,1))))
    return tuple(sum((22 if i==j else 1)*x for j,x in enumerate(a)) for i in range(3))

def decide(arm,w,skips):
    if arm=='always' or skips==3:return True
    if arm=='joint' and skips:return False
    p,ig=predict(w)
    return p+(0 if arm=='cost' else ig)>=.6

from itertools import combinations,product
from collections import Counter
from math import log2
import sys,json,time
start=time.process_time_ns()

def election():
    V=set(range(4))
    masks=[set(i for i in V if m>>i&1) for m in range(16)]
    z=Counter()
    for x,y in product(V,repeat=2):
        F=[s for s in masks if x not in s and len(s)>=2]
        G=[s for s in masks if y not in s and len(s)>=2]
        J=[s for s in masks if len(s-{x})>=2 and len(s-{y})>=2]
        for k in masks:
            def safe(a,b):
                predicted=all(s&t&k for s in a for t in b)
                observed=True
                for u in masks:
                    if any(s<=u for s in a) and any(t.isdisjoint(u&k) for t in b):
                        observed=False
                        break
                check(predicted==observed)
                return predicted
            tag='change' if x!=y else 'fixed'
            z[tag+'Cases']+=1
            z[tag+'Direct']+=safe(F,G)
            z[tag+'Enter']+=safe(F,J)
            z[tag+'Exit']+=safe(J,G)
            z[tag+'Both']+=safe(F,J) and safe(J,G)
            if x!=y and k==V:
                z['fullDirect']+=safe(F,G)
                z['fullStaged']+=safe(F,J) and safe(J,G)
    return z

# Two alternating paths, roots 0,1. Each displaces the incumbent in its own
# slot to the same free slot 2. Slot 3 is a backup discovered on retry.
def paths():
    z=Counter()
    for cut in combinations(range(6),3):
        for guard in ('none','locks','ordered'):
            # The two intervals overlap at slot 2 exactly if the last
            # entrant requests it before the first committer releases it.
            other=[i for i in range(6) if i not in cut]
            overlap=max(cut[1],other[1])<min(cut[2],other[2])
            if guard!='none' and overlap:z[guard+'Busy']+=1
            if guard=='ordered' and not overlap:z[guard+'Stale']+=1
            valid=guard=='ordered' or (guard=='locks' and overlap)
            z[guard+'Valid']+=valid
            if guard=='ordered':check(valid)
    return z

def streams(arm,mode):
    z=Counter()
    for seed in range(64):
        w=(1,1,1)
        skips=0
        spent=[]
        queue={}
        watermark=-1
        for t in range(141):
            if t<128:
                z['checks']+=not (arm=='joint' and skips in (1,2))
                on=decide(arm,w,skips)
                cut=40<=t<72
                y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
                direct=on and not cut
                skips=0 if on else skips+1
                w=update(w,y if direct else None)
                z['missing']+=not direct
                z['demand']+=y
                if y:
                    if not direct and (t%7==0 or t%11==0):z['routeHold']+=1
                    elif cut and t%5==0:z['voteHold']+=1
                    else:
                        spent.append(t)
                        z['effects']+=1
                        delay=1+mix(seed,1,t)%13
                        queue.setdefault(t+delay,[]).append(t)
                # Every earlier key has a terminal decision; no late first
                # delivery is admitted. Frontier persists across restarts.
                if not direct and mode!='keep':
                    if mode=='guard':watermark=t
                    z['freed']+=len(spent)
                    spent.clear()
            for key in queue.pop(t,[]):
                if any(k==key for k in spent):z['recordReject']+=1
                elif key<=watermark:z['fenceReject']+=1
                else:z['duplicates']+=1
            z['recordTicks']+=len(spent)
            z['frontierTicks']+=watermark>=0
        check(not queue)
    check(z['effects']==z['recordReject']+z['fenceReject']+z['duplicates'])
    if mode!='naive':check(z['duplicates']==0)
    return dict(z,duplicates=z['duplicates'])

out=dict(election=election(),paths=paths(),arms={a:{m:streams(a,m) for m in ['keep','guard','naive']} for a in ['active','joint']})
with open(sys.argv[1],'w') as f:json.dump(dict(cpu_ns=time.process_time_ns()-start),f)
print(json.dumps(out,sort_keys=True))
