"""R85BL. Frozen R85BF reachability prefix and imported refinement."""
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
    import struct
    def stamp(tab):return digest(compact(sorted(tab.items())))
    def accept(header,live):return header==tags[v] and live
    def frame(kind,j,x,y):
        return struct.pack('>32sBBBB',tags[v],kind,j,x,y)
    for v in range(2):
        initial=build(v)
        trusted=stamp(initial)
        footprint=sys.getsizeof(initial)+sum(sys.getsizeof(k)+sys.getsizeof(values) for k,values in initial.items())
        queries=[(a,model[v][q][a],initial[a,model[v][q][a]].index(q),q) for q in qset for a in actions]
        del initial
        for env in ['sync','stagger','mixed']:
            events=[]
            for j in range(128):
                batches=[]
                for x in nodes:
                    demand={'sync':j%64>=48,'stagger':(j+16*x)%64>=48,
                            'mixed':(True,j%16==0,j%64>=48,j//32%2==1)[x]}[env]
                    batches.append([queries[(64*(4*j+x)+k)%len(queries)] for k in range(64)] if demand else [])
                events.append(batches)
            truth=[q for batches in events for batch in batches for a,y,r,q in batch]
            results={}
            costs={}
            for mode in 'RADC':
                tables=[None]*4
                histories=[(0,)*8]*4
                old=[None]*4
                output=[]
                totals=Counter()
                loads=[0]*4
                monitor=construct=service=peak=0
                audit=[]
                policies=sys.getsizeof(histories)+sum(sys.getsizeof(m) for m in histories)
                start=cpu()
                for j,batches in enumerate(events):
                    tick=cpu()
                    scores=[sum(m) for m in histories]
                    if mode in 'DC':
                        route,signals=decide(scores,mode=='C')
                        packets=[frame(kind,j,x,y)+bytes([scores[x]]) for kind,x,y in signals]
                        totals['control']+=len(packets)
                        totals['control_bytes']+=sum(map(len,packets))
                        awake=[p is None for p in route]
                    else:
                        route=[None]*4
                        awake=[mode=='R' or score>=3 for score in scores]
                    totals['switches']+=sum(a!=b for a,b in zip(route,old))
                    old=route
                    totals['simultaneous']+=int(awake.count(False)>=2)
                    totals['resident']+=sum(awake)
                    k0=cpu()
                    monitor+=k0-tick
                    for x in nodes:
                        if awake[x] and tables[x] is None:
                            temp=build(v)
                            check(stamp(temp)==trusted)
                            tables[x]=temp
                            del temp
                            totals['build']+=1
                    for x in nodes:
                        if not awake[x] and tables[x] is not None:
                            tables[x]=None
                            totals['evict']+=1
                    k1=cpu()
                    construct+=k1-k0
                    for x,batch in enumerate(batches):
                        if not batch:continue
                        p=route[x]
                        if p is not None:
                            check(awake[p] and route.count(p)==1 and linked(x,p,mode=='C'))
                            request=frame(3,j,x,p)+b''.join(struct.pack('>BHH',a,y,r) for a,y,r,q in batch)
                            check(accept(request[:32],tables[p] is not None) and request[:36]==frame(3,j,x,p))
                            payload=struct.iter_unpack('>BHH',request[36:])
                            response=frame(4,j,p,x)+b''.join(struct.pack('>H',pred(tables[p],a,y,r)) for a,y,r in payload)
                            check(response[:36]==frame(4,j,p,x))
                            output.extend(z[0] for z in struct.iter_unpack('>H',response[36:]))
                            totals['remote']+=1
                            totals['data_bytes']+=len(request)+len(response)
                            loads[p]+=1
                            audit.append((request,batch))
                        elif awake[x]:
                            output.extend(pred(tables[x],a,y,r) for a,y,r,q in batch)
                            loads[x]+=1
                            totals['own']+=1
                        else:
                            output.extend(scan(v,a,y,r) for a,y,r,q in batch)
                            totals['scan']+=1
                            loads[x]+=1
                    k2=cpu()
                    service+=k2-k1
                    for x in nodes:
                        histories[x]=histories[x][1:]+(int(bool(batches[x])),)
                    monitor+=cpu()-k2
                    peak=max(peak,cpu()-tick)
                elapsed=cpu()-start
                check(output==truth)
                for req,batch in audit:
                    for head,ready in ((tags[1-v],True),(req[:32],False)):
                        valid=accept(head,ready)
                        check(not valid)
                        check([scan(v,a,y,r) for a,y,r,q in batch]==[q for a,y,r,q in batch])
                        totals['fallback']+=1
                results[mode]=[dict(totals),loads,bf.digest(output)]
                costs[mode]=dict(loop=elapsed,monitor=monitor,build=construct,service=service,peak=peak,
                     table=footprint,history=policies,table_slots=footprint*totals['resident'])
            panels.append([[n,h,t,d,v,env],results])
            timing.append(costs)
    return count

nodes=range(4)
def linked(x,y,cut):return (x-y)%4 in (1,3) and not(cut and {x,y}=={0,1})

def decide(scores,cut):
    signals=[(0,x,y) for x in nodes for y in nodes if linked(x,y,cut)]
    ask={}
    for i in nodes:
        if scores[i]<3:
            top=min([i]+[y for y in nodes if linked(i,y,cut)],key=lambda z:(-scores[z],z))
            if top!=i:ask[i]=top
    grant={y:min(x for x in nodes if ask.get(x)==y) for y in set(ask.values())}
    signals.extend((1,x,y) for x,y in ask.items())
    signals.extend((2,y,x) for y,x in grant.items())
    return [y if (y:=ask.get(x)) is not None and grant.get(y)==x and x not in grant else None for x in nodes],signals

def exhaustive():
    stats=Counter()
    trace=hashlib.sha256()
    for scores in product(range(9),repeat=4):
        low=[x for x in nodes if scores[x]<3]
        failed=[x for x in low if (x+1)%4 in low]
        stats['stale_vectors']+=bool(failed)
        stats['stale_clients']+=len(failed)
        for cut in (False,True):
            route,_=decide(scores,cut)
            for x,p in enumerate(route):
                if p is not None:
                    check(x in low and linked(x,p,cut) and route[p] is None and route.count(p)==1)
            check(route.count(None)>=2)
            stats['checked']+=1
            stats['both_'+str(int(cut))]+=route.count(None)==2
            trace.update(bytes(4 if p is None else p for p in route))
    return [dict(stats),trace.hexdigest()]

if __name__=='__main__':
    start=cpu()
    timing=[]
    panels=[]
    root=Path(__file__).parent.parent/'design'
    contexts=json.loads((root/'R85BF_RESULTS_20261217.json').read_text())['panels']
    count=sum(panel(*row['context'],row) for row in contexts)
    check(count==157090 and len(panels)==18)
    print(json.dumps(dict(edges=count,panels=panels,audit=exhaustive()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
