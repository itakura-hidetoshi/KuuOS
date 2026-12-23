"""R85CB. Exact CA histories and conditional reconstruction."""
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

def pairs(k,p,r):
    for tail in product(range(4),repeat=8):
        yield tail,feed(k,p+list(tail)),feed(k,r+list(tail))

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

def prepare(k,h):
    # Archive input as exact per-symbol likelihoods, never store posteriors.
    archive=[likelihood(k,h[:j],a) for j,a in enumerate(h)]
    def replay(m):
        a=b=c=d=1
        for i,j,l,r in archive:
            a*=i
            b*=j
            c*=l
            d*=r
            a,b,c,d=29*a+b+c+d,a+29*b+c+d,a+b+29*c+d,a+b+c+29*d
        return project(responses(k,h,[a,b,c,d]),m)
    return replay

def needs(d,m,table):return len(set(table))==2

def obstructions(hist):
    result=[[0]*32 for _ in range(32)]
    for d,n in hist.items():
        labels=[(0,)*5,tuple(map(int,format(d,'05b')[::-1]))]
        sizes=[len({project(v,m) for v in labels}) for m in range(32)]
        for b,size in enumerate(sizes):
            if size==1:
                for c,width in enumerate(sizes):
                    if width==2:result[b][c]+=n
    return result
contracts=(0,1,3,2,6,4,12,8,24,16,31,1,0)
indices={m:tuple(i for i in range(5) if m>>i&1) for m in range(32)}
def project(row,m):
    return tuple(row[i] for i in indices[m])

def restore(old,distinct,source,table,m):
    if not distinct:return None
    if old is not None:return old
    if source is None:return 'HOLD'
    return table.index(source(m))

def check(ok):
    if not ok:raise ValueError('R85CB disagreement')

def experiment(k):
    ps=[[0]*8,list(range(k-7,k))+[0]]
    phases={key:[0,0] for key in ['table','policy','full','audit']}
    def stamp():return cpu(),wall()
    def add(key,t):
        now=stamp()
        for i in range(2):phases[key][i]+=now[i]-t[i]
    hist=Counter()
    examples={}
    z=Counter()
    by=[Counter() for _ in contracts[1:]]
    t=stamp()
    for tail,x,y in pairs(k,*ps):
        rows=[responses(k,tail,v) for v in (x,y)]
        d=sum(1<<i for i in range(5) if rows[0][i]!=rows[1][i])
        hist[d]+=1
        if d not in examples:examples[d]=[tail,rows]
        tables=[[project(row,m) for row in rows] for m in contracts[1:]]
        sources=[prepare(k,p+list(tail)) for p in ps]
        add('table',t)
        for j,source in enumerate(sources):
            token=None
            t=stamp()
            trace=[]
            for pos,m in enumerate(contracts[1:]):
                table=tables[pos]
                distinct=needs(d,m,table)
                old=token
                token=restore(old,distinct,source,table,m)
                trace.append((old,token,table[token or 0]))
            add('policy',t)
            t=stamp()
            full=[source(m) for m in contracts[1:]]
            add('full',t)
            t=stamp()
            for pos,(old,token,observed) in enumerate(trace):
                table=tables[pos]
                truth=table[j]
                check(observed==truth==full[pos])
                check((token is not None)==(table[0]!=table[1]))
                c=by[pos]
                c['answers']+=len(truth)
                c['fixedBits']+=1
                c['bits']+=token is not None
                c['release']+=old is not None and token is None
                if token is not None and old is None:
                    c['restore']+=1
                    check(restore(old,True,None,table,contracts[pos+1])=='HOLD')
                    c['hold']+=1
                    c['wrongFirst']+=table[0]!=truth
            add('audit',t)
        t=stamp()
    check(sum(hist.values())==65536)
    matrix=obstructions(hist)
    for i,c in enumerate(by):
        z.update(c)
        check(c['restore']==2*matrix[contracts[i]][contracts[i+1]])
    add('audit',t)
    return dict(hist=hist,examples=examples,changes=matrix,steps=by,totals=z),phases

results={}
times={}
for k in (9,13):
    results[k],times[k]=experiment(k)
with open(sys.argv[1],'w') as f:json.dump(times,f,sort_keys=True)
print(json.dumps(results,sort_keys=True))
