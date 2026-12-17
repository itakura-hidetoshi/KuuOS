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

arms='LPAB'
maps=list(product(range(4),repeat=4))

def sample(old,current,a,mode='',pos=-1):
    if a=='L':return old,0
    depth={'P':0,'A':1,'B':2}[a]
    def hear(mask,j):
        b=(mask>>current)&1
        if mode=='erase' and j==pos:return None
        if (mode=='flip' and j==pos) or (mode=='double' and j<2):return 1-b
        return b
    answers=[hear(1<<old,j) for j in range(depth)]
    if depth and all(answers):return old,depth
    feasible=15
    for j,m in enumerate((3,5,6),depth):
        b=hear(m,j)
        if b is not None:feasible&=m if b else 15^m
    return feasible.bit_length()-1 if feasible.bit_count()==1 else -1,depth+3

def review(old,w,a,fn=sample,mode='',route=-1,pos=-1):
    active=[]
    counts=[]
    for j,(prior,actual) in enumerate(zip(old,w)):
        val,cost=fn(prior,actual,a,mode if j==route else '',pos if j==route else -1)
        active.append(val)
        counts.append(cost)
    return tuple(active),counts

def choose(state):
    if -1 in state:return ()
    return select(tuple(1<<r for r in state))

def shift(w,d=1):return ((w[0]+d)%4,)+w[1:]

def trials():
    fast=lru_cache(None)(sample)
    h=hashlib.sha256()
    ledger={}
    first={}
    for old in maps:
        archive=bytes(old)
        for w in maps:
            changed=[i for i in range(4) if old[i]!=w[i]]
            k=len(changed)
            for a in arms:
                state,counts=review(old,w,a,fast)
                depth=0 if a in 'LP' else 1 if a=='A' else 2
                groups=len(set(old))*depth
                extra=int(max(counts)>depth)
                back,recheck=review(state,old,a,fast)
                restored=bytes(back)==archive and state==w
                if a!='L' and not restored:raise ValueError('restore')
                vals=[1,groups+3*extra,groups+6*extra,sum(counts),int(state!=w),
                      sum(u!=v for u,v in zip(state,old)),int(k>0 and restored),sum(recheck)]
                h.update(bytes([*state,*counts,*back,*vals]))
                row=ledger.setdefault(str(k)+a,[0]*8)
                for j,z in enumerate(vals):row[j]+=z
    faults={}
    for old in maps:
        for w in [old]+[old[:i]+(v,)+old[i+1:] for i in range(4) for v in range(4) if v!=old[i]]:
            for a in 'PAB':
                _,counts=review(old,w,a,fast)
                for i,n in enumerate(counts):
                    tests=[(mode,j) for mode in ('flip','erase') for j in range(n)]
                    if a=='B' and old[i]!=w[i]:tests.append(('double',0))
                    for mode,pos in tests:
                        state,cost=review(old,w,a,fast,mode,i,pos)
                        wrong=int(state!=w and -1 not in state)
                        if wrong and a=='B' and mode!='double':raise ValueError('single')
                        key=a+mode
                        vals=[1,int(state==w),int(-1 in state),wrong,sum(cost)]
                        h.update(bytes([*(v+1 for v in state),*cost]))
                        if wrong:first.setdefault(key,[old,w,i,pos,state])
                        row=faults.setdefault(key,[0]*5)
                        for j,z in enumerate(vals):row[j]+=z
    rows={a:[0]*7 for a in arms+'CT'}
    for old in maps:
        w=shift(old)
        use={a:choose(review(old,w,a)[0]) for a in arms}
        use['C']=choose(review(old,w,'B',mode='double',route=0)[0])
        use['T']=use['B']
        for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
            obs=tape(w,x,y,i,j)
            late=tape(shift(w),x,y,i,j)
            t=int(x==y==1)
            for a,row in rows.items():
                v,m=gate(2,use[a],late if a=='T' else obs)
                h.update(bytes([v,m]))
                for l,b in enumerate(stats(v,m,t)):row[l]+=b
                if v!=2 and v!=t:first.setdefault('gate'+a,[old,w,x,y,i,j,t,v,m])
    return [ledger,faults,rows,first,h.hexdigest()]

def plan(a,w):
    return choose(review(shift(w,-1),w,a)[0])
def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AQ-v1-{seed}'.encode()).digest(512)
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
                    v,m=gate(n,plan(a,w),obs,veto)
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
                old=w if k[1]=='f' else shift(w,-1)
                obs=tape(w,1,1,'-','-' if k[1]=='f' else 'X')
                for s in batch:
                    use=choose(review(old,w,k[0])[0])
                    v,_=gate(len(s[1]),use,obs)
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
    states=[construct(s,'I' if a!='D' and gate(len(s[1]),plan(a,w),obs)[0]==1 else 'D') for s in batch]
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
