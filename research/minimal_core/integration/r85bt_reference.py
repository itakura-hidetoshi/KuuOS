"""R85BT. Frozen R85BF reachability prefix and imported refinement."""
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
    qset=sorted(set(classes))
    nxt={q:tuple(classes[j] for j in tr[q]) for q in qset}
    check(all(nxt[classes[i]]==tuple(classes[j] for j in tr[i]) for i in ids))
    import struct
    from statistics import median
    compact=lambda obj:json.dumps(obj,separators=(',',':')).encode()
    digest=lambda b:hashlib.sha256(b).digest()
    model=[nxt,{q:tuple(nxt[z][-1] if a<n else z for a,z in enumerate(nxt[q])) for q in qset}]
    tags=[digest(compact([v,expected['graph'],sorted(tab.items())])) for v,tab in enumerate(model)]
    def build(v):
        from itertools import groupby
        rows0=sorted((a,model[v][q][a],q) for a in actions for q in qset)
        return {k:[item[2] for item in group] for k,group in groupby(rows0,key=lambda x:x[:2])}
    def scan(v,a,y,r):
        matches=[]
        for x in qset:
            if model[v][x][a]==y:matches.append(x)
        return matches[r]
    def pred(tab,a,y,r):
        z=tab.get((a,y),())
        return z[r] if r<len(z) else None
    check([n,h,t,d]==expected['context'])
    count=0
    for v in range(2):
        table=build(v)
        for i in ids:
            for a in actions:
                q=classes[i]
                y=model[v][q][a]
                check(y==classes[tr[tr[i][a]][-1] if v and a<n else tr[i][a]])
                r=table[a,y].index(q)
                check(pred(table,a,y,r)==scan(v,a,y,r)==q)
                count+=1
        del table
    if (n,h,t,d) not in ((4,0,0,15),(4,1,0,15),(6,0,0,13)):return count
    import struct
    def buckets(v,a,wanted=None):
        from itertools import groupby
        seq=sorted((model[v][x][a],x) for x in qset)
        return {y:[x for _,x in group] for y,group in groupby(seq,key=lambda z:z[0])
                if wanted is None or y in wanted}
    def changed(old,new,a):
        return [model[old][x][a] for x in qset]!=[model[new][x][a] for x in qset]
    from time import perf_counter_ns as wall
    ctx=[n,h,t,d]
    def cert(a,y,z):return digest(compact([ctx,a,y,z]))
    def page(v,a):return {y:cert(a,y,z) for y,z in buckets(v,a).items()}
    def valid(p,a,b):return all(p.get(y)==cert(a,y,z) for y,z in b.items())
    def authorize(v,header):return header==digest(compact([v,expected['graph'],sorted(model[v].items())]))
    neg=Counter()
    for v in range(2):
        check(not authorize(v,tags[1-v]))
        neg['staleTag']+=1
        for a in actions:
            b=buckets(v,a)
            p=page(v,a)
            check(valid(p,a,b))
            y=min(p)
            p[y]=bytes([p[y][0]^1])+p[y][1:]
            check(not valid(p,a,{y:b[y]}))
            neg['corrupt']+=1
            if changed(1-v,v,a):
                check(not valid(page(1-v,a),a,b))
                neg['oldPage']+=1
    oracle=[build(v) for v in range(2)]
    for ix0,env in enumerate(['hot','sweep','shift']):
        data=[]
        for j in range(512):
            v=j//32%2
            a={'hot':n+j%2,'sweep':j%(2*n+1),'shift':(j//64+j%2)%(2*n+1)}[env]
            truth=[qset[(64*j+k)%len(qset)] for k in range(64)]
            ys=[model[v][q][a] for q in truth]
            requests=[(y,oracle[v][a,y].index(q)) for q,y in zip(truth,ys)]
            data.append((v,a,requests,truth))
        results={}
        costs={}
        order='FDLR'
        shift=(len(panels))%4
        for mode in order[shift:]+order[:shift]:
            cache={}
            old=None
            seen=set()
            stat=Counter()
            perf=Counter()
            output=[]
            for v,a,requests,truth in data:
                begin=wall()
                t0=cpu()
                if old!=v:
                    check(authorize(v,tags[v]))
                    stat['epochs']+=1
                    if mode!='R':
                        for u in actions:
                            if u in cache:
                                if mode!='F' and not changed(old,v,u):
                                    stat['reused']+=1
                                    continue
                                del cache[u]
                                stat['invalidated']+=1
                            if mode!='L':
                                cache[u]=page(v,u)
                                stat['generated']+=1
                    old=v
                t1=cpu()
                if mode=='L':
                    if a in cache:
                        cache[a]=cache.pop(a)
                        stat['hit']+=1
                    else:
                        if len(cache)==2:
                            del cache[next(iter(cache))]
                            stat['evict']+=1
                        stat['regen']+=int(a in seen)
                        seen.add(a)
                        cache[a]=page(v,a)
                        stat['generated']+=1
                t2=cpu()
                if mode=='R':
                    answers=[scan(v,a,y,r) for y,r in requests]
                    stat['scans']+=len(requests)
                else:
                    b=buckets(v,a,{y for y,r in requests})
                    check(valid(cache[a],a,b))
                    answers=[b[y][r] for y,r in requests]
                    del b
                t3=cpu()
                elapsed=wall()-begin
                check(answers==truth)
                output.extend(answers)
                length=32*sum(map(len,cache.values()))
                stat['byteSlots']+=length
                stat['peak']=max(stat['peak'],length)
                perf.update(dict(update=t1-t0,monitor=t2-t1,resolve=t3-t2,total=t3-t0,wall=elapsed,
                                 late=int(elapsed>5000000)))
            results[mode]=[dict(stat),bf.digest(output)]
            costs[mode]=dict(perf)
        panels.append([ctx+[env],results,dict(neg)])
        timing.append(costs)
    return count

if __name__=='__main__':
    start=cpu()
    timing=[]
    panels=[]
    root=Path(__file__).parent.parent/'design'
    contexts=json.loads((root/'R85BF_RESULTS_20261217.json').read_text())['panels']
    count=sum(panel(*row['context'],row) for row in contexts)
    check(count==157090 and len(panels)==9)
    print(json.dumps(dict(edges=count,panels=panels),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
