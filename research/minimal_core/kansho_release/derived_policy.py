"""Matched K14 fault episodes. No production capability."""
import socket
from closed_probe import scoped
import json
import os
import sys
import time
from pathlib import Path
from reserve_trace import propose
from resource_offer import exhaustive



def rules(longest, misses, unit, pressure, rate):
    return (16+max(0,unit-pressure), min(8000,unit+250*(misses+1)),
            min(8,longest+2),8*rate if pressure<=unit else 8, misses>=2)


def energy_limit(required, remaining, cost):
    if not required:
        return 64
    if type(remaining) is not int or remaining<0 or type(cost) is not int or cost<=0:
        return 0
    return remaining//cost


def check(path):
    seen=set()
    for line in path.read_text().splitlines():
        _, *values, flag = line.split()
        h,k,u,p,r,m,w,b,d = map(int,values)
        assert rules(h,k,u,p,r)==(m,w,b,d,flag=="true")
        seen.add((h,k,u,p,r))
    assert len(seen)==5400
    assert energy_limit(True,None,None)==0 and energy_limit(True,15,4)==3
    for longest in range(10):
        bound=rules(longest,0,1,0,1)[2]
        assert next(k for k in range(1,10) if k>=bound)==min(8,longest+2)
    print("RULE_CASES",len(seen))


