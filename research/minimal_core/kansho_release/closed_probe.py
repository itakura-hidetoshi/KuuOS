"""Isolated K14 observation-only scheduler. Synthetic capacity faults, live local probes."""
import json
import os
import sys
import time
from pathlib import Path
from reserve_trace import propose
from resource_offer import exhaustive


def scoped(issued, current, n, limits):
    if any(type(i) is not int or i < 0 for i in (issued,current,n,*limits)):
        return 0
    return min([n,*limits]) if issued == current else 0


def check(path):
    seen = set()
    for line in path.read_text().splitlines():
        _, *args = line.split()
        n,a,b,g,value = map(int,args)
        assert scoped(g,1,n,[a,b]) == value
        assert value == max(i for i in range(n+1) if i == 0 or (i<=a and i<=b and g==1))
        seen.add((n,a,b,g))
    assert len(seen)==1458 and not scoped(1,1,5,[None])
    print("PROBE_CASES",len(seen))


def run(mode):
    import continuity as c
    assert mode in ("fixed","adaptive") and os.geteuid()!=0 and c.GROUP.name.startswith("k14-")
    assert not any(c.R65[k] for k in ("authority","execution_permission","production_activation"))
    assert c.R65["current_native_execution_eligibility"]=="HOLD"
    assert c.CPU==c.R40["CPU"] and c.WALL==c.R40["WALL"]
    s = c.start()
    bank,off = c.Bank("dual"),{}
    anchor = dict(clock=c.R40["anchor"](),scope=c.SCOPE,boot=c.BOOT,inode=c.GROUP.stat().st_ino)
    unit,margin = [1,1],[0,0]
    waiting = alarm = False
    gen = misses = hits = 0
    log = []
    start = time.monotonic_ns(),time.process_time_ns()
    for tick in range(2048):
        i = s["index"]
        if i == c.N:
            break
        if i//1024 > gen:
            old = gen
            gen = i//1024
            assert not scoped(old,gen,1,[1])
            # Reconstruct learned state. Retain numerical history, drop clearance.
            bank = c.Bank("dual")
            bank.load(bytes.fromhex(s["bank"]))
            off = {tuple(w):v for w,v in s["baseline"]}
            assert bank.pack().hex()==s["bank"]
        anchor.update(next=i,tip=s["tip"])
        t = time.process_time_ns()
        m = c.qualify(anchor,s["tip"],i,s["peak"])
        mem = int((c.GROUP/"memory.current").read_text())
        limit = int((c.GROUP/"memory.max").read_text())
        room = [m["cpu_slack_after_request_and_floor_usec"],m["elapsed_slack_after_request_and_floor_ns"]]
        # Charge the probe via subsequent cumulative cgroup samples.
        probe_ns = time.process_time_ns()-t
        demand = min(8 if mode=="fixed" else max(1,8*s["rate"]),1024-i%1024)
        # Scheduled withholding of local quota, never increase the hard ceilings.
        fault = tick % 47
        allowance = 0 if fault in (3,4) else 3 if fault==5 else 64
        limits = [allowance,64 if mem+16*1024**2 < limit else 0]
        fresh = not Path("revoked").exists()
        n = propose(fresh,alarm,waiting,demand,room,unit,margin)
        adjusted = [a+b for a,b in zip(unit,margin)]
        if c.REF:
            assert n == exhaustive(fresh and (not alarm or waiting),demand,*room,*adjusted)
        n = scoped(gen,gen,n,limits)
        rec = dict(tick=tick,index=i,generation=gen,room=room,memory=mem,probe_cpu_ns=probe_ns,
                   demand=demand,allowance=allowance,alarm=alarm,waiting=waiting,count=n,
                   unit=unit,margin=margin)
        log.append(rec)
        if not n:
            waiting = True
            misses += 1
            if misses >= 8:
                break
            time.sleep(0.002)
            continue
        assert not alarm or waiting
        waiting = False
        misses = 0
        costs = []
        for _ in range(n):
            m = c.qualify(anchor,s["tip"],s["index"],s["peak"])
            t,p = time.monotonic_ns(),time.process_time_ns()
            s,event = c.cycle(s,m,bank,off)
            z = [(time.process_time_ns()-p+999)//1000,time.monotonic_ns()-t]
            hits += int(event["routed"])
            costs.append(z)
            s["peak"] = list(map(max,s["peak"],z))
            anchor.update(next=s["index"],tip=s["tip"])
        c.qualify(anchor,s["tip"],s["index"],s["peak"])
        actual = list(map(sum,zip(*costs)))
        assert all(a<=b for a,b in zip(actual,room))
        peak = list(map(max,zip(*costs)))
        alarm = i>0 and any(a>n*b for a,b in zip(actual,adjusted))
        rec.update(actual=actual,over=alarm)
        if i and mode=="adaptive":
            margin = [max(x,b-a) for x,a,b in zip(margin,unit,peak)]
        unit = peak
    stats = dict(cycles=s["index"],tip=s["tip"],hits=hits,boot=c.BOOT,mode=mode,
                 cpu_ns=time.process_time_ns()-start[1],wall_ns=time.monotonic_ns()-start[0],
                 energy_j=None,authority=False,production=False,scope=c.SCOPE,log=log)
    Path("closed.json").write_text(json.dumps(stats,sort_keys=True))
    assert s["index"]==c.N and gen==3 and sum(x["count"] for x in log)==c.N
    assert [x["count"] for x in log[3:5]]==[0,0]
    assert any(x["waiting"] and x["count"] for x in log)
    print("CLOSED",mode,c.STRIDE,s["index"],hits,len(log),sum(not x["count"] for x in log))


if __name__=="__main__":
    if sys.argv[1]=="check":
        check(Path(sys.argv[2]))
    else:
        run(sys.argv[2])
