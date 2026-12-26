import pathlib
exec(pathlib.Path(__file__).with_name("r85cp_r1_candidate.py").read_text().split("out=dict(deep=deep()")[0])
# Fixed scale outward enclosure for ln on [1/4,1].
def neglog(n,d):
    check(d<=4*n and n<=d)
    x,y=d-n,d+n
    a,b=x*x,y*y
    total=0
    for i in range(48):
        total+=((2<<65)*x)//((2*i+1)*y)
        x*=a
        y*=b
    return total,total+49
def ent(n,d):
    x,y=neglog(n,d)
    u,v=neglog(d-n,d)
    return n*x+(d-n)*u,n*y+(d-n)*v
LN=neglog(1,2)
HQ=ent(1,4)
def exact(s):
    a,b,c,k=s
    if k:return k==3
    m=a+b+c
    d=4*m
    n=a+2*b+3*c
    h,j=ent(n,d)
    # 5*d*ln2*(score-3/5)
    t=5*n-3*d-20*b
    lo=min(t*i for i in LN)+5*h-5*(a+c)*HQ[1]
    hi=max(t*i for i in LN)+5*j-5*(a+c)*HQ[0]
    check(lo>0 or hi<0)
    return lo>0
def move(s,y,on):
    return (*update(s[:3],int(y) if on else None),0 if on else s[3]+1)
def deep():
    def reach(h):
        s=(1,1,1,0)
        for y in h:s=move(s,y,exact(s))
        return s
    x,y=map(reach,('11110111101011','1011111101011'))
    layer=[(x,y,'')]
    counts=[]
    for depth in range(19):
        nxt=[]
        counts.append(len(layer))
        for u,v,h in layer:
            a,b=exact(u),exact(v)
            if a!=b:
                check(depth==18)
                return dict(word=h,levels=counts)
            for bit in range(1+int(a)):nxt.append((move(u,bit,a),move(v,bit,b),h+str(bit)))
        layer=nxt
    raise ValueError('no split')

print(deep())
