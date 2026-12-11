"""R48 independent reconstruction and actual local CAS race.
Historical fixture evaluation is not live admission or production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
from importlib.util import spec_from_file_location,module_from_spec
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r48-r1-48751229434-1"
PIN="3b60decd11b2fc0d45def37d130f06b660069b29"
TESTED="f32340b2c3f8056d5b748d736521bdff6867e64e"
RUNNER="GitHub Actions 1000448233"
BOOT="ddc4ab33-a7d6-4e3f-8b0f-34f4d3d3e31d"
ZIP="cb6044f8f50f7d399f0e2e2918968f9d76e65017baa4fe18c8e60b9e49db1fa7"
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def mod(repo,name):
    s=spec_from_file_location(name,repo/(DIR+name+".py"));m=module_from_spec(s);s.loader.exec_module(m);return m
def modules(repo):
    return tuple(mod(repo,n) for n in ("r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join","r47_scoped_condition_gate","r48_persistent_qualification"))
def flags(g,q,x):
    need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in q.flags(g).items()),"non_authority")
    need(x["authority"] is False and x["execution_permission"] is False and x["current_native_execution_eligibility"]=="HOLD" and x["global_rollback_protection"] is False,"explicit_non_authority")
def chain(b,schema):
    need(b and b.endswith(b"\n"),"chain_boundary");out=[];prev="0"*64
    for i,line in enumerate(b.splitlines(keepends=True)):
        e=json.loads(line);body=dict(schema=schema,seq=i,prev=prev,payload=e["payload"])
        need(type(e["seq"]) is int and raw(e)==line==raw(dict(**body,sha256=pin(body))),"independent_chain")
        out.append(e);prev=e["sha256"]
    return out
def domain(s):return {k:s[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def window(g,scope,a,origin,span):
    x=origin["payload"];s=x["sample"];d=x["op"]["demand"]
    need(type(span) is int and 0<span<=2000000000 and span<=d["elapsed_ns"],"window_domain")
    body=dict(schema="r47-local-research-window-v1",scope=scope,reservation_id=x["result"]["id"],reservation_start_sha256=pin(s),
        demand=d,anchor_sha256=pin(a),issued_from_tip=origin["sha256"],start_ns=s["boot_before_ns"],expires_ns=s["boot_before_ns"]+span,window_ns=span,fixture_only=True)
    return dict(**body,sha256=pin(body),**g.FLAGS)
def vec(c,w):return dict(cpu_usec=c,elapsed_ns=w)
def calculation(g,a,scope,origin,w,s,tip):
    start=origin["payload"]["sample"];d=w["demand"]
    need(domain(s)==scope and start["boot_after_ns"]<=s["boot_before_ns"] and all(start["cpu"][k]<=s["cpu"][k] for k in start["cpu"]),"independent_sample_scope")
    if s["boot_after_ns"]>=w["expires_ns"]:return "EXPIRED",None
    used=vec(s["cpu"]["usage_usec"]-start["cpu"]["usage_usec"],s["boot_after_ns"]-start["boot_after_ns"])
    if any(used[k]>=d[k] for k in d):return "EXHAUSTED",None
    unused={k:d[k]-used[k] for k in d}
    elapsed=s["boot_after_ns"]-a["start"]["boot_before_ns"]
    remain=vec(179900000-s["cpu"]["usage_usec"],239750000000-elapsed)
    unalloc={k:remain[k]-unused[k] for k in remain}
    if any(x<0 for x in list(remain.values())+list(unalloc.values())):return "RESOURCE_HEADROOM_LOST",None
    return None,dict(status="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT",qualification="HOLD",condition_window_matched=True,
        condition_reservation_open=True,condition_live_scope_matched=True,window_sha256=w["sha256"],journal_tip=tip,sample_sha256=pin(s),scope=scope,
        reservation_id=w["reservation_id"],accounting=dict(requested=d,consumed_group_delta=used,unused=unused,overrun=vec(0,0)),
        balance=dict(cumulative_group_consumption=vec(s["cpu"]["usage_usec"],elapsed),remaining_after_floor=remain,outstanding=unused,unallocated=unalloc),
        production_obstructions=["PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"],**g.FLAGS)
def state_report(g,q,st,tip,rt,n):
    return dict(tip=tip,next_seq=n,state=st,observed_reservation_tip=rt,status="HISTORICAL_STATE_ONLY",qualification="HOLD",**q.flags(g))
def mode_audit(repo,d,mode):
    r,p,j,g,q=modules(repo);x=d/("r48-"+mode);v=read(x/"result.json");flags(g,q,v)
    meter=read(d/("r48-cgroup-"+mode+".json"));samples=read(x/"samples.json");a=v["anchor"];scope=v["scope"]
    need(scope["boot_id"]==meter["boot_id"]==a["start"]["boot_id"]==meter["after"]["boot_id"] and scope["cgroup"]==meter["cgroup"] and scope["inode"]==meter["inode"] and all(scope["root_identity"][k]==meter["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and a==meter["anchor"],"scope_meter")
    need(meter["drained"] is True and meter["result"]=="OBSERVED_RESEARCH_ONLY" and meter["exit_code"]==0 and meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
    cpu=meter["cpu_delta"]["usage_usec"];elapsed=meter["after"]["boot_after_ns"]-a["start"]["boot_before_ns"]
    need(0<cpu<=180000000 and 0<elapsed<=240000000000 and len(samples)==16,"budget")
    for i,s in enumerate(samples):
        j.check_sample(s);need(domain(s)==scope and a["start"]["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"]<=meter["after"]["boot_before_ns"] and all(s["cpu"][k]<=meter["end_cpu"][k] for k in s["cpu"]),"sample_binding")
        if i:need(samples[i-1]["boot_after_ns"]<=s["boot_before_ns"] and all(samples[i-1]["cpu"][k]<=s["cpu"][k] for k in s["cpu"]),"sample_order")
    b=(x/"reservation.jsonl").read_bytes();z=(x/"qualification.jsonl").read_bytes()
    need(h(b)==v["reservation_sha256"] and h(z)==v["qualification_sha256"],"journal_digests")
    rs=chain(b,"r41-reservation-journal-v1");qs=chain(z,"r48-diagnostic-qualification-journal-v1")
    need(len(rs)==9 and len(qs)==10 and rs[-1]["sha256"]==v["reservation_tip"] and qs[-1]["sha256"]==v["qualification_tip"],"journal_domain")
    need(rs[0]["payload"]["anchor"]==a and qs[0]["payload"]==dict(kind="genesis",reservation_root=rs[0]["sha256"]),"roots")
    need([e["payload"]["op"]["kind"] for e in rs[1:]]==["reserve","cancel","reserve","cancel","reserve","cancel","reserve","settle"],"r41_operations")
    need([e["payload"]["op"]["kind"] for e in qs[1:]]==["issue","assess","assess","issue","revoke","issue","assess","issue","assess"],"r48_operations")
    bound=[e["payload"]["sample"] for e in rs]+[e["payload"]["sample"] for e in qs[1:] if e["payload"]["sample"] is not None]
    need(sorted(map(raw,bound))==sorted(map(raw,samples)) and len(set(map(raw,bound)))==16,"all_sample_bindings")
    origins={};active={};current=None
    for e in rs:
        t=e["sha256"];pl=e["payload"]
        if e["seq"]:
            op=pl["op"];i=pl["result"]["id"]
            if op["kind"]=="reserve":
                need(current is None and i not in origins,"reservation_uniqueness")
                expected_id=pin(dict(scope=scope,anchor=a,seq=e["seq"],demand=op["demand"]))
                need(i==expected_id,"reservation_identity")
                origins[i]=e;current=i
            else:
                need(current==i and op["id"]==i,"reservation_close");current=None
        active[t]=(e["seq"],current)
    st=dict(root=rs[0]["sha256"],last_r41_seq=0,last_sample=None,entries={});history={};results=[]
    for e in qs[1:]:
        pl=e["payload"];op=pl["op"];i=op["id"];t=pl["reservation_tip"];n,live=active[t];s=pl["sample"]
        need(n>=st["last_r41_seq"] and i in origins,"reservation_chronology")
        old=st["entries"].get(i)
        if op["kind"]=="issue":
            need(old is None and live==i,"unique_issue")
            w=window(g,scope,a,origins[i],op["window_ns"])
        else:
            need(old is not None and old["status"]=="OPEN_DIAGNOSTIC","absorbing_terminal")
            w=old["window"]
        if op["kind"]=="revoke":reason="EXPLICIT_REVOCATION";cr=None;need(s is None,"revoke_sample")
        elif live!=i:reason="RESERVATION_CLOSED";cr=None;need(s is None,"closed_sample")
        else:
            need(type(s) is dict,"assessment_sample");last=st["last_sample"]
            if last is not None:need(last["boot_after_ns"]<=s["boot_before_ns"] and all(last["cpu"][k]<=s["cpu"][k] for k in last["cpu"]),"assessment_order")
            reason,cr=calculation(g,a,scope,origins[i],w,s,t);st["last_sample"]=s
        status="OPEN_DIAGNOSTIC" if reason is None else "TERMINAL"
        st["entries"][i]=dict(window=w,status=status,reason=reason);st["last_r41_seq"]=n
        report=dict(status="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" if reason is None else "TERMINAL_RESEARCH_RECORD",reservation_id=i,
            window_sha256=w["sha256"],persistent_status=status,reason=reason,reservation_tip=t,condition_result=cr,qualification="HOLD",**q.flags(g))
        need(raw(report)==raw(pl["result"]),"independent_result:"+str(e["seq"]))
        results.append(report);history[e["sha256"]]=state_report(g,q,copy.deepcopy(st),e["sha256"],t,e["seq"]+1)
    need(raw(results)==raw(v["results"]) and sorted(y["reason"] for y in st["entries"].values())==["EXHAUSTED","EXPIRED","EXPLICIT_REVOCATION","RESERVATION_CLOSED"],"terminal_domain")
    final=state_report(g,q,st,qs[-1]["sha256"],rs[-1]["sha256"],len(qs))
    need(raw(final)==raw(v["terminal_state"])==raw(q.replay(r,p,j,g,q.source(r,p,j,b,rs[-1]["sha256"]),z,qs[-1]["sha256"])),"independent_terminal")
    need(r.replay(p,j,b,rs[-1]["sha256"])["state"]["blocked"] is True,"r41_overrun_latched")
    for c in v["cold_recoveries"]:
        y=history[c["qualification_tip"]]
        need(c["separate_process"] is True and c["reservation_tip"]==y["observed_reservation_tip"] and c["state_sha256"]==pin(y),"cold_recovery")
    need(len(v["cold_recoveries"])==3 and len(v["checks"])==11 and v["actual_crash_copies"] is True,"recorded_cases")
    lines=z.splitlines(keepends=True);prefix=b"".join(lines[:5]);rev=lines[5]
    need((x/"crash-rollback.jsonl").read_bytes()==prefix and (x/"crash-torn.jsonl").read_bytes()==prefix+rev[:len(rev)//2] and (x/"crash-lost_ack.jsonl").read_bytes()==prefix+rev,"crash_exact_bytes")
    c=v["expired_long_counterexample"];i=qs[1]["payload"]["op"]["id"];long=window(g,scope,a,origins[i],2000000000)
    expired_sample=qs[3]["payload"]["sample"]
    reason,res=calculation(g,a,scope,origins[i],long,expired_sample,rs[1]["sha256"])
    need(c["sample"]==expired_sample and raw(c["window"])==raw(long) and reason is None and raw(c["result"])==raw(res) and st["entries"][i]["reason"]=="EXPIRED","retained_long_window")
    return scope["boot_id"],dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,records=len(qs),terminal_states=4,cold_recoveries=3,refusals=11,samples=16)
def audit(repo,d):
    boots=set();stats={}
    for mode in ("normal","optimized"):
        boot,s=mode_audit(repo,d,mode);boots.add(boot);stats[mode]=s
    v=read(d/"r48-result.json");r,p,j,g,q=modules(repo);flags(g,q,v)
    need(len(boots)==1 and stats==v["mode_stats"] and v["status"]=="R48_R1_PERSISTENT_QUALIFICATION_SANDBOX_PASS" and v["parent_members_rehashed"]==19 and v["parent_counterexamples_retained"]==2 and v["independent_runner_certified"] is False,"audit_summary")
    return dict(boot=next(iter(boots)),modes=stats)
def parent(repo,archive,out):
    r,p,j,g,q=modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);flags(g,q,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="acd53cab088d67ac30cc1b19803c891cb11ff931","receipt_pin")
    need(v["status"]=="R48_R1_PERSISTENT_QUALIFICATION_SANDBOX_PASS" and v["run_id"]=="48751229434" and v["tested_head"]==TESTED and v["runner"]==RUNNER and len(v["files"])==22,"receipt_domain")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as f:
        ns=[x.filename for x in f.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==22 and set(ns)==set(v["files"]) and f.testzip() is None,"archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=f.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r48-independent-parent-audit.json",dict(members=22,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**a,**q.flags(g)))
def no_sample():raise ValueError("unexpected_live_sample")
def journal(repo,rp,qp):
    r,p,j,g,q=modules(repo);return q.Journal(qp,r,r.Journal(rp,p,j,no_sample),g)
def race(repo,rp,qp,rt,qt,i):
    obj=journal(repo,rp,qp)
    try:tip,v=obj.apply(rt,qt,dict(kind="revoke",id=i))
    except ValueError as e:return dict(refusal=str(e))
    return dict(tip=tip,reason=v["reason"],authority=v["authority"],execution_permission=v["execution_permission"])
def extra(repo,d):
    r,p,j,g,q=modules(repo);cases=[];limits=[];races=[]
    for mode in ("normal","optimized"):
        x=d/("r48-"+mode);b=(x/"reservation.jsonl").read_bytes();z=(x/"qualification.jsonl").read_bytes()
        rl=b.splitlines(keepends=True);ql=z.splitlines(keepends=True);rs=[json.loads(l) for l in rl];qs=[json.loads(l) for l in ql]
        rt=rs[-1]["sha256"];qt=qs[-1]["sha256"];src=q.source(r,p,j,b,rt)
        def refused(name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        with tempfile.TemporaryDirectory() as td:
            rp=Path(td)/"reservation";qp=Path(td)/"qualification"
            def write(path,data):path.write_bytes(data);path.chmod(0o600)
            write(rp,b);write(qp,z);obj=journal(repo,rp,qp)
            state=obj.recover(rt,qt)
            for i,e in state["state"]["entries"].items():
                for k,why in (("issue","HOLD:r48_already_registered"),("assess","HOLD:r48_terminal"),("revoke","HOLD:r48_terminal")):
                    op=dict(kind=k,id=i)
                    if k=="issue":op["window_ns"]=2000000000
                    refused(e["reason"]+":"+k,lambda op=op:obj.apply(rt,qt,op),why)
            refused("stale_qualification_tip",lambda:obj.recover(rt,qs[8]["sha256"]),"HOLD:r48_tip_mismatch")
            refused("stale_reservation_tip",lambda:obj.recover(rs[7]["sha256"],qt),"HOLD:tip_mismatch")
            need(rp.read_bytes()==b and qp.read_bytes()==z,"refused_no_write")
            # Validly rehashed result forgery still fails semantic replay.
            pl=copy.deepcopy(qs[-1]["payload"]);pl["result"]["reason"]="EXPIRED"
            forged=q.event(9,qs[8]["sha256"],pl)
            refused("rehash_false_reason",lambda:q.replay(r,p,j,g,src,b"".join(ql[:9])+raw(forged),forged["sha256"]),"HOLD:r48_replay_result")
            pl=copy.deepcopy(qs[-1]["payload"]);pl["result"]["authority"]=True
            forged=q.event(9,qs[8]["sha256"],pl)
            refused("rehash_authority_escalation",lambda:q.replay(r,p,j,g,src,b"".join(ql[:9])+raw(forged),forged["sha256"]),"HOLD:r48_replay_result")
            # Real archived crash bytes; both journals' pre-revocation tips.
            rt0=rs[3]["sha256"];qt0=qs[4]["sha256"];qt1=qs[5]["sha256"];i=qs[5]["payload"]["op"]["id"]
            write(rp,b"".join(rl[:4]))
            for name,tip,why in (("rollback",qt1,"HOLD:r48_tip_mismatch"),("torn",qt1,"HOLD:r48_torn_or_size"),("lost_ack",qt0,"HOLD:r48_tip_mismatch")):
                write(qp,(x/("crash-"+name+".jsonl")).read_bytes());refused("actual_crash_"+name,lambda tip=tip:obj.recover(rt0,tip),why)
                if name=="lost_ack":need(obj.recover(rt0,qt1)["state"]["entries"][i]["reason"]=="EXPLICIT_REVOCATION","durable_lost_ack")
            write(qp,b"".join(ql[:5]))
            # Explicit negative result: a valid rollback of BOTH logs AND both
            # trusted tips is indistinguishable from the old historical state.
            historical=obj.recover(rt0,qt0);flags(g,q,historical)
            need(historical["state"]["entries"][i]["status"]=="OPEN_DIAGNOSTIC" and historical["qualification"]=="HOLD","rollback_counterexample")
            limits.append(dict(mode=mode,both_historical_tips_accepted=True,old_diagnostic_open=True,live_qualification=False,
                global_rollback_protection=False,authority=False,execution_permission=False))
            # Two real processes compete on one expected qualification tip.
            args=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"race",str(repo),str(rp),str(qp),rt0,qt0,i]
            ps=[subprocess.Popen(args,stdout=subprocess.PIPE,stderr=subprocess.PIPE) for _ in range(2)]
            out=[]
            for child in ps:
                so,se=child.communicate(timeout=30);need(child.returncode==0,"race_process:"+se.decode(errors="replace"));out.append(json.loads(so))
            success=[y for y in out if "tip" in y];fail=[y for y in out if "refusal" in y]
            need(success==[dict(tip=qt1,reason="EXPLICIT_REVOCATION",authority=False,execution_permission=False)] and fail==[dict(refusal="HOLD:r48_tip_mismatch")],"actual_cas_race")
            need(qp.read_bytes()==b"".join(ql[:6]) and rp.read_bytes()==b"".join(rl[:4]) and obj.recover(rt0,qt1)["state"]["entries"][i]["reason"]=="EXPLICIT_REVOCATION","race_exact_bytes")
            races.append(dict(mode=mode,actual_processes=2,committed=1,stale_rejected=1,exact_revocation_bytes=True))
    need(len(cases)==38 and len(limits)==2 and len(races)==2,"extra_domain")
    return dict(additional_refusals=cases,rollback_limitations=limits,actual_competing_writers=races,**q.flags(g))
def finish(repo,d):
    r,p,j,g,q=modules(repo);old=read(d/"r48-independent-parent-audit.json");a=audit(repo,d)
    need(old["members"]==22 and old["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    x=extra(repo,d);put(d/"r48-independent-extra.json",x)
    v=read(d/"r48-result.json");v.update(status="R48_R1_PERSISTENT_QUALIFICATION_INDEPENDENT_PASS",independent_runner_certified=True,independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=22,parent_sandbox_exact_git_bytes=True,
        independent_mode_stats=a["modes"],independent_transition_reconstructions=18,additional_refusals=38,actual_cas_races=2,
        external_tip_rollback_counterexamples=2,extra_sha256=pin(x))
    flags(g,q,v);put(d/"r48-independent-result.json",v);print(raw(v).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    elif op=="race":print(raw(race(*map(Path,sys.argv[2:5]),*sys.argv[5:])).decode(),end="")
    else:raise SystemExit("unknown operation")
