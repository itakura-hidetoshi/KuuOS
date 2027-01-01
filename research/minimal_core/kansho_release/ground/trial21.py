"""Kansho V21. Fixed budget, fresh length-16 histories. Copyright Hidetoshi Itakura."""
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

def layer(parents,seen):
    return sorted({move(x,gate(x),i) for x in parents for i in (0,1)}-seen)

def signature(x,j=1):
    z=gate(x)
    v=z<<(j-1)
    if j<512:
        l=move(x,z,0)
        r=move(x,z,1)
        v |= signature(l,2*j) | signature(r,2*j+1)
    return v

def choose(rows):
    # Start with all 15 queries of length <=3. Maximize new separated pairs.
    picks=list(range(15))+[852,740,281,996,724,916,153,484]
    vals=[x&sum(1<<j for j in picks) for x in rows]
    for _ in range(8):
        groups={}
        for i,v in enumerate(vals):
            groups[v]=groups.get(v,0)|(1<<i)
        blocks=[(m,m.bit_count()) for m in groups.values() if m.bit_count()>1]
        def gain(j):
            col=columns[j]
            return sum(k*(n-k) for m,n in blocks for k in [(col&m).bit_count()])
        best=max((gain(j),-j) for j in range(15,1023) if j not in picks)
        bit=-best[1]
        picks.append(bit)
        vals=[v|(x&(1<<bit)) for x,v in zip(rows,vals)]
    return picks

root=(1,1,1,0)
seen={root}
front=[root]
for d in range(1,17):
    front=layer(front,seen)
    if d==16: old=sorted(seen)
    seen.update(front)
train=[signature(x) for x in old+front]
columns=[sum(1<<i for i,x in enumerate(train) if (x>>j)&1) for j in range(1023)]
before=choose(train[:len(old)])
after=choose(train)
prior=list(range(15))+[852,740,281,996,724,916,153,484]
# Keep the V20 prefix intact in both arms.
assert before[:23]==prior
plan=json.dumps([before,after])
digest=sha256(plan.encode()).hexdigest()
print('FROZEN',digest,plan,flush=True)
test=layer(front,seen)
assert not seen.intersection(test)
rows=[signature(x) for x in test]
def collisions(ids):
    mask=sum(1<<j for j in ids)
    return sum(n*(n-1)//2 for n in Counter(x&mask for x in rows).values())
a,b,ab,full=map(collisions,[before,after,set(before+after),range(1023)])
print(json.dumps(dict(train15=len(old),extra16=len(front),fresh17=len(test),
    digest=digest,before=before,after=after,before_collisions=a,after_collisions=b,
    prior_collisions=collisions(prior),both=ab,all_collisions=full,gained=a-ab,lost=b-ab,
    fallback_calls=near,min_abs_margin=margin),sort_keys=True))
