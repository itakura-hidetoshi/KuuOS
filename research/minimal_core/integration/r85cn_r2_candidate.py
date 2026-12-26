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
    return p,H(p)-((w[0]+w[2])/m*H(.25)+w[1]/m)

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

from itertools import combinations
def classes():
    # Finite variant: 12 positive weight units, three skip levels and a restart.
    init=((4,4,4),0)
    def transition(s,y):
        w,k=s
        on=decide('joint',w,k)
        u=update(w,y if on else None)
        d=sum(u)
        v=[1+9*x//d for x in u]
        for i in sorted(range(3),key=lambda i:-(9*u[i]%d))[:12-sum(v)]:v[i]+=1
        return (tuple(v),0 if on else k+1)
    states=[init]
    for s in states:
        for y in range(2):
            a=transition(s,y)
            if a not in states:states.append(a)
    actions=[int(decide('joint',*s)) for s in states]
    nxt=[[states.index(transition(s,y)) for y in range(2)] for s in states]
    ids=actions[:]
    sizes=[]
    while True:
        sizes.append(len(set(ids)))
        rows=[(a,ids[i],ids[j]) for a,(i,j) in zip(actions,nxt)]
        new=[rows.index(row) for row in rows]
        if len(set(new))==len(set(ids)):break
        ids=new
    # Rebuild a dense minimal table and exercise it across inputs.
    reps=sorted(set(ids))
    encoded=[reps.index(i) for i in ids]
    for i,v in enumerate(encoded):
        j=encoded.index(v)
        check(actions[i]==actions[j] and all(encoded[a]==encoded[b] for a,b in zip(nxt[i],nxt[j])))
    return dict(states=len(states),partition=sizes,bits=(len(reps)-1).bit_length())

def witnesses():
    # Fixed 5 durable voters for a given (writer,offset) key. Test a competing
    # expiry quorum after an issuance quorum; dropped votes may be reused.
    z=Counter()
    for issue,close in product(combinations(range(5),3),repeat=2):
        for lost in [None,0]:
            table={v:True for v in issue}
            table.pop(lost,None)
            for v in close:table.setdefault(v,False)
            conflict=all(not table[v] for v in close)
            check(conflict==(not ((set(issue)&set(close))-{lost})))
            z[str(lost)]+=conflict
    return z

def loop(mode):
    z=Counter()
    digest=hashlib.sha256()
    for seed in range(16):
        slots=[None]*4
        ends=[0]*4
        locks={}
        pending=[]
        opts={}
        stamps={}
        sealed=set()
        frontier=[0,0,0]
        done=set()
        w=(1,1,1)
        skip=0
        feedback=False
        cache={}
        logs=[{} for _ in range(5)]
        last=0
        def queue(t,k,event,payload=()):
            heappush(pending,(t,k,event,payload))
            z['events']+=1
        def release(k):
            for i in list(locks):
                if locks[i]==k:del locks[i]
        def retry(k,t):
            nonlocal feedback
            release(k)
            feedback=True
            if mode!='noRetry':queue(t+1+mix(seed,k,t)%5,k,'ask')
        for t in range(1536):
            epoch=min(t,1023)//128
            cut=t<1024 and 48<=t%128<64
            if t<1024 and t%128 in (0,55,92):
                cache.clear()
                z['cold']+=1
            if t<1024:
                on=feedback or decide('joint',w,skip)
                z['monitor']+=feedback or skip in (0,3)
                y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
                d=on and not cut
                z['direct']+=d
                w=update(w,y if d else None)
                if mode!='raw' and max(w).bit_length()>96:
                    w=normalize(w)
                    z['compress']+=1
                skip=0 if on else skip+1
                z['bits']+=sum(v.bit_length() for v in w)
                opts[t]=[t%4] if t%3==0 else [t%4,(t+1)%4]
                z['issued']+=y
                queue(t+(1 if d else 2+mix(seed,3,t)%6),t,'issue' if y else 'expire')
            feedback=False
            for i,k in enumerate(slots):
                if k is None or i in locks or ends[i]>t:continue
                slots[i]=None
                if stamps[k]!=epoch:
                    z['stale']+=1
                    retry(k,t)
                    continue
                check(k not in done and k//3>=frontier[k%3] and k not in sealed)
                done.add(k)
                sealed.add(k)
                z['wait']+=t-k
                z['maxWait']=max(z['maxWait'],t-k)
                last=t
                digest.update(str((seed,k,t,i)).encode())
                queue(t+1+mix(seed,1,k)%13,k,'replay')
            while pending and pending[0][0]==t:
                _,k,event,P=heappop(pending)
                if event=='replay':
                    check(k in sealed or k//3<frontier[k%3])
                    z['replay']+=1
                    continue
                if event in ('issue','expire'):
                    # Producers use disjoint key spaces. No global sequencer.
                    # Per-key signer set is fixed; links to three are lost in a cut.
                    voters=[(k+j)%5 for j in range(5) if not cut or (k+j)%5<2][:3]
                    z['voteMsgs']+=2*len(voters)
                    for v in voters:check(logs[v].setdefault(k,event)==event)
                    if len(voters)<3:
                        if mode!='noRetry':queue(t+3,k,event)
                        continue
                    if event=='expire':
                        sealed.add(k)
                        continue
                    event='ask'
                if event=='ask':
                    # Fresh authorization from three of the four members in
                    # this generation, after receiving a durable epoch fence.
                    token=cache.get(k%3)
                    if token!=epoch:
                        live=[(epoch+j)%5 for j in range(4) if not cut or (epoch+j)%5<2][:3]
                        z['authMsgs']+=len(live)*2
                        if len(live)<3:
                            retry(k,t)
                            continue
                        cache[k%3]=epoch
                        z['regained']+=1
                    stamps[k]=epoch
                    path=plan(k,opts,slots)
                    if not path or (mode=='single' and len(path)>1):
                        retry(k,t)
                        continue
                    queue(t+1,k,'reserve',(tuple(path),0))
                    continue
                path,j=P
                if event=='reserve':
                    i=sorted(b for b,_,_ in path)[j]
                    old=next(o for b,o,_ in path if b==i)
                    if i in locks or slots[i]!=old or stamps[k]!=epoch:
                        z['conflicts']+=1
                        retry(k,t)
                        continue
                    locks[i]=k
                    if j+1<len(path):queue(t+1,k,event,(path,j+1))
                    else:queue(t+1,k,'put',(path,len(path)-1))
                    continue
                i,old,p=path[j]
                check(locks[i]==k and slots[i] is None)
                if j and event=='put':
                    b=path[j-1][0]
                    check(locks[b]==k and slots[b]==p)
                    slots[b]=None
                    queue(t+1,k,'finish',P)
                    continue
                check(p not in slots and i in opts[p])
                slots[i]=p
                ends[i]=t+3
                if j:queue(t+1,k,'put',(path,j-1))
                else:
                    z['augmented']+=len(path)>1
                    feedback=feedback or len(path)>1
                    release(k)
            for source in range(3):
                key=3*frontier[source]+source
                if key in sealed:
                    frontier[source]+=1
                    if mode!='keep':sealed.remove(key)
            z['records']+=len(sealed)
            z['durableVotes']+=sum(map(len,logs))
            z['locks']+=len(locks)
        check(not pending and not locks and slots==[None]*4)
        z['done']+=len(done)
        z['frontier']+=sum(frontier)
        z['last']=max(last,z['last'])
    check(z['replay']==z['done'])
    if mode!='noRetry':check(z['done']==z['issued'] and z['frontier']==16384)
    return dict(z,trace=digest.hexdigest())

out=dict(witnesses=witnesses(),minimum=classes(),runs={m:loop(m) for m in ['joint','raw','keep','single','noRetry']})
check(out['runs']['joint']['trace']==out['runs']['raw']['trace']==out['runs']['keep']['trace'])
with open(sys.argv[1],'w') as f:json.dump(dict(cpu_ns=time.process_time_ns()-start),f)
print(json.dumps(out,sort_keys=True))
