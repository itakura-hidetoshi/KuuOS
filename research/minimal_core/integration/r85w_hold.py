"""Online scores. No signal label is admitted until all four sites forecast."""
import hashlib,json,sys
from collections import deque
from functools import cache
from math import gcd
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85v_routes import run as replay

@cache
def estimate(a,b):
    lo,mid,hi=3**b,2**(a+b),3**a
    return (lo+2*mid+3*hi,4*(lo+mid+hi))

@cache
def number(p,y=0):
    n,d=p
    n=abs(d*y-n)
    q,r=divmod(n*n*10**12,d*d)
    return q+int(2*r>d*d or (2*r==d*d and q%2))

def readout(left,right,score,counts,pool):
    g=(score<0)-(score>0)
    if g:
        return g,[(1+2*(left if g<0 else right),4)]*4
    if left!=right:return 0,[(1,2)]*4
    ps=[(1,2),(1+2*left,4)]
    for a,b in (counts,pool):
        n,d=estimate(a,b)
        ps.append((n if left else d-n,d))
    return 0,ps

def table(env,seed,rows,chain):
    raw=hashlib.shake_256(f'R85W-v1-{seed}'.encode()).digest(384)
    queues=[deque(maxlen=8) for _ in range(4)]
    prev=[0]*4
    trace=hashlib.sha256()
    for t in range(1,49):
        if t==41:snapshot=tuple(tuple(q) for q in queues)
        r=raw[8*t-8:8*t]
        x=[v&1 for v in r[:4]]
        if env in ('common','anti','mixed','shock') or env=='release' and 17<=t<=32:
            x=[x[0]]*4
        counts=[(sum(a for _,a,b in q),sum(b for _,a,b in q)) for q in queues]
        pool=tuple(map(sum,zip(*counts)))
        pending=[]
        for i,q in enumerate(queues):
            l,h=x[i-1],x[(i+1)%4]
            g,ps=readout(l,h,sum(d for d,_,_ in q),counts[i],pool)
            pending.append((l,h,g,ps))
        row=rows[(t-1)//8]
        for i,(l,h,g,ps) in enumerate(pending):
            right=(env=='release' and t>32) or (env=='split' and t>24 and i%2==0)
            flip=env=='anti' or (env=='mixed' and i%2==1) or (env=='shock' and 25<=t<=32)
            y=(x[i] if env=='null' else h if right else l)^int(flip)^int(r[4+i]%4==0)
            record=[g]
            for j,(n,d) in enumerate(ps):
                row[j]+=number((n,d),y)
                k=gcd(n,d)
                record.extend((n//k,d//k))
            trace.update(str(record).encode())
            if not g:row[4+int(l!=h)]+=1
            if g!=prev[i]:row[6 if not prev[i] else 7 if not g else 8]+=1
            prev[i]=g
            if l==h:
                row[9]+=2
                queues[i].append((0,int(y==l),int(y!=l)))
            else:queues[i].append((1 if y==l else -1,0,0))
    chain.update(trace.digest())
    return snapshot

def run():
    out={}
    for env in ('stable','split','null','common','anti','mixed','shock','release'):
        rows=[[0]*10 for _ in range(6)]
        digest=hashlib.sha256()
        snapshots=[table(env,i,rows,digest) for i in range(256)]
        if env=='common':base=snapshots
        if env=='shock' and (base!=snapshots or rows[-1]!=out['common'][0][-1]):
            raise ValueError('recovery')
        out[env]=[rows,digest.hexdigest()]
    return out

if __name__=='__main__':
    parent=json.load(open(sys.argv[1]))['results']
    for name in ('common','split'):
        if replay(name)['local']!=parent[name]['local']:raise ValueError('R85V')
    print(json.dumps(run(),sort_keys=True))
