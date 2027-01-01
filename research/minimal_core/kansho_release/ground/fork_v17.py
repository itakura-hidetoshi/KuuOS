"""Exact rational inequalities for the active-word proof. Python standard library only."""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
from pathlib import Path
import json

L=((66,2,1),(3,44,1),(3,2,22))
R=((22,2,3),(1,44,3),(1,2,66))
I=((1,0,0),(0,1,0),(0,0,1))
def dot(v,w):return sum(x*y for x,y in zip(v,w))
def mat(a,b):return tuple(tuple(dot(v,w) for w in zip(*b)) for v in a)
def vec(a,v):return tuple(dot(r,v) for r in a)
def power(a,n):
    t=I
    for _ in range(n):t=mat(a,t)
    return t
def det(M):
    (a,b,c),(d,e,f),(g,h,i)=M
    return a*(e*i-f*h)-b*(d*i-f*g)+c*(d*h-e*g)
def pt(v):return (Q(v[0],v[1]),Q(v[2],v[1]))
def lift(p):return (p[0],1,p[1])
def apply(M,p):return pt(vec(M,lift(p)))
def K(i):return mat(L,power(R,i))
def word(path):
    A=I
    for i in path:A=mat(K(i),A)
    return A

# Interval arithmetic for natural logarithms. Range reduction is exact.
@lru_cache(None)
def series(z):
    assert 1<=z<=2
    t=(z-1)/(z+1)
    n=20
    v=sum(2*t**(2*j+1)/(2*j+1) for j in range(n))
    e=2*t**(2*n+1)/((2*n+1)*(1-t*t))
    return v,v+e
def times(c,a):
    u,v=a
    return (c*u,c*v) if c>=0 else (c*v,c*u)
def add(*args):return tuple(map(sum,zip(*args)))
@lru_cache(None)
def log(z):
    assert z>0
    k=0
    while z<1:z*=2;k-=1
    while z>2:z/=2;k+=1
    return add(series(z),times(k,series(Q(2))))
def mass(v):return sum(v)
def prob(v):
    x,b,y=v
    return Q(x+2*b+3*y,4*mass(v))
def entropy(p):
    return add(times(-p,log(p)),times(p-1,log(1-p)))
def grad(v,p):
    # coefficient of direction v for the homogeneous score gap times ln(2)
    x,b,y=v
    m=mass(v)
    t=prob(v)
    return add(times(m*(t-Q(3,5))-b,log(Q(2))),times(-x-y,entropy(Q(1,4))),
               times(-m*t,log(p)),times(-m*(1-t),log(1-p)))
def score(v):return times(1/Q(mass(v)),grad(v,prob(v)))
def corners():
    return list(product([Q('.42'),Q('.85')],[Q('.99'),Q('3.1')]))
def strip(p):return p[0]-Q('.15')*p[1]
def inside(p):
    x,y=p
    return Q('.42')<=x<=Q('.85') and Q('.99')<=y<=Q('3.1') and Q('.22')<=strip(p)<=Q('.45')
def less(p,q):return min(q[1]-p[1],q[1]-p[1]-T*(q[0]-p[0]))
T=Q('.3')
low=(Q('.65'),Q('1.45'))
high=(Q('.65'),Q('2.8'))
chains=[[(3,2),(2,3),(2,4),(2,5),(2,6),(2,7),(4,7)],
        [(2,2),(4,2),(3,3),(5,3),(4,4),(3,5),(3,6),(3,7),(5,7)]]
def run():
    assert __debug__ and det(L)>0 and det(R)>0
    assert inside(low) and inside(high)
    root=(1,1,1)
    active=[]
    for p,j in product(corners(),range(8)):
        active.append(score(vec(power(R,j),lift(p)))[0])
    for j in range(11):
        active.append(score(vec(power(R,j),root))[0])
    assert min(active)>Q('.017')
    z0,z1=[pt(vec(K(i),root)) for i in [3,10]]
    assert inside(z0) and inside(z1) and less(z0,low)>0 and less(high,z1)>0
    # Check T1^n(D) misses the strip for 1<=n<=5. For the upper
    # bound on x-.15y use x<=.45+.15y in the undivided linear form.
    for n in range(1,6):
        U=power(R,n)
        a,b,c=[dot((1,-Q('.22'),-Q('.15')),v) for v in zip(*U)]
        for y in [Q('.99'),Q('3.1')]:
            assert max(a*Q('.42'),a*(Q('.45')+Q('.15')*y))+b+c*y<0
    metrics=[]
    for j in range(2,8):
        M=K(j)
        den=[];num=[];bottom=[];slopes=[]
        for p in corners():
            a,d,b=vec(M,lift(p))
            assert d>0 and inside(pt((a,d,b)))
            A,B,C,D=[d*M[k][i]-v*M[1][i] for k,v in [(0,a),(2,b)] for i in [0,2]]
            assert A*D-B*C==det(M)*d
            den.append(d)
            num.extend((abs(A)+abs(B),abs(C)+abs(D)))
            for t in [0,T]:
                r=D-t*B
                assert r>0 and 0<t*A-C<T*r
                bottom.append(r)
                slopes.append((t*A-C)/r)
        lip=max(num)/min(den)**2
        ang=det(M)*max(den)/min(bottom)**2
        assert lip<Q('.94') and ang<Q('.62')
        metrics.append([j,str(lip),str(ang),str(min(slopes)),str(max(slopes))])
    print('BLOCKS',len(metrics),'active lower',float(min(active)),flush=True)
    W=mat(L,word([3,2,2]))
    assert det(W)>0
    a,b=[score(vec(W,lift(p))) for p in (low,high)]
    assert a[1]<-Q('.002') and b[0]>Q('.002')
    ps=[prob(vec(W,lift(p))) for p in corners()]
    l,h=min(ps),max(ps)
    assert Q('.481')<l<h<Q('.487')
    bounds=[]
    for v in [(1,0,0),(0,0,1),(1,0,T)]:
        col=vec(W,v)
        # derivative in p has sign p-prob(col)
        near=max(l,min(h,prob(col)))
        u=times(1/Q(mass(col)),grad(col,near))[0]
        z=max(times(1/Q(mass(col)),grad(col,t))[1] for t in (l,h))
        assert u<=z
        if v==(1,0,0):assert z<0
        else:assert u>0
        bounds.append([u,z])
    print('SEED',float(a[1]),float(b[0]),[[float(t) for t in row] for row in bounds],flush=True)
    assert not set(chains[0])&set(chains[1])
    steps=[]
    for chain in chains:
        p=low
        for path in chain:
            M=word(path)
            u,v=apply(M,low),apply(M,high)
            steps.append(less(u,p))
            p=v
        steps.append(less(high,p))
    assert min(steps)>Q('.0027')
    print('COVER',len(steps),float(min(steps)))
    def lower(x):return int(x*10**12//1)
    def upper(x):return -lower(-x)
    out=dict(blocks=metrics,chains=chains,slack=list(map(str,steps)),W=W,
        active_lower_1e12=lower(min(active)),seed_upper_lower_1e12=[upper(a[1]),lower(b[0])],
        grad_intervals_1e12=[[lower(u),upper(v)] for u,v in bounds],reachable=[[str(t) for t in p] for p in [z0,z1]])
    Path('fork17.json').write_text(json.dumps(out,sort_keys=True)+'\n')
if __name__=='__main__':run()
