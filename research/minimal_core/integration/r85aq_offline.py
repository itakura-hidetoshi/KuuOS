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
    pairs=[]
    calls_total=loss_total=0
    for seed in range(64):
        raw=shake_256(b'R85AQ-v1-%d'%seed).digest(512)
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
                    if arm=='F':pairs.append((len(old),sum(2**old.index(x) for x in choices[3])))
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
            if arm=='F':
                calls_total+=sum(len(r[1]) for r,_ in path)
                loss_total+=cost
    return audit_paths(pairs,digest.hexdigest(),calls_total,loss_total)

layout=dict(split=(0,1,2,3),shared=(0,0,1,2),triple=(0,0,0,1),hidden=(0,0,1,2),unknown=(0,0,1,2),global_all=(0,0,0,0))
def vote(w,s,n,x,y,i,j):
    if n<=1:return 0,0
    mask=0
    yes=0
    for t,(q,f) in enumerate(((x,i),(y,j))):
        votes=[]
        for r in s:
            root='XYZW'[w[r]]
            if root.lower()==f:v=-1
            elif root==f:v=int((5 if q==1 else 1)<n)
            else:v=int(q<n)
            votes.append(v)
        if len(votes)==3 and votes[0]==votes[1]!=-1:votes.pop()
        mask+=sum(1<<(2*r+t) for r in s[:len(votes)])
        if votes.count(0)>=2:return 0,mask
        yes+=votes.count(1)>=2
    return (1 if yes==2 else 2),mask

def metrics(ans,t):
    v,m=ans
    return [1,bin(m).count('1'),int(v==1),int((v,t)==(1,0)),int((v,t)==(0,1)),int(v==2),int((v,t)==(2,1))]

def use(state):
    return tuple(state.index(v) for v in dict.fromkeys(state))[:3]

def prev(w):return ((w[0]-1)%4,)+w[1:]

def independent():
    digest=sha256()
    ledger={}
    first={}
    maps=list(product(range(4),repeat=4))
    for old,w in product(maps,repeat=2):
        flags=[a!=b for a,b in zip(old,w)]
        k=sum(flags)
        for a,b in zip('LPAB',[0,0,1,2]):
            state=old if a=='L' else w
            calls={'L':[0]*4,'P':[3]*4,'A':[1+3*p for p in flags],'B':[2+3*p for p in flags]}[a]
            groups=b*len(set(old))
            refresh=a=='P' or (a!='L' and k>0)
            vals=[1,groups+3*refresh,groups+6*refresh,sum(calls),int(state!=w),
                  k if a!='L' else 0,int(k>0 and a!='L'),sum(calls)]
            digest.update(bytes(state+tuple(calls)+old+tuple(vals)))
            key=str(k)+a
            ledger[key]=list(map(sum,zip(ledger.get(key,[0]*8),vals)))
    faults={}
    for old in maps:
        changed=[w for w in maps if sum(x!=y for x,y in zip(old,w))==1]
        changed.sort(key=lambda w:(next(i for i in range(4) if w[i]!=old[i]),w))
        for w in [old]+changed:
            for a,b in zip('PAB',range(3)):
                clean=[b+3*int(not b or x!=y) for x,y in zip(old,w)]
                for i,n in enumerate(clean):
                    tests=list(product(('flip','erase'),range(n)))
                    if a=='B' and old[i]!=w[i]:tests.append(('double',0))
                    for mode,pos in tests:
                        cost=clean.copy()
                        state=list(w)
                        if pos<b:
                            if old[i]==w[i]:cost[i]+=3
                            elif mode=='double' or (b==1 and mode=='flip'):
                                state[i]=old[i]
                                cost[i]=b
                        else:
                            book=['110','101','011','000']
                            obs=list(book[w[i]])
                            j=pos-b
                            obs[j]='?' if mode=='erase' else str(1-int(obs[j]))
                            valid=[r for r,code in enumerate(book) if all(z in ('?',v) for z,v in zip(obs,code))]
                            state[i]=valid[0] if len(valid)==1 else -1
                        digest.update(bytes([r+1 for r in state]+cost))
                        wrong=tuple(state)!=w and -1 not in state
                        vals=[1,int(tuple(state)==w),int(-1 in state),int(wrong),sum(cost)]
                        key=a+mode
                        faults[key]=list(map(sum,zip(faults.get(key,[0]*5),vals)))
                        if wrong:first.setdefault(key,[old,w,i,pos,state])
    rows={a:[0]*7 for a in 'LPABCT'}
    for old in maps:
        w=((old[0]+1)%4,)+old[1:]
        later=((old[0]+2)%4,)+old[1:]
        for x,y,i,j in product((1,5),(1,5),'-XYZWxy','-XYZWxy'):
            t=int(max(x,y)<2)
            for a in rows:
                ans=vote(later if a=='T' else w,use(old if a in 'LC' else w),2,x,y,i,j)
                digest.update(bytes(ans))
                rows[a]=list(map(sum,zip(rows[a],metrics(ans,t))))
                if ans[0]<2 and ans[0]!=t:first.setdefault('gate'+a,[old,w,x,y,i,j,t,*ans])
    return json.loads(json.dumps([ledger,faults,rows,first,digest.hexdigest()]))
def audit_paths(pairs,trace,calls,loss):
    h=sha256()
    names='slack pulse late sustained recovery oscillation inflow cpu'.split()
    ticks=[(5,5),(5,5),(1,1),(1,1),(5,5),(5,1),(1,1),(1,1)]
    rows={k:{f:{a:[0]*9 for a in 'LPAB'} for f in layout} for k in names}
    for idx,(n,pruned) in enumerate(pairs):
        for k,(x,y) in zip(names,ticks):
            for f in layout:
                for a in 'LPAB':
                    ans=vote(layout[f],use(prev(layout[f]) if a=='L' else layout[f]),n,x,y,'-','X') if k!='cpu' else (0,0)
                    mask=pruned if ans[0]==1 else 2**n-1
                    kept=bin(mask).count('1')
                    vals=metrics(ans,int(k!='cpu' and n>x and n>y))+[n-kept,max(0,kept-x)]
                    h.update(bytes([ans[0],ans[1],mask]+vals))
                    rows[k][f][a]=list(map(sum,zip(rows[k][f][a],vals)))
    return [trace,h.hexdigest(),calls,loss,rows]

obj=json.load(open(sys.argv[1]))
if obj['trials']!=independent():raise ValueError('domain')
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    expected=verify(e)
    actual=obj['results'].pop(e)
    if expected!=actual:raise ValueError((e,[j for j in range(5) if expected[j]!=actual[j]]))
    print(e,*expected[:2])
if obj['results']:raise ValueError('extra')
