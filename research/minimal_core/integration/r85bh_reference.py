"""R85BH. Frozen R85BF reachability prefix and imported refinement."""
from collections import Counter
from itertools import combinations,product
from pathlib import Path
from time import process_time_ns as cpu
import json,sys,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bd_reference as bd
bb,bc,check=bd.bb,bd.bc,bd.check

import r85bf_reference as bf

def panel(n,h,t,d,expected,prior):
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
    count=len(rows)
    stats={}
    codes=sorted(set(classes))
    full=list(ids)
    for target in (classes,full):
        tick=cpu()
        table=sorted(set(target))
        stored=[table.index(v) for v in target]
        reconstructed=[table[v] for v in stored]
        timing['full']+=cpu()-tick
        check(reconstructed==list(target))
    timing['model']+=cpu()-start
    sample=None
    def audit(key,side,target,raw):
        nonlocal sample
        tick=cpu()
        book={}
        witness=[0]*count
        for b,v,i in sorted(zip(side,target,ids)):
            line=book.setdefault(b,[])
            if not line or line[-1]!=v:line.append(v)
            witness[i]=len(line)-1
        timing['build']+=cpu()-tick
        tick=cpu()
        restored=[book[b][v] for b,v in zip(side,witness)]
        timing['lookup']+=cpu()-tick
        tick=cpu()
        retry=[]
        for b,v in zip(side,witness):
            candidates=sorted(target[i] for i in ids if side[i]==b)
            retry.append([z for j,z in enumerate(candidates) if not j or z!=candidates[j-1]][v])
        timing['filter']+=cpu()-tick
        tick=cpu()
        check(restored==retry==target)
        for i,j in enumerate(restored):
            check(obs[i]==obs[j] and all(classes[x]==classes[y] for x,y in zip(tr[i],tr[j])))
        width=max(map(len,book.values()))
        bits=(width-1).bit_length()
        check(max(witness)+1==width and (not bits or 2**(bits-1)<width<=2**bits))
        k=key+('_row' if raw else '_beh')
        stats[k]=[count,bits*count,width,sum(len(v)>1 for v in book.values()),len(book)]
        if key.endswith('_HS') and not raw:
            size=lambda a:len(json.dumps(a,separators=(',',':')).encode())
            stats[k].extend([size(sorted(book.items())),size(side)])
            if sample is None or width>sample[0]:
                b=min(b for b in book if len(book[b])==width)
                sample=[width,[n,h,t,d],key,b,book[b]]
        timing['verify']+=cpu()-tick

    for a in actions:
        side=[r[a] for r in tr]
        for raw,target in enumerate((classes,full)):
            audit('fail' if a<n else 'restore' if a<2*n else 'plan',side,target,raw)
        for k in list(stats):
            if ':' not in k and k.split('_')[0] in ('fail','restore','plan'):
                stats[str(a)+':'+k]=stats.pop(k)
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

        check(bf.digest([words,hist])==prior['policies'][mode]['digest'])
        timing['model']+=cpu()-before
        joint=list(zip(hist,state))
        for raw,target in enumerate((classes,full)):
            for name,side in [('H',hist),('S',state),('HS',joint)]:
                audit(mode+'_'+name,side,target,raw)
            a,b,c=(stats[mode+'_'+name+('_row' if raw else '_beh')][2] for name in ('H','S','HS'))
            check(c<=min(a,b))
    for k,v in stats.items():
        if k.endswith('_beh'):check(v[2]<=stats[k[:-3]+'row'][2])
    return stats,sample,[count,len(codes),count*(count-1).bit_length(),count*(len(codes)-1).bit_length()]

if __name__=='__main__':
    begin=cpu()
    timing=Counter()
    root=Path(__file__).parent.parent/'design'
    parent=lambda f:json.loads((root/f).read_text())['panels']
    contexts=parent('R85BF_RESULTS_20261217.json')
    prior_rows=parent('R85BG_RESULTS_20261218.json')
    check(len(contexts)==len(prior_rows)==129)
    totals={}
    full=[0]*4
    best=None
    data=[]
    for row,prior in zip(contexts,prior_rows):
        check(row['context']==prior['context'])
        stats,sample,base=panel(*row['context'],row,prior)
        data.append(stats)
        if best is None or sample[0]>best[0]:best=sample
        full=[a+b for a,b in zip(full,base)]
        for name,v in stats.items():
            k=name.split(':')[-1]
            old=totals.setdefault(k,[0]*len(v))
            totals[k]=[max(a,b) if j==2 else a+b for j,(a,b) in enumerate(zip(old,v))]
    check(full[:2]==[8457,6880])
    print(json.dumps(dict(full=full,totals=totals,sample=best,panels=data),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-begin,phases=timing)))
