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

def decision(s):
    a,b,c,k=s
    if k:return k==3
    n=a+b+c
    p=(a+2*b+3*c)/(4*n)
    v=p+H(p)-((a+c)/n*H(.25)+b/n)
    if abs(v-.6)<1e-12:raise ValueError('near threshold')
    return v>=.6
def step(s,y,units=None):
    w=s[:3];k=s[-1]
    on=decision(s) or y>=2
    u=[x*(j if y%2 else 4-j) if on and y<4 else x for j,x in enumerate(w,1)]
    n=sum(u)
    v=[21*x+n for x in u]
    if units:
        d=sum(v)
        z=[1+(units-3)*x//d for x in v]
        for i in sorted(range(3),key=lambda i:-((units-3)*v[i]%d))[:units-sum(z)]:z[i]+=1
        v=z
    else:
        g=gcd(*v)
        v=[i//g for i in v]
    return (*v,0 if on else k+1)
def adapt(units):
    states=[(units//3,)*3+(0,)]
    edges=[]
    for s in states:
        row=[]
        for y in range(5):
            u=step(s,y,units)
            if u not in states:states.append(u)
            row.append(states.index(u))
        edges.append(row)
    # Compute the coarsest stable partition for each declared input alphabet.
    def minimize(k):
        labels=list(map(decision,states))
        while True:
            table={}
            new=[table.setdefault((labels[i],tuple(labels[a] for a in row[:k])),len(table)) for i,row in enumerate(edges)]
            if len(table)==len(set(labels)):break
            labels=new
        for i,j in enumerate(new):
            h=new.index(j)
            assert decision(states[i])==decision(states[h])
            assert all(new[a]==new[b] for a,b in zip(edges[i][:k],edges[h][:k]))
        return new
    small,full=minimize(2),minimize(5)
    # Retain a refinement tag only on fibers which split after enabling extra inputs.
    back=[sorted({f for s,f in zip(small,full) if s==i}) for i in set(small)]
    for s,f in zip(small,full):
        assert back[s][back[s].index(f)]==f
    z=Counter()
    # Infer changes from the past only. The next input can still surprise us.
    for tagMode in (True,False):
        st=0
        code=full[0]
        w=(1,1,1)
        prev=False
        for t in range(4096):
            wide=decide('active',w,0)
            rep=full.index(code)
            if tagMode:
                z['wide']+=wide
                z['switches']+=wide!=prev
                z['flatBits']+=(len(set(full))-1).bit_length()
            if not wide:
                group=back[small[rep]]
                tag=group.index(code) if tagMode else 0
                code=group[tag]
                if tagMode:
                    z['tags']+=len(group)>1
                    z['bits']+=(len(back)-1).bit_length()+(len(group)-1).bit_length()
            elif tagMode:z['bits']+=(len(set(full))-1).bit_length()
            rep=full.index(code)
            change=mix(31,2,t)%8 < (6 if (t//64)%2 else 1)
            y=2+mix(32,3,t)%3 if change else mix(33,4,t)%2
            if tagMode:
                z['surprise']+=change and not wide
                check(code==full[st])
            z['mismatch'+str(tagMode)]+=decision(states[st])!=decision(states[rep])
            code=full[edges[rep][y]]
            st=edges[st][y]
            w=normalize(update(w,change))
            prev=wide
    return dict(z,states=len(states),plain=len(back),expanded=len(set(full)))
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
        base=[[0,0,0] for _ in range(5)]
        roster=list(range(5))
        search=(1,1,1)
        sleep=0
        def accepts(v,k,kind):
            return k//3>=base[v][k%3] and logs[v].get(k,kind)==kind
        def compact(v):
            for src in range(3):
                b=frontier[src]
                if base[v][src]<b:
                    z['boundaryMsgs']+=1
                    for offset in range(base[v][src],b):
                        logs[v].pop(3*offset+src,None)
                    base[v][src]=b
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
            if t and t<1024 and t%128 in (0,92):
                v=(t//128)%5
                # Replace one voter or reboot it. The old identity is fenced
                # before installing the snapshot in its logical seat.
                old=roster[v]
                if t%128==0:roster[v]=5+t//128
                z['joins']+=old!=roster[v]
                z['restarts']+=old==roster[v]
                z['copyUnits']+=3+len(logs[v])
                base[v],logs[v]=list(base[v]),dict(logs[v])
                check(all(not accepts(v,k,'expire') and not accepts(v,k,'issue')
                          for k in range(t) if k//3<base[v][k%3]))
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
                    for v in voters:
                        check(accepts(v,k,event))
                        logs[v][k]=event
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
                    free=next((i for i in opts[k] if slots[i] is None),None)
                    if free is not None:path=[(free,None,k)]
                    else:
                        wake=mode not in ('single','infer','retained','greedy') or (mode in ('infer','retained','greedy') and decide('cost' if mode=='greedy' else 'active',search,sleep))
                        if mode in ('infer','retained','greedy'):z['gate']+=1
                        path=plan(k,opts,slots) if wake else []
                        z['search']+=wake
                        z['nap']+=not wake
                        z['probe']+=wake and sleep==3
                        sleep=0 if wake else min(3,sleep+1)
                        if mode in ('infer','retained','greedy'):
                            search=normalize(update(search,bool(path) if wake else None))
                            z['gatePeak']=max(z['gatePeak'],sum(x.bit_length() for x in search))
                    if not path:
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
            if mode!='retained' and not cut and t%8==7:
                for v in range(5):compact(v)
            z['durableVotes']+=sum(map(len,logs))
            z['frontierUnits']+=15
            z['gateBitTicks']+=sum(x.bit_length() for x in search) if mode in ('infer','retained','greedy') else 0
            z['locks']+=len(locks)
        if mode!='retained':
            check(not any(logs))
            check(all(not accepts(v,k,'expire') and not accepts(v,k,'issue') for v in range(5) for k in range(1024)))
        check(not pending and not locks and slots==[None]*4)
        z['done']+=len(done)
        z['frontier']+=sum(frontier)
        z['last']=max(last,z['last'])
    check(z['replay']==z['done'])
    if mode!='noRetry':check(z['done']==z['issued'] and z['frontier']==16384)
    return dict(z,trace=digest.hexdigest())


out=dict(votes=witnesses(),adaptive=adapt(24),runs={m:loop(m) for m in ('infer','retained','always','single','greedy')})
check(out['runs']['infer']['trace']==out['runs']['retained']['trace'])
with open(sys.argv[1],'w') as f:json.dump(dict(cpu_ns=time.process_time_ns()-start),f)
print(json.dumps(out,sort_keys=True))
