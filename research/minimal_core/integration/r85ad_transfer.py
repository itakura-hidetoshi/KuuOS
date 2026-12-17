"""Restart the local instance, independently gate evidence and diagnostics."""
import sys,json,hashlib
from pathlib import Path
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ac_mutual import Port,Observer,number,injection,simulate

def renew(old,ports,quality,a):
    saved=old.terminate(33)
    try:old.plan(33)
    except ValueError as err:
        if str(err)!='terminal':raise
    else:raise ValueError('still active')
    level={'F':0,'S':1,'U':2,'N':3}[a[0]]
    chosen=[(t,x) for t,x in saved if quality[t]>=level]
    fresh=[Port(p.snapshot()) if a[1]=='K' else Port() for p in ports]
    return Observer('P',chosen),fresh,[t for t,x in saved],[t for t,x in chosen]

def run(e,a):
    totals=[0]*8
    blocks=[[0]*8 for _ in range(4)]
    losses=[]
    digest=hashlib.sha256()
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AD-v1-{seed}'.encode()).digest(512)
        total=0
        for i in range(4):
            obs=Observer('P')
            ports=[Port(),Port()]
            wrong=[False]*2
            quality,corrupt={},{}
            for t in range(1,65):
                if t==33:
                    q=sum(p.block>=0 for p in ports)
                    f=sum(wrong)
                    obs,ports,old,kept=renew(obs,ports,quality,a)
                    if a[1]=='R':wrong=[False]*2
                    row=[len(old),sum(corrupt[k] for k in old),len(kept),sum(corrupt[k] for k in kept),
                         q,f,sum(p.block>=0 for p in ports),sum(wrong)]
                    totals=[x+y for x,y in zip(totals,row)]
                    digest.update(str(kept).encode())
                b=blocks[(t-33)//8] if t>32 else [0]*8
                bad=injection(e,t)
                if e in ('switch','longAB') and 25<=t<=40:
                    bad=3 if t<=32 or e=='longAB' else 1
                g,m,_=obs.plan(t)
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
                pred=(1,2) if (g<=0 and l is None) or (g>=0 and r is None) else obs.predict(g,l,r)
                y=(raw[8*(t-1)+(i-1)%4]&1)^int(raw[8*(t-1)+4+i]%4==0)
                obs.learn(t,l,r,y)
                if 25<=t<=32 and None not in bits:
                    quality[t]=min(len(row)-1 if len(set(v for k,v in row))==1 else 0 for row in reports)
                    corrupt[t]=int(err>0)
                cost=number(pred,y)
                b[0]+=cost
                if 33<=t<=40:total+=cost
                d=gcd(*pred)
                digest.update(str((g,m,reports,bits,pred[0]//d,pred[1]//d,y,[p.snapshot() for p in ports])).encode())
        losses.append(total)
    return [totals,blocks,digest.hexdigest(),losses]

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    replay={}
    for e in ('AB','ABC'):
        q=simulate(e)['Q']
        if q!=prior[e]['Q']:raise ValueError('parent replay')
        replay[e]=q[2]
    results={}
    for e in 'none A AB ABC persistent rotate switch longAB'.split():
        arms=results[e]={}
        for a in 'FK FR SK SR UK UR NK NR'.split():
            row=run(e,a)
            if a=='FK':base=row[-1]
            diff=[(x>y)-(x<y) for x,y in zip(row.pop(),base)]
            arms[a]=row+[[diff.count(k) for k in [-1,0,1]]]
    print(json.dumps(dict(replay=replay,results=results),sort_keys=True))
