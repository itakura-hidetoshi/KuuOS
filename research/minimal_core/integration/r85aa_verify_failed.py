"""Independent bitset matching and masked-window forecast replay."""
import sys,json
from pathlib import Path
from hashlib import shake_256,sha256
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85z_offline import act,probability,loss

def generate(e,n):
    data=shake_256(b'R85AA-v1-%d'%n).digest(384)
    x=[];y=[]
    for t in range(48):
        tied=e=='common' or (e=='release' and t<24)
        b=[data[8*t+(0 if tied else i)]%2 for i in range(4)]
        x.append(b)
        y.append([b[(i+(1 if e=='switch' and t>=24 else 3))%4]^(data[8*t+i+4]%4==0) for i in range(4)])
    logs=[]
    for i in range(4):
        h=[];cost=[];packets=[]
        for t in range(48):
            r,p,_=act(h,t,i,x[t],'K')
            h.append((r[2],r[3],y[t][i]))
            cost.append(loss(p,y[t][i]))
            packets.append([(t,(i+2*j+3)%4,r[j+2]) if r[j+2]!=None else None for j in range(2)])
        logs.append((cost,packets))
    return x,y,logs

def choose(mask,bits,signals,window):
    winners=[]
    for k,(seen,ones) in enumerate(signals):
        overlap=mask&seen&window
        if overlap.bit_count()>=4 and not ((bits^ones)&overlap):winners.append(k)
    return winners[0] if len(winners)==1 else -1

def verify(e,expected):
    totals={a:[[[0]*17 for _ in range(4)],[0]*3] for a in 'KBTVF'}
    hashes={a:sha256() for a in totals}
    for n in range(128):
        x,y,logs=generate(e,n)
        paths={a:sha256() for a in totals}
        for i in range(4):
            others=[v for j,v in enumerate(logs) if j!=i]
            costs=list(map(sum,zip(*(v[0] for v in others))))
            transport=[]
            signal=[[0,0] for _ in range(6)]
            for t in range(48):
                fault=t in range(24,32)
                j=t-int(fault and e=='delayed')
                row=[]
                for k in range(6):
                    index=(k+n+(2 if e=='rewire' and t>=24 else 0))%6
                    packet=others[index//2][1][j][index%2]
                    if packet and not (fault and e in ('outage','loss')):
                        v=packet[2]^int(fault and e=='corrupt')
                        row.append((j,packet[1],v))
                        if j==t:
                            signal[k][0]|=1<<t
                            signal[k][1]|=v<<t
                    else:row.append(None)
                transport.append(row)
            for arm in totals:
                masks=[0,0];ones=[0,0]
                hist=[];states=[];f=[];system=[];records=[]
                for t,pack in enumerate(transport):
                    v=totals[arm][0][(t-16)//8] if t>=16 else [0]*17
                    past=[(a,b,c) for a,b,c in hist[-8:] if None not in (a,b)]
                    d=sum((a==c)-(b==c) for a,b,c in past)
                    g=(d<0)-(d>0)
                    m=3 if t%4==3 or abs(d)<2 else 1 if d>0 else 2
                    if arm=='K':ids=[-1,-1]
                    elif arm=='F' and t>16:ids=states[16]
                    else:ids=[choose(masks[j],ones[j],signal,((1<<t)-1)&(65535<<max(0,t-16))) for j in (0,1)]
                    if t>16:v[10]+=sum(u!=w for u,w in zip(states[-1],ids))
                    states.append(ids)
                    values=[None,None];use=[0,0]
                    if arm!='K':v[12]+=sum(p!=None for p in pack)
                    for port in (0,1):
                        if not m&(1<<port):continue
                        s=(i+2*port-1)%4
                        choice=ids[port]
                        packet=pack[choice] if choice>=0 else None
                        v[2]+=1
                        v[8]+=choice<0
                        if packet and packet[:2]==(t,s):v[9]+=1
                        if t>=16 and t%4!=3 and packet:
                            reject=(arm!='B' and packet[0]!=t) or (arm in 'VF' and packet[1]!=s)
                            if reject:v[7]+=1
                            else:
                                use[port]=1
                                values[port]=packet[2]
                                v[4]+=1
                                v[5]+=packet[:2]!=(t,s)
                                v[6]+=packet[2]!=x[t][s]
                                continue
                        v[3]+=1
                        if e=='outage' and 24<=t<32:v[11]+=1
                        else:
                            values[port]=x[t][s]
                            masks[port]|=1<<t
                            ones[port]|=x[t][s]<<t
                    a,b=values
                    p=probability(g,a,b,tuple(l==c for l,r,c in past if l==r) if a==b and not g else ())
                    label=y[t][i]
                    hist.append((a,b,label))
                    f.append(loss(p,label))
                    system.append(f[t]+costs[t])
                    if t<16:continue
                    r=(g,m,a,b,p.numerator,p.denominator,label)
                    records.append(r)
                    paths[arm].update(str((r,ids,use)).encode())
                    if arm!='K':
                        v[13]+=r!=base[t-16]
                        v[14]+=r[4:6]!=base[t-16][4:6]
                    v[0]+=f[t];v[1]+=system[t]
                    if sum(system[-8:])<=8000000000000:
                        v[15]+=1
                        v[16]+=sum(f[-8:])>=2000000000000
                if arm=='K':base=records
                inside=[sum(system[t-8:t])<=8000000000000 for t in range(16,49)]
                for j,test in enumerate((inside[0],all(inside),records==base)):totals[arm][1][j]+=test
        for a in totals:hashes[a].update(paths[a].digest())
    for a in totals:
        if totals[a]+[hashes[a].hexdigest()]!=expected.pop(a):raise ValueError((e,a))
    if expected:raise ValueError('arms')
    print(e,hashes['V'].hexdigest())

obj=json.load(open(sys.argv[1]))
for e in ('stable','switch','rewire','delayed','loss','common','release','outage','corrupt'):
    verify(e,obj.pop(e))
if obj:raise ValueError('environment')
