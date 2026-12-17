"""R85BG. Frozen R85BF reachability prefix and imported refinement."""
from collections import Counter
from itertools import combinations,product
from pathlib import Path
from time import process_time_ns as cpu
import json,sys,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bd_reference as bd
bb,bc,check=bd.bb,bd.bc,bd.check

import r85bf_reference as bf

def panel(n,h,t,d,expected):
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
    dist,levels=bf.refine(obs,tr,pairs)
    end=cpu()
    check(bf.digest([rows,obs,tr])==expected['graph'])
    check(bf.digest([dist[p] for p in pairs])==expected['distances'])
    def sep(i,j):
        return -1 if i==j else dist[min(i,j),max(i,j)]
    classes=[next(j for j in range(i+1) if sep(i,j)<0) for i in ids]
    eligible=[p for p in pairs if dist[p]>0]
    impossible=[p for p in pairs if dist[p]<0]
    blocks=blocked=0
    certificate=None
    for o in sorted(set(obs)):
        group=[i for i in ids if obs[i]==o]
        if len({classes[i] for i in group})<2:continue
        blocks+=1
        proof=[]
        for a in actions:
            if all(tr[i][a]==i for i in group):
                proof.append('idle')
                continue
            witness=next(((i,j) for i,j in combinations(group,2) if sep(i,j)>=0 and
                          sep(tr[i][a],tr[j][a])<0),None)
            if witness is None:break
            proof.append(witness)
        else:
            blocked+=1
            if certificate is None:
                certificate=[o,proof]
    init=cpu()
    result={}
    costs=[]
    for mode in 'FRG':
        before=cpu()
        state=list(ids)
        hist=[(o,) for o in obs]
        words=[() for _ in ids]
        for _ in range(3):
            groups={}
            for i in ids:groups.setdefault(hist[i],[]).append(i)
            for past,group in groups.items():
                if mode=='F':a=sum(past)%len(actions)
                elif mode=='R':a=2*n
                else:
                    def score(a):
                        return sum(obs[tr[state[i]][a]]!=obs[tr[state[j]][a]]
                                   for i,j in combinations(group,2))
                    a=max(actions,key=score)
                for i in group:
                    words[i]+=(a,)
                    state[i]=tr[state[i]][a]
                    hist[i]+=(obs[state[i]],)
        done=cpu()
        check(all(hist[i]==hist[j] for i,j in impossible))
        check(all(hist[i][:dist[i,j]]==hist[j][:dist[i,j]] for i,j in eligible))
        found=[sum(hist[i][:k+1]!=hist[j][:k+1] for i,j in eligible) for k in (1,2,3)]
        merged=sum(hist[i]==hist[j] and sep(state[i],state[j])<0 for i,j in eligible)
        open_count=len(eligible)-found[-1]-merged
        check(open_count>=0)
        for j in state:
            for a in range(n,2*n):j=tr[j][a]
            check(obs[tr[j][2*n]]==m)
        result[mode]=dict(found=found,merged=merged,remaining=open_count,
            people=sum(obs[j].bit_count() for j in state),baseline=sum(obs[j]==m for j in state),
            digest=bf.digest([words,hist]))
        costs.append([done-before,cpu()-done])
    return dict(context=[n,h,t,d],states=len(rows),eligible=len(eligible),never=len(impossible),
        blocks=blocks,blocked=blocked,policies=result),certificate,[mid-start,end-mid,init-end,costs]

if __name__=='__main__':
    start=cpu()
    expected=json.loads((Path(__file__).parent.parent/'design/R85BF_RESULTS_20261217.json').read_text())['panels']
    check(len(expected)==129)
    panels=[]
    sample=None
    costs=[]
    for row in expected:
        result,proof,cost=panel(*row['context'],row)
        if proof and not sample:sample=[row['context'],proof]
        costs.append(cost)
        panels.append(result)
    check(sum(p['states'] for p in panels)==8457)
    print(json.dumps(dict(panels=panels,certificate=sample),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,
        phases=[sum(c[j] for c in costs) for j in range(3)],
        policy={m:[sum(c[3][i][j] for c in costs) for j in range(2)] for i,m in enumerate('FRG')})))
