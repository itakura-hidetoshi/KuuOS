"""K14 next-window witness selection. No mutation of the canonical observation route."""
from collections import Counter
import json
import os
from pathlib import Path
import sys
import time
from closed_probe import scoped
from observer_front import wins


def glue(charts, required):
    # Never choose a preferred side when two actual restrictions disagree.
    values={}
    for ch in charts:
        for key,val in ch.items():
            if key in values and values[key]!=val:
                return "conflict",None
            values[key]=val
    if set(values)!=set(required):
        return "missing",None
    return "ok",values


def check(path):
    seen=set()
    for line in path.read_text().splitlines():
        _,i,j,k,t,b,n=line.split()
        key=i,j,k,t=tuple(map(int,(i,j,k,t)))
        assert (t in (i,j,k))==(b=="true")
        assert sum((x+t)%5 for x in (i,j,k))==int(n)
        seen.add(key)
    assert len(seen)==625
    points=[(0,4,0),(2,3,0),(4,0,0)]
    assert not any(wins(a,points[1]) for a in points)
    assert all(2*x+3*y>min(4*x,4*y) for x in range(1,65) for y in range(1,65))
    for j in range(7):
        assert scoped(2,2,1,[1]*j+[0]+[1]*(6-j))==0
    print("AXIS_CASES",len(seen))


class Observer:
    def __init__(self,name):
        self.name=name
        self.rows={}
        self.active=True

    def read(self,k,row):
        assert self.active and k not in self.rows
        self.rows[k]=row

    def split(self):
        # Child charts retain an overlap at the first witnessed miss.
        cut=next((k for k,(miss,words) in self.rows.items() if miss and words),None)
        if cut is None:
            return [self]
        children=[Observer(self.name+suffix) for suffix in ("-covered","-miss")]
        for k,row in self.rows.items():
            for index,child in enumerate(children):
                if index==int(row[0]) or k==cut:
                    child.read(k,row)
        self.active=False
        return children


def compile_rules(rows,ref):
    # Rule coordinates are witnessed contexts. No all-world dictionary.
    freq=Counter()
    support={}
    for i,(miss,words) in rows.items():
        freq.update(words)
        if miss:
            for word in words:
                support.setdefault(word,[]).append(i)
    axes=sorted(support)
    if ref:
        assert axes==sorted({w for miss,words in rows.values() if miss for w in words})
    # Each residual witness generates a clause; repeated occurrences retain multiplicity.
    rules={}
    for word in axes:
        history=support[word]
        # The output generator selects companion words co-observed on the missed rows.
        clauses=[tuple(w for w in rows[i][1] if w!=word) for i in history]
        rules[word]=clauses
    def utility(w):
        return sum(1+len(group) for group in rules.get(w,[]))
    def rank(f):
        return sorted(freq,key=lambda w:(-f(w),w))[:8]
    return [rank(freq.get),rank(lambda w:len(support.get(w,[]))),rank(utility)],rules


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
    policies=[[],[],[]]
    stats=Counter()
    records=[]
    for first in range(0,c.N,64):
        parents=[Observer(f"{first}-{name}") for name in ("left","right")]
        for i in range(first,first+64):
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
            s,event=c.cycle(s,m,bank,off)
            assert bool(diff)==event["eligible"]
            row=(bool(diff) and not event["routed"],words)
            if i-first<48:
                parents[0].read(i,row)
            if i-first>=16:
                parents[1].read(i,row)
            z=[(time.process_time_ns()-p+999)//1000,time.monotonic_ns()-t]
            s["peak"]=list(map(max,s["peak"],z))
        parts=[child for parent in parents for child in parent.split()]
        scope=range(first,first+64)
        charts=[child.rows for child in parts]
        state,joined=glue(charts,scope)
        assert state=="ok"
        assert glue(list(reversed(charts)),scope)==(state,joined)
        key=first+32
        bad=[dict(ch) for ch in charts]
        target=next(ch for ch in bad if key in ch)
        target[key]=(not target[key][0],target[key][1])
        assert glue(bad,scope)==("conflict",None)
        assert glue([{i:v for i,v in ch.items() if i!=key} for ch in charts],scope)==("missing",None)
        merged=Observer(f"{first}-merged")
        for i in sorted(joined):
            merged.read(i,joined[i])
        for child in parts:
            child.active=False
        assert not any(o.active for o in parents+parts)
        policies,rules=compile_rules(merged.rows,c.REF)
        # Descend row-indexed local rule clauses too, before aggregating scores.
        def local_rules(chart):
            return {(i,w):tuple(v for v in ws if v!=w)
                    for i,(miss,ws) in chart.items() if miss for w in ws}
        expected=local_rules(joined)
        status,terms=glue([local_rules(ch) for ch in charts],expected)
        assert status=="ok" and terms==expected
        assembled={}
        for i,w in sorted(terms):
            assembled.setdefault(w,[]).append(terms[i,w])
        assert rules==assembled
        assert len({len(z) for z in policies})==1
        stats.update(dict(births=len(rules.keys()-active.keys()),retired=len(active.keys()-rules.keys()),
                          splits=len(parts)-2,merges=1,changed=int(policies[1]!=policies[2]),
                          changed_set=int(set(policies[1])!=set(policies[2]))))
        records.append(dict(index=first,charts=[(ch.name,list(ch.rows)) for ch in parts],
                            witnesses=list(merged.rows.items()),rules=sorted(rules.items()),next=policies))
        active=rules
        merged.active=False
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
