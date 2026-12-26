"""R85CE. Exact covers on internally generated pair demands."""
from collections import Counter
from itertools import product
from time import process_time_ns as cpu, perf_counter_ns as wall
import hashlib, json, sys

def likelihood(k,h,a):
    targets=[None,h[-2] if len(h)>1 else None,(h[-1]+1)%k if h else None,
             (h[-2]+1)%k if len(h)>1 else None]
    return [16 if x is None else 1+15*k*int(x==a) for x in targets]

def advance(v,l):
    r=list(map(int.__mul__,v,l))
    return [sum((29 if j==i else 1)*x for j,x in enumerate(r)) for i in range(4)]

def test(l,u,i):
    if l[i]>=sum(u[:i]+u[i+1:]):return True
    if sum(l[:i]+l[i+1:])>u[i]:return False
    return None

def select(l,u,h,k):
    first=test(l,u,1)
    if first is None:return None
    if first:return 2
    if len(set(h[-8:]))>4:return k
    second=test(l,u,2)
    return None if second is None else k if second else 4

def feed(k,h):
    x=[1]*4
    for j,a in enumerate(h):
        x=advance(x,likelihood(k,h[max(0,j-2):j],a))
    return x

def capacity(k,h,v):
    if 2*v[1]>=sum(v):return 2
    return 4 if len(set(h[-8:]))<=4 and 2*v[2]<sum(v) else k

def model(k,h):
    return lambda w:capacity(k,h+w,feed(k,h+w))

def grow(depth):
    def words(n):
        if n==0:
            yield ()
        else:
            for a in range(4):
                for rest in words(n-1):yield (a,)+rest
    for n in range(depth+1):yield from words(n)

def split(v):
    return sum(x!=y for i,x in enumerate(v) for y in v[:i])

from itertools import combinations
from functools import lru_cache
def check(v):
    if not v:raise ValueError('R85CD invariant')
def tick():return cpu(),wall()
def charge(arm,t):
    for i,v in enumerate(tick()):cost[arm][i]+=v-t[i]

def catalogue():
    # Generate inclusion-minimal hitting sets incrementally.
    provider=[[1<<i for i,g in enumerate(groups) if x in g and y in g] for x,y in pairs]
    def solve(need):
        sets={0}
        for b,edge in enumerate(provider):
            if not need>>b&1:continue
            pool={s|i for s in sets for i in edge}
            minimal=[]
            for s in sorted(pool,key=int.bit_count):
                if not any(t&s==t for t in minimal):minimal.append(s)
            sets=set(minimal)
        return sorted(sets)
    return solve

def propose(rows,live,groups):
    options=set()
    for g in groups:
        local=list(combinations(sorted(set(live)&set(g)),2))
        first=[next((a for a,(v,w) in enumerate(zip(rows[i],rows[j])) if v!=w),85) for i,j in local]
        if first and min(first)<85:options.add(min(first))
    if not options:return None
    return max(options,key=lambda a:(sum(rows[i][a]!=rows[j][a] for i,j in combinations(live,2)),-a))
