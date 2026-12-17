"""Independent dual tracking and per-step predictive likelihood products."""
import hashlib,json,sys
from fractions import Fraction
from functools import cache

def move(x,b):
    return tuple(v*w for v,w in zip(x,(5,4,3) if b else (3,4,5)))

def successor(bits):
    a=(1,1,1)
    b=(0,0,0)
    for y in bits:
        b=move([u+sum(a) for u in b],y)
        a=move(a,y)
    return tuple(3*(80-len(bits))*u+v for u,v in zip(a,b))

@cache
def risk(w,p):
    n=sum(u*v for u,v in zip(w,(5,4,3)))
    d=sum(w)*8
    q,r=divmod((n*n*8-2*p*n*d+p*d*d)*10**12,8*d*d)
    return q+(2*r>8*d*d or (2*r==8*d*d and q%2==1))

def verify():
    out={}
    h=hashlib.sha256()
    for i in range(4096):
        u=hashlib.shake_256(b'R85S-v1-%d'%i).digest(40)
        for name,ps in [('stable',[5]*40),('pulse',[5]*16+[3]*8+[5]*16),('persistent',[5]*16+[3]*24)]:
            x=[(b&7)<p for b,p in zip(u,ps)]
            high=value=tau=0
            for j,b in enumerate(x,1):
                value+=1 if b else -1
                high=max(high,value)
                if high-value>=8:
                    tau=j
                    break
            state='none'
            k=q=(1,1,1)
            saved=None
            path=[]
            for t,y in enumerate(x,1):
                a,b=risk(k,ps[t-1]),risk(q,ps[t-1])
                path.append([a,b,b if state in ('pending','keepQ') else a])
                nk,nq=move(k,y),move(q,y)
                if t==tau:
                    nq=successor(x[:t])
                    state='pending'
                    ratio=Fraction(1)
                elif state=='pending':
                    ratio*=Fraction(sum(nq)*sum(k),sum(q)*sum(nk))
                    if t==tau+8:
                        saved=nk
                        state='restore' if ratio<1 else 'tie' if ratio==1 else 'keepQ'
                k,q=nk,nq
                path[-1].append(state)
            if state=='pending':
                state='short'
                saved=k
            last=[risk(w,ps[-1]) for w in (k,q,q if state=='keepQ' else k)]
            h.update(str((i,tau,state,saved,path,last)).encode())
            g=0 if not tau else 1 if tau<=16 else 2 if tau<=24 else 3
            key=f'{name}/{g}/{state}'
            v=[1,sum(z[-1]=='pending' for z in path[:-1]),*last,*[sum(col) for col in list(zip(*path))[:3]]]
            out[key]=[a+b for a,b in zip(out.get(key,[0]*8),v)]
    return dict(rows=out,digest=h.hexdigest())

if __name__=='__main__':
    if json.load(open(sys.argv[1]))!=verify():raise ValueError('dual audit')
    print('12288 paths, rollback states, decisions and losses verified')