def run(mode):
    import continuity as c
    assert mode in ("fixed","adaptive","frozen") and os.geteuid()!=0 and c.GROUP.name.startswith("k14-")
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
    tx,rx = socket.socketpair(type=socket.SOCK_DGRAM)
    longest=pressure=unknown=sent=0
    prior=None
    faults={512*j:1+(j-1)%4 for j in range(1,8)}
    planned=faults.copy()
    adaptive=mode!="fixed"
    handovers=[]
    evidence=c.energy()
    held_since=None
    delays=[]
    frame_budget=32*c.N
    # Fail closed if energy is made mandatory without attributable readings.
    energy=energy_limit(os.getenv("K14_REQUIRE_ENERGY")=="1",None,None)
    start = time.monotonic_ns(),time.process_time_ns()
    for tick in range(2048):
        i = s["index"]
        if i == c.N:
            break
        anchor.update(next=i,tip=s["tip"])
        t = time.process_time_ns()
        m = c.qualify(anchor,s["tip"],i,s["peak"])
        mem = int((c.GROUP/"memory.current").read_text())
        limit = int((c.GROUP/"memory.max").read_text())
        room = [m["cpu_slack_after_request_and_floor_usec"],m["elapsed_slack_after_request_and_floor_ns"]]
        # Charge the probe via subsequent cumulative cgroup samples.
        probe_ns = time.process_time_ns()-t
        # Capture memory growth above an immutable research floor.
        guard=16*1024**2
        if adaptive and prior is not None:
            guard+=rules(0,0,mem,prior,1)[0]-16
        prior=mem
        _,delay,bound,_,renew=rules(longest,misses,unit[0],pressure,s["rate"])
        desired=rules(longest,misses,unknown,pressure,s["rate"])[3]
        if mode=="fixed":
            desired,delay,bound=8,2000,8
        if mode=="frozen":
            desired=8*s["rate"]
        boundary=min([k for k in planned if k>i]+[c.N])
        demand=min(desired,boundary-i)
        denied=bool(planned.get(i,0))
        if denied:
            planned[i]-=1
            if held_since is None:
                held_since=time.monotonic_ns()
        allowance=0 if denied else 64
        limits=[allowance,64 if mem+guard<limit else 0,(frame_budget-sent)//32,energy]
        fresh = not Path("revoked").exists()
        n = propose(fresh,alarm,waiting,demand,room,unit,margin)
        adjusted = [a+b for a,b in zip(unit,margin)]
        if c.REF:
            assert n == exhaustive(fresh and (not alarm or waiting),demand,*room,*adjusted)
        if n and all(limits) and renew:
            old=gen
            gen+=1
            assert not scoped(old,gen,n,limits)
            bank=c.Bank("dual")
            bank.load(bytes.fromhex(s["bank"]))
            off={tuple(w):v for w,v in s["baseline"]}
            assert bank.pack().hex()==s["bank"]
            handovers.append([i,gen,longest,margin.copy()])
            # Discard the proposal and remeasure before the successor runs.
            m=c.qualify(anchor,s["tip"],i,s["peak"])
            room=[m["cpu_slack_after_request_and_floor_usec"],m["elapsed_slack_after_request_and_floor_ns"]]
            limits[1]=64 if int((c.GROUP/"memory.current").read_text())+guard<limit else 0
            n=propose(not Path("revoked").exists(),alarm,waiting,demand,room,unit,margin)
        n = scoped(gen,gen,n,limits)
        if c.REF:
            assert n==max(j for j in range(demand+1) if j==0 or
                (fresh and (not alarm or waiting) and all(j<=v for v in limits)
                 and all(j*x<=y for x,y in zip(adjusted,room))))
        rec = dict(tick=tick,index=i,generation=gen,room=room,memory=mem,probe_cpu_ns=probe_ns,
                   demand=demand,allowance=allowance,alarm=alarm,waiting=waiting,count=n,
                   unit=unit,margin=margin,delay=delay,bound=bound,guard=guard,pressure=pressure,unknown=unknown,desired=desired,rate=s["rate"])
        log.append(rec)
        if not n:
            waiting = True
            misses += 1
            if misses >= bound:
                break
            time.sleep(delay/1e6)
            continue
        assert not alarm or waiting
        if held_since is not None:
            delays.append([i,time.monotonic_ns()-held_since])
            held_since=None
        longest=max(longest,misses)
        unknown=0
        waiting = False
        misses = 0
        costs = []
        for _ in range(n):
            m = c.qualify(anchor,s["tip"],s["index"],s["peak"])
            t,p = time.monotonic_ns(),time.process_time_ns()
            s,event = c.cycle(s,m,bank,off)
            z = [(time.process_time_ns()-p+999)//1000,time.monotonic_ns()-t]
            hits += int(event["routed"])
            unknown+=int(event["eligible"] and not event["routed"])
            payload=bytes.fromhex(s["tip"])
            assert len(payload)==32
            sent+=tx.send(payload)
            assert rx.recv(33)==payload and sent<=frame_budget
            costs.append(z)
            s["peak"] = list(map(max,s["peak"],z))
            anchor.update(next=s["index"],tip=s["tip"])
        c.qualify(anchor,s["tip"],s["index"],s["peak"])
        actual = list(map(sum,zip(*costs)))
        assert all(a<=b for a,b in zip(actual,room))
        peak = list(map(max,zip(*costs)))
        alarm = i>0 and any(a>n*b for a,b in zip(actual,adjusted))
        rec.update(actual=actual,over=alarm)
        pressure=n*(int(alarm)+int(rec["waiting"]))
        if i and adaptive:
            margin = [max(x,b-a) for x,a,b in zip(margin,unit,peak)]
        unit = peak
    tx.close()
    rx.close()
    stats = dict(handovers=handovers,ipc_bytes=sent,energy_counter_count=len(evidence),delays=delays,cycles=s["index"],tip=s["tip"],hits=hits,boot=c.BOOT,mode=mode,
                 cpu_ns=time.process_time_ns()-start[1],wall_ns=time.monotonic_ns()-start[0],
                 energy_j=None,authority=False,production=False,scope=c.SCOPE,log=log)
    Path("closed.json").write_text(json.dumps(stats,sort_keys=True))
    assert s["index"]==c.N and sent==frame_budget and sum(x["count"] for x in log)==c.N
    assert [i for i,_ in delays]==sorted(faults)
    assert all(sum(x["index"]==k and x["allowance"]==0 for x in log)==v for k,v in faults.items())
    assert gen>=5
    assert any(x["waiting"] and x["count"] for x in log)
    print("CLOSED",mode,c.STRIDE,s["index"],hits,len(log),sum(not x["count"] for x in log))


if __name__=="__main__":
    if sys.argv[1]=="check":
        check(Path(sys.argv[2]))
    else:
        run(sys.argv[2])
