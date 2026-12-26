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

cost={a:[0,0] for a in ['table','plan','fault','audit']}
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
        branches={}
        for hidden in people:
            live=people
            old=0
            last=None
            for t in range(16):
                start=tick()
                req=[(x,y) for x,y in combinations(live,2) if rows[x]!=rows[y]]
                need=sum(bits[p] for p in req)
                solutions=solve(need)
                m=pick(solutions,old)
                gs=selected(m)
                a=propose(rows,live,gs)
                charge('plan',start)
                start=tick()
                check(covers(m,need) and (a is None)==(not req))
                z['snapshots']+=1
                z['active']+=len(gs)
                z['activate']+=(m&~old).bit_count()
                z['release']+=(old&~m).bit_count()
                z['switch']+=m!=old
                z['Jchanges']+=last is not None and need!=last
                if last is not None:check(need&last==need and last!=need)
                branches.setdefault(t,set()).add(m)
                point=pick(solve(sum(bits[x,x] for x in live)),old)
                for name,atlas in [('chosen',gs),('six',groups[:6]),('all',groups),('point',selected(point)),('disjoint',single)]:
                    z[name+'Pairs']+=burden(live,atlas)
                    z[name+'Ports']+=len(atlas)
                    if propose(rows,live,atlas) is None and req:z[name+'FalseSilent']+=1
                z['pointGap']+=not covers(point,need)
                check(covers(63,need) and covers(4095,need))
                best=m.bit_count()
                minima=[u for u in solutions if u.bit_count()==best]
                z['ties']+=len(minima)>1
                z['largerMinimal']+=len(minima)!=len(solutions)
                if len(minima)>1:examples.setdefault('tie',[tail,live,minima[:2]])
                if len(minima)!=len(solutions):
                    examples.setdefault('larger',[tail,live,m,next(v for v in solutions if v.bit_count()>best)])
                digest.update(json.dumps([tail,live,m,a,point,solutions]).encode())
                charge('audit',start)
                if a is None:break
                start=tick()
                z['queries']+=1
                check(t<15 and all(v.bit_count()>best-1 for v in solutions))
                z['budgetHolds']+=1
                missing=sum(1<<i for i,s in enumerate(foot) if s&bits[req[0]])
                check(pick(solutions,m,missing) is None and not covers(4095^missing,need))
                z['unavailableHolds']+=1
                for i in ports(m):
                    z['faults']+=1
                    u=pick(solutions,m,1<<i)
                    check(u is not None and covers(u,need) and not u>>i&1)
                    b=propose(rows,live,selected(u))
                    check(b is not None and len({rows[x][b] for x in live})>1)
                    z['largerRepair']+=u.bit_count()>best
                    z['changedProbe']+=a!=b
                    z['repairLinks']+=(u&~m).bit_count()
                    digest.update(json.dumps([i,u,b]).encode())
                    if b!=a:examples.setdefault('reroute',[tail,live,m,i,u,words[a],words[b]])
                charge('fault',start)
                start=tick()
                reply=rows[hidden][a]
                new=tuple(i for i in live if rows[i][a]==reply)
                check(hidden in new and len(new)<len(live))
                live,old,last=new,m,need
                charge('plan',start)
            check(not need and not m)
            z['trials']+=1
        z['cacheMiss']+=solve.cache_info().misses
        z['branchPanels']+=any(len(v)>1 for v in branches.values())
        z['activeBranchPanels']+=any(len(v-{0})>1 for v in branches.values())
        z['panels']+=1
    output[k]=dict(stats=z,examples=examples,trace=digest.hexdigest())
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(output,sort_keys=True))
