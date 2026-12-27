"""K14. Persistence boundary is a packed 1504-bit state, not Python workspace."""
from pathlib import Path
import sys,runpy,json,hashlib
base=runpy.run_path(str(Path(__file__).with_name('kansho_k12_guard.py')))
run=base['run']
def encode(w):
    assert 2<=len(w)<=4 and all(0<=n<64 for n in w)
    return (len(w)-1)<<24 | sum(n<<(6*i) for i,n in enumerate(w))
def decode(q):
    return tuple(q>>(6*i)&63 for i in range(1+(q>>24)))

class Bank:
    def __init__(self,mode):
        self.mode=mode
        self.words={}
        self.now=set()
        self.old=set()
        self.age=0
        self.span={'single':64,'dual':64,'fast':16,'generated':64,'cost':64,'reset':64}[mode]
        self.buy=self.block=False
        self.records=[] # monitor only
        self.prior=[]
    def pack(self):
        bits=self.age | (self.span-1)<<7 | self.buy<<14 | self.block<<15
        for i,(q,s) in enumerate(self.words.items()):
            slot=encode(q)|s<<26|(q in self.now)<<29|(q in self.old)<<30
            bits|=slot<<(16+31*i)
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
        v>>=16
        while v:
            q=decode(v&0x3ffffff)
            self.words[q]=v>>26&7
            if v>>29&1:self.now.add(q)
            if v>>30&1:self.old.add(q)
            v>>=31
    def learn(self,diff,hit,t,z,ref):
        w=self.words
        z['span']+=self.span
        z['cost']+=1+len(w)
        if diff and not hit:
            for k in w:w[k]=max(0,w[k]-1)
            q=min(diff,key=lambda x:(len(x),x))
            free=set(w)-self.old-self.now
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
                    z['cost']+=1
                    for d in self.prior:
                        if victim in d and q not in d and d.isdisjoint(w):z['crossLoss']+=1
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
            if self.mode in ('generated','cost','reset'):
                # Infer time until consumption of remaining slots at observed novelty.
                new=len(self.now-self.old)
                room=48-len(self.now)
                if self.block:nxt=max(8,self.span//2)
                elif ref:
                    from fractions import Fraction
                    nxt=max(8,min(128,int(Fraction(room*self.span,max(1,new)))))
                else:nxt=max(8,min(128,room*self.span//max(1,new)))
                z['changes']+=self.span!=nxt
                self.span=nxt
            self.old=self.now if self.mode!='single' else set()
            self.now=set()
            self.prior,self.records=self.records,[]
            self.age=0
            self.block=False
        if ref or t%128==0:
            before=list(self.words.items()),self.now,self.old,self.span,self.age,self.buy,self.block
            self.load(self.pack())
            assert before==(list(self.words.items()),self.now,self.old,self.span,self.age,self.buy,self.block)
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    run.__globals__.update(Store=Bank,modes=('single','dual','fast','generated','cost','reset'))
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
