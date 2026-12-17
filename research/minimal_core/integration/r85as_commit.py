"""Synthetic addressable listeners. No real lease or activation right."""
import sys,json,hashlib,gc,resource,tracemalloc
from itertools import product
from functools import lru_cache
from pathlib import Path
from time import process_time_ns as clock
from fractions import Fraction
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ap_probe import layouts,roots,select,gate,tape,stats
from r85ai_prefix import execute,freeze
from r85aj_gate import envs,construct,rss
from r85ak_wake import streams

from r85aq_expiry import review,choose,shift,maps
arms='LCABF'

def request(w,events,a,apply):
    old=shift(w,-1)
    epoch=attempts=samples=0
    for t in range(1,9):
        awake=not (a=='B' and t%2==0 or a=='C' and t>2)
        if awake:
            attempts+=1
            stamp=0 if a=='F' else epoch
            old,cost=review(old,w,'B')
            samples+=sum(cost)
            chosen=choose(old)
            if a=='L':early=epoch
        if events&1:
            epoch+=1
            w=shift(w)
        events>>=1
        if awake:
            seen=early if a=='L' else 0 if a=='F' else epoch
            if stamp==seen:
                # Single simulated transition. No writer between guard and callback.
                result=apply(w,chosen)
                return [t,attempts,samples,int(old!=w),t-1,2*attempts],result
    return [0,attempts,samples,0,8,2*attempts],None

def trials():
    h=hashlib.sha256()
    rows={}
    grid={}
    first={}
    for w in maps:
        for bits in range(256):
            for a in arms:
                info,out=request(w,bits,a,lambda current,chosen:(current,chosen))
                t=info[0]
                if a in 'CAB' and info[3]:raise ValueError('stale')
                if a=='A' and bool(t)!=(bits!=255):raise ValueError('progress')
                h.update(bytes(info))
                row=rows.setdefault(a,[0]*14)
                row[t]+=1
                for j,v in enumerate(info[1:],9):row[j]+=v
                if bits not in (0,1,3,85,255):continue
                key=str(bits)+a
                agg=grid.setdefault(key,[0]*8)
                for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
                    truth=int(x==y==1)
                    if out is None:v,m=2,0
                    else:v,m=gate(2,out[1],tape(out[0],x,y,i,j))
                    h.update(bytes([v,m]))
                    for k,z in enumerate(stats(v,m,truth)+[int(not t)]):agg[k]+=z
                    if v!=2 and v!=truth:
                        if a in 'CAB':raise ValueError('gate')
                        first.setdefault(key+str(v),[w,out[0],x,y,i,j,truth,v,m])
    return [rows,grid,first,h.hexdigest()]

def run(a,w,n,x,y,veto=False,bits=3):
    def commit(current,chosen):
        return gate(n,chosen,tape(current,x,y,'-','X' if bits else '-'),veto)
    _,out=request(shift(w,-2) if bits else w,bits,a,commit)
    return out if out is not None else (2,0)

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AS-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    trace=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{f:{a:[0]*9 for a in arms} for f in layouts} for name in streams}
    reads=loss=0
    for index,snap in enumerate(batch_for(e)):
        batch.append(snap)
        n=len(snap[1])
        masks={}
        for arm in 'FDCI':
            m,kept,path=execute(snap,arm,True)
            masks[arm]=m
            trace.update(str((m,kept,path)).encode())
            if arm=='F':
                base=path
                for (rec,_),stim in zip(path,snap[3]):
                    reads+=len(rec[1])
                    loss+=round((Fraction(3,16)+(Fraction(*rec[4])-Fraction(1+2*stim[0],4))**2)*10**12)
            if path!=base:raise ValueError((e,arm,path,base))
        for name,seq in streams.items():
            y,x=map(int,seq[-2:])
            z=5 if y==1 else 1
            veto=name=='cpu'
            truth=int(not veto and max(x,y)<n)
            for f in layouts:
                w=roots(layouts[f])
                for a,row in rows[name][f].items():
                    v,m=run(a,w,n,x,y,veto)
                    active=masks['I' if v==1 else 'D']
                    k=active.bit_count()
                    counts=stats(v,m,truth)+[n-k,max(0,k-x)]
                    policy.update(bytes([v,m,active,*counts]))
                    for j,t in enumerate(counts):row[j]+=t
    return [trace.hexdigest(),policy.hexdigest(),reads,loss,rows]

def bench(batch):
    keys=['D']+[a+p for a in 'LCAB' for p in 'fw']
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            else:
                w=roots('XYZW' if k[1]=='f' else 'XXYZ')
                for s in batch:
                    v,_=run(k[0],w,len(s[1]),1,1,bits=0 if k[1]=='f' else 3)
                    execute(s,'I' if v==1 else 'D',False)
            delta=clock()-start
            if t>=0:data[k].append(delta)
    return data

def mem(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    w=roots('XXYZ')
    states=[construct(s,'I' if a!='D' and run(a,w,len(s[1]),1,1)[0]==1 else 'D') for s in batch]
    used=read()
    del states
    gc.collect()
    return before,used,read()

if __name__=='__main__':
    batch=[]
    if sys.argv[1]=='mem':
        for e in envs:batch.extend(batch_for(e))
        print(json.dumps(mem(batch,sys.argv[2],sys.argv[3]=='trace')))
    else:
        result={e:panel(e,batch) for e in envs}
        print(json.dumps(dict(results=result,trials=trials()),sort_keys=True),flush=True)
        Path(sys.argv[1]).write_text(json.dumps(bench(batch)))
