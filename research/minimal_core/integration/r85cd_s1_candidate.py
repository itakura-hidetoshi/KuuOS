"""R85CD. Local search on the exact CC filter."""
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

def predict(labels,group):
    c=Counter(labels[i] for i in group)
    top=max(c.values())
    tied=sorted(y for y,n in c.items() if n==top)
    return tied[0],len(tied)>1,len(c)>1
words=list(product(range(4),repeat=4))
cost={'one':[0,0],'audit':[0,0]}
output={}
for k in (9,13):
    info=Counter()
    totals=Counter()
    targets={''.join(map(str,w)):Counter() for w in words}
    witness={}
    for tail in product(range(4),repeat=2):
        t=tick()
        hs=[p*3+tail for p in product(range(4),repeat=2)]
        truth=[model(k,h) for h in hs]
        labels={w:tuple(f(w) for f in truth) for w in words}
        charge('audit',t)
        for j in people:
            t=tick()
            counts,steps,live=controller(k,hs,truth[j],'one',[])
            charge('one',t)
            t=tick()
            totals.update(counts)
            for n,q,r,old,new in steps:
                info[str(len(old))+'/'+str(len(new))]+=1
            for w,labs in labels.items():
                y=labs[j]
                key=''.join(map(str,w))
                z=targets[key]
                first,t0,amb=predict(labs,people)
                z['initial']+=first==y
                z['initialTie']+=t0
                prev=first
                for n,q,r,old,new in steps:
                    cur,tie,rem=predict(labs,new)
                    z['sameStep']+=prev==cur
                    z['worseStep']+=prev==y!=cur
                    z['betterStep']+=prev!=y==cur
                    z['deepResolved']+=len(q)==3 and amb and not rem
                    prev,amb=cur,rem
                final,t1,unresolved=predict(labs,live)
                check(final==prev)
                z['final']+=final==y
                z['finalTie']+=t1
                z['unresolved']+=unresolved
                z['changed']+=first!=final
                z['better']+=first!=y==final
                z['worse']+=first==y!=final
                for tag,condition in [('unresolved',unresolved),('worse',first==y!=final),('better',first!=y==final)]:
                    if condition and tag not in witness:witness[tag]=[tail,j,key,live,first,final,y]
            charge('audit',t)
    output[k]=dict(targets=targets,witness=witness,totals=totals,information=info)
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(output,sort_keys=True,separators=(',',':')))
