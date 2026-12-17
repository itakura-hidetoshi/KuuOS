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

def verify(e):
    digest=sha256()
    counts=[0]*4
    edges=[[0]*8,[0]*8]
    witness=[None,None]
    minimum=[0]*6
    exact=[0]*5
    totals=[0]*4
    count=0
    for seed in range(64):
        raw=shake_256(b'R85AF-v1-%d'%seed).digest(512)
        for i in range(4):
            memory={}
            states=[(-1,-1,0)]*2
            false=set()
            timeline=[]
            for t in range(40):
                if t==32:
                    states=[(-1,-1,0)]*2
                    false.clear()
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
            count+=len(paths)
            totals=[a+b for a,b in zip(totals,[risk[empty],risk[allset],actual[empty],actual[allset]])]
            counts[(empty in good)*2+(allset in good)]+=1
            minimum[min(map(len,good),default=5)]+=1
            exact[min(len(k) for k in traces if [r[:2] for r in traces[k]]==[r[:2] for r in traces[allset]])]+=1
            for k in old:
                idx=int(memory[k][3])
                row=edges[idx]
                ablated=allset-{k}
                ranks=[]
                for values in [risk,actual]:
                    a,b=values[allset],values[ablated]
                    ranks.append(0 if a<b else 2 if a>b else 1)
                row[ranks[0]]+=1
                row[3+ranks[1]]+=1
                row[6]+=set(ranks)=={0,2}
                gains=[risk[s]-risk[s|{k}] for s in traces if k not in s]
                row[7]+=any(g>0 for g in gains) and any(g<0 for g in gains)
                if ranks[0]==2*(1-idx) and witness[idx] is None:
                    witness[idx]=[seed,i,k+1,times,traces[allset],traces[ablated]]
    return dict(count=count,risk=totals,pass_table=counts,minimum=minimum,exact=exact,edges=edges,witness=witness,sha256=digest.hexdigest())

obj=json.load(open(sys.argv[1]))
parent=json.load(open(sys.argv[2]))['results']
if obj.pop('replay')!={k:parent[k][-1] for k in ['switch','longAB']}:raise ValueError('AE')
results=obj.pop('results')
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    if json.loads(json.dumps(verify(e)))!=results.pop(e):raise ValueError(e)
    print(e,'verified')
if results or obj:raise ValueError('extra')
