"""Independent bitset matching and masked-window forecast replay."""
import sys,json
from pathlib import Path
from hashlib import shake_256,sha256
sys.path.insert(0,str(Path(__file__).resolve().parent))
# Pure helpers from R85Z offline, blob 70bdcd7040a329b9a94862fb86cb02a9830ce9d9
from fractions import Fraction as Q
from functools import cache
from math import prod
import json,sys

@cache
def probability(g,l,r,hits):
    if g:
        bit=l if g<0 else r
        return Q(1,2) if bit is None else Q(1+2*bit,4)
    if l is None or r is None or l!=r:return Q(1,2)
    w=[prod(p if b else 4-p for b in hits) for p in range(1,4)]
    q=sum(j*v for j,v in enumerate(w,1))/Q(4*sum(w))
    return q if l else 1-q

@cache
def loss(p,y):return round((p-y)**2*10**12)

# Offline verification. Exhaustive lookup of all partially disclosed triples.
from itertools import product
lookup={}
for r in product((None,0,1),repeat=3):
    choices=[v for v in (0,1) if sum(z==v for z in r)>1]
    lookup[r]=choices[0] if choices else None

def faults(e,t):
    if t<24 or t>=32 and e!='persistent':return ''
    if e=='rotate':return 'ABC'[t%3]
    if e in ('persistent','missing'):return 'A'
    return e if e in ('A','B','C','AB','ABC') else ''

from itertools import combinations,accumulate

@cache
def outputs(d,a,b):
    gate=int(d<0)-int(d>0)
    return tuple(probability(gate,l,r,(True,)*a+(False,)*b) for l,r in product([0,1,None],repeat=2))

@cache
def matches(h,A,B):
    if A==B:return True
    for seq in product([(1,0,0),(-1,0,0),(0,1,0),(0,0,1),(0,0,0)],repeat=h):
        inc=[sum(update[k] for update in seq) for k in range(3)]
        if outputs(*(x+y for x,y in zip(A,inc)))!=outputs(*(x+y for x,y in zip(B,inc))):return False
    return True

def prospective(past,old):
    masks={}
    for n in range(len(old)+1):
        for subset in combinations(old,n):
            summary=[]
            for h in range(4):
                data=[past[k][:3] for k in range(28+h,36) if k in past and (k>=32 or k in subset)]
                summary.append((sum((l==y)-(r==y) for l,r,y in data),
                                sum(l==r==y for l,r,y in data),sum(l==r!=y for l,r,y in data)))
            masks[frozenset(subset)]=summary
    F=frozenset(old)
    ok={m for m,v in masks.items() if all(matches(h,x,y) for h,(x,y) in enumerate(zip(v,masks[F])))}
    B=frozenset(k for k in old if F-{k} not in ok)
    G=F
    for k in old:
        if G-{k} in ok:G=G-{k}
    def code(s):return sum(2**old.index(k) for k in s)
    M=min(ok,key=lambda s:(len(s),code(s)))
    selected=[F,B,G,M]
    return [m in ok for m in sorted(masks,key=code)],list(map(code,selected)),selected

