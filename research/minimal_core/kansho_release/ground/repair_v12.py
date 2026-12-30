"""Minimax test synthesis with a set of permitted actions at each leaf."""
from contextlib import redirect_stdout
from io import StringIO
with redirect_stdout(StringIO()):
    from diagnose_v12 import *
z=json.loads(Path('diagnose12.json').read_text())
losses=[frozenset(c) for k in (1,2) for c in combinations(pool,k)]
probes=anc+[{x} for x in z['augment']['chosen']]
def mask(indices):return sum(1<<i for i in indices)
all_cases=(1<<len(losses))-1
tests12=[mask(i for i,l in enumerate(losses) if l&s) for s in probes]
def synth(c,limit):
    # A request for a leaf already present is an idempotent refresh.
    good=[mask(i for i,l in enumerate(losses) if a in c and not fail(c-l|{a})) for a in pool]
    if any(not any(x>>i&1 for x in good) for i in range(66)):return None
    @lru_cache(None)
    def solve(S,d):
        for a,v in enumerate(good):
            if not S&~v:return a
        if d==0:return None
        splits={}
        for j,m in enumerate(tests12[:limit]):
            t=m&S
            if t and t!=S:splits.setdefault(min(t,S^t),j)
        def order(t):return abs(2*t.bit_count()-S.bit_count())
        for t in sorted(splits,key=order):
            j=splits[t]
            lo=solve(S&~tests12[j],d-1)
            if lo is None:continue
            hi=solve(S&tests12[j],d-1)
            if hi is not None:return [j,lo,hi]
        return None
    for d in range(8):
        tree=solve(all_cases,d)
        if tree is None:continue
        cost=[]
        for l in losses:
            p=tree
            k=0
            while isinstance(p,list):
                j,x,y=p
                p=y if l&probes[j] else x
                k+=1
            assert not fail(c-l|{pool[p]})
            cost.append(k)
        return dict(depth=d,tree=tree,calls=sum(cost),cases=len(cost))
    return 'HOLD'
out=[]
for k in range(5,12):
    eligible=[]
    for c in combinations(pool,k):
        s=frozenset(c)
        if not fail(s) and all(any(not fail(s-l|{a}) for a in c) for l in losses):
            eligible.append(c)
    print(k,len(eligible))
    if eligible:
        for c in eligible:
            out.append(dict(cache=c,old=synth(frozenset(c),66),aug=synth(frozenset(c),74)))
        break
Path('repair12.json').write_text(json.dumps(out,sort_keys=True)+'\n')
print([(a['old'] and a['old']['depth'],a['aug']['depth']) for a in out])
c=frozenset(out[0]['cache'])
must=[{7},{0,1},{2,3},{4,9},{8,10}]
assert len(set.union(*must))==sum(map(len,must))
witness=[]
for group in must:
    l=next(l for l in losses if {i for i,x in enumerate(pool) if x in c and not fail(c-l|{x})}==group)
    witness.append(dict(lost=sorted(l),actions=sorted(group)))
Path('disjoint12.json').write_text(json.dumps(witness,sort_keys=True)+'\n')
