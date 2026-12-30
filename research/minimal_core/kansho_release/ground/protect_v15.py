"""Counterexample-guided selection. Both V14 splits are development data."""
from reduce_v14 import a,b,q,bits,union,minimum
from itertools import combinations
from pathlib import Path
import json

def get(s):return json.loads(Path(s+'.json').read_text())

def main():
    prior=get('reduce14')
    base=set(get('bank12')['Q'])
    rows=get('short13')['test']
    names=get('bank12')['names']
    initial=prior['training'][-1]['indices']
    def trace(mask):
        return [[j,names[rows[j][0]],names[rows[j][1]]] for j in bits(mask)]
    def suffixes(i):
        w=q[i]
        nodes=set()
        while w not in base:
            nodes.add(w)
            w=w[1:]
        return nodes
    def deps(ids):return set().union(*(suffixes(i) for i in ids))
    def charge(ids):
        nodes=deps(ids)
        return dict(outputs=len(ids),intermediate=len(nodes)-len(ids),total=len(nodes),
                    shared=sum(len(suffixes(i)) for i in ids)-len(nodes))
    def missed(ids):
        assert union(a[i] for i in ids)==union(a)
        return union(b)&~union(b[i] for i in ids)
    def run(batch):
        choices=initial
        guard=0
        history=[]
        while True:
            gap=missed(choices)
            assert not gap&guard
            if not gap:break
            add=gap if batch else gap&-gap
            history.append(dict(old=choices,added=trace(add),gaps=gap.bit_count()))
            guard|=add
            choices=minimum([x|((y&guard)<<363) for x,y in zip(a,b)],False)['indices']
        assert len(choices)==prior['posthoc'][-2]['cost'][0]
        return dict(history=history,guards=trace(guard),choices=choices,charge=charge(choices),
                    removed=sorted(set(initial)-set(choices)),added=sorted(set(choices)-set(initial)))
    single=run(False)
    batch=run(True)
    active=deps(initial)
    missing=missed(initial)
    pool=[i for i,y in enumerate(b) if y&missing]
    # Exhaust the useful reacquisitions when the 54 outputs cannot be evicted.
    # Optimize residual count first, then new suffix nodes, then output count.
    winners=[]
    for k in range(len(pool)+1):
        options=[]
        for take in combinations(pool,k):
            gap=missing&~union(b[i] for i in take)
            options.append((gap.bit_count(),len(deps(take)-active),k,take,gap))
        best=min(options+([best] if k else []))
        n,c,slots,ids,loss=best
        assert missed(initial+list(ids))==loss
        winners.append(dict(limit=len(initial)+k,acquire=ids,new_nodes=c,stop=(n==0),
                            lost=trace(loss),state=charge(initial+list(ids))))
        if not n:break
    # Count external reacquisitions when deletions are allowed. A word
    # available as an intermediate is not charged again as a suffix.
    choices=batch['choices']
    final=deps(choices)
    full=prior['posthoc'][-1]['indices']
    assert not missed(full)
    out=dict(seed=initial,charge=charge(initial),batch=batch,single=single,
             existing=sorted(active&final),retired=sorted(active-final),
             new=sorted(final-active),warm=winners,paidOpt=charge(full),
             oldTestSize=len(rows),protected=union(b).bit_count())
    # Universal protection, independent of the optimizer's tie break.
    # Every hitting set for the retained positive clauses hits E iff some
    # retained clause is contained in E. Otherwise the complement of E escapes.
    allwords=(1<<len(q))-1
    def clause(cols,j):return sum(1<<i for i,v in enumerate(cols) if v>>j&1)
    train={clause(a,j) for j in bits(union(a))}
    test={j:clause(b,j) for j in bits(union(b))}
    classes={}
    for j,e in test.items():classes.setdefault(e,[]).append(j)
    essential={e for e in classes if not any(t&e==t for t in train)
               and not any(t!=e and t&e==t for t in classes)}
    universal=[]
    for e in sorted(essential):
        alt=allwords^e
        assert all(alt&t for t in train)
        lost=missed(list(bits(alt)))
        assert list(bits(lost))==classes[e]
        universal.append(dict(representative=classes[e][0],equivalent=classes[e],
                              support=list(bits(e)),escape=hex(alt)))
    assert all(any(t&e==t for t in train|essential) for e in classes)
    def uncertified(result):
        guards=train|{test[j] for j,_,_ in result['guards']}
        return sorted(j for j,e in test.items() if not any(t&e==t for t in guards))
    out.update(universal=universal,single_unforced=uncertified(single),batch_unforced=uncertified(batch))
    print('UNIVERSAL',len(essential),len(uncertified(single)),len(uncertified(batch)))
    Path('protect15.json').write_text(json.dumps(out,sort_keys=True)+'\n')
    print('SINGLE',[(len(h['old']),h['gaps']) for h in single['history']])
    print('BATCH',len(batch['guards']),len(choices),charge(choices))
    print('BUDGET',[(w['limit'],len(w['lost']),w['new_nodes']) for w in winners])
if __name__=='__main__':main()
