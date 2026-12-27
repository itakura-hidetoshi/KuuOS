"""Current physical endpoint reads, with and without external change notices."""
from pathlib import Path
import runpy,sys,json,hashlib
from collections import Counter
k=runpy.run_path(str(Path(__file__).with_name('kansho_k4.py')))
require,fit,key,state=(k[n] for n in ('require','fit','key','state'))
def endpoints(w):return w[1],w[-2]  # fixed root, simple adjacency graph
def current(data,ref):
    bank={}
    if ref:
        for w,(p,i,j) in data.items():
            a,b=endpoints(w)
            bank[a]=i;bank[b]=j
    else:
        for w,c in data.items():
            for position,edge in enumerate(endpoints(w),1):
                if edge not in bank:bank[edge]=c[position]
    values=[(data[w][0],bank[w[1]],bank[w[-2]]) for w in data]
    require(values==list(data.values()))
    return values,len(bank)
def run(ref):
    adj=[set() for _ in range(32)]
    for a,b in k['k']['triangles' if ref else 'physical']():
        adj[a].add(b);adj[b].add(a)
    events=Counter()
    digest=hashlib.sha256()
    rows=[{arm:Counter() for arm in ['support','audit8','allEdges','notice','full']} for _ in range(2)]
    for r in range(32):
        paths=k['circuits'](adj,r)
        for seed in range(16):
            prev=None;book={};old=None
            for t in range(128):
                fresh=t%16==0 if t<64 else (t-64)%5==0
                if fresh:data=k['snapshot'](paths,seed,r,t,ref)
                truth=list(data.values())
                visible=tuple((w,y[0]) for w,y in data.items())
                changed=prev!=visible
                if fresh and not changed and old!=truth:
                    events['silentChanges']+=1
                for arm,s in rows[t>=64].items():
                    need=changed or (arm=='audit8' and t%8==0) or arm=='allEdges' or (arm=='notice' and fresh)
                    if arm=='full':
                        values=truth;cost=len(values)*2
                    elif need:
                        values,cost=current(data,ref)
                        if arm!='allEdges':book[arm]=fit(set(values),ref)[:2]
                    else:
                        m,decoder=book[arm]
                        bank={}
                        for w,c in data.items():
                            if m&1:bank[w[1]]=c[1]
                            if m&2:bank[w[-2]]=c[2]
                        values=[decoder.get((c[0],bank[w[1]] if m&1 else None,bank[w[-2]] if m&2 else None)) for w,c in data.items()]
                        cost=len(bank)
                    res,target=state(values),state(truth)
                    if arm in ('notice','allEdges'):require(values==truth)
                    s.update(dict(ticks=1,reads=cost,wrongRows=sum(i is not None and i!=j for i,j in zip(values,truth)),
                        falseSettled=int(res=='settled' and target!='settled'),missed=int(res!='settled' and target=='settled'),
                        statusError=int(res!=target),hold=int(res in ('empty','hold'))))
                    digest.update(repr((r,seed,t,arm,values,cost)).encode())
                old=truth;prev=visible
    # No hidden-state access for the detector. Test every single invisible endpoint flip.
    for r in range(32):
        paths=k['circuits'](adj,r)
        for e in sorted(adj[r]):
            before={w:(0,0,0) for w in paths}
            after={w:(0,int(w[1]==e),int(w[-2]==e)) for w in paths}
            require([(w,c[0]) for w,c in before.items()]==[(w,c[0]) for w,c in after.items()])
            require(state(list(before.values()))=='settled' and state(current(after,ref)[0])=='reader')
            events['stealthCounterexamples']+=1
    return dict(stats=rows,events=events,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
