"""Finite replay over recorded proof edges only. External leaves are opaque.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from collections import deque,Counter
from itertools import combinations
import sys,json,re
from grounded import Rule,replay,retract,frontier
from replay_v2 import local_graph,rooted,cut,measure,read_edges
from select_v6 import portfolios
from adaptive_v3 import cases_of
from pair_contract import tasks
from splice_v2 import compile_order


def match(path,lean):
    graph=local_graph(path)
    src=Path(lean).read_text()
    rows=json.loads(src.split('def rows : List (List ℕ) := ')[1].splitlines()[0])
    assert rows==[sorted(graph[i]|{i}) for i in range(32)]
    pins=[tuple(map(int,x)) for x in re.findall(r'\((\d+),(\d+)\)',src.split('def pins :')[1].splitlines()[0])]
    assert len(pins)==20
    for k,(i,j) in enumerate(pins):
        assert i!=j and set(rows[i])&set(rows[j])=={12+k}
    assert all(not (a:=set(rows[i])&set(rows[j])) or a&set(range(12,32))
               for i,j in combinations(range(32),2))
    return dict(edges=sum(map(len,graph.values()))//2,pins=len(pins),rows=len(rows))


def plan(rules,inputs,targets):
    # Unit cost per newly derived node. First target state has minimum cost.
    start=frozenset(inputs)
    queue=deque([start])
    prev={start:None}
    while queue:
        s=queue.popleft()
        if targets<=s:
            out=[]
            while prev[s]:
                s,r=prev[s]
                out.append(r)
            return out[::-1]
        for r in rules:
            if r.head in s or not s.issuperset(r.body):
                continue
            t=s|{r.head}
            if t not in prev:
                prev[t]=(s,r)
                queue.append(t)
    return None


def check(inputs,sequence,targets):
    stamps={x:0 for x in inputs}
    for step,r in enumerate(sequence,1):
        assert r.head not in stamps and all(stamps[x]<step for x in r.body)
        stamps[r.head]=step
    assert targets<=stamps.keys()


def paired(graph):
    cuts={x:cut(graph,x) for x in sorted(graph) if graph[x]}
    z=Counter()
    by_domain=Counter()
    for x,y in combinations(cuts,2):
        a,b=cuts[x],cuts[y]
        if not a.keys()&b.keys():
            continue
        union={**a,**b}
        targets={x,y}
        roots={k for k in union if not union[k]}
        rules=[Rule(k,k,tuple(sorted(v))) for k,v in sorted(union.items()) if v]
        joint=plan(rules,roots,targets)
        check(roots,joint,targets)
        # Independent lower bound: under one-rule-per-head each interior
        # vertex on a backwards path is necessary.
        assert len(joint)==len(union)-len(roots)
        separate=sum(len(plan(rules,roots,{q})) for q in sorted(targets))
        z.update(pairs=1,joint=len(joint),separate=separate,saved=int(separate>len(joint)))
        by_domain[x.split('.')[2]]+=1
        old=replay(rules,roots)
        for k in sorted(roots):
            now=roots-{k}
            patch=retract(rules,roots,old,{k})
            fresh=replay(rules,now)
            assert fresh.keys()==patch.keys()
            assert plan(rules,now,targets) is None
            reusable=fresh.keys()-now
            for node in reusable:
                assert old[node]==fresh[node] and set(old[node].body)<=fresh.keys()
            added=plan(rules,roots|reusable,targets)
            check(roots|reusable,added,targets)
            z.update(withdraw=1,retained=len(reusable),rebuilt=len(added),full=len(joint))
            # Missing inputs computed from both goals with the same shared leaf.
            gate=Rule('joint','joint',tuple(sorted(targets)))
            assert frontier(rules+[gate],now,'joint',{k})=={frozenset({k})}
    cyc=[Rule('u','u',('v',)),Rule('v','v',('u',))]
    assert plan(cyc,set(),{'u','v'}) is None
    alt=cyc+[Rule('anchor','u',('base',))]
    check({'base'},plan(alt,{'base'},{'u','v'}),{'u','v'})
    return dict(z,by_first_domain=by_domain)


def minutes(g,b,choice):
    p=choice(g,b)
    prior=measure(g,b)
    raw=measure(g,p)
    safe,_=compile_order(g,b,p)
    done=measure(g,safe)
    assert all(done[x]<=k for x,k in prior.items())
    delay=[raw.get(x,len(g)+1)-k for x,k in prior.items()]
    # Candidate statistics, ordered without the final safety predicate.
    features=(len(g)-len(raw),sum(i+1 for i,x in enumerate(p) if x not in raw),
              sum(raw.values()),sum(k for x,k in prior.items() if x not in raw),
              sum(raw.get(x,len(g)+1) for x in prior),sum(prior.values()),
              sum(d*d for d in delay),sum(abs(d) for d in delay))
    return features,int(any(d>0 for d in delay)),len(raw),len(done)


def induce(rows):
    # Compute all inclusion-minimal sets of statistics distinguishing
    # observed safe/late pairs. No default label on unseen inputs.
    cols=range(len(rows[0][0]))
    split=set()
    for (a,u,_,_),(b,v,_,_) in combinations(rows,2):
        if u!=v:
            split.add(tuple(i for i in cols if a[i]!=b[i]))
    if () in split:
        return []
    keep=[]
    for n in range(len(cols)+1):
        for s in combinations(cols,n):
            if not any(set(t)<=set(s) for t in keep) and all(set(s)&set(c) for c in split):
                keep.append(s)
    return keep


def assess(train,held):
    tests=induce(train)
    def project(row,s):
        return tuple(row[i] for i in s)
    maps=[{project(v,s):bad for v,bad,_,_ in train} for s in tests]
    z=Counter()
    for v,bad,raw,safe in held:
        answers={table.get(project(v,s)) for s,table in zip(tests,maps)}
        action='accept' if answers=={0} else 'decline' if answers=={1} else 'hold'
        z[action]+=1
        z['unsafe_accepted']+=int(action=='accept' and bad)
        z['actual_late']+=bad
        z['total']+=1
    return dict(z,criteria=tests)


def compress(rows,mode):
    out=[]
    for v,bad,raw,safe in rows:
        n=max(1,safe)
        if mode=='sign':
            a,b,c,d,e,f,g,h=v
            z=(a>0,b>0,c>0,d>0,(e>f)-(e<f),f>0,g>0,h>0)
        else:
            z=tuple((4*x)//(n if i==0 else n*n) for i,x in enumerate(v))
        out.append((z,bad,raw,safe))
    return out


def stress(bank):
    # Exhaustive directed acyclic subsets of the fixed order on four nodes,
    # paired with all base permutations. No use in fitting.
    from itertools import permutations
    rows=[]
    choices=list(combinations(range(4),2))
    for mask in range(1<<len(choices)):
        q={x:set() for x in range(4)}
        for i,(a,b) in enumerate(choices):
            if mask&(1<<i):
                q[b].add(a)
        for o in permutations(range(4)):
            rows.extend(minutes(q,list(o),f) for f in bank.values())
    return rows


def score(v,w):
    return sum(v[i]*c for i,c in w)


def separate(train):
    # Enumerate sparse signed sums in increasing support order.
    for k in range(1,9):
        found=[]
        from itertools import product
        for cols in combinations(range(8),k):
            for coeff in product((-1,1),repeat=k):
                w=tuple(zip(cols,coeff))
                if all((score(v,w)>0)==bool(label) for v,label,_,_ in train):
                    found.append(w)
        if found:
            return found
    return []


def classify(rows,bank):
    z=Counter()
    for v,label,_,_ in rows:
        answers={score(v,w)>0 for w in bank}
        z['accept' if answers=={False} else 'reject' if answers=={True} else 'hold']+=1
        z['false_accept']+=int(answers=={False} and label)
        z['false_reject']+=int(answers=={True} and not label)
    return z


def main(path,data,lean):
    g=local_graph(path)
    bank=portfolios([rooted(g,i) for i in range(12)])
    nodes,r=read_edges(Path(data).read_text().splitlines())
    graph={x:r['PROOFEDGE',x]&nodes for x in nodes}
    obs={}
    names=[x for x in sorted(graph) if graph[x]]
    for name,(q,o) in zip(names,cases_of([cut(graph,x) for x in names])):
        obs.setdefault(name.split('.')[2],[]).extend(minutes(q,o,f) for f in bank.values())
    holdouts={domain:assess([v for d,rows in obs.items() if d!=domain for v in rows],rows)
              for domain,rows in sorted(obs.items())}
    physical=[minutes(x['graph'],sorted(x['graph']),f) for x in tasks(path)
              if x['arm']=='before' for f in bank.values()]
    train=[v for rows in obs.values() for v in rows]
    unseen=stress(bank)
    controls={}
    for mode in ('raw','sign','scaled'):
        def encode(rows):
            return rows if mode=='raw' else compress(rows,mode)
        controls[mode]=dict(physical=assess(encode(train),encode(physical)),
                            stress=assess(encode(train),encode(unseen)))
    sparse=separate(train)
    linear=dict(forms=sparse,physical=classify(physical,sparse),stress=classify(unseen,sparse),
                per_form=[classify(unseen,[w]) for w in sparse])
    return dict(linear=linear,controls=controls,incidence=match(path,lean),proof=paired(graph),evaluation=holdouts,
                transfer=assess([v for rows in obs.values() for v in rows],physical),
                live_gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:]),sort_keys=True,indent=2))
