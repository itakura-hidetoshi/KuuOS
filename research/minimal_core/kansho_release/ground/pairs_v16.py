"""Finite non-symmetric pairs. Shortest word from exhaustive branching at active gates only."""
from ladder_v10 import reach,move,exact
from fractions import Fraction
import csv,json,sys
from math import isqrt
from pathlib import Path
from functools import lru_cache
@lru_cache(140000)
def gate(x):return exact(x)
def visit(x,w):
    for b in w:x=move(x,b,gate(x))
    return x
root=(1,1,1,0)
def scale(x,y):
    if x[3]!=y[3]:return -1
    v=[Fraction(a,b) for a,b in zip(x[:3],y[:3])]
    z=max(v)/min(v)-1
    n,d=z.numerator,z.denominator
    if not n:return -1
    return (d+isqrt(d*d+n*d))//n
def certify(x,y,i):
    j=max(range(3),key=lambda k:Fraction(x[k],y[k]))
    l=min(range(3),key=lambda k:Fraction(x[k],y[k]))
    s,t=(i+1)*y[j],i*x[j]
    assert x[3]==y[3] and min(s,t)>0
    for a,b in zip(x[:3],y[:3]):
        assert i*s*a<=(i+1)*t*b and i*t*b<=(i+1)*s*a
    assert (i+1)**2*x[j]*y[l]>(i+2)**2*x[l]*y[j]
    return [s,t]
def shortest(x,y,limit):
    # Unordered expansions are not merged. If both inactive the two
    # children agree for each endpoint, hence just one branch is needed.
    level=[(x,y,'')]
    total=0
    for d in range(limit+1):
        nxt=[]
        for a,b,w in level:
            u,v=gate(a),gate(b)
            total+=1
            if u!=v:return w,total
            if d==limit:continue
            for c in ('01' if u else '0'):
                p,r=move(a,c,u),move(b,c,v)
                if not u:assert p==move(a,'1',u) and r==move(b,'1',v)
                nxt.append((p,r,w+c))
        level=nxt
    raise AssertionError('no separator')
def run():
    rows=[]
    prev=0
    for row in csv.DictReader(open(sys.argv[3])):
        d=int(row['depth'])
        if d>22:break
        a,b,q=[row[k] for k in ('left','right','query')]
        x=visit(root,a)
        candidates=[]
        for k in range(1,len(b)+1):
            h=b[-k:]
            y=visit(root,h)
            i=scale(x,y)
            if i<max(2**(d+1),prev+1) or x[0]==x[2] or y[0]==y[2]:continue
            if gate(visit(x,q))!=gate(visit(y,q)):candidates.append((i,h,y))
        for i,h,y in sorted(candidates):
            w,n=shortest(x,y,d)
            if len(w)!=d:continue
            assert x==reach(a) and y==reach(h)
            rows.append(dict(left=a,right=h,scale=i,witness=certify(x,y,i),depth=d,query=w,tests=n))
            prev=i
            print('PAIR',d,i,len(h),n,flush=True)
            break
    assert len(rows)>=2
    Path('pairs16.json').write_text(json.dumps(rows,sort_keys=True)+'\n')
if __name__=='__main__':run()
