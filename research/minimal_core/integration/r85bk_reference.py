"""R85BK. Frozen R85BF reachability prefix and imported refinement."""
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
        return [x for x in qset if model[v][x][a]==y][r]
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
    def stamp(tab):
        return digest(compact(sorted(tab.items())))
    def exercise(v,env,mode,events,trust):
        table=None
        init=(0,)*8
        mem=0
        requests=cold=first=builds=evicts=res=loss=0
        sup=peak=0
        answers=[]
        size=sys.getsizeof
        monitor=size(init) if mode in 'AT' else 0
        begin=cpu()
        for tick,batch in enumerate(events):
            startslot=cpu()
            score=sum(init) if mode in 'AT' else 0
            if mode=='A':wanted=score>=3
            elif mode=='T':wanted=table is not None and score>0
            else:wanted=mode=='R'
            sup+=cpu()-startslot
            if not wanted and table is not None:
                table=None
                evicts+=1
            if wanted and table is None:
                table=build(v)
                check(stamp(table)==trust)
                builds+=1
            active=int(bool(batch))
            if active and table is None:
                cold+=1
                if env=='burst' and tick%64==48:first+=1
                if mode=='T':
                    table=build(v)
                    check(stamp(table)==trust)
                    builds+=1
            if table is not None:res+=1
            if active:
                requests+=len(batch)
                if table is None:
                    answers.extend(scan(v,a,y,r) for a,y,r in batch)
                else:
                    answers.extend(pred(table,a,y,r) for a,y,r in batch)
            before=cpu()
            if mode in 'AT':
                init=init[1:]+(active,)
            sup+=cpu()-before
            if active:peak=max(peak,cpu()-startslot)
            if mode=='A':loss+=(score-8*active)**2
        elapsed=cpu()-begin
        check(answers==[x for batch in truth[env] for x in batch])
        cost=dict(loop=elapsed,monitor=sup,peak=peak,table_bytes=footprint,
                  policy_bytes=monitor,byte_slots=res*footprint+512*monitor)
        return [requests,cold,first,builds,evicts,res,loss,bf.digest(answers)],cost
    for v in range(2):
        initial=build(v)
        trust=stamp(initial)
        footprint=sys.getsizeof(initial)+sum(sys.getsizeof(k)+sys.getsizeof(vals) for k,vals in initial.items())
        queries=[(a,model[v][q][a],initial[a,model[v][q][a]].index(q),q) for q in qset for a in actions]
        initial.pop(min(initial))
        check(stamp(initial)!=trust)
        del initial
        check(all(scan(v,a,y,r)==q for a,y,r,q in queries))
        truth={}
        for env in ('dense','sparse','switch','burst'):
            events=[]
            truth[env]=[]
            for j in range(512):
                active={'dense':True,'sparse':j%64==0,'switch':j//128%2==1 or j%64==0,'burst':j%64>=48}[env]
                batch=[queries[(64*j+k)%len(queries)] for k in range(64)] if active else []
                events.append([b[:3] for b in batch])
                truth[env].append([b[3] for b in batch])
            results={}
            costs={}
            for mode in 'RSTA':
                results[mode],costs[mode]=exercise(v,env,mode,events,trust)
            check(len({a[-1] for a in results.values()})==1)
            if env=='burst':check(results['A'][2]==8)
            panels.append([[n,h,t,d,v,env],results])
            timing.append(costs)
    return count

if __name__=='__main__':
    start=cpu()
    timing=[]
    panels=[]
    root=Path(__file__).parent.parent/'design'
    contexts=json.loads((root/'R85BF_RESULTS_20261217.json').read_text())['panels']
    count=sum(panel(*row['context'],row) for row in contexts)
    check(count==157090 and len(panels)==24)
    print(json.dumps(dict(edges=count,panels=panels),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
