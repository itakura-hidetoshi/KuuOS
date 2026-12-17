"""R85BJ. Frozen R85BF reachability prefix and imported refinement."""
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
        return {(a,y):[q for q in qset if model[v][q][a]==y]
                for a in actions for y in {model[v][q][a] for q in qset}}
    def scan(v,a,y,r):
        return [x for x in qset if model[v][x][a]==y][r]
    def pred(tab,a,y,r):
        z=tab.get((a,y),())
        return z[r] if r<len(z) else None
    books=[build(v) for v in range(2)]
    def rank(v,a,q):
        return sum(x<q and model[v][x][a]==model[v][q][a] for x in qset)
    counts=Counter(forward_bytes=sum(len(compact(sorted(t.items()))) for t in model),
                   inverse_bytes=sum(len(compact(sorted(t.items()))) for t in books))
    keys=set()
    sample=None
    for i in ids:
        q=classes[i]
        for a in actions:
            for v in range(2):
                y=model[v][q][a]
                r=rank(v,a,q)
                check(y==classes[tr[tr[i][a]][-1] if v and a<n else tr[i][a]])
                check(pred(books[v],a,y,r)==q)
                counts['edges']+=1
                if v:continue
                other=pred(books[1],a,y,r)
                if other==q:counts['exact']+=1
                elif other is None:counts['missing']+=1
                else:
                    counts['wrong']+=1
                    keys.add((a,y,r))
                    if sample is None:sample=[[n,h,t,d],a,y,r,q,other]
    counts['conflicts']=len(keys)
    queries=[(a,model[0][q][a],rank(0,a,q)) for q in qset for a in actions]
    trials=[]
    for _ in range(3):
        t0=cpu()
        resident=build(0)
        t1=cpu()
        xs=[pred(resident,*k) for k in queries]
        t2=cpu()
        ys=[scan(0,*k) for k in queries]
        t3=cpu()
        check(xs==ys)
        trials.append((t1-t0,t2-t1,t3-t2))
        del resident
    b,l,s=map(median,zip(*trials))
    timing.append([b,l,s,b/(s-l) if s>l else None])
    def pack(z,rec,shared):
        units=[]
        for v,a,r in rec:
            if not shared or not units or units[-1][0]!=v:units.append((v,[]))
            units[-1][1].append((a,r))
        body=z.to_bytes(2,'big')+bytes([len(units)])
        for v,rows0 in units:
            body+=tags[v]+bytes([len(rows0)])
            for a,r in rows0:body+=bytes([a])+r.to_bytes(2,'big')
        return body+digest(body)
    def unpack(raw):
        body=raw[:-32]
        check(digest(body)==raw[-32:])
        z=int.from_bytes(body[:2],'big')
        pos=3
        records=[]
        for _ in range(body[2]):
            v=tags.index(body[pos:pos+32])
            size=body[pos+32]
            pos+=33
            for j in range(size):
                records.append((v,body[pos],int.from_bytes(body[pos+1:pos+3],'big')))
                pos+=3
        check(pos==len(body))
        return z,records
    journals=[]
    for mode in 'FRG':
        state=list(ids)
        hist=[(o,) for o in obs]
        words=[() for _ in ids]
        records=[() for i in ids]
        paths=[[classes[i]] for i in ids]
        for step in range(3):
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
                    state[i]=tr[state[i]][a]
                    hist[i]+=(obs[state[i]],)
                    words[i]+=(a,)
        check(bf.digest([words,hist])==prior['policies'][mode]['digest'])
        for i in ids:
            q=classes[i]
            path=[q]
            rec=[]
            for k,a in enumerate(words[i]+(0,)+tuple(range(n,2*n+1))):
                v=int(k>=3)
                rec.append((v,a,rank(v,a,q)))
                q=model[v][q][a]
                path.append(q)
            check(obs[q]==m)
            journals.append((path,rec))
    tick=cpu()
    for path,rec in journals:
        for j in range(1,len(path)):
            z=path[j]
            for k in reversed(range(j)):
                v,a,r=rec[k]
                z=pred(books[v],a,z,r)
                check(z==path[k])
    full=cpu()-tick
    tick=cpu()
    for path,rec in journals:
        endpt=path[0]
        for j,(v,a,r) in enumerate(rec):
            check(pred(books[v],a,path[j+1],r)==endpt)
            endpt=path[j+1]
    delta=cpu()-tick
    timing[-1].extend([full,delta])
    handoff=[]
    chain=hashlib.sha256()
    for path,rec in journals:
        counts['events']+=len(rec)
        counts['prefix_checks']+=len(rec)*(len(rec)+1)//2
        for shared in (False,True):
            raw=pack(path[-1],rec,shared)
            check(unpack(raw)==(path[-1],rec))
            chain.update(raw)
            counts['shared' if shared else 'repeated']+=len(raw)
        trusted=raw[-32:]
        for pos in (3,38):
            changed=bytearray(raw[:-32])
            changed[pos]^=1
            check(digest(changed)!=trusted)
            counts['detected']+=1
        v,a,r=rec[-1]
        check(pred(books[v],a,path[-1],r)==path[-2])
        handoff.append((path,raw))
    books[0]=None
    for path,raw in handoff:
        z,records=unpack(raw)
        for k in reversed(range(len(records))):
            v,a,r=records[k]
            z=pred(books[1],a,z,r) if v else scan(0,a,z,r)
            check(z==path[k])
        counts['handoff']+=1
    return counts,chain.hexdigest(),sample

if __name__=='__main__':
    start=cpu()
    timing=[]
    root=Path(__file__).parent.parent/'design'
    parent=lambda f:json.loads((root/f).read_text())['panels']
    contexts=parent('R85BF_RESULTS_20261217.json')
    prior_rows=parent('R85BG_RESULTS_20261218.json')
    check(len(contexts)==len(prior_rows)==129)
    total=Counter()
    panels=[]
    witness=None
    for row,prior in zip(contexts,prior_rows):
        check(row['context']==prior['context'])
        counts,digest,sample=panel(*row['context'],row,prior)
        if witness is None:witness=sample
        total.update(counts)
        panels.append([row['context'],counts,digest])
    check(total['edges']==157090 and total['handoff']==25371)
    print(json.dumps(dict(total=total,witness=witness,panels=panels),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
