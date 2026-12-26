def check(v):
    if not v:raise ValueError('R85CD invariant')

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def predict(w):
    p=.5+(w[2]-w[0])/(4*sum(w))
    gain=sum((v/sum(w))*(x*log2(x/p)+(1-x)*log2((1-x)/(1-p))) for x,v in zip((.25,.5,.75),w))
    return p,gain

def update(w,y):
    a=w if y is None else tuple(x*m for x,m in zip(w,((1,2,3) if y else (3,2,1))))
    return tuple(sum((22 if i==j else 1)*x for j,x in enumerate(a)) for i in range(3))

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
    parent={}
    todo=[u]
    for v in todo:
        for i in opts[v]:
            if i in parent:continue
            parent[i]=v
            if slots[i] is not None:
                todo.append(slots[i])
                continue
            path=[]
            while True:
                v=parent[i]
                path.append((i,slots[i],v))
                if v==u:return path[::-1]
                i=slots.index(v)
    return []

def maximum(opts):
    owner={}
    def add(v,seen):
        for i in opts[v]:
            if i in seen:continue
            seen.add(i)
            if i not in owner or add(owner[i],seen):
                owner[i]=v
                return True
        return False
    return sum(add(v,set()) for v in range(len(opts)))

def normalize(w):
    g=gcd(w[0],gcd(w[1],w[2]))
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
# Fixed scale outward enclosure for ln on [1/4,1].
def neglog(n,d):
    check(d<=4*n and n<=d)
    scale=1<<65
    x=scale*(d-n)//(d+n)
    a=x*x//scale
    total=0
    for i in range(48):
        total+=2*x//(2*i+1)
        x=x*a//scale
    return total,total+1024
def ent(n,d):
    x,y=neglog(n,d)
    u,v=neglog(d-n,d)
    return n*x+(d-n)*u,n*y+(d-n)*v
LN=neglog(1,2)
HQ=ent(1,4)
def exact(s):
    a,b,c,k=s
    if k:return k==3
    m=a+b+c
    d=4*m
    n=a+2*b+3*c
    h,j=ent(n,d)
    # 5*d*ln2*(score-3/5)
    t=5*n-3*d-20*b
    lo=min(t*i for i in LN)+5*h-5*(a+c)*HQ[1]
    hi=max(t*i for i in LN)+5*j-5*(a+c)*HQ[0]
    check(lo>0 or hi<0)
    return lo>0
def move(s,y,on):
    return (*update(s[:3],int(y) if on else None),0 if on else s[3]+1)
def deep():
    def reach(h):
        s=(1,1,1,0)
        for y in h:s=move(s,y,exact(s))
        return s
    x,y=map(reach,('1011110000000','1011101110000000'))
    layer=[(x,y,'')]
    counts=[]
    for depth in range(23):
        nxt=[]
        counts.append(len(layer))
        for u,v,h in layer:
            a,b=exact(u),exact(v)
            if a!=b:
                check(depth==22)
                return dict(word=h,levels=counts)
            for bit in range(1+int(a)):nxt.append((move(u,bit,a),move(v,bit,b),h+str(bit)))
        layer=nxt
    raise ValueError('no split')

def overlap():
    z=Counter()
    for left,right in product(combinations(range(5),3),repeat=2):
        for order in permutations(range(6)):
            table={}
            seq=[(v,True) for v in left]+[(v,False) for v in right]
            ok=[True,True]
            for j in order:
                v,b=seq[j]
                ok[int(b)] &= table.setdefault(v,b)==b
            check(not all(ok))
            z['serial']+=1
            z['bothBlocked']+=not any(ok)
            # independent empty copies at each common seat
            z['splitUnsafe']+=all({}.setdefault(v,b)==b for v,b in seq)
    return z

def huff(weights):
    q=[(v,(k,)) for k,v in weights.items()]
    codes={i:'' for i in weights}
    while len(q)>1:
        q.sort()
        (a,x),(b,y)=q[:2]
        for i in x:codes[i]='0'+codes[i]
        for i in y:codes[i]='1'+codes[i]
        q[:2]=[(a+b,x+y)]
    return codes
