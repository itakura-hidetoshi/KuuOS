"""Cross-check via prefix products, equal-law cancellation and peak drawdown."""
from fractions import Fraction as Q
from itertools import accumulate
from bisect import bisect_left
from hashlib import shake_256,sha256
import json,sys

def units(x):return round(10**12*x)

def path(kind,n,ps):
    raw=shake_256(b'R85R-%s-%d'%(kind,n)).digest(40)
    ys=[v%8<p for v,p in zip(raw,ps,strict=True)]
    high=s=0
    for t,y in enumerate(ys,1):
        s+=1 if y else -1
        high=max(high,s)
        if high-s==8:return ys,t
    return ys,0

def products(bits):
    x=[1]*3
    yield x
    for y in bits:
        x=[a*b for a,b in zip(x,(5,4,3) if y else (3,4,5))]
        yield x

def posterior(ys):
    t=len(ys)
    head=list(products(ys))
    same=sum(head[-1])
    w=[(240-3*t)*a for a in head[-1]]
    different=[]
    for i,v in enumerate(products(reversed(ys))):
        if not i:continue
        weight=sum(head[t-i])
        different.append(weight*sum(v)-same)
        w=[x+weight*y for x,y in zip(w,v)]
    d=sum(different)
    b=d+t*same
    z=b+(240-3*t)*same
    if z!=sum(w):raise ValueError('normalization')
    return b,d,z,different[::-1],w

def verify_fit():
    trace=sha256()
    out={}
    for i in range(11520):
        a=3+(i%240)//80
        b=3+(i%720)//240
        k=(i-1)%80+1
        ys,t=path(b'fit',i,[a if j<k else b for j in range(1,41)])
        for time,tag in [(t,'alarm'),(40,'end')]:
            if not time:continue
            vals=out.setdefault(tag,{'types':[0]*3,'interval':[0]*4,'B':[[0]*4 for j in range(5)],'D':[[0]*4 for j in range(5)]})
            B,D,Z,w,_=posterior(ys[:time])
            trace.update(str((i,time,B,D,Z,w)).encode())
            status=0 if k>time else 1 if a==b else 2
            vals['types'][status]+=1
            for name,p,y in [('B',Q(B,Z),int(status>0)),('D',Q(D,Z),int(status==2))]:
                j=sum(p>=Q(h,5) for h in range(1,5))
                vals[name][j]=[u+v for u,v in zip(vals[name][j],[1,units(p),y,units((p-y)**2)])]
            if status==2:
                cdf=list(accumulate(20*x for x in w))
                l,r=bisect_left(cdf,D),bisect_left(cdf,19*D)
                delta=[1,int(l<k<=r+1),units(Q(sum(w[l:r+1]),D)),r-l+1]
                vals['interval']=[u+v for u,v in zip(vals['interval'],delta)]
    return [out,trace.hexdigest()]

def audit_pairs():
    h=sha256()
    out={}
    for i in range(4096):
        for key,probs in [('stable',[5]*40),('pulse',[5]*16+[3]*8+[5]*16),('persistent',[5]*16+[3]*24)]:
            ys,t=path(b'pair',i,probs)
            if key!='stable':
                prefix=ys[:24],posterior(ys[:24])
                if key=='pulse':first=prefix
                elif first!=prefix:raise ValueError('mismatch')
            b,d,z,_,x=posterior(ys[:t])
            if not t:z=1
            a=list(products(ys))[-1]
            c=[j*k for j,k in zip(x,list(products(ys[t:]))[-1])]
            def loss(w):
                pred=Q(sum(u*v for u,v in zip(w,[5,4,3])),8*sum(w))
                truth=Q(probs[-1],8)
                return units((pred-truth)**2+truth*(1-truth))
            gate=Q(d,z)>=Q(1,2)
            risk=[loss(a),loss(c),loss(c if gate else a)]
            if not t and len(set(risk))!=1:raise ValueError('no alarm')
            h.update(str((i,t,b,d,z,risk)).encode())
            group=out.setdefault(key,[[0]*7 for j in range(4)])
            index=0 if not t else 1 if t<17 else 2 if t<=24 else 3
            group[index]=[j+k for j,k in zip(group[index],[1,int(gate),units(Q(b,z)),units(Q(d,z)),*risk])]
    return [out,h.hexdigest()]

if json.load(open(sys.argv[1]))!=dict(fit=verify_fit(),pairs=audit_pairs()):
    raise ValueError('calibration audit')
print('11520 matched prior paths and 4096 triplets verified')
