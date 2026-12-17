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
        raw=shake_256(b'R85AV-v1-%d'%seed).digest(512)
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

from itertools import product
@cache
def schedule(bits,a):
    # Enumerate opportunities directly. Only sleeping ticks 2 and 5 can
    # introduce an off-calendar attempt; 3 and 6 precede mandatory ticks.
    # Symmetric hypotheses: after one pair G predicts repetition
    # of X1. With two pairs, disagreement is a tie; agreement
    # predicts repetition of X4. These anchors are always one.
    signal={'O':0,'P':0,'N':bits,'S':bits,'I':255-bits,
            'L':(bits<<1)&255,'G':bits}[a]
    base=85 if a=='O' else 201
    possible=base if a=='G' else base|((signal & 18)<<1)
    slots=[1<<i for i in range(8) if possible&(1<<i)][:4]
    end=next((x for x in slots if x&bits==0),0)
    taken=sum(x for x in slots if not end or x<=end)
    inside=(1<<taken.bit_length())-1
    asleep=(inside^taken) if a not in 'OP' else 0
    if a in 'SG':asleep&=18
    count=taken.bit_count()
    t=end.bit_length()
    return [t,count,11*count,0,t-1 if t else 8,2*count,
            asleep.bit_count(),(asleep&(bits if a=="I" else signal)).bit_count(),(taken&~base).bit_count(),taken]

from math import lcm
def independent():
    h=sha256()
    reads=[0,0]
    for _ in range(256):
        for b in range(256):
            for j,a in enumerate('NS'):
                row=schedule(b,a)
                h.update(bytes(row))
                reads[j]+=row[6]
    return [65536,*reads,h.hexdigest()]

def replay():
    ledger={}
    h=sha256()
    for law in ['111','222','333','131','313']:
        for seed in range(64):
            buf=shake_256(b'R85AV-learn-%d'%seed).digest(96*8)
            for a in 'RCHBT':
                p=[Q(1,3)]*3
                inactive=set()
                for i in range(96):
                    section=i//32
                    src=buf[i*8:8*i+8]
                    seq=list(accumulate([src[0]%2]+[int(z&3>=int(law[section])) for z in src[1:]],lambda x,y:x^y))
                    bits=int(''.join(map(str,seq[::-1])),2)
                    m='P' if p[0]==p[2] else 'S' if p[0]>p[2] else 'I'
                    info=schedule(bits,m)
                    tick=info[0]
                    w=(sum(seq[:tick])%4,1,2,3)
                    v,mask=vote(w,use(w),2,1,1,'-','X') if tick else (2,0)
                    n=seq[0]
                    y=n*seq[1]
                    pred=Q(1,2)+(p[2]-p[0])/4
                    loss=n*round(10**9*(pred-y)**2)
                    listen=n+int(m!='P' and (tick or 9)>5)
                    eligible=int(n and a!='R' and (a!='B' or tick in range(1,5)))
                    if eligible:
                        p=[x*z for x,z in zip(p,[1,2,3] if y else [3,2,1])]
                        p=[x/sum(p) for x in p]
                    if a in 'HB':p=[Q(7,8)*x+Q(1,24) for x in p]
                    if a=='T':
                        p=[x if x>=Q(1,16) else Q(0) for x in p]
                        p=[x/sum(p) for x in p]
                    low={j for j,x in enumerate(p) if x<Q(1,16)}
                    high={j for j,x in enumerate(p) if x>=Q(1,2)}
                    flags=[int(j in group) for group in (low-inactive,high&inactive) for j in range(3)]
                    inactive=(inactive|low)-high
                    scale=lcm(*(x.denominator for x in p))
                    integers=[int(scale*x) for x in p]
                    row=[1,n,y,loss,int(not tick),info[4],info[1],listen,int(v==1),int(v==2),
                         mask.bit_count(),eligible,eligible*y,int(m=='S'),int(m=='I'),*flags]
                    key=law+str(section)+a
                    ledger[key]=list(map(sum,zip(ledger.get(key,[0]*len(row)),row)))
                    h.update(str([bits,tick,mask,*row,*integers]).encode())
    return [ledger,h.hexdigest()]

def audit_paths(pairs,trace,calls,loss):
    h=sha256()
    names='slack pulse late sustained recovery oscillation inflow cpu'.split()
    ticks=[(5,5),(5,5),(1,1),(1,1),(5,5),(5,1),(1,1),(1,1)]
    rows={k:{f:{a:[0]*9 for a in 'OPNILSG'} for f in layout} for k in names}
    for idx,(n,pruned) in enumerate(pairs):
        for k,(x,y) in zip(names,ticks):
            for f in layout:
                for a in 'OPNILSG':
                    tick=schedule(9,a)[0]
                    now=prev(layout[f]) if tick < 4 else layout[f]
                    ans=vote(now,use(now),n,x,y,'-','X') if k!='cpu' else (0,0)
                    mask=pruned if ans[0]==1 else 2**n-1
                    kept=bin(mask).count('1')
                    vals=metrics(ans,int(k!='cpu' and n>x and n>y))+[n-kept,max(0,kept-x)]
                    h.update(bytes([ans[0],ans[1],mask]+vals))
                    rows[k][f][a]=list(map(sum,zip(rows[k][f][a],vals)))
    return [trace,h.hexdigest(),calls,loss,rows]

obj=json.load(open(sys.argv[1]))
if obj['learn']!=replay():raise ValueError('learning')
if obj['trials']!=independent():raise ValueError('domain')
for e in 'none A AB ABC persistent rotate switch longAB'.split():
    expected=verify(e)
    actual=obj['results'].pop(e)
    if expected!=actual:raise ValueError((e,[j for j in range(5) if expected[j]!=actual[j]]))
    print(e,*expected[:2])
if obj['results']:raise ValueError('extra')