def verify(e):
    digest=sha256()
    pairs=[0]*4
    examples=[None]*4
    arms=[[0]*8 for _ in range(4)]
    hindsight=count=0
    for seed in range(64):
        raw=shake_256(b'R85AG-v1-%d'%seed).digest(512)
        for i in range(4):
            memory={}
            states=[(-1,-1,0)]*2
            false=set()
            timeline=[]
            for t in range(40):
                if t==32:
                    states=[(-1,-1,0)]*2
                    false.clear()
                if t==36:eq,picks,chosen=prospective(memory,[k for k in range(28,32) if k in memory])
                v=[0]*8
                prior=[memory[k][:3] for k in range(t-8,t) if k in memory]
                delta=sum((l==y)-(r==y) for l,r,y in prior)
                g=int(delta<0)-int(delta>0)
                mask=3 if t>=32 or abs(delta)<2 or t%4==3 else 1 if g==-1 else 2
                incoming=[None,None]
                calls=[[],[]]
                bad=faults(e,t)
                if e in ['switch','longAB']:
                    bad='AB' if t in range(24,32) else ('A' if e=='switch' else 'AB') if t in range(32,40) else ''
                audit=t%4==3
                incorrect=False
                tags={'S','U'}
                for j in range(2):
                    if not (mask>>j&1):continue
                    expected=raw[t*8+(i+2*j+3)%4]&1
                    reports=[expected^int(name in bad) for name in 'ABC']
                    q,prev,passed=states[j]
                    if q>=0:request=[k for k in range(3) if audit or k!=q]
                    elif audit or reports[0]!=reports[1]:request=[0,1,2]
                    else:request=[0,1]
                    calls[j]=[(k,reports[k]) for k in request]
                    if len(request)<3:tags.discard('U')
                    if len({reports[k] for k in request})>1:tags.clear()
                    v[1]+=len(request)
                    inputs=tuple(reports[k] if k in request and k!=q else None for k in range(3))
                    accepted=lookup[inputs]
                    if q<0:
                        suspect=-1
                        if len(request)==3 and len(set(reports))==2:
                            suspect=next(k for k,x in enumerate(reports) if reports.count(x)==1)
                        if suspect>=0 and prev==suspect:
                            states[j]=(suspect,-1,0)
                            v[4]+=1
                            if 'ABC'[suspect] not in bad:
                                v[5]+=1
                                false.add(j)
                        else:states[j]=(-1,suspect,0)
                    elif audit:
                        success=reports[0]==reports[1]==reports[2]
                        if success and passed:
                            states[j]=(-1,-1,0)
                            false.discard(j)
                            v[7]+=1
                        else:states[j]=(q,-1,int(success))
                    incoming[j]=accepted
                    v[2]+=accepted==None
                    if accepted!=None and accepted!=expected:
                        incorrect=True
                        v[3]+=1
                v[6]+=sum(q>=0 for q,_,_ in states)
                l,r=incoming
                x=raw[t*8+(i+3)%4]%2
                y=(x+int(raw[t*8+i+4]%4==0))%2
                if None not in incoming:memory[t]=(l,r,y,incorrect)
                if t>=36:
                    timeline.append((l,r,x,y))
                    digest.update(str((incoming,y,x)).encode())
            old=[k for k in range(28,32) if k in memory]
            allset=frozenset(old)
            empty=frozenset()
            traces={}
            risk={}
            actual={}
            good=set()
            for n in range(len(old)+1):
                for subset in combinations(old,n):
                    key=frozenset(subset)
                    path=[]
                    for t,(l,r,x,y) in enumerate(timeline,36):
                        data=[memory[k] for k in range(t-8,t) if k in memory and (k>=32 or k in key)]
                        diff=sum((a==c)-(b==c) for a,b,c,_ in data)
                        p=probability(int(diff<0)-int(diff>0),l,r,tuple(a==c for a,b,c,_ in data if a==b))
                        expect=round((3*(p-x)**2+(p-(1-x))**2)*250000000000)
                        path.append((p.numerator,p.denominator,expect,loss(p,y)))
                    traces[key]=path
                    risk[key]=sum(r[2] for r in path)
                    actual[key]=sum(r[3] for r in path)
                    if max(accumulate(r[2]-250000000000 for r in path))<0:good.add(key)
            paths=[traces[key] for key in sorted(traces,key=lambda ks:sum(2**old.index(k) for k in ks))]
            times=[k+1 for k in old]
            digest.update(str((times,[int(memory[k][3]) for k in old],paths)).encode())
            digest.update(str((eq,picks)).encode())
            count+=len(paths)
            hindsight+=min(len(m) for m in traces if traces[m]==traces[allset])
            for a,b in combinations(old,2):
                pairs[0]+=1
                single=[allset-{j} in good for j in (a,b)]
                together=allset-{a,b} in good
                kind=None
                if allset in good and not together:
                    if all(single):kind=0
                    elif not any(single):kind=1
                if allset not in good and not any(single) and together:kind=2
                if kind is not None:
                    pairs[kind+1]+=1
                    if examples[kind] is None:examples[kind]=[seed,i,times,a+1,b+1]
            for j,m in enumerate(chosen):
                r=arms[j]
                r[0]+=len(m)
                r[1]+=sum(k-27 for k in m)
                r[2]+=not eq[picks[j]]
                r[3]+=traces[m]!=traces[allset]
                r[4]+=(m in good)!=(allset in good)
                r[5]+=m in good
                r[6]+=risk[m]
                r[7]+=m!=allset
                if j==1 and not eq[picks[j]] and examples[3] is None:
                    examples[3]=[seed,i,times,picks[j],eq,traces[allset],traces[m]]
    return dict(pairs=pairs,examples=examples,arms=arms,subsets=count,hindsight=hindsight,sha256=digest.hexdigest())

obj=json.load(open(sys.argv[1]))
parent=json.load(open(sys.argv[2]))['results']
if obj.pop('replay')!={k:parent[k]['sha256'] for k in ['none','switch']}:raise ValueError('AF')
results=obj.pop('results')
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    if json.loads(json.dumps(verify(e)))!=results.pop(e):raise ValueError(e)
    print(e,'verified')
if results or obj:raise ValueError('extra')
