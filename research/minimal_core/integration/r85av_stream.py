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

from r85au_value import request
from math import gcd

def compare():
    h=hashlib.sha256()
    total=[0,0,0]
    for w in maps:
        for b in range(256):
            pairs=[]
            for a in 'NS':
                v,out=request(w,b,a,lambda current,chosen:(current,chosen))
                if v[3]:raise ValueError('stale')
                pairs.append((v[:6],v[9],out))
                total[1+(a=='S')]+=v[6]
                h.update(bytes(v))
            if pairs[0]!=pairs[1]:raise ValueError((w,b))
            total[0]+=1
    return total+[h.hexdigest()]

def attempt(w,events,a,apply,observed):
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
        elif t==2 or (a!='P' and t==5):
            observed.append(change)
            listens+=1
            hint=(change if a=='S' else 1-change if a=='I' else False)
    return report(0),None

def learn():
    data={}
    digest=hashlib.sha256()
    for law in ('111','222','333','131','313'):
        for seed in range(64):
            raw=hashlib.shake_256(f'R85AV-learn-{seed}'.encode()).digest(768)
            for a in 'RCHBT':
                weights=[1]*3
                sleeping=[False]*3
                for i in range(96):
                    block=i//32
                    m=sum(weights)
                    num=sum(j*v for j,v in enumerate(weights,1))
                    mode='S' if num<2*m else 'I' if num>2*m else 'P'
                    k=int(law[block])
                    bit=raw[8*i]&1
                    bits=bit
                    for j in range(1,8):
                        bit^=int(raw[8*i+j]%4>=k)
                        bits|=bit<<j
                    def commit(current,chosen):
                        return gate(2,chosen,tape(current,1,1,'-','X'))
                    observed=[]
                    v,out=attempt((0,1,2,3),bits,mode,commit,observed)
                    if v[3]:raise ValueError('stale')
                    t=v[0]
                    verdict,mask=out if out is not None else (2,0)
                    pending=bits&1
                    y=observed[0] if pending else 0
                    score=round((Fraction(num,4*m)-y)**2*10**9) if pending else 0
                    listens=v[6]
                    train=int(pending and a!='R' and (a!='B' or 0<t<=4))
                    if train:
                        weights=[u*(j if y else 4-j) for j,u in enumerate(weights,1)]
                    mass=sum(weights)
                    if a in 'HB':weights=[21*u+mass for u in weights]
                    if a=='T':weights=[u if 16*u>=mass else 0 for u in weights]
                    scale=gcd(*weights)
                    weights=[u//scale for u in weights]
                    z=sum(weights)
                    sleep=[0]*3
                    wake=[0]*3
                    for j,u in enumerate(weights):
                        if not sleeping[j] and 16*u<z:
                            sleep[j]=1
                            sleeping[j]=True
                        elif sleeping[j] and 2*u>=z:
                            wake[j]=1
                            sleeping[j]=False
                    values=[1,pending,y,score,int(t==0),v[4],v[1],listens,
                            int(verdict==1),int(verdict==2),mask.bit_count(),train,train*y,
                            int(mode=='S'),int(mode=='I'),*sleep,*wake]
                    row=data.setdefault(law+str(block)+a,[0]*len(values))
                    for j,u in enumerate(values):row[j]+=u
                    digest.update(str([bits,t,mask,*values,*weights]).encode())
    return [data,digest.hexdigest()]

def run(a,w,n,x,y,veto=False,bits=9):
    def commit(current,chosen):
        return gate(n,chosen,tape(current,x,y,'-','X' if bits==9 else '-'),veto)
    _,out=request(shift(w,-bits.bit_count()),bits,a,commit)
    return out if out is not None else (2,0)

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AV-v1-{seed}'.encode()).digest(512)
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
                    v,_=run(k[0],w,len(s[1]),1,1,bits=1 if k[1]=='f' else 9)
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
        start=clock()
        learned=learn()
        elapsed=clock()-start
        print(json.dumps(dict(results=result,trials=compare(),learn=learned),sort_keys=True),flush=True)
        Path(sys.argv[1]).write_text(json.dumps(dict(bench(batch),learner_ns=elapsed)))
