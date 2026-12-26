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
x,y=map(reach,[left,right])
w='0001101101011011101110111000000111100'
chain=[(x,y)]
for b in w:
    u=slow(x)
    check(u==slow(y))
    x,y=move(x,b,u),move(y,b,u)
    chain.append((x,y))
check(slow(x)!=slow(y))
count=[0]*len(w)
def agree(a,b,level):
    if level==len(w):return
    count[level]+=1
    u=exact(a)
    check(u==exact(b))
    if level+1<len(w):
        for bit in range(1+int(u)):agree(move(a,bit,u),move(b,bit,u),level+1)
sides=[]
for i in reversed(range(len(w))):
    x,y=chain[i]
    count[i]+=1
    u=exact(x)
    check(u==exact(y))
    check(chain[i+1]==(move(x,w[i],u),move(y,w[i],u)))
    prev=sum(count)
    bit=1-int(w[i])
    if u:agree(move(x,bit,u),move(y,bit,u),i+1)
    else:check(chain[i+1]==(move(x,bit,u),move(y,bit,u)))
    sides.append([len(w)-i,u,int(w[i]),sum(count)-prev])
print(json.dumps(dict(left=left,right=right,depth=len(w),word=w,levels=count,reverse=sides),sort_keys=True))
