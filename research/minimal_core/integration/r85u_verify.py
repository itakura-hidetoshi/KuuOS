"""Independent count lattice with absorbing disclosure stops."""
import sys,json,math,hashlib
from fractions import Fraction as F
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85s_dual import successor,move

def advance(w,n,x):
    return tuple(a*b**x*(8-b)**(n-x) for a,b in zip(w,(5,4,3)))

def information(k,q,t,d):
    s=sum(q)
    a=[i*(240-3*t) for i in k]
    h=l=b=0
    for j in range(d+1):
        powers=advance((1,1,1),d,j)
        joint=[x*y for x,y in zip(q,powers)]
        z=sum(joint)
        scale=math.comb(d,j)/(s*8**d)
        h-=scale*z*math.log2(z/(s*8**d))
        l+=scale*sum(x*math.log2(x*s/(y*z)) for x,y in zip(joint,q))
        first=sum(x*y for x,y in zip(a,powers))
        b+=scale*sum(x*math.log2(x*s/(y*z)) for x,y in ((first,sum(a)),(z-first,s-sum(a))))
    return h,l,b

def block(k,q,t,u,z,p):
    d=t-32
    def prob(w):return F(1,2)+F(w[0]-w[2],8*sum(w))
    def risks(j,x):
        a,b=prob(advance(k,j,x)),prob(advance(q,j,x))
        return [[round((r*(1-r)+(y-r)**2)*10**12) for y in (a,b,(a+b)/2)]
                for r in (F(p,8),F(8-p,8))]
    winners=[]
    v=[0]*18
    for x in range(d+1):
        a,b=F(sum(advance(k,d,x)),u),F(sum(advance(q,d,x)),z)
        winners.append(0 if a>b else 1 if b>a else 2)
        mass=math.comb(d,x)*p**x*(8-p)**(d-x)
        for j,(f,s) in enumerate(zip(risks(0,0),risks(d,x))):
            for h,y in enumerate(f+s+[s[winners[x]]]):v[j*8+h]+=mass*y
    alive=[1]
    count=0
    for j in range(d+1):
        nxt=[0]*(j+2)
        for x,m in enumerate(alive):
            options=winners[x:x+d-j+1]
            if j==d or max(options)==min(options)<2:
                w=m*8**(d-j)
                count+=w
                v[16]+=j*w
                v[17]+=int(j<d)*w
                for h,s in enumerate(risks(j,x)):v[8*h+7]+=w*s[2 if j<d else winners[x]]
            else:
                nxt[x]+=m*(8-p)
                nxt[x+1]+=m*p
        alive=nxt
    if count!=8**d:raise ValueError('mass')
    return v

def audit(version,name,ps,row):
    digest=hashlib.sha256()
    total=[0]*18
    n=duration=size=worse=0
    for i in range(4096):
        seq=hashlib.shake_256(b'R85%s-v1-%d'%(version.encode(),i)).digest(40)
        ys=[b&7<p for b,p in zip(seq,ps)]
        high=pos=t=0
        for j,y in enumerate(ys,1):
            pos+=1 if y else -1
            high=max(pos,high)
            if high-pos>=8:
                t=j
                break
        if t<=32:continue
        k=(1,1,1)
        for j,y in enumerate(ys,1):
            k=move(k,y)
            if j==t:
                q=successor(ys[:j])
                u,z=sum(k),sum(q)
            elif j>t:q=move(q,y)
        rec=[[version,name,i],'HOLD',[t,sum(ys[:t])],40-t,sum(ys[t:]),z,q]
        size+=len(json.dumps(rec,separators=(',',':')).encode())+32
        v=block(k,q,t,u,z,ps[-1])
        h=information(k,q,t,t-32)
        if not all(abs(a-b)<=1e-9 for a,b in zip(h,row['info'][n],strict=True)):raise ValueError('bits')
        worse+=int(h[1]>0 and v[2]<v[5])
        n+=1
        duration+=t-32
        total=[a+b*8**(40-t) for a,b in zip(total,v)]
        digest.update(str((i,t,v)).encode())
    if len(row.pop('info'))!=n or row!=dict(n=n,bytes=size,worse=worse,duration=duration,
        totals=total,digest=digest.hexdigest()):raise ValueError('path')
    if version=='T':
        c,s,_,sizes=parent['T/'+name]
        if (sum(c[2:]),sizes[0],s[:3],s[9:])!=(n,size,[x//8**8 for x in total[:3]],total[3:7]):
            raise ValueError('T')
    print(version,name,n,digest.hexdigest())

data=json.load(open(sys.argv[1]))
parent=json.load(open(sys.argv[2]))['results']
for version in 'TU':
    for name,ps in [('stable',[5]*40),('pulse',[5]*16+[3]*8+[5]*16),('persistent',[5]*16+[3]*24)]:
        audit(version,name,ps,data.pop(version+'/'+name))
if data:raise ValueError('extra')
