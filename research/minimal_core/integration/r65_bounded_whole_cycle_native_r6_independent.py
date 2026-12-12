"""R65 R6 independent runner: unchanged R6 execution, independently reconstruct
cycle resource accounting, compare fresh wire evidence, reject mutated records.
Historical fixtures are not live observations. No production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="1c805f1cd1d5aab912b3726d6177de241fb94c73"
PARENT_TREE="7a142c406d02057127cdb10d89a5a1e303ec2e9b"
TESTED="29f25121b8ec7dff9b7b8d5768a26a58075ed43d"
TESTED_TREE="5929d04b54bd350af12576bc67df5694277a4663"
SOURCE="r65_bounded_whole_cycle_native_r6.py"
SOURCE_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
SANDBOX=E+"central-core-native-r21-r65-r6-48931342304-1/"
RECEIPT="852e1a2b2639bdf7375a931bf24267e1a8c895dd"
RECEIPT_SHA="93357473f38ba04c549cf7b169104d46c06fe33827cac986a31aaf14648e02c3"
ZIP="a703a58b0b21d3a698f9ec8b4d1d6f72f34ae6ff120897384b0a34f9cfbd4236"
RESULT_SHA="b9462c2814e22ada7f123c448ec1fea9298eddb5ebf286a9241c7a7fe8bb9878"
BOOT="aa1ac5cb-51e0-486d-b8a6-df8d1a72c6f2"
RUNNER="GitHub Actions 1000448911"
MAIN="071957504b510c9e92544f9b7f08d1f2c5f2b318"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R64I="r64_live_stale_request_rejection_independent.py"
R64I_BLOB="fed17406b94d10b8f67648fc94f10431caa1e92d"
MODES=("normal","optimized")
CPU=180000000
WALL=240000000000
SUP=5000000
SERVICE=10000000
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError("r65i:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def fixed_check(repo,fixed,root):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==TESTED,"parent")
    need(rev(fixed,"HEAD")==TESTED and rev(fixed,"HEAD^{tree}")==TESTED_TREE and not git(fixed,"diff","--name-only","HEAD","--"),"fixed_tree")
    need(rev(repo,"HEAD:"+D+SOURCE)==rev(fixed,"HEAD:"+D+SOURCE)==SOURCE_BLOB and blob((fixed/D/SOURCE).read_bytes())==SOURCE_BLOB,"fixed_source")
    load(fixed/D/SOURCE,SOURCE_BLOB,"r65i_fixed_r6").main_relation(repo,root)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"distinct_runner")
def cycle_bundle(p,mode):
    t=p/"reexecution/replay";cr=t/"crash";fr=t/"fresh"
    return dict(c=read(p/("r65-cycle-"+mode+".json")),terminal=read(p/("r65-inner-terminal-"+mode+".json")),old=read(cr/("r62-"+mode+".json")),meter=read(fr/("r57-service-"+mode)/"meter.json"),fresh=read(fr/("cgroup-"+mode+".json")),link=read(t/("r63-continuity-"+mode+".json")),ad=read(p/("r65-fresh-admission-"+mode+".json")))
def verify_cycle(b,mode,expected_boot):
    c,t,o,m,f,l,a=(b[k] for k in ("c","terminal","old","meter","fresh","link","ad"))
    need(c["mode"]==t["mode"]==o["mode"]==f["mode"]==l["mode"]==mode and c["boot"]==t["boot"]==o["boot"]==f["boot_id"]==l["boot"]==expected_boot,"cycle_scope")
    need(c["limits"]==dict(cpu_usec=CPU,wall_ns=WALL) and c["poll_interval_ms"]==20 and c["scope"]=="inclusive_cycle_cgroup_plus_external_monitor" and c["hard_zero_overshoot_guarantee"] is False,"unchanged_limits")
    need(c["exit_code"]==0 and c["refusal"] is None and c["drained"] is True and c["kill_issued"] is False and not c["remaining_child_groups"],"terminal")
    delta=c["cpu_after"]["usage_usec"]-c["cpu_before"]["usage_usec"]
    need(delta==c["cgroup_cpu"]["usage_usec"] and c["total_cpu_usec"]==delta+c["monitor_cpu_usec"] and 0<c["total_cpu_usec"]<=CPU,"cycle_cpu")
    need(c["end_ns"]-c["start_ns"]==c["elapsed_ns"] and 0<c["elapsed_ns"]<=WALL,"cycle_wall")
    need(t["pid"]==c["inner_pid"]==o["supervisor_pid"]==l["supervisor_pid"]==f["root_identity"]["ppid"] and t["root_inode"]==c["outer_inode"] and t["supervisor_cpu_since_exec"] is True,"supervisor_identity")
    need(c["start_ns"]<=t["finished_ns"]<=c["end_ns"] and 0<=t["cpu"]["usage_usec"]<=delta,"terminal_meter")
    need(o["actual_service_sigkill"] is o["completion_unconfirmed"] is o["old_requests_refused"] is True and o["redispatch_performed"] is False and l["old_invocation_completed"] is l["old_retry_performed"] is l["old_store_or_qualification_restored"] is False,"old_scope")
    need(f["drained"] is True and f["exit_code"]==m["service_exit"]==0 and f["cpu_delta"]["usage_usec"]==m["native_cpu_usec"] and m["service_pid"]==l["fresh_service_pid"] and f["cgroup"]==l["fresh_cgroup"],"fresh_scope")
    need(o["total_cpu_usec"]==o["cgroup"]["cpu_delta"]["usage_usec"]+o["old_service_cpu_usec"]+o["new_service_cpu_usec"]+o["supervisor_cpu_usec"]+o["client"]["client_cpu_usec"] and m["total_cpu_usec"]==m["native_cpu_usec"]+m["service_cpu_usec"]+m["supervisor_cpu_usec"],"individual_meters")
    individual=o["total_cpu_usec"]+m["total_cpu_usec"]
    sup=t["supervisor_cpu_usec"]+c["monitor_cpu_usec"]
    svc=o["old_service_cpu_usec"]+o["new_service_cpu_usec"]+m["service_cpu_usec"]
    need(individual==l["two_metered_invocation_cpu_sum_usec"] and 0<individual<=delta,"individual_sum")
    need(0<sup<=SUP and o["supervisor_cpu_usec"]+m["supervisor_cpu_usec"]<=t["supervisor_cpu_usec"],"combined_supervisor")
    need(0<svc<=SERVICE,"combined_service")
    need(a["remaining_cpu_usec"]==CPU-a["observed_cpu"]["usage_usec"] and a["remaining_cpu_usec"]>=a["minimum_reserved_cpu_usec"] and a["not_a_future_capacity_guarantee"] is True,"fresh_admission")
    samples=c["samples"]
    need(len(samples)>1,"samples")
    last_ns=c["start_ns"]-1;last_cpu=-1;last_monitor=-1
    witnesses=set()
    for s in samples:
        v=s["cgroup_cpu"]["usage_usec"];w=s["monitor_cpu_usec"]
        need(last_ns<s["sample_ns"]<=c["end_ns"] and last_cpu<=v<=delta and last_monitor<=w<=c["monitor_cpu_usec"] and s["total_cpu_usec"]==v+w,"sample_accounting")
        last_ns,last_cpu,last_monitor=s["sample_ns"],v,w
        for n,g in ((o["cgroup"]["cgroup"],o["cgroup"]),(f["cgroup"],f)):
            z=s["descendant_groups"].get(n)
            if z is not None:
                need(z["inode"]==g["inode"] and 0<=z["cpu"]["usage_usec"]<=g["cpu_delta"]["usage_usec"],"nested_identity")
                if z["populated"]==1 and z["cpu"]["usage_usec"]>0:witnesses.add(n)
    need(len(witnesses)==2,"nested_witness")
    return dict(cycle_cpu_usec=c["total_cpu_usec"],cycle_elapsed_ns=c["elapsed_ns"],combined_supervisor_cpu_usec=sup,combined_service_cpu_usec=svc,inclusive_cgroup_cpu_usec=delta,outer_monitor_cpu_usec=c["monitor_cpu_usec"],individual_cpu_sum_usec=individual,additional_cycle_cpu_usec=c["total_cpu_usec"]-individual,remaining_before_fresh_cpu_usec=a["remaining_cpu_usec"],sample_count=len(samples))
def negatives(b,mode,expected_boot):
    fixtures=(
        ("cpu_over",lambda x:x["c"].update(total_cpu_usec=CPU+1)),
        ("wall_over",lambda x:x["c"].update(elapsed_ns=WALL+1)),
        ("supervisor_over",lambda x:x["terminal"].update(supervisor_cpu_usec=SUP+1)),
        ("service_over",lambda x:(x["meter"].update(service_cpu_usec=SERVICE+1),x["meter"].update(total_cpu_usec=x["meter"]["native_cpu_usec"]+SERVICE+1+x["meter"]["supervisor_cpu_usec"]),x["link"].update(two_metered_invocation_cpu_sum_usec=x["old"]["total_cpu_usec"]+x["meter"]["total_cpu_usec"]))),
        ("monitor_mismatch",lambda x:x["c"].update(monitor_cpu_usec=x["c"]["monitor_cpu_usec"]+1)),
        ("residue",lambda x:x["c"].update(remaining_child_groups={"unaccounted":{}})),
        ("wrong_boot",lambda x:x["c"].update(boot="foreign")),
        ("missing_nested_witness",lambda x:[s.update(descendant_groups={}) for s in x["c"]["samples"]]),
        ("sample_regression",lambda x:x["c"]["samples"][1].update(sample_ns=x["c"]["samples"][0]["sample_ns"])),
    )
    result=[]
    for name,mutate in fixtures:
        x=copy.deepcopy(b);mutate(x)
        try:verify_cycle(x,mode,expected_boot)
        except ValueError as e:result.append(dict(case=name,reason=str(e)))
        else:raise ValueError("r65i_negative_accepted:"+name)
    return result
def audit(repo,p,head,expected_boot):
    r=read(p/"r65-r6-result.json")
    need(r["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS" and r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["old_completion_receipts"]==0 and r["actual_nested_fault_refusals"]==3,"r6_result")
    need(r["normal_optimized_semantics_exact"] is r["per_invocation_policy_unchanged"] is r["canonical_source_unchanged"] is True and r["independent_runner_certified"] is r["universal_runner_feasibility"] is r["hard_zero_overshoot_guarantee"] is False and all(r[k]==v for k,v in FLAGS.items()),"scope")
    need((r["whole_cycle_cpu_limit_usec"],r["whole_cycle_wall_limit_ns"],r["whole_cycle_supervisor_limit_usec"],r["whole_cycle_service_limit_usec"])==(CPU,WALL,SUP,SERVICE),"r6_limits")
    need(h((p/"result.json").read_bytes())==r["R2_oracle_result_sha256"],"r2_oracle_bytes")
    pre=read(p/"r65-r6-archive-preflight.json")
    need(h((p/"r65-r6-archive-preflight.json").read_bytes())==r["archive_preflight_sha256"] and pre["actual_historical_preflight"] is pre["exact_projection"] is pre["all_prefix_read_sequences_equal"] is pre["altered_file_refused"] is True and pre["actual_prefix_reads_per_constructor"]==16 and pre["repetitions"]==4,"preflight")
    raw_a=load(repo/D/R64I,R64I_BLOB,"r65i_raw_wire").audit(p/"reexecution",head,expected_boot)
    need(raw_a["raw_request_rows_audited"]==20 and raw_a["actual_reads_recomputed"]==4 and raw_a["additional_negative_fixture_refusals"]==14,"raw_counts")
    fault_end=[]
    faults={}
    for k,why in (("cpu","CPU_BUDGET"),("wall","WALL_BUDGET"),("nonzero","WORKER_NONZERO")):
        x=read(p/("r65-cycle-"+k+".json"))
        need(x["boot"]==expected_boot and x["refusal"]==why and x["drained"] is True and x["exit_code"]!=0,"fault:"+k)
        if k=="cpu":need(x["total_cpu_usec"]>x["limits"]["cpu_usec"] and x["kill_issued"] is True,"fault_cpu")
        if k=="wall":need(x["elapsed_ns"]>x["limits"]["wall_ns"] and x["kill_issued"] is True,"fault_wall")
        if k=="nonzero":need(x["kill_issued"] is False,"fault_nonzero")
        fault_end.append(x["end_ns"]);faults[k]=dict(refusal=why,record_blob=blob((p/("r65-cycle-"+k+".json")).read_bytes()))
    modes={};history={}
    for mode in MODES:
        b=cycle_bundle(p,mode);s=verify_cycle(b,mode,expected_boot)
        need(max(fault_end)<=b["c"]["start_ns"],"faults_before_live")
        need(all(r["mode_stats"][mode][k]==v for k,v in s.items()),"recorded_meters")
        need(r["mode_stats"][mode]["raw_wire_audit"]==raw_a["mode_stats"][mode],"recorded_raw_wire")
        modes[mode]=dict(stats=s,additional_offline_resource_refusals=negatives(b,mode,expected_boot))
        for kind,sub,identity in (("old","crash",b["old"]["cgroup"]["root_identity"]),("fresh","fresh",b["fresh"]["root_identity"])):
            q=p/"reexecution/replay"/sub/("r65-r6-history-"+mode+".json");a=read(q);z=a["records"][0];ar=z["archive"]
            need(a["kind"]==kind and a["mode"]==mode and a["boot"]==expected_boot and a["pid"]==identity["pid"] and a["candidate_blob"]==SOURCE_BLOB and a["audit_passed"] is True and a["cache_shared_across_invocations"] is a["current_sqlite_reads_locks_meta_cached"] is a["current_worker_clock_resource_authority_cached"] is False,"historical_scope")
            need(ar["calls"]==ar["fresh_prefix_calls"]==ar["hits"]+ar["misses"]==663 and ar["hits"]==662 and ar["misses"]==1 and ar["actual_r22_inputs_calls"]==663 and all(ar[k] is True for k in ("original_suffix_recomputed","immutable_fields_isolated","full_bytes_key","fresh_prefix_every_reuse")),"history_counts")
            need(r["worker_history_reports"][kind+"-"+mode]==dict(sha256=h(q.read_bytes()),stats=z),"history_hash")
            history[kind+"-"+mode]=dict(calls=ar["calls"],hits=ar["hits"],fresh_prefix_calls=ar["fresh_prefix_calls"])
    return dict(boot=expected_boot,modes=modes,history=history,faults=faults,raw=raw_a,result_sha256=h((p/"r65-r6-result.json").read_bytes()))
def stage(repo,fixed,root,out,archive):
    fixed_check(repo,fixed,root)
    arc=load(root/D/R62_SOURCE,R62_BLOB,"r65i_archive")
    r=arc.archive(repo,archive,SANDBOX,PARENT,RECEIPT,ZIP,691)
    p=repo/SANDBOX
    need(h((p/"receipt.json").read_bytes())==RECEIPT_SHA and h((p/"r65-r6-result.json").read_bytes())==RESULT_SHA and r["tested_head"]==TESTED and r["run_id"]=="48931342304" and r["runner"]==RUNNER and r["observed_main_at_publication"]==MAIN and r["current_base_matches"] is True and r["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS","receipt")
    need(all(r[k]==v for k,v in read(p/"r65-r6-result.json").items()),"receipt_result")
    a=audit(repo,p,TESTED,BOOT)
    put(out/"r65-r6-independent-prior-audit.json",dict(archive_members=691,archive_sha256=ZIP,receipt_blob=RECEIPT,receipt_sha256=RECEIPT_SHA,exact_git_bytes=True,prior_runner=RUNNER,audit=a,**FLAGS))
def finish(repo,fixed,root,out):
    fixed_check(repo,fixed,root)
    p=read(out/"r65-r6-independent-prior-audit.json");a=p["audit"]
    need(p["archive_members"]==691 and p["exact_git_bytes"] is True and a["boot"]==BOOT and a["result_sha256"]==RESULT_SHA,"prior")
    b=audit(repo,out,os.environ["GITHUB_SHA"],boot())
    need(a["raw"]["projection"]==b["raw"]["projection"] and a["history"]==b["history"],"semantic_projection")
    fields=("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")
    for mode in MODES:
        need(all(a["raw"]["mode_stats"][mode][k]!=b["raw"]["mode_stats"][mode][k] for k in fields),"not_historical_reuse:"+mode)
    put(out/"r65-r6-independent-current-audit.json",b)
    r=read(out/"r65-r6-result.json")
    result=dict(r,status="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_INDEPENDENT_PASS",independent_runner_certified=True,distinct_runner_boot=True,independent_boot=boot(),prior_boot=BOOT,prior_runner=RUNNER,sandbox_members=691,sandbox_receipt_blob=RECEIPT,sandbox_receipt_sha256=RECEIPT_SHA,fixed_R6_source_blob=SOURCE_BLOB,fixed_R6_tested_head=TESTED,sandbox_projection_exact=True,raw_request_rows_independently_audited=40,actual_read_results_recomputed=8,additional_independent_wire_fixture_refusals=28,additional_offline_resource_fixture_refusals=36,independent_audit_sha256=h((out/"r65-r6-independent-current-audit.json").read_bytes()),parent_evidence=PARENT)
    put(out/"r65-r6-independent-result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
