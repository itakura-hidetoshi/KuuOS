"""K12 replay of a stream. The learner never sees phase, graph or seed."""
from pathlib import Path
from itertools import permutations
from collections import Counter
import hashlib,runpy,json,sys
old=runpy.run_path(str(Path(__file__).with_name('kansho_k11_unknown.py')))
lib=old['lib']
mix=old['mix']
orders=list(permutations(('grid','irregular','chords')))
modes=('k10','miss','sticky','guard','sham','reset')

class Store:
    def __init__(self,mode):
        self.mode=mode
        self.words={}
        self.lock=set()
        self.pressure=0
        self.previous=False
        self.tests=[] # audit only, never consulted to select an action
    def learn(self,diff,hit,t,stats,ref):
        w=self.words
        if t%128==0:
            self.tests=[]
            if self.mode!='sticky':self.lock.clear()
        veto=self.mode in ('guard','sticky','sham')
        clock=self.pressure>=32 and self.mode!='miss'
        if clock!=self.previous:stats['changes']+=1
        self.previous=clock
        if diff:
            self.pressure=min(63,self.pressure+7) if not hit else max(0,self.pressure-1)
        if (clock and t%16==0) or (not clock and diff and not hit):
            for q in w:w[q]=max(0,w[q]-1)
        for q in hit:w[q]=min(7,w[q]+2)
        if diff and not hit:
            q=min(diff,key=lambda q:(len(q),q))
            if len(w)==48:
                unlocked=[x for x in w if x not in self.lock]
                if not unlocked:
                    stats['blocked']+=1
                    return
                if ref:
                    level=min(w[x] for x in unlocked)
                    victim=next(x for x in unlocked if w[x]==level)
                else:victim=min(unlocked,key=w.get)
                del w[victim]
                stats['evict']+=1
                # All newly lost separations must have passed through victim.
                for e in self.tests:
                    if victim in e and not e.intersection(w) and q not in e:
                        stats['breach']+=1
                if self.mode in ('guard','sticky') and stats['breach']:raise AssertionError('lost')
            w[q]=1
            stats['insert']+=1
            hit={q}
        if hit:
            self.tests.append(diff)
            if veto and not hit.intersection(self.lock):
                if self.mode=='sham':
                    candidates=[x for x in w if x not in self.lock]
                    key=candidates[mix(t,len(w),191)%len(candidates)]
                else:key=min(hit,key=lambda x:(-w[x],x))
                self.lock.add(key)
        if not (len(w)<=48 and self.lock<=w.keys()):raise ValueError("capacity")

def run(ref):
    base=lib['k']['graph'](ref)
    digest=hashlib.sha256()
    rows=[]
    for seed in range(600,612):
        order=orders[seed%6]
        phases=('return',)+order+('return',)+order[::-1]+('return',)
        stores=[Store(m) for m in modes]
        stats=[]
        for k,p in enumerate(phases):
            # Reset is an oracle comparator explicitly informed of boundaries.
            stores[-1]=Store('reset')
            z={m:Counter() for m in modes}
            total=Counter()
            g=old['new_graph'](base,seed,p) if p in ('chords','return') else lib['skeleton'](base,seed,p)
            for j in range(k*128,(k+1)*128):
                groups=lib['world'](g,911000+seed,j,p,ref)
                if not groups:raise ValueError('missing phase')
                for i in range(256):
                    h=mix(seed+317,i,j*97)
                    a=groups[h%len(groups)]
                    u=(h>>4)%len(a)
                    x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                    diff=x^y
                    total['pairs']+=1;total['distinct']+=bool(diff)
                    mask=0
                    for m,obj in enumerate(stores):
                        bank=obj.words
                        hit={q for q in bank if (q in x)!=(q in y)} if ref else diff.intersection(bank)
                        ok=bool(hit)
                        mask|=ok<<m
                        zz=z[obj.mode]
                        zz['hits']+=ok
                        if i%16==0:
                            obj.learn(diff,hit,16*j+i//16,zz,ref)
                    digest.update(bytes([mask,bool(diff)]))
            stats.append(dict(phase=p,counts=total,banks=z))
        rows.append(dict(seed=seed,stats=stats))
    return dict(rows=rows,mask=digest.hexdigest())

if __name__=='__main__':
    assert sys.argv[1] in ['candidate','reference']
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
