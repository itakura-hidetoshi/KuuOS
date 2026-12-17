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

arms='QPGX'
graphs=dict(split=('XYZW','XYZW'),shared=('XXYZ','XXYZ'),triple=('XXXY','XXXY'),
            hidden=('XXYZ','XYZW'),unknown=('XXYZ','????'),global_all=('XXXX','XXXX'))
faults=tuple(graphs)
routes='ABCD'

def closure(labels):
    links={}
    for i,key in enumerate(routes):
        links[key]='adapter'+key
        links['adapter'+key]=labels[i]
    def follow(k):
        seen=set()
        while k in links:
            if k in seen:return None
            seen.add(k)
            k=links[k]
        return k if k in 'XYZW' else None
    return tuple(map(follow,routes))

def input_pair(k,x,y,i,j):
    actual,declared=graphs[k]
    def emit(root,q,f):
        if f==root:return 5 if q==1 else 1
        if f==root.lower():return None
        return q
    return closure(declared),tuple((emit(r,x,i),emit(r,y,j)) for r in actual)

class Handle:
    def __init__(self,j):
        self.j=j
    def close(self):
        self.j=None
    def index(self):
        if self.j is None:raise ValueError('retired')
        return self.j

def decide(n,data,a,phase,veto=False):
    if veto or n<=1:return 0,0,0,0
    roots,tape=data
    changed=0
    order=[0,1,2]
    if a in 'GX':
        if a=='X' and roots[0] and roots[0]==roots[1]:
            for j in (2,3):
                if roots[j] and roots[j]!=roots[0]:
                    old=Handle(1)
                    old.close()
                    try:old.index()
                    except ValueError as e:
                        if str(e)!='retired':raise
                    else:raise ValueError('reuse')
                    changed=1
                    order=[0,Handle(j).index(),2,3]
                    break
        seen=set()
        eligible=[]
        for j in order:
            if roots[j] and roots[j] not in seen:
                eligible.append(j)
                seen.add(roots[j])
        order=eligible
    mask=alerts=0
    pending=False
    for tick in range(2):
        votes=[]
        result=None
        for j in order:
            if result is not None and not (a=='P' and phase==0):break
            mask|=1<<(2*j+tick)
            q=tape[j][tick]
            if result is not None:
                if q is None or (q<n)!=result:result=None
            elif q is not None and votes.count(q<n):
                result=q<n
            if q is not None:votes.append(q<n)
        alerts+=len(set(votes))>1
        if result is False:return 0,mask,alerts,changed
        if result is None:pending=True
    return (2 if pending else 1),mask,alerts,changed

def stats(v,m,alerts,changed,t):
    return [1,m.bit_count(),alerts,changed,int(v==1),int(v==1 and not t),
            int(v==0 and t),int(v==2),int(v==2 and t)]

def trials():
    rows={k:{a:[0]*9 for a in arms} for k in graphs}
    first={}
    h=hashlib.sha256()
    for k in graphs:
        for n,x,y,i,j in product(range(5),range(1,6),range(1,6),'-XYZWxy','-XYZWxy'):
            data=input_pair(k,x,y,i,j)
            truth=int(max(x,y)<n)
            for phase in range(4):
                for a,row in rows[k].items():
                    answer=decide(n,data,a,phase)
                    v=answer[0]
                    h.update(bytes(answer))
                    vals=stats(*answer,truth)
                    for l,z in enumerate(vals):row[l]+=z
                    if v!=truth:first.setdefault(k+a+str(v),[n,x,y,i,j,phase,truth,*answer])
    split=input_pair('split',1,1,'-','-')
    shared=input_pair('shared',1,5,'-','X')
    if split[1][:2]!=shared[1][:2] or decide(2,split,'Q',1)!=decide(2,shared,'Q',1):
        raise ValueError('witness')
    return rows,first,h.hexdigest()

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AO-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def panel(e,batch):
    trace=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{f:{a:[0]*11 for a in arms} for f in faults} for name in streams}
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
                data=input_pair(f,x,y,'-','X')
                for a,row in rows[name][f].items():
                    v,m,alert,change=decide(n,data,a,index//4%4,veto)
                    active=masks['I' if v==1 else 'D']
                    k=active.bit_count()
                    counts=stats(v,m,alert,change,truth)+[n-k,max(0,k-x)]
                    policy.update(bytes([v,m,active,*counts]))
                    for j,t in enumerate(counts):row[j]+=t
    return [trace.hexdigest(),policy.hexdigest(),reads,loss,rows]

def live(s,a,profile,index):
    data=input_pair('split' if profile=='f' else 'shared',1,1,'-','X' if profile=='w' else '-')
    return 'I' if decide(len(s[1]),data,a,index//4%4)[0]==1 else 'D'

def bench(batch):
    keys=['D']+[a+q for a in arms for q in 'fsw']
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:

            start=clock()
            if k=='D':
                for s in batch:execute(s,'D',False)
            else:
                for idx,s in enumerate(batch):execute(s,live(s,k[0],k[-1],idx),False)
            delta=clock()-start
            if t>=0:data[k].append(delta)
    return data

def mem(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    states=[construct(s,'D' if a=='D' else live(s,a,'w',idx)) for idx,s in enumerate(batch)]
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
