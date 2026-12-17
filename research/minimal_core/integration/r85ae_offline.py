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

def verify(e):
    digest=sha256()
    groups={k:[0]*8 for k in ['hold','fade','reuse']}
    sizes=[]
    count=0
    attempts=[0,0]
    scores=[0]*3
    paired=[0]*3
    for seed in range(64):
        raw=shake_256(b'R85AE-v1-%d'%seed).digest(512)
        control=policy=0
        for i in range(4):
            memory={}
            states=[(-1,-1,0)]*2
            false=set()
            losses=[]
            for t in range(40):
                if t==32:
                    states=[(-1,-1,0)]*2
                    false.clear()
                    buf=[]
                    for k,(l,r,y,_) in memory.items():
                        if k<24:continue
                        buf.append([k+1,[int(l==y)-int(r==y),int(l==r)*(1 if l==y else -1)]])
                    data=json.dumps(buf,separators=(',',':')).encode()
                    sizes.append(len(data))
                    count+=len(buf)
                    digest.update(data)
                if t==36:
                    live=[k for k in memory if 28<=k<32]
                    state='hold'
                    if live and all(k in memory for k in range(32,36)):
                        ranks=[sum(n-f for n,f in losses[j:j+2]) for j in [0,2]]
                        if all(x>0 for x in ranks):state='reuse'
                        if all(x<0 for x in ranks):state='fade'
                    digest.update(state.encode())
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
                if t>=32:
                    attempts[int(t>=36)]+=v[1]
                    preds=[]
                    for start in (max(t-8,32),t-8):
                        records=[memory[k][:3] for k in range(start,t) if k in memory]
                        score=sum((x==c)-(b==c) for x,b,c in records)
                        gate=int(score<0)-int(score>0)
                        preds.append(probability(gate,l,r,tuple(x==c for x,b,c in records if x==b)))
                y=(raw[t*8+(i+3)%4]%2+int(raw[t*8+i+4]%4==0))%2
                if None not in incoming:memory[t]=(l,r,y,incorrect)
                if t>=32:
                    losses.append(tuple(loss(p,y) for p in preds))
                    digest.update(str((calls,incoming,[(p.numerator,p.denominator) for p in preds],y)).encode())
            n,f=map(sum,zip(*losses[4:]))
            pick=f if state=='reuse' else n
            policy+=pick
            control+=n
            scores=[scores[0]+n,scores[1]+f,scores[2]+pick]
            group=groups[state]
            for j,value in enumerate([1,len(live),sum(memory[k][3] for k in live),f<n,f==n,f>n,n,f]):
                group[j]+=value
        paired[0 if policy<control else 1 if policy==control else 2]+=1
    return [groups,scores,paired,[sum(sizes),max(sizes),count,*attempts],digest.hexdigest()]

obj=json.load(open(sys.argv[1]))
parent=json.load(open(sys.argv[2]))['results']['switch']
if obj.pop('replay')!={a:parent[a][2] for a in ['FK','SR']}:raise ValueError('AD')
results=obj.pop('results')
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    if results.pop(e)!=verify(e):raise ValueError(e)
    print(e,'verified')
if results or obj:raise ValueError('extra')
