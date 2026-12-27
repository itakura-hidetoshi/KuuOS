"""Window-local C60 support and generated continuation rules. Observation only."""
from collections import Counter
import json
import os
from pathlib import Path
import sys
import time
from axis_rules import Observer, glue, compile_rules
from closed_probe import scoped
from observer_front import wins


def check(path):
    seen=set()
    for line in path.read_text().splitlines():
        _,i,j,d,o=line.split()
        i,j,d,o=map(int,(i,j,d,o))
        assert d==(j&~i).bit_count() and o==(j&i).bit_count()
        assert d+o==j.bit_count() and (i|j).bit_count()==i.bit_count()+d
        seen.add((i,j))
    assert len(seen)==1024
    print("GAIN_CASES",len(seen))


def learn(rows,ref):
    # Compile a fresh weighted production a -> b from a shared witness
    # only if b can still distinguish a row missed by a.
    masks={}
    witnesses=Counter()
    for i,(_,words) in rows.items():
        for x in words:
            masks[x]=masks.get(x,0)|(1<<(i%64))
            for y in words:
                if x!=y:
                    witnesses[x,y]+=1
    edges={}
    for (x,y),common in witnesses.items():
        extra=(masks[y]&~masks[x]).bit_count()
        if extra:
            edges[x,y]=(common,extra)
    if ref:
        support={x:{i for i,(_,ws) in rows.items() if x in ws} for x in masks}
        for (x,y),z in witnesses.items():
            assert z==len(support[x]&support[y])
            assert ((x,y) in edges)==bool(support[y]-support[x])
    return masks,edges


def choose(rows,mode,ref):
    masks,edges=learn(rows,ref)
    used=0
    words=[]
    trace=[]
    pool=set(masks)
    while pool and len(words)<8:
        def metrics(x):
            m=masks[x]
            d=(m&~used).bit_count()
            o=(m&used).bit_count()
            if ref:
                assert d==sum(x in ws and not any(z in ws for z in words) for _,ws in rows.values())
            # Instantiate only continuations licensed by current evidence.
            bonus=sum(edges.get((z,x),(0,0))[1] for z in words)
            return d,o,bonus
        options={x:metrics(x) for x in pool}
        def rank(x):
            d,o,b=options[x]
            if mode=="frequency":
                return (d+o,)
            if mode=="greedy":
                return (d,d+o)
            return (d,b,d+o)
        x=min(pool,key=lambda v:(tuple(-a for a in rank(v)),v))
        d,o,b=options[x]
        assert used.bit_count()+d==(used|masks[x]).bit_count()
        trace.append((x,d,o,b))
        words.append(x)
        pool.remove(x)
        used|=masks[x]
    return words,edges,trace


def collect(parents,epoch,ref,stats):
    parts=[child for parent in parents for child in parent.split()]
    # Discrete asynchronous queue: duplicate delivery, missing last packet,
    # delayed recovery and a stale generation. No network authority.
    expected=set(range(epoch,epoch+64))
    messages=[(epoch,c.name,c.rows) for c in parts]
    messages.sort(key=lambda m:(sum(map(ord,m[1]))+epoch)%7,reverse=ref)
    inbox={}
    def deliver(msg):
        g,name,rows=msg
        if g!=epoch:
            return "stale"
        if name in inbox:
            return "repeat" if inbox[name]==rows else "conflict"
        inbox[name]=dict(rows)
        return "new"
    assert deliver((epoch-64,*messages[0][1:]))=="stale"
    for msg in messages[:-1]:
        assert deliver(msg)=="new"
    assert len(inbox)<len(parts)
    assert deliver(messages[0])=="repeat"
    assert deliver((epoch,messages[0][1],{} if messages[0][2] else {epoch:None}))=="conflict"
    assert deliver(messages[-1])=="new"
    status,joined=glue(inbox.values(),expected)
    assert status=="ok"
    assert glue([{i:v for i,v in ch.items() if i!=epoch} for ch in inbox.values()],expected)[0]=="missing"
    assert glue([joined,{epoch:(not joined[epoch][0],joined[epoch][1])}],expected)[0]=="conflict"
    # Lift row-indexed evaluations first. Aggregate only after gluing.
    def terms(ch):
        return {(i,x):ws for i,(_,ws) in ch.items() for x in ws}
    total=terms(joined)
    assert glue([terms(ch) for ch in inbox.values()],total)==("ok",total)
    for c in parts:
        c.active=False
    stats["splits"]+=len(parts)-2
    stats["rejoins"]+=1
    return dict(sorted(joined.items()))


