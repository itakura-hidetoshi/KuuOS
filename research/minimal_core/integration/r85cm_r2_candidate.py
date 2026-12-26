def check(v):
    if not v:raise ValueError('R85CD invariant')

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def predict(w):
    m=sum(w)
    p=(w[0]+2*w[1]+3*w[2])/(4*m)
    return p,H(p)-((w[0]+w[2])*H(.25)+w[1])/m

def update(w,y):
    a=[v*(1 if y is None else j if y else 4-j) for j,v in enumerate(w,1)]
    return tuple(21*x+sum(a) for x in a)

def decide(arm,w,skips):
    if arm=='always' or skips==3:return True
    if arm=='joint' and skips:return False
    p,ig=predict(w)
    return p+(0 if arm=='cost' else ig)>=.6

from itertools import permutations,product
from collections import Counter,deque
from math import log2,gcd
import json,sys,time,hashlib
start=time.process_time_ns()

def plan(u,opts,slots):
    q=deque([(u,[])])
    seen=set()
    while q:
        p,path=q.popleft()
        for i in opts[p]:
            if i in seen:continue
            seen.add(i)
            proposal=path+[(i,slots[i],p)]
            if slots[i]==None:return proposal
            q.append((slots[i],proposal))
    return []

def maximum(opts):
    states={0}
    for row in opts:
        states|={s|1<<i for s in states for i in row if not s>>i&1}
    return max(s.bit_count() for s in states)

def normalize(w):
    g=gcd(*w)
    return tuple(x//g for x in w)

from heapq import heappush,heappop

def async_match(retry):
    z=Counter()
    for seed in range(256):
        opts=[[i for i in range(6) if mix(seed,p,i)%4==0 or i==p%3] for p in range(8)]
        slots=[None]*6
        lock={}
        events=[]
        moving=set()
        def schedule(u,t,kind='seek',path=(),j=0):
            heappush(events,(t+1+mix(seed,u,t+31*j)%5,u,kind,path,j))
        def release(u):
            for i in list(lock):
                if lock[i]==u:del lock[i]
        for u in range(8):schedule(u,0)
        last=0
        while events:
            t,u,kind,path,j=heappop(events)
            order=sorted(i for i,_,_ in path)
            if kind=='seek':
                if u in slots:continue
                path=plan(u,opts,slots)
                if path:schedule(u,t,'reserve',path)
                elif retry and t<160:schedule(u,t)
                continue
            if kind=='reserve':
                i=order[j]
                if i in lock or slots[i]!=next(old for b,old,p in path if b==i):
                    z['conflicts']+=1
                    release(u)
                    if retry and t<160:schedule(u,t)
                    continue
                lock[i]=u
                if j+1<len(path):schedule(u,t,kind,path,j+1)
                else:schedule(u,t,'put',path,len(path)-1)
                continue
            i,old,p=path[j]
            check(lock[i]==u)
            if kind=='put':
                if j:
                    b=path[j-1][0]
                    check(slots[b]==p and lock[b]==u)
                    slots[b]=None
                    moving.add(p)
                    schedule(u,t,'finish',path,j)
                    continue
            else:moving.remove(p)
            check(slots[i] is None and p not in slots and i in opts[p])
            slots[i]=p
            check(len(set(slots)-{None})==6-slots.count(None))
            if j:schedule(u,t,'put',path,j-1)
            else:
                z['multi']+=len(path)>1
                last=t
                release(u)
        check(not lock and not moving)
        gap=maximum(opts)-(6-slots.count(None))
        check(gap>=0)
        z['maximalCount']+=gap==0
        z['gap']+=gap
        z['latestCommit']=max(last,z['latestCommit'])
    return dict(z)

# Finite controller: redundant copy bit, FIFO of three input bits,
# output depends on the two newest samples.
def minimum():
    states=range(16)
    def out(s):return int((s&3)==3)
    def step(s,a):return ((s<<1)|a)&15
    ids=[out(s) for s in states]
    while True:
        rows=[(out(s),ids[step(s,0)],ids[step(s,1)]) for s in states]
        new=[rows.index(row) for row in rows]
        if ids==new:break
        ids=new
    return dict(classes=len(set(ids)),bits=(len(set(ids))-1).bit_length(),labels=ids)

def closed(arm,mode):
    z=Counter()
    digest=hashlib.sha256()
    for seed in range(64):
        w=(1,1,1)
        skip=0
        pending=[]
        sealed=set()
        issued=set()
        applied=set()
        b=0
        busy=[0,0,0]
        feedback=False
        for t in range(320):
            epoch=(t>=40)+(t>=72)
            cut=40<=t<72
            if t<128:
                z['monitor']+=feedback or not (arm=='joint' and skip in (1,2))
                on=feedback or decide(arm,w,skip)
                z['forced']+=feedback
                y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
                direct=on and not cut
                w=update(w,y if direct else None)
                skip=0 if on else skip+1
                if not direct and mode!='keep':w=normalize(w)
                z['bits']+=sum(x.bit_length() for x in w)
                z['direct']+=direct
                delay=1 if direct else 2+mix(seed,2,t)%8
                if y:
                    issued.add(t)
                    heappush(pending,(t+delay,t,epoch,0))
                elif mode!='noCert':
                    # Issuer atomically closes this unused sequence number.
                    heappush(pending,(t+delay,t,-1,0))
            feedback=False
            while pending and pending[0][0]==t:
                _,k,g,n=heappop(pending)
                if g<0:
                    check(k not in issued)
                    if k>=b:sealed.add(k)
                    continue
                if k<b or k in sealed:
                    z['falseReject']+=k not in applied
                    z['replay']+=k in applied
                    continue
                z['attempts']+=1
                owner=(k+epoch)%3
                avail=[j for j in range(3) if busy[j]<=t and (not cut or j==2)]
                if g!=epoch or not avail:
                    feedback=True
                    z['stale']+=g!=epoch
                    z['deferred']+=1
                    if mode!='noRetry':heappush(pending,(t+1+mix(seed,k,n)%4,k,epoch,n+1))
                    continue
                a=owner if owner in avail else min(avail)
                z['reassigned']+=a!=owner
                feedback=feedback or a!=owner
                busy[a]=t+2
                z['duplicates']+=k in applied
                applied.add(k)
                sealed.add(k)
                z['wait']+=t-k
                digest.update(bytes([seed,k,a,epoch]))
                heappush(pending,(t+1+mix(seed,1,k)%13,k,g,n))
            if mode=='timeout' and b<128 and b+3<=t:sealed.add(b)
            if b in sealed:
                sealed.remove(b)
                b+=1
            z['records']+=len(sealed)
        z['issued']+=len(issued)
        z['executed']+=len(applied)
        z['notDone']+=len(issued-applied)
        z['frontier']+=b
        z['remaining']+=len(pending)
    return dict(z,trace=digest.hexdigest())

out=dict(match=[async_match(False),async_match(True)],minimum=minimum(),
    closed={arm+'-'+mode:closed(arm,mode) for arm,mode in [('active','guard'),('joint','keep'),('joint','guard'),('joint','noRetry'),('joint','noCert'),('joint','timeout')]})
check(out['closed']['joint-keep']['trace']==out['closed']['joint-guard']['trace'])
with open(sys.argv[1],'w') as f:json.dump(dict(cpu_ns=time.process_time_ns()-start),f)
print(json.dumps(out,sort_keys=True))
