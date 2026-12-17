"""R85AF: subset ablation on shared observations."""
import sys,json,hashlib
from pathlib import Path
from fractions import Fraction
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ac_mutual import Port,Observer,number,injection
from r85ae_review import review

def experiment(e):
    digest=hashlib.sha256()
    result=dict(count=0,risk=[0]*4,pass_table=[0]*4,minimum=[0]*6,exact=[0]*5,
                edges=[[0]*8 for _ in range(2)],witness=[None,None])
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AF-v1-{seed}'.encode()).digest(512)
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
            result['count']+=len(paths)
            costs=[sum(row[2] for row in path) for path in paths]
            actual=[sum(row[3] for row in path) for path in paths]
            for j,v in enumerate([costs[0],costs[top],actual[0],actual[top]]):result['risk'][j]+=v
            passed=[all(sum(row[2] for row in path[:h])<250000000000*h for h in range(1,5)) for path in paths]
            result['pass_table'][2*passed[0]+passed[top]]+=1
            result['minimum'][min((j.bit_count() for j,p in enumerate(passed) if p),default=5)]+=1
            result['exact'][min(j.bit_count() for j,p in enumerate(paths) if p==paths[top])]+=1
            for j,k in enumerate(old):
                flag=corrupt[k]
                edge=result['edges'][flag]
                cut=top^(1<<j)
                delta=costs[top]-costs[cut]
                d=actual[top]-actual[cut]
                edge[1+(delta>0)-(delta<0)]+=1
                edge[4+(d>0)-(d<0)]+=1
                edge[6]+=delta*d<0
                effects=[c-costs[m^(1<<j)] for m,c in enumerate(costs) if m>>j&1]
                edge[7]+=min(effects)<0<max(effects)
                if (delta<0 if flag else delta>0) and result['witness'][flag] is None:
                    result['witness'][flag]=[seed,i,k,old,paths[top],paths[cut]]
    result['sha256']=digest.hexdigest()
    return result

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    replay={}
    for e in ('switch','longAB'):
        row=review(e)
        if prior[e]!=row:raise ValueError('AE')
        replay[e]=row[-1]
    results={e:experiment(e) for e in 'none A AB ABC persistent rotate switch longAB'.split()}
    print(json.dumps(dict(replay=replay,results=results),sort_keys=True))
