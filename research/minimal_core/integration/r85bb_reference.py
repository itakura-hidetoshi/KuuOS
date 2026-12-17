"""R85BB isolated allocation study. Sentinel n denotes no service."""
from itertools import product,combinations
from functools import lru_cache
from collections import Counter
from time import process_time_ns as clock
from pathlib import Path
import hashlib,json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85ba_reference as ba

def check(x):
    if not x:raise ValueError('audit mismatch')

def cost(i,p,n,h):
    return 0 if p==n or p==i else 1+h*(p%3+int(p==(i-1)%n))

def price(g,h):
    return sum(cost(i,p,len(g),h) for i,p in enumerate(g))

def people(g):
    return sum(1<<i for i,p in enumerate(g) if p!=len(g))

def graph(n,h,t,d,f):
    def self_use(i):
        return i!=f and d&(2**i) and ((i+t)%4 in [0,1])
    rows=[]
    for i in range(n):
        if self_use(i):rows.append((i,))
        elif not d&(1<<i):rows.append(())
        else:rows.append(tuple(p for p in range(n) if (p-i)%n in (1,n-1)
                         and not self_use(p) and p!=f and (not h or i-p!=n-1)))
    return tuple(rows)

def local(edges,t,d,directions):
    n=len(edges)
    assigned={i:i for i in range(n) if i in edges[i]}
    attempts=0
    for round_id in (0,1):
        bids={}
        for i in range(n):
            if i in assigned or not (1<<i)&d:continue
            attempts+=1
            target=(i+(-1)**round_id*directions[i])%n
            if target in edges[i] and target not in assigned.values():
                bids.setdefault(target,[]).append(i)
        for p,ids in bids.items():assigned[min(ids,key=lambda i:(i-t)%n)]=p
    return tuple(assigned.get(i,n) for i in range(n)),attempts

def optimum(edges,h,protected=0):
    n=len(edges)
    opts=[v if i in v or (protected>>i)&1 else (n,)+v for i,v in enumerate(edges)]
    def key(g):
        total=sum(1+(p%3+int((i-p)%n==1))*h for i,p in enumerate(g) if p!=n and p!=i)
        return g.count(n),total,g
    return min((g for g in product(*opts) if len(set(g)-{n})+g.count(n)==n),key=key,default=None)

def shortest(edges,g):
    n=len(g)
    inv={p:i for i,p in enumerate(g) if p<n}
    def paths(i,seen):
        for p in edges[i]:
            if p in seen:continue
            if p not in inv:yield (i,p)
            else:
                for tail in paths(inv[p],seen|{p}):yield (i,p)+tail
    return min((q for i,x in enumerate(g) if x==n for q in paths(i,set())),
               key=lambda q:(len(q),q),default=())

def witness(edges,mask):
    cols=[sum(1<<p for p in row) for row in edges]
    bad=[]
    q=mask
    while q:
        bits=0
        ids=tuple(i for i in range(len(edges)) if q>>i&1)
        for i in ids:bits|=cols[i]
        if bits.bit_count()<len(ids):
            bad.append((len(ids),ids,tuple(i for i in range(len(edges)) if bits>>i&1)))
        q=(q-1)&mask
    return min(bad)[1:] if bad else None

def validate(edges,g):
    n=len(g)
    check(len(set(g)-{n})==n-g.count(n))
    check(all((p==n or p in edges[i]) and (i not in edges[i] or p==i) for i,p in enumerate(g)))

@lru_cache(20000)
def augment(edges,g):
    n=len(g)
    bounded=g
    paths=[]
    while True:
        q=shortest(edges,g)
        if not q:return bounded,g,tuple(paths)
        u=list(g)
        for i,p in zip(q[::2],q[1::2]):u[i]=p
        nxt=tuple(u)
        validate(edges,nxt)
        check(nxt.count(n)==g.count(n)-1 and not people(g)&~people(nxt))
        if len(q)<=4 and bounded==g:bounded=nxt
        paths.append(q)
        g=nxt

