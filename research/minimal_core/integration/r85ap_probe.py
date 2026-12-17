"""Finite test source, posterior products and operational decisions."""
import sys,json,hashlib,gc,resource,tracemalloc
from itertools import product,combinations
from math import prod
from pathlib import Path
from fractions import Fraction
from time import process_time_ns as clock
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ai_prefix import execute,freeze
from r85aj_gate import envs,construct,rss
from r85ak_wake import streams

arms='ZUFA PQ'.replace(' ','')
layouts=dict(split='XYZW',shared='XXYZ',triple='XXXY',hidden='XXYZ',unknown='XXYZ',global_all='XXXX')
faults=tuple(layouts)
def roots(s):return tuple('XYZW'.index(x) for x in s)

def channel(world,fault='',pos=-1):
    step=0
    def pulse(mask):
        nonlocal step
        out=[]
        for j,r in enumerate(world):
            b=mask>>r&1
            if fault=='sham':b=0
            if fault=='erase' and 4*step+j==pos:b=None
            if (fault=='flip' and 4*step+j==pos) or (fault=='two' and j==pos and step<2):b^=1
            out.append(b)
        step+=1
        return out
    return pulse

def infer(a,pulse):
    domains=[15]*4
    schedule={'Z':(),'U':(1,2,4),'F':(3,5),'A':(3,None),'P':(3,5,6)}[a]
    used=[]
    for m in schedule:
        if m is None:
            m=min((k for k in range(1,15) if all((k&d).bit_count()==1 for d in domains)),
                  key=lambda k:(k.bit_count(),k))
        used.append(m)
        for j,b in enumerate(pulse(m)):
            if b is not None:domains[j]&=m if b else 15^m
    return tuple(domains),tuple(used)

def select(d):
    if not all(d):return ()
    for k in (3,2,1):
        for s in combinations(range(4),k):
            if all(not d[i]&d[j] for i,j in combinations(s,2)):return s

def gate(n,chosen,tape,veto=False):
    if veto or n<=1:return 0,0
    mask=0
    hold=False
    for t in range(2):
        votes=[0,0]
        for j in chosen:
            mask|=1<<(2*j+t)
            q=tape[j][t]
            if q is None:continue
            votes[q<n]+=1
            if 2 in votes:break
        if votes[0]==2:return 0,mask
        if votes[1]<2:hold=True
    return 2 if hold else 1,mask

def tape(w,x,y,i,j):
    def emit(r,q,f):
        if f==r:return 5 if q==1 else 1
        if f==r.lower():return None
        return q
    return tuple((emit('XYZW'[r],x,i),emit('XYZW'[r],y,j)) for r in w)

def stats(v,m,t):
    return [1,m.bit_count(),int(v==1),int(v==1 and not t),int(v==0 and t),int(v==2),int(v==2 and t)]

def trials():
    h=hashlib.sha256()
    scores={}
    rows={a:[0]*7 for a in arms+'S'}
    first={}
    for w in product(range(4),repeat=4):
        stale=((w[0]+1)%4,)+w[1:]
        tests=[(a,'',-1) for a in 'ZUFAP']
        tests.extend((a,f,i) for a in 'FP' for f in ['flip','erase'] for i in range(8 if a=='F' else 12))
        tests.extend(('P','two',i) for i in range(4))
        tests.extend([('P','sham',-1),('P','stale',-1)])
        choices={'Q':(0,1,2)}
        for a,f,i in tests:
            d,used=infer(a,channel(w,f,i))
            true=stale if f=='stale' else w
            chosen=select(d)
            if not f:choices[a]=chosen
            if f=='stale':choices['S']=chosen
            size=prod(b.bit_count() for b in d)
            correct=all(b>>x&1 for b,x in zip(d,true))
            partition=correct and all(not(d[l]&d[r]) or d[l]==d[r] and d[l].bit_count()==1
                                      for l,r in combinations(range(4),2))
            unsafe=len({true[j] for j in chosen})!=len(chosen)
            vals=[1,len(used),sum(k.bit_count() for k in used),size,int(size==1 and correct),
                  int(partition),int(not size),int(size>0 and not correct),int(unsafe),
                  9-size.bit_length() if size else 0,int(bool(chosen) and chosen!=(0,1,2))]
            key=a+f
            row=scores.setdefault(key,[0]*len(vals))
            for j,b in enumerate(vals):row[j]+=b
            h.update(bytes([*d,0,*used,0,*chosen,255]))
            if size and not correct:first.setdefault(key,[w,i,d,chosen])
        for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
            obs=tape(w,x,y,i,j)
            after=tape(stale,x,y,i,j)
            t=int(x==y==1)
            for a,row in rows.items():
                v,m=gate(2,choices[a],after if a=='S' else obs)
                h.update(bytes([v,m]))
                for l,b in enumerate(stats(v,m,t)):row[l]+=b
                if a in 'ZUFAP' and v!=2 and v!=t:raise ValueError('uncertified vote')
                if a in 'UFAP' and len(set(w))>=3 and v!=t:raise ValueError('coverage')
                if v!=2 and v!=t:first.setdefault('gate'+a,[w,x,y,i,j,t,v,m])
    return [scores,rows,first,h.hexdigest()]

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AP-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    trace=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{f:{a:[0]*9 for a in arms} for f in faults} for name in streams}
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
            for f in faults:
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

def plan(a,w):
    return (0,1,2) if a=='Q' else select(infer(a,channel(w))[0])

def bench(batch):
    keys=['D']+[a+p+t for a in 'UFAP' for p in 'fw' for t in 'cr']
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            else:
                w=roots('XYZW' if k[1]=='f' else 'XXYZ')
                obs=tape(w,1,1,'-','-' if k[1]=='f' else 'X')
                fixed=plan(k[0],w) if k[2]=='r' else None
                for s in batch:
                    use=fixed if fixed is not None else plan(k[0],w)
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