def book(counts,back):
    heads=huff({j:sum(counts[k] for k in g) for j,g in enumerate(back)})
    codes={k:heads[j]+s for j,g in enumerate(back) for k,s in huff({i:counts[i] for i in g}).items()}
    check(len(set(codes.values()))==len(codes)==len(counts))
    check(all(not a.startswith(b) for a in codes.values() for b in codes.values() if a!=b))
    return codes
U=65536
def grid(w,U=65536):
    d=sum(w)
    a=[x*U//d for x in w]
    for i in sorted(range(3),key=lambda i:-(w[i]*U%d))[:U-sum(a)]:a[i]+=1
    check(sum(a)==U and min(a)>0 and all(abs(v*d-x*U)<d for v,x in zip(a,w)))
    return tuple(a)
def gate(w,s,z):
    if s==3:return True
    p,g=predict(w)
    z['band']+=abs(p+g-.6)<=.017
    return p+g>=.583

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
            check(decision(states[i])==decision(states[h]))
            check(all(new[a]==new[b] for a,b in zip(edges[i][:k],edges[h][:k])))
        return new
    small,full=minimize(2),minimize(5)
    # Retain a refinement tag only on fibers which split after enabling extra inputs.
    back=[sorted({f for s,f in zip(small,full) if s==i}) for i in set(small)]
    for s,f in zip(small,full):
        check(back[s][back[s].index(f)]==f)
    z=Counter()
    counts={k:1 for k in set(full)}
    codes=book(counts,back)
    cost=[];lengths=[]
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
                if t and t%128==0:
                    other=book(counts,back)
                    z['moves']+=sum(other[k]!=codes[k] for k in codes)
                    codes=other
                if not t%128:
                    lengths0=tuple(map(len,codes.values()))
                    del codes
                    codes=book(counts,back)
                    check(tuple(map(len,codes.values()))==lengths0)
                lengths.append(lengths0)
                cost.append(len(codes[code]))
                z['payload']+=len(codes[code])
                z['tableBits']+=sum(map(len,codes.values()))
                counts[code]+=1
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
    freq={k:v-1 for k,v in counts.items()}
    for key,tab in [('bestTagged',book(freq,back)),('bestFlat',huff(freq))]:
        z[key]=sum(freq[k]*len(tab[k]) for k in freq)
    # Synchronized users, retained counts are 13 bits per class.
    for copies in (1,128,512,1024,4096):
        total=0
        for t in range(0,4096,128):
            payload=sum(cost[t:t+128])
            # Use past block only to choose layout.
            flat=7*128*copies
            table=128*(65*13+sum(lengths[t]))
            use=t>0 and copies*sum(cost[t-128:t])+table<flat
            total+=copies*payload+table if use else flat+128*65*13
            z['shared'+str(copies)]+=use
        z['total'+str(copies)]=total
    return dict(z,states=len(states),plain=len(back),expanded=len(set(full)))
def fence():
    z=Counter()
    for group in combinations(range(5),3):
        for votes in product((0,1,2),repeat=5):
            for late in product((0,1,2),repeat=2):
                final=list(votes)
                for i,x in zip(sorted(set(range(5))-set(group)),late):
                    final[i]=final[i] or x
                seen={votes[i] for i in group}-{0}
                z['cases']+=1
                z['block']+=len(seen)==2
                for x in (1,2):
                    allowed=3-x not in seen
                    check(not (allowed and final.count(3-x)>=3))
                    z['unsafeWithoutSeal']+=allowed and sum(y!=x for y in votes)>=3
    return z
baseline={}
def record(mode,seed,t,on,d,w):
    if mode=='ideal':baseline[seed,t]=on,d,w
    b,e,u=baseline[seed,t]
    n=sum(w)*sum(u)
    tv=sum(abs(x*sum(u)-y*sum(w)) for x,y in zip(w,u))
    return on!=b,d!=e,(tv*1000000+2*n-1)//(2*n)

from math import isqrt
def encode(w):
    U=sum(w)
    check(U in (32768,65536) and min(w)>=U//24)
    a,b,_=[x-U//24 for x in w]
    r=a+b
    k=(411113475 if U==65536 else 0)+r*(r+1)//2+b
    check(decode(k)==w)
    return k
def decode(k):
    check(0<=k<2055481353)
    U=32768
    if k>=411113475:
        k-=411113475
        U=65536
    lo,hi=0,57347
    while hi-lo>1:
        m=(hi+lo)//2
        if m*(m+1)//2<=k:lo=m
        else:hi=m
    r=lo
    b=k-r*(r+1)//2
    f=U//24
    return (f+r-b,f+b,U-2*f-r)
# Busy checkpoints need sent, delay and due and age.
# Idle checkpoints need age but not sent, delay or due.
def save(a,s,on,d,L,o,t):
    n=sum(x<<(9*i) for i,x in enumerate(a))
    check(all(0<=x<512 for x in a))
    if on:
        check(all(0<=x<512 for x in s) and 0<=max(0,d-t)<=48)
        n+=sum(x<<(27+9*i) for i,x in enumerate(s))
        n+=max(0,d-t)<<54
        n+=(12,24,48).index(L)<<60
        n+=1<<62
    n+=min(15,t-o)<<63
    check(0<=n<2**67)
    return n
def restore(n,t):
    a=[(n>>(9*i))&511 for i in range(3)]
    if (n>>62)&1:
        s=tuple((n>>(27+9*i))&511 for i in range(3))
        return a,s,True,t+((n>>54)&63),(12,24,48)[(n>>60)&3],t-(n>>63)
    return a,(),False,t,12,t-(n>>63)

def loop(mode,arm=""):
    packed=arm in ("memory","joint")
    timed=arm in ("communication","joint")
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
        history=Counter()
        dirty=None
        ack=[[0]*3 for _ in range(5)]
        busy=[False]*5
        due=[0]*5
        since=[0]*5
        delay=[12]*5
        sent=[()]*5
        mailbox={}
        def send(v,a,msg,t):
            z['acks' if a else 'boundaryMsgs']+=1
            z['wire']+=27
            n=mix(seed,40+2*v+a,t)
            if mode!='delay' and n%7==0:
                z['loss']+=1
                return
            mailbox.setdefault(t+1+n%9,[]).append((v,a,msg))
            if n%13==0:
                mailbox.setdefault(t+19,[]).append((v,a,msg))
                z['duplicate']+=1
        high=0
        wUnits=65536
        searchUnits=65536
        lastAlarm=-1
        def accepts(v,k,kind):
            return k//3>=base[v][k%3] and logs[v].get(k,kind)==kind
        def compact(v,msg):
            for src in range(3):
                b=msg[src]
                if base[v][src]<b:
                    if mode=='periodic':
                        z['boundaryMsgs']+=1
                        z['wire']+=11
                    logs[v]={k:y for k,y in logs[v].items() if k%3!=src or k//3>=b}
                    base[v][src]=b
        def queue(t,k,event,payload=()):
            pending.append((t,k,event,payload))
            z['events']+=1
        def release(k):
            for i in list(locks):
                if locks[i]==k:del locks[i]
        def retry(k,t):
            nonlocal feedback
            release(k)
            feedback=True
            if mode!='noRetry':queue(t+1+mix(seed,k,t)%5,k,'ask')
        saved=None
        lastWrite=1032
        for t in range(1536):
            if packed and 0<t<1024:w=decode(w)
            if timed and saved is not None:
                for v,n in enumerate(saved):
                    ack[v],sent[v],busy[v],due[v],delay[v],since[v]=restore(n,t-1)
            before=tuple(slots)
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
                base[v]=base[v][:]
                logs[v]={k:logs[v][k] for k in sorted(logs[v])}
                check(all(not accepts(v,k,'expire') and not accepts(v,k,'issue')
                          for k in range(t) if k//3<base[v][k%3]))
            if t<1024 and t%128 in (0,55,92):
                cache.clear()
                z['cold']+=1
            if t<1024:
                if arm in ('inference','joint') and skip and not feedback:
                    on=skip==3
                    z['bypass']+=1
                else:on=feedback or decide('joint',w,skip)
                z['jointCalls']+=not feedback and skip==0
                if mode in ('grid','auto') and not feedback and not skip:
                    on=gate(w,skip,z)
                    if mode=='auto' and abs(sum(predict(w))-.6)<.045:lastAlarm=t
                if mode=='auto':
                    if feedback:lastAlarm=t
                    high=t-lastAlarm<=8 and lastAlarm>=0
                    z['high']+=high
                    wUnits=65536 if high else 32768
                z['monitor']+=feedback or skip in (0,3)
                y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
                d=on and not cut
                z['direct']+=d
                w=update(w,y if d else None)
                if mode in ('grid','auto'):w=grid(w,wUnits)
                a,b,c=record(mode,seed,t,on,d,w)
                z['disagree']+=a
                z['obsDiff']+=b
                z['maxTVppm']=max(c,z['maxTVppm'])
                z['sumTVppm']+=c
                if mode!='raw' and max(w).bit_length()>96:
                    w=normalize(w)
                    z['compress']+=1
                skip=0 if on else skip+1
                if packed:
                    w=encode(w)
                    z['bits']+=31
                else:z['bits']+=sum(v.bit_length() for v in w)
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
            while pending and min(pending)[0]==t:
                _,k,event,P=min(pending)
                pending.remove((t,k,event,P))
                if event=='replay':
                    check(k in sealed)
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
                    if arm in ('supervision','joint') and cut and cache.get(k%3)!=epoch:
                        z['deferred']+=1
                        retry(k,t)
                        continue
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
                        wake=False if mode=='auto' else mode not in ('single','ideal','delay','loss','grid','auto') or (mode in ('ideal','delay','loss','grid','auto') and decide('cost' if mode=='greedy' else 'active',search,sleep))
                        if mode=='auto' and arm in ('search','joint') and not high and sleep<3:
                            wake=False
                            z['skipGate']+=1
                        elif mode in ('grid','auto'):wake=gate(search,sleep,z)
                        if mode=='auto':
                            searchUnits=wUnits
                            if not high and sleep<3:wake=False
                        if mode in ('ideal','delay','loss','grid','auto'):z['gate']+=1
                        path=plan(k,opts,slots) if wake else []
                        z['search']+=wake
                        z['nap']+=not wake
                        z['probe']+=wake and sleep==3
                        sleep=0 if wake else min(3,sleep+1)
                        if mode in ('ideal','delay','loss','grid','auto'):
                            search=((lambda u:grid(u,searchUnits)) if mode in ("grid","auto") else normalize)(update(search,bool(path) if wake else None))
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
                        history[k]+=1+len(path)
                        z['charge']+=1+len(path)
                        z['peakCharge']=max(z['peakCharge'],history[k])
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
                    # Reference keeps the full closed-key set.
            z['records']+=len(sealed) if mode=='keep' else len(sealed)-sum(frontier)
            if mode=='ideal':
                lag=sum(frontier)-sum(base[0])
                if lag and dirty is None:dirty=t
                if not cut and (lag>=12 or (lag and t-dirty>=15)):
                    for v in range(5):
                        compact(v,frontier)
                        z['boundaryMsgs']+=1
                        z['wire']+=27
                    dirty=None
            else:
                for v,a,msg in mailbox.pop(t,[]):
                    if cut:
                        z['loss']+=1
                        continue
                    if a:
                        ack[v]=[max(x,y) for x,y in zip(ack[v],msg)]
                        if all(x>=y for x,y in zip(ack[v],sent[v])):busy[v]=False
                    else:
                        z['old']+=sum(msg)<=sum(base[v])
                        compact(v,msg)
                        send(v,1,tuple(base[v]),t)
                for v in range(5):
                    check(all(x<=y<=h for x,y,h in zip(ack[v],base[v],frontier)))
                    lag=sum(frontier)-sum(ack[v])
                    if not lag:since[v]=t
                    if cut or not lag:continue
                    threshold=(6 if len(logs[v])>=10 else 16) if mode=='auto' else 12
                    if busy[v]:
                        if t<due[v]:continue
                        z['retry']+=1
                        delay[v]=min(48,2*delay[v])
                    elif lag<threshold and t-since[v]<15:continue
                    else:delay[v]=12
                    busy[v]=True
                    due[v]=t+delay[v]
                    sent[v]=tuple(frontier)
                    send(v,0,sent[v],t)
                z['inFlight']+=sum(map(len,mailbox.values()))
                if timed:
                    saved=[save(ack[i],sent[i],busy[i],due[i],delay[i],since[i],t) for i in range(5)]
                    z['controlBits']+=5*67
                    ack=sent=busy=due=delay=since=None
                    ack,sent,busy,due,delay,since=([None]*5 for _ in range(6))
                    if t==1535:
                        for v,n in enumerate(saved):
                            ack[v],sent[v],busy[v],due[v],delay[v],since[v]=restore(n,t)
                else:z['controlBits']+=5*83
            if t>=1032 and len(done)<z['issued']-z['done']:
                z['gap']=max(z['gap'],t-lastWrite)
                if before!=tuple(slots):lastWrite=t
            if before!=tuple(slots):z['changedTicks']+=1
            z['durableVotes']+=sum(map(len,logs))
            z['frontierUnits']+=15
            z['gateBitTicks']+=sum(x.bit_length() for x in search) if mode in ('ideal','delay','loss','grid','auto') else 0
            z['locks']+=len(locks)
        if mode!='ideal':check(not mailbox and ack==[frontier]*5 and not any(busy))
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



from itertools import combinations
Q=list(combinations(range(5),3))
unsafe=[(a,b) for a in Q for b in Q if not set(a)&set(b)]
check(not unsafe)
for k in [0,411113474,411113475,2055481352]+list(range(0,2055481353,10007)):
    check(encode(decode(k))==k)
for age0,L,d in product(range(20),(12,24,48),range(49)):
    a,s,on,u,l,o=restore(save([1]*3,[2]*3,True,100+d,L,100-age0,100),100)
    check(a==[1]*3 and on and s==(2,2,2) and l==L and u==100+d and 100-o==min(15,age0))
    check(not all(x>=y for x,y in zip(a,s)))
def extensions():
    def reach(h):
        x=(1,1,1,0)
        for b in h:x=move(x,b,exact(x))
        return x
    def walk(x,y,n):
        a=exact(x)
        if a!=exact(y):return ''
        if not n:return None
        for b in range(1+int(a)):
            r=walk(move(x,b,a),move(y,b,a),n-1)
            if r is not None:return str(b)+r
        return None
    return {p:walk(reach(p+'1011110000000'),reach(p+'1011101110000000'),22)
            for n in range(1,3) for p in map(''.join,product('01',repeat=n))}
loop('ideal')
runs={}
cost={}
for arm in ('base','memory','communication','search','inference','supervision','joint'):
    t0=time.process_time_ns()
    r=loop('auto',arm)
    cost[arm]=time.process_time_ns()-t0
    runs[arm]=r
    check(r['trace']==runs['base']['trace'])
    for field in ('wire','done','wait','search','retry','high','durableVotes'):
        check(r.get(field)==runs['base'].get(field))
with open(sys.argv[1],'w') as f:json.dump(cost,f)
print(json.dumps(dict(runs=runs,prefixes=extensions(),unbound=len(Q)**2,bound=len(unsafe)),sort_keys=True))
