"""Charge probes by their dependency slice. Charge each declaration only once
in the shared-work arm. Leave action execution separate from observation."""
from contextlib import redirect_stdout
from io import StringIO
with redirect_stdout(StringIO()):
    from price_v13 import *
cfg=json.loads(Path('price13.json').read_text())['weighted']
ids={x:i for i,x in enumerate(sorted(graph))}
parts=[mask(ids[x] for x in cut(graph,y)) for y in tests]
assert [m.bit_count() for m in parts]==cfg['fees']
def trial(cache,stop,shared,slack=0):
    c=frozenset(cache)
    cover=[mask(i for i,l in enumerate(losses) if x in c and not fail(c-l|{x})) for x in pool]
    fee=cfg['prices'][:]
    if stop:
        cover.append(mask(i for i,l in enumerate(losses) if not fail(c-l)))
        fee.append(0)
    def probes(s):
        return [j for j,t in enumerate(test) if s&t and s&~t]
    @lru_cache(None)
    def future(s):return mask(set(i for j in probes(s) for i in range(len(graph)) if parts[j]>>i&1))
    @lru_cache(None)
    def solve(s,paid):
        choices=[(fee[j],fee[j]*s.bit_count(),j) for j,u in enumerate(cover) if not s&~u]
        best=min(choices,default=(1000000,1000000,None))
        seen=set()
        for j in probes(s):
            a,b=s&test[j],s&~test[j]
            k=(parts[j]&~paid).bit_count()
            if k>best[0]:continue
            new=(paid|parts[j]) if shared else 0
            key=(a,k,new)
            if key in seen:continue
            seen.add(key)
            u,v,l=solve(b,new&future(b) if shared else 0)
            if k+u>best[0]:continue
            x,y,r=solve(a,new&future(a) if shared else 0)
            candidate=(k+max(u,x),k*s.bit_count()+v+y)
            if candidate<best[:2]:best=(*candidate,[j,l,r])
        return best
    budget,total,tree=solve(all_states,0)
    budget+=slack
    @lru_cache(None)
    def within(s,paid,left):
        options=[(fee[j]*s.bit_count(),j) for j,u in enumerate(cover) if not s&~u and fee[j]<=left]
        best=min(options,default=(1000000,None))
        for j in probes(s):
            a,b=s&test[j],s&~test[j]
            k=(parts[j]&~paid).bit_count()
            if k>left or k*s.bit_count()>=best[0]:continue
            new=(paid|parts[j]) if shared else 0
            v,l=within(b,new&future(b) if shared else 0,left-k)
            if k*s.bit_count()+v>=best[0]:continue
            y,r=within(a,new&future(a) if shared else 0,left-k)
            val=k*s.bit_count()+v+y
            if val<best[0]:best=(val,[j,l,r])
        return best
    total,tree=within(all_states,0,budget)
    bills=[]
    stops=0
    for i,l in enumerate(losses):
        node=tree
        paid=bill=0
        while isinstance(node,list):
            j,u,v=node
            bill+=(parts[j]&~paid).bit_count()
            if shared:paid|=parts[j]
            node=v if anc[j]&l else u
        s=c-l
        if node==len(pool):
            stops+=1
        else:
            assert pool[node] in c
            s=s|{pool[node]}
        assert fail(s)==0
        bills.append(bill+fee[node])
    assert max(bills)<=budget and sum(bills)==total
    return dict(worst=max(bills),bound=budget,total=total,stops=stops,tree=tree)
result={}
for p in cfg['plans']:
    result[p['size']]=[trial(p['best']['cache'],s,h,k) for s,h,k in [(False,False,0),(True,False,0),(True,True,0),(True,True,4),(True,True,10),(False,True,4)]]
print(json.dumps(result,sort_keys=True))
