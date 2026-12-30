"""Bounded replay. The next outcome is unavailable at selection time.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from collections import Counter,OrderedDict,deque
from itertools import product
from pathlib import Path
from statistics import median
from time import process_time_ns
import json,sys
from acquire_v5 import learner,propose
from switch_v4 import policy,induce
from adaptive_v3 import cases_of
from replay_v2 import local_graph,rooted,measure,read_edges,cut
from pair_contract import tasks
from reuse_v4 import accept,rank
from splice_v2 import compile_order


def portfolios(train):
    a=learner(train,1)[0]
    b=learner(train,3)[0]
    c=induce(cases_of(train))[0]
    return {'plain':lambda g,o:o,'unary':lambda g,o:propose(g,o,a),
            'ternary':lambda g,o:propose(g,o,b),'pair':lambda g,o:policy(g,o,c)}


def select(items,bank):
    # Previous outcomes on the same observable size band, with finite windows.
    # Full feedback is an offline experiment. All arms are charged in timings.
    summaries={}
    past={}
    for name in [*bank,'online']:
        summaries[name]=Counter()
    for g,o in items:
        key=len(g).bit_length()
        history=past.setdefault(key,deque(maxlen=8))
        picked=max(bank,key=lambda n:sum(row[n] for row in history))
        prior=measure(g,o)
        scores={}
        for name,method in bank.items():
            p=method(g,o)
            hit=measure(g,p)
            lost=sum(hit.get(x,len(g)+1)>k for x,k in prior.items())
            plan,_=compile_order(g,o,p)
            done=measure(g,plan)
            assert all(done[x]<=k for x,k in prior.items())
            scores[name]=len(hit)-lost
            for arm in ([name,'online'] if picked==name else [name]):
                summaries[arm].update(raw=len(hit),delay=lost,guard=len(done))
                if arm=='online':
                    summaries[arm]['used_'+name]+=1
        history.append(scores)
    return summaries


def streams6(tests):
    loop=list(range(20))*16
    hot=list(range(6))*20+list(range(6,12))*20+list(range(12,16))*20
    drift=list(range(20))*6+hot+list(range(19,-1,-1))*6
    for label,seq in [('loop',loop),('hot',hot),('drift',drift)]:
        yield label,[(i,*tests[i]) for i in seq]


def cache6(stream,cap,kind):
    # Threshold is the median observed return interval, not a target hit rate.
    # At most 4*cap timestamps, 2*cap intervals, cap executable orders.
    plans=OrderedDict()
    last=OrderedDict()
    gaps=deque(maxlen=2*cap)
    z=Counter()
    threshold=cap
    for t,(i,g,b) in enumerate(stream):
        old=plans.pop(i,None)
        valid=old is not None and accept(g,old[1],old[2])
        if valid:
            plan=old[0]
            z['hit']+=1
        else:
            if old is not None:
                z['reject']+=1
            plan,_=compile_order(g,b,b)
            z['build']+=1
            if kind!='none':
                assert sorted(plan)==b
                old=(plan,rank(b),rank(plan))
        assert len(measure(g,plan))==len(g)
        if kind=='none':
            continue
        if kind=='adaptive':
            if i in last:
                gaps.append(t-last.pop(i))
                new=int(median(gaps))
                z['changes']+=int(new!=threshold)
                threshold=new
            last[i]=t
            if len(last)>4*cap:
                last.popitem(last=False)
            # When full, decline admission until an entry is overdue.
            if not valid and len(plans)==cap and threshold>cap:
                victim=next((k for k in plans if t-last.get(k,-threshold)>threshold),None)
                if victim is None:
                    z['skip']+=1
                    continue
                del plans[victim]
                z['expired']+=1
        plans[i]=old
        if len(plans)>cap:
            plans.popitem(last=False)
        assert len(plans)<=cap
    return z


def financial(stream):
    # Model in candidate comparisons. Quoted check fee is a charge, not time.
    # A safely earned surplus can pay for setup; no loans from future trials.
    credit=0
    plans={}
    z=Counter()
    for i,g,b in stream:
        plan,n=compile_order(g,b,b)
        z['old']+=n
        verify=len(g)
        setup=len(g)
        if i in plans and credit>=verify:
            z['inspect']+=1
            q,u,v=plans[i]
            if accept(g,u,v):
                spent=verify
            else:
                spent=verify+n
                del plans[i]
        else:
            # Directly assemble in a single sweep by ready queue if possible.
            # This alternative has its own finite charge for node and edge visits.
            candidate=queue(g,b)
            fee=2*len(g)+sum(map(len,g.values()))
            if fee<=n:
                plan=candidate
                spent=fee
            else:
                spent=n
            if credit+n-spent>=setup and i not in plans and len(plans)<20:
                plans[i]=(plan,rank(b),rank(plan))
                z['activate']+=1
                spent+=setup
        credit+=n-spent
        z['paid']+=spent
        assert credit>=0 and z['paid']<=z['old']
    return z


def queue(g,b):
    # Baseline orders take priority when ready. FIFO fills unused slots.
    remaining={x:len(g[x]) for x in b}
    reverse={x:[] for x in b}
    for x in b:
        for y in sorted(g[x]):
            reverse[y].append(x)
    todo=deque(x for x in b if not remaining[x])
    plan=[]
    for x in b:
        while todo and remaining[todo[0]]<0:
            todo.popleft()
        y=x if remaining[x]==0 else todo.popleft()
        plan.append(y)
        remaining[y]=-1
        for child in reverse[y]:
            remaining[child]-=1
            if not remaining[child]:
                todo.append(child)
    return plan


def incidence():
    # Finite model with two fibres and arbitrary retained domains.
    stats=Counter()
    for bits in product(range(2),repeat=8):
        left={i for i in range(4) if bits[i]}
        right={i for i in range(4) if bits[i+4]}
        joint=left&right
        if not joint:
            continue
        for m in range(16):
            sample={i for i in range(4) if (m>>i)&1}
            if sample&joint:
                stats['detected']+=1
            else:
                stats['miss']+=1
                if left&sample and right&sample:
                    stats['separate_false']+=1
    return stats


def partial(items,bank):
    # No shadow execution. Estimate reach minus delays per context by past plays.
    history={}
    z=Counter()
    for g,o in items:
        key=len(g).bit_length()
        scores=history.setdefault(key,{name:deque(maxlen=8) for name in bank})
        def value(n):
            return sum(scores[n])/len(scores[n]) if scores[n] else float('inf')
        name=max(bank,key=value)
        p=bank[name](g,o)
        prior=measure(g,o)
        hits=measure(g,p)
        late=sum(hits.get(x,len(g)+1)>t for x,t in prior.items())
        scores[name].append((len(hits)-late)/len(g))
        plan,_=compile_order(g,o,p)
        after=measure(g,plan)
        assert all(after[x]<=k for x,k in prior.items())
        z.update(raw=len(hits),delay=late,guard=len(after))
        z['used_'+name]+=1
    return z


def paid6(stream,cap):
    # Time every completed block. No per-case charge estimates from the future.
    # Block size is the capacity. Exploration and switching are both timed.
    costs={'none':deque(maxlen=3),'adaptive':deque(maxlen=3)}
    choices=Counter()
    width=cap*5
    for i in range(0,len(stream),width):
        block=stream[i:i+width]
        arm=min(costs,key=lambda k:median(costs[k]) if costs[k] else -1)
        t=process_time_ns()
        cache6(block,cap,arm)
        costs[arm].append((process_time_ns()-t)/len(block))
        choices[arm]+=1
    return choices

def main(path,data,timing):
    g=local_graph(path)
    train=[rooted(g,i) for i in range(12)]
    tests=[(x['graph'],sorted(x['graph'])) for x in tasks(path) if x['arm']=='before']
    nodes,r=read_edges(Path(data).read_text().splitlines())
    full={x:r['PROOFEDGE',x]&nodes for x in nodes}
    proofs=cases_of([cut(full,x) for x in sorted(nodes) if full[x]])
    if timing:
        def bench(fn):
            samples=[]
            for _ in range(7):
                start=process_time_ns()
                fn()
                samples.append(process_time_ns()-start)
            return median(samples)
        out={}
        for name,stream in streams6(tests):
            for k in ['none','lru','adaptive']:
                out[name+'_'+k]=bench(lambda:cache6(stream,8,k))
            out[name+'_gate']=bench(lambda:paid6(stream,8))
        out['one_arm']=bench(lambda:partial(tests+proofs,portfolios(train)))
        out['train_and_feedback']=bench(lambda:select(tests+proofs,portfolios(train)))
        return out
    bank=portfolios(train)
    for q,b in tests+proofs:
        p=queue(q,b)
        h=measure(q,p)
        assert sorted(p)==sorted(b) and len(h)==len(b)
        assert all(h[x]<=k for x,k in measure(q,b).items())
    loop=next(streams6(tests))[1]
    mutation=[(0,q,b) for q,b in tests]*2
    return dict(one_c60=partial(tests,bank),one_proof=partial(proofs,bank),c60=select(tests,bank),proof=select(proofs,bank),joint=incidence(),
                clocks={name:{k:cache6(stream,8,k) for k in ['lru','adaptive']}
                        for name,stream in streams6(tests)},
                negative=cache6(mutation,8,'adaptive'),ledger=financial(loop),
                live_gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:3],len(sys.argv)>3),sort_keys=True,indent=2))
