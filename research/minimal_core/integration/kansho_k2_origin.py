"""K2 generated observation. Evidence paths are never merged by equal readings."""
from pathlib import Path
import runpy,sys,json
from collections import Counter
base=runpy.run_path(str(Path(__file__).with_name('kansho_k2.py')))
check=base['check']

def derive(adj,root,live,bias,calibration,g,ref):
    # Rooted 2-step alternatives and the direct return at this same root.
    # Each real vertex of the truncated solid defines a triangle of faces.
    witnesses=[]
    for a,i in adj[root]:
        for b,j in adj[a]:
            for end,k in adj[b]:
                if end!=root or a>=b:continue
                if not {i,j,k}<=live:continue
                walk=((root,a,i),(a,b,j),(b,root,k))
                signed=[(g[v]-g[u]+bias.get(z,0)*(1 if u<v else -1))%5
                        for u,v,z in walk]
                # Local phase comparison against itself only after full transport.
                if ref:
                    returned=(sum(signed)+g[root])%5
                else:
                    returned=g[root]
                    for shift in signed:returned=(returned+shift)%5
                # Observer description depends on the available route too.
                reader=(root,calibration[i],calibration[k])
                witnesses.append((walk,reader,(returned-g[root])%5))
    return tuple(witnesses)

def contemplate(adj,root,live,bias,calibration,g,ref):
    rows=derive(adj,root,live,bias,calibration,g,ref)
    if not rows:return 'missing',rows
    if any(v!=0 for path,o,v in rows):return 'obstructed',rows
    if len({o for path,o,v in rows})!=1:return 'readerConflict',rows
    return 'settled',rows

def test(ref):
    adj=base['graph'](ref)
    counts=Counter()
    for root in range(32):
        for mode,expect in [('nominal','settled'),('missing','missing'),('reader','readerConflict'),
                            ('fault','obstructed'),('shrink','settled')]:
            prior=None
            for seed in range(8):
                g=[base['mix'](seed,i,0)%5 for i in range(32)]
                edge=min(i for _,i in adj[root])
                live=set() if mode=='missing' else set(range(90))
                if mode=='shrink':live.remove(edge)
                bias={edge:1} if mode=='fault' else {}
                calibration=[int(mode=='reader' and z==edge) for z in range(90)]
                state,rows=contemplate(adj,root,live,bias,calibration,g,ref)
                check(state==expect)
                check(prior is None or prior==(state,rows))
                prior=state,rows
                check(len({r[0] for r in rows})==len(rows))
                check(all(path[0][0]==root==path[-1][1] for path,_,_ in rows))
                if mode=='nominal':
                    check(len(rows)==len(adj[root]))
                    check(len({r[2] for r in rows})==1)
                if mode=='shrink':check(len(rows)==len(adj[root])-2)
                counts[state]+=1
    return counts
if __name__=='__main__':print(json.dumps(test(sys.argv[1]=='reference'),sort_keys=True))
