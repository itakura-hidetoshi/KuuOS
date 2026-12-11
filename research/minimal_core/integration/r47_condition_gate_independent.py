"""Central Core Native R47 R3 independent non-effect condition assessment.
Separate diagnostic windows do not constitute an irrevocable credential.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-condition-gate-r47-r3-48736831945-1"
PIN="2a26128e6de5c3cf6ff23792cb7708643812948e"
TESTED="6da84a5a616591466a3d8477b12839f94e8f61f6"
BOOT="3fab91c5-9f3c-4875-8376-b41b6ec762d8"
RUNNER="GitHub Actions 1000448175"
ZIP="ce0b202fe2ada1ce9dea2c56e9a6eab2cd2833b2b32fbbf8c99d635b69444065"
NAME="KuuOS Central Core Native"
PLAN="research/minimal_core/central_core_native_naming_transition_20261211.md"
REFUSALS=["HOLD:tip_mismatch","HOLD:r47_window_binding","HOLD:r47_origin_not_in_journal","HOLD:r47_reservation_closed","HOLD:r47_reservation_identity","HOLD:r47_window_expired","HOLD:r47_reservation_exhausted","HOLD:inactive_fixture_worker"]
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/("research/minimal_core/integration/"+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def flags(g,x):
    need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in g.FLAGS.items()),"non_authority")
def vec(c,w):return dict(cpu_usec=c,elapsed_ns=w)
def modules(repo):return tuple(mod(repo,n) for n in ("r47_scoped_condition_gate","r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join"))
def audit(repo,d):
    g,r,p,j=modules(repo);report=read(d/"r47-result.json");flags(g,report)
    need(report["status"]=="R47_R1_SCOPED_CONDITION_GATE_SANDBOX_PASS" and report["independent_runner_certified"] is False and report["actual_native_worker_qualification"] is False and report["fixture_only"] is True and report["parent_members_rehashed"]==282,"report_scope")
    obstruction=read(d/"r47-r2-obstruction.json")
    need(obstruction["prior_exact_git_bytes"] is True and obstruction["prior_run_remains_failed"] is True and obstruction["original_refusal_rederived"] is True and obstruction["prior_expected_length"]==37 and obstruction["actual_length"]==40 and obstruction["r1_same_malformed_pin"] is True,"prior_failure")
    need((d/"r47-preflight.tsv").read_text().splitlines()[-1]=="ALL_FIXED_PREFLIGHT_GUARDS_PASS","preflight")
    stats={};boots=set()
    for mode in ("normal","optimized"):
        q=d/("r47-"+mode);v=read(q/"result.json");flags(g,v);m=read(d/("r47-cgroup-"+mode+".json"));samples=read(q/"samples.json")
        b=(q/"journal.jsonl").read_bytes();lines=b.splitlines(keepends=True);ev=[json.loads(x) for x in lines]
        need(h(b)==v["journal_sha256"] and len(lines)==8 and len(samples)==v["fresh_sample_count"]==16,"journal_domain")
        s=v["scope"];a=v["anchor"];boots.add(m["boot_id"])
        need(s["boot_id"]==m["boot_id"]==a["start"]["boot_id"]==m["after"]["boot_id"] and s["cgroup"]==m["cgroup"] and s["inode"]==m["inode"] and all(s["root_identity"][k]==m["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and a==m["anchor"],"meter_scope")
        need(m["drained"] is True and m["exit_code"]==0 and m["result"]=="OBSERVED_RESEARCH_ONLY" and m["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        cpu=m["cpu_delta"]["usage_usec"];elapsed=m["after"]["boot_after_ns"]-a["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        for i,x in enumerate(samples):
            j.check_sample(x);need(r.domain(x)==s and a["start"]["boot_after_ns"]<=x["boot_before_ns"]<=x["boot_after_ns"]<=m["after"]["boot_before_ns"] and x["cpu"]["usage_usec"]<=m["end_cpu"]["usage_usec"],"sample_scope")
            if i:need(samples[i-1]["boot_after_ns"]<=x["boot_before_ns"] and all(samples[i-1]["cpu"][k]<=x["cpu"][k] for k in x["cpu"]),"sample_monotone")
        prev="0"*64
        for i,(e,line,si) in enumerate(zip(ev,lines,(0,1,3,6,8,12,13,15))):
            body=dict(schema="r41-reservation-journal-v1",seq=i,prev=prev,payload=e["payload"])
            need(type(e["seq"]) is int and e==dict(**body,sha256=pin(body)) and raw(e)==line and e["payload"]["sample"]==samples[si],"chain_sample")
            prev=e["sha256"]
        need(prev==v["tip"] and [e["payload"]["op"]["kind"] for e in ev[1:]]==["reserve","observe","cancel","reserve","cancel","reserve","settle"],"journal_kinds")
        states=[r.replay(p,j,b"".join(lines[:i+1]),e["sha256"]) for i,e in enumerate(ev)]
        need(states[-1]["state"]["active"] is None and states[-1]["state"]["blocked"] is True and states[-1]["state"]["closed"]==3,"terminal")
        wins=v["windows"];need(len(wins)==4,"window_domain")
        for x,idx,span in zip(wins,(1,4,4,6),(1000000000,1000000000,20000000,1000000000)):
            act=states[idx]["state"]["active"];sa=act["start"]
            body=dict(schema="r47-local-research-window-v1",scope=s,reservation_id=act["id"],reservation_start_sha256=pin(sa),demand=act["demand"],anchor_sha256=pin(a),issued_from_tip=ev[idx]["sha256"],start_ns=sa["boot_before_ns"],expires_ns=sa["boot_before_ns"]+span,window_ns=span,fixture_only=True)
            need(raw(x)==raw(dict(**body,sha256=pin(body),**g.FLAGS)),"independent_window")
        for x,idx,si,wi in zip(v["positive"],(1,2,4),(2,4,10),(0,0,1)):
            st=states[idx];act=st["state"]["active"];sa=act["start"];ss=samples[si];win=wins[wi];demand=act["demand"]
            need(x["sample"]==ss and x["window"]==win and ss["boot_before_ns"]>=win["start_ns"] and ss["boot_after_ns"]<win["expires_ns"],"positive_window")
            used=vec(ss["cpu"]["usage_usec"]-sa["cpu"]["usage_usec"],ss["boot_after_ns"]-sa["boot_after_ns"])
            unused={k:demand[k]-used[k] for k in demand}
            need(all(used[k]>=0 and unused[k]>0 for k in demand),"remaining")
            remain=vec(179900000-ss["cpu"]["usage_usec"],239750000000-(ss["boot_after_ns"]-a["start"]["boot_before_ns"]))
            unallocated={k:remain[k]-unused[k] for k in remain};need(all(x>=0 for x in unallocated.values()),"headroom")
            ex=dict(status="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT",qualification="HOLD",condition_window_matched=True,condition_reservation_open=True,condition_live_scope_matched=True,window_sha256=win["sha256"],journal_tip=st["tip"],sample_sha256=pin(ss),scope=s,reservation_id=act["id"],accounting=dict(requested=demand,consumed_group_delta=used,unused=unused,overrun=vec(0,0)),balance=dict(cumulative_group_consumption=vec(ss["cpu"]["usage_usec"],ss["boot_after_ns"]-a["start"]["boot_before_ns"]),remaining_after_floor=remain,outstanding=unused,unallocated=unallocated),production_obstructions=["PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"],**g.FLAGS)
            need(raw(ex)==raw(x["result"]),"independent_assessment")
        need(samples[11]["boot_after_ns"]>=wins[2]["expires_ns"],"actual_expiry")
        need(samples[14]["cpu"]["usage_usec"]-samples[13]["cpu"]["usage_usec"]>wins[3]["demand"]["cpu_usec"],"actual_exhaustion")
        need(v["refusals"]==REFUSALS and len(v["positive"])==3 and all(v[k] is True for k in ("actual_expiry_observed","cancellation_retained","overrun_latched","stopped_worker_refused")),"retained_tests")
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,fresh_samples=16,journal_records=8,positive_research_assessments=3,refusals=8)
    need(len(boots)==1 and stats==report["mode_stats"],"mode_stats")
    return dict(boot=next(iter(boots)),modes=stats)
def parent(repo,archive,out):
    g,*_=modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);flags(g,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="de699c0ee3da7d4b86fe313f20dfce4fbfad1264","receipt_pin")
    need(v["status"]=="R47_R1_SCOPED_CONDITION_GATE_SANDBOX_PASS" and v["run_id"]=="48736831945" and v["runner"]==RUNNER and v["tested_head"]==TESTED and len(v["files"])==16,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==16 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"archive_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d);need(a["boot"]==BOOT,"parent_boot")
    put(out/"r47-independent-parent-audit.json",dict(members=16,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**a,**g.FLAGS))
def extra(repo,d):
    g,r,p,j=modules(repo);cases=[];limitations=[]
    for mode in ("normal","optimized"):
        q=d/("r47-"+mode);v=read(q/"result.json");samples=read(q/"samples.json");lines=(q/"journal.jsonl").read_bytes().splitlines(keepends=True);ev=[json.loads(x) for x in lines];win=v["windows"]
        states=[r.replay(p,j,b"".join(lines[:i+1]),e["sha256"]) for i,e in enumerate(ev)]
        def refused(name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def eval_at(i,w,s):return g.evaluate(r,p,j,states[i],w,s)
        refused("actual_cancelled_window",lambda:eval_at(3,win[0],samples[7]),"HOLD:r47_reservation_closed")
        refused("actual_replaced_reservation",lambda:eval_at(4,win[0],samples[9]),"HOLD:r47_reservation_identity")
        refused("actual_expired_short_window",lambda:eval_at(4,win[2],samples[11]),"HOLD:r47_window_expired")
        refused("actual_exhausted_reservation",lambda:eval_at(6,win[3],samples[14]),"HOLD:r47_reservation_exhausted")
        old=read(repo/P/("r47-"+mode)/"samples.json")[2]
        refused("prior_runner_sample",lambda:eval_at(1,win[0],old),"r40_boot_mismatch")
        x=copy.deepcopy(samples[2]);x["worker_identity"]["start_ticks"]+=1
        refused("foreign_worker_generation",lambda:eval_at(1,win[0],x),"HOLD:r47_worker_scope")
        x=copy.deepcopy(samples[2]);x["cpu"]["usage_usec"]=samples[1]["cpu"]["usage_usec"]-1
        refused("counter_regression",lambda:eval_at(1,win[0],x),"HOLD:r47_observation_regression")
        x=copy.deepcopy(win[0]);x["authority"]=True
        refused("window_authority_promotion",lambda:eval_at(1,x,samples[2]),"HOLD:r47_window_binding")
        x=copy.deepcopy(win[0]);x["window_ns"]=True
        refused("bool_window",lambda:eval_at(1,x,samples[2]),"HOLD:r47_window_domain")
        # An explicit new diagnostic duration anchored at the same reserve is
        # not a renewal token. Show that shorter-window expiry is not global
        # cancellation of other windows, rather than claiming it is.
        longer=eval_at(4,win[1],samples[11]);flags(g,longer)
        need(longer["qualification"]=="HOLD" and longer["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT","duration_counterexample")
        limitations.append(dict(mode=mode,short_window_expired=True,other_anchored_window_matched=True,global_irrevocable_window_revocation=False,authority=False,execution_permission=False))
        # Actual Gate CAS and origin verification on isolated historical copies.
        with tempfile.TemporaryDirectory(dir=d) as td:
            qp=Path(td)/"journal";qp.write_bytes(b"".join(lines[:3]))
            def forbidden():raise ValueError("unexpected_sampler")
            gate=g.Gate(r,r.Journal(qp,p,j,forbidden))
            before=qp.read_bytes()
            refused("actual_stale_tip",lambda:gate.assess(ev[1]["sha256"],win[0]),"HOLD:tip_mismatch")
            bad=copy.deepcopy(win[0]);bad["issued_from_tip"]="0"*64
            refused("wrong_window_origin",lambda:gate.assess(ev[2]["sha256"],bad),"HOLD:r47_origin_not_in_journal")
            need(qp.read_bytes()==before,"no_refused_write")
    need(len(cases)==22,"extra_count")
    return dict(additional_cases=cases,diagnostic_window_limitations=limitations,actual_prior_invocation_inputs=True,fixture_only=True,**g.FLAGS)
def finish(repo,d):
    g,*_=modules(repo);old=read(d/"r47-independent-parent-audit.json");v=audit(repo,d)
    need(old["members"]==16 and old["exact_git_bytes"] is True and v["boot"]!=BOOT and v["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    x=extra(repo,d);put(d/"r47-independent-extra.json",x)
    report=read(d/"r47-result.json")
    report.update(status="R47_R3_SCOPED_CONDITION_GATE_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=v["boot"],parent_sandbox_members=16,parent_sandbox_exact_git_bytes=True,
        independent_assessments=6,independent_windows=8,retained_refusals_checked=16,additional_refusals=22,
        diagnostic_window_limitations_retained=True,independent_mode_stats=v["modes"],extra_sha256=h(raw(x)),
        display_name=NAME,naming_transition_planned=True,naming_plan_sha256=h((repo/PLAN).read_bytes()),formal_rename_completed=False)
    flags(g,report);put(d/"r47-independent-result.json",report);print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
