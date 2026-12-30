"""Finite event replay. All identifiers belong to one fixed typed bank."""
from collections import Counter,defaultdict,deque
from itertools import permutations,product
from pathlib import Path
import json,sys
from grounded import Rule,replay
from replay_v2 import read_edges,local_graph,rooted,measure,cut
from select_v6 import portfolios
from pair_contract import tasks
from adaptive_v3 import cases_of


class Watch:
    def __init__(self):
        self.parents=defaultdict(set)
        self.alts=defaultdict(set)
        self.have=set()
        self.seeds=set()
        self.rules=set()
        self.stats=Counter()

    def event(self,x,add):
        rule=isinstance(x,Rule)
        bank=self.rules if rule else self.seeds
        assert (x in bank)!=add
        (bank.add if add else bank.remove)(x)
        if rule:
            (self.alts[x.head].add if add else self.alts[x.head].remove)(x)
            for p in x.body:
                (self.parents[p].add if add else self.parents[p].remove)(x)
        root=x.head if rule else x
        before=set(self.have)
        dirty={root}
        if not add:
            # Remove the whole downstream cone before recomputing its least
            # closure. This also invalidates unsupported mutual recursion.
            q=deque([root])
            while q:
                for r in self.parents[q.popleft()]:
                    if r.head not in dirty:
                        dirty.add(r.head)
                        q.append(r.head)
            self.have-=dirty
        q=deque(sorted(dirty))
        while q:
            v=q.popleft()
            if v in self.have:
                continue
            self.stats['examined']+=1
            if v in self.seeds or any(self.have.issuperset(r.body) for r in self.alts[v]):
                self.have.add(v)
                q.extend(sorted({r.head for r in self.parents[v]}))
        assert self.have==set(replay(self.rules,self.seeds))
        self.stats.update(events=1,new=len(self.have-before),lost=len(before-self.have),
                          reopened=len((self.have-before)-self.seeds),bank_nodes=len({r.head for r in self.rules}|self.seeds))


def recorded(graph):
    w=Watch()
    names=sorted(graph)
    edges=[Rule(x,x,tuple(sorted(graph[x]))) for x in names if graph[x]]
    leaves=[x for x in names if not graph[x]]
    for x in edges+leaves:
        w.event(x,True)
    assert w.have==set(names)
    for x in leaves+edges:
        w.event(x,False)
        w.event(x,True)
        assert w.have==set(names)
    return w.stats


def loops():
    rules=[Rule('a','x',('y',)),Rule('b','y',('x',)),Rule('c','x',('z',)), 'z']
    n=0
    for order in permutations(rules):
        for removal in permutations(rules):
            w=Watch()
            for x in order:
                w.event(x,True)
            assert w.have=={'x','y','z'}
            for x in removal:
                w.event(x,False)
            assert not w.have
            n+=1
    return n


def protect(items,bank):
    z=Counter()
    for g,b in items:
        # Two independently retained baseline orders. No candidate outcomes
        # allowed when computing the historically attained envelope.
        a=measure(g,b)
        c=measure(g,list(reversed(b)))
        due={x:min(r[x] for r in (a,c) if x in r) for x in a.keys()|c.keys()}
        z['protected']+=len(due)
        z['lost_by_intersection']+=len(due)-len(a.keys()&c.keys())
        # Unit jobs on one lane cannot meet conflicting deadlines.
        overload=next((k for k in range(1,len(b)+1)
                       if sum(t<=k for t in due.values())>k),None)
        z['overload']+=int(overload is not None)
        # A prerequisite precedes its dependent in the run witnessing
        # the dependent's earliest completion. Thus earliest due order is legal.
        assert all(p in due and due[p]<due[x] for x in due for p in g[x])
        ordered=sorted(due,key=lambda x:(due[x],x))
        h=measure(g,ordered)
        assert set(h)==set(due)
        lag=max([0]+[h[x]-due[x] for x in h])
        assert (lag>0)==(overload is not None)
        assert lag==max([0]+[sum(t<=k for t in due.values())-k for k in range(1,len(b)+1)])
        z['admissible']+=int(lag==0)
        z['largest_required_extra_slots']=max(z['largest_required_extra_slots'],lag)
        z['tasks']+=1
        for f in bank.values():
            hit=measure(g,f(g,b))
            def safe(d):
                return all(x in hit and hit[x]<=k for x,k in d.items())
            both=safe(due)
            assert both==(safe(a) and safe(c))
            assert not (overload and both)
            z['unsafe_after_erasure']+=int(safe({x:t for x,t in due.items() if x in hit}) and not both)
            z['accepted']+=int(both)
            z['trials']+=1
    return z


def signs():
    # Exhaustive predicates on a finite symmetric interval.
    tally=Counter()
    for bits in product((0,1),repeat=9):
        same=all(bits[n+4]==bits[-n+4] for n in range(-4,5))
        tally['stable' if same else 'directional']+=1
    return tally


def main(path,data):
    nodes,r=read_edges(Path(data).read_text().splitlines())
    graph={x:r['PROOFEDGE',x]&nodes for x in nodes}
    g=local_graph(path)
    bank=portfolios([rooted(g,i) for i in range(12)])
    tests=[(t['graph'],sorted(t['graph'])) for t in tasks(path) if t['arm']=='before']
    proofs=cases_of([cut(graph,x) for x in sorted(graph) if graph[x]])
    return dict(recorded=recorded(graph),cycle_orders=loops(),c60=protect(tests,bank),
                proof=protect(proofs,bank),signs=signs(),live_gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:]),sort_keys=True,indent=2))
