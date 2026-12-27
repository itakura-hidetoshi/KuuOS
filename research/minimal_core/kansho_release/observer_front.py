"""K14 local observer experiment, no production authority."""
import json
import os
import sys
import time
from pathlib import Path
from closed_probe import scoped
from derived_policy import rules, energy_limit
from reserve_trace import propose
from resource_offer import exhaustive


def wins(a,b):
    return all(x<=y for x,y in zip(a,b)) and a!=b


def born(miss,over,wait):
    return (over+1,miss+1,wait+1)


def score(w,c):
    return sum(x*y for x,y in zip(w,c))


def delay(p,k):
    return min(8000,max(250,p*(k+1)))


def check(path):
    seen=set()
    for line in path.read_text().splitlines():
        _,a,b,c,x,y,z,win,s,t=line.split()
        v=tuple(map(int,(a,b,c)))
        u=tuple(map(int,(x,y,z)))
        seen.add((v,u))
        assert wins(v,u)==(win=="true") and score(born(*v),u)==int(s)
        assert delay(100*u[0],u[1])==int(t)
    assert len(seen)==729
    for k in range(7):
        assert not scoped(1,1,1,[1]*k+[0]+[1]*(6-k))
    print("FRONT_CASES",len(seen))


def select(live,base,probe,k,mode,ref):
    # Each retained observation yields a rule AND a proposed batch/interval.
    # Risk proxy = work exposed beyond historical reliable batch size.
    # CPU proxy = probes needed over 8ms, lag proxy in 250us units.
    choices=[(base,delay(probe,k))]
    for _,miss,over,lag,qty,p in live:
        choices.append((min(base,max(8,(qty+miss)//(1+over))),delay(p,k)))
    weights=[born(m,o,l) for _,m,o,l,_,_ in live] or [(1,1,1)]
    limit=min([base]+[max(1,q//2) for _,_,o,_,q,_ in live if o])
    costs=[(max(0,q-limit),(8000+t-1)//t+(64+q-1)//q,(t+249)//250) for q,t in choices]
    w=tuple(map(sum,zip(*weights))) if mode=="generated" else (1,1,1)
    best=min(range(len(costs)),key=lambda j:score(w,costs[j]))
    assert not any(wins(a,costs[best]) for a in costs)
    if ref:
        front=[j for j,b in enumerate(costs) if not any(
            a[0]<=b[0] and a[1]<=b[1] and a[2]<=b[2] and sum(a)<sum(b) for a in costs)]
        assert best==min(front,key=lambda j:sum(w[i]*costs[j][i] for i in range(3)))
    return (*choices[best],best,len(set(weights)),w)


def run(mode):
    import continuity as c
    assert mode in ("prior","equal","generated") and os.geteuid()!=0
    assert c.GROUP.name.startswith("k14-") and c.CPU==c.R40["CPU"] and c.WALL==c.R40["WALL"]
    assert not any(c.R65[k] for k in ("authority","execution_permission","production_activation"))
    assert c.R65["current_native_execution_eligibility"]=="HOLD"
    s=c.start()
    bank,off=c.Bank("dual"),{}
    anchor=dict(clock=c.R40["anchor"](),scope=c.SCOPE,boot=c.BOOT,inode=c.GROUP.stat().st_ino)
    unit,margin=[1,1],[0,0]
    gen=misses=hits=longest=pressure=unknown=0
    alarm=False
    rows,live,history,recoveries=[],[],[],[]
    faults={512*j:v for j,v in enumerate([4,8,16,80,6,13,22],1)}
    deadline=prior=None
    energy=energy_limit(os.getenv("K14_REQUIRE_ENERGY")=="1",None,None)
    start=time.monotonic_ns(),time.process_time_ns()
    for tick in range(2048):
        i=s["index"]
        if i==c.N:
            break
        initial_fault=i in faults and deadline is None
        if initial_fault:
            deadline=time.monotonic_ns()+faults[i]*1000000
        anchor.update(next=i,tip=s["tip"])
        p=time.process_time_ns()
        m=c.qualify(anchor,s["tip"],i,s["peak"])
        mem=int((c.GROUP/"memory.current").read_text())
        cap=int((c.GROUP/"memory.max").read_text())
        guard=16*1024**2+max(0,mem-(prior if prior is not None else mem))
        prior=mem
        probe=max(1,(time.process_time_ns()-p+999)//1000)
        room=[m["cpu_slack_after_request_and_floor_usec"],m["elapsed_slack_after_request_and_floor_ns"]]
        _,us,bound,_,_=rules(longest,misses,unit[0],pressure,s["rate"])
        base=rules(longest,misses,unknown,pressure,s["rate"])[3]
        # Freeze local spending on reaching patience. A separate, bounded
        # observation phase requires successor requalification before dispatch.
        dormant=misses>=bound
        changed=False
        if mode=="prior":
            desired,choice,card,w=base,0,0,()
        else:
            options={name:select(live,base,probe,misses,name,c.REF) for name in ("equal","generated")}
            changed=options["equal"][:2]!=options["generated"][:2]
            desired,us,choice,card,w=options[mode]
        demand=min(desired,512-i%512)
        blocked=initial_fault or (deadline is not None and time.monotonic_ns()<deadline)
        limits=[0 if blocked else 64,64 if mem+guard<cap else 0,energy]
        fresh=not Path("revoked").exists()
        n=propose(fresh,alarm,misses>0,demand,room,unit,margin)
        if c.REF:
            assert n==exhaustive(fresh and (not alarm or misses>0),demand,*room,*[a+b for a,b in zip(unit,margin)])
        n=scoped(gen,gen,n,limits)
        if n and misses>=2:
            old=gen
            gen+=1
            assert not scoped(old,gen,n,limits)
            bank=c.Bank("dual")
            bank.load(bytes.fromhex(s["bank"]))
            off={tuple(q):v for q,v in s["baseline"]}
            assert bank.pack().hex()==s["bank"]
            m=c.qualify(anchor,s["tip"],i,s["peak"])
            room=[m["cpu_slack_after_request_and_floor_usec"],m["elapsed_slack_after_request_and_floor_ns"]]
            limits[1]=64 if int((c.GROUP/"memory.current").read_text())+guard<cap else 0
            n=scoped(gen,gen,propose(not Path("revoked").exists(),alarm,True,demand,room,unit,margin),limits)
        rec=dict(i=i,n=n,us=us,blocked=blocked,dormant=dormant,gen=gen,card=card,
                 choice=choice,changed=changed,weights=w,probe=probe,active=[a[0] for a in live])
        rows.append(rec)
        if not n:
            misses+=1
            if misses>=bound+32:
                break
            time.sleep((4000 if dormant else us)/1e6)
            continue
        lag=0
        if deadline is not None:
            lag=time.monotonic_ns()-deadline
            assert lag>=0
            recoveries.append([i,faults[i],lag,misses])
            deadline=None
        longest=max(longest,misses)
        waited=misses>0
        misses=unknown=0
        costs=[]
        for _ in range(n):
            m=c.qualify(anchor,s["tip"],s["index"],s["peak"])
            t,p=time.monotonic_ns(),time.process_time_ns()
            s,event=c.cycle(s,m,bank,off)
            costs.append([(time.process_time_ns()-p+999)//1000,time.monotonic_ns()-t])
            hits+=int(event["routed"])
            unknown+=int(event["eligible"] and not event["routed"])
            s["peak"]=list(map(max,s["peak"],costs[-1]))
            anchor.update(next=s["index"],tip=s["tip"])
        c.qualify(anchor,s["tip"],s["index"],s["peak"])
        actual=list(map(sum,zip(*costs)))
        assert all(a<=b for a,b in zip(actual,room))
        alarm=i>0 and any(a>n*(b+x) for a,b,x in zip(actual,unit,margin))
        pressure=n*(int(alarm)+int(waited))
        peak=list(map(max,zip(*costs)))
        if i:
            margin=[max(x,b-a) for x,a,b in zip(margin,unit,peak)]
        unit=peak
        rec.update(over=alarm,actual=actual)
        if mode!="prior":
            # Branch on unresolved observations and recovery separately.
            # Expire from the live pool only. Archive all witnesses, including ties.
            for src,m,o,l in [("observation",unknown,int(alarm),0),("recovery",0,0,lag//250000)]:
                if src=="recovery" and not lag:
                    continue
                entry=(len(history),m,o,l,n,probe)
                history.append((i,gen,src,entry))
                live.append(entry)
            live=live[-8:]
    out=dict(mode=mode,boot=c.BOOT,scope=c.SCOPE,hits=hits,tip=s["tip"],cycles=s["index"],
             cpu=time.process_time_ns()-start[1],wall=time.monotonic_ns()-start[0],
             rows=rows,history=history,recoveries=recoveries,authority=False,production=False,
             axes=[None,any(r["card"]>1 for r in rows),None,
                   s["index"]==c.N,len(recoveries)==7,None,False])
    Path("trial.json").write_text(json.dumps(out,sort_keys=True))
    assert s["index"]==c.N and [r[0] for r in recoveries]==list(faults)
    assert not scoped(gen,gen,1,[int(x is True) for x in out["axes"]])
    print("TRIAL",mode,c.STRIDE,hits,len(rows),len(history))


if __name__=="__main__":
    if sys.argv[1]=="check":
        check(Path(sys.argv[2]))
    else:
        run(sys.argv[2])
