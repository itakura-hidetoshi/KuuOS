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

def safe(record,new):
    items=[(j,v[0]) for j,v in enumerate(record) if v is not None]
    def plan(d,t):
        probe=abs(d)>=2 and t==3
        return (int(d<0)-int(d>0),3 if probe or abs(d)<2 else 1 if d>0 else 2,probe)
    for n,(pos,x) in enumerate(items):
        before=sum(v for _,v in items[n:])+new
        after=before-x
        for t in range(pos+1):
            for seq in product([-1,0,1],repeat=t):
                a,b=before+sum(seq),after+sum(seq)
                if plan(a,t)!=plan(b,t) or not a or not b:return n,before
    return len(items),new

def exhaustive():
    hist=[0]*5
    digest=sha256()
    for word in product([None,(1,0),(-1,0),(0,1),(0,-1)],repeat=4):
        for d in range(-4,5):
            n,end=safe(word,d)
            hist[n]+=1
            digest.update(str((word,d,n,end)).encode())
    return [hist,digest.hexdigest()]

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
    def same_actions(h,u,v):
        for seq in product((-1,0,1),repeat=h):
            def action(d):
                d+=sum(seq)
                g=int(d<0)-int(d>0)
                probe=abs(d)>=2 and h==3
                return (g,3 if abs(d)<2 or probe else 1 if g<0 else 2,probe)
            if action(u)!=action(v):return False
        return True
    valid=[m for m in ok if all(same_actions(h,a[0],b[0]) for h,(a,b) in enumerate(zip(masks[F],masks[m])))]
    def order(m):return len(m),sum(1<<old.index(k) for k in m)
    n,_=safe([stat(past.get(k)) for k in range(28,32)],sum(stat(past[k])[0] for k in range(32,36) if k in past))
    reduced=frozenset(old[n:])
    if reduced not in valid:raise ValueError('not admissible')
    return [F,F,min(valid,key=order),reduced]

def stat(rec):
    if rec is None:return None
    l,r,y,_=rec
    return (int(l==y)-int(r==y),int(l==r)*(1 if l==y else -1))

def verify(e):
    digest=sha256()
    gates,transfer=sha256(),sha256()
    quotas={'slack':(5,5,5),'pulse':(5,1,5),'onset':(5,5,1),'sustained':(1,1,1),
            'recovery':(1,1,2),'inflow':(3,2,1),'cpu':(5,5,5),'both':(1,1,1)}
    metrics={mode+name:[0]*5 for name in quotas for mode in 'THP'}
    rows={a:[0]*6 for a in 'FDCI'}
    witness=None
    for seed in range(64):
        raw=shake_256(b'R85AJ-v1-%d'%seed).digest(512)
        for i in range(4):
          for arm in 'FDCI':
            memory={}
            states=[(-1,-1,0)]*2
            false=set()
            path=[]
            cost=0
            for t in range(48):
                if t==32:
                    states=[(-1,-1,0)]*2
                    false.clear()
                if t==36:
                    old=[k for k in range(28,32) if k in memory]
                    if arm=='F':choices=prospective(memory,old)
                    kept=choices['FDCI'.index(arm)]
                    if arm=='F':
                        n=len(old)
                        for name,(a,b,c) in quotas.items():
                            for mode,on in zip('THP',[n>c,n>c or n==c and (n>b or n==b and n>a),n>max(b,c)]):
                                fire=int(on and name not in {'cpu','both'})
                                pick=choices[3*fire]
                                items=[(j+1,stat(memory[j])) for j in sorted(pick)]
                                excess=max(len(items)-c,0)
                                vals=[fire,len(items),len(pack(items)),excess,int(excess!=0)]
                                gates.update(pack(vals))
                                key=mode+name
                                metrics[key]=[x+y for x,y in zip(metrics[key],vals)]
                        hand=choices[3 if n>1 else 0]
                        frozen=[(k+1,stat(memory.get(k))) for k in range(28,36) if k>=32 or k in hand]
                        transfer.update(sha256(pack([frozen,states])).digest())
                    m=sum(1<<old.index(k) for k in kept)
                    saved=[(k+1,stat(memory[k])) for k in sorted(kept)]
                    memory={k:r for k,r in memory.items() if k>=32 or k in kept}
                v=[0]*8
                prior=[memory[k][:3] for k in range(t-8,t) if k in memory]
                delta=sum((l==y)-(r==y) for l,r,y in prior)
                g=int(delta<0)-int(delta>0)
                mask=3 if 32<=t<36 or abs(delta)<2 or t%4==3 else 1 if g==-1 else 2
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
                    p=probability(g,l,r,tuple(a==c for a,b,c in prior if a==b))
                    cost+=round((3*(p-x)**2+(p-1+x)**2)*250000000000)
                    reads=[(j,k,b) for j in range(2) for k,b in calls[j]]
                    rec=((g,mask,int(abs(delta)>=2 and audit)),reads,incoming,stat(memory.get(t)),
                         (p.numerator,p.denominator),states.copy())
                    active=[(k+1,stat(memory.get(k))) for k in range(t-8,t+1)] if t>=40 else None
                    path.append((rec,active))
            digest.update(str((m,saved,path)).encode())
            if arm=='F':base=path
            if path!=base:raise ValueError((seed,i,arm))
            totals=[len(saved),len(pack(saved)),sum(len(r[1]) for r,_ in path),
                    sum(r[0][1] in (1,2) for r,_ in path),sum(r[0][2] for r,_ in path),cost]
            rows[arm]=list(map(sum,zip(rows[arm],totals)))
    return dict(rows=rows,metrics=metrics,trace=digest.hexdigest(),gates=gates.hexdigest(),
                transfer=transfer.hexdigest(),errors=[])

def pack(x):return json.dumps(x,separators=(',',':')).encode()

obj=json.load(open(sys.argv[1]))
ids=[]
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    result=verify(e)
    actual=obj['results'].pop(e)
    if actual!=result:raise ValueError((e,[k for k in result if actual.get(k)!=result[k]]))
    ids.append(result['transfer'])
    print(e,result['trace'])
if obj['results'] or obj['fixture']['component']!=sha256(pack(ids)).hexdigest():raise ValueError('binding')
if obj['fixture']['events'][-2:]!=[['GRAVE','GRAVE'],['LEASE','old_ingress_closed']]:raise ValueError('fixture')
