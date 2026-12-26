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

def choose(ids,old,epoch,msg,reverse=False):
    known=up=0
    for i,t,v in msg:
        if epoch==t:
            known|=i
            if v:up|=i
    if known!=sum(ids) or not up:return 0
    if up&old:return old
    return 1<<(up.bit_length()-1) if reverse else up&-up

def providers(p):
    return tuple(1<<i for i,s in enumerate(foot) if s&bits[p])
# Ports are represented by one-hot IDs. Zero means HOLD.
@lru_cache(None)
def fresh(ids,old,failed):
    # Epoch-normalized complete mailbox, projected to this pair only.
    return choose(ids,old,1,[(i,1,not i&failed) for i in ids])

def repair(boxes,previous,down):
    result=[]
    for ids,old in zip(boxes,previous):
        result.append(fresh(ids,old,sum(i for i in ids if i&down)))
    return result

def union(grants):
    return sum(set(grants))

def transfer(before,after,down):
    lost=gaps=0
    for i,j in zip(before,after):
        active=i&~down
        lost+=bool(i&down)
        check(not j&down)
        overlap=active|j
        final=overlap&~(i&~j)
        check(final==j)
        if active and j:
            gaps+=not (active and overlap and final)
    check(not gaps)
    return lost

outages=[sum(1<<i for i in part) for n in (1,2) for part in combinations(range(12),n)]
series=[(1<<i)-1 for i in range(1,13)]+[4096-(1<<i) for i in range(1,13)]
cost={a:[0,0] for a in ['table','plan','local','fault','serial','audit']}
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
                start=tick()
                boxes=[providers(p) for p in req]
                up=[]
                alt=[]
                cold=[]
                for p,ids in zip(req,boxes):
                    msg=[(i,t,True) for i in ids]
                    up.append(choose(ids,inc.get(p,0),t,msg))
                    alt.append(choose(ids,rev.get(p,0),t,msg,True))
                    cold.append(choose(ids,0,t,msg,True))
                previous=inc
                inc=dict(zip(req,up))
                rev=dict(zip(req,alt))
                charge('local',start)
                start=tick()
                for p,ids,i,j in zip(req,boxes,up,alt):
                    msg=[(u,t,True) for u in ids]
                    check(i in ids and j in ids and choose(ids,previous.get(p,0),t,msg[::-1])==i)
                    check(not choose(ids,i,t,msg[1:]))
                    check(not choose(ids,i,t,msg[1:]+[(ids[0],t-1,True)]))
                    z['status']+=len(ids)
                    z['ack']+=1
                    z['missingHold']+=1
                    z['staleHold']+=1
                    z['orderMatch']+=1
                asc,desc=union(up),union(alt)
                check(covers(asc,need) and covers(desc,need))
                z['nonterminal']+=1
                z['localActive']+=asc.bit_count()
                z['minimum']+=m.bit_count()
                z['reverseActive']+=desc.bit_count()
                z['different']+=asc!=desc
                z['priorityGrantGapsIfReleaseFirst']+=sum(i!=j for i,j in zip(up,cold))
                z['prioritySiteGapsIfReleaseFirst']+=not covers(asc&union(cold),need)
                transfer(up,cold,0)
                z['plannedGaps']+=0
                safe=sum(1<<i for i in range(12) if covers(4095^(1<<i),need))
                z['safeSingles']+=safe.bit_count()
                if not covers(4095^safe,need):
                    z['simultaneousLoss']+=1
                    examples.setdefault('simultaneous',[tail,hidden,t,safe,asc,desc])
                digest.update(str((tail,hidden,t,a,m,up,alt)).encode())
                charge('audit',start)
                start=tick()
                for down in outages:
                    grants=repair(boxes,up,down)
                    name='single' if down.bit_count()==1 else 'double'
                    z[name+'LostPairs']+=transfer(up,grants,down)
                    ok=all(grants)
                    check(ok==covers(4095^down,need)==covers(union(grants),need))
                    z[name+'OK' if ok else name+'Hold']+=1
                    z[name+'RepairedPairs']+=sum(bool(i&down and j) for i,j in zip(up,grants))
                    digest.update(str(grants).encode())
                charge('fault',start)
                start=tick()
                prior=up
                first=recovered=None
                for step,down in enumerate(series,1):
                    current=repair(boxes,prior,down)
                    z['serialLostPairs']+=transfer(prior,current,down)
                    ok=all(current)
                    check(ok==covers(4095^down,need)==covers(union(current),need))
                    if not ok and first is None:first=step
                    if ok and first and recovered is None:recovered=step
                    z['serialHold']+=not ok
                    prior=current
                    digest.update(str(current).encode())
                check(first and recovered and all(prior))
                z['lossStep'+str(first)]+=1
                z['recoverStep'+str(recovered)]+=1
                z['restored']+=1
                z['ownerChanged']+=prior!=up
                z['setChanged']+=union(prior)!=asc
                charge('serial',start)
                start=tick()
                reply=rows[hidden][a]
                new=tuple(i for i in live if rows[i][a]==reply)
                check(hidden in new and len(new)<len(live))
                live,old=new,m
                charge('plan',start)
            check(not need and not m)
            z['trials']+=1
    output[k]=dict(stats=z,examples=examples,trace=digest.hexdigest())
check(sum(x['stats']['snapshots'] for x in output.values())==1974)
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(output,sort_keys=True))
