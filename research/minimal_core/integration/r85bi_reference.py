"""R85BI. Frozen R85BF reachability prefix and imported refinement."""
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
    def build():
        return {(a,z):[k for k in qset if nxt[k][a]==z]
                for a in actions for z in sorted({nxt[k][a] for k in qset})}
    def serial(tab):
        return json.dumps(sorted(tab.items()),separators=(',',':')).encode()
    def stamp(tab):
        return hashlib.sha256(serial(tab)).hexdigest()
    timing['model']+=cpu()-start
    tick=cpu()
    book=build()
    timing['build']+=cpu()-tick
    trust=stamp(book)
    epoch=expected['graph']
    widths=[(max(len(v) for (b,z),v in book.items() if b==a)-1).bit_length() for a in actions]
    def encode(q,a):
        return sum(k<q and nxt[k][a]==nxt[q][a] for k in qset)
    edges=[(classes[i],a,classes[tr[i][a]],encode(classes[i],a)) for i in ids for a in actions]
    tick=cpu()
    direct=[book[a,y][r] for q,a,y,r in edges]
    timing['lookup']+=cpu()-tick
    tick=cpu()
    scans=[sorted(k for k in qset if nxt[k][a]==y)[r] for q,a,y,r in edges]
    timing['scan']+=cpu()-tick
    check(direct==scans==[x[0] for x in edges])
    counts=Counter(edges=len(edges),states=len(rows),classes=len(qset),table_bytes=len(serial(book)))
    def rewind(tab,z,records):
        if not records:return []
        e,a,r=records[-1]
        if e!=epoch or (a,z) not in tab or r<0 or r>=len(tab[a,z]):return None
        parent=tab[a,z][r]
        rest=rewind(tab,parent,records[:-1])
        return None if rest is None else [parent]+rest
    def attempt(i,old,a,fault):
        q=classes[i]
        r=encode(q,a)
        record=(epoch,a,r+int(fault=='rank'))
        staged=old if fault=='missing' else old+(record,)
        if len(staged)!=len(old)+1:return i,old,False
        live='expired' if fault=='stale' else epoch
        if staged[-1][0]!=live:return i,old,False
        j=len(rows) if fault=='next' else tr[i][a]
        if j not in ids:return i,old,False
        z=classes[j]
        if rewind(book,z,staged[-1:])!=[q]:return i,old,False
        if rewind(book,z,staged)!=[q]+rewind(book,q,old):return i,old,False
        return j,staged,True
    if d and not boundary:
        for q,a,y,r in edges:
            if q!=y:
                boundary.extend(sqlcheck(q,y,(epoch,a,r)))
                break
    journals=[]
    tick=cpu()
    for mode in 'FRG':
        state=list(ids)
        hist=[(o,) for o in obs]
        words=[() for _ in ids]
        records=[() for i in ids]
        paths=[[classes[i]] for i in ids]
        for step in range(n+4):
            groups={}
            for i in ids:groups.setdefault(hist[i],[]).append(i)
            for past,group in groups.items():
                if step>=3:a=n+step-3
                elif mode=='F':a=sum(past)%len(actions)
                elif mode=='R':a=2*n
                else:
                    def score(a):
                        return sum(obs[tr[state[i]][a]]!=obs[tr[state[j]][a]]
                                   for i,j in combinations(group,2))
                    a=max(actions,key=score)
                for i in group:
                    j,old=state[i],records[i]
                    for fault in ('missing','stale','rank','next'):
                        check(attempt(j,old,a,fault)==(j,old,False))
                        counts[fault]+=1
                    k,rec,ok=attempt(j,old,a,None)
                    check(ok and k==tr[j][a])
                    check(rewind(book,classes[k],rec)==paths[i][::-1])
                    paths[i].append(classes[k])
                    state[i],records[i]=k,rec
                    hist[i]+=(obs[k],)
                    words[i]+=(a,)
                    counts['steps']+=1
                    counts['rank_bits']+=widths[a]
                    counts['full_bits']+=(len(qset)-1).bit_length()
                    counts['action_bits']+=(len(actions)-1).bit_length()
                    counts['zero_width']+=int(widths[a]==0)
                    counts['replayed_entries']+=len(rec)
            if step==2:check(bf.digest([words,hist])==prior['policies'][mode]['digest'])
        check(all(obs[k]==m for k in state))
        journals.extend((classes[state[i]],records[i],paths[i][:-1]) for i in ids)
    timing['episode']+=cpu()-tick
    del book
    tick=cpu()
    successor=build()
    timing['rebuild']+=cpu()-tick
    check(stamp(successor)==trust)
    wrong=successor.copy()
    wrong.pop(min(wrong))
    check(stamp(wrong)!=trust)
    for y,rec,path in journals:
        check(rewind(successor,y,rec)==path[::-1])
    counts['handoff']=len(journals)
    counts['metadata_json_bytes']=sum(len(json.dumps([(e,a) for e,a,r in rec],separators=(',',':'))) for _,rec,_ in journals)
    return counts,bf.digest(journals)

def sqlcheck(q,y,rec):
    import sqlite3,tempfile
    cases=[]
    with tempfile.TemporaryDirectory() as folder:
        db=Path(folder)/'log.db'
        con=sqlite3.connect(db)
        con.execute('CREATE TABLE current(q INTEGER)')
        con.execute('CREATE TABLE journal(entry TEXT)')
        con.execute('INSERT INTO current VALUES (?)',(q,))
        con.commit()
        con.close()
        for phase in range(3):
            con=sqlite3.connect(db)
            con.execute('BEGIN IMMEDIATE')
            con.execute('INSERT INTO journal VALUES (?)',(json.dumps(rec),))
            if phase:con.execute('UPDATE current SET q=?',(y,))
            if phase==2:con.commit()
            con.close()
            con=sqlite3.connect(db)
            got=con.execute('SELECT q FROM current').fetchone()[0]
            log=con.execute('SELECT entry FROM journal').fetchall()
            con.close()
            check((got,log)==((y,[(json.dumps(rec),)]) if phase==2 else (q,[])))
            cases.append([got,len(log)])
    return cases

if __name__=='__main__':
    start=cpu()
    timing=Counter()
    boundary=[]
    root=Path(__file__).parent.parent/'design'
    parent=lambda f:json.loads((root/f).read_text())['panels']
    contexts=parent('R85BF_RESULTS_20261217.json')
    prior_rows=parent('R85BG_RESULTS_20261218.json')
    check(len(contexts)==len(prior_rows)==129)
    total=Counter()
    panels=[]
    for row,prior in zip(contexts,prior_rows):
        check(row['context']==prior['context'])
        counts,digest=panel(*row['context'],row,prior)
        total.update(counts)
        panels.append([row['context'],counts,digest])
    check(total['edges']==78545 and total['handoff']==3*8457 and len(boundary)==3)
    print(json.dumps(dict(total=total,boundary=boundary,panels=panels),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