def regression():
    n=diff=gap=0
    for t,need,pref,f in product(range(4),product((False,True),repeat=4),
                                product((-1,1),repeat=4),range(-1,4)):
        g,msg=ba.assign('L',t,need,pref,f)
        r,_=ba.second(t,msg,g,f)
        m,_=ba.assign('M',t,need,pref,f)
        d=sum(1<<i for i,b in enumerate(need) if b)
        e=graph(4,0,t,d,f)
        check(local(e,t,d,pref)[0]==r and people(m)==people(optimum(e,0)))
        gap+=r.count(4)!=m.count(4)
        diff+=people(r)!=people(m)
        n+=1
    check((n,gap,diff)==(5120,0,128))
    return n,gap,diff

def panel(n,h):
    z=Counter()
    retirement=Counter()
    samples={}
    wins=[0]*n
    losses=[0]*n
    trace=hashlib.sha256()
    retired=hashlib.sha256()
    for t,d,f in product(range(4),range(1<<n),range(-1,n)):
        edges=graph(n,h,t,d,f)
        m=optimum(edges,h)
        validate(edges,m)
        cm=price(m,h)
        pm=people(m)
        if f<0:
            for dead in sorted(set(m)-{n}):
                after=graph(n,h,t,d,dead)
                best=optimum(after,h)
                safe=optimum(after,h,pm)
                cut=witness(after,pm)
                check((safe is None)==(cut is not None))
                validate(after,best)
                same=best.count(n)==m.count(n)
                check(best.count(n)>=m.count(n))
                changed=bool(pm&~people(best))
                retirement.update(tested=1,same=int(same),canonical_loss=int(changed))
                if safe is None:
                    kind='same_unprotected' if same else 'lost_count'
                else:
                    validate(after,safe)
                    check(not pm&~people(safe) and same)
                    kind='alternate' if changed else 'canonical'
                    retirement.update(cost_before=cm,cost_after=price(safe,h),
                                      higher=int(price(safe,h)>cm))
                retirement[kind]+=1
                case=(t,d,dead,m,best,safe,cut)
                samples.setdefault(kind,case)
                retired.update(str(case).encode())
        for pref in product(*[(-1,1) if d>>i&1 else (1,) for i in range(n)]):
            g,attempts=local(edges,t,d,pref)
            x,a,paths=augment(edges,g)
            validate(edges,g)
            check(a.count(n)==m.count(n) and price(a,h)>=cm)
            pg,pa=people(g),people(a)
            check(not pg&~pa)
            delta=pa^pm
            if delta:
                for i in range(n):
                    if delta>>i&1:
                        if pa>>i&1:wins[i]+=1
                        else:losses[i]+=1
            rg=g.count(n)-m.count(n)
            xg=x.count(n)-m.count(n)
            length=max((len(p)//2-1 for p in paths),default=0)
            z.update(states=1,attempts=attempts,R_gap=int(rg>0),X_gap=int(xg>0),
                     missing_R=rg,missing_X=xg,moved=sum(len(p)//2-1 for p in paths),
                     Rserved=n-g.count(n),Aserved=n-a.count(n),identity_diff=int(delta!=0),
                     R_cost=price(g,h),A_cost=price(a,h),M_cost=cm,cost_excess=int(price(a,h)>cm))
            z['max_moves']=max(z['max_moves'],length)
            case=(t,d,f,pref,g,x,a,m,paths)
            if rg:samples.setdefault('gap',case)
            if xg:samples.setdefault('bounded_gap',case)
            if delta:samples.setdefault('identity',case)
            trace.update(str(case).encode())
    check(z['states']==4*(n+1)*3**n and sum(wins)==sum(losses))
    augment.cache_clear()
    return dict(counts=z,retirement=retirement,samples=samples,wins=wins,losses=losses,
                trace=trace.hexdigest(),handoffs=retired.hexdigest())

if __name__=='__main__':
    start=clock()
    reg=regression()
    data={str(n)+tag:panel(n,h) for n in (4,6,8) for h,tag in enumerate('UH')}
    print(json.dumps(dict(regression=reg,panels=data),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=clock()-start)))
