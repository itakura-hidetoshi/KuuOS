"""Kansho V22. Prefix refinement on the original gate. Copyright Hidetoshi Itakura."""
from collections import Counter
from hashlib import sha256
from math import gcd, log2
from decimal import Decimal as D, getcontext
import json
getcontext().prec = 55

def entropy(p):
    return -p*log2(p)-(1-p)*log2(1-p)

def slow(p):
    return -(p*p.ln()+(1-p)*(1-p).ln())/D(2).ln()

quarter = entropy(.25)
slowquarter = slow(D('.25'))
near = 0
margin = 1.
def gate(x):
    global near, margin
    a,b,c,k=x
    if k: return int(k==3)
    m=a+b+c
    p=(a+2*b+3*c)/(4*m)
    f=p+entropy(p)+(a+c)/m*(1-quarter)-1.6
    margin=min(margin,abs(f))
    if abs(f)<1e-9:
        near+=1
        t=D(a+2*b+3*c)/(4*m)
        y=t+slow(t)+D(a+c)/m*(1-slowquarter)-D('1.6')
        assert abs(y)>D('1e-48')
        return int(y>0)
    return int(f>0)

def move(x,z,i):
    a,b,c,k=x
    if z:
        a,b,c,k=(a,2*b,3*c,0) if i else (3*a,2*b,c,0)
    else: k+=1
    m=a+b+c
    a,b,c=21*a+m,21*b+m,21*c+m
    g=gcd(a,b,c)
    return (a//g,b//g,c//g,k)


from functools import lru_cache
from mpmath import iv
iv.dps=38
def checked(x):
    a,b,c,k=x
    if k:return int(k==3)
    m=iv.mpf(a+b+c)
    p=(a+2*b+3*c)/(4*m)
    def H(t):return -(t*iv.ln(t)+(1-t)*iv.ln(1-t))/iv.ln(2)
    y=p+H(p)+(a+c)/m*(1-H(iv.mpf(1)/4))-iv.mpf(8)/5
    assert y.a>0 or y.b<0
    return int(y.a>0)

root=(1,1,1,0)
states=[root]
names=['']
idx={root:0}
edges=[]
def grow(depth):
    for i in range(len(edges),10**9):
        if i>=len(states) or len(names[i])>=depth:break
        x=states[i]
        row=[]
        for b in (0,1):
            y=move(x,gate(x),b)
            if y not in idx:
                idx[y]=len(states)
                states.append(y)
                names.append(names[i]+str(b))
            row.append(idx[y])
        edges.append(row)

@lru_cache(maxsize=300000)
def ask(x,w):
    z=gate(x)
    return ask(move(x,z,int(w[0])),w[1:]) if w else z

def collisions(rows):
    return sum(n*(n-1)//2 for n in Counter(rows).values())

grow(17)
n=len(edges)
assert n==10160 and len(states)==17310
qs=['']
rows=[gate(x) for x in states]
records=[]
for step in range(120):
    first={}
    best=None
    for i in range(n):
        j=first.setdefault(rows[i],i)
        if i==j:continue
        for b in (0,1):
            d=rows[edges[i][b]]^rows[edges[j][b]]
            if d:
                k=(d&-d).bit_length()-1
                w=str(b)+qs[k]
                candidate=(len(w),w,i,j)
                if best is None or candidate<best:best=candidate
    if best is None:break
    _,w,i,j=best
    assert w not in qs and rows[i]==rows[j]
    prev=collisions(rows[:n])
    new=[r | (ask(x,w)<<len(qs)) for x,r in zip(states,rows)]
    assert new[i]!=new[j] and all(a==b%(1<<len(qs)) for a,b in zip(rows,new))
    assert collisions(new[:n])<prev
    records.append([names[i],names[j],w])
    qs.append(w)
    rows=new

digest=sha256(json.dumps(records).encode()).hexdigest()
print("FROZEN",len(records),digest,flush=True)
# Recheck actual witness histories and all previous answers by interval evaluation.
@lru_cache(None)
def state(w):
    if not w:return root
    x=state(w[:-1])
    return move(x,checked(x),int(w[-1]))
@lru_cache(None)
def read(w):return checked(state(w))
for i,(a,b,w) in enumerate(records):
    assert all(read(a+q)==read(b+q) for q in qs[:i+1])
    assert read(a+w)!=read(b+w)
print("WITNESSES",len(records),flush=True)
m=len(states)
grow(18)
test=states[m:]
assert not set(test).intersection(states[:m])
vals=[0]*len(test)
counts=[]
def observe(x,w):
    for b in w:x=move(x,gate(x),int(b))
    return gate(x)
for k,w in enumerate(qs):
    vals=[r|(observe(x,w)<<k) for x,r in zip(test,vals)]
    counts.append(collisions(vals))
assert all(a>=b for a,b in zip(counts,counts[1:]))
print(json.dumps(dict(depth18=len(test),max_query=max(map(len,qs)),
    train_classes=len(set(rows[:n])),test_classes=len(set(vals)),counts=counts,
    flat=sum(x==y for x,y in zip(counts,counts[1:])),digest=digest,
    samples=records[:2]+records[-2:],margin=margin)))

def measure(qs):
    vals=[0]*len(test)
    for k,w in enumerate(qs):
        for i,x in enumerate(test):
            for b in w:x=move(x,gate(x),int(b))
            vals[i]|=gate(x)<<k
    return len(set(vals)),collisions(vals)
prior=list(range(15))+[852,740,281,996,724,916,153,484,601,868,873,1009,340,468,699,937]
print('PRIOR31',measure([bin(i+1)[3:] for i in prior]),flush=True)
print('SHORT121',measure([bin(i+1)[3:] for i in range(121)]),flush=True)
