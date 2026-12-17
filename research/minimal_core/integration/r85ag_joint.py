"""R85AG: subset ablation on shared observations."""
import sys,json,hashlib
from pathlib import Path
from fractions import Fraction
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ac_mutual import Port,Observer,number,injection
from r85af_ablate import experiment as replay_af
from functools import cache
from itertools import combinations

@cache
def tie(a,b):
    weights=[k**a*(4-k)**b for k in (1,2,3)]
    return Fraction(sum(k*w for k,w in enumerate(weights,1)),4*sum(weights))

@cache
def signature(h,d,a,b):
    # Opposite bits distinguish gate signs. At zero, equality needs the posterior.
    if abs(d)>h:return (1 if d>0 else -1,)
    left=h-abs(d)
    return (0,d,tuple(tie(a+i,b+j) for i in range(left+1) for j in range(left-i+1)))

def choose(window,old):
    top=(1<<len(old))-1
    keys=[]
    for m in range(top+1):
        chosen={k for j,k in enumerate(old) if m>>j&1}
        key=[]
        for h in range(4):
            values=[v for k,v in window.items() if k>=29+h and (k>=33 or k in chosen) and v is not None]
            key.append(signature(h,sum(x for x,y in values),values.count((0,1)),values.count((0,-1))))
        keys.append(key)
    eq=[v==keys[top] for v in keys]
    batch=greedy=top
    for j in range(len(old)):
        if eq[top^(1<<j)]:batch^=1<<j
        if eq[greedy^(1<<j)]:greedy^=1<<j
    best=min((m.bit_count(),m) for m,x in enumerate(eq) if x)[1]
    return eq,[top,batch,greedy,best]

def experiment(e):
    digest=hashlib.sha256()
    result=dict(pairs=[0]*4,examples=[None]*4,arms=[[0]*8 for _ in range(4)],subsets=0,hindsight=0)
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AG-v1-{seed}'.encode()).digest(512)
        for i in range(4):
            obs=Observer('P')
            ports=[Port(),Port()]
            wrong=[False]*2
            corrupt={}
            for t in range(1,41):
                if t==33:
                    saved=obs.terminate(33)
                    obs=Observer('P',saved)
                    ports=[Port(),Port()]
                    wrong=[False]*2
                if t==37:
                    old=sorted(k for k,v in obs.window.items() if 29<=k<=32 and v is not None)
                    top=(1<<len(old))-1
                    eq,picks=choose(obs.window,old)
                    models=[]
                    paths=[]
                    for mask in range(top+1):
                        kept=[(k,obs.window[k]) for j,k in enumerate(old) if mask>>j&1]
                        models.append(Observer('P',kept+[(k,v) for k,v in obs.window.items() if k>=33]))
                        paths.append([])
                b=[0]*8
                bad=injection(e,t)
                if e in ('switch','longAB') and 25<=t<=40:
                    bad=3 if t<=32 or e=='longAB' else 1
                m=obs.plan(t)[1] if t<=32 else 3
                bits=[None,None]
                reports=[[],[]]
                err=0
                for j,port in enumerate(ports):
                    if not m&(1<<j):continue
                    bit=raw[8*(t-1)+(i+2*j-1)%4]&1
                    def read(k):
                        value=bit^((bad>>k)&1)
                        reports[j].append((k,value))
                        b[1]+=1
                        return value
                    v,_,ref,admit,release=port.resolve('Q',t,read)
                    if v!=ref:v=None
                    if admit>=0:
                        wrong[j]=not bool(bad&(1<<admit))
                        b[4]+=1
                        b[5]+=wrong[j]
                    if release:
                        b[7]+=1
                        wrong[j]=False
                    bits[j]=v
                    b[2]+=v is None
                    err+=v is not None and v!=bit
                b[3]+=err
                b[6]+=sum(p.block>=0 for p in ports)
                l,r=bits
                if t<=36:
                    y=(raw[8*(t-1)+(i-1)%4]&1)^int(raw[8*(t-1)+4+i]%4==0)
                    obs.learn(t,l,r,y)
                    if 29<=t<=32:corrupt[t]=int(err>0)
                    continue
                probs=[]
                for model in models:
                    g=model.plan(t)[0]
                    p=(1,2) if (g<=0 and l is None) or (g>=0 and r is None) else model.predict(g,l,r)
                    d=gcd(*p)
                    probs.append((p[0]//d,p[1]//d))
                x=raw[8*(t-1)+(i-1)%4]&1
                y=x^int(raw[8*(t-1)+4+i]%4==0)
                for model,p,path in zip(models,probs,paths):
                    model.learn(t,l,r,y)
                    a,b=p
                    risk=round(Fraction(3*b*b+(4*a-(1+2*x)*b)**2,16*b*b)*10**12)
                    path.append((*p,risk,number(p,y)))
                digest.update(str((bits,y,x)).encode())
            digest.update(str((old,[corrupt[k] for k in old],paths)).encode())
            digest.update(str((eq,picks)).encode())
            result['subsets']+=len(paths)
            result['hindsight']+=min(j.bit_count() for j,p in enumerate(paths) if p==paths[top])
            costs=[sum(row[2] for row in path) for path in paths]
            passed=[all(sum(row[2] for row in path[:h])<250000000000*h for h in range(1,5)) for path in paths]
            for j,k in combinations(range(len(old)),2):
                result['pairs'][0]+=1
                pattern=[int(passed[m]) for m in (top,top^(1<<j),top^(1<<k),top^(1<<j)^(1<<k))]
                for idx,pattern0 in enumerate(([1,1,1,0],[1,0,0,0],[0,0,0,1])):
                    if pattern==pattern0:
                        result['pairs'][idx+1]+=1
                        if result['examples'][idx] is None:result['examples'][idx]=[seed,i,old,old[j],old[k]]
            for u,m in enumerate(picks):
                row=[m.bit_count(),sum(t-28 for j,t in enumerate(old) if m>>j&1),
                     not eq[m],paths[m]!=paths[top],passed[m]!=passed[top],passed[m],costs[m],m!=top]
                result['arms'][u]=[a+b for a,b in zip(result['arms'][u],row)]
                if u==1 and not eq[m] and result['examples'][3] is None:
                    result['examples'][3]=[seed,i,old,m,eq,paths[top],paths[m]]
                if u!=1 and any(row[2:5]):raise ValueError('equivalence')
    result['sha256']=digest.hexdigest()
    return result

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    replay={}
    for e in ('none','switch'):
        row=replay_af(e)
        if json.dumps(prior[e],sort_keys=True)!=json.dumps(row,sort_keys=True):raise ValueError('AF')
        replay[e]=row['sha256']
    results={e:experiment(e) for e in 'none A AB ABC persistent rotate switch longAB'.split()}
    print(json.dumps(dict(replay=replay,results=results),sort_keys=True))
