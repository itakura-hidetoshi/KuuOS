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
arms='OPNILSG'

def request(w,events,a,apply):
    old=shift(w,-1)
    epoch=attempts=samples=listens=positive=extra=mask=0
    weights=[1,1,1]
    previous=0
    hint=False
    def report(t):
        return [t,attempts,samples,int(t!=0 and old!=w),t-1 if t else 8,
                2*attempts,listens,positive,extra,mask]
    for t in range(1,9):
        due=t in ((1,3,5,7) if a=='O' else (1,4,7,8))
        awake=due or hint
        hint=False
        if awake:
            attempts+=1
            mask|=1<<(t-1)
            extra+=int(not due)
            stamp=epoch
            old,cost=review(old,w,'B')
            samples+=sum(cost)
            chosen=choose(old)
        change=events&1
        events>>=1
        if change:
            epoch+=1
            w=shift(w)
        if awake:
            if stamp==epoch:
                return report(t),apply(w,chosen)
            if attempts==4:break
        elif a not in 'OP' and (a not in 'SG' or t in (2,5)):
            listens+=1
            signal=previous if a=='L' else change
            positive+=signal
            if a=='G':
                # Previous scheduled attempt failed. Use only this pair.
                weights=[v*(h if signal else 4-h) for h,v in enumerate(weights,1)]
                risk=sum(v*(h if signal else 4-h) for h,v in enumerate(weights,1))
                hint=risk<2*sum(weights)
            else:
                hint=1-signal if a=='I' else signal
        previous=change
    return report(0),None

def evaluate(paths):
    laws={}
    for k in (1,2,3):
        costs={a:[0]*5 for a in arms}
        scores=[[0,0] for _ in range(3)]
        paired={r+a:[0,0] for r in 'POL' for a in 'NISG'}
        total=pending=0
        for bits,rows in paths.items():
            x=[(bits>>i)&1 for i in range(8)]
            weight=1
            for left,right in zip(x,x[1:]):
                weight*=k if left==right else 4-k
            total+=weight
            if x[0]:
                pending+=weight
                for h in (1,2,3):
                    fresh=4*(h if x[1] else 4-h)
                    prior=h*h+(4-h)**2
                    for j,pred in enumerate((prior,fresh)):
                        scores[h-1][j]+=weight*(pred-16*x[2])**2
            for a,v in rows.items():
                for j,n in enumerate((int(not v[0]),v[1],v[4],v[2],v[6])):
                    costs[a][j]+=weight*n
            for key,z in paired.items():
                r,a=key
                if bool(rows[r][0])!=bool(rows[a][0]):z[int(not rows[a][0])]+=weight
        if (total,pending)!=(32768,16384):raise ValueError('mass')
        laws[str(k)]=[scores,costs,paired]
    return laws

def trials():
    h=hashlib.sha256()
    rows={}
    grid={}
    first={}
    pairs={}
    paths={}
    for w in maps:
        for bits in range(256):
            status={}
            for a in arms:
                info,out=request(w,bits,a,lambda current,chosen:(current,chosen))
                t=info[0]
                if w==maps[0]:paths.setdefault(bits,{})[a]=info
                if a=='N':baseline=info
                if a=='S' and (info[:6]!=baseline[:6] or info[9]!=baseline[9]):raise ValueError('sleep')
                if info[3] or info[1]>4 or (not t and info[1]!=4):raise ValueError('guard')
                for ref in 'OPL':
                    if ref in status:
                        key=ref+a
                        q=pairs.setdefault(key,[0,0])
                        if bool(t)!=bool(status[ref]):
                            idx=int(not t)
                            q[idx]+=1
                            first.setdefault(key+str(idx),[bits,status[ref],t])
                status[a]=t
                h.update(bytes(info))
                row=rows.setdefault(a,[0]*17)
                row[t]+=1
                for j,v in enumerate(info[1:-1],9):row[j]+=v
                if bits not in (3,85,201,255):continue
                key=str(bits)+a
                agg=grid.setdefault(key,[0]*8)
                for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
                    truth=int(x==y==1)
                    if out is None:v,m=2,0
                    else:v,m=gate(2,out[1],tape(out[0],x,y,i,j))
                    h.update(bytes([v,m]))
                    for k,z in enumerate(stats(v,m,truth)+[int(not t)]):agg[k]+=z
                    if v!=2 and v!=truth:raise ValueError('gate')
    if any(row[0]!=4096 for row in rows.values()):raise ValueError('balance')
    return [rows,grid,pairs,first,h.hexdigest(),evaluate(paths)]

def run(a,w,n,x,y,veto=False,bits=3):
    def commit(current,chosen):
        return gate(n,chosen,tape(current,x,y,'-','X' if bits else '-'),veto)
    _,out=request(shift(w,-2) if bits else w,bits,a,commit)
    return out if out is not None else (2,0)

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AU-v1-{seed}'.encode()).digest(512)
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
    keys=['D']+[a+p for a in 'PNSG' for p in 'fw']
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
