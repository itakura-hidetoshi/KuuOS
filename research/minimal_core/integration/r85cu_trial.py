"""R85CU: evaluate guards on the pinned CT loop and independent finite models."""
from pathlib import Path
import sys,json,itertools
from collections import Counter
from itertools import product,combinations
ref=sys.argv[1]
root=Path(__file__).parent
exec((root/'r85ct_trial.py').read_text().split('stress=False')[0])
stress=False
compactMode=True
audit=False
codes=set()
traces=set()
rows=[]
# Two distinct certificates: absence of a fibre conflict, or total action-table lookup.
def derive(obs,action,sensors):
    X=range(len(obs))
    bad=[(i,j) for i,j in combinations(X,2) if obs[i]==obs[j] and action[i]!=action[j]]
    def valid(B):
        if ref=='candidate':
            return all(any(sensors[k][i]!=sensors[k][j] for k in B) for i,j in bad)
        d={}
        for x in X:
            y=(obs[x],tuple(sensors[k][x] for k in B))
            if d.setdefault(y,action[x])!=action[x]:return False
        return True
    for size in range(len(sensors)+1):
        choices=[B for B in combinations(range(len(sensors)),size) if valid(B)]
        if choices:return choices
    return []
def catalog():
    # All four-state Boolean observations and actions; three tests and all subcatalogues.
    X=list(product(range(2),repeat=4))
    tests=[(0,0,1,1),(0,1,0,1),(0,1,1,0)]
    z=Counter()
    for f,a,m in product(X,X,range(8)):
        winners=derive(f,a,[v for i,v in enumerate(tests) if (m>>i)&1])
        z[str(len(winners[0])) if winners else 'blocked']+=1
        z['ties']+=len(winners)>1
    return z
def closure(n,R):
    if ref=='candidate':
        for k in range(n):
            R|={(x,y) for x in range(n) for y in range(n) if (x,k) in R and (k,y) in R}
    else:
        while True:
            nxt=R|{(x,t) for x,y in R for z,t in R if y==z}
            if nxt==R:return R
            R=nxt
    return R
def thin():
    # Localization in preorders. Parallel arrows are not collapsed in the DO model.
    z=Counter()
    n=4
    edges=list(combinations(range(n),2))
    for mask in range(64):
        R={e for i,e in enumerate(edges) if mask>>i&1}|{(i,i) for i in range(n)}
        if closure(n,R.copy())!=R:continue
        z['orders']+=1
        strict=sorted((i,j) for i,j in R if i!=j)
        for wm in range(1<<len(strict)):
            W={e for i,e in enumerate(strict) if wm>>i&1}
            L=closure(n,R|{(j,i) for i,j in W})
            witnesses=[v for v in product(range(2),repeat=n) if all(v[i]<=v[j] for i,j in R)
                and all(v[i]==v[j] for i,j in W)]
            for i,j in strict:
                if (i,j) in W:continue
                saved=(j,i) not in L
                check(saved==any(v[i]<v[j] for v in witnesses))
                z['saved' if saved else 'indirectLoss']+=1
            z['W']+=1
    return z
def domains():
    X=range(4)
    z=Counter()
    for f in product(range(2),repeat=4):
        good=[m for m in range(16) if len({f[i] for i in X if m>>i&1})==m.bit_count()]
        maximal=[m for m in good if all(m==n or (m&n)!=m for n in good)]
        z['maximal']+=len(maximal)
        z['greatest']+=any(all(m&n==n for n in good) for m in good)
        for d in product(X,repeat=2):
            recovered=sum((d[f[i]]==i)<<i for i in X)
            check(recovered in good)
            check(all(m&recovered==m for m in good if all(d[f[i]]==i for i in X if m>>i&1)))
            z['fixed']+=1
    return z
def higher():
    z=Counter()
    for bits in product(range(2),repeat=3):
        def works(x,patch):
            return all(x[i]^x[(i+1)%3]==bits[i] for i in patch)
        check(all(any(works(x,p) for x in product(range(2),repeat=3)) for p in combinations(range(3),2)))
        n=sum(works(x,range(3)) for x in product(range(2),repeat=3))
        check(n==(0 if sum(bits)%2 else 2))
        z['obstructed' if n==0 else 'two']+=1
    for n in range(2,10):
        for s in range(1<<n):
            check(any(all(i!=a for i in range(n) if s>>i&1) for a in range(n))==(s+1!=1<<n))
            z['subsets']+=1
    return z
