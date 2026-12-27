from pathlib import Path
import sys,subprocess
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
standard=slow
def refined(s):
    try:
        return standard(s)
    except ValueError:
        pass
    a,b,c,k=s
    assert not k and min(a,b,c)>0
    m=a+b+c
    d=4*m
    n=a+2*b+3*c
    for prec in (116,224,448,896):
        Q=1<<prec
        def logbound(u,v):
            # 2 atanh((v-u)/(v+u)), exact rational powers, outward rounding
            assert v<=4*u<=4*v
            x,y=v-u,v+u
            X,Y=x,y
            z=0
            for j in range(prec):
                z+=2*Q*X//((2*j+1)*Y)
                X*=x*x
                Y*=y*y
            den=(2*prec+1)*Y*(y*y-x*x)
            return z,z+prec+(2*Q*X*y*y+den-1)//den
        terms=[(5*n-3*d-20*b,1,2),(5*n,n,d),(5*(d-n),d-n,d),(-(a+c)*5,1,4),(-(a+c)*15,3,4)]
        lo=hi=0
        for t,u,v in terms:
            l,h=logbound(u,v)
            lo+=min(t*l,t*h)
            hi+=max(t*l,t*h)
        if lo>0 or hi<0:
            print("refined",s,prec,lo,hi,flush=True)
            return lo>0
    raise ArithmeticError(s)
slow=refined
rev=int(sys.argv[1]=='reference')
M=131072 if rev else 65536
def grid(i):
    l,h=ent(i,M)
    t=(l<<40)//(M*LN[1])
    check((h<<40)<=M*LN[0]*(t+2))
    return t
p=subprocess.Popen(['./verify'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
part=int(sys.argv[2])
print(part,rev,M,*[grid(min(i,3*M//4)) for i in range(M//4,3*M//4+2)],file=p.stdin,flush=True)
queries=0
for line in p.stdout:
    if line.startswith('!'):
        n,count,bound,depth=map(int,line[2:].split())
        break
    check(line.startswith('? '))
    s=(1,1,1,0)
    for bit in line[2:].strip():s=move(s,bit,exact(s))
    print(int(slow(s)),file=p.stdin,flush=True)
    queries+=1
check(p.wait()==0 and n>0 and count==len(range(part,n,7)) and bound==queries)
print(json.dumps(dict(branch=part,leaves=n,checked=count,boundary=bound,depth=depth),sort_keys=True))
