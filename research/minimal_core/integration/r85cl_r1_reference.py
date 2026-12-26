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

def replay():
    results={}
    for rule in ['largest','prefix','individual']:
        schedules=late=dup=cost=0
        for seq in permutations(range(8)):
            if any(seq.index(i)>seq.index(i+4) for i in range(4)):continue
            schedules+=1
            seen=set()
            frontier=-1
            applied=set()
            for event in seq:
                i=event%4
                if rule=='prefix':
                    frontier=next((j for j in range(4) if j not in applied),4)-1
                if rule=='largest':frontier=max(applied,default=-1)
                if i<=frontier or i in applied:late+=event<4
                else:applied.add(i)
                cost+=0 if rule=='largest' else len(applied) if rule=='individual' else sum(any(j not in applied for j in range(k)) for k in applied)
            if rule!='largest':check(applied==set(range(4)))
        results[rule]=dict(schedules=schedules,falseFirstReject=late,duplicates=dup,recordEvents=cost)
    return results

def authority():
    out={}
    # Two successive changes. Prior certificates of generations 0 and 1
    # compete with generation 2 on a single operation. Retry after restart.
    for mode in ['adjacent','floor','both']:
        z=Counter()
        for seq in permutations('AB012R'):
            if seq.index('A')>seq.index('B'):continue
            accepted=[]
            for j,ev in enumerate(seq):
                if ev in 'ABR':continue
                epoch=sum(x in 'AB' for x in seq[:j])
                if epoch-int(ev) not in ([0,1] if mode=='adjacent' else [0]):continue
                if accepted and (mode=='both' or not any(x in 'ABR' for x in seq[accepted[-1]+1:j])):continue
                accepted.append(j)
                z['old']+=int(ev)<epoch
                z['accepted']+=1
            z['schedules']+=1
            z['multi']+=z['accepted']-z['prior']>1
            z['prior']=z['accepted']
        del z['prior']
        out[mode]=dict(z)
    return out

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

def augment(retry):
    z=Counter()
    for seed in range(256):
        opts=[[i for i in range(6) if mix(seed,p,i)%4==0 or i==p%3] for p in range(8)]
        slots=[None]*6
        target=maximum(opts)
        for wave in range(8 if retry else 1):
            pending=[]
            for u in range(8):
                if u in slots:continue
                path=plan(u,opts,slots)
                if path:pending.append((mix(seed,u,wave+9)%11,u,path))
            if not pending:break
            z['waves']+=1
            for delay,u,path in sorted(pending):
                z['delay']+=delay
                if wave==0 and mix(seed,u,50)%7==0:
                    z['interrupted']+=1
                    continue
                if any(slots[i]!=old for i,old,p in path):
                    z['stale']+=1
                    continue
                before=slots.count(None)
                for i,old,p in path:slots[i]=p
                check(slots.count(None)==before-1 and len(set(slots)-{None})==7-before)
                check(all(p is None or i in opts[p] for i,p in enumerate(slots)))
                z['long']+=len(path)>1
        gap=target-(6-slots.count(None))
        check(gap>=0 and (not retry or gap==0))
        z['maximum']+=gap==0
        z['gap']+=gap
    return dict(z)

def normalize(w):
    g=gcd(w[0],gcd(w[1],w[2]))
    return tuple(x//g for x in w)

def controller(arm,mode):
    z=Counter()
    digest=hashlib.sha256()
    for seed in range(64):
        w=base=(1,1,1)
        skips=bs=0
        saved=None
        for t in range(128):
            if saved is not None:
                w,skips=saved
                saved=None
                z['wakes']+=1
            on=decide(arm,w,skips)
            ref=decide(arm,base,bs)
            z['checks']+=not (arm=='joint' and skips in (1,2))
            z['different']+=on!=ref
            digest.update(bytes([on]))
            y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
            cut=40<=t<72
            direct=on and not cut
            z['demand']+=y
            z['missedDirect']+=y and not direct
            base=update(base,y if ref and not cut else None)
            bs=0 if ref else bs+1
            w=update(w,y if direct else None)
            skips=0 if on else skips+1
            if mode=='exact':check(normalize(w)==normalize(base) and skips==bs)
            if not direct and mode!='keep':
                saved=(normalize(w) if mode=='exact' else (1,1,1),skips)
                w=skips=None
            weights=w if saved is None else saved[0]
            z['weightBits']+=sum(i.bit_length() for i in weights)
    return dict(z,trace=digest.hexdigest())

out=dict(replay=replay(),authority=authority(),augment=[augment(False),augment(True)],
         arms={a:{m:controller(a,m) for m in ('keep','exact','lossy')} for a in ('active','joint')})
with open(sys.argv[1],'w') as f:json.dump(dict(cpu_ns=time.process_time_ns()-start),f)
print(json.dumps(out,sort_keys=True))
