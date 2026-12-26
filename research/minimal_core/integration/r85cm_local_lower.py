def check(v):
    if not v:raise ValueError('R85CD invariant')

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def predict(w):
    m=sum(w)
    p=(w[0]+2*w[1]+3*w[2])/(4*m)
    return p,H(p)-((w[0]+w[2])*H(.25)+w[1])/m

def update(w,y):
    a=[v*(1 if y is None else j if y else 4-j) for j,v in enumerate(w,1)]
    return tuple(21*x+sum(a) for x in a)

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

# Local diagnostic: controller only, unlimited direct availability and no override.
# Input words are external demand bits. Sleeping hides the demand from learning.
from functools import lru_cache
def advance(s,y):
    w,k=s
    on=decide('joint',w,k)
    a=update(w,y if on else None)
    g=gcd(*a)
    return tuple(v//g for v in a),0 if on else k+1
initial=((1,1,1),0)
layer={initial}
states={initial}
for t in range(14):
    layer={advance(s,y) for s in layer for y in (0,1)}
    states.update(layer)
levels=[{} for _ in range(10)]
@lru_cache(None)
def label(s,d):
    row=(decide('joint',*s),)
    if d:row+=tuple(label(advance(s,y),d-1) for y in (0,1))
    return levels[d].setdefault(row,len(levels[d]))
out=[]
for depth in range(9):
    n=len({label(s,depth) for s in states})
    out.append([depth,n,(n-1).bit_length()])
print(json.dumps(dict(reachable=len(states),classes=out)))
