"""R85BS. Frozen R85BF reachability prefix and imported refinement."""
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
    def stamp(tab):return digest(compact(sorted(tab.items())))
    def accept(header,live):return header==tags[v] and live
    def frame(kind,j,x,y):
        return struct.pack('>32sBBBB',tags[v],kind,j,x,y)
    for v in range(2):
        initial=build(v)
        trusted=stamp(initial)
        footprint=sys.getsizeof(initial)+sum(sys.getsizeof(k)+sys.getsizeof(values) for k,values in initial.items())
        queries=[(a,model[v][q][a],initial[a,model[v][q][a]].index(q),q) for q in qset for a in actions]
        def cert(index,key,values):return digest(tags[index]+compact([key,values]))
        setup=cpu()
        proof={k:cert(v,k,z) for k,z in initial.items()}
        setup=cpu()-setup
        check(all(cert(1-v,k,z)!=proof[k] for k,z in initial.items()))
        def lookup(tab,batch):return [pred(tab,a,t,r) for a,t,r,_ in batch]
        def partial(batch):
            sub={(a,y):[] for a,y,_,_ in batch}
            selected=sorted({a for a,_ in sub})
            for q in qset:
                row=model[v][q]
                for a in selected:
                    dest=sub.get((a,row[a]))
                    if dest is not None:dest.append(q)
            return sub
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
            proofs={}
            for mode in 'TDMBQ':
                cache=[]
                slept=False
                loans=[]
                decisions=[]
                moved=live=False
                window=[]
                log=[]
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
                    eligible=tuple(x for x in nodes if scores[x]==0) if mode in 'BQ' and j>=8 else ()
                    attempt=mode!='T' and not live and trigger(window,path,scores)
                    if mode!='T' and not live:window=(window+[scores])[-4:]
                    proposal=None
                    loan=None
                    verdict=0
                    if attempt or live:
                        fresh=avoid if live else [p if old[x] is None else None for x,p in enumerate(avoid)]
                        key=(tags[v],tuple(scores),tuple(fresh),eligible)
                        if attempt:totals['review']+=1
                        if attempt and mode in 'MQ' and key in cache:
                            totals['hit']+=1
                            slept=True
                            verdict=1
                        else:
                            if attempt:
                                totals['evaluated']+=1
                                if slept:totals['wake']+=1
                                slept=False
                            info=Counter()
                            trial=decide(scores,'E',fresh,info)
                            ready,loan=capacity(trial[0],eligible)
                            if not ready and live:
                                x=max(x for x in nodes if trial[0][x] is not None)
                                trial[0][x]=None
                                totals['localize']+=1
                                ready,loan=capacity(trial[0],eligible)
                                check(ready)
                            if ready:
                                if attempt:
                                    live=True
                                    totals['transfer']+=1
                                    totals['at']=j
                                    cache.clear()
                                    verdict=2
                                totals.update(info)
                                proposal=trial
                            else:
                                verdict=1
                                if mode in 'MQ':
                                    cache.append(key)
                                    if len(cache)>2:cache.pop(0)
                        if verdict==1:totals['hold']+=1
                    if proposal is None:proposal=decide(scores,'T',avoid,totals)
                    route,signals,avoid=proposal
                    if loan is not None:
                        check(loan in eligible and route[loan] is not None)
                        totals['loan']+=1
                    loans.append(loan)
                    decisions.append(verdict)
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
                at=totals.get('at',128)
                if mode!='T':check(path[:at]==paths['T'][:at])
                proofs[mode]=(path,decisions,loans,at)
                if mode in 'MQ':check(proofs[mode]==proofs[{'M':'D','Q':'B'}[mode]])
                totals['auditPath']=bf.digest([decisions,loans])
                paths[mode]=path
                outages(paths,mode,events,totals,loans,at)
                for other in ['T','D','B']:
                    if other not in paths:continue
                    diff=[(j,x) for j in range(128) for x in nodes if path[j][x]!=paths[other][j][x]]
                    totals['vs'+other]=len(diff)
                    totals['busy'+other]=sum(bool(events[j][x]) for j,x in diff)
                totals['path']=bf.digest(path)
                results[mode]=[dict(totals),loads,bf.digest(output)]
                costs[mode]=dict(loop=elapsed,monitor=monitor,build=construct,service=service,peak=peak,
                     table=footprint,history=policies+sys.getsizeof(avoid),table_slots=footprint*totals['resident'])
            from time import perf_counter_ns as wall
            samples={u:{'G':[],'S':[]} for u in (False,True)}
            metrics={'setup':setup if env=='sync' else 0,'bytes':32*len(proof) if env=='sync' else 0}
            stat=Counter()
            trace=hashlib.sha256()
            seen=set()
            for j,x in enumerate(loans):
                if x is None or j//8 in seen:continue
                seen.add(j//8)
                y,=[z for z in nodes if path[j][z] is not None and z!=x]
                check(path[j][x] is not None and path[j][x]!=path[j][y])
                def batch(z):
                    return [queries[(64*(4*j+z)+k)%len(queries)] for k in range(64)]
                own,other,work=batch(x),batch(y),batch(4)
                def walk(b):return [scan(v,a,t,r) for a,t,r,_ in b]
                for busy in (False,True):
                    for state in ('valid','wrong','expired'):
                        lease=(tags[1-v] if state=='wrong' else tags[v],j-int(state=='expired'))
                        stat['trials']+=1
                        stat['uncheckedConflict']+=busy
                        stat['uncheckedInvalid']+=state!='valid'
                        truth0=[q for b in ([work,own,other] if busy else [own,other]) for a,t,r,q in b]
                        order='GSA'
                        offset=stat['trials']%3
                        for alg in order[offset:]+order[:offset]:
                            w0=wall()
                            c0=cpu()
                            use=usable(lease,tags[v],j,busy)
                            c1=cpu()
                            ans=(walk(work) if alg=='G' else lookup(partial(work),work)) if busy else []
                            c2=cpu()
                            alarm=known=False
                            route0=alg
                            if alg=='A':
                                hist=samples[use]
                                if not hist['G']:route0='G'
                                elif not hist['S']:route0='S'
                                else:
                                    known=True
                                    left=5000000-(cpu()-c0)
                                    route0='G' if max(hist['G'])<=left else 'S'
                                    alarm=min(max(hist['G']),max(hist['S']))>left
                            c3=cpu()
                            if route0=='G' and use:
                                ans.extend(walk(own))
                                c4=c5=cpu()
                            else:
                                tab=build(v) if route0=='G' else partial(own)
                                c4=cpu()
                                if not use:
                                    if route0=='G':check(stamp(tab)==trusted)
                                    else:check(all(cert(v,k,z)==proof[k] for k,z in tab.items()))
                                c5=cpu()
                                ans.extend(lookup(tab,own))
                                del tab
                            c6=cpu()
                            ans.extend(walk(other) if route0=='G' else lookup(partial(other),other))
                            c7=cpu()
                            if alg=='A':
                                hist[route0].append(c7-c3)
                                del hist[route0][:-4]
                            c8=cpu()
                            dt=wall()-w0
                            check(ans==truth0 and use==(state=='valid' and not busy))
                            stat[alg+'Loan']+=use
                            stat[alg+'Answers']+=len(ans)
                            trace.update(compact([j,x,y,busy,state,alg,use,ans]))
                            m=metrics.setdefault(alg,Counter())
                            m.update(dict(count=1,judge=c1-c0+c3-c2+c8-c7,ordinary=c2-c1,
                                own=c4-c3,verify=c5-c4,lookup=c6-c5,shared=c7-c6,total=c8-c0,wall=dt))
                            m['via'+route0]+=1
                            if known:
                                m['known']+=1
                                m['alarm']+=alarm
                                m['false']+=alarm and c8-c0<=5000000
                                m['miss']+=not alarm and c8-c0>5000000
                            for ms in (1,5,10):
                                m['cpu'+str(ms)]+=c8-c0>ms*1000000
                                m['wall'+str(ms)]+=dt>ms*1000000
            results['stress']=[dict(stat),trace.hexdigest()]
            costs['stress']=metrics
            panels.append([[n,h,t,d,v,env],results])
            timing.append(costs)
    return count

def usable(lease,tag,j,busy):
    if busy or lease[1]!=j:return False
    return lease[0]==tag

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

def missing(r,dead,demand):
    inv={p:i for i,p in enumerate(r) if p is not None}
    return tuple(sorted(inv[p] for p in dead if p in inv and inv[p] in demand))

def oscillates(step,m):
    states=[]
    while m not in states:
        states.append(m)
        m=step(m)[1]
    check(len(states)<=81)
    cycle=states[states.index(m):]
    return any(step(x)[0]!=step(m)[0] for x in cycle)

def outages(paths,mode,events,stats,loans,at):
    for j,r in enumerate(paths[mode]):
        for label,demand in [('actual',[x for x in nodes if events[j][x]]),('full',nodes)]:
            for size in (1,2):
                for dead in combinations(nodes,size):
                    k=label+str(size)
                    wait=missing(r,dead,demand)
                    old=missing(paths['T'][j],dead,demand)
                    check(len(wait)<=size)
                    excess=len(set(wait)-{loans[j]})>1
                    stats[k+'Net']+=int(excess)
                    if j>=at:
                        stats[k+'After']+=1
                        check(not excess)
                    stats[k+'Trials']+=1
                    stats[k+'Diff']+=int(wait!=old)
                    stats[k+'Delayed']+=len(wait)
                    stats[k+'Overflow']+=int(len(wait)>1)
                    if len(wait)>1 and k+'Example' not in stats:
                        stats[k+'Example']=[j,r,dead,wait]

def trigger(window,path,s):
    if window!=[s]*4:return False
    r=path[-4:]
    masks=[{i for i,p in enumerate(row) if p is None} for row in r]
    return r[:2]==r[2:] and masks[0]!=masks[1]

def fits(route,n):
    return min(n,len(set(route)-{None}))<=1

def capacity(route,eligible):
    pairs=list(combinations(nodes,2))
    waits=[missing(route,d,nodes) for d in pairs]
    for local in [None]+sorted(eligible):
        if all(len(set(w)-{local})<=1 for w in waits):
            return True,local
    return False,None

def exhaustive():
    stats=Counter()
    examples={}
    digest=hashlib.sha256()
    for scores in product(range(9),repeat=4):
        for cut in (False,True):
            memo={}
            def step(m):
                k=tuple(m)
                if k not in memo:
                    r,_,z=decide(scores,'C' if cut else 'T',m,Counter())
                    memo[k]=(r,z)
                return memo[k]
            def successor(m):
                r,z=step(m)
                return r,[p if r[x] is None else None for x,p in enumerate(z)]
            m=[None]*4
            history=[]
            found=None
            for j in range(32):
                if found is None and j>=4 and trigger([scores]*4,history,scores):
                    found=j
                    seed=[p if history[-1][x] is None else None for x,p in enumerate(m)]
                    trial=successor(seed)[0]
                    check(fits(trial,1))
                    stats['single']+=1
                    baseline=capacity(trial,())[0]
                    for mask in range(16):
                        eligible=tuple(x for x in nodes if mask>>x&1)
                        ok,local=capacity(trial,eligible)
                        check(ok==all(len(set(missing(trial,d,nodes))-{local})<=1 for d in combinations(nodes,2)))
                        stats['eligibleTests']+=1
                        stats['admit']+=ok
                        stats['missIfOmitted']+=ok and not baseline
                        digest.update(bytes([ok,4 if local is None else local]))
                    stats['dualHold']+=not fits(trial,2)
                    stats['residual']+=oscillates(successor,seed)
                    stats['at'+str(j)]+=1
                r,m=step(m)
                history.append(r)
            t=oscillates(step,m)
            stats['checked']+=1
            stats['oscillating']+=t
            stats['missed']+=t and found is None
            stats['false']+=not t and found is not None
            digest.update(bytes([t,found or 0]))
            examples.setdefault(str((t,found)),[scores,cut,history[:5]])
    check(stats['checked']==13122)
    return [dict(stats),examples,digest.hexdigest()]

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
