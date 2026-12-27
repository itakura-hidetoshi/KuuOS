"""Independent reverse-order tree checker. Reset to the leaf state for each query."""
from decimal import Decimal,localcontext
from functools import lru_cache
import sys,json
def require(ok):
    if not ok:raise ValueError('unresolved')
@lru_cache(None)
def H(i,d):
    p=Decimal(i)/d
    return -(p*p.ln()+(1-p)*(1-p).ln())/Decimal(2).ln()
# p lies in [1/4,3/4]. On this interval |H'| < 2.
# Arithmetic is done at 55 decimal digits; the pad dominates rounding.
def gate(x):
    a,b,c,k=x
    if k:return k==3
    m=a+b+c
    n=a+2*b+3*c
    p=Decimal(n)/(4*m)
    base=p-(H(1,4)*(a+c)+b)/m-Decimal('0.6')
    for d in [8192,2**24,2**56,2**112]:
        v=base+H(n*d//(4*m),d)
        if abs(v)>Decimal(2)/d+Decimal('1e-45'):return v>0
    raise ValueError('ambiguous')
def run(x,w):
    for t in w:
        a,b,c,k=x
        if gate(x):
            if t=='1':b,c=2*b,3*c
            else:a,b=3*a,2*b
            k=0
        else:k+=1
        x=(22*a+b+c,a+22*b+c,a+b+22*c,k)
    return x
def verify(lines):
    count=0
    stack=[]
    depth=width=0
    for i,row in reversed(list(enumerate(lines))):
        kind,w=row[:2],row[2:]
        require(set(w)<=set('01'))
        if kind=='= ':
            require(len(w)==44)
            count+=1
            stack.append(([run((1,1,1,0),w)] if i%12==part else [],0))
        else:
            require(kind=='? ' and len(w)<=38)
            a,j=stack.pop()
            b,k=stack.pop()
            require(all(not gate(run(x,w)) for x in a))
            require(all(gate(run(x,w)) for x in b))
            stack.append((a+b,max(j,k)+1))
            width=max(width,len(w))
    require(len(stack)==1)
    a,depth=stack.pop()
    n=count
    return dict(leaves=n,minBits=(n-1).bit_length(),queries=width,treeDepth=depth)
def task(part):
    globals()['part']=part
    with localcontext() as ctx:
        ctx.prec=55
        return verify(lines)
from multiprocessing import get_context
lines=open(sys.argv[1]).read().splitlines()
idx=int(sys.argv[2])
with get_context('fork').Pool(2) as pool:
    x,y=pool.map(task,[idx,idx+6])
require(x==y)
print(json.dumps(x,sort_keys=True))
