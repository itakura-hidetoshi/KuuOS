"""Finite controls for R85CW. Telemetry was recorded separately on the research host."""
import sys,json,itertools,statistics
from pathlib import Path
from itertools import product, combinations
from collections import Counter
ref=sys.argv[1]=='reference'
def check(p):
    if not p:raise ValueError("disagreement")
def delays():
    # Four elementary interventions. Compare compositional and full window orbits.
    ops=list(product(range(2),repeat=2))
    counts=Counter()
    for n in range(5):
        for seq in product(ops,repeat=n):
            f=(0,1)
            for r in seq:f=(r[f[0]],r[f[1]])
            for d in range(1,9):
                fixed=0
                for x in range(1<<d):
                    def evolve(x):
                        b=x&1
                        if ref:
                            for g in seq:b=g[b]
                        else:b=f[b]
                        return (x>>1)|(b<<(d-1))
                    if evolve(x)==x:fixed+=1
                    # Count exact periods after one complete delay. Constant maps flush the line.
                    y=x
                    for _ in range(d):y=evolve(y)
                    z=y
                    for k in range(1,2*d+1):
                        z=evolve(z)
                        if y==z:break
                    check(z==y and (2*d)%k==0)
                    counts['period'+str(k)]+=1
                check(fixed==sum(f[b]==b for b in range(2)))
                counts['fixed'+str(fixed)]+=1
    return counts
def channels():
    a=json.loads(Path(__file__).with_name("r85cw_raw.json").read_text())
    check(len(a)==48 and all(r['package_uj']=='NO_DATA' for r in a))
    for i in range(0,len(a),2):
        x,y=a[i:i+2]
        check(x['impl']!=y['impl'])
        check(all(x[k]==y[k] for k in ('stress','trace','wire','wait','done','actualWrites','replay')))
    def features(r):
        # Linux minor/major faults, user/system ticks, VM and RSS deltas. No target column.
        return tuple(b-c for b,c in zip(r['after'],r['before']))+(r['peak_kib'],)
    def label(r):
        return r['cpu_ns']>1500000000 or r['peak_kib']>35000
    def train(rows):
        def test(B):
            if ref:
                return all(label(u)==label(v) or any(features(u)[j]!=features(v)[j] for j in B)
                    for u,v in combinations(rows,2))
            table={}
            for r in rows:
                if table.setdefault(tuple(features(r)[j] for j in B),label(r))!=label(r):return False
            return True
        for n in range(8):
            good=[B for B in combinations(range(7),n) if test(B)]
            if good:return good
        return []
    choices=train(a[:24])
    stats=Counter()
    if choices:
        key=lambda r: tuple(features(r)[j] for j in choices[0])
        mapping={key(r):label(r) for r in a[:24]}
        for r in a[24:]:
            stats['unknown' if key(r) not in mapping else 'right' if mapping[key(r)]==label(r) else 'wrong']+=1
    return dict(train=choices,all=train(a),test=stats,over=sum(map(label,a)),ticks=sum(r['ticks'] for r in a),
        medians={i+str(s):[statistics.median(r[k] for r in a if r['impl']==i and r['stress']==s)
            for k in ('cpu_ns','peak_kib','retune','peakRules')] for i in ('ct','cu') for s in (False,True)})
def probes():
    stats=Counter()
    for n in range(2,8):
        for live in range(n+1):
            for x,y in combinations(range(n),2):
                # Down-closed live segment, all remaining points admit empty covers.
                if ref:
                    eq=all((z<=x)==(z<=y) for z in range(live))
                else:eq=live<=x+1
                check(not (y<live and eq))
                stats['lost' if eq else 'seen']+=1
    return stats
def chains():
    for n in range(1025):
        x,y=n+1,n+2
        if ref:
            for _ in range(n):
                check(x>0 and y>0)
                x,y=x-1,y-1
            check((x,y)==(1,2))
        else:check(x-n==1 and y-n==2)
    return 1025
def descent():
    # Object-dependent changes of coordinates in the pair groupoid with Z/3 labels.
    k=0
    for u,v,w,a,b in product(range(3),repeat=5):
        check((u+a-v+v+b-w)%3==(u+a+b-w)%3)
        k+=1
    return k
def towers():
    # Core and Ext occupancy bits for four successive levels.
    cnt=Counter()
    for c in product(range(2),repeat=3):
        for e in product(range(2),repeat=3):
            C=(0,)+c
            E=(1,)+e
            good=all(C[j+1]<=C[j] and E[j]<=E[j+1] for j in range(3))
            if good:check(C[-1]==0 and E[-1]==1)
            cnt["propagate" if good else "missingMap"]+=1
    return cnt
print(json.dumps(dict(chains=chains(),delays=delays(),probes=probes(),telemetry=channels(),glue=descent(),tower=towers()),sort_keys=True))