people=tuple(range(16))
groups=[{x for x in people if f(x) in pair} for f in (lambda x:x//4,lambda x:x%4) for pair in combinations(range(4),2)]
single=[{x for x in people if x//4==j} for j in range(4)]
pairs=[(x,y) for x in people for y in people if x<=y]
bits={p:1<<i for i,p in enumerate(pairs)}
foot=[sum(bits[x,y] for x,y in pairs if x in g and y in g) for g in groups]
def ports(m):return [i for i in range(12) if m>>i&1]
def selected(m):return [groups[i] for i in ports(m)]
def pick(solutions,old,failed=0):
    eligible=[m for m in solutions if not m&failed]
    if not eligible:return None
    return min(eligible,key=lambda m:(m.bit_count(),(old^m).bit_count(),m))
def burden(live,gs):
    return sum(n*(n-1)//2 for n in (len(set(live)&g) for g in gs))
def covers(m,need):
    union=0
    for i in ports(m):union|=foot[i]
    return need&union==need

def flood(edges):
    d=[[0 if i==j else 1 if edge(i,j) in edges else 99 for j in N] for i in N]
    for k in N:
        for i in N:
            for j in N:d[i][j]=min(d[i][j],d[i][k]+d[k][j])
    credit=Counter()
    for i in N:
        for src in N:
            if 0<d[i][src]<99:
                j=next(j for j in N if d[i][j]==1 and d[j][src]+1==d[i][src])
                credit[edge(i,j)]+=1
    return tuple(sum(1<<j for j in N if d[i][j]<99) for i in N),max(v for row in d for v in row if v<99),credit

def dist(edges,a,b):
    seen={a}
    for r in range(1,12):
        seen=seen|{u for i,j in edges if i in seen or j in seen for u in (i,j)}
        if b in seen:return r
    return 99

def allocate(opts):
    # Alternating BFS on capacitated bins, no slot expansion.
    bins=[set() for _ in N]
    for start in range(len(opts)):
        queue=[start]
        via={}
        origin={start:None}
        done=False
        for p in queue:
            for i in reversed(opts[p]):
                if i in via:continue
                via[i]=p
                if len(bins[i])<8:
                    while i is not None:
                        v=via[i]
                        bins[i].add(v)
                        i=origin[v]
                        if i is not None:bins[i].remove(v)
                    done=True
                    break
                for v in sorted(bins[i]):
                    if v not in origin:
                        origin[v]=i
                        queue.append(v)
            if done:break
    return {p:i for i,row in enumerate(bins) for p in row}
N=range(12)
def edge(i,j):return (min(i,j),max(i,j))
ring={edge(i,(i+1)%12) for i in N}
def cross(e):return e[0]<6<=e[1]
def checkassign(opts,m):
    check(all(i in opts[p] for p,i in m.items()))
    check(max(Counter(m.values()).values(),default=0)<=8)

def accept(bag,p):
    ordered=sorted(bag|{p})
    bag.clear()
    bag.update(ordered[:8])
    return ordered[-1] if len(ordered)>8 else None

def deliver(view,d,payload):
    view[d]=sum(1<<i for i in set(ports(view[d])).union(ports(payload)))

def update(w,y):
    a=w if y is None else tuple(x*m for x,m in zip(w,((1,2,3) if y else (3,2,1))))
    return tuple(sum((22 if i==j else 1)*x for j,x in enumerate(a)) for i in range(3))

def predict(w):
    p=.5+(w[2]-w[0])/(4*sum(w))
    gain=sum((v/sum(w))*(x*log2(x/p)+(1-x)*log2((1-x)/(1-p))) for x,v in zip((.25,.5,.75),w))
    return p,gain
from collections import deque
from math import log2
from heapq import heappop,heappush

def negotiate(opts,stack):
    held=[set() for _ in N]
    sent=[0]*len(opts)
    q=deque(range(len(opts)))
    assigned={}
    evictions=0
    while q:
        p=q.pop() if stack else q.popleft()
        check(p not in assigned)
        i=opts[p][sent[p]]
        sent[p]+=1
        loser=accept(held[i],p)
        if loser is not None:
            if loser!=p:
                check(assigned.pop(loser)==i)
                evictions+=1
            if sent[loser]<len(opts[loser]):q.append(loser)
        if loser!=p:assigned[p]=i
        check(len(held[i])<=8 and len(assigned)==sum(map(len,held)))
    for p,row in enumerate(opts):
        for i in row:
            if i==assigned.get(p):break
            check(len(held[i])==8 and max(held[i])<p)
    checkassign(opts,assigned)
    return assigned,sum(sent),evictions

from itertools import permutations

def improve(opts,a):
    sent=changes=0
    for root in range(len(opts)):
        if root in a:continue
        queue=deque([(root,[])])
        visited=set()
        while queue:
            p,path=queue.popleft()
            for i in opts[p]:
                if i in visited:continue
                visited.add(i)
                sent+=1
                here=sorted(u for u,v in a.items() if v==i)
                route=path+[(p,i)]
                if len(here)<8:
                    a.update(route)
                    changes+=len(path)
                    queue.clear()
                    break
                queue.extend((u,route) for u in here)
        checkassign(opts,a)
    return sent,changes

def ballots():
    z=Counter()
    for order in permutations(product(range(2),range(3))):
        for reset in [False,True]:
            grants=[set(),set()]
            for v in range(3):
                for part in ([order[:3],order[3:]] if reset and v==0 else [order]):
                    us=[u for u,x in part if v==x]
                    if us:grants[us[0]].add(v)
            for k in (1,2,3):
                n=sum(len(g)>=k for g in grants)
                z[f'{reset}/{k}/{n}']+=1
    return z

def combined(arm):
    z=Counter()
    for seed in range(64):
        w=(1,1,1)
        skips=0
        for t in range(128):
            z['checks']+=not (arm=='joint' and skips in (1,2))
            on=decide(arm,w,skips)
            y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
            cut=40<=t<72
            # Direct observation unavailable during partition. Alternate legs
            # reach a local proxy only when both reservations are valid.
            direct=on and not cut
            legs=(t%7!=0,t%11!=0)
            w=update(w,y if direct else None)
            skips=0 if on else skips+1
            z['missing']+=not direct
            if not y:continue
            z['demand']+=1
            if not direct and not all(legs):
                z['routeHold']+=1
                continue
            z['detour']+=not direct
            # Outside cut, one owner sees all. In cut the second sees two
            # voters unless voter 2 is down. No vote reuse across operations.
            views=([0],[1,2] if t%5 else [1]) if cut else ([0,1,2],[])
            winners=[u for u,v in enumerate(views) if any(a in v and b in v for a,b in combinations(range(3),2))]
            check(len(winners)<=1)
            if not winners:z['voteHold']+=1
            spent=set()
            for u in winners*2:
                if u in spent:z['replayRejected']+=1
                else:
                    spent.add(u)
                    z['effects']+=1
    check(z['effects']+z['routeHold']+z['voteHold']==z['demand'])
    return z

@lru_cache(None)
def scenario(req):
    opts=[tuple(i for i,g in enumerate(groups) if set(p)<=g) for p in req]
    z=Counter()
    start=tick()
    opt=allocate(opts)
    checkassign(opts,opt)
    charge('optimum',start)
    start=tick()
    a,n,e=negotiate(opts,False)
    b,m,f=negotiate(opts,True)
    check(a==b and n==m and len(a)<=len(opt))
    z.update(dict(full=len(a)==len(req),optimal=len(a)==len(opt),miss=len(req)-len(a),
                  optMiss=len(req)-len(opt),optFull=len(req)==len(opt),proposals=n,
                  fifoEvictions=e,lifoEvictions=f))
    before=len(a)
    sent,changes=improve(opts,a)
    check(len(a)==len(opt))
    z.update(dict(extra=len(a)-before,changed=int(len(a)>before),requests=sent,reassigned=changes))
    charge('negotiation',start)
    return z,hashlib.sha256(str(sorted(a.items())).encode()).digest()

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def reconnect(seed,retry):
    # Simulator time orders events only. Nodes have no global version.
    view=[63 if i<6 else 4032 for i in N]
    last=Counter()
    seq=Counter()
    events=[]
    z=Counter()
    reached=None
    for i in N:
        for j in ((i+1)%12,(i-1)%12):
            heappush(events,(mix(seed,i*12+j,0)%4,1,i,j,0,0))
    while events:
        time,send,i,j,s,payload=heappop(events)
        if time>=128:break
        if send:
            boundary=(i<6)!=(j<6)
            if boundary and not retry:continue
            seq[i,j]+=1
            sn=seq[i,j]
            z['attempts']+=1
            heappush(events,(time+2+mix(seed,i*12+j,1)%4,1,i,j,0,0))
            if boundary and time<11:continue
            at=time+1+mix(seed,i*12+j,sn+1)%5
            for delay in (0,3):
                heappush(events,(at+delay,0,i,j,sn,view[i]))
        elif s<=last[i,j]:
            z['stale']+=1
        else:
            last[i,j]=s
            deliver(view,j,payload)
            if reached is None and all(x==4095 for x in view):reached=time
    check((reached is not None)==retry)
    z['unmerged']=0
    for p in combinations(people,2):
        ids=[i for i,g in enumerate(groups) if set(p)<=g]
        leaders=[i for i in ids if i==min(j for j in ids if view[i]>>j&1)]
        check(len(leaders)==(1 if retry else 2))
        z['unmerged']+=len(leaders)>1
    if retry:z['ticks']=reached-11
    else:z['censored']=1
    return z

links=(0,1,2,3,6,7,8,9)
def permit(v,legs):
    return all(issued==v and free and pinned for issued,free,pinned in legs)

def certificates():
    z=Counter()
    active=ring|{(i,i+2) for i in links}
    for i in links:
        for x,y in product(range(4),repeat=2):
            legs=[(int(j!=1),j!=2,j!=3) for j in (x,y)]
            ok=permit(1,legs)
            check(ok==(x==y==0))
            z['allow' if ok else 'hold']+=1
        check((i,i+1) in ring and (i+1,i+2) in ring)
    check(flood(active)[0]==flood(ring)[0])
    tri=set(combinations(range(3),2))
    check(all(dist(tri-{e},*e)==2 for e in tri) and dist(set(),0,1)==99)
    z['unsafeTriangle']=1
    return z

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def decide(arm,w,skips):
    if arm=='always' or skips==3:return True
    if arm=='joint' and skips:return False
    p,ig=predict(w)
    return p+(0 if arm=='cost' else ig)>=.6

def stream(env,arm):
    z=Counter()
    digest=hashlib.sha256()
    loss=brier=info=0.
    for seed in range(64):
        for i in links:
            w=(1,1,1)
            skips=0
            raw=[]
            for t in range(128):
                awake=not (arm=='joint' and 0<skips<3)
                z['monitor']+=awake
                active=decide(arm,w,skips)
                # The next bit is generated only after the guard is sealed.
                high={'low':False,'high':True,'switch':t//32%2,'alternating':t%2}[env]
                y=int(mix(seed,i,t)%4<(3 if high else 1))
                p,ig=predict(w)
                loss-=log2(p if y else 1-p)
                brier+=(p-y)**2
                info+=ig if active else 0
                z['constantMistakes']+=int(y!=0)
                z['n']+=1
                z['miss']+=y and not active
                z['edge']+=active
                z['wake']+=bool(skips and active)
                z['tx']+=1+y if active else 2*y
                if active:raw.append(y)
                else:check(permit(1,[(1,True,True)]*2))
                w=update(w,y if active else None)
                if arm=='joint':raw.clear()
                z['recordTicks']+=len(raw)
                skips=0 if active else skips+1
                check(skips<=3)
                digest.update(bytes((int(active),y)))
    return dict(stats=z,logBits=round(loss,6),brier=round(brier,6),expectedInfoBits=round(info,6),trace=digest.hexdigest())
cost={a:[0,0] for a in ['table','plan','optimum','negotiation','network','always','cost','active','joint']}
output={}
for k in (9,13):
    z=Counter()
    examples={}
    digest=hashlib.sha256()
    for tail in product(range(4),repeat=2):
        start=tick()
        words=tuple(grow(3))
        check(len(words)==85)
        models=[model(k,p*3+tail) for p in product(range(4),repeat=2)]
        rows=[tuple(f(w) for w in words) for f in models]
        solve=lru_cache(None)(catalogue())
        charge('table',start)
        for hidden in people:
            live=people
            old=0
            inc={}
            rev={}
            for t in range(16):
                start=tick()
                req=[(x,y) for x,y in combinations(live,2) if rows[x]!=rows[y]]
                need=sum(bits[p] for p in req)
                m=pick(solve(need),old)
                a=propose(rows,live,selected(m))
                check(covers(m,need) and (a is None)==(not req))
                z['snapshots']+=1
                charge('plan',start)
                if a is None:break
                result,stamp=scenario(tuple(req))
                start=tick()
                z.update(result)
                digest.update(stamp)
                reply=rows[hidden][a]
                new=tuple(i for i in live if rows[i][a]==reply)
                check(hidden in new and len(new)<len(live))
                live,old=new,m
                charge('plan',start)
            check(not need and not m)
            z['trials']+=1
    output[k]=dict(stats=z,trace=digest.hexdigest())
check(sum(x['stats']['snapshots'] for x in output.values())==1974)
stats=sum((x['stats'] for x in output.values()),Counter())
check(stats['optMiss']==4160 and stats['optFull']==1014)

out=dict(capacity=stats,panels=output,ballots=ballots(),combined={a:combined(a) for a in ('active','joint')})
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(out,sort_keys=True))
