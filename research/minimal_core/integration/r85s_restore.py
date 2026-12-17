"""Reversible state. Only update() sees each newly exposed bit."""
from pathlib import Path
import sys,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85r_events import infer,detector,assess

def step(w,y):
    a,b,c=w
    return (a*5,b*4,c*3) if y else (a*3,b*4,c*5)

def rebuild(n,a):
    return (5**a*3**(n-a),4**n,3**a*5**(n-a))

class Memory:
    def __init__(self):
        self.active=(1,1,1)
        self.status='none'
        self.alarm=self.s=0
        self.history=[]

    def update(self,y):
        self.active=step(self.active,y)
        if self.status=='none':
            self.history.append(y)
            self.s=detector(self.s,2*y-1)
            if self.s==8:
                self.alarm=len(self.history)
                self.checkpoint=(self.alarm,sum(self.history))
                self.active=tuple(infer(self.history)[-1])
                self.history.clear()
                self.initial=sum(self.active)
                self.n=self.a=0
                self.status='pending'
        elif self.status=='pending':
            self.n+=1
            self.a+=y
            if self.n==8:return self.close()

    def close(self):
        if self.status!='pending':raise ValueError('inactive')
        t,k=self.checkpoint
        old=rebuild(t+self.n,k+self.a)
        if self.n<8:self.status='short'
        else:
            diff=sum(self.active)*sum(rebuild(t,k))-self.initial*sum(old)
            self.status='keepQ' if diff>0 else 'tie' if not diff else 'restore'
        if self.status!='keepQ':self.active=old
        del self.checkpoint,self.initial,self.n,self.a
        return old

def simulate(bits,ps):
    m=Memory()
    k=q=(1,1,1)
    trace=[]
    old=None
    for t,(y,p) in enumerate(zip(bits,ps),1):
        trace.append([assess(w,p)[0] for w in (k,q,m.active)])
        result=m.update(y)
        k=step(k,y)
        q=tuple(infer(bits[:t])[-1]) if t==m.alarm else step(q,y)
        if result is not None:
            old=result
            if old!=k:raise ValueError('restore mismatch')
        trace[-1].append(m.status)
    if m.status=='pending':
        old=m.close()
        if old!=k:raise ValueError('deadline mismatch')
    if m.active!=(q if m.status=='keepQ' else k):raise ValueError('selection')
    final=[assess(w,ps[-1])[0] for w in (k,q,m.active)]
    return m.alarm,m.status,old,trace,final

def run():
    h=hashlib.sha256()
    rows={}
    for i in range(4096):
        raw=hashlib.shake_256(f'R85S-v1-{i}'.encode()).digest(40)
        for env,end in [('stable',0),('pulse',24),('persistent',40)]:
            ps=[3 if 17<=t<=end else 5 for t in range(1,41)]
            bits=[int(b%8<p) for b,p in zip(raw,ps)]
            t,s,old,path,loss=simulate(bits,ps)
            if end==24:reference=path[:24]
            if end==40 and reference!=path[:24]:raise ValueError('future leakage')
            group=0 if not t else 1+(t>16)+(t>24)
            r=rows.setdefault(env+'/'+str(group)+'/'+s,[0]*8)
            r[0]+=1
            r[1]+=min(40-t,8) if t else 0
            for j,v in enumerate(loss):
                r[2+j]+=v
                r[5+j]+=sum(z[j] for z in path)
            h.update(str((i,t,s,old,path,loss)).encode())
    return dict(rows=rows,digest=h.hexdigest())

if __name__=='__main__':print(json.dumps(run(),sort_keys=True))
