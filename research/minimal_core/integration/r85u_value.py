"""R85U. Exact external integration, separate internal expectations."""
import sys, json, hashlib, math
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85t_hold import Memory,freeze,resume,step,rebuild,scores,detector

def choose(k,q,u,z):
    delta=sum(q)*u-sum(k)*z
    return 1 if delta>0 else 0 if delta<0 else 2

def invariant(k,q,u,z,r):
    choices={choose(tuple(a*b for a,b in zip(k,f)),tuple(a*b for a,b in zip(q,f)),u,z)
             for f in (rebuild(r,x) for x in range(r+1))}
    return choices in ({0},{1})

def info(k,q,t,d):
    # Joint mass of B=false and L. All future boundaries folded into false.
    a=tuple(3*(80-t)*x for x in k)
    b=tuple(x-y for x,y in zip(q,a))
    def entropy(w):
        h=0
        for x in range(d+1):
            p=sum(i*j for i,j in zip(w,rebuild(d,x)))/(sum(w)*8**d)
            h-=math.comb(d,x)*p*math.log2(p)
        return h
    h=entropy(q)
    hl=sum(v*entropy([int(i==j) for i in range(3)]) for j,v in enumerate(q))/sum(q)
    hb=(sum(a)*entropy(a)+sum(b)*entropy(b))/sum(q)
    return [h,h-hl,h-hb]

def evaluate(state,p):
    t,c,n,a,z,q=state
    k=rebuild(40,c+a)
    u=sum(rebuild(t,c))
    d=t-32
    v=[0]*18
    targets=(p,8-p)
    fixed=[scores(k,q,y) for y in targets]
    def visit(old,new,r,m,halt=None):
        now=[scores(old,new,y) for y in targets]
        if r and halt is None and invariant(old,new,u,z,r):
            halt=(d-r,[s[2] for s in now])
        if r:
            for bit in (0,1):
                visit(step(old,bit),step(new,bit),r-1,m*(p if bit else 8-p),halt)
            return
        ix=choose(old,new,u,z)
        for j,s in enumerate(now):
            row=fixed[j]+s+[s[ix],halt[1][j] if halt else s[ix]]
            for h,l in enumerate(row):v[8*j+h]+=m*l
        v[16]+=m*(halt[0] if halt else d)
        v[17]+=m*int(halt is not None)
    visit(k,q,d,1)
    return v,info(k,q,t,d)

def run():
    out={}
    for version in 'TU':
        for label,end in [('stable',0),('pulse',24),('persistent',40)]:
            total=[0]*18
            digest=hashlib.sha256()
            sizes=[]
            bits=[]
            worse=duration=0
            for i in range(4096):
                raw=hashlib.shake_256(f'R85{version}-v1-{i}'.encode()).digest(40)
                ys=[int(x%8<(3 if 17<=j<=end else 5)) for j,x in enumerate(raw,1)]
                s=t=0
                for j,y in enumerate(ys,1):
                    s=detector(s,2*y-1)
                    if s==8:
                        t=j
                        break
                if t<=32:continue
                m=Memory()
                for y in ys:m.update(y)
                key=[version,label,i]
                blob,tag=freeze(m,key)
                sizes.append(len(blob)+32)
                v,h=evaluate(resume(blob,tag,key),3 if end==40 else 5)
                if not 0<=h[2]<=h[1]<=h[0]:raise ValueError('information')
                bits.append(h)
                worse+=int(h[1]>0 and v[5]>v[2])
                duration+=t-32
                total=[x+y*8**(40-t) for x,y in zip(total,v)]
                digest.update(str((i,t,v)).encode())
            out[version+'/'+label]=dict(n=len(bits),duration=duration,bytes=sum(sizes),
                totals=total,digest=digest.hexdigest(),worse=worse,info=bits)
    return out

if __name__=='__main__':print(json.dumps(run(),sort_keys=True))
