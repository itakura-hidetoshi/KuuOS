"""R85AE: evidence reactivation on shared observations."""
import sys,json,hashlib
from pathlib import Path
from time import process_time_ns as now
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ac_mutual import Port,Observer,number,injection
from r85ad_transfer import run

cpu=[0,0,0]

def review(e):
    digest=hashlib.sha256()
    groups={k:[0]*8 for k in ('reuse','fade','hold')}
    scores=[0]*3
    paired=[0]*3
    meter=[0]*5
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AE-v1-{seed}'.encode()).digest(512)
        gap=0
        for i in range(4):
            obs=Observer('P')
            ports=[Port(),Port()]
            wrong=[False]*2
            corrupt={}
            delta=[0,0]
            complete=True
            future=[0,0]
            for t in range(1,41):
                if t==33:
                    saved=obs.terminate(33)
                    start=now()
                    buf=json.dumps(saved,separators=(',',':')).encode()
                    cpu[0]+=now()-start
                    start=now()
                    full=Observer('P',json.loads(buf))
                    cpu[1]+=now()-start
                    if tuple((k,tuple(v)) for k,v in full.window.items())!=saved:raise ValueError('restore')
                    digest.update(buf)
                    meter[0]+=len(buf)
                    meter[1]=max(meter[1],len(buf))
                    meter[2]+=len(saved)
                    ports=[Port(),Port()]
                    wrong=[False]*2
                    fresh=Observer('P')
                if t==37:
                    live=[k for k in full.window if k>=29 and k<=32]
                    state='hold'
                    if complete and live:
                        if max(delta)<0:state='reuse'
                        elif min(delta)>0:state='fade'
                    z=groups[state]
                    z[0]+=1
                    z[1]+=len(live)
                    z[2]+=sum(corrupt[k] for k in live)
                    digest.update(state.encode())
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
                if t<=32:
                    y=(raw[8*(t-1)+(i-1)%4]&1)^int(raw[8*(t-1)+4+i]%4==0)
                    obs.learn(t,l,r,y)
                    if t>=25:corrupt[t]=int(err>0)
                    continue
                meter[3+int(t>36)]+=b[1]
                if t<=36:
                    complete=complete and None not in bits
                    start=now()
                preds=[]
                for model in (fresh,full):
                    g=model.plan(t)[0]
                    p=(1,2) if (g<=0 and l is None) or (g>=0 and r is None) else model.predict(g,l,r)
                    d=gcd(*p)
                    preds.append((p[0]//d,p[1]//d))
                y=(raw[8*(t-1)+(i-1)%4]&1)^int(raw[8*(t-1)+4+i]%4==0)
                n,f=[number(p,y) for p in preds]
                fresh.learn(t,l,r,y)
                full.learn(t,l,r,y)
                if t<=36:
                    delta[(t-33)//2]+=f-n
                    cpu[2]+=now()-start
                else:
                    rloss=f if state=='reuse' else n
                    gap+=rloss-n
                    for j,value in enumerate((n,f,rloss)):scores[j]+=value
                    future[0]+=n
                    future[1]+=f
                digest.update(str((reports,bits,preds,y)).encode())
            n,f=future
            z[3+int(f>=n)+int(f>n)]+=1
            z[6]+=n
            z[7]+=f
        paired[int(gap>=0)+int(gap>0)]+=1
    return [groups,scores,paired,meter,digest.hexdigest()]

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']['switch']
    replay={}
    for a in ('FK','SR'):
        d=run('switch',a)[2]
        if d!=prior[a][2]:raise ValueError('R85AD')
        replay[a]=d
    results={e:review(e) for e in 'none A AB ABC persistent rotate switch longAB'.split()}
    Path(sys.argv[2]).write_text(json.dumps(cpu))
    print(json.dumps(dict(results=results,replay=replay),sort_keys=True))
