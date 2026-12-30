"""Search for a reachable perturbation of one fixed anchor. Replay finalists with integer log intervals."""
from pathlib import Path
import sys, json
from fractions import Fraction
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
_,L,R,W=["48","0000110101111001111111001010000100000100111011011011011011010111","1011110111010101111010111111001010000100000100111011011011011011010111","011100000000001101101011011101110111000000111100"]
left,right,w=L[:-1],R[:-1],'1'+W
def precise(h):
    s=(1,1,1,0)
    for b in h:s=move(s,b,slow(s))
    return s
def gap(a,b):
    assert a[3]==b[3]
    l,r=sum(a[:3]),sum(b[:3])
    return max(Fraction(max(i*r,j*l),min(i*r,j*l))-1 for i,j in zip(a[:3],b[:3]))
def resolution(a,b):
    e=gap(a,b)
    assert e
    return e.denominator//e.numerator
def replay(x,y,q):
    a,b=precise(x),precise(y)
    n=resolution(a,b)
    for t in q:
        assert slow(a)==slow(b)
        a,b=move(a,t,slow(a)),move(b,t,slow(b))
        assert a[3]==b[3]
    assert slow(a)!=slow(b)
    return [len(q),n,resolution(a,b)]
def histories(s,h,d):
    if not d:
        yield s,h
    else:
        g=exact(s)
        for b in ('01' if g else '0'):
            yield from histories(move(s,b,g),h+b,d-1)
def apply(a,q):
    for t in q:a=move(a,t,exact(a))
    return a
x=precise(left)
best=gap(x,precise(right))
flipped=right
tested=0
basegate=slow(precise(left+w))
for a,h in histories((1,1,1,0),'',13):
    for j in (6,11,15,19,22,26,30):
        t=h+left[j:]
        b=apply(a,left[j:])
        tested+=1
        if b[3]!=x[3]:continue
        v=gap(x,b)
        if v and v<best and slow(apply(b,w))!=basegate:
            best,flipped=v,t
best2="10100001111010101111001101110000011010111100111111100101000010000010011101101101101101101011"
assert gap(x,precise(best2))<best
data=dict(best=best2,improved=replay(left,best2,w),base=replay(left,right,w),tested=tested,anchor=left,other=flipped,query=w,
          candidate=replay(left,flipped,w),repeat=[])
for n in (0,1,4,16,64,128):
    a,b=L+'011'*n,R+'011'*n
    data['repeat'].append([n,resolution(precise(a),precise(b)),slow(precise(a+W))!=slow(precise(b+W))])
print(json.dumps(data,sort_keys=True))
