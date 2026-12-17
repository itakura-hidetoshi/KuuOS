"""Bounded prefix elimination with rolling sufficient statistics for P."""
import sys,json,hashlib
from pathlib import Path
from fractions import Fraction
from itertools import product
from time import process_time_ns as now
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ah_loop import test as parent, execute as reference, freeze,tick,Port
from r85w_hold import estimate

def prefix(w,old,d):
    n=0
    for k in old:
        x=w[k][0]
        h=k-29
        if x==0:
            if abs(d)<=h:break
        elif min(d,d-x)<h+2 and max(d,d-x)>-h-2:break
        d-=x
        n+=1
    return n,d

def exhaust():
    digest=hashlib.sha256()
    hist=[0]*5
    for word in product((None,(1,0),(-1,0),(0,1),(0,-1)),repeat=4):
        w={k:v for k,v in enumerate(word,29) if v is not None}
        for new in range(-4,5):
            d=new+sum(x for x,y in w.values())
            n,end=prefix(w,list(w),d)
            for k in list(w)[:n]:
                x=w[k][0]
                for h in range(k-28):
                    for shift in range(-h,h+1):
                        a=d+shift
                        b=a-x
                        if not ((a>=2 and b>=2) or (a<=-2 and b<=-2) or a==b!=0):
                            raise ValueError('unsafe')
                d-=x
            if end!=d:raise ValueError('score')
            hist[n]+=1
            digest.update(str((word,new,n,end)).encode())
    return [hist,digest.hexdigest()]

class Rolling:
    __slots__=('window','d','a','b')
    def __init__(self,w,d):
        self.window=w
        self.d=d
        self.a=self.b=0
        for v in w.values():
            if v:
                self.a+=v[1]==1
                self.b+=v[1]==-1
    def plan(self,t):
        v=self.window.pop(t-9,None)
        if v:
            self.d-=v[0]
            self.a-=v[1]==1
            self.b-=v[1]==-1
        d=self.d
        if abs(d)<2:return (d<0)-(d>0),3,0
        probe=t%4==0
        return (-1 if d>0 else 1), (3 if probe else 1 if d>0 else 2),int(probe)
    def predict(self,g,l,r):
        if g:return (1+2*(l if g<0 else r),4)
        if l!=r:return 1,2
        a,b=estimate(self.a,self.b)
        return (a if l else b-a),b
    def learn(self,t,l,r,y):
        if l is None or r is None:v=None
        elif l==r:
            hit=l==y
            self.a+=hit
            self.b+=not hit
            v=(0,1 if hit else -1)
        else:
            x=1 if l==y else -1
            self.d+=x
            v=(x,0)
        self.window[t]=v

def score(w):
    return sum(v[0] for k,v in w.items() if k>=29 and v is not None)

def execute(snapshot,arm,log):
    if arm in ('F','C'):return reference(snapshot,arm,log)
    w,old,states,tape=snapshot
    d=score(w)
    n=0
    if arm=='I':n,d=prefix(w,old,d)
    kept=[(k,w[k]) for k in old[n:]]
    active=dict(kept)
    for k in range(33,37):active[k]=w[k]
    o=Rolling(active,d)
    ports=[Port(s) for s in states]
    if log:path=[]
    for t,stim in enumerate(tape,37):
        r=tick(o,ports,t,stim,log)
        if log:
            path.append((r,sorted(o.window.items()) if t>=41 else None))
            vs=list(o.window.values())
            if (o.d,o.a,o.b)!=(sum(v[0] for v in vs if v),vs.count((0,1)),vs.count((0,-1))):
                raise ValueError('totals')
    if log:return (1<<len(old))-(1<<n),kept,path

def test(e,batch):
    digest=hashlib.sha256()
    rows={a:[0]*13 for a in 'FDCI'}
    witness=None
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AI-v1-{seed}'.encode()).digest(512)
        for i in range(4):
            snap=freeze(e,raw,i)
            batch.append(snap)
            for a in rows:
                m,kept,path=execute(snap,a,True)
                if a=='F':base=path
                digest.update(str((m,kept,path)).encode())
                v=rows[a]
                v[0]+=len(kept)
                v[1]+=len(json.dumps(kept,separators=(',',':')))
                v[2]+=path!=base
                v[3]+=path[4:]!=base[4:]
                v[4]+=any(b!=d for (_,b),(_,d) in zip(path[4:],base[4:]))
                for j in range(6):v[5+j]+=any(x[j]!=y[j] for (x,_),(y,_) in zip(path,base))
                for h,((x,_),(y,_)) in enumerate(zip(path,base)):
                    v[11]+=len(x[1])
                    p=Fraction(*x[4])
                    q=Fraction(1+2*snap[3][h][0],4)
                    v[12]+=round((Fraction(3,16)+(p-q)**2)*10**12)
                    if x!=y and a=='I' and witness is None:witness=[seed,i,37+h,snap[1],m,y,x]
    return [rows,witness,digest.hexdigest()]

def bench(batch):
    order='FDICS'
    times={a:[] for a in order}
    for n in range(-1,7):
        for a in order[n:]+order[:n]:
            start=now()
            if a=='S':
                for w,old,_,_ in batch:prefix(w,old,score(w))
            else:
                for snap in batch:execute(snap,a,False)
            elapsed=now()-start
            if n>=0:times[a].append(elapsed)
    return times

if __name__=='__main__':
    prior=json.load(open(sys.argv[1]))['results']
    replay={}
    for e in ('none','switch'):
        r=parent(e,[])
        if json.dumps(r,sort_keys=True)!=json.dumps(prior[e],sort_keys=True):raise ValueError('AH')
        replay[e]=r[-1]
    batch=[]
    results={e:test(e,batch) for e in 'none A AB ABC persistent rotate switch longAB'.split()}
    for rows,_,_ in results.values():
        if any(v[2:]!=rows['F'][2:] for v in rows.values()):raise ValueError('trace')
    print(json.dumps(dict(results=results,replay=replay,exhaust=exhaust()),sort_keys=True),flush=True)
    Path(sys.argv[2]).write_text(json.dumps(bench(batch)))
