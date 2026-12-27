"""K12 exchange experiment. Historical difference sets count as extra storage.
Unlike guard, synthesize the forbidden victims for each proposed replacement."""
import sys,runpy,json
from pathlib import Path
src=runpy.run_path(str(Path(__file__).with_name('kansho_k12_guard.py')))
run=src['run']
class Exchange:
    def __init__(self,mode):
        self.mode=mode
        self.words={}
        self.pressure=0
        self.previous=False
        self.log=[]
        self.ever=set() # audit only
        self.locks=set()
    def learn(self,diff,hit,t,z,ref):
        w=self.words
        if t%128==0:
            self.log.clear()
            self.locks.clear()
        adaptive=self.pressure>=32
        z['changes']+=adaptive!=self.previous
        self.previous=adaptive
        if diff:self.pressure=max(0,min(63,self.pressure+(-1 if hit else 7)))
        age=(t%16==0) if adaptive else (diff and not hit)
        z['words']+=len(w)
        z['extra']+=len(self.locks) if self.mode=='guard' else sum(map(len,self.log)) if self.mode=='exact' else 0
        for x,n in w.items():w[x]=min(7,max(n-bool(age),0)+2*(x in hit))
        if diff and not hit:
            q=min(diff,key=lambda x:(len(x),x))
            if len(w)==48:
                z['proposals']+=1
                ordered=sorted(w,key=w.get)
                if self.mode=='exact':
                    if ref:
                        def legal(x):
                            after=(w.keys()-{x})|{q}
                            return all(not d.isdisjoint(after) for d in self.log)
                        x=next((k for k in ordered if legal(k)),None)
                    else:
                        ban=set()
                        for d in self.log:
                            overlap=w.keys()&d
                            if len(overlap)==1 and q not in d:ban.update(overlap)
                        x=next((k for k in ordered if k not in ban),None)
                else:x=next((k for k in ordered if k not in self.locks),None)
                if x is None:
                    z['blocked']+=1
                    return
                z['redirect']+=x!=ordered[0]
                del w[x]
                z['evict']+=1
            z['reacquire']+=q in self.ever
            self.ever.add(q)
            w[q]=1
            z['insert']+=1
            hit={q}
        if hit:
            if self.mode=='guard' and not self.locks&hit:
                self.locks.add(min(hit,key=lambda x:(-w[x],x)))
            self.log.append(diff)
        if self.mode in ('guard','exact') and len(hit)==1 and w[next(iter(hit))]==1:
            assert all(not d.isdisjoint(w) for d in self.log)
        assert len(w)<=48 and len(self.log)<=128
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    run.__globals__.update(Store=Exchange,modes=('guard','k10','exact','reset'))
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
