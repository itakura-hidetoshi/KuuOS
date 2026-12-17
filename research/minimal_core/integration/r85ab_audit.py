"""Independent bitset matching and masked-window forecast replay."""
import sys,json
from pathlib import Path
from hashlib import shake_256,sha256
sys.path.insert(0,str(Path(__file__).resolve().parent))
# Pure helpers from R85Z offline, blob 70bdcd7040a329b9a94862fb86cb02a9830ce9d9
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



# Reference construction via two SHA256 passes on a public test vector key.
inner=bytes(v^54 for v in [11]*20+[0]*44)
outer=bytes(v^92 for v in [11]*20+[0]*44)
def mac(data):return sha256(outer+sha256(inner+data).digest()).digest()
if mac(b'Hi There').hex()!='b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7':
    raise ValueError('vector')

def generate(e,n):
    data=shake_256(b'R85AB-v1-%d'%n).digest(512)
    x=[];y=[]
    for t in range(64):
        b=[data[8*t+(0 if e=='common' else s)]%2 for s in range(4)]
        x.append(b)
        y.append([b[s-1]^(data[8*t+4+s]%4==0) for s in range(4)])
    logs=[]
    for i in range(4):
        h=[];cost=[];packets=[]
        for t in range(64):
            r,p,_=act(h,t,i,x[t],'K')
            h.append((r[2],r[3],y[t][i]))
            cost.append(loss(p,y[t][i]))
            packets.append([((i+d)%4,r[j+2]) if r[j+2]!=None else None for j,d in enumerate((-1,1))])
        logs.append((cost,packets))
    return x,y,logs

def replay(e,expected):
    sums={a:[[[0]*16 for _ in range(6)],[0]*8] for a in 'KVHQDM'}
    hashes={a:sha256() for a in sums}
    for n in range(64):
        x,y,logs=generate(e,n)
        paths={a:sha256() for a in sums}
        for i in range(4):
            others=[v for j,v in enumerate(logs) if j!=i]
            costs=list(map(sum,zip(*(v[0] for v in others))))
            frames=[]
            for t in range(64):
                fault=t in range(24,32)
                u=t-int(fault and e=='delayed')
                frame={}
                for j in range(6):
                    p=others[j//2][1][u][j%2]
                    if p==None or fault and e in ('loss','outage'):continue
                    k=(j-n-(2 if e=='rewire' and t>=24 else 0))%6
                    source,bit=p
                    prefix=b'R85AB'+bytes([n,i,k,u+1,source])
                    sent=bit^int(fault and e=='upstream')
                    received=sent^int(fault and e=='transport')
                    frame[k]=(source,received,mac(prefix+bytes([sent]))==mac(prefix+bytes([received])),u==t)
                frames.append(frame)
            for arm in sums:
                history=[];system=[];records=[]
                evidence=[[[] for k in range(6)] for j in range(2)]
                quarantine={}
                failed=isolated=recovered=after=False
                for t,frame in enumerate(frames):
                    if t==32:carried=len(quarantine)
                    v=sums[arm][0][(t-16)//8] if t>=16 else [0]*16
                    pairs=[r for r in history[-8:] if None not in r]
                    d=sum((b==z)-(a==z) for a,b,z in pairs)
                    g=(d>0)-(d<0)
                    mask=3 if abs(d)<2 or t%4==3 else 1 if d<0 else 2
                    ids=[]
                    for lines in evidence:
                        winners=[]
                        for k,hits in enumerate(lines):
                            recent=[ok for tick,ok in hits if tick>=t-16]
                            if k not in quarantine and len(recent)>=4 and all(recent):winners.append(k)
                        ids.append(winners[0] if len(winners)==1 else -1)
                    direct={};active=[j for j in (0,1) if mask&(1<<j)]
                    audit=t<16 or t%4==3
                    ask=set(ids[j] for j in active)
                    if audit or -1 in ask or arm not in 'DM':ask=set(range(6))
                    if arm=='K':ask=set()
                    v[2]+=len(ask)
                    packets={}
                    for k in sorted(ask.intersection(frame)):
                        v[3]+=1
                        s,b,ok,now=frame[k]
                        if arm!='V' and not ok:
                            v[6]+=1
                            if arm in 'QDM':
                                isolated=True
                                v[7]+=k not in quarantine
                                quarantine[k]=0
                                for lines in evidence:lines[k]=[]
                        elif not now:v[10]+=1
                        else:packets[k]=(s,b)
                    used=[0,0];vals=[None,None]
                    for j in active:
                        k=ids[j]
                        src=(i+(-1 if j==0 else 1))%4
                        if not audit and k in packets and k not in quarantine and packets[k][0]==src:
                            vals[j]=packets[k][1]
                            used[j]=1
                            v[5]+=1
                            after|=t>=32
                            if vals[j]!=x[t][src]:failed=True;v[9]+=1
                        else:
                            v[4]+=1
                            if e=='outage' and t in range(24,32):v[11]+=1
                            else:direct[j]=vals[j]=x[t][src]
                    for k,(src,bit) in packets.items():
                        if k in quarantine:
                            for j,z in direct.items():
                                if src==(i-1+2*j)%4:
                                    quarantine[k]=(quarantine[k]+1) if z==bit else 0
                                    if quarantine[k]==2:
                                        del quarantine[k]
                                        recovered=True
                                        v[8]+=1
                        else:
                            for j,z in direct.items():evidence[j][k].append((t,z==bit))
                    a,b=vals
                    p=probability(g,a,b,tuple(l==z for l,r,z in pairs if l==r) if not g and a==b else ())
                    label=y[t][i]
                    history.append((a,b,label))
                    amount=loss(p,label)
                    system.append(costs[t]+amount)
                    if t<16:continue
                    r=(g,mask,a,b,p.numerator,p.denominator,label)
                    records.append(r)
                    paths[arm].update(str((r,ids,sorted(ask),used,[quarantine.get(k,-1) for k in range(6)])).encode())
                    v[0]+=amount;v[1]+=system[-1]
                    v[12]+=sum(system[-8:])<=8000000000000
                    v[13]+=len(quarantine)
                    if arm!='K':
                        v[14]+=r!=base[t-16]
                        v[15]+=r[4:6]!=base[t-16][4:6]
                if arm=='K':base=records
                inside=[sum(system[t-8:t])<=8000000000000 for t in range(16,65)]
                for j,value in enumerate((inside[0],all(inside),records==base,failed,isolated,recovered,after,carried)):
                    sums[arm][1][j]+=value
        for arm in sums:hashes[arm].update(paths[arm].digest())
    if expected['D']!=expected['M']:raise ValueError('handoff')
    for arm in sums:
        if expected.pop(arm)!=sums[arm]+[hashes[arm].hexdigest()]:raise ValueError((e,arm))
    if expected:raise ValueError('extra')
    print(e,hashes['M'].hexdigest())

data=json.load(open(sys.argv[1]))
for env in ('stable','rewire','delayed','loss','outage','transport','upstream','common'):
    replay(env,data.pop(env))
if data:raise ValueError('environment')
