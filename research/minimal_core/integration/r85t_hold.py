"""Two persistent hypotheses, three readouts, no decision on timeout."""
from pathlib import Path
import sys,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85s_restore import Memory,rebuild,step,detector,assess

def freeze(m,identity):
    if m.status!='pending' or m.n+m.alarm!=40:raise ValueError('not pending')
    blob=json.dumps([identity,'HOLD',m.checkpoint,m.n,m.a,m.initial,m.active],separators=(',',':')).encode()
    return blob,hashlib.sha256(blob).digest()

def resume(blob,expected,identity):
    if hashlib.sha256(blob).digest()!=expected:raise ValueError('digest')
    key,status,(t,k),n,a,z,q=json.loads(blob)
    if key!=identity or status!='HOLD' or t+n!=40 or not 0<=n<8 or not 0<=a<=n or not 0<=k<=t:
        raise ValueError('scope')
    return t,k,n,a,z,tuple(q)

def scores(k,q,p):
    mix=tuple(a*sum(q)+b*sum(k) for a,b in zip(k,q))
    return [assess(w,p)[0] for w in (k,q,mix)]

def explore(state,p):
    t,k,n,a,z,q=state
    prior=sum(rebuild(t,k))
    v=[0]*13
    def visit(j,u,w,m):
        old=rebuild(40+j,k+a+u)
        loss=scores(old,w,p)
        if j==8-n:
            diff=sum(w)*prior-sum(old)*z
            choice=1 if diff>0 else 0 if diff<0 else 2
            v[6+choice]+=m
            for h,x in enumerate(loss+[loss[choice]]):v[9+h]+=m*x
        else:
            for h,x in enumerate(loss):
                if j==0:v[h]=x
                v[3+h]+=m*8**(8-n-j)*x
            visit(j+1,u,step(w,0),m*(8-p))
            visit(j+1,u+1,step(w,1),m*p)
    visit(0,0,q,1)
    if sum(v[6:9])!=8**(8-n):raise ValueError('mass')
    return v

def run():
    out={}
    for version in ('S','T'):
        for label,end in [('stable',0),('pulse',24),('persistent',40)]:
            counts=[0]*10
            sums=[0]*13
            sizes=[]
            digest=hashlib.sha256()
            for i in range(4096):
                raw=hashlib.shake_256(f'R85{version}-v1-{i}'.encode()).digest(40)
                bits=[int(x%8<(3 if 17<=j<=end else 5)) for j,x in enumerate(raw,1)]
                s=tau=0
                for j,y in enumerate(bits,1):
                    s=detector(s,2*y-1)
                    if s==8:
                        tau=j
                        break
                counts[0 if not tau else 1 if tau<=32 else tau-31]+=1
                if tau<=32:continue
                m=Memory()
                for b in bits:m.update(b)
                key=[version,label,i]
                blob,tag=freeze(m,key)
                sizes.append(len(blob)+len(tag))
                state=resume(blob,tag,key)
                for damaged,who in [(blob+b' ',key),(blob,key+[1])]:
                    try:resume(damaged,tag,who)
                    except ValueError:pass
                    else:raise ValueError('bad restore')
                t,k,n,a,z,q=state
                old=rebuild(40,k+a)
                if old!=rebuild(40,sum(bits)) or q!=m.active:raise ValueError('memory')
                v=explore(state,3 if end==40 else 5)
                digest.update(str((i,t,old,q,z,v)).encode())
                for j,x in enumerate(v):sums[j]+=x if j<3 else x*8**n
            out[version+'/'+label]=[counts,sums,digest.hexdigest(),[sum(sizes),max(sizes,default=0)]]
    return out
if __name__=='__main__':print(json.dumps(run(),sort_keys=True))
