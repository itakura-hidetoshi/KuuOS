"""Research shadows. An alert cannot terminate the original P."""
import sys,math,json,hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85x_sleep import Observer,entry,number,run

def hb(x):
    return -x*math.log2(x)-(1-x)*math.log2(1-x)

def information(weights,m):
    p=weights[1]/sum(weights)
    w=weights[m-1]/sum(weights)
    single=hb(.5+.25*w)-w*hb(.75)-(1-w)
    pair=.5*(hb(.25+.5*p)-hb(.25))
    return pair-single

class Monitor:
    def __init__(self):
        self.base=(1,1)
        self.flipped=(0,0)
        self.recent={}
    def advance(self,t,l,r):
        a,b=self.base
        c,d=self.flipped
        if t>1:
            c+=b
            d+=a
            self.recent[t]=(b,a)
        self.base=(a*l,b*r)
        self.flipped=(c*l,d*r)
        self.recent={j:(v*l,w*r) for j,(v,w) in self.recent.items() if j>t-7}
        self.current=tuple((95-t)*i+k for i,k in zip(self.base,self.flipped))
        return 2*sum(self.flipped)>sum(self.current)
    def harvest(self,window,t):
        saved=[]
        count=[0,0,0]
        for s,x in window.items():
            if s<t-7 or x is None:continue
            stale=2*sum(sum(v) for j,v in self.recent.items() if j>s)>=sum(self.current)
            if not x[0]:count[2]+=1
            elif stale:
                count[0]+=1
                continue
            else:count[1]+=1
            saved.append((s,x))
        return saved,count

def like(x,y):return 2 if x is None else 3 if x==y else 1

def evaluate(env):
    hist=[0]*49
    counters=[0]*3
    blocks=[[[0,0] for _ in range(6)] for _ in range(4)]
    info=[]
    chain=hashlib.sha256()
    for seed in range(256):
        data=hashlib.shake_256(f'R85Y-v1-{seed}'.encode()).digest(384)
        trace=hashlib.sha256()
        for i in range(4):
            monitors=Monitor()
            observers=[Observer('P')]
            alarm=0
            for t in range(1,49):
                row=data[8*t-8:8*t]
                def signal(j):
                    return row[0 if env=='common' or env=='release' and 17<=t<=24 else j%4]&1
                pending=[]
                for j,o in enumerate(observers):
                    g,m,_=o.plan(t)
                    extra=0
                    if j==3 and t<=alarm+4 and m!=3:
                        gain=information(weights,m)
                        info.append(gain)
                        if gain>0:m,extra=3,1
                    a=signal(i-1) if m&1 else None
                    b=signal(i+1) if m&2 else None
                    pending.append((g,m,extra,a,b,o.predict(g,a,b)))
                right=(env=='early' and t>=13 or env=='late' and t>=37 or
                       t>=25 and (env in ('switch','release') or env=='split' and not i%2 or env=='pulse' and t<=32))
                y=signal(i+1 if right else i-1)^int(row[4+i]%4==0)
                for j,o in enumerate(observers):
                    g,m,extra,a,b,p=pending[j]
                    o.learn(t,a,b,y)
                    if j==3 and t<=alarm+4:
                        weights=(weights[0]*like(a,y),weights[1]*like(b,y))
                for j in range(4):
                    g,m,extra,a,b,p=pending[j if alarm else 0]
                    z=blocks[j][(t-1)//8]
                    z[0]+=number(p,y)
                    z[1]+=m.bit_count()
                    trace.update(entry(g,m,p,extra))
                if not alarm and monitors.advance(t,like(a,y),like(b,y)):
                    alarm=t
                    weights=monitors.current
                    saved,stats=monitors.harvest(observers[0].window,t)
                    trace.update(str((t,weights,saved)).encode())
                    counters=[x+y for x,y in zip(counters,stats)]
                    observers.extend([Observer('P'),Observer('P',saved),Observer('P',saved)])
            hist[alarm]+=1
        chain.update(trace.digest())
    return dict(hist=hist,harvest=counters,blocks=blocks,info=info,nanobits=sum(round(x*1e9) for x in info),
                digest=chain.hexdigest())

if __name__=='__main__':
    parent=json.load(open(sys.argv[1]))['results']
    for env in ('stable','switch'):
        if run(env,'P',hashlib.sha256())!=parent[env]['P']:raise ValueError('parent')
    print(json.dumps({e:evaluate(e) for e in ('stable','switch','pulse','split','common','release','early','late')},sort_keys=True))
