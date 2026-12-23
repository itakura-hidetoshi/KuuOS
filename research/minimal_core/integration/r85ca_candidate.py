"""R85CA. Reuse the corresponding BZ likelihood, integer filter and guard."""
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

def roundgrid(x,q):
    n=sum(x)
    base,rem=zip(*(divmod(v*q,n) for v in x))
    y=list(base)
    for i in sorted(range(4),key=lambda i:-rem[i])[:q-sum(y)]:y[i]+=1
    return y

def guard(x,h,k,num,den):
    total=sum(x)
    def decision(i):
        other=total-x[i]
        if den*x[i]>=num*other:return True
        if num*x[i]<den*other:return False
        return None
    a=decision(1)
    if a is None:return None
    if a:return 2
    if len(set(h[-8:]))>4:return k
    b=decision(2)
    return None if b is None else k if b else 4

def pairs(k,p,r):
    def walk(a,b,x,y):
        if len(a)==16:
            yield a[8:],x,y
            return
        for i in range(4):
            yield from walk(a+[i],b+[i],advance(x,likelihood(k,a,i)),advance(y,likelihood(k,b,i)))
    yield from walk(p,r,feed(k,p),feed(k,r))

def replay(k,h,w):
    x=[1]*4
    for j in range(max(0,len(h)-w),len(h)):
        x=advance(x,likelihood(k,h[max(0,j-2):j],h[j]))
    if len(h)<=w:return select(x,x,h,k)
    return guard(x,h,k,29**w+28**(w+1),29**w)

def feed(k,h):
    x=[1]*4
    for j,a in enumerate(h):
        x=advance(x,likelihood(k,h[max(0,j-2):j],a))
    return x

def scan(k):
    p=[0]*8
    r=list(range(k-7,k))+[0]
    count=Counter(dict(different=0,near=0,first=0,second=0))
    examples=dict(different=None,near=None)
    for tail,x,y in pairs(k,p,r):
        count['pairs']+=1
        a,b=select(x,x,tail,k),select(y,y,tail,k)
        for i,key in enumerate(('first','second'),1):
            count[key]+=test(x,x,i)!=test(y,y,i)
        if a==b:continue
        u,v=sum(x),sum(y)
        diff=sum(abs(i*v-j*u) for i,j in zip(x,y))
        for key in (['different','near'] if 100*diff<=u*v else ['different']):
            count[key]+=1
            if examples[key] is None:
                examples[key]=[p,r,tail,x,y,a,b,diff,u*v]
    if count['pairs']!=65536:raise ValueError(count)
    return count,examples

def run(k,seq,mode,truth):
    q=65536 if '16' in mode else 4096
    h=[]
    x=[1]*4
    out=[]
    stat=Counter(hold=0,wrong=0,steps=0)
    cost=Counter(cpu_ns=0,wall_ns=0,late=0)
    for a in seq:
        start=wall()
        t=cpu()
        x=advance(x,likelihood(k,h,a))
        h=(h+[a])[-386:]
        if mode=='E':
            d=select(x,x,h,k)
        else:
            x=roundgrid(x,q)
            d=select(x,x,h,k) if mode.startswith('raw') else guard(x,h,k,q+32,q-1824)
            for w in {'direct':[384],'adaptive12':[96,192,384],'adaptive16':[96,192,384]}.get(mode,[]):
                if d is not None:break
                stat[str(w)]+=1
                stat['steps']+=min(len(h),w)
                d=replay(k,h,w)
                if len(h)<=w:break
        cost['cpu_ns']+=cpu()-t
        dt=wall()-start
        cost['wall_ns']+=dt
        cost['late']+=dt>5000000
        out.append(d)
    stat['hold']=out.count(None)
    if truth:
        stat['wrong']=sum(i is not None and i!=j for i,j in zip(out,truth))
        if stat['wrong'] and not mode.startswith('raw'):raise ValueError((mode,stat))
    return out,dict(stat,digest=hashlib.sha256(bytes(i or 0 for i in out)).hexdigest()),cost

results={}
times={}
for k in [9,13]:
    t=cpu()
    results[str(k)]=scan(k)
    times[str(k)]=cpu()-t
    for name in ['hot','sweep','shift','switch','irregular']:
        seq=[dict(hot=j%2,sweep=j%k,shift=(j//64+j%2)%k,
                  switch=j%k if j//64%2 else j%2,irregular=(j*j+3*(j//7)+1)%k)[name] for j in range(512)]
        key=str(k)+name
        results[key]={}
        times[key]={}
        truth=None
        for mode in ['E','Q12','Q16','direct','adaptive12','adaptive16','raw12','raw16']:
            out,results[key][mode],times[key][mode]=run(k,seq,mode,truth)
            if mode=='E':truth=out
with open(sys.argv[1],'w') as f:json.dump(times,f,sort_keys=True)
print(json.dumps(results,sort_keys=True))
