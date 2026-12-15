"""R85H finite latent reference check. Hidetoshi Itakura / 板倉英俊. Apache-2.0."""
from research.minimal_core.integration import r85h_partial_observation as h
from fractions import Fraction as Q
from itertools import product
from functools import lru_cache
worlds=list(product([1,3],repeat=3))
@lru_cache(None)
def exact(t,remaining=h.ORD,k=3):
    if k==0:return Q(0)
    weights=[(w[0] if t[0]>=0 else 4-w[0])**abs(t[0])*(w[1] if t[1]>=0 else 4-w[1])**abs(t[1])*(w[2] if t[2]>=0 else 4-w[2])**abs(t[2]) for w in worlds]
    d=sum(weights)
    def key(pair):
        axis=h.AX.index(pair[1])
        p=Q(sum(u*w[axis] for u,w in zip(weights,worlds)),4*d)
        return (-round(float(p)+h.G.entropy(float(p)),12),pair[0])
    target=min(remaining,key=key)
    i=h.AX.index(target[1])
    rest=tuple(x for x in remaining if x!=target)
    total=Q(0)
    for y in [0,1]:
        den=sum(u*(w[i] if y else 4-w[i]) for u,w in zip(weights,worlds))
        t1=tuple(x+(2*y-1)*(idx==i) for idx,x in enumerate(t))
        total+=Q(den,4*d)*(y+exact(t1,rest,k-1))
    return total
states=[t for t in product(range(-3,4),repeat=3) if sum(map(abs,t))<=5]
for t in states:
 if exact(t)!=h.reward(t):raise ValueError(t)
print(len(states),"terminal values exact")
for k in range(1,6):
 for a in ('info_stop','value_stop'):
  v=h.choose(a,k,h.ZERO,h.ZERO,h.COST)[0]
  total=Q()
  for w in worlds:
   for labels in product((0,1),repeat=k):
    t=h.ZERO;used=h.ZERO;p=Q(1,8)
    for n,y in enumerate(labels):
     _,axis=h.choose(a,k-n,t,used,h.COST)
     if axis<0:
      p/=2
      continue
     p*=Q(w[axis] if y else 4-w[axis],4)
     t=h.bump(t,axis,2*y-1)
     used=h.bump(used,axis,1)
    total+=p*(exact(t)-sum(used)*h.COST)
  if total!=v:raise ValueError((a,k))
print("10/10 expected scores exact")
