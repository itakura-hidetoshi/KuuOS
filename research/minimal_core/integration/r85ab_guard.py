"""Finite research fixture. Public test key, never use for operational data."""
import hashlib,hmac,sys,json
from pathlib import Path
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aa_routes import simulate,Observer,read,number
KEY=b'\x0b'*20

def tag(body):return hmac.digest(KEY,body,'sha256')

class Guard:
    def __init__(self):
        self.rows=[]
        self.q=[-1]*6
    def pick(self,j):
        wins=[]
        for k in range(6):
            vals=[x[j]==p[k] for x,p in self.rows if x[j]!=None and p[k]!=None]
            if self.q[k]<0 and len(vals)>=4 and all(vals):wins.append(k)
        return wins[0] if len(wins)==1 else -1
    def clear(self,k):
        for x,p in self.rows:p[k]=None
    def add(self,x,p):
        self.rows.append((x,p))
        self.rows=self.rows[-16:]
    def migrate(self):
        new=Compact()
        new.q=self.q[:]
        for x,p in self.rows:new.add(x,p)
        self.rows.clear()
        self.q.clear()
        return new

class Compact:
    def __init__(self):
        self.valid=[0]*12
        self.bad=[0]*12
    def pick(self,j):
        wins=[i%6 for i in range(6*j,6*j+6) if self.q[i%6]<0 and
              self.valid[i].bit_count()>=4 and not self.bad[i]]
        return wins[0] if len(wins)==1 else -1
    def clear(self,k):
        for i in (k,k+6):self.valid[i]=self.bad[i]=0
    def add(self,x,p):
        for i in range(12):
            a,b=x[i//6],p[i%6]
            ok=a!=None and b!=None
            self.valid[i]=((self.valid[i]<<1)|ok)&65535
            self.bad[i]=((self.bad[i]<<1)|(ok and a!=b))&65535

def world(e,n):
    data=hashlib.shake_256(f'R85AB-v1-{n}'.encode()).digest(512)
    obs=[Observer('P') for _ in range(4)]
    result=[]
    for t in range(1,65):
        row=data[8*t-8:8*t]
        x=[v&1 for v in row[:4]]
        if e=='common':x=[x[0]]*4
        nodes=[]
        for i,o in enumerate(obs):
            r=read(o,t,lambda j:x[(i+2*j-1)%4])
            y=x[i-1]^int(row[4+i]%4==0)
            o.learn(t,*r[2:4],y)
            nodes.append(([(t,(i+2*j-1)%4,b) if b!=None else None for j,b in enumerate(r[2:4])],y,number(r[4:],y)))
        result.append((x,nodes))
    return result

def transport(e,n,i,rows,t):
    fault=25<=t<=32
    if fault and e in ('loss','outage'):return [None]*6
    packets=[p for j,r in enumerate(rows[t-1-int(fault and e=='delayed')][1]) if j!=i for p in r[0]]
    out=[]
    for k in range(6):
        p=packets[(k+n+2*int(e=='rewire' and t>=25))%6]
        if p:
            u,s,v=p
            v^=int(fault and e=='upstream')
            mac=tag(b'R85AB'+bytes((n,i,k,u,s,v)))
            p=(u,s,v^int(fault and e=='transport'),mac)
        out.append(p)
    return out

def trial(e):
    ans={a:[[[0]*16 for _ in range(6)],[0]*8] for a in 'KVHQDM'}
    chains={a:hashlib.sha256() for a in ans}
    for n in range(64):
        rows=world(e,n)
        tape={a:hashlib.sha256() for a in ans}
        for i in range(4):
            packets=[transport(e,n,i,rows,t) for t in range(1,65)]
            for arm in ans:
                o=Observer('P')
                guard=Guard()
                costs=[];records=[]
                affected=post=isolated=released=False
                for t,((x,nodes),pack) in enumerate(zip(rows,packets),1):
                    if t==17:o=Observer('P',o.terminate(17))
                    if t==33:
                        held=sum(v>=0 for v in guard.q)
                        if arm=='M':guard=guard.migrate()
                    v=ans[arm][0][(t-17)//8] if t>16 else [0]*16
                    g,m,_=o.plan(t)
                    ids=[guard.pick(j) if arm!='K' else -1 for j in range(2)]
                    required=[j for j in (0,1) if m&(1<<j)]
                    audit=t<=16 or t%4==0
                    slots=({ids[j] for j in required} if arm in 'DM' and not audit
                           and all(ids[j]>=0 for j in required) else set(range(6))) if arm!='K' else set()
                    v[2]+=len(slots)
                    valid={}
                    train=[None]*6
                    for k in slots:
                        if not pack[k]:continue
                        v[3]+=1
                        u,s,b,mac=pack[k]
                        if arm!='V' and not hmac.compare_digest(tag(b'R85AB'+bytes((n,i,k,u,s,b))),mac):
                            v[6]+=1
                            if arm in 'QDM':
                                if guard.q[k]<0:v[7]+=1
                                isolated=True
                                guard.q[k]=0
                                guard.clear(k)
                            continue
                        if u!=t:
                            v[10]+=1
                            continue
                        valid[k]=(s,b)
                        if guard.q[k]<0:train[k]=b
                    direct=[None,None];got=[None,None];used=[0,0]
                    for j in required:
                        s=(i+2*j-1)%4
                        k=ids[j]
                        if not audit and k in valid and valid[k][0]==s and guard.q[k]<0:
                            got[j]=valid[k][1]
                            used[j]=1
                            v[5]+=1
                            post|=t>=33
                            if x[s]!=got[j]:v[9]+=1;affected=True
                        else:
                            v[4]+=1
                            if e=='outage' and 25<=t<=32:v[11]+=1
                            else:got[j]=direct[j]=x[s]
                    for k,(s,b) in valid.items():
                        if guard.q[k]<0:continue
                        for j,z in enumerate(direct):
                            if z!=None and s==(i+2*j-1)%4:
                                guard.q[k]=guard.q[k]+1 if z==b else 0
                                if guard.q[k]==2:
                                    guard.q[k]=-1
                                    v[8]+=1
                                    released=True
                    guard.add(direct,train)
                    l,r=got
                    p=(1,2) if (g<=0 and l==None or g>=0 and r==None) else o.predict(g,l,r)
                    d=gcd(*p)
                    y=nodes[i][1]
                    o.learn(t,l,r,y)
                    loss=number(p,y)
                    total=loss+sum(node[2] for j,node in enumerate(nodes) if j!=i)
                    costs.append(total)
                    inside=sum(costs[-8:])<=8*10**12
                    if t==16:start=stay=inside
                    if t<=16:continue
                    stay=stay and inside
                    rec=(g,m,l,r,p[0]//d,p[1]//d,y)
                    records.append(rec)
                    v[0]+=loss;v[1]+=total
                    v[12]+=inside
                    v[13]+=sum(a>=0 for a in guard.q)
                    if arm!='K':
                        v[14]+=rec!=base[t-17]
                        v[15]+=rec[4:6]!=base[t-17][4:6]
                    tape[arm].update(str((rec,ids,sorted(slots),used,guard.q)).encode())
                if arm=='K':base=records
                if arm in 'HQDM' and e!='upstream' and records!=base:raise ValueError('integrity')
                for j,b in enumerate((start,stay,records==base,affected,isolated,released,post,held)):ans[arm][1][j]+=b
        for a in ans:chains[a].update(tape[a].digest())
    for a in ans:ans[a].append(chains[a].hexdigest())
    if ans['M']!=ans['D']:raise ValueError('migration')
    return ans

if __name__=='__main__':
    if tag(b'Hi There').hex()!='b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7':
        raise ValueError('RFC4231')
    ref=json.load(open(sys.argv[1]))['results']
    for e in ('stable','corrupt'):
        if simulate(e)!=ref[e]:raise ValueError('AA')
    print(json.dumps({e:trial(e) for e in ('stable','rewire','delayed','loss','outage','transport','upstream','common')},sort_keys=True))