def self_test():
    z=Counter()
    for v in product(range(2),repeat=4):
        rules=[v[:2],v[2:]]
        fits=[{b for b in range(2) if t[b]==b} for t in rules]
        common=fits[0]&fits[1]
        if common:z['safe']+=1
        elif all(fits):z['repairByContext']+=1
        else:z['diagonal']+=1
        check(bool(common)==any(all(t[b]==b for t in rules) for b in range(2)))
    return z
def siblings():
    def run(h):
        s=(1,1,1,0)
        for b in h:s=move(s,b,exact(s))
        return s
    def first(x,y,n):
        level=[(x,y,'')]
        for d in range(n+1):
            nxt=[]
            for a,b,w in level:
                on=exact(a)
                if on!=exact(b):return w
                if d<n:
                    for i in range(1+int(on)):
                        nxt.append((move(a,i,on),move(b,i,on),w+str(i)))
            level=nxt
        return None
    results=[]
    p='110'*8
    for k in range(1,8):
        x=run(p+'1011110000000'[:-k])
        y=run(p+'1011101110000000'[:-k])
        w=first(x,y,18)
        check(w and exact(x)==exact(y))
        sons=[first(move(x,i,exact(x)),move(y,i,exact(y)),len(w)-1) for i in (0,1)]
        check(any(t is not None and len(t)+1==len(w) for t in sons))
        check(all(t is None or len(t)+1==len(w) for t in sons))
        results.append([k,w,sons])
    return results
# Old code records key=skip and checks epoch separately. Retain just enough
# to distinguish forced True at 3 from False at 1 and 2.
sensors=[(0,0,1),(0,1,0),(1,0,0)]
choices=derive([0]*3,[0,0,1],sensors)
check(choices==[(0,)])
bit=sensors[choices[0][0]]
patch("                    last=seenAt.get(skip)","""                    key=bit[skip-1]
                    last=seenAt.get(key)""")
start=src.index("                    last=seenAt.get(key)")
stop=src.index("                    seenAt[skip]=t",start)+len("                    seenAt[skip]=t")
region=src[start:stop]
patch(region,region.replace('skip in rules','key in rules').replace('skip not in rules','key not in rules')
    .replace('[skip]','[key]').replace('get(skip,','get(key,'))
exec(compile(src,'R85CU','exec'))
newLoop=loop
original('ideal')
def pair():
    old=adaptive('auto','learn')
    new=newLoop('auto','learn')
    for k in ('done','issued','trace','replay','wait','wire','last','search','actualWrites'):
        check(new[k]==old[k])
    fields='create reuse retune retire revoked hold'.split()
    return dict(old={k:old[k] for k in fields},new={k:new[k] for k in fields},
        trace=old['trace'],done=old['done'],wait=old['wait'])
a=pair()
check(a['trace']=='530bf53f8702077bc6ceb3c6e4719c13bea8562bc83f14ffaf8f3206754debde')
stress=True
b=pair()
check(b['trace']=='fafa7b10065932eb6850653aff5c93fe1488b136190f6c3b0461534f23c6c2f8')
def adversary():
    # If the two fields are not both retained, no decoder for both decisions exists.
    xs=list(product(range(1,4),range(8),range(8)))
    need=[(s==3,issued==live) for s,issued,live in xs]
    cols=[[bit[s-1] for s,_,_ in xs],[int(i==v) for _,i,v in xs]]
    # Boolean authorization is checked against live epoch at each use.
    check(derive([0]*len(xs),need,cols)==[(0,1)])
    check(not derive([0]*len(xs),need,cols[:1]))
    check(not derive([0]*len(xs),need,cols[1:]))
    return dict(cases=len(xs),revoked=sum(i!=v for _,i,v in xs),minimum=2)
print(json.dumps(dict(adversarial=adversary(),orders=thin(),domains=domains(),catalog=catalog(),higher=higher(),siblings=siblings(),
 selfTest=self_test(),normal=a,stress=b,chosen=choices),sort_keys=True))
