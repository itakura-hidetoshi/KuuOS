"""No candidate imports. Branch only over exposed coordinates."""
import sys,json
from math import comb,prod,log2
from functools import cache
from itertools import product,permutations
from fractions import Fraction as Q

@cache
def stats(c):
    n,m=c
    u,v,w=5**n*3**m,4**(n+m),3**n*5**m
    z=u+v+w
    mu=Q(u-w,z)
    def H(p):
        return sum(-float(x)*log2(float(x)) for x in (p,1-p))
    law=H(Q(1,2)+mu/8)-(v+(u+w)*H(Q(5,8)))/z
    state=1-H(Q(1,2)+mu/4)
    return round(law,12),round(state,12),(Q(u,z),Q(w,z)),mu

@cache
def choose(x,k,p):
    scores=[stats(c)[k] for c in x]
    top=max(scores)
    keys=tuple(i for i in p if scores[i]==top)
    return keys,keys[0]

def add(x,i,y):
    a,b=x[i]
    return x[:i]+((a+y,b+1-y),)+x[i+1:]

def evaluate(k,s):
    tally=[0]*16
    others=[i for i in range(3) if i!=s]
    def walk(t,b,f,r,n,aligned):
        if any(r[i]!=b[i] for i in others) or (aligned and f!=r):
            raise ValueError('replay')
        if t:
            for j in (2,3):
                tally[9+2*(t-1)+j-2]+=n*any(stats(f[i])[j]!=stats(r[i])[j] for i in others)
        B,F,R=[choose(x,k,p) for x in (b,f,r)]
        for i,event in enumerate((B[0]!=F[0],B[1]!=F[1],F[1]!=R[1])):
            tally[3*t+i]+=n*event
        if t==2:
            a=list(r)
            a[s]=f[s]
            d=list(f)
            d[s]=r[s]
            tally[13]+=n*(choose(tuple(a),k,p)[1]!=F[1])
            tally[14]+=n*(choose(tuple(d),k,p)[1]!=R[1])
            tally[15]+=n
            return
        i,j=B[1],F[1]
        for y in (0,1):
            for z in ((y,) if i==j else (0,1)):
                walk(t+1,add(b,i,y),add(f,j,z),add(r,i,y),n//(2 if i==j else 4),aligned and i==j)
    for p in permutations(range(3)):
        for ns in product(range(4),repeat=3):
            x=tuple((a,3-a) for a in ns)
            y=x[:s]+((0,0),)+x[s+1:]
            walk(0,x,y,y,64*prod(comb(3,a) for a in ns),True)
    return tally

expected={key:[evaluate(k,s) for s in range(3)] for k,key in enumerate(('law','state'))}
if json.load(open(sys.argv[1]))!=expected:
    raise ValueError('counterfactual counts')
print('96 entries verified by partial exposure enumeration')
