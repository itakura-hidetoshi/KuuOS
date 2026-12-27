"""K14 independent finite checks. No external actions."""
import runpy,sys,json,itertools,hashlib
from pathlib import Path
from collections import Counter,deque
from functools import lru_cache
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
mix=lib['mix']

@lru_cache(None)
def trees(n):
    if n==1:return (0,)
    return tuple((a,b) for i in range(1,n) for a in trees(i) for b in trees(n-i))

def encode(t):
    return '0' if t==0 else '1'+encode(t[0])+encode(t[1])
def parse(bits,ref):
    if ref:
        stack=[]
        for b in reversed(bits):
            if b=='0':stack.append(0)
            else:stack.append((stack.pop(),stack.pop()))
        assert len(stack)==1
        return stack[0]
    def step(i):
        if bits[i]=='0':return 0,i+1
        a,j=step(i+1)
        b,k=step(j)
        return (a,b),k
    t,i=step(0)
    assert i==len(bits)
    return t

def rotations(x):
    if x==0:return
    a,b=x
    if a!=0:yield (a[0],(a[1],b))
    for p in rotations(a):yield p,b
    for q in rotations(b):yield a,q

def check(ref):
    out={}
    alltrees=[x for n in range(1,10) for x in trees(n)]
    names={encode(x) for x in alltrees}
    assert len(names)==len(alltrees)
    edges=0
    for x in alltrees:
        assert parse(encode(x),ref)==x
        for t in rotations(x):
            assert t!=x and encode(t) in names
            edges+=1
    def routes(x):
        return sorted([l+1 for y in rotations(x) for l in routes(y)] or [0])
    assert routes((((0,0),0),0))==[2,3]
    out['syntax']=[len(names),edges]
    g=lib['graph'](ref)
    keys=sorted((i,j) for i,adj in enumerate(g) for j in adj|{i})
    # Each face has its own cyclic labelling. Only transitions are used by glue.
    co=Counter()
    for a,b in keys:
        patches=[i for i,z in enumerate(g) if {a,b}<=z|{i}]
        offsets={i:mix(i,a,b)%13 for i in patches}
        data={i:(a+2*b+offsets[i])%13 for i in patches}
        tr=lambda i,j,y:(y+offsets[j]-offsets[i])%13
        for i,j,k in itertools.product(patches,repeat=3):
            assert tr(j,k,tr(i,j,data[i]))==tr(i,k,data[i])
            co['triples']+=1
        def glue(loc):
            if ref:return all(tr(i,j,loc[i])==loc[j] for i in patches for j in patches)
            u=patches[0]
            return all(tr(i,u,loc[i])==loc[u] for i in patches)
        assert glue(data)
        co['glued']+=1
        data[patches[0]]=(data[patches[0]]+1)%13
        assert not glue(data)
        co['rejected']+=1
    out['charts']=co
    tests=Counter()
    for t in range(128):
        adj=[{j for j in z if mix(i,j,t)%5} for i,z in enumerate(g)]
        labels=[len(z) for z in adj]
        for x,y in itertools.permutations(range(len(g)),2):
            if labels[x]!=labels[y] or not adj[y]:continue
            if ref:
                q={labels[j] for j in adj[x] if all(labels[k]!=labels[j] for k in adj[y])}
            else:q={labels[j] for j in adj[x]}-{labels[j] for j in adj[y]}
            tests['pairs']+=1
            tests['nonempty']+=bool(q)
            tests['operations']+=len(q)
    out['generation']=tests
    # Five replicas; write to four, read three. Two survivors required per write/read overlap before loss.
    counters=Counter()
    nodes=set(range(5))
    for t in range(8192):
        copies=[[] for _ in nodes]
        read=set(sorted(nodes,key=lambda j:mix(j,t,71))[:3])
        lost=set(sorted(nodes,key=lambda j:mix(j,t,79))[:t%3])
        live={t}
        for i in range(max(0,t-23),t):
            if mix(i,t,97)%13==0:live.add(i)
        for i in live:
            for j in nodes-{mix(i,t,31)%5}:
                copies[j]+=[i]*(1+mix(j,t,i)%3)
        for j in lost:copies[j]=[]
        known=read-lost
        if ref:merged={i for i in live if known-{mix(i,t,31)%5}}
        else:merged={i for j in read for i in copies[j]}
        cert=all(i+8>t for i in merged)
        alias=any(i<t and i%8==t%8 for i in live)
        counters['unchecked']+=alias
        counters['ignoreLoss']+=alias and cert
        safe=cert and len(known)>=2
        counters['granted']+=safe
        counters['held']+=not safe
        assert not (safe and alias)
    out['replicas']=counters
    # One FIFO completion per frame, two outages then a guaranteed opportunity.
    for policy in ('fifo','lifo'):
        queue=deque()
        stats=Counter()
        for f in range(4096):
            for j in range(mix(7,f,11)%4):
                if len(queue)<16:queue.append(f)
                else:stats['overflow']+=1
            if queue:
                start=queue.popleft() if policy=='fifo' else queue.pop()
                retry=1+mix(5,f,23)%3
                latency=3*(f-start)+retry
                stats['done']+=1
                stats['late']+=latency>48
                stats['max']=max(stats['max'],latency)
                stats['retry']+=retry-1
        stats['waiting']=len(queue)
        stats['oldest']=3*(4096-min(queue,default=4096))
        out[policy]=stats
    assert not out['fifo']['late']
    # Worst-case miss construction and Bellman inequalities for the two modes.
    totals=[]
    for mode in (0,1):
        bank=list(range(48))
        cost=0
        prev=mode
        for t in range(1024):
            if ref:block=min(set(range(49))-{x//7 for x in bank})
            else:block=next(i for i in range(49) if all(x//7!=i for x in bank))
            req=list(range(7*block,7*block+7))
            assert set(bank).isdisjoint(req)
            lo=55+2*(1-prev)
            assert lo<=58+2*prev+2
            cost+=lo
            bank[0]=req[0]
            prev=1
        totals.append(cost)
    out['online']=totals
    return out
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    print(json.dumps(check(sys.argv[1]=='reference'),sort_keys=True))
