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

def allocate_capacity(opts,z):
    totals=[0]*4096
    for row in opts:totals[sum(1<<i for i in row)]+=1
    for i in N:
        for mask in range(4096):
            if mask>>i&1:totals[mask]+=totals[mask^(1<<i)]
    deficiency=max(n-8*s.bit_count() for s,n in enumerate(totals))
    opt=allocate(opts)
    check(len(opts)-len(opt)==deficiency)
    for name in ('trim','greedy','exact'):
        m={}
        cnt=Counter()
        for p,row in enumerate(opts):
            for i in (row[:1] if name=='trim' else row):
                if cnt[i]<8:
                    m[p]=i
                    cnt[i]+=1
                    break
        if name=='exact':m=opt
        checkassign(opts,m)
        check(len(m)<=len(opt))
        z[name+'Full']+=len(m)==len(opts)
        z[name+'Miss']+=len(opts)-len(m)
    z['supplyObstruction']+=deficiency>max(0,len(opts)-96)

def leaders(opts,view):
    return tuple(tuple(i for i in row if i==min(j for j in row if view[i]>>j&1)) for row in opts)

def current(epoch,mail):
    return {i for i,t in mail if t==epoch}

@lru_cache(None)
def scenario(req):
    z=Counter()
    start=tick()
    # All mutually discovered peers after CG intact convergence.
    opts=[tuple(i for i,g in enumerate(groups) if set(p)<=g) for p in req]
    full=ring.union(*(set(combinations(row,2)) for row in opts))
    intact,r0,credit=flood(full)
    check(set(intact)=={4095} and sum(credit.values())==132)
    order=sorted(full,key=lambda e:(credit[e],e))
    stale={e for e in full if dist(full-{e},*e)<99}
    z['simultaneousFailure']+=flood(full-stale)[0]!=intact
    plans={'full':full}
    for name,limit in [('tree',11),('short',2)]:
        active=full.copy()
        for e in order:
            if dist(active-{e},*e)<=limit:active.remove(e)
        check(all(dist(active,*e)<99 for e in full-active))
        plans[name]=active
    check(len(plans['tree'])==11)
    charge('planning',start)
    start=tick()
    internal={e for e in full if not cross(e)}
    split,rs,_=flood(internal)
    check(rs<=11 and set(split)=={63,4032})
    old=leaders(opts,split)
    check(all(len(row)==2 for row in old))
    z['splitPairs']+=len(old)
    for name,net in plans.items():
        view,diam,_=flood(net)
        check(view==intact)
        z[name+'edges']+=len(net)
        z[name+'diam']+=diam
        remembered=sorted((e for e in net if cross(e)),key=lambda e:(-credit[e],e))
        check(bool(remembered))
        z[name+'noProbeCensored']+=1
        z[name+'noProbeDuplicates']+=sum(len(row)>1 for row in leaders(opts,split))
        for period in [1,4]:
            # Immediate probe on loss; subsequent probes follow its timer.
            arm=name+str(period)+'_'
            probes=0
            awake=None
            for clock in range(1,28,period):
                contact=remembered[probes%len(remembered)]
                probes+=1
                if clock>11 and contact in full:
                    awake=clock-11
                    break
            check(awake is not None)
            lag=awake-1+diam
            check(lag<=16)
            # A successful probe announces the new epoch. Reset all views.
            winners=leaders(opts,view)
            for prior,now in zip(old,winners):
                check(current(2,[(i,1) for i in prior]+[(i,2) for i in now])=={min(prior)} and len(now)==1)
            maintenance=(11+17-awake)*len(net)+(11+awake-1)*len(internal)
            z[arm+'tx']+=2*(maintenance+probes)
            z[arm+'maintenance']+=maintenance
            z[arm+'lag']+=lag
            z[arm+'probes']+=probes
            z[arm+'merged']+=len(winners)
            z[arm+'changes']+=len(full-net)+2*len(net^internal)
    charge('recovery',start)
    start=tick()
    allocate_capacity(opts,z)
    charge('matching',start)
    return z,hashlib.sha256(str((req,sorted(credit.items()),[sorted(v) for v in plans.values()],sorted(z.items()))).encode()).digest()

cost={a:[0,0] for a in ['table','plan','planning','recovery','matching']}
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
allstats=sum((x['stats'] for x in output.values()),Counter())
def pareto(z):
    points={name+period:[z[name+period+'_'+key] for key in ('tx','lag','maintenance')] for name in ('full','tree','short') for period in '14'}
    return sorted(n for n,x in points.items() if not any(y!=x and all(a<=b for a,b in zip(y,x)) for y in points.values()))
out={'panels':output,'pareto':pareto(allstats),'stats':allstats}
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(out,sort_keys=True))
