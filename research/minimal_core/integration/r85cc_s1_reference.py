"""R85CC. Internal selection on CB exact response tables."""
from collections import Counter
from itertools import product
from time import process_time_ns as cpu, perf_counter_ns as wall
import hashlib, json, sys

def likelihood(k,h,a):
    targets=[None,h[-2] if len(h)>1 else None,(h[-1]+1)%k if h else None,
             (h[-2]+1)%k if len(h)>1 else None]
    return [16 if x is None else 1+15*k*int(x==a) for x in targets]

def advance(v,l):
    r=list(map(int.__mul__,v,l))
    return [sum((29 if j==i else 1)*x for j,x in enumerate(r)) for i in range(4)]

def test(l,u,i):
    if l[i]>=sum(u[:i]+u[i+1:]):return True
    if sum(l[:i]+l[i+1:])>u[i]:return False
    return None

def select(l,u,h,k):
    first=test(l,u,1)
    if first is None:return None
    if first:return 2
    if len(set(h[-8:]))>4:return k
    second=test(l,u,2)
    return None if second is None else k if second else 4

def feed(k,h):
    x=[1]*4
    for j,a in enumerate(h):
        x=advance(x,likelihood(k,h[max(0,j-2):j],a))
    return x

def capacity(k,h,v):
    if 2*v[1]>=sum(v):return 2
    return 4 if len(set(h[-8:]))<=4 and 2*v[2]<sum(v) else k

def responses(k,h,v):
    return [capacity(k,h,v)]+[capacity(k,tuple(h)+(a,),advance(v,likelihood(k,h,a))) for a in range(4)]

def extended(k,h):
    def result(word):
        u=h+list(word)
        return capacity(k,u,feed(k,u))
    return tuple(result(w) for n in range(2 if D==5 else 3) for w in product(range(4),repeat=n))

def viable(rows,mem):
    bits=65535
    for a,v in mem.items():
        for i,r in enumerate(rows):
            if r[a]!=v:bits &= ~(1<<i)
    return bits

def scores(rows,mask):
    s=[0]*D
    for i in range(16):
        if mask>>i&1:
            for j in range(i):
                if mask>>j&1:
                    for a in range(D):s[a]+=rows[i][a]!=rows[j][a]
    return s

def compact(rows,mem):
    for a in range(D):
        if a in mem and all(r[a]==mem[a] or any(r[b]!=v for b,v in mem.items() if b!=a) for r in rows):
            del mem[a]

def choose(rows,mask):
    return next((a for a,v in sorted(enumerate(scores(rows,mask)),key=lambda z:-z[1]) if v),None)

def check(v):
    if not v:raise ValueError('R85CC failed invariant')

def answer(rows,mask):
    values={r for i,r in enumerate(rows) if mask>>i&1}
    return next(iter(values)) if len(values)==1 else None

def probe(rows,own,message,mode,t,order):
    if answer(rows,own) is not None:return None
    if mode=='fixed':return t
    if mode=='frozen':return order[t]
    return choose(rows,message)

def tick():return cpu(),wall()
def charge(key,start):
    for j,x in enumerate(tick()):cost[key][j]+=x-start[j]

def trial(rows,mode):
    start=tick()
    mem=[{} for _ in rows]
    history=[[] for _ in rows]
    masks=[65535]*16
    before=[0]*16
    prior=[set() for _ in rows]
    order=sorted(range(D),key=lambda a:-scores(rows,65535)[a]) if mode=='frozen' else []
    charge(mode,start)
    stats=Counter(false=0,deleted=0,probes=0,distinct=0,records=0,branched=0)
    for t in range(2*D if mode=='cut' else D):
        start=tick()
        msgs=masks[1:]+masks[:1] if mode=='cut' and t<D else list(masks) if mode=='sham' else masks
        actions=[probe(rows,m,q,mode,t,order) for m,q in zip(masks,msgs)]
        new=[]
        for i,(m,a) in enumerate(zip(mem,actions)):
            if a is not None:
                m[a]=rows[i][a]
                if mode!='keep':compact(rows,m)
            new.append(viable(rows,m))
        charge(mode if t<D else 'recovery',start)
        start=tick()
        check(sorted(msgs)==sorted(masks))
        for i,(a,m,mask) in enumerate(zip(actions,mem,new)):
            if a is not None:history[i].append(a)
            expected={b:rows[i][b] for b in history[i]}
            check(mask>>i&1 and mask==viable(rows,expected))
            if mode!='keep':
                for b in m:check(viable(rows,{u:v for u,v in m.items() if u!=b})!=mask)
            if t<D:
                stats['records']+=len(m)
                stats['probes']+=a is not None
                stats['deleted']+=before[i]+int(a is not None and a not in prior[i])-len(m)
            got=answer(rows,mask)
            check(got is None or got==rows[i])
            stats['hold'+str(t+1)]+=got is None
            if t==D-1 and mode!='cut' or t==2*D-1:check(got is not None)
        before=list(map(len,mem))
        prior=list(map(set,mem))
        if 0<t<D and len(set(actions)-{None})>1:stats['branched']+=1
        masks=new
        if t==2:third=list(new)
        if t==D-1:
            stats['distinct']=sum(len(set(h)) for h in history)
            paths=[tuple(h) for h in history]
            summary=list(masks)
        charge('audit',start)
    return stats,paths,summary,third

arms=['intact','sham','keep','cut','frozen','fixed']
data={}
cost={a:[0,0] for a in arms+['prep','audit','recovery']}
for k,L,D in product((9,13),(2,4),(5,21)):
    totals={a:Counter() for a in arms}
    panels=0
    witnesses=dict(branch=None,loss=None,current=None)
    digest=hashlib.sha256()
    for tail in product(range(4),repeat=L):
        start=tick()
        rows=[]
        for p in product(range(4),repeat=2):
            h=list(p*3+tail)
            rows.append(extended(k,h))
        charge('prep',start)
        out={a:trial(rows,a) for a in arms}
        start=tick()
        check(out['intact']==out['sham'] and out['intact'][1:]==out['keep'][1:])
        for a in arms:totals[a].update(out[a][0])
        for i,r in enumerate(rows):
            if witnesses['current'] is None:
                for j in range(i):
                    if r[0]==rows[j][0] and r!=rows[j]:
                        witnesses['current']=[tail,j,i,rows[j],r]
                        break
            if witnesses['loss'] is None:
                def unresolved(arm):
                    return answer(rows,out[arm][3][i]) is None
                if unresolved('cut') and not unresolved('intact'):
                    witnesses['loss']=[tail,i,out['intact'][1][i],out['cut'][1][i]]
        panels+=bool(out['intact'][0]['branched'])
        if out['intact'][0]['branched'] and witnesses['branch'] is None:
            witnesses['branch']=[tail,out['intact'][1]]
        digest.update(json.dumps([tail,rows,out],sort_keys=True).encode())
        charge('audit',start)
    data[f"{k}-{L}-{D}"]=dict(panels=panels,arms=totals,examples=witnesses,trace=digest.hexdigest())
with open(sys.argv[1],'w') as f:json.dump(cost,f,sort_keys=True)
print(json.dumps(data,sort_keys=True))
