"""Online masked channel discovery. The matcher receives no source tags."""
import hashlib,sys,json
from pathlib import Path
from collections import deque
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85z_survival import run as parent_run,Observer,read,number

class Matcher:
    def __init__(self):
        self.q=deque(maxlen=16)
        self.n=[0]*6
        self.bad=[0]*6
    def choose(self):
        ids=[i for i in range(6) if self.n[i]>=4 and not self.bad[i]]
        return ids[0] if len(ids)==1 else -1
    def update(self,truth,values):
        if len(self.q)==16:
            for j,b in self.q[0]:
                self.n[j]-=1
                self.bad[j]-=b
        items=[]
        if truth is not None:
            for j,x in enumerate(values):
                if x is None:continue
                wrong=int(x!=truth)
                self.n[j]+=1
                self.bad[j]+=wrong
                items.append((j,wrong))
        self.q.append(items)

def world(e,seed):
    raw=hashlib.shake_256(f'R85AA-v1-{seed}'.encode()).digest(384)
    obs=[Observer('P') for _ in range(4)]
    rows=[]
    for t in range(1,49):
        row=raw[8*t-8:8*t]
        x=[b&1 for b in row[:4]]
        if e=='common' or e=='release' and t<=24:x=[x[0]]*4
        nodes=[]
        for i,o in enumerate(obs):
            r=read(o,t,lambda j:x[(i+2*j-1)%4])
            y=x[(i+1 if e=='switch' and t>=25 else i-1)%4]^int(row[4+i]%4==0)
            o.learn(t,*r[2:4],y)
            packets=[(t,(i+2*j-1)%4,v) if v!=None else None for j,v in enumerate(r[2:4])]
            nodes.append((packets,y,number(r[4:],y)))
        rows.append((x,nodes))
    return rows

def channel(rows,e,seed,i,t):
    fault=25<=t<=32
    packets=[p for j,n in enumerate(rows[t-1-int(e=='delayed' and fault)][1]) if j!=i for p in n[0]]
    if fault and e in ('outage','loss'):return [None]*6
    if fault and e=='corrupt':packets=[(u,s,1-v) if p else None for p in packets for u,s,v in [p or (0,0,0)]]
    k=(seed+2*int(e=='rewire' and t>=25))%6
    return packets[k:]+packets[:k]

def simulate(e):
    out={a:[[[0]*17 for _ in range(4)],[0,0,0]] for a in 'KBTVF'}
    dig={a:hashlib.sha256() for a in out}
    for seed in range(128):
        rows=world(e,seed)
        tape={a:hashlib.sha256() for a in out}
        for i in range(4):
            channels=[channel(rows,e,seed,i,t) for t in range(1,49)]
            for arm in out:
                match=[Matcher(),Matcher()]
                o=Observer('P')
                syswin=deque(maxlen=8)
                locwin=deque(maxlen=8)
                prev=[-1,-1]
                history=[]
                for t,((x,nodes),pk) in enumerate(zip(rows,channels),1):
                    if t==17:
                        o=Observer('P',o.terminate(17))
                        frozen=[m.choose() for m in match]
                    v=out[arm][0][max(0,(t-17)//8)] if t>16 else [0]*17
                    fail=e=='outage' and 25<=t<=32
                    g,m,_=o.plan(t)
                    stream=[a.choose() for a in match] if arm!='F' or t<=16 else frozen
                    if arm=='K':stream=[-1,-1]
                    audit=t<=16 or not t%4
                    fresh=[p[2] if p and p[0]==t else None for p in pk]
                    if arm!='K':v[12]+=sum(p!=None for p in pk)
                    got=[None,None]
                    used=[0,0]
                    for j,b in enumerate(stream):
                        direct=None
                        v[10]+=int(t>17 and b!=prev[j])
                        if m&(1<<j):
                            s=(i+2*j-1)%4
                            v[2]+=1
                            p=pk[b] if b>=0 else None
                            v[8]+=int(b<0)
                            v[9]+=int(p!=None and p[:2]==(t,s))
                            if not audit and p and (arm=='B' or p[0]==t and (arm=='T' or p[1]==s)):
                                got[j]=p[2]
                                used[j]=1
                                v[4]+=1
                                v[5]+=int(p[:2]!=(t,s))
                                v[6]+=int(p[2]!=x[s])
                            else:
                                v[7]+=int(not audit and p!=None)
                                v[3]+=1
                                if fail:v[11]+=1
                                else:direct=got[j]=x[s]
                        if arm!='K':match[j].update(direct,fresh)
                    prev=stream
                    l,r=got
                    p=(1,2) if g<=0 and l==None or g>=0 and r==None else o.predict(g,l,r)
                    d=gcd(*p)
                    y=nodes[i][1]
                    o.learn(t,l,r,y)
                    loss=number(p,y)
                    total=loss+sum(node[2] for j,node in enumerate(nodes) if j!=i)
                    syswin.append(total)
                    locwin.append(loss)
                    inside=sum(syswin)<=8*10**12
                    if t==16:eligible=stay=inside
                    if t<=16:continue
                    stay=stay and inside
                    rec=(g,m,l,r,p[0]//d,p[1]//d,y)
                    if arm!='K':
                        v[13]+=int(rec!=baseline[t-17])
                        v[14]+=int(rec[4:6]!=baseline[t-17][4:6])
                    history.append(rec)
                    tape[arm].update(str((rec,stream,used)).encode())
                    v[0]+=loss
                    v[1]+=total
                    v[15]+=inside
                    v[16]+=inside and sum(locwin)>=2*10**12
                if arm=='K':baseline=history
                if arm in 'VF' and e!='corrupt' and history!=baseline:raise ValueError('service')
                for j,k in enumerate((eligible,stay,history==baseline)):out[arm][1][j]+=k
        for a in out:dig[a].update(tape[a].digest())
    for a in out:out[a].append(dig[a].hexdigest())
    return out

if __name__=='__main__':
    parent=json.load(open(sys.argv[1]))['results']
    for e in ('stable','switch'):
        if parent_run(e)!=parent[e]:raise ValueError('R85Z')
    print(json.dumps({e:simulate(e) for e in ('stable','switch','rewire','delayed','loss','common','release','outage','corrupt')},sort_keys=True))
