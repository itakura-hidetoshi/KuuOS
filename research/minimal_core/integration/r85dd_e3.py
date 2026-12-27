"""Small finite controls; no identification of a site with the physical system."""
import itertools as it, json, sys
from pathlib import Path
from collections import Counter
reverse=sys.argv[1]=='independent'
def both(it):
    return reversed(list(it)) if reverse else it
def maps(n,m):
    return both(it.product(range(m), repeat=n))
z=Counter()
for f in both(it.permutations(range(5))):
    if f[0]!=1:continue
    z['motion']+=1
    if all(f[i]==i for i in (3,4)):z['overlap']+=1
    if all(f[i]==i for i in (2,3,4)):
        assert all(f[f[i]]==i for i in range(5))
        z['twoEndpoints']+=1
# Adjacent frame observations; missing shared pulse erases orientation.
def align(x,y):
    return None if None in (x,y) else int(x!=y)
for frame in both(it.permutations(range(3))):
    for p,q,r in maps(3,2):
        for i in range(3):
            def pulse(b):return frame[(i+1+b)%3]
            a,b,c=map(pulse,[p,q,r])
            assert align(align(a,b),align(b,c))==align(a,c)
            assert align(a,None)==None
            assert align(a,c)==int(p!=r)
            z['resync']+=1
# Effective descent for the full kernel pair vs diagonal-only cover data.
for q in maps(4,2):
    if len(set(q))<2:continue
    for t in maps(4,2):
        compatible=all(t[i]==t[j] for i,j in it.product(range(4),repeat=2) if q[i]==q[j])
        lifts=[s for s in maps(2,2) if all(s[q[i]]==t[i] for i in range(4))]
        assert len(lifts)==int(compatible)
        z['glue' if compatible else 'diagonalFalsePositive']+=1
for e in maps(4,4):
    if all(e[e[i]]==e[i] for i in range(4)):
        assert set(e)=={i for i in range(4) if e[i]==i}
        z['equalizers']+=1
assert z['twoEndpoints']==1 and z['overlap']==2
# DC independent Decimal gate and integer interval gate
from decimal import getcontext
getcontext().prec=55
if reverse:
    exec(Path(__file__).with_name('r85dc_decimal_t1.py').read_text().split('def verify')[0])
else:
    sys.argv[1]='candidate'
    exec(Path(__file__).with_name('r85cx_37.py').read_text().split('left=')[0])
    gate=exact
    def run(x,w):
        for t in w:x=move(x,t,gate(x))
        return x
a,b,w='111000001110101101011101010111011011011011011010111011100','101111001101011110011101010111011011011011011010111011100','000000001101101011011101110111000000111100'
x,y=[run((1,1,1,0),h[:-1]) for h in (a,b)]
assert gate(x)==gate(y)
assert gate(run(x,a[-1]+w))!=gate(run(y,b[-1]+w))
z['length43separates']=1
print(json.dumps(z,sort_keys=True))

v='1111011001000011101011101101110101010'
assert len(v)==37 and not gate(run(x,v)) and gate(run(y,v))
print('SHORT',v,False,True)

assert a[-39:]==b[-39:] and a[-40]!=b[-40]
for i in both(range(1,40)):
    q=a[-i:-1]+v
    long=a[-i:]+w
    assert len(q)+6==len(long)
    for word in (q,long):
        u,t=[run((1,1,1,0),h[:-i]+word) for h in (a,b)]
        assert gate(u)!=gate(t)
print('SHORTER',39,'saving',6)
