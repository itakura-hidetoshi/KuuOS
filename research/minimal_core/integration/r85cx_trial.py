"""Re-observe unknown sensor values, fit only on the first half, retain counterexamples."""
import json,sys,statistics
from pathlib import Path
from collections import Counter
def check(c):
    if not c:raise ValueError("certificate")
ref=sys.argv[1]=='reference'
rows=[json.loads(s) for s in Path(__file__).with_name("r85cx_raw.jsonl").read_text().splitlines()]
check(len(rows)==96)
for x,y in zip(rows[::2],rows[1::2]):
    check(x['impl']!=y['impl'] and all(x[k]==y[k] for k in ('pair','stress','trace','wait','replay','done','wire','actualWrites')))
    check(x['done']==x['replay']==8060)
check(all(x['energy'] is None for x in rows))
def tick(x):
    check(x['hz']==100)
    return (sum(x['after'][:2])-sum(x['before'][:2]))*10000000
def classify(v,e,t):
    if ref:
        possible={a>t for a in [max(0,v-e),v+e]}
        return possible.pop() if len(possible)==1 else None
    if t+e<v:return True
    if v+e<=t:return False
    return None
def replay(t):
    # Old observations can disagree: never overwrite a pair of incompatible labels.
    old={}
    for x in rows[:48]:
        old.setdefault(tick(x),set()).add(x['cpu']>t)
    learned={k:set(v) for k,v in old.items()}
    c=Counter()
    for x in rows[48:]:
        v=tick(x)
        e=20000000
        check(abs(v-x['cpu'])<=e)
        known=learned.get(v,set())
        c['staticUnknown']+=v not in old
        if not known:c['newValue']+=1
        elif len(known)>1:c['conflict']+=1
        b=classify(v,e,t)
        if b is None:
            c['readExact']+=1
            b=x['cpu']>t
            learned.setdefault(v,set()).add(b)
        else:c['certified']+=1
        check(b==(x['cpu']>t))
        c['over']+=b
    c['newExactKeys']=len(learned)-len(old)
    c['conflictingKeys']=sum(len(v)>1 for v in learned.values())
    return c
def synthesis():
    # Generate an additional predicate only in ambiguous bins, over finite nonnegative budgets.
    cnt=Counter()
    for t in range(24):
        for v in range(24):
            for e in range(7):
                ans=classify(v,e,t)
                domain=range(max(v-e,0),v+e+1)
                vals={a>t for a in domain}
                check((ans is None)==(len(vals)>1))
                if ans is None:
                    check(t in domain and t+1 in domain)
                cnt['split' if ans is None else 'single']+=1
    return cnt
def summary(a):
    return {k:statistics.median(x[k] for x in a) for k in ('cpu','peak','retune','reuse','peakRules')}
out=dict(bins=synthesis(),budgets={str(k):replay(k*1000000) for k in (1100,1200,1300,1500)},
          median={i+str(s):summary([x for x in rows if x['impl']==i and x['stress']==s]) for i in ['ct','cu'] for s in [False,True]},
          maxErr=max(abs(x['cpu']-tick(x)) for x in rows),power='NO_DATA',slots=len(rows)*16*1536)
print(json.dumps(out,sort_keys=True))
