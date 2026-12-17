"""Finite synthetic observation layer after transport verification."""
import hashlib,sys,json,itertools
from pathlib import Path
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ab_guard import trial,Observer,number

def vote(reports):
    for v in (0,1):
        if reports.count(v)>=2:return v
    return None

def check(reports):
    a,b,c=reports
    if a is not None and (a==b or a==c):return a
    return b if b is not None and b==c else None

def exhaustive():
    rows=[]
    for y in (0,1):
        for r in itertools.product((0,1),repeat=3):
            v=vote(r)
            if v!=check(r) or (r.count(y)>=2 and v!=y):raise ValueError('vote')
            rows.append([y,*r,v,r.count(1-y)])
    return rows

def injection(e,t):
    if e=='persistent' and t>=25:return 1
    if not 25<=t<=32:return 0
    if e=='rotate':return 1<<((t-25)%3)
    return dict(A=1,B=2,C=4,AB=3,ABC=7,missing=1).get(e,0)

class Port:
    def __init__(self,state=(-1,-1,0)):
        self.block,self.last,self.clean=state
    def snapshot(self):return self.block,self.last,self.clean
    def resolve(self,arm,t,read):
        data=[None]*3
        if arm=='P':return read(0),False,False,-1,False
        if arm=='H':
            a,b=read(0),read(1)
            return a if a==b else None,False,False,-1,False
        strict=arm in 'QM'
        audit=strict and not t%4
        blocked=self.block
        if blocked>=0:
            for j in range(3):
                if j!=blocked or audit:data[j]=read(j)
        else:
            data[0],data[1]=read(0),read(1)
            if audit or arm=='V' or data[0]!=data[1]:data[2]=read(2)
        subset=data[:]
        if blocked>=0:subset[blocked]=None
        v=vote(subset)
        full=None not in data
        admit=-1
        release=False
        if strict:
            if blocked>=0 and audit:
                self.clean=self.clean+1 if full and len(set(data))==1 else 0
                if self.clean==2:
                    release=True
                    self.block=-1
                    self.clean=0
            elif blocked<0:
                idx=data.index(1-v) if full and len(set(data))==2 else -1
                if idx>=0 and idx==self.last:
                    self.block=admit=idx
                    idx=-1
                self.last=idx
        return v,strict,check(subset),admit,release

def simulate(e):
    ans={a:[[[0]*15 for _ in range(6)],[0]*5] for a in 'KPHVDQM'}
    chains={a:hashlib.sha256() for a in ans}
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AC-v1-{seed}'.encode()).digest(512)
        for arm in ans:
            agents=[Observer('P') for _ in range(4)]
            ports=[[Port(),Port()] for _ in agents]
            tape=hashlib.sha256()
            site=[[] for _ in agents]
            costs=[]
            for t in range(1,65):
                if t==33:
                    count=sum(p.block>=0 for pair in ports for p in pair)
                    ans[arm][1][3]+=count
                    if arm=='M':
                        agents=[Observer('P',o.terminate(t)) for o in agents]
                        ports=[[Port(p.snapshot()) for p in pair] for pair in ports]
                row=raw[8*t-8:8*t]
                x=[b%2 for b in row[:4]]
                bad=injection(e,t)
                meter=ans[arm][0][(t-17)//8] if t>16 else [0]*15
                step=0
                for i,o in enumerate(agents):
                    g,m,_=o.plan(t)
                    bits=[None,None]
                    reads=[]
                    for j,port in enumerate(ports[i]):
                        if not m&(1<<j):continue
                        truth=x[(i+2*j-1)%4]
                        def fetch(k):
                            meter[1]+=1
                            reads.append((j,k))
                            if k==2:
                                meter[2]+=1
                                if e=='missing' and 25<=t<=32:return None
                            return truth^((bad>>k)&1)
                        meter[3]+=1
                        v=truth
                        if arm!='K':
                            v,strict,ref,admit,released=port.resolve(arm,t,fetch)
                            if e=='voter' and 25<=t<=32 and arm in 'VDQM' and v!=None:v=1-v
                            if strict and ref!=v:
                                meter[9]+=1
                                v=None
                            if admit>=0:
                                meter[6]+=1
                                meter[7]+=not bool(bad&(1<<admit))
                            meter[8]+=released
                        bits[j]=v
                        meter[4]+=v is None
                        meter[5]+=v!=None and v!=truth
                    l,r=bits
                    fallback=(g<=0 and l is None) or (g>=0 and r is None)
                    p=(1,2) if fallback else o.predict(g,l,r)
                    y=x[i-1]^int(row[i+4]%4==0)
                    o.learn(t,l,r,y)
                    loss=number(p,y)
                    step+=loss
                    if t<=16:continue
                    d=gcd(*p)
                    rec=(g,m,l,r,p[0]//d,p[1]//d,y)
                    site[i].append(rec)
                    tape.update(str((rec,reads,[q.snapshot() for q in ports[i]])).encode())
                    meter[0]+=loss
                    meter[10]+=fallback
                    meter[11]+=sum(q.block>=0 for q in ports[i])
                    if arm!='K':
                        meter[12]+=rec!=base[i][t-17]
                        meter[13]+=rec[4:6]!=base[i][t-17][4:6]
                costs.append(step)
                ok=sum(costs[-8:])<=8*10**12
                if t==16:start=stay=ok
                if t>16:
                    stay=stay and ok
                    meter[14]+=ok
            if arm=='K':base=site
            z=ans[arm][1]
            z[0]+=start;z[1]+=stay;z[2]+=sum(s==b for s,b in zip(site,base))
            z[4]+=sum(p.block>=0 for pair in ports for p in pair)
            chains[arm].update(tape.digest())
    for a in ans:ans[a].append(chains[a].hexdigest())
    if ans['M']!=ans['Q']:raise ValueError('handoff')
    return ans

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    for e in ('transport','upstream'):
        if trial(e)!=prior[e]:raise ValueError('parent')
    print(json.dumps(dict(table=exhaustive(),results={e:simulate(e) for e in
        ('none','A','B','C','AB','ABC','missing','voter','persistent','rotate')}),sort_keys=True))
