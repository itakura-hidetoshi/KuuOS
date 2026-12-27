"""Finite permission-gated simulation only. No output is dispatched."""
from pathlib import Path
from collections import Counter
import json,runpy,sys
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k5_trial1.py')))
k,scene,bank,mix,require=(lib[n] for n in ('k','scene','bank','mix','require'))
def run(ref):
    adj=[set() for _ in range(32)]
    for a,b in k['k']['triangles' if ref else 'physical']():
        adj[a].add(b);adj[b].add(a)
    costs={};events=Counter()
    for r in range(32):
        paths=k['circuits'](adj,r)
        for seed in range(8):
            prior={}
            for j in range(128):
                data=scene(paths,r,900+seed,j,True,ref)
                outcome=k['state'](list(data.values()))
                live=sorted(bank(data))
                tag=bank(data)
                caps=mix(1701+seed,r,j)
                authorized=bool(caps&1) and not (caps&2)
                demand=outcome=='settled' and authorized
                events['ticks']+=1;events['permitted']+=demand
                events['withheld']+=outcome=='settled' and not authorized
                for width in (1,2,3,4,5,6):
                    for reuse in (0,1):
                        key=str(width)+'/'+str(reuse)
                        c=costs.setdefault(key,Counter())
                        reads=packets=0
                        if not data:y='empty'
                        elif any(x[0] for x in data.values()):y='obstruction'
                        else:
                            if ref:
                                n=next((i+1 for i,e in enumerate(live) if tag[e]!=tag[live[0]]),None)
                                packets=((n or len(live))+width-1)//width
                                reads=min(len(live),packets*width)
                                y='settled' if n is None else 'reader'
                            else:
                                values=set()
                                for i in range(0,len(live),width):
                                    batch=live[i:i+width];packets+=1;reads+=len(batch)
                                    values.update(tag[e] for e in batch)
                                    if len(values)>1:break
                                y='reader' if len(values)>1 else 'settled'
                        allowed=y=='settled' and authorized
                        require(y==outcome and allowed==demand)
                        # One logical configuration action per uncached polling schedule.
                        # Retention is metadata only; every tag and permission is renewed.
                        seq=tuple(live) if reads else ()
                        setup=bool(seq) and (not reuse or prior.get(key)!=seq)
                        c['actions']+=int(setup)+int(allowed)
                        c['reads']+=reads;c['messages']+=packets
                        c['memory']+=(width if reads else 0)+reuse*len(seq)
                        if reuse:prior[key]=seq
    def vec(z):return [costs[z][m] for m in ['reads','memory','messages','actions']]
    def better(a,b):return all(x<=y for x,y in zip(vec(a),vec(b))) and vec(a)!=vec(b)
    front=[b for b in costs if not any(better(a,b) for a in costs)]
    best={}
    for w in [(1,1,1,1),(5,1,1,1),(1,1,10,1),(1,1,1,100)]:
        value={b:sum(i*j for i,j in zip(w,vec(b))) for b in costs}
        leaders=[b for b in costs if value[b]==min(value.values())]
        require(set(leaders)<=set(front))
        best[str(w)]=leaders
    return dict(best=best,front=front,events=events,costs=costs)
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
