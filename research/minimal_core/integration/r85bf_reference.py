"""R85BF. Rows are sorted (dead mask, allocation). Distances -1 mean no finite separator."""
from collections import Counter
from itertools import combinations,product
from pathlib import Path
from time import process_time_ns as cpu
import json,sys,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bd_reference as bd
bb,bc,check=bd.bb,bd.bc,bd.check

def digest(x):
    return hashlib.sha256(json.dumps(x,separators=(',',':')).encode()).hexdigest()

def refine(obs,tr,pairs):
    dist={p:0 for p in pairs if obs[p[0]]!=obs[p[1]]}
    remaining=set(pairs)-dist.keys()
    levels=[len(set(obs))]
    while True:
        split={p for p in remaining if any(tuple(sorted((a,b))) in dist
               for a,b in zip(tr[p[0]],tr[p[1]]))}
        remaining.difference_update(split)
        dist.update(dict.fromkeys(split,len(levels)))
        levels.append(len(obs)-len({j for i,j in remaining}))
        if not split:break
    dist.update(dict.fromkeys(remaining,-1))
    return dist,levels

def panel(n,h,t,d):
    start=cpu()
    base=bb.optimum(bb.graph(n,h,t,d,-1),h)
    m=bb.people(base)
    def move(state,a):
        dead,g=state
        if a<2*n:
            p=a%n
            down={k for k in range(n) if dead&(2**k)}
            if a<n:
                down.add(p)
                if p in g:
                    j=g.index(p)
                    g=g[:j]+(n,)+g[j+1:]
            else:down.discard(p)
            return sum(2**k for k in down),g
        edges=bc.after(n,h,t,d,{i for i in range(n) if dead>>i&1})
        new=bd.solve(edges,h,m,g)
        if new is None:
            new=bb.optimum(edges,h)
        return dead,new
    seeds=[(0,base)]
    if n==6:
        seeds.extend([(5,(1,6,3,4,6,6)),(5,(5,6,1,4,6,6))])
    todo=seeds[:]
    arcs={}
    actions=range(2*n+1)
    while todo:
        s=todo.pop()
        if s in arcs:continue
        dead,g=s
        check(not (bb.people(g)&~d) and len(set(g)-{n})==n-g.count(n))
        check(all(p==n or not (dead>>p&1) for p in g))
        arcs[s]=[move(s,a) for a in actions]
        todo.extend(z for z in arcs[s] if z not in arcs)
    rows=sorted(arcs)
    ix={s:i for i,s in enumerate(rows)}
    tr=[[ix[z] for z in arcs[s]] for s in rows]
    obs=[bb.people(g) for dead,g in rows]
    ids=range(len(rows))
    pairs=list(combinations(ids,2))
    mid=cpu()
    dist,levels=refine(obs,tr,pairs)
    end=cpu()
    def sep(x,y):
        return -1 if x==y else dist[min(x,y),max(x,y)]
    cls=[next(j for j in range(i+1) if sep(i,j)<0) for i in ids]
    check(len(set(cls))==levels[-1]==levels[-2])
    check(len(levels)-2<=len(rows)-levels[0])
    for i,j in pairs:
        check((cls[i]==cls[j])==(sep(i,j)<0))
    for i in ids:
        check(obs[i]==obs[cls[i]])
        check(all(cls[z]==cls[u] for z,u in zip(tr[i],tr[cls[i]])))
        j=i
        for p in range(n):j=tr[j][n+p]
        check(obs[tr[j][-1]]==m)
        j,k=i,cls[i]
        x=y=0
        for _ in range(2*n+2):
            x+=obs[j]
            y+=obs[k]
            check(x==y and cls[j]==k)
            j=tr[j][x%(2*n+1)]
            k=cls[tr[k][y%(2*n+1)]]
        check(obs[j]==obs[k] and cls[j]==k)
    hist=Counter(dist.values())
    depth=max(dist.values(),default=-1)
    witness=None
    if depth>=0:
        i,j=next(p for p in pairs if dist[p]==depth)
        word=[]
        outputs=[[obs[i],obs[j]]]
        witness=[rows[i],rows[j],word,outputs]
        for r in reversed(range(depth)):
            a=next(a for a in actions if sep(tr[i][a],tr[j][a])==r)
            word.append(a)
            i,j=tr[i][a],tr[j][a]
            outputs.append([obs[i],obs[j]])
        check(all(x==y for x,y in outputs[:-1]) and obs[i]!=obs[j])
    data=dict(context=[n,h,t,d],states=len(rows),edges=len(rows)*len(actions),
              levels=levels,hist={str(k):v for k,v in hist.items()},
              graph=digest([rows,obs,tr]),distances=digest([dist[p] for p in pairs]))
    return data,depth,witness,[mid-start,end-mid,cpu()-end]

if __name__=='__main__':
    t0=cpu()
    panels=[]
    costs=[]
    best=-1
    for args in list(product([4],range(2),range(4),range(16)))+[(6,0,0,13)]:
        data,k,w,c=panel(*args)
        panels.append(data)
        costs.append(c)
        if k>best:
            best=k
            sample=[args,w]
    print(json.dumps(dict(panels=panels,depth=best,witness=sample),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-t0,phase_ns=list(map(sum,zip(*costs))))))
