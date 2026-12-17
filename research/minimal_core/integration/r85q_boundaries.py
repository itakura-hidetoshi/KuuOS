"""Finite boundary enumeration. All masses share denominator 9*80*8**t."""
from hashlib import shake_256,sha256
from functools import cache
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85p_alarm import detector,grow

@cache
def law(n,a):
    return grow((1,1,1),a,n-a)

def explicit(seq):
    t=len(seq)
    total=sum(seq)
    parts=[]
    a=0
    for j,y in enumerate(seq):
        z=sum(law(j,a))
        parts.append(tuple(z*u for u in law(t-j,total-a)))
        a+=y
    post=tuple(map(sum,zip(*parts)))
    moment=sum((t-j)*sum(w) for j,w in enumerate(parts))
    return post,moment

def divide(n,d):
    q,r=divmod(10**12*n,d)
    return q+int(2*r>d or (2*r==d and q%2))

def assess(w,p):
    a,b,c=w
    d=8*sum(w)
    n=4*sum(w)+a-c
    u=p*(d-n)**2+(8-p)*n*n
    return divide(u,8*d*d),int(2*n<d and u<2*d*d)

def cell(c):
    digest=sha256()
    groups={}
    for i in range(4096):
        stream=shake_256(('R85Q-v1-'+str(i)).encode()).digest(40)
        seq=[]
        alarm=s=0
        for t,x in enumerate(stream,1):
            p=4 if c==-1 else 3 if c and t>=c else 5
            y=int((x&7)<p)
            seq.append(y)
            if not alarm:
                s=detector(s,2*y-1)
                if s>=8:
                    alarm=t
                    a=sum(seq)
                    old=law(t,a)
                    part,moment=explicit(seq)
                    combined=tuple(3*(80-t)*u+v for u,v in zip(old,part))
        tag='none' if not alarm else 'hit' if 0<c<=alarm else 'early'
        row=groups.setdefault(tag,[0]*11)
        row[0]+=1
        if alarm:
            row[1]+=divide(sum(part),sum(combined))
            row[2]+=divide(moment,sum(part))
            tail=law(40-alarm,sum(seq)-a)
            bases=(old,tuple(3*v+sum(old) for v in old),(1,1,1),combined)
            arms=[tuple(x*y for x,y in zip(w,tail)) for w in bases]
            if arms[0]!=law(40,sum(seq)):raise ValueError('retention')
        else:
            part=(0,0,0)
            moment=0
            arms=[law(40,sum(seq))]*4
        record=[alarm,*part,moment]
        for j,w in enumerate(arms):
            loss,ok=assess(w,p)
            ok=ok if c>0 else 0
            record.extend((loss,ok))
            row[3+j]+=loss
            row[7+j]+=ok
        digest.update((','.join(map(str,record))+'\n').encode())
    return [groups,digest.hexdigest()]

if __name__=='__main__':
    print(json.dumps({str(c):cell(c) for c in [0,9,21,33,-1]},sort_keys=True))
