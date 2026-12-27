"""K14. Persistence boundary is a packed 1504-bit state, not Python workspace."""
from pathlib import Path
import sys,runpy,json,hashlib
base=runpy.run_path(str(Path(__file__).with_name('kansho_k12_guard.py')))
run=base['run']
def encode(w):
    assert 2<=len(w)<=4 and all(0<=n<63 for n in w)
    return sum((n+1)<<(6*i) for i,n in enumerate(w))
def decode(q):
    return tuple((q>>(6*i)&63)-1 for i in range(4) if q>>(6*i)&63)

class Bank:
    def __init__(self,mode):
        self.mode=mode
        self.words={}
        self.now=set()
        self.old=set()
        self.age=0
        self.span=64
        self.ghosts=[]
        self.rule=None
        self.ttl=0
        self.buy=self.block=False
        self.records=[] # monitor only
        self.prior=[]
    def pack(self):
        bits=self.age | (self.span-1)<<7 | self.buy<<14 | self.block<<15
        for i,(q,s) in enumerate(self.words.items()):
            slot=encode(q)|s<<24|(q in self.now)<<27|(q in self.old)<<28
            bits|=slot<<(16+29*i)
        for j,(q,a) in enumerate(self.ghosts):
            bits|=(encode(q)|a<<24)<<(1408+32*j)
        if self.rule is not None:bits|=(encode(self.rule)|self.ttl<<24)<<1472
        return bits.to_bytes(188,'little')
    def load(self,b):
        v=int.from_bytes(b,'little')
        self.age=v&127
        self.span=1+(v>>7&127)
        self.buy=bool(v>>14&1)
        self.block=bool(v>>15&1)
        self.words={}
        self.now=set()
        self.old=set()
        ext=v>>1408
        v=(v>>16)&((1<<1392)-1)
        self.ghosts=[]
        for j in range(2):
            d=ext>>(32*j)&0xffffffff
            if d:self.ghosts.append((decode(d&0xffffff),d>>24))
        self.rule=decode(ext>>64&0xffffff) if ext>>64 else None
        self.ttl=ext>>88
        while v:
            q=decode(v&0xffffff)
            self.words[q]=v>>24&7
            if v>>27&1:self.now.add(q)
            if v>>28&1:self.old.add(q)
            v>>=29
    def learn(self,diff,hit,t,z,ref):
        w=self.words
        self.ghosts=[(q,a+1) for q,a in self.ghosts if a<255]
        if self.ttl:
            self.ttl-=1
            if not self.ttl:self.rule=None
        z['span']+=self.span
        z['cost']+=1+len(w)
        if diff and not hit:
            for k in w:w[k]=max(0,w[k]-1)
            q=min(diff,key=lambda x:(len(x),x))
            recalls=[(d,a) for d,a in self.ghosts if d in diff]
            if recalls:z['recall']+=1
            # Learn an exception from the most recently evicted useful word.
            if recalls and self.mode!='base':
                word,lag=recalls[0]
                q=word
                if self.mode!='prefer':
                    self.rule=word
                    self.ttl=64 if self.mode=='constant' else lag
                    z['rules']+=1
            free=set(w)-self.old-self.now
            if self.rule in free:
                free.remove(self.rule)
                z['extraLocks']+=1
            victim=None
            if len(w)==48:
                if ref:victim=next((k for k in sorted(w,key=w.get) if k in free),None)
                else:victim=min((k for k in w if k in free),key=w.get,default=None)
                if victim is None:
                    self.block=True
                    z['blocked']+=1
            # On a miss choose between bypass and acquisition using current
            # observed multiplicity capped at 7 as the avoided loss estimate.
            penalty=min(7,len(diff))
            insert=len(w)<48 or victim is not None
            if self.mode=='cost' and insert:
                insert=3+int(victim is not None)+2*(not self.buy)<=penalty+2*self.buy
            z['cost']+=2+2*(self.buy!=insert)
            z['switches']+=self.buy!=insert
            self.buy=insert
            if insert:
                if victim is not None:
                    del w[victim]
                    self.ghosts=[(victim,0)]+self.ghosts[:1]
                    z['cost']+=1
                    for d in self.prior:
                        if victim in d and q not in d and d.isdisjoint(w):z['crossLoss']+=1
                self.ghosts=[(d,a) for d,a in self.ghosts if d!=q]
                w[q]=1
                z['cost']+=3
                z['insert']+=1
                hit={q}
            else:
                z['cost']+=penalty
                z['bypass']+=1
        else:
            for k in hit:w[k]=min(7,w[k]+2)
        if hit:
            self.records.append(diff)
            if not hit&self.now:
                self.now.add(min(hit,key=lambda k:(k not in self.old,-w[k],k)))
        assert len(w)<=48 and self.old|self.now<=w.keys()
        if self.mode!='single':assert not z['crossLoss']
        if ref:
            assert all(not d.isdisjoint(self.now) for d in self.records)
            if self.mode!='single':assert all(not d.isdisjoint(self.old) for d in self.prior)
        self.age+=1
        if self.age==self.span:
            self.old=self.now if self.mode!='single' else set()
            self.now=set()
            self.prior,self.records=self.records,[]
            self.age=0
            self.block=False
        if t%64==0 or (ref and t%8==0):
            before=list(self.words.items()),self.now,self.old,self.span,self.age,self.buy,self.block,self.ghosts,self.rule,self.ttl
            self.load(self.pack())
            assert before==(list(self.words.items()),self.now,self.old,self.span,self.age,self.buy,self.block,self.ghosts,self.rule,self.ttl)
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    run.__globals__.update(Store=Bank,modes=('base','prefer','constant','lag','reset'))
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
