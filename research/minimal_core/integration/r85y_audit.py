"""Enumerate hidden trajectories. Rebuild from masked logs. MI via joint channel rows."""
from hashlib import sha256,shake_256
from fractions import Fraction as F
from itertools import product
from functools import cache
from math import prod,log2
import sys,json

def mutual(w,mask):
    out=0
    for a,b,y in product((0,1) if mask&1 else (None,), (0,1) if mask&2 else (None,), (0,1)):
        likelihood=[2 if x is None else 1+2*(x==y) for x in (a,b)]
        total=sum(v*l for v,l in zip(w,likelihood))
        out+=sum(v*l*log2(l*sum(w)/total) for v,l in zip(w,likelihood))/(sum(w)*(16 if mask==3 else 8))
    return out

@cache
def forecast(g,mask,left,right,match,extra,y):
    if g:
        val=F(3 if (left if g==-1 else right) else 1,4)
    elif left!=right:val=F(1,2)
    else:
        weights=[prod(i if v else 4-i for v in match) for i in (1,2,3)]
        val=F(sum(i*w for i,w in enumerate(weights,1)),4*sum(weights))
        if not left:val=1-val
    return round((val-y)**2*10**12),('%d,%d,%d,%d,%d;'%(g,mask,val.numerator,val.denominator,extra)).encode()

def audit(e,reported):
    seen=[0]*49
    counts=[0]*3
    blocks=[[[0,0] for _ in range(6)] for _ in range(4)]
    gains=[]
    digest=sha256()
    for seed in range(256):
        v=shake_256(b'R85Y-v1-%d'%seed).digest(384)
        path=sha256()
        for site in range(4):
            left=[0,0]+[1]*47
            right=left[:]
            left[1]=right[1]=47
            started=0
            histories=[[]]
            for t in range(1,49):
                shift={'early':13,'late':37,'switch':25,'split':25 if site in (0,2) else 49,
                       'release':25,'pulse':25}[e] if e not in ('stable','common') else 49
                sign=1 if t>=shift and (e!='pulse' or t<=32) else -1
                common=e=='common' or e=='release' and t in range(17,25)
                raw=v[8*(t-1):8*t]
                def port(s):return raw[0 if common else (site+s)%4]%2
                y=(port(sign)+int((raw[site+4]&3)==0))%2
                for j,log in enumerate(histories):
                    window=[r for r in log if r[0]>=t-8]
                    diff=sum(z[1][0] for z in window)
                    g=(diff<0)-(diff>0)
                    m=3 if abs(diff)<2 or not t%4 else 1 if g<0 else 2
                    probe=0
                    if j==3 and t-started<=4 and m!=3:
                        gain=mutual(post,3)-mutual(post,m)
                        if not abs(reported['info'][len(gains)]-gain)<=1e-10:raise ValueError('information')
                        gains.append(gain)
                        if gain>0:m,probe=3,1
                    l=port(-1) if m!=2 else None
                    r=port(1) if m!=1 else None
                    matches=tuple(z[1][1]>0 for z in window if z[1][1]) if not g and l==r else ()
                    loss,record=forecast(g,m,l,r,matches,probe,y)
                    for idx in ([j] if started else range(4)):
                        acc=blocks[idx][(t-1)//8]
                        acc[0]+=loss
                        acc[1]+=int(l is not None)+int(r is not None)
                        path.update(record)
                    if m==3:log.append((t,(int(l==y)-int(r==y),int(l==r==y)-int(l==r!=y))))
                    u=2 if l is None else 1+2*(l==y)
                    z=2 if r is None else 1+2*(r==y)
                    if j==3 and t-started<=4:post=(post[0]*u,post[1]*z)
                if started:continue
                if t>1:left[t],right[t]=right[t],left[t]
                left=[a*u for a in left]
                right=[a*z for a in right]
                total=sum(left)+sum(right)
                if 2*(sum(left[2:t+1])+sum(right[2:t+1]))<=total:continue
                started=t
                post=(sum(left),sum(right))
                saved=[]
                for s,x in histories[0]:
                    if t-s>=8:continue
                    if x[1]:counts[2]+=1
                    elif 2*(sum(left[s+1:t+1])+sum(right[s+1:t+1]))>=total:
                        counts[0]+=1
                        continue
                    else:counts[1]+=1
                    saved.append((s,x))
                path.update(str((t,post,saved)).encode())
                histories.extend([[],saved[:],saved[:]])
            seen[started]+=1
        digest.update(path.digest())
    if len(reported.pop('info'))!=len(gains):raise ValueError('extra info')
    actual=dict(hist=seen,harvest=counts,blocks=blocks,digest=digest.hexdigest(),
                nanobits=sum(round(x*1e9) for x in gains))
    if actual!=reported:raise ValueError((e,[k for k in actual if actual[k]!=reported.get(k)]))
    print(e,len(gains),digest.hexdigest())

data=json.load(open(sys.argv[1]))
for env in ('stable','switch','pulse','split','common','release','early','late'):audit(env,data.pop(env))
if data:raise ValueError('extra')
