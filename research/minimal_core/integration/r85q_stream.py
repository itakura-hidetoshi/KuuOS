"""Streaming moments and independent integer-path audit."""
import sys,json,hashlib
from fractions import Fraction as Q

def stream(bits):
    old=[1]*3
    post=[0]*3
    age=[0]*3
    for bit in bits:
        z=sum(old)
        for j,u in enumerate((5,4,3) if bit else (3,4,5)):
            post[j]+=z
            age[j]=(age[j]+post[j])*u
            post[j]*=u
            old[j]*=u
    return old,post,sum(age)

def scaled(x):
    return round(10**12*x)

def verify(c):
    groups={}
    h=hashlib.sha256()
    base=4 if c<0 else 5
    truth=Q(3 if c>0 else base,8)
    for i in range(4096):
        raw=hashlib.shake_256(b'R85Q-v1-%d'%i).digest(40)
        bits=[b%8<(3 if c>0 and t>=c else base) for t,b in enumerate(raw,1)]
        peak=pos=tau=0
        for t,y in enumerate(bits,1):
            pos+=1 if y else -1
            peak=max(peak,pos)
            if peak-pos==8:
                tau=t
                break
        tag='hit' if 0<c<=tau else 'early' if tau else 'none'
        v=groups.setdefault(tag,[0]*11)
        v[0]+=1
        old,post,m=stream(bits[:tau])
        combined=[(240-3*tau)*x+y for x,y in zip(old,post)]
        if tau:
            v[1]+=scaled(Q(sum(post),sum(combined)))
            v[2]+=scaled(Q(m,sum(post)))
        arms=[old,[x*3+sum(old) for x in old],[1,1,1],combined]
        record=[tau,*post,m]
        u=sum(bits[tau:])
        for j,w in enumerate(arms):
            a,b,d=[z*k**u*(8-k)**(40-tau-u) for z,k in zip(w,(5,4,3))]
            pred=Q(5*a+4*b+3*d,8*(a+b+d))
            risk=truth*(1-truth)+(truth-pred)**2
            val=scaled(risk)
            ok=int(c>0 and pred<Q(1,2) and risk<Q(1,4))
            v[3+j]+=val
            v[7+j]+=ok
            record.extend((val,ok))
        h.update(('%s\n'%','.join(str(x) for x in record)).encode('ascii'))
    return [groups,h.hexdigest()]

if __name__=='__main__':
    data=json.load(open(sys.argv[1]))
    if data!={str(c):verify(c) for c in (-1,0,9,21,33)}:
        raise ValueError('boundary audit')
    print('20480 paths and five summaries verified')
