"""R85BN. Frozen R85BF reachability prefix and imported refinement."""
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
            paths={}
            for mode in 'FLTEG':
                avoid=[None]*4
                path=[]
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
                    route,signals,avoid=decide(scores,mode,avoid,totals)
                    packets=[frame(kind,j,x,y)+bytes([b]) for kind,x,y,b in signals]
                    totals['control']+=len(packets)
                    totals['control_bytes']+=sum(map(len,packets))
                    awake=[p is None for p in route]
                    path.append(route)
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
                    if mode=='G':
                        reduced=trim([sum(m) for m in histories],avoid)
                        totals['expired']+=reduced.count(None)-avoid.count(None)
                        avoid=reduced
                    totals['retained']+=4-avoid.count(None)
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
                if mode in 'TG':check(path==paths['L'])
                paths[mode]=path
                for other in ['F','L','T']:
                    if other not in paths:continue
                    diff=[(j,x) for j in range(128) for x in nodes if path[j][x]!=paths[other][j][x]]
                    totals['vs'+other]=len(diff)
                    totals['busy'+other]=sum(bool(events[j][x]) for j,x in diff)
                totals['path']=bf.digest(path)
                results[mode]=[dict(totals),loads,bf.digest(output)]
                costs[mode]=dict(loop=elapsed,monitor=monitor,build=construct,service=service,peak=peak,
                     table=footprint,history=policies+sys.getsizeof(avoid),table_slots=footprint*totals['resident'])
            panels.append([[n,h,t,d,v,env],results])
            timing.append(costs)
    return count

nodes=range(4)
def linked(x,y,cut):return (x-y)%4 in (1,3) and not(cut and {x,y}=={0,1})

def wave(scores,cut,free,avoid,o):
    order=[(o+i)%4 for i in nodes]
    priority=sorted(order,key=lambda i:-scores[i])
    ask={}
    for i in free:
        if scores[i]>=3:continue
        higher=priority[:priority.index(i)]
        options=[y for y in higher if y in free and linked(y,i,cut)]
        if options:
            ask[i]=next((y for y in options if y!=avoid[i]),options[0])
    grant={p:next(i for i in order if ask.get(i)==p) for p in set(ask.values())}
    route=[ask[i] if i in ask and grant[ask[i]]==i and i not in grant else None for i in nodes]
    return route,ask,grant

def decide(scores,mode,avoid,stats):
    cut=mode=='C'
    o=int(mode=='P')
    blank=[None]*4
    edges=[(x,p) for x in nodes for p in nodes if linked(x,p,cut)]
    signals=[(0,x,p,scores[x]) for x,p in edges]
    a,ask,g=wave(scores,cut,nodes,avoid,o)
    signals.extend((1,x,p,scores[x]) for x,p in ask.items())
    signals.extend((2,p,x,scores[p]) for p,x in g.items())
    stats['released']+=len(g)-4+a.count(None)
    memory=[ask.get(x) if a[x] is None else None for x in nodes]
    if mode=='L':
        base=wave(scores,cut,nodes,blank,o)[1]
        stats['reordered']+=sum(p!=base[x] for x,p in ask.items())
    elif mode=='F':memory=blank
    route=a[:]
    if mode!='D':
        free=[x for x in nodes if a[x] is None and x not in a]
        signals.extend((5,x,p,int(x in free)) for x,p in edges)
        b,u,v=wave(scores,cut,free,blank,o)
        signals.extend((6,x,p,scores[x]) for x,p in u.items())
        signals.extend((7,p,x,scores[p]) for p,x in v.items())
        for x,p in enumerate(b):
            if p is not None:
                check(x in free and p in free)
                route[x]=p
                stats['extra']+=1
    for x,p in enumerate(route):
        check(a[x] is None or p==a[x])
        if p is not None:
            check(scores[x]<3 and (x,p) in edges and route[p] is None and route.count(p)==1)
    if mode=='E':
        for x in nodes:
            if route[x] is not None and memory[x] is not None:
                memory[x]=None
                stats['expired']+=1
    return route,signals,memory

def trim(scores,m):
    out=[None]*4
    for x,p in enumerate(m):
        if p is None:continue
        higher=sorted([j for j in nodes if linked(x,j,False) and
                       (scores[j],-j)>(scores[x],-x)],key=lambda j:(-scores[j],j))
        if scores[x]<3 and len(higher)==2 and p==higher[0]:out[x]=p
    return out

def exhaustive():
    stats=Counter()
    examples={}
    cycles={}
    for mode in 'FLTEG':
        m=[None]*4
        cycles[mode]=[]
        for _ in range(8):
            r,_,m=decide([0]*4,mode,m,Counter())
            if mode=='G':m=trim([0]*4,m)
            cycles[mode].append(r)
    def test(s,cut,m):
        r,sig,z=decide(s,'C' if cut else 'T',m,Counter())
        return [sorted((x,p) for k,x,p,_ in sig if k==1),r,z]
    for prev in product(range(9),repeat=4):
        r,_,m=decide(prev,'T',[None]*4,Counter())
        e=[p if r[x] is None else None for x,p in enumerate(m)]
        for s in product(*(range(max(0,i-1),min(i+2,9)) for i in prev)):
            g=trim(s,m)
            stats['pairs']+=2
            if m==e==g:continue
            for cut in (False,True):
                a=test(s,cut,m)
                for name,b in [('E',e),('G',g)]:
                    if m==b:continue
                    stats[name+'changed']+=1
                    t=test(s,cut,b)
                    for key,u,v in zip(('ask','route','next'),a,t):
                        stats[name+key]+=int(u!=v)
                    if name=='G':check(a==t)
                    if a[1]!=t[1] and name not in examples:
                        examples[name]=[prev,s,cut,m,b,a,t]
    check(stats['pairs']==2*25**4)
    return [dict(stats),examples,cycles]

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
