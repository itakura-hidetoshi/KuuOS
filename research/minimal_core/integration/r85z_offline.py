"""Independent reconstruction from masked samples and prefix sums."""
from hashlib import sha256,shake_256
from fractions import Fraction as Q
from functools import cache
from math import prod
import json,sys

@cache
def probability(g,l,r,hits):
    if g:
        bit=l if g<0 else r
        return Q(1,2) if bit is None else Q(1+2*bit,4)
    if l is None or r is None or l!=r:return Q(1,2)
    w=[prod(p if b else 4-p for b in hits) for p in range(1,4)]
    q=sum(j*v for j,v in enumerate(w,1))/Q(4*sum(w))
    return q if l else 1-q

@cache
def loss(p,y):return round((p-y)**2*10**12)

def generate(env,n):
    stream=shake_256(b'R85Z-v1-%d'%n).digest(384)
    x=[];y=[]
    for j in range(48):
        tied=env=='common' or env=='release' and j in range(16,24)
        bits=[stream[j*8+(0 if tied else s)]&1 for s in range(4)]
        x.append(bits)
        dirs={'stable':0,'switch':15*(j>=24),'split':5*(j>=24),'pulse':15*(24<=j<32),
              'common':0,'release':15*(j>=24),'opposite':12}[env]
        y.append([bits[(s+(1 if dirs>>s&1 else 3))%4]^int(stream[8*j+s+4]&3==0) for s in range(4)])
    return x,y

def act(history,t,i,signals,mode,other=None):
    pairs=[(a,b,y) for a,b,y in history[-8:] if a!=None and b!=None]
    diff=sum(int(b==y)-int(a==y) for a,b,y in pairs)
    g=(diff>0)-(diff<0)
    m=3 if -2<diff<2 or t%4==3 else 1 if g<0 else 2
    extra=reused=absent=0
    values=[None,None]
    for port in (0,1):
        if not m&(1<<port):continue
        source=(i+(-1 if port==0 else 1))%4
        if mode=='W':source=(source+2)%4
        if other is not None and source in other:
            values[port]=other[source]
            reused+=1
        elif mode=='S':absent+=1
        else:
            values[port]=signals[source]
            extra+=1
    a,b=values
    q=probability(g,a,b,tuple(j==k for j,l,k in pairs if j==l) if g==0 and a==b else ())
    return (g,m,a,b,q.numerator,q.denominator),q,[extra,reused,absent,m.bit_count(),0]

def trigger(hist):
    left=right=None
    w=[[47]+[1]*47 for _ in range(2)]
    for t,(a,b,y) in enumerate(hist[:24]):
        if t:w[0][t],w[1][t]=w[1][t],w[0][t]
        for s,bit in enumerate((a,b)):
            u=2 if bit is None else 1+2*(bit==y)
            w[s]=[v*u for v in w[s]]
        if 2*sum(sum(r[1:t+1]) for r in w)>sum(map(sum,w)):return t+1
    return 0

def rolling(seq):
    prefix=[0]
    for x in seq:prefix.append(prefix[-1]+x)
    return [prefix[j]-prefix[j-8] for j in range(24,49)]

def verify(env,data):
    arms='KCBSUNW'
    chains={a:sha256() for a in arms}
    totals={a:[dict(v=[0]*18,exit=[0]*24,delay=[0]*25) for _ in range(2)] for a in arms}
    for n in range(256):
        x,y=generate(env,n)
        base=[]
        for i in range(4):
            history=[];cost=[];ports=[];probs=[];read=[]
            for t in range(48):
                r,p,c=act(history,t,i,x[t],'K')
                history.append((r[2],r[3],y[t][i]))
                cost.append(loss(p,y[t][i]))
                probs.append(p)
                ports.append({(i+d)%4:z for d,z in zip((-1,1),r[2:4]) if z is not None})
                read.append(c[0])
            base.append((history,cost,ports,probs,read))
        for mode in arms:
            tape=sha256()
            for i in range(4):
                donor=base[(i+2)%4]
                alert=trigger(base[i][0])
                tape.update(bytes([alert]))
                h=[] if mode=='N' else base[i][0][:24]
                f=base[i][1][:24]
                meter=[0]*5
                changes=0
                for t in range(24,48):
                    if mode in 'BC':
                        p=donor[3][t] if mode=='B' else Q(1,2)
                        r=(0,0,None,None,p.numerator,p.denominator)
                        meter[4]+=mode=='B'
                    else:
                        r,p,c=act(h,t,i,x[t],mode,None if mode=='K' else donor[2][t])
                        meter=[a+b for a,b in zip(meter,c)]
                        h.append((r[2],r[3],y[t][i]))
                    changes+=p!=base[i][3][t]
                    tape.update(str(r+(y[t][i],)).encode())
                    f.append(loss(p,y[t][i]))
                others=[z for j,z in enumerate(base) if j!=i]
                allcost=[sum(z) for z in zip(f,*(v[1] for v in others))]
                ok=[v<=8000000000000 for v in rolling(allcost)]
                local=[v<2000000000000 for v in rolling(f)]
                eligible=ok[0]
                stay=all(ok)
                if mode=='K':baseline=stay
                row=totals[mode][int(bool(alert))]
                returned=0
                if eligible and not stay:
                    j=ok.index(False)
                    row['exit'][j-1]+=1
                    for k in range(j+2,len(ok)):
                        if ok[k] and ok[k-1]:
                            row['delay'][k-j]+=1
                            returned=1
                            break
                counts=[1,sum(f[24:]),sum(allcost[24:]),*meter,sum(sum(z[4][24:]) for z in others),
                        eligible,stay,returned,baseline and not stay,stay and not baseline,
                        sum(ok[1:]),sum(local[1:]),sum(a and not b for a,b in zip(ok[1:],local[1:])),changes]
                row['v']=[a+b for a,b in zip(row['v'],counts,strict=True)]
            chains[mode].update(tape.digest())
    for a in arms:
        if data.pop(a)!=totals[a]+[chains[a].hexdigest()]:raise ValueError((env,a))
    if data or chains['K'].digest()!=chains['U'].digest():raise ValueError(env)
    print(env,'7 arms verified',chains['U'].hexdigest())

data=json.load(open(sys.argv[1]))
for e in ('stable','switch','pulse','split','common','release','opposite'):verify(e,data.pop(e))
if data:raise ValueError('extra')
