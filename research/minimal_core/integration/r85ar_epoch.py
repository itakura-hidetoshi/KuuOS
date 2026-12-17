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
arms='LHVU'

def validate(w,event,a):
    state,_=review(shift(w,-1),w,'B')
    reads=retry=0
    changes={'S':(),'G':(),'M':(1,),'R':(1,-1),'W':(1,1),'J':(1,)}[event]
    current=w
    epoch=0
    for step in changes:
        epoch+=1
        current=shift(current,step)
    stamp=0
    missed=0
    for attempt in range(2):
        if a=='L':
            missed=int(epoch!=0)
            break
        first=None if a=='N' else 0 if a in 'FEC' else epoch%2 if a=='T' else epoch
        reads+=1
        if a in 'UENC':
            reads+=1
            if first!=(0 if a=='C' else epoch):
                state=None
                break
        if first==stamp:
            missed=int(not attempt and epoch!=0)
            break
        if attempt or a=='H':
            state=None
            break
        stamp=first
        state,cost=review(state,current,'B')
        retry=sum(cost)
        if event=='J':
            current=shift(current)
            epoch+=1
    return state,[reads,retry,missed]

def trials():
    h=hashlib.sha256()
    ledger={}
    witness={}
    for e in 'SMRWGJ':
        for w in maps:
            actual=shift(w,dict(S=0,M=1,R=0,W=2,G=1,J=2)[e])
            modes={}
            for a in arms+'FENCT':
                state,info=validate(w,e,a)
                stale=int(state is not None and state!=actual)
                row=ledger.setdefault(e+a,[0]*12)
                for i,n in enumerate(info+[stale,int(state is None)]):row[i]+=n
                modes[a]=None if state is None else choose(state)
                h.update(bytes([*(state or (9,)*4),*info]))
                if e!='G' and a in 'HVUEN' and stale:raise ValueError((e,a,w))
                if a in 'VU' and (state is None)!=(e=='J'):raise ValueError('retry')
            for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
                obs=tape(actual,x,y,i,j)
                truth=int(x==y==1)
                for a,selected in modes.items():
                    v,m=(2,0) if selected is None else gate(2,selected,obs)
                    h.update(bytes([v,m]))
                    row=ledger[e+a]
                    for k,z in enumerate(stats(v,m,truth),5):row[k]+=z
                    if v!=2 and v!=truth:
                        witness.setdefault(e+a+str(v),[w,actual,x,y,i,j,truth,v,m])
                        if e!='G' and a in 'HVUEN':raise ValueError((e,a,w))
    return [ledger,witness,h.hexdigest()]

def plan(a,w,e='M'):
    state,_=validate(w if e=='S' else shift(w,-1),e,a)
    return None if state is None else choose(state)

def decide(n,use,obs,veto=False):
    if veto:return 0,0
    return (2,0) if use is None else gate(n,use,obs)

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AR-v1-{seed}'.encode()).digest(512)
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
                obs=tape(w,x,y,'-','X')
                for a,row in rows[name][f].items():
                    v,m=decide(n,plan(a,w),obs,veto)
                    active=masks['I' if v==1 else 'D']
                    k=active.bit_count()
                    counts=stats(v,m,truth)+[n-k,max(0,k-x)]
                    policy.update(bytes([v,m,active,*counts]))
                    for j,t in enumerate(counts):row[j]+=t
    return [trace.hexdigest(),policy.hexdigest(),reads,loss,rows]

def bench(batch):
    keys=['D']+[a+p for a in arms for p in 'fw']
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            else:
                w=roots('XYZW' if k[1]=='f' else 'XXYZ')
                obs=tape(w,1,1,'-','-' if k[1]=='f' else 'X')
                for s in batch:
                    use=plan(k[0],w,'S' if k[1]=='f' else 'M')
                    v,_=decide(len(s[1]),use,obs)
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
    obs=tape(w,1,1,'-','X')
    states=[construct(s,'I' if a!='D' and decide(len(s[1]),plan(a,w),obs)[0]==1 else 'D') for s in batch]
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
