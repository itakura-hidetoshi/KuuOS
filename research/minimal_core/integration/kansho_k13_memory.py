"""K13. Persistence boundary is a packed 1504-bit state, not Python workspace."""
from pathlib import Path
import sys,runpy,json,hashlib
base=runpy.run_path(str(Path(__file__).with_name('kansho_k12_guard.py')))
run=base['run']
def encode(w):
    assert 2<=len(w)<=4 and all(0<=n<64 for n in w)
    return (len(w)-1)<<24 | sum(n<<(6*i) for i,n in enumerate(w))
def decode(q):
    return tuple(q>>(6*i)&63 for i in range(1+(q>>24)))

class Policy:
    def __init__(self,mode):
        self.mode=mode
        self.words={}
        self.lock=set()
        self.p=self.age=0
        self.level={'free':3,'fixed':3,'short':1,'feedback':2,'reverse':2,'reset':3}[mode]
        self.signal=0
        self.audit=[] # monitor only
    def pack(self):
        data=self.p | self.age<<6 | self.level<<13 | self.signal<<15
        for i,(q,s) in enumerate(self.words.items()):
            slot=encode(q) | s<<26 | (q in self.lock)<<29
            data|=slot<<(16+30*i)
        return data.to_bytes(188,'little')
    def load(self,b):
        v=int.from_bytes(b,'little')
        self.p,self.age,self.level,self.signal=v&63,v>>6&127,v>>13&3,v>>15&1
        self.words={}
        self.lock=set()
        v>>=16
        while v:
            q=decode(v&0x3ffffff)
            self.words[q]=v>>26&7
            if v>>29&1:self.lock.add(q)
            v>>=30
    def learn(self,diff,hit,t,z,ref):
        w=self.words
        lock=self.lock
        z['durationSum']+=16<<self.level
        clock=self.p>=32
        if diff:self.p=max(0,min(63,self.p+(-1 if hit else 7)))
        if (clock and self.age%16==0) or (not clock and diff and not hit):
            for k in w:w[k]=max(0,w[k]-1)
        for k in hit:w[k]=min(7,w[k]+2)
        if diff and not hit:
            q=min(diff,key=lambda x:(len(x),x))
            if len(w)==48:
                first=min(w,key=w.get)
                if first in lock:
                    z['intercept']+=1
                    self.signal=1
                if ref:
                    victim=next((k for k in sorted(w,key=w.get) if k not in lock),None)
                else:victim=min((k for k in w if k not in lock),key=w.get,default=None)
                if victim is None:
                    z['blocked']+=1
                    hit=set()
                    q=None
                else:
                    del w[victim]
                    z['evict']+=1
                    for d in self.audit:
                        if victim in d and q not in d and d.isdisjoint(w):z['loss']+=1
            if q is not None:
                w[q]=1
                hit={q}
                z['insert']+=1
        if hit:
            self.audit.append(diff)
            if self.mode!='free' and not hit&lock:
                lock.add(min(hit,key=lambda k:(-w[k],k)))
        if self.mode!='free':
            assert not z['loss']
            if ref:assert all(not d.isdisjoint(lock) for d in self.audit)
        assert len(w)<=48 and lock<=w.keys()
        self.age+=1
        if self.age==16<<self.level:
            if self.mode in ('feedback','reverse'):
                step=-1 if len(lock)==48 else 1 if self.signal else -1
                if self.mode=='reverse':step=-step
                nxt=max(0,min(3,self.level+step))
                z['changes']+=nxt!=self.level
                self.level=nxt
            lock.clear()
            self.age=self.signal=0
            self.audit.clear()
        if ref or t%128==0:
            before=list(w.items()),set(lock),self.p,self.age,self.level,self.signal
            self.load(self.pack())
            assert before==(list(self.words.items()),self.lock,self.p,self.age,self.level,self.signal)

if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    run.__globals__.update(Store=Policy,modes=('free','fixed','short','feedback','reverse','reset'))
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
