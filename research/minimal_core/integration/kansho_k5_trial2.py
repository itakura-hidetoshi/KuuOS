"""Paired crossover after trial 1. The observer sees neither the regime nor the renewal index."""
from collections import Counter,defaultdict,deque
from pathlib import Path
import json,sys,runpy,hashlib
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k5_trial1.py')))
k,scene,train,bank,probe,plan,mix,require,grow=(lib[n] for n in
 ('k','scene','train','bank','probe','plan','mix','require','grow'))

class Observer:
    def __init__(self,prior):
        self.prior=prior
        self.fresh=defaultdict(lambda:(0,0))
        self.loss=deque(maxlen=8)
        self.key=None
        self.old=None
        self.audit=Counter()
    def see(self,t,visible,read,ref):
        # No change notice. Refresh on the public clock; discard cached votes.
        edges=sorted({e for w in visible for e in (w[1],w[-2])})
        base='empty' if not visible else 'obstruction' if any(visible.values()) else None
        if self.key!=edges:
            self.orders=[plan(edges,h) for h in (self.prior,self.fresh)]
            self.key=edges
        select=int(sum(self.loss)>0)
        decisions=[]
        if t%32==0:
            tags={e:read(e) for e in edges}
            full={w:(p,tags[w[1]],tags[w[-2]]) for w,p in visible.items()}
            size,n,mask=grow(full,ref)
            self.audit['charts']+=size;self.audit['mask'+str(mask)]+=1
            self.audit['proposals']+=n
            if base is None:
                a,b=[probe(order,tags,ref)[1] for order in self.orders]
                self.loss.append(a-b)
            train(self.fresh,tags)
            self.orders=[plan(edges,h) for h in (self.prior,self.fresh)]
            y=k['state'](list(full.values()))
            decisions=[(y,len(tags))]*2
        elif base is not None:
            decisions=[(base,0)]*2
        else:
            # Each simulation arm uses its own read sequence.
            for seq in self.orders:
                values={}
                for e in seq:
                    values[e]=read(e)
                    if len(set(values.values()))>1:break
                decisions.append(probe(seq,values,ref))
        sw=int(self.old is not None and self.old!=select)
        self.old=select
        return decisions+[decisions[select]],select,sw

def run(ref):
    adj=[set() for _ in range(32)]
    for a,b in k['k']['triangles' if ref else 'physical']():
        adj[a].add(b);adj[b].add(a)
    stats=defaultdict(Counter);paired=[];audit=Counter();dig=hashlib.sha256()
    for i in range(8):
        seed=501+i
        per=Counter()
        for r in range(32):
            paths=k['circuits'](adj,r)
            prior=defaultdict(lambda:(0,0))
            for j in range(64):train(prior,bank(scene(paths,r,i,j,False,ref)))
            obs=Observer(prior)
            for half in range(2):
                shift=bool((i+half)%2)
                z=stats['changed' if shift else 'similar']
                t=2048*half;j=0
                while t<2048*(half+1):
                    data=scene(paths,r,seed,1000*half+j,shift,ref)
                    tags=bank(data);visible={w:v[0] for w,v in data.items()}
                    oracle=k['state'](list(data.values()))
                    stop=min(2048*(half+1),t+7+mix(seed,r,1000*half+j)%17)
                    while t<stop:
                        outcomes,c,s=obs.see(t,visible,tags.__getitem__,ref)
                        z['ticks']+=1;z['freshChosen']+=c;z['switch']+=s
                        for n,(answer,cost) in zip(('prior','fresh','selector'),outcomes):
                            require(answer==oracle)
                            z[n]+=cost;per[n]+=cost
                        dig.update(bytes([c,s]+[x[1] for x in outcomes]))
                        t+=1
                    j+=1
            audit.update(obs.audit)
        paired.append(dict(per))
    return dict(stats=stats,paired=paired,audits=audit,digest=dig.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