def run():
    import continuity as c
    assert os.geteuid()!=0 and c.GROUP.name.startswith("k14-")
    assert c.CPU==c.R40["CPU"] and c.WALL==c.R40["WALL"]
    assert not any(c.R65[k] for k in ("authority","execution_permission","production_activation"))
    assert c.R65["current_native_execution_eligibility"]=="HOLD"
    s=c.start()
    bank,off=c.Bank("dual"),{}
    anchor=dict(clock=c.R40["anchor"](),scope=c.SCOPE,boot=c.BOOT,inode=c.GROUP.stat().st_ino)
    start=time.monotonic_ns(),time.process_time_ns()
    active={}
    modes=("frequency","greedy","grammar")
    policies=[[] for _ in range(4)]
    streams=[[] for _ in modes]
    next_slot=[0,0,0]
    fuel=8
    stats=Counter()
    records=[]
    for first in range(0,c.N,64):
        parents=[Observer(f"{first}-{name}") for name in ("left","right")]
        seen=[{} for _ in modes]
        for i in range(first,first+64):
            # Reserve positions 2 and 3 for the common test, never train on them.
            read=[i%4==v for v in next_slot]
            anchor.update(next=i,tip=s["tip"])
            m=c.qualify(anchor,s["tip"],i,s["peak"])
            t,p=time.monotonic_ns(),time.process_time_ns()
            x,y,ok=c.pair(i)
            diff=(x^y) if ok else set()
            words=tuple(sorted(diff))
            if first and diff:
                stats["eligible"]+=1
                for arm,tests in enumerate(policies):
                    hit=any(q in diff for q in tests)
                    if c.REF:
                        assert hit==any((q in x)!=(q in y) for q in tests)
                    stats[f"hits{arm}"]+=int(hit)
                    stats[f"tests{arm}"]+=len(tests)
            for arm,tests in enumerate(streams):
                if i%4<2 and read[arm]:
                    seen[arm][i]=(False,words)
                    stats[f"acquire{arm}"]+=1
                elif first and i%4>=2 and diff:
                    stats[f"held{arm}"]+=int(any(q in diff for q in tests))
                    stats[f"slots{arm}"]+=len(tests)
            if i%4==1:
                for arm,tests in enumerate(streams):
                    acquired=seen[arm][i-1+next_slot[arm]][1]
                    next_slot[arm]=int(not any(q in acquired for q in tests))
            if first and i%4>=2 and diff:
                stats["holdout"]+=1
            s,event=c.cycle(s,m,bank,off)
            assert bool(diff)==event["eligible"]
            row=(bool(diff) and not event["routed"],words)
            if i-first<48:
                parents[0].read(i,row)
            if i-first>=16:
                parents[1].read(i,row)
            z=[(time.process_time_ns()-p+999)//1000,time.monotonic_ns()-t]
            s["peak"]=list(map(max,s["peak"],z))
        joined=collect(parents,first,c.REF,stats)
        previous=compile_rules(joined,c.REF)[0]
        policies=[]
        traces=[]
        for arm,mode in enumerate(modes):
            tests,grammar,log=choose(joined,mode,c.REF)
            policies.append(tests)
            traces.append(log)
            stats[f"gain{arm}"]+=sum(r[1] for r in log)
            stats[f"redundant{arm}"]+=sum(r[2] for r in log)
        assert previous[0]==policies[0]
        policies.append(previous[2])
        assert len({len(p) for p in policies})==1
        def vector(rows,tests):
            counts=[sum(x in ws for x in tests) for _,ws in rows.values() if ws]
            return (counts.count(0),sum(max(0,x-1) for x in counts),len(tests))
        vectors=[[vector(p.rows,z) for z in policies] for p in parents]
        joint=[l+r for l,r in zip(*vectors)]
        def front(seq):
            return {i for i,v in enumerate(seq) if not any(wins(x,v) for x in seq)}
        shared=front(vectors[0])&front(vectors[1])
        assert shared<=front(joint)
        stats["joint_only"]+=len(front(joint)-shared)
        stats["common"]+=len(shared)
        stats["births"]+=len(grammar.keys()-active.keys())
        stats["retired"]+=len(active.keys()-grammar.keys())
        stats["revised"]+=sum(active[e]!=grammar[e] for e in grammar.keys()&active.keys())
        stats["distinct"]+=int(set(policies[1])!=set(policies[2]))
        # Simulate replenishment of a finite pool of test slots; not physical energy.
        if first:
            assert fuel==0
            assert not scoped(first,first,1,[fuel])
            fuel+=8
            stats["refills"]+=1
        assert scoped(first,first,8,[fuel])==8
        fuel-=8
        for arm,mode in enumerate(modes):
            assert len(seen[arm])==16 and all(i%4<2 for i in seen[arm])
            streams[arm]=choose(seen[arm],mode,c.REF)[0]
        stats["feedback_diff"]+=len(seen[1].keys()-seen[2].keys())
        stats["vs_freq_diff"]+=len(seen[0].keys()-seen[2].keys())
        records.append(dict(epoch=first,local_costs=vectors,trace=traces,open=policies,feedback=streams.copy(),
                            inputs=[sorted(x) for x in seen],grammar=c.pin(sorted(grammar.items())),
                            witness=c.pin(sorted(joined.items()))))
        active=grammar
        anchor.update(next=s["index"],tip=s["tip"])
        c.qualify(anchor,s["tip"],s["index"],s["peak"])
    assert stats["splits"] and stats["births"] and stats["retired"]
    report=dict(tip=s["tip"],stride=c.STRIDE,seed=c.SEED,cycles=s["index"],stats=dict(stats),
                trace=c.pin(records),axes=[None,True,None,True,None,None,False],authority=False)
    assert not scoped(1,1,1,[int(x is True) for x in report["axes"]])
    Path("summary.json").write_text(json.dumps(report,sort_keys=True))
    Path("records.json").write_text(json.dumps(records))
    Path("meter.json").write_text(json.dumps(dict(boot=c.BOOT,cpu=time.process_time_ns()-start[1],
                                               wall=time.monotonic_ns()-start[0])))
    print("SUMMARY",report)


if __name__=="__main__":
    if sys.argv[1]=="check":
        check(Path(sys.argv[2]))
    else:
        run()
