"""R85BB isolated allocation study. Sentinel n denotes no service."""
from itertools import product,combinations
from functools import lru_cache
from collections import Counter
from time import process_time_ns as clock
from pathlib import Path
import hashlib,json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85ba_candidate as ba

def check(x):
    if not x:raise ValueError('audit mismatch')

def cost(i,p,n,h):
    return 0 if p==n or p==i else 1+h*(p%3+int(p==(i-1)%n))

def price(g,h):
    return sum(cost(i,p,len(g),h) for i,p in enumerate(g))

def people(g):
    return sum(1<<i for i,p in enumerate(g) if p!=len(g))

def graph(n,h,t,d,f):
    reserved={i for i in range(n) if d>>i&1 and i!=f and (t+i)%4<2}
    return tuple((i,) if i in reserved else tuple(sorted(p for p in ((i-1)%n,(i+1)%n)
        if p!=f and p not in reserved and not (h and i==n-1 and p==0)))
        if d>>i&1 else () for i in range(n))

def local(edges,t,d,directions):
    n=len(edges)
    g=[i if (i,)==v else n for i,v in enumerate(edges)]
    messages=0
    for sign in (1,-1):
        for k in range(n):
            i=(t+k)%n
            if g[i]!=n or not d>>i&1:continue
            messages+=1
            p=(i+sign*directions[i])%n
            if p in edges[i] and p not in g:g[i]=p
    return tuple(g),messages

def optimum(edges,h,protected=0):
    n=len(edges)
    @lru_cache(None)
    def solve(i,used):
        if i==n:return (0,0,())
        choices=[]
        for p in edges[i]+(() if protected>>i&1 or edges[i]==(i,) else (n,)):
            if p!=n and used>>p&1:continue
            tail=solve(i+1,used|(1<<p))
            if tail is None:continue
            a,b,g=tail
            choices.append((a-int(p!=n),b+cost(i,p,n,h),(p,)+g))
        return min(choices,default=None)
    r=solve(0,0)
    solve.cache_clear()
    return None if r is None else r[2]

def shortest(edges,g):
    n=len(g)
    layers=[(i,) for i in range(n) if g[i]==n and edges[i]]
    while layers:
        nxt=[]
        for path in layers:
            for p in edges[path[-1]]:
                if p in path[1::2]:continue
                if p not in g:return path+(p,)
                nxt.append(path+(p,g.index(p)))
        layers=nxt
    return ()

def witness(edges,mask):
    ids=[i for i in range(len(edges)) if mask>>i&1]
    for size in range(1,len(ids)+1):
        for q in combinations(ids,size):
            slots=set().union(*(edges[i] for i in q))
            if len(slots)<size:return q,tuple(sorted(slots))
    return None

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
