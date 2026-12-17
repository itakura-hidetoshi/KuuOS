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

arms='BTNQS'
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

class Reserve:
    def __init__(self,slots):
        self.slots=slots
        self.active=True
        self.sleeping=True
    def wake(self):
        if not self.active or not self.sleeping:raise ValueError("state")
        self.sleeping=False
    def read(self,j):
        if not self.active:raise ValueError('closed')
        if self.sleeping:raise ValueError("asleep")
        self.sleeping=True
        bits=self.slots[j]
        return bits.bit_count() if bits else None
    def close(self):
        self.active=False
        self.slots=None

def observation(n,codes,a,veto=False):
    if veto or (a in 'NQSX' and n<=1):return 0,0
    s=Source(codes)
    slots=tuple((1<<q)-1 for q in codes[4:])
    monitor=Reserve(slots)
    pending=False
    for j in range(2):
        x,y=valid(s,j),valid(s,j+2)
        votes=[v<n for v in (x,y) if v is not None]
        confirmed=None
        if a=='B':
            if x is not None and x==y:confirmed=x<n
        elif len(votes)==2 and votes[0]==votes[1] and a!='S':confirmed=votes[0]
        elif a in 'QSX' and votes:
            s.mask|=1<<(4+j)
            if a=='X':
                monitor.close()
                try:monitor.read(j)
                except ValueError as e:
                    if str(e)!='closed':raise
                else:raise ValueError('revival')
                monitor=Reserve(slots)
            monitor.wake()
            z=monitor.read(j)
            if z is not None and (z<n) in votes:confirmed=z<n
        if confirmed is False:return 0,s.mask
        if confirmed is None:pending=True
    return (2 if pending else 1),s.mask

def observe_all(n,c):
    ans=[observation(n,c,a) for a in arms]
    if observation(n,c,'X')!=ans[3]:raise ValueError('replacement')
    return ans

def stats(value,mask,truth):
    return [1,mask.bit_count(),(mask>>4).bit_count(),int(value==1),int(value==1 and not truth),
            int(value==0 and truth),int(value==2),int(value==2 and truth)]

def trials():
    rows={k:{a:[0]*8 for a in arms} for k in ('clean','honest','oneSource','oneTick','all','common')}
    first={}
    h=hashlib.sha256()
    for n in range(5):
        cache={}
        for x,y in product(range(1,6),repeat=2):
            truth=int(max(x,y)<n)
            for c in product(range(7),repeat=4):
                ck=(c,x<n,y<n)
                if ck not in cache:
                    cache[ck]=observe_all(n,c+(x,y))
                    if any(observation(n,c+(x,y),a,True)!=(0,0) for a in arms):raise ValueError('veto')
                values=cache[ck]
                buf=bytes(i for t in values for i in t)
                h.update(buf)
                p,q,r,s=[v not in (0,6,t) for v,t in zip(c,(x,y,x,y))]
                groups=['all']
                if c==(x,y,x,y):groups.append('clean')
                if not(p or q or r or s):groups.append('honest')
                if not((p or q) and (r or s)):groups.append('oneSource')
                if not((p and r) or (q and s)):groups.append('oneTick')
                if "oneTick" in groups and values[0][0]!=2 and any(z[0]!=values[0][0] for z in values):raise ValueError("lost B decision")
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
        raw=hashlib.shake_256(f'R85AN-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    trace=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{f:{a:[0]*10 for a in arms} for f in faults} for name in streams}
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
                    v,m=observation(n,c+(x,y),a,veto)
                    active=masks['I' if v==1 else 'D']
                    k=active.bit_count()
                    counts=stats(v,m,truth)+[n-k,max(0,k-x)]
                    policy.update(bytes([v,m,active,*counts]))
                    for j,t in enumerate(counts):row[j]+=t
    return [trace.hexdigest(),policy.hexdigest(),reads,loss,rows]

def stress():
    rows={k:{a:[0]*8 for a in arms} for k in ['all','oneTick','common']}
    digest=hashlib.sha256()
    witness={}
    for n,x,y in product(range(5),range(1,6),range(1,6)):
        t=int(n>max(x,y))
        for modes in product(range(3),repeat=6):
            codes=tuple((v,1 if v>1 else 5,0)[m] for v,m in zip((x,y)*3,modes))
            groups=['all']
            if all(modes[j::2].count(1)<=1 for j in (0,1)):groups.append('oneTick')
            if any(modes[j::2]==(1,1,1) for j in (0,1)):groups.append('common')
            for a,(v,m) in zip(arms,observe_all(n,codes)):
                digest.update(bytes([v,m]))
                data=stats(v,m,t)
                for key in groups:
                    for i,z in enumerate(data):rows[key][a][i]+=z
                    if v!=2 and v!=t:witness.setdefault(key+a+str(v),[n,x,y,*codes,t,v,m])
    return rows,witness,digest.hexdigest()

def bench(batch):
    keys=['D']+[a+q for a in arms+'X' for q in 'fsw']
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            c={'f':(5,)*6,'s':(1,)*6,'w':(1,5,1,1,1,1)}.get(k[-1])
            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            else:
                for s in batch:
                    v,_=observation(len(s[1]),c,k[0])
                    execute(s,'I' if v==1 else 'D',False)
            delta=clock()-start
            if t>=0:data[k].append(delta)
    return data

def mem(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    live=[construct(s,'I' if a!='D' and observation(len(s[1]),(1,5,1,1,1,1),a)[0]==1 else 'D') for s in batch]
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
        print(json.dumps(dict(results=result,trials=trials(),stress=stress()),sort_keys=True),flush=True)
        Path(sys.argv[1]).write_text(json.dumps(bench(batch)))
