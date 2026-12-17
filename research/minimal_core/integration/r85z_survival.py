"""Paired removal of one receiving observer. No removal of the signal source."""
import sys,json,hashlib
from pathlib import Path
from math import gcd
from collections import deque
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85y_review import Monitor,like,evaluate
from r85x_sleep import Observer,number

def read(o,t,fetch):
    g,m,_=o.plan(t)
    l,r=[fetch(j) if m&(1<<j) else None for j in range(2)]
    p=(1,2) if (g<=0 and l is None) or (g>=0 and r is None) else o.predict(g,l,r)
    d=gcd(*p)
    return g,m,l,r,p[0]//d,p[1]//d

def baseline(e,seed):
    raw=hashlib.shake_256(f'R85Z-v1-{seed}'.encode()).digest(384)
    agents=[Observer('P') for _ in range(4)]
    monitors=[Monitor() for _ in agents]
    alarms=[0]*4
    logs=[[] for _ in agents]
    signals=[]
    for t in range(1,49):
        row=raw[t*8-8:t*8]
        bits=[v%2 for v in row[:4]]
        if e=='common' or e=='release' and 17<=t<=24:bits=[bits[0]]*4
        signals.append(bits)
        decisions=[read(o,t,lambda j:bits[(i+2*j-1)%4]) for i,o in enumerate(agents)]
        for i,o in enumerate(agents):
            right=(e=='opposite' and i>=2) or t>=25 and (e in ('switch','release') or
                   e=='pulse' and t<=32 or e=='split' and i%2==0)
            y=bits[(i+1 if right else i-1)%4]^int(row[4+i]%4==0)
            record=decisions[i]
            l,r=record[2:4]
            o.learn(t,l,r,y)
            if t<=24 and not alarms[i] and monitors[i].advance(t,like(l,y),like(r,y)):alarms[i]=t
            logs[i].append((record,y,number(record[4:],y)))
        if t==24:saved=[tuple((s,x) for s,x in o.window.items() if s>=17 and x is not None) for o in agents]
    return signals,logs,saved,alarms

def result():
    return dict(v=[0]*18,exit=[0]*24,delay=[0]*25)

def run(e):
    out={a:[result(),result()] for a in 'KCBSUNW'}
    dig={a:hashlib.sha256() for a in out}
    for seed in range(256):
        bits,logs,saved,alarms=baseline(e,seed)
        traces={a:hashlib.sha256() for a in out}
        for i in range(4):
            donor=(i+2)%4
            system=[sum(log[t][2] for log in logs) for t in range(48)]
            for arm in out:
                rec=out[arm][int(bool(alarms[i]))]
                v=rec['v']
                v[0]+=1
                q=deque(system[16:24],maxlen=8)
                focal=deque([r[2] for r in logs[i][16:24]],maxlen=8)
                eligible=sum(q)<=8*10**12
                v[9]+=eligible
                exit_at=back=consecutive=0
                actor=Observer('P',() if arm=='N' else saved[i]) if arm in 'SUNW' else None
                tr=traces[arm]
                tr.update(bytes([alarms[i]]))
                for t in range(25,49):
                    k,y,base=logs[i][t-1]
                    candidate=logs[donor][t-1][0]
                    if arm=='K':
                        r=k
                        v[3]+=k[1].bit_count()
                    elif arm=='C':r=(0,0,None,None,1,2)
                    elif arm=='B':
                        r=(0,0,None,None,*candidate[4:])
                        v[7]+=1
                    else:
                        def fetch(j):
                            slot=j if arm=='W' else 1-j
                            x=candidate[2+slot]
                            if x is not None:
                                v[4]+=1
                                return x
                            if arm=='S':
                                v[5]+=1
                                return None
                            v[3]+=1
                            return bits[t-1][(donor+2*slot-1)%4]
                        r=read(actor,t,fetch)
                        actor.learn(t,r[2],r[3],y)
                        if arm=='U' and r!=k:raise ValueError('replacement')
                    v[6]+=r[1].bit_count()
                    v[8]+=sum(log[t-1][0][1].bit_count() for j,log in enumerate(logs) if i!=j)
                    loss=number(r[4:],y)
                    total=system[t-1]-base+loss
                    v[1]+=loss
                    v[2]+=total
                    tr.update(str((*r,y)).encode())
                    q.append(total)
                    focal.append(loss)
                    inside=sum(q)<=8*10**12
                    good=sum(focal)<2*10**12
                    v[14]+=inside
                    v[15]+=good
                    v[16]+=inside and not good
                    v[17]+=r[4:]!=k[4:]
                    if eligible and not back:
                        if not inside and not exit_at:
                            exit_at=t
                            rec['exit'][t-25]+=1
                        if exit_at:
                            consecutive=consecutive+1 if inside else 0
                            if consecutive==2:
                                back=t
                                rec['delay'][t-exit_at]+=1
                if arm=='K':reference=exit_at
                if eligible:
                    v[10]+=not exit_at
                    v[11]+=bool(back)
                    v[12]+=bool(exit_at and not reference)
                    v[13]+=bool(reference and not exit_at)
        for a in out:dig[a].update(traces[a].digest())
    for a in out:out[a].append(dig[a].hexdigest())
    if out['U'][2]!=out['K'][2]:raise ValueError('paths')
    return out

if __name__=='__main__':
    parent=json.load(open(sys.argv[1]))['results']
    for env in ('stable','switch'):
        check=evaluate(env)
        check.pop('info')
        if any(parent[env][k]!=v for k,v in check.items()):raise ValueError('parent')
    print(json.dumps({e:run(e) for e in ('stable','switch','pulse','split','common','release','opposite')},sort_keys=True))
