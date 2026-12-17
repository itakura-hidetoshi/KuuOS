"""Action-aware reduction on bounded P/Q trajectories."""
import sys,json,hashlib
from pathlib import Path
from fractions import Fraction
from math import gcd
from time import process_time_ns as now
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ag_joint import experiment,choose,Observer,Port,injection

def decide(window,old,arm):
    if arm=='F':return (1<<len(old))-1
    eq,picks=choose(window,old)
    if arm=='M':return picks[-1]
    def key(m):
        ds=[]
        for h in range(4):
            d=sum(v[0] for t,v in window.items() if v is not None and t>=29+h
                  and (t>=33 or (m>>old.index(t))&1))
            ds.append(max(-h-2,min(h+2,d)))
        return ds
    ref=key(len(eq)-1)
    return min((m.bit_count(),m) for m,ok in enumerate(eq) if ok and key(m)==ref)[1]

def tick(o,ports,t,stim,log):
    g,m,probe=o.plan(t)
    if 33<=t<=36:m=3
    left,right,bad,y=stim
    bits=[None,None]
    if log:reads=[]
    for j,port in enumerate(ports):
        if not m>>j&1:continue
        def read(k):
            v=(right if j else left)^((bad>>k)&1)
            if log:reads.append((j,k,v))
            return v
        v,_,ref,_,_=port.resolve('Q',t,read)
        if v!=ref:raise ValueError('vote')
        bits[j]=v
    l,r=bits
    p=(1,2) if (g<=0 and l is None) or (g>=0 and r is None) else o.predict(g,l,r)
    o.learn(t,l,r,y)
    if log:
        d=gcd(*p)
        return ((g,m,probe),reads,bits,o.window[t],(p[0]//d,p[1]//d),[p.snapshot() for p in ports])

def freeze(e,raw,i):
    o=Observer('P')
    ports=[Port(),Port()]
    tape=[]
    for t in range(1,49):
        if t==33:
            o=Observer('P',o.terminate(33))
            ports=[Port(),Port()]
        bad=injection(e,t)
        if e in ('longAB','switch') and 25<=t<=40:bad=3 if t<=32 or e=='longAB' else 1
        x=raw[8*t-8+(i-1)%4]&1
        stim=(x,raw[8*t-8+(i+1)%4]&1,bad,x^int(raw[8*t-4+i]%4==0))
        if t<=36:tick(o,ports,t,stim,False)
        else:tape.append(stim)
    old=sorted(k for k,v in o.window.items() if 29<=k<=32 and v is not None)
    return o.window,old,[p.snapshot() for p in ports],tape

def execute(snapshot,arm,log):
    window,old,states,tape=snapshot
    m=decide(window,old,arm)
    kept=[(k,window[k]) for j,k in enumerate(old) if m>>j&1]
    o=Observer('P',kept+[(k,v) for k,v in window.items() if k>=33])
    ports=[Port(s) for s in states]
    if log:path=[]
    for t,stim in enumerate(tape,37):
        r=tick(o,ports,t,stim,log)
        if log:path.append((r,sorted(o.window.items()) if t>=41 else None))
    if log:return m,kept,path

def test(e,batch):
    digest=hashlib.sha256()
    rows={a:[0]*13 for a in 'FMC'}
    witness=None
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AH-v1-{seed}'.encode()).digest(512)
        for i in range(4):
            snap=freeze(e,raw,i)
            batch.append(snap)
            for a in rows:
                m,kept,path=execute(snap,a,True)
                if a=='F':base=path
                digest.update(str((m,kept,path)).encode())
                v=rows[a]
                v[0]+=len(kept)
                v[1]+=len(json.dumps(kept,separators=(',',':')))
                v[2]+=path!=base
                v[3]+=path[4:]!=base[4:]
                v[4]+=any(b!=d for (_,b),(_,d) in zip(path[4:],base[4:]))
                for j in range(6):v[5+j]+=any(x[j]!=y[j] for (x,_),(y,_) in zip(path,base))
                for h,((x,_),(y,_)) in enumerate(zip(path,base)):
                    v[11]+=len(x[1])
                    p=Fraction(*x[4])
                    q=Fraction(1+2*snap[3][h][0],4)
                    v[12]+=round((Fraction(3,16)+(p-q)**2)*10**12)
                    if x!=y and a=='M' and witness is None:witness=[seed,i,37+h,snap[1],m,y,x]
    return [rows,witness,digest.hexdigest()]

def bench(batch):
    times={a:[] for a in 'FCS'}
    for n in range(-1,5):
        for a in ('FCS' if n%2==0 else 'CFS'):
            start=now()
            if a=='S':
                for w,old,_,_ in batch:decide(w,old,'C')
            else:
                for snap in batch:execute(snap,a,False)
            elapsed=now()-start
            if n>=0:times[a].append(elapsed)
    return times

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    replay={}
    for e in ('none','switch'):
        r=experiment(e)
        if json.dumps(r,sort_keys=True)!=json.dumps(prior[e],sort_keys=True):raise ValueError('AG')
        replay[e]=r['sha256']
    batch=[]
    results={e:test(e,batch) for e in 'none A AB ABC persistent rotate switch longAB'.split()}
    print(json.dumps(dict(results=results,replay=replay),sort_keys=True),flush=True)
    Path(sys.argv[2]).write_text(json.dumps(bench(batch)))
