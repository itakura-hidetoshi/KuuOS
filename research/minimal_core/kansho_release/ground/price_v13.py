"""Minimize worst acquisition cost without naming the hidden case."""
from contextlib import redirect_stdout
from io import StringIO
with redirect_stdout(StringIO()):
    from diagnose_v12 import *
losses=[frozenset(c) for k in (1,2) for c in combinations(pool,k)]
all_states=(1<<len(losses))-1
def mask(gen):return sum(1<<i for i in gen)
test=[mask(i for i,l in enumerate(losses) if s&l) for s in anc]
def models(weighted):
    prices=[sum(x in cut(graph,y) for y in graph) if weighted else 1 for x in pool]
    fees=[len(cut(graph,y)) if weighted else 1 for y in tests]
    # Observationally equivalent probes may differ in cost.
    reps={}
    for j,m in enumerate(test):
        if m in (0,all_states):continue
        k=min(m,all_states^m)
        if k not in reps or fees[j]<fees[reps[k]]:reps[k]=j
    def optimize(c):
        valid=[mask(i for i,l in enumerate(losses) if not fail(c-l|{pool[a]}))
               if pool[a] in c else 0 for a in range(len(pool))]
        if any(not any(x>>i&1 for x in valid) for i in range(66)):return None
        @lru_cache(None)
        def solve(s):
            choices=[(prices[a],a) for a,m in enumerate(valid) if not s&~m]
            best=min(choices,default=(10**6,None))
            for j in reps.values():
                a=s&test[j]
                if not a or a==s or fees[j]+1>=best[0]:continue
                lc,l=solve(s^a)
                if fees[j]+lc>=best[0]:continue
                rc,r=solve(a)
                cost=fees[j]+max(lc,rc)
                if cost<best[0]:best=(cost,[j,l,r])
            return best
        cost,tree=solve(all_states)
        if tree is None:return None
        actual=[]
        for i,l in enumerate(losses):
            p=tree
            bill=0
            while isinstance(p,list):
                j,u,v=p
                bill+=fees[j]
                p=v if l&anc[j] else u
            assert pool[p] in c and not fail(c-l|{pool[p]})
            actual.append(bill+prices[p])
        assert max(actual)==cost
        return dict(cost=cost,tree=tree,cache=sorted(c),sum_cost=sum(actual))
    res=[]
    for n in (9,10,11):
        feasible=[]
        for c in combinations(pool,n):
            c=frozenset(c)
            if fail(c):continue
            r=optimize(c)
            if r:feasible.append(r)
        winner=min(feasible,key=lambda r:r['cost'])
        res.append(dict(size=n,feasible=len(feasible),best=winner))
    return dict(plans=res,prices=prices,fees=fees)
def evaluate(cfg,plan):
    bills=[]
    for l in losses:
        p=plan['tree']
        c=0
        while isinstance(p,list):
            t,x,y=p
            c+=cfg['fees'][t]
            p=y if anc[t]&l else x
        assert not fail(frozenset(plan['cache'])-l|{pool[p]})
        bills.append(c+cfg['prices'][p])
    return [max(bills),sum(bills)]
u,w=models(False),models(True)
v=json.loads(Path('repair12.json').read_text())[0]
old=dict(cache=v['cache'],tree=v['old']['tree'])
compare=[evaluate(w,p) for p in [old,u['plans'][0]['best'],w['plans'][0]['best']]]
print(json.dumps(dict(unit=u,weighted=w,weighted_compare=compare,gpt='NO_DATA'),sort_keys=True))
