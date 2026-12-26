"""R85CE. Exact covers on internally generated pair demands."""
from collections import Counter
from itertools import product
from time import process_time_ns as cpu, perf_counter_ns as wall
import hashlib, json, sys

def likelihood(k,h,a):
    if not h:return [16]*4
    hi=1+15*k
    return [16,16 if len(h)<2 else hi if a==h[-2] else 1,
            hi if a==(h[-1]+1)%k else 1,
            16 if len(h)<2 else hi if a==(h[-2]+1)%k else 1]

def advance(v,l):
    a,b,c,d=v[0]*l[0],v[1]*l[1],v[2]*l[2],v[3]*l[3]
    t=a+b+c+d
    return [28*a+t,28*b+t,28*c+t,28*d+t]

def test(l,u,i):
    if l[i]>=sum(u)-u[i]:return True
    if u[i]<sum(l)-l[i]:return False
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

def model(k,h):
    states={():feed(k,h)}
    def state(w):
        if w not in states:
            states[w]=advance(state(w[:-1]),likelihood(k,h+w[:-1],w[-1]))
        return states[w]
    def ask(w):
        v=state(w)
        return select(v,v,h+w,k)
    return ask

def grow(depth):
    queue=[()]
    for w in queue:
        yield w
        if len(w)<depth:queue.extend(w+(a,) for a in range(4))

def split(v):
    return (len(v)**2-sum(n*n for n in Counter(v).values()))//2

from itertools import combinations
from functools import lru_cache
def check(v):
    if not v:raise ValueError('R85CD invariant')
def tick():return cpu(),wall()
def charge(arm,t):
    for i,v in enumerate(tick()):cost[arm][i]+=v-t[i]

def catalogue():
    unions=[0]*4096
    for m in range(1,4096):
        bit=m&-m
        unions[m]=unions[m-bit]|foot[bit.bit_length()-1]
    def solve(need):
        return [m for m,u in enumerate(unions) if need&u==need and
                all(need&unions[m^(1<<i)]!=need for i in ports(m))]
    return solve

def propose(rows,live,groups):
    choices=[]
    for g in groups:
        part=[x for x in live if x in g]
        if len(part)>1:
            for a in range(85):
                if len({rows[i][a] for i in part})>1:
                    choices.append(a)
                    break
    if not choices:return None
    return min(choices,key=lambda a:(-split([rows[i][a] for i in live]),a))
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
    adj=[[j for j in N if edge(i,j) in edges] for i in N]
    view=[1<<i for i in N]
    credit=Counter()
    last=0
    for r in range(1,12):
        old=view[:]
        for i in N:
            for j in adj[i]:
                gain=old[j]&~view[i]
                if gain:
                    credit[edge(i,j)]+=gain.bit_count()
                    view[i]|=gain
                    last=r
    return tuple(view),last,credit

def dist(edges,a,b):
    d={a:0}
    q=[a]
    for i in q:
        for j in N:
            if j not in d and edge(i,j) in edges:
                d[j]=d[i]+1
                if j==b:return d[j]
                q.append(j)
    return 99

def allocate(opts):
    slot={}
    def aug(p,seen):
        for i in opts[p]:
            for t in range(8):
                u=8*i+t
                if u in seen:continue
                seen.add(u)
                if u not in slot or aug(slot[u],seen):
                    slot[u]=p
                    return True
        return False
    for p in range(len(opts)):aug(p,set())
    return {p:u//8 for u,p in slot.items()}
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
