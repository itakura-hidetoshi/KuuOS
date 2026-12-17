"""Research only. Read masks precede signals. Ended instances cannot read."""
import sys,json,hashlib
from pathlib import Path
from fractions import Fraction
from functools import cache
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85w_hold import number,readout,table
from r85x_life import exercise

class Observer:
    def __init__(self,arm,records=()):
        self.arm=arm
        self.active=True
        self.lock=0
        self.window=dict(records)
    def plan(self,t):
        if not self.active:raise ValueError('terminal')
        self.window.pop(t-9,None)
        score=sum(x[0] for x in self.window.values() if x is not None)
        g=self.lock or int(score<0)-int(score>0)
        sleep=self.arm!='Full' and bool(self.lock or abs(score)>=2)
        if self.arm=='F' and sleep:self.lock=g
        probe=sleep and self.arm in ('P','N','U','C') and t%4==0
        return g,(1 if g<0 else 2) if sleep and not probe else 3,int(probe)
    def predict(self,g,l,r):
        if not self.active:raise ValueError('terminal')
        if g:return (1+2*(l if g<0 else r),4)
        counts=[sum(x[1]==k for x in self.window.values() if x is not None) for k in (1,-1)]
        return readout(l,r,0,counts,counts)[1][2]
    def learn(self,t,l,r,y):
        if not self.active:raise ValueError('terminal')
        if l is None or r is None:self.window[t]=None
        elif l==r:self.window[t]=(0,1 if l==y else -1)
        else:self.window[t]=(1 if l==y else -1,0)
    def terminate(self,next_t):
        if not self.active:raise ValueError('terminal')
        saved=tuple((t,x) for t,x in self.window.items() if t>=next_t-8 and x is not None)
        self.active=False
        self.window.clear()
        return saved

@cache
def entry(g,m,p,probe):
    f=Fraction(*p)
    return f'{g},{m},{f.numerator},{f.denominator},{probe};'.encode()

def run(env,arm,harvest):
    rows=[[0]*9 for _ in range(6)]
    digest=hashlib.sha256()
    missed=[0,0]
    for seed in range(256):
        data=hashlib.shake_256(f'R85X-v1-{seed}'.encode()).digest(384)
        trace=hashlib.sha256()
        for i in range(4):
            o=Observer(arm)
            prev=0
            seen=chosen=False
            for t in range(1,49):
                if t==25 and arm in ('C','U','N'):
                    saved=o.terminate(t)
                    try:o.plan(t)
                    except ValueError as e:
                        if str(e)!='terminal':raise
                    else:raise ValueError('resurrection')
                    if arm=='U':
                        harvest.update(json.dumps([env,seed,i,saved],separators=(',',':')).encode())
                    o=None if arm=='C' else Observer(arm,saved if arm=='U' else ())
                g,m,probe=o.plan(t) if o else (0,0,0)
                raw=data[t*8-8:t*8]
                common=env=='common' or env=='release' and 17<=t<=24
                def signal(j):return raw[0 if common else j%4]&1
                l=signal(i-1) if m&1 else None
                r=signal(i+1) if m&2 else None
                p=o.predict(g,l,r) if o else (1,2)
                right=t>=25 and (env in ('switch','release') or env=='split' and i%2==0 or env=='pulse' and t<=32)
                y=signal(i+1 if right else i-1)^int(raw[4+i]%4==0)
                if o:o.learn(t,l,r,y)
                trace.update(entry(g,m,p,probe))
                row=rows[(t-1)//8]
                row[0]+=number(p,y)
                row[1]+=m.bit_count()
                row[2]+=m in (1,2)
                row[3]+=probe
                row[4]+=prev in (1,2) and m==3
                if m:row[6+g]+=1
                else:row[8]+=1
                prev=m
                if 25<=t<=32:
                    seen|=bool(m&2)
                    chosen|=g==1
            missed[0]+=not seen
            missed[1]+=not chosen
        digest.update(trace.digest())
    return [rows,missed,digest.hexdigest()]

def main():
    parent=json.load(open(sys.argv[1]))['results']
    for e in ('stable','common'):
        rows=[[0]*10 for _ in range(6)]
        chain=hashlib.sha256()
        for i in range(256):table(e,i,rows,chain)
        if [rows,chain.hexdigest()]!=parent[e]:raise ValueError('parent')
    harvested=hashlib.sha256()
    out={}
    for e in ('stable','switch','split','pulse','common','release'):
        out[e]={a:run(e,a,harvested) for a in ('Full','D','P','F','C','N','U')}
        if out[e]['P']!=out[e]['U']:raise ValueError('reuse')
    print(json.dumps(dict(results=out,life=exercise(harvested.hexdigest())),sort_keys=True))
if __name__=='__main__':main()
