"""Separate exact check from the original active update. Read only proposed paths and W.
No calls to the first implementation. Bounds use an unreduced log series and subdivisions.
"""
from itertools import product,combinations
from fractions import Fraction as F
from functools import lru_cache
from pathlib import Path
import json

assert __debug__
data=json.loads(Path('fork17.json').read_text())
V=[(F(x,100),F(1),F(y,100)) for x,y in product((42,85),(99,310))]
O=(F(1),)*3
T=F(3,10)
small=(F(13,20),F(1),F(29,20))
large=(F(13,20),F(1),F(14,5))
def normalize(w):return tuple(u/w[1] for u in w)
def active(w,c):
    a,b,z=w
    u=(a,2*b,3*z) if c=='1' else (3*a,2*b,z)
    return tuple(21*t+sum(u) for t in u)
def run(w,path):
    for c in path:w=active(w,c)
    return w
def B(i):return '1'*i+'0'
def inside(v):
    x,_,y=normalize(v)
    return 42<=100*x<=85 and 99<=100*y<=310 and 22<=100*x-15*y<=45
def precede(u,v):
    x,_,y=normalize(u)
    a,_,b=normalize(v)
    return min(b-y,b-y-T*(a-x))>F(27,10000)
@lru_cache(None)
def neglog(v):
    assert 0<v<=1
    t=(1-v)/(1+v)
    a=sum(2*t**j/j for j in range(1,110,2))
    return a,a+2*t**111/(1-t*t)
def ratio(w):
    x,b,y=w
    return (x+2*b+3*y)/(4*sum(w))
def bounds(v,l,h):
    x,b,y=v
    s=ratio(v)
    m=sum(v)
    # ln(2) times the gap, normalized by direction mass.
    # H(1/4)*ln(2) = ln(2)/2 - 3 ln(3/4)/4.
    c=s-F(3,5)-(b+(x+y)/2)/m
    d=F(-3,4)*(x+y)/m
    a,z=neglog(F(1,2))
    u,j=neglog(F(3,4))
    return (s*neglog(h)[0]+(1-s)*neglog(1-l)[0]+min(c*a,c*z)+d*j,
            s*neglog(l)[1]+(1-s)*neglog(1-h)[1]+max(c*a,c*z)+d*u)
def gap(v):return bounds(v,ratio(v),ratio(v))
assert inside(small) and inside(large)
for v in V+[O]:
    for j in range(11 if v==O else 8):
        assert gap(run(v,'1'*j))[0]>F(17,1000)
for i in (3,10):
    v=run(O,B(i))
    assert inside(v) and (precede(v,small) if i==3 else precede(large,v))
# Vertices of the rectangle intersected with both sides of the strip.
walls=[(1,0,42),(1,0,85),(0,1,99),(0,1,310),(100,-15,2200),(100,-15,4500)]
corners=[]
for (a,b,c),(d,e,f) in combinations(walls,2):
    t=a*e-b*d
    if not t:continue
    v=(F(c*e-b*f,100*t),F(1),F(a*f-c*d,100*t))
    if inside(v):corners.append(v)
assert len(corners)>=3
for v in corners:
    for n in range(1,6):
        x,_,y=normalize(run(v,'1'*n))
        assert 100*x-15*y<22
ex,ey=(F(1),F(0),F(0)),(F(0),F(0),F(1))
for j in range(2,8):
    xx,xd,xy=run(ex,B(j))
    yx,yd,yy=run(ey,B(j))
    co=[]
    for v in V:
        w=run(v,B(j))
        assert inside(w)
        a,d,c=w
        r,s=xx*d-xd*a,yx*d-yd*a
        t,u=xy*d-xd*c,yy*d-yd*c
        assert all(u-m*s>0 and 0<m*r-t<T*(u-m*s) for m in (0,T))
        co.append((d,r,s,t,u))
    # Compare all vertex pairs. The derivative numerators are affine, and
    # ru-st is affine since the quadratic terms cancel.
    for d,r,s,t,u in co:
        assert r*u-s*t>0
        for b,_,g,_,h in co:
            assert max(abs(r)+abs(s),abs(t)+abs(u))<F(94,100)*b*b
            assert r*u-s*t<F(62,100)*min(h,h-T*g)**2
seed='11101101100'
assert len(seed)==11
for e,c in zip([ex,(0,1,0),ey],zip(*data['W'])):assert run(e,seed)==c
assert gap(run(small,seed))[1]<-F(2,1000)
assert gap(run(large,seed))[0]>F(2,1000)
for v in V:assert 481<1000*ratio(run(v,seed))<487
for i in range(12):
    l=F(962+i,2000)
    h=l+F(1,2000)
    assert bounds(run(ex,seed),l,h)[1]<0
    for v in [ey,(F(1),0,T)]:assert bounds(run(v,seed),l,h)[0]>0
seen=set()
assert len(data['chains'])==2
for chain in data['chains']:
    p=small
    for i,j in chain:
        assert 2<=i<=7 and 2<=j<=7 and (i,j) not in seen
        seen.add((i,j))
        assert precede(run(small,B(i)+B(j)),p)
        p=run(large,B(i)+B(j))
    assert precede(large,p)
assert len(seen)==16
print('INDEPENDENT PASS',len(corners),len(seen))
