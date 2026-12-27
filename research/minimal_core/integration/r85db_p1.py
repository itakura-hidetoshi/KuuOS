from pathlib import Path
source=Path(__file__).with_name(("r85cr_r1_"+__import__("sys").argv[1]+".py")).read_text()
exec(source[:source.index("def deep()")])
from functools import lru_cache
U=16384 if sys.argv[1]=='candidate' else 8192
@lru_cache(None)
def table(i):return ent(i,U)
slow=exact
def exact(s):
    a,b,c,k=s
    if k:return k==3
    m=a+b+c
    n=a+2*b+3*c
    i=n*U//(4*m)
    # Binary entropy on [1/4,3/4] has slope in [-2,2].
    # Only approximate H(p) at floor(U*p)/U. Pad by 2 ln(2)/U.
    h,j=table(i)
    t=(5*n-12*m-20*b)*U
    lo=min(t*z for z in LN)+20*m*(h-2*LN[1])-5*U*(a+c)*HQ[1]
    hi=max(t*z for z in LN)+20*m*(j+2*LN[1])-5*U*(a+c)*HQ[0]
    if lo>0:return True
    if hi<0:return False
    return slow(s)
def reach(h):
    s=(1,1,1,0)
    for b in h:s=move(s,b,exact(s))
    return s

left='10010010000010011101101101101101101011101110000000'
right='01000100110011011101101101101101101011101110000000'

w='0001101101011011101110111000000111100'
def probe(x,y):
 q=[(x,y,'')]
 for depth in range(25):
  nxt=[]
  for a,b,p in q:
   g=exact(a)
   if g!=exact(b):return p
   for bit in ('01' if g else '0'):
    nxt.append((move(a,bit,g),move(b,bit,g),p+bit))
  q=nxt
 return None
data=[]
for i in range(1,6):
 if left[-i:]!=right[-i:]:break
 p=probe(reach(left[:-i]),reach(right[:-i]))
 check(p is not None and len(p)==18+i)
 def diff(s,t,q):
  a,b=reach(s),reach(t)
  for r in q:
   u,v=slow(a),slow(b)
   check(u==v)
   a,b=move(a,r,u),move(b,r,v)
  return slow(a)!=slow(b)
 check(diff(left[:-i],right[:-i],p))
 check(diff(left[:-i],right[:-i],left[-i:]+w))
 data.append([i,p,len(p),len(w)+i])
print(json.dumps(dict(preimages=data)))
