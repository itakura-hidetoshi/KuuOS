"""R85CV. Finite certificates and instrumented controller runs."""
from pathlib import Path
import time,sys
root=Path(__file__).parent
exec((root/'r85cu_trial.py').read_text().split('a=pair()')[0])
def site():
    out=Counter()
    for a,b in combinations(range(9),2):
        if ref=='candidate':lost=max(1,a)==max(1,b)
        else:
            # invert 0->1 then take transitive closure
            lost=b in range(2)
        check(lost==(a==0 and b==1))
        out['lost' if lost else 'protected']+=1
    return out
def patches():
    z=Counter()
    for f in product(range(2),repeat=4):
        for a,b in product(list(product(range(2),repeat=2)),repeat=2):
            # fixed patch overlap 1,2. Compare cross-fibre compatibility with global search
            if a[f[1]]!=b[f[1]] or a[f[2]]!=b[f[2]]:continue
            if ref=='candidate':
                ok=all(a[f[x]]==b[f[y]] for x in range(3) for y in range(1,4) if f[x]==f[y])
            else:
                ok=any(all(d[f[x]]==a[f[x]] for x in range(3)) and
                    all(d[f[y]]==b[f[y]] for y in range(1,4)) for d in product(range(2),repeat=2))
            z['glue' if ok else 'crossConflict']+=1
    return z
def synth():
    z=Counter()
    for f in product(range(2),repeat=4):
        for a in product(range(3),repeat=4):
            active=sorted({a[x] for x,y in product(range(4),repeat=2) if f[x]==f[y] and a[x]!=a[y]})
            table=[[int(i==v) for v in a] for i in active]
            choices=derive(f,a,table)
            check(choices)
            z[str(len(choices[0]))]+=1
            z['tie']+=len(choices)>1
            z['unavailable']+=not derive(f,a,[])
    return z
def cycles():
    z=Counter()
    for m in (2,3,4,5):
        for w in product(range(m),repeat=5):
            if ref=='candidate':ok=sum(w)%m==0
            else:
                def test(b):
                    u=b
                    for v in w:u=(u+v)%m
                    return u==b
                ok=any(test(b) for b in range(m))
            check(ok==((-sum(w[:-1]))%m==w[-1]))
            z[str(m)]+=ok
            z['blocked']+=not ok
    return z
def feedback():
    z=Counter()
    for r in product(range(2),repeat=4):
        def blocked(v):
            return (r[2*v:2*v+2]==(1,0) if ref=='candidate' else
                not any(r[2*v+x]==x for x in range(2)))
        good=[v for v in range(2) if blocked(v)==v]
        z[str(len(good))]+=1
        for v in range(2):
            if blocked(v):
                check(all(r[2*v+r[2*v+x]]==x for x in range(2)))
                z['period2']+=1
        if r==(1,0,0,1):check(not good)
    return z
def permissions():
    z=Counter()
    for s,i,l,g,c in product(range(1,4),range(8),range(8),range(5),range(5)):
        ok=not bit[s-1] and i==l and g>c
        check(ok==(s!=3 and i==l and g>c))
        z['authorized' if ok else 'hold']+=1
        z['revoked']+=i!=l
    return z
def lift():
    items=siblings()
    # Check both histories are exact parents through the leading zero steps.
    p='110'*8
    def reach(w):
        s=(1,1,1,0)
        for b in w:s=move(s,b,exact(s))
        return s
    for k in range(2,6):
        for h in ('1011110000000','1011101110000000'):
            u=reach(p+h[:-k])
            check(move(u,0,exact(u))==reach(p+h[:1-k]))
        check((len(items[k-1][1])==len(items[k-2][1])+1)==(k<5))
    return items
costs={}
def testpair(flag):
    global stress
    stress=flag
    r={}
    for key,fn in ([('old',adaptive),('new',newLoop)] if ref=='candidate' else [('new',newLoop),('old',adaptive)]):
        t=time.process_time_ns()
        r[key]=fn('auto','learn')
        costs[str(flag)+key]=time.process_time_ns()-t
    a,b=r['old'],r['new']
    for k in ('done','issued','trace','replay','wait','wire','last','search','actualWrites'):check(a[k]==b[k])
    check(a['done']==a['issued']==a['replay'])
    fields='create reuse retune retire revoked hold peakRules'.split()
    return dict(old={k:a[k] for k in fields},new={k:b[k] for k in fields},
      trace=a['trace'],done=a['done'],wait=a['wait'])
out=dict(cycles=cycles(),patches=patches(),sensors=synth(),site=site(),feedback=feedback(),
    permissions=permissions(),normal=testpair(False),stress=testpair(True),siblings=lift())
if len(sys.argv)>2:Path(sys.argv[2]).write_text(json.dumps(costs)+'\n')
print(json.dumps(out,sort_keys=True))
