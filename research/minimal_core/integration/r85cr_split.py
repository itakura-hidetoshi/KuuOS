from pathlib import Path
source=Path(__file__).with_name("r85cr_r1_candidate.py").read_text()
exec(source[:source.index("def deep()")])
from functools import lru_cache
U=int(sys.argv[3])
check(U in (16384,65536))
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
p='110'*int(sys.argv[1])
x=reach(p+'1011110000000')
y=reach(p+'1011101110000000')
w=sys.argv[2]
count=[0]*len(w)
def verify(a,b,d):
    count[d]+=1
    u=exact(a)
    check(u==exact(b))
    if d+1<len(w):
        for bit in range(1+int(u)):verify(move(a,bit,u),move(b,bit,u),d+1)
verify(x,y,0)
for b in w:
    x=move(x,b,slow(x))
    y=move(y,b,slow(y))
check(slow(x)!=slow(y))
print(json.dumps(dict(prefix=p,split=w,levels=count,depth=len(w),outputs=[slow(x),slow(y)])))
