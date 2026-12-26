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

outages=[sum(1<<i for i in part) for n in (1,2) for part in combinations(range(12),n)]
def spread(net,labels,reverse):
    new=[]
    for i,g in enumerate(net):
        v=labels[i]
        for j in ports(g)[::(-1 if reverse else 1)]:v|=labels[j]
        new.append(v)
    return tuple(new)

def elect(me,known):
    return me if known&-known==me else 0

def reserve(v,old):
    first=v&-v
    spare=v^first
    return first,first|(spare&-spare if old&~v else 0),first|(spare&-spare)
def accept(epoch,t,v):
    return v if epoch==t else 0

@lru_cache(None)
def base(down):
    alive=4095^down
    net=tuple(((1<<((i-1)%12))|(1<<((i+1)%12)))&alive if alive>>i&1 else 0 for i in range(12))
    distance=[]
    for i in range(12):
        d={i:0} if alive>>i&1 else {}
        queue=list(d)
        for j in queue:
            for k in ports(net[j]):
                if k not in d:d[k]=d[j]+1;queue.append(k)
        distance.append(d)
    return net,tuple(sum(1<<j for j in d) for d in distance),max(max(d.values(),default=0) for d in distance)

@lru_cache(None)
def gossip(shared,down,expand,reverse=False):
    net,oracle,diam=base(down)
    view=tuple((1<<i)&~down for i in range(12))
    initial=sum(g.bit_count() for g in net)
    tx=copies=0
    first=None
    for r in range(1,12):
        tx+=sum(g.bit_count() for g in net)
        copies+=sum(g.bit_count()*v.bit_count() for g,v in zip(net,view))
        view=spread(net,view,reverse)
        if r==1:partial=view
        if expand:
            # shared[i] is only used on origins whose records have arrived.
            net=tuple(g|sum(1<<j for j in ports(v&s) if view[j]>>i&1)
                      for i,(g,v,s) in enumerate(zip(net,view,shared)))
            check(all(net[j]>>i&1 for i in range(12) for j in ports(net[i])))
        if first is None and view==oracle:first=r
    check(view==oracle and first<=diam and (expand or first==diam))
    return view,partial,first,(sum(g.bit_count() for g in net)-initial)//2,tx,copies

@lru_cache(None)
def scenario(req):
    z=Counter()
    ad=[frozenset(p for p in req if set(p)<=g) for g in groups]
    shared=tuple(sum(1<<j for j in range(12) if i!=j and ad[i]&ad[j]) for i in range(12))
    physical=[sum(1<<i for i in range(12) if p in ad[i]) for p in req]
    check(all(v.bit_count()>=2 for v in physical))
    trace=hashlib.sha256()
    for down in [0]+outages:
        label=['intact','single','double'][down.bit_count()]
        start=tick()
        data=gossip(shared,down,True)
        view,partial,r,added,tx,copies=data
        charge('discovery',start)
        start=tick()
        plain=gossip((0,)*12,down,False)
        check(view==plain[0])
        if not down:check(data==gossip(shared,0,True,True))
        for i in ports(4095^down):
            check((accept(2,2,view[i])|accept(2,1,1<<i))==view[i] and not accept(2,1,1<<i))
            z['staleRejected']+=1
        for key,value in zip(['rounds','links','tx','copies','baseRounds','baseTx','baseCopies'],[r,added,tx,copies,plain[2],plain[4],plain[5]]):
            z[label+key]+=value
        z[label+'cases']+=1
        z[label+'faster']+=r<plain[2]
        charge('controls',start)
        start=tick()
        missing=duplicate=early=isolated=False
        counts=Counter()
        grants=[]
        for p,v in zip(req,physical):
            avail=v&~down
            ids=[1<<i for i in ports(avail)]
            # Only origins advertising this pair in a local view take part.
            chosen=sum(elect(i,v&view[i.bit_length()-1]) for i in ids)
            components=len({view[i] for i in ports(avail)})
            check(bool(chosen)==bool(avail) and chosen.bit_count()==components)
            grants.append(chosen)
            missing|=not avail
            duplicate|=components>1
            early|=sum(elect(i,v&partial[i.bit_length()-1]) for i in ids).bit_count()>1
            isolated|=len(ids)>1
            z[label+'missingPairs']+=not avail
            z[label+'duplicatePairs']+=components>1
            if down==0:
                counts[chosen]+=1
                z['capMiss']+=counts[chosen]>8
            if down.bit_count()==1:
                # Both intact and single-fault rings are connected.
                known=v&view[ports(chosen)[0]]
                one,adaptive,two=reserve(known,v)
                check(one==chosen and reserve(v,avail)[1].bit_count()==1)
                z['contract']+=adaptive.bit_count()==2
                for arm,x in zip(('one','adaptive','two'),(one,adaptive,two)):
                    z[arm+'Grants']+=x.bit_count()
                    # Among the 11 distinct further failures, exactly one
                    # removes the last grant iff there is only one grant.
                    z[arm+'Loss']+=x.bit_count()==1
        z[label+'missing']+=missing
        z[label+'duplicate']+=duplicate
        z[label+'earlyDup']+=early
        z[label+'isolatedDup']+=isolated
        if not down:z['capFailed']+=any(n>8 for n in counts.values())
        trace.update(str((down,view,grants)).encode())
        charge('election',start)
    return z,trace.digest()

cost={a:[0,0] for a in ['table','plan','discovery','controls','election']}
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
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(output,sort_keys=True))
