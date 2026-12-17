"""Explicit marginalization of latent law pairs, including equal-law boundaries."""
from hashlib import shake_256,sha256
from pathlib import Path
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85q_boundaries import detector,law,divide,assess

def sample(prefix,i,a,b,k,end=40):
    raw=shake_256(('R85R-'+prefix+'-'+str(i)).encode()).digest(40)
    bits=[]
    s=tau=0
    for t,x in enumerate(raw,1):
        bits.append(int((x&7)<(b if 0<k<=t<=end else a)))
        s=detector(s,2*bits[-1]-1)
        if s>=8 and not tau:tau=t
    return bits,tau

def infer(bits):
    t=len(bits)
    n=sum(bits)
    joint=[3*(80-t)*x for x in law(t,n)]
    absent=sum(joint)
    masses=[]
    a=0
    for j,y in enumerate(bits):
        pre=law(j,a)
        post=law(t-j,n-a)
        diff=0
        for u,x in enumerate(pre):
            for v,z in enumerate(post):
                joint[v]+=x*z
                if u!=v:diff+=x*z
        masses.append(diff)
        a+=y
    den=sum(joint)
    return den-absent,sum(masses),den,masses,joint

def fit():
    data={}
    trace=sha256()
    for i in range(11520):
        k=i%80 if i%80<=40 else 0
        a,b=3+i//80%3,3+i//240%3
        bits,tau=sample('fit',i,a,b,k)
        for name,t in [('alarm',tau),('end',40)]:
            if not t:continue
            g=data.setdefault(name,dict(B=[[0]*4 for _ in range(5)],D=[[0]*4 for _ in range(5)],types=[0]*3,interval=[0]*4))
            B,D,z,w,_=infer(bits[:t])
            real=int(0<k<=t)
            change=real*int(a!=b)
            g['types'][real+change]+=1
            for event,x,y in [('B',B,real),('D',D,change)]:
                row=g[event][min(4,5*x//z)]
                row[0]+=1
                row[1]+=divide(x,z)
                row[2]+=y
                row[3]+=divide((x-y*z)**2,z*z)
            if change:
                lo=hi=total=0
                for j,m in enumerate(w,1):
                    total+=m
                    if not lo and 20*total>=D:lo=j
                    if 20*total>=19*D:
                        hi=j
                        break
                r=g['interval']
                r[0]+=1
                r[1]+=int(lo<=k<=hi)
                r[2]+=divide(sum(w[lo-1:hi]),D)
                r[3]+=hi-lo+1
            trace.update(str((i,t,B,D,z,w)).encode())
    return data,trace.hexdigest()

def pairs():
    data={}
    trace=sha256()
    for i in range(4096):
        for label,k,end in [('stable',0,40),('pulse',17,24),('persistent',17,40)]:
            x,t=sample('pair',i,5,3,k,end)
            if k:
                snap=(x[:24],infer(x[:24])[:3])
                if end==24:base=snap
                elif base!=snap:raise ValueError('prefix')
            row=data.setdefault(label,[[0]*7 for _ in range(4)])[0 if not t else 1+(t>16)+(t>24)]
            old=law(40,sum(x))
            B=D=0
            den=1
            new=old
            if t:
                B,D,den,_,w=infer(x[:t])
                tail=law(40-t,sum(x[t:]))
                new=[a*b for a,b in zip(w,tail)]
            gate=int(2*D>=den)
            risks=[assess(v,3 if label=='persistent' else 5)[0] for v in (old,new,new if gate else old)]
            row[0]+=1
            row[1]+=gate
            row[2]+=divide(B,den)
            row[3]+=divide(D,den)
            for j,r in enumerate(risks):row[4+j]+=r
            trace.update(str((i,t,B,D,den,risks)).encode())
    return data,trace.hexdigest()

if __name__=='__main__':
    print(json.dumps(dict(fit=fit(),pairs=pairs()),sort_keys=True))
