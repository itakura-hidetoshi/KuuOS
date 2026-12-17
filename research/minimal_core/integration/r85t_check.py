"""Dual posterior propagation, binomial integration, independent risk formula."""
import sys,json,hashlib,math
from fractions import Fraction as F
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85s_dual import successor,move

def advance(w,j,x):
    return [v*r**x*(8-r)**(j-x) for v,r in zip(w,(5,4,3))]

def prob(w):return F(1,2)+F(w[0]-w[2],8*sum(w))

def block(k,q,old_total,z,d,p):
    out=[0]*13
    truth=F(p,8)
    base=truth*(1-truth)
    for j in range(d+1):
        for a in range(j+1):
            mass=math.comb(j,a)*p**a*(8-p)**(j-a)*8**(d-j)
            u=advance(k,j,a)
            v=advance(q,j,a)
            x,y=prob(u),prob(v)
            costs=[round((base+(b-truth)**2)*10**12) for b in (x,y,(x+y)/2)]
            if not j:out[:3]=costs
            if j<d:
                for h,b in enumerate(costs):out[3+h]+=mass*b
            else:
                left,right=F(sum(u),old_total),F(sum(v),z)
                ix=0 if left>right else 1 if right>left else 2
                out[6+ix]+=mass
                for h,b in enumerate(costs+[costs[ix]]):out[9+h]+=mass*b
    return out

def check(version,name,ps):
    counts=[0]*10
    sums=[0]*13
    digest=hashlib.sha256()
    sizes=[]
    for i in range(4096):
        key=('R85%s-v1-%d'%(version,i)).encode('ascii')
        ys=[b&7<p for b,p in zip(hashlib.shake_256(key).digest(40),ps)]
        high=pos=t=0
        for j,b in enumerate(ys,1):
            pos+=1 if b else -1
            high=max(pos,high)
            if high-pos>=8:
                t=j
                break
        d=t-32
        if d<=0:
            counts[int(t>0)]+=1
            continue
        counts[1+d]+=1
        k=(1,1,1)
        for j,b in enumerate(ys,1):
            k=move(k,b)
            if j==t:
                total=sum(k)
                q=successor(ys[:t])
                z=sum(q)
            elif j>t:q=move(q,b)
        record=[[version,name,i],'HOLD',[t,sum(ys[:t])],40-t,sum(ys[t:]),z,q]
        sizes.append(len(json.dumps(record,separators=(',',':')).encode())+32)
        v=block(k,q,total,z,d,ps[-1])
        digest.update(str((i,t,k,q,z,v)).encode())
        sums=[b+x*(1 if j<3 else 8**(8-d)) for j,(b,x) in enumerate(zip(sums,v))]
    return [counts,sums,digest.hexdigest(),[sum(sizes),max(sizes,default=0)]]

data=json.load(open(sys.argv[1]))
parent=json.load(open(sys.argv[2]))['results']['rows']
for version in 'ST':
    for name,ps in [('stable',[5]*40),('pulse',[5]*16+[3]*8+[5]*16),('persistent',[5]*16+[3]*24)]:
        row=check(version,name,ps)
        if row!=data.pop(version+'/'+name):raise ValueError('audit')
        if version=='S':
            ref=parent[name+'/3/short']
            if [sum(row[0][2:]),*row[1][:2]]!=[ref[0],*ref[2:4]]:raise ValueError('parent')
if data:raise ValueError('extra')
print('S replay and T held paths verified')
