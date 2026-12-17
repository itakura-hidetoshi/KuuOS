"""Terminal pair revalidation on a synthetic immutable resource journal."""
import hashlib,json,sys,gc,tracemalloc,resource
from pathlib import Path
from time import process_time_ns as clock
from fractions import Fraction
from itertools import product
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ai_prefix import execute,freeze
from r85aj_gate import envs,construct,rss
from r85ak_wake import streams

arms='LCPHMTGVSUWX'
HOLD=2

class Monitor:
    __slots__=('request','cache','active')
    def __init__(self,request,cache=None):
        self.request=request
        self.cache=cache
        self.active=True
    def stop(self):
        self.active=False
        self.cache=None
        return self.request
    def decide(self,a,journal):
        if not self.active:raise ValueError('closed')
        n,veto,source,generation,version=self.request
        if veto:return 0
        if a=='L':x,y=self.cache
        elif a=='C':x,y=self.cache[0],journal[1][4]
        else:
            first,last,end=journal
            if not first or not last or end!=version:return HOLD
            if first[:4]!=(source,generation,version,10) or last[:4]!=(source,generation,version,11):return HOLD
            x,y=first[4],last[4]
        return int(x<n and y<n)

def sample(w,drop):
    prev=last=5
    for t,q in enumerate(w,1):
        x=last
        if t in (1,4,8) or (q!=prev and t!=drop):last=q
        prev=q
    return x,last

def journal(a,w):
    x,y=w[-2:]
    if a=='W':x=5 if x==1 else 1
    first=('other' if a=='X' else 'quota',6 if a=='G' else 7,19,11 if a=='T' else 10,x)
    last=('quota',7,19,11,y)
    return None if a in 'HU' else first,None if a=='M' else last,20 if a=='V' else 19

def resolve(n,veto,cache,w,a):
    m=Monitor((n,veto,'quota',7,19),cache)
    j=journal(a,w)
    if a in 'SU':
        request=m.stop()
        if m.cache is not None:raise ValueError('cache')
        try:m.decide(a,j)
        except ValueError as exc:
            if str(exc)!='closed':raise
        else:raise ValueError('revival')
        m=Monitor(request)
    return m.decide(a,j)

def trials():
    h=hashlib.sha256()
    rows={a:[0]*5 for a in arms}
    witness={}
    for w in product((1,5),repeat=11):
        for drop in range(1,12):
            cache=sample(w,drop)
            for n in range(5):
                truth=int(max(w[-2:])<n)
                outputs=[]
                for a,v in rows.items():
                    r=resolve(n,False,cache,w,a)
                    outputs.append(r)
                    v[0]+=r==1
                    v[1]+=r==1 and not truth
                    v[2]+=r==0 and truth
                    v[3]+=r==HOLD
                    v[4]+=r==HOLD and truth
                    if r!=truth and a not in witness:witness[a]=[''.join(map(str,w)),drop,n,truth,r]
                    if (a in 'PS' and r!=truth) or (a in 'HMTGVUX' and r!=HOLD):raise ValueError((w,drop,n,a))
                h.update(bytes(outputs))
    return rows,witness,h.hexdigest()

def snapshots(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AL-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    h=hashlib.sha256()
    d=hashlib.sha256()
    rows={k:{a:[0]*7 for a in arms} for k in streams}
    loss=reads=0
    for s in snapshots(e):
        batch.append(s)
        n=len(s[1])
        masks={}
        for mode in 'FDCI':
            mask,kept,path=execute(s,mode,True)
            masks[mode]=mask
            h.update(str((mask,kept,path)).encode())
            if mode=='F':
                base=path
                for (rec,_),stim in zip(path,s[3]):
                    reads+=len(rec[1])
                    loss+=round((Fraction(3,16)+(Fraction(*rec[4])-Fraction(1+2*stim[0],4))**2)*10**12)
            if path!=base:raise ValueError((e,mode,base,path))
        for key,raw in streams.items():
            w=tuple(map(int,raw))
            veto=key=='cpu'
            truth=int(not veto and n>max(w[-2:]))
            cache=sample(w,10)
            for a,v in rows[key].items():
                r=resolve(n,veto,cache,w,a)
                mask=masks['I' if r==1 else 'D']
                k=mask.bit_count()
                vals=[int(r==1),int(r==HOLD),int(r==1 and not truth),int(r==0 and truth),
                      n-k,max(k-w[-1],0),int(r==HOLD and truth)]
                d.update(bytes([r,mask,*vals]))
                for j,x in enumerate(vals):v[j]+=x
    return [h.hexdigest(),d.hexdigest(),reads,loss,rows]

def decision(s,a):
    w=tuple(map(int,streams['sustained']))
    return resolve(len(s[1]),False,sample(w,10),w,a)

def bench(batch):
    keys='L C P H S loopD loopL loopC loopP loopH loopS handoff'.split()
    out={k:[] for k in keys}
    for i in range(-1,7):
        for k in keys[i:]+keys[:i]:
            start=clock()
            if k=='handoff':
                for s in batch:
                    old=Monitor((len(s[1]),False,'quota',7,19),(1,1))
                    Monitor(old.stop())
            elif len(k)==1:
                for s in batch:decision(s,k)
            elif k=='loopD':
                for s in batch:execute(s,'D',False)
            else:
                for s in batch:execute(s,'I' if decision(s,k[-1])==1 else 'D',False)
            elapsed=clock()-start
            if i>=0:out[k].append(elapsed)
    return out

def mem(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    live=[construct(s,'I' if a!='D' and decision(s,a)==1 else 'D') for s in batch]
    used=read()
    del live
    gc.collect()
    return before,used,read()

if __name__=='__main__':
    batch=[]
    if sys.argv[1]=='mem':
        for e in envs:batch.extend(snapshots(e))
        print(json.dumps(mem(batch,sys.argv[2],sys.argv[3]=='trace')))
    else:
        results={e:panel(e,batch) for e in envs}
        print(json.dumps(dict(results=results,trials=trials()),sort_keys=True),flush=True)
        Path(sys.argv[1]).write_text(json.dumps(bench(batch)))
