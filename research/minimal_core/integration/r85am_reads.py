"""Finite resource gate. Codes 0,1,2 mean skip, prune, hold respectively."""
import sys,json,hashlib,gc,resource,tracemalloc
from itertools import product
from pathlib import Path
from fractions import Fraction
from time import process_time_ns as clock
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ai_prefix import execute,freeze
from r85aj_gate import envs,construct,rss
from r85ak_wake import streams

arms='PARB'
faults=('clean','missing','stale','wrong','common','secondary')
class Source:
    __slots__=('codes','mask')
    def __init__(self,codes):
        self.codes=codes
        self.mask=0
    def read(self,j):
        self.mask|=1<<j
        code=self.codes[j]
        if not code:return None
        tick=11-j%2
        return (j//2,tick,18 if code==6 else 19,code if code!=6 else 1)

def valid(s,j):
    v=s.read(j)
    return v[3] if v and v[:3]==(j//2,11-j%2,19) else None

def decide(a,n,s,veto):
    if veto:return 0
    x=valid(s,0)
    if a=='P':
        y=valid(s,1)
        return 2 if x is None or y is None else int(max(x,y)<n)
    if a=='B' and valid(s,2)!=x:x=None
    if x is not None and x>=n:return 0
    y=valid(s,1)
    if a=='B' and valid(s,3)!=y:y=None
    if y is not None and y>=n:return 0
    if x is None or y is None:return 2
    if a=='R' and (valid(s,2)!=x or valid(s,3)!=y):return 2
    return 1

def observation(n,codes,a,veto=False):
    s=Source(codes)
    value=decide(a,n,s,veto)
    return value,s.mask

def stats(value,mask,truth):
    return [1,mask.bit_count(),int(value==1),int(value==1 and not truth),
            int(value==0 and truth),int(value==2),int(value==2 and truth)]

def trials():
    rows={k:{a:[0]*7 for a in arms} for k in ('clean','honest','oneSource','oneTick','all','common')}
    first={}
    h=hashlib.sha256()
    for n in range(5):
        cache={}
        for c in product(range(7),repeat=4):
            values=[observation(n,c,a) for a in arms]
            if any(observation(n,c,a,True)!=(0,0) for a in arms):raise ValueError('veto')
            cache[c]=(values,bytes(x for pair in values for x in pair))
        for x,y in product(range(1,6),repeat=2):
            truth=int(max(x,y)<n)
            for c,(values,buf) in cache.items():
                h.update(buf)
                p,q,r,s=[v not in (0,6,t) for v,t in zip(c,(x,y,x,y))]
                groups=['all']
                if c==(x,y,x,y):groups.append('clean')
                if not(p or q or r or s):groups.append('honest')
                if not((p or q) and (r or s)):groups.append('oneSource')
                if not((p and r) or (q and s)):groups.append('oneTick')
                if c[:2]==c[2:] and (p or q):groups.append('common')
                for a,(v,m) in zip(arms,values):
                    counts=stats(v,m,truth)
                    for k in groups:
                        row=rows[k][a]
                        for j,t in enumerate(counts):row[j]+=t
                        if v!=2 and v!=truth:
                            tag=k+a+str(v)
                            if tag not in first:first[tag]=[n,x,y,*c,truth,v,m]
    return [rows,first,h.hexdigest()]

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AM-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    trace=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{f:{a:[0]*9 for a in arms} for f in faults} for name in streams}
    reads=loss=0
    for snap in batch_for(e):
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
            for f,c in zip(faults,[(x,y,x,y),(x,0,x,y),(6,y,x,y),(x,z,x,y),(x,z,x,z),(x,y,0,y)]):
                for a,row in rows[name][f].items():
                    v,m=observation(n,c,a,veto)
                    active=masks['I' if v==1 else 'D']
                    k=active.bit_count()
                    counts=stats(v,m,truth)+[n-k,max(0,k-x)]
                    policy.update(bytes([v,m,active,*counts]))
                    for j,t in enumerate(counts):row[j]+=t
    return [trace.hexdigest(),policy.hexdigest(),reads,loss,rows]

def bench(batch):
    keys=['D']+[a+str(q)+mode for a in arms for q in (1,5) for mode in ('gate','loop')]
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            a=k[0]
            codes=(int(k[1]),)*4 if k!='D' else None
            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            elif k.endswith('gate'):
                for s in batch:observation(len(s[1]),codes,a)
            else:
                for s in batch:
                    v,_=observation(len(s[1]),codes,a)
                    execute(s,'I' if v==1 else 'D',False)
            delta=clock()-start
            if t>=0:data[k].append(delta)
    return data

def mem(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    live=[construct(s,'I' if a!='D' and observation(len(s[1]),(1,1,1,1),a)[0]==1 else 'D') for s in batch]
    used=read()
    del live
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
