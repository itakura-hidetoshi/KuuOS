"""R85CD. Local search on the exact CC filter."""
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

people=tuple(range(16))
panels=list(combinations(range(4),2))
def controller(k,hs,ask,arm,initial):
    models=[model(k,h) for h in hs]
    @lru_cache(None)
    def value(i,w):return models[i](w)
    groups=[(i,) for i in range(4)] if arm=='point' else panels
    depth=2 if arm=='short' else 3
    stats=Counter()
    seen=list(initial)
    live=tuple(i for i in people if all(value(i,w)==r for w,r in seen))
    sleep=set()
    steps=[]
    for round_id in range(16):
        requests=[]
        for g in groups:
            if g in sleep:
                stats['skip']+=1
                continue
            stats['scans']+=1
            part=[i for i in live if i//4 in g]
            if len(part)>1:
                for w in grow(depth):
                    stats['tested']+=1
                    if split([value(i,w) for i in part]):
                        requests.append(w)
                        break
                else:
                    if arm!='awake':sleep.add(g)
            elif arm!='awake':sleep.add(g)
        if not requests:
            check(arm=='awake' or len(sleep)==len(groups))
            stats['cacheEntries']=value.cache_info().currsize
            return stats,steps,live
        check(round_id<15)
        unique=set(requests)
        stats['proposals']+=len(requests)
        stats['duplicates']+=len(requests)-len(unique)
        ordered=sorted(unique,key=lambda w:(-split([value(i,w) for i in live]),len(w),w))
        batch=ordered[:2 if arm=='two' else 1]
        stats['deferred']+=len(ordered)-len(batch)
        for w in batch:
            old=live
            r=ask(w)
            live=tuple(i for i in live if value(i,w)==r)
            steps.append((round_id+1,w,r,old,live))
            stats['probes']+=1
            stats['depth'+str(len(w))]+=1
            stats['redundant']+=old==live
        check(len(live)<len(steps[-len(batch)][3]))
    raise ValueError('limit')

def mode(labels,live):
    return min(Counter(labels[i] for i in live).items(),key=lambda t:(-t[1],t[0]))[0]

def consistent(sections):
    book={}
    for s in sections:
        for i,r in s.items():
            if book.setdefault(i,r)!=r:return False
    return True

def evaluate(k,tail):
    hs=[p*3+tail for p in product(range(4),repeat=2)]
    words=[w for n in range(4) for w in product(range(4),repeat=n)]
    oracle=[]
    for h in hs:
        def truth(w):
            v=feed(k,h+w)
            return select(v,v,h+w,k)
        oracle.append({w:truth(w) for w in words+[(3,)*4]})
    labels=[row[(3,)*4] for row in oracle]
    profiles=[tuple(row[w] for w in words) for row in oracle]
    sections=[{i:profiles[i] for i in people if i//4 in g} for g in panels]
    check(consistent(sections))
    sections[1][0]=(-1,)+profiles[0][1:]
    check(not consistent(sections))
    return hs,oracle,labels,profiles

arms=['one','awake','two','point','short','wake']
cost={a:[0,0] for a in arms+['audit']}
data={}
for k in [9,13]:
    stats={a:Counter() for a in arms}
    examples=dict(deep=None,short=None,point=None,stale=None,worse=None)
    info=Counter()
    digest=hashlib.sha256()
    for tail in product(range(4),repeat=2):
        t=tick()
        hs,oracle,labels,profiles=evaluate(k,tail)
        charge('audit',t)
        for j in people:
            def done(group):return len({profiles[i] for i in group})==1
            for arm in arms:
                if arm=='wake' and not primary:continue
                initial=[(w,r) for _,w,r,_,_ in primary[:-1]] if arm=='wake' else []
                t=tick()
                counts,steps,live=controller(k,hs,lambda w:oracle[j][w],arm,initial)
                charge(arm,t)
                t=tick()
                z=stats[arm]
                z.update(counts)
                z['trials']+=1
                current=tuple(i for i in people if all(oracle[i][w]==r for w,r in initial))
                if arm=='wake':
                    z['staleFalse']+=not done(current)
                    if not done(current) and examples['stale'] is None:examples['stale']=[tail,j,initial]
                third=current
                for n,w,r,old,new in steps:
                    check(current==old and r==oracle[j][w])
                    current=tuple(i for i in old if oracle[i][w]==r)
                    check(current==new and j in current)
                    if n<=3:third=new
                    if arm=='one':
                        info[str(len(old))+'/'+str(len(new))]+=1
                        a,b=mode(labels,old),mode(labels,new)
                        z['unchanged']+=a==b
                        z['before']+=a==labels[j]
                        z['after']+=b==labels[j]
                        z['worse']+=a==labels[j] and b!=labels[j]
                        z['better']+=a!=labels[j] and b==labels[j]
                        if a==labels[j]!=b and examples['worse'] is None:examples['worse']=[tail,j,w,a,b]
                        if len(w)==3 and examples['deep'] is None:examples['deep']=[tail,j,w,old,new]
                check(current==live and j in live)
                z['hold3']+=not done(third)
                z['unsafeSilence']+=not done(live)
                if arm in ('short','point'):
                    z['hold']+=len(live)>1
                    if not done(live) and examples[arm] is None:examples[arm]=[tail,j,live]
                else:check(done(live))
                if arm=='one':primary=steps
                if arm=='awake':check(steps==primary)
                digest.update(json.dumps([arm,tail,j,steps,live]).encode())
                charge('audit',t)
    data[k]=dict(stats=stats,examples=examples,information=info,digest=digest.hexdigest(),conflictsRejected=16)
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(data,sort_keys=True))
