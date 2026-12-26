"""Time-dependent Boolean interventions. Exhaustive deterministic controls."""
import sys,json
from itertools import product
from collections import Counter
ops=list(product(range(2),repeat=2))
stats=Counter()
def check(p):
    if not p:raise ValueError
for p in range(1,5):
    for sched in product(ops,repeat=p):
        for d in range(1,8):
            for phase in range(p):
                # Compare direct time rollout to composition in residue classes.
                for init in product(range(2),repeat=d):
                    m=p*d
                    if sys.argv[1]=='candidate':
                        x=list(init)
                        for t in range(3*m):x.append(sched[(t+phase)%p][x[t]])
                    else:
                        x=[None]*(3*m+d)
                        for start,b in enumerate(init):
                            f=ops[1]
                            for k in range(3*p+1):
                                t=start+d*k
                                x[t]=f[b]
                                a=sched[(phase+t)%p]
                                f=(a[f[0]],a[f[1]])
                    check(x[m:m+d]==x[3*m:3*m+d])
                    stats['cases']+=1
                    stats['transient']+=x[:d]!=x[2*m:2*m+d]
                    stats['double']+=x[m:m+d]!=x[2*m:2*m+d]
                    stats['ones']+=sum(x)
print(json.dumps(dict(periodic=stats),sort_keys=True))
