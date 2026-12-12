"""R63 R2 independent runner, fixed historical canonical main and separate
current-main compatibility observation. No resource or execution change.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="cb974dc1f81d107398c4c08102198cfbfcff69e9"
PARENT_TREE="6d3d7d443fd412b32a54d505ee81516b5f4481ce"
TESTED="3f9b5f656eb838cc17f09e5a498a2c393de010d3"
TESTED_TREE="cb1e3487d1d65b14135ec3164c3edbb9ac0fac3e"
SOURCE="r63_fresh_native_invocation_after_crash_r2.py"
SOURCE_BLOB="306cc0cd28934610cff9faed01e11d23fb5c0a49"
SANDBOX=E+"central-core-native-r21-r63-r2-48892674699-1/"
RECEIPT="8316e295a84a6a5f454cc67d8000940e1978af36"
RECEIPT_SHA="0c739077391dc435c61ed99c028e1ed5cf0ca1aaed4a972caf147fdeb4e85d68"
ZIP="b688a46cae0a23f8089205c4c20c8e057f6dcf4f55b454a89556a1941b65afee"
BOOT="b7b87ce6-d262-4236-81b8-300ecf666dae"
RUNNER="GitHub Actions 1000448608"
FIXED_MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
OBSERVED_MAIN="1ed442fbe647f3b99f1e81e2ded643d5a92f710e"
OBSERVED_TREE="620c7e78b0e7650a23121411b39b963593bc7934"
ADDED="formal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
I60_SOURCE="r60_scoped_native_read_execution_independent.py"
I60_BLOB="d194fa8e3787772ab8d32247444b334c9d552d30"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
    fd=os.open(p.parent,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def fixed(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"fixed_source:"+name)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def replay(f63):
    need(rev(f63,"HEAD")==TESTED and rev(f63,"HEAD^{tree}")==TESTED_TREE and rev(f63,"HEAD:"+D+SOURCE)==SOURCE_BLOB,"R63_fixed_checkout")
    return fixed(f63/D/SOURCE,SOURCE_BLOB,"r63_r2_exact_replay")
def main_compatibility(repo):
    need(rev(repo,OBSERVED_MAIN+"^{tree}")==OBSERVED_TREE and git(repo,"merge-base",FIXED_MAIN,OBSERVED_MAIN).decode().strip()==FIXED_MAIN,"observed_main_ancestry")
    need(git(repo,"diff","--no-renames","--name-status",FIXED_MAIN,OBSERVED_MAIN).decode().splitlines()==["A\t"+ADDED],"observed_main_exact_addition")
    return dict(fixed_execution_main=FIXED_MAIN,observed_main=OBSERVED_MAIN,observed_tree=OBSERVED_TREE,only_added_path=ADDED,native_paths_unchanged=True,certified_execution_on_observed_main=False)
def chain(b,kinds):
    a=[json.loads(l) for l in b.splitlines()]
    need(b==b"".join(raw(x) for x in a) and [x["kind"] for x in a]==kinds,"execution_domain")
    prev="0"*64
    for n,x in enumerate(a):
        need(set(x)=={"schema","seq","prev","kind","payload","sha256"} and x["schema"]=="r60-execution-journal-v1" and x["seq"]==n and x["prev"]==prev and x["sha256"]==pin({k:v for k,v in x.items() if k!="sha256"}),"execution_chain")
        prev=x["sha256"]
    return a
def budget(cpu,supervisor,service,elapsed):
    return 0<cpu<=180000000 and 0<supervisor<=5000000 and 0<service<=10000000 and 0<elapsed<=240000000000
def audit(p,root,head,expected_boot):
    result=read(p/"result.json");oracle=fixed(root/D/I60_SOURCE,I60_BLOB,"independent_protocol_oracle")
    need(result["status"]=="R63_R2_FRESH_NATIVE_INVOCATION_AFTER_CRASH_SANDBOX_PASS" and result["independent_runner_certified"] is False and result["old_completion_receipts"]==0 and result["actual_old_service_sigkills"]==result["actual_new_qualified_native_invocations"]==result["actual_new_completed_operations"]==result["actual_new_worker_post_reobservations"]==2,"replay_scope")
    need(all(result[k] is False for k in ("authority","execution_permission","production_activation","old_retry_performed","global_cycle_budget_certified","global_exactly_once_proved","power_loss_durability_certified","actual_stale_request_at_qualified_new_service_tested")),"no_promotion")
    modes={}
    for mode in MODES:
        c=p/"crash";n=p/"fresh";sd=c/("r62-old-service-"+mode);nd=n/("r57-service-"+mode)
        d=read(c/("r62-"+mode+".json"));cut=read(sd/"r62-cut.json");oldcp=(sd/"checkpoint.jsonl").read_bytes()
        old=chain((sd/"r60-execution.jsonl").read_bytes(),["INTENT_CONSUMED"])[0]
        need(old==cut["intent"] and cut["actual_read_result"]==dict(bytes=len(oldcp),sha256=h(oldcp)) and len(oldcp.splitlines())==9 and cut["completion_written"] is cut["worker_reply_sent"] is False and d["completion_unconfirmed"] is True,"old_consumed_without_completion")
        t0=read(c/("r2-old-terminal-"+mode+".json"));t1=read(c/("r2-new-terminal-"+mode+".json"))
        need(d["actual_service_sigkill"] is True and t0["exit"]==-9 and t1["exit"]==0 and t0["forced_cleanup"] is t1["forced_cleanup"] is False and d["cgroup"]["drained"] is True and d["old_requests_refused"] is True and len(d["client"]["replies"])==3 and all(x["ok"] is False for x in d["client"]["replies"]),"crash_and_empty_service")
        seal=read(p/("r63-sealed-old-"+mode+".json"));link=read(p/("r63-continuity-"+mode+".json"))
        need(seal["head"]==head and seal["boot"]==link["boot"]==cut["boot_id"]==d["boot"]==expected_boot and pin(seal)==link["seal_sha256"] and seal["supervisor_pid"]==link["supervisor_pid"]==cut["supervisor_pid"]==d["supervisor_pid"] and seal["supervisor_start_ticks"]==link["supervisor_start_ticks"] and seal["sealed_ns"]<=link["after_ns"],"supervisor_seal")
        for name,meta in seal["old_files"].items():
            q=c/name
            need(q.is_file() and not q.is_symlink() and h(q.read_bytes())==meta["sha256"] and q.stat().st_size==meta["bytes"],"sealed_member:"+name)
        use=read(n/("r53-"+mode)/"r60-execution-use.json");reply=read(n/("r53-"+mode)/"checkpoint-08.json")["verify"]
        ni,nc=chain((nd/"r60-execution.jsonl").read_bytes(),["INTENT_CONSUMED","COMPLETED"]);x=nc["payload"];a=x["subject"];g=x["pre"]
        need(ni==use["reply"]["intent"] and nc==use["reply"]["execution"] and x["intent_sha256"]==ni["sha256"] and x["request_sha256"]==pin(use["request"]) and x["actual_read_operation_executed"] is x["scoped_research_operation_completed"] is True and x["raw_bytes_returned"] is False and use["worker_post"]["scoped_research_operation_eligible"] is True,"new_execution_chain")
        full=(nd/"checkpoint.jsonl").read_bytes();prefix=b"".join(full.splitlines(keepends=True)[:9])
        need(x["result"]==dict(bytes=len(prefix),sha256=h(prefix)) and h(prefix)!=h(oldcp),"new_read_prefix")
        oldreq=cut["request"];newreq=use["request"];og=cut["gates"][1];oa=og["subject"]
        need(pin(oldreq)==seal["old_request_sha256"] and pin(newreq)==link["fresh_request_sha256"] and old["sha256"]==seal["old_intent_sha256"] and old["sha256"]!=ni["sha256"] and oldreq["store_id"]==seal["old_store_id"] and newreq["store_id"]==link["fresh_store_id"] and oldreq["store_id"]!=newreq["store_id"] and oldreq["expected"]!=newreq["expected"] and oa["scope"]["cgroup"]!=a["scope"]["cgroup"] and oa["scope"]["boot_id"]==a["scope"]["boot_id"]==expected_boot and oa["peer_pid"]!=a["peer_pid"] and a["head"]==oa["head"]==head,"fresh_subject")
        need(all(g[k]!=og[k] for k in ("reservation_id","reservation_tip","qualification_tip","contract_digest")) and a["contract_receipt_sha256"]!=oa["contract_receipt_sha256"],"fresh_qualification")
        need(oracle.protocol_reason(oldreq,reply,False)=="HOLD:r60_request_binding" and oracle.protocol_reason(newreq,reply,False) is None,"old_foreign_offline")
        meter=read(nd/"meter.json");cg=read(n/("cgroup-"+mode+".json"));anchor=read(n/("supervisor-anchor-"+mode+".json"))["anchor"]
        need(cg["root_identity"]["ppid"]==seal["supervisor_pid"] and cg["drained"] is True and cg["exit_code"]==0 and meter["service_exit"]==0 and a["service_pid"]==meter["service_pid"]==link["fresh_service_pid"] and a["service_pid"] not in (seal["old_service_pid"],seal["retired_empty_service_pid"]) and anchor["start"]["boot_before_ns"]>=seal["sealed_ns"] and anchor["start"]["boot_after_ns"]<=g["clock_first"]["boot_before_ns"]<=link["after_ns"],"fresh_temporal_scope")
        need(budget(d["total_cpu_usec"],d["supervisor_cpu_usec"],d["old_service_cpu_usec"]+d["new_service_cpu_usec"],d["elapsed_ns"]) and budget(meter["total_cpu_usec"],meter["supervisor_cpu_usec"],meter["service_cpu_usec"],meter["elapsed_ns"]),"unchanged_per_invocation_budget")
        st=result["mode_stats"][mode]
        need(st["new_result"]==x["result"] and st["old_intent_sha256"]==old["sha256"] and st["new_intent_sha256"]==ni["sha256"] and st["new_receipt_sha256"]==nc["sha256"] and st["old_cpu_usec"]==d["total_cpu_usec"] and st["fresh_cpu_usec"]==meter["total_cpu_usec"] and st["old_supervisor_cpu_usec"]==d["supervisor_cpu_usec"] and st["fresh_supervisor_cpu_usec"]==meter["supervisor_cpu_usec"] and st["two_metered_invocation_cpu_sum_usec"]==link["two_metered_invocation_cpu_sum_usec"]==d["total_cpu_usec"]+meter["total_cpu_usec"],"summary_matches_bytes")
        need(link["old_invocation_completed"] is False and link["old_retry_performed"] is False and link["old_export_unchanged"] is True and link["old_data_not_passed_to_fresh_invocation"] is True,"no_old_promotion")
        bad=dict(nc);bad["sha256"]="0"*64
        try:chain(raw(ni)+raw(bad),["INTENT_CONSUMED","COMPLETED"])
        except ValueError:pass
        else:raise ValueError("tampered_completion_accepted")
        try:chain(raw(old),["INTENT_CONSUMED","COMPLETED"])
        except ValueError:pass
        else:raise ValueError("old_completion_promoted")
        need(not budget(d["total_cpu_usec"],5000001,d["old_service_cpu_usec"]+d["new_service_cpu_usec"],d["elapsed_ns"]),"over_budget_accepted")
        modes[mode]=dict(old_read_sha256=h(oldcp),new_read_sha256=h(prefix),old_intent=old["sha256"],new_completion=nc["sha256"],old_cpu_usec=d["total_cpu_usec"],new_cpu_usec=meter["total_cpu_usec"],old_supervisor_cpu_usec=d["supervisor_cpu_usec"],new_supervisor_cpu_usec=meter["supervisor_cpu_usec"],old_completion_unconfirmed=True,new_completed=True,offline_old_request_refused=True,negative_fixtures=3)
    return dict(boot=expected_boot,modes=modes,actual_old_and_new_read_recomputed=4,additional_negative_fixtures=6,**FLAGS)
def stage(repo,f63,f62,root,historical,out,a61,a6,a1,a2,ai,a63,asandbox):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==TESTED and rev(repo,TESTED+"^{tree}")==TESTED_TREE and rev(repo,"HEAD:"+D+SOURCE)==SOURCE_BLOB,"independent_parent")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"independent_runner_boot")
    compat=main_compatibility(repo);put(out/"r63-main-compatibility.json",compat)
    r2=replay(f63);old=fixed(f62/D/R62_SOURCE,R62_BLOB,"archive_oracle")
    r=old.archive(repo,asandbox,SANDBOX,PARENT,RECEIPT,ZIP,634)
    need(h((repo/SANDBOX/"receipt.json").read_bytes())==RECEIPT_SHA and r["tested_head"]==TESTED and r["run_id"]=="48892674699" and r["runner"]==RUNNER and r["projection"]==read(repo/SANDBOX/"result.json")["projection"],"sandbox_receipt")
    a=audit(repo/SANDBOX,root,TESTED,BOOT)
    put(out/"r63-r2-sandbox-audit.json",dict(archive_members=634,archive_sha256=ZIP,receipt_blob=RECEIPT,exact_git_bytes=True,prior_runner=RUNNER,**a))
    r2.stage(f63,f62,root,historical,out/"replay",a61,a6,a1,a2,ai,a63)
def run(f63,f62,root,out,mode,uid,gid,home,head):
    fixed(f63/D/SOURCE,SOURCE_BLOB,"r63_r2_exact_replay").run(f62,root,out/"replay",mode,uid,gid,home,head)
def finish(repo,f63,f62,root,out):
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"independent_runner_boot")
    r2=replay(f63);r2.finish(f63,f62,root,out/"replay")
    old=read(out/"r63-r2-sandbox-audit.json");new=audit(out/"replay",root,os.environ["GITHUB_SHA"],boot())
    prior=read(repo/SANDBOX/"result.json");current=read(out/"replay/result.json")
    need(old["archive_members"]==634 and old["exact_git_bytes"] is True and old["boot"]==BOOT and prior["projection"]==current["projection"] and current["normal_optimized_semantics_exact"] is True and read(out/"r63-main-compatibility.json")==main_compatibility(repo),"sandbox_projection")
    for mode in MODES:
        need(all(old["modes"][mode][k]!=new["modes"][mode][k] for k in ("old_read_sha256","new_read_sha256","old_intent","new_completion")),"no_historical_replay_as_live")
    put(out/"r63-independent-oracle.json",new)
    result=dict(current,status="R63_R2_FRESH_NATIVE_INVOCATION_AFTER_CRASH_INDEPENDENT_PASS",independent_runner_certified=True,distinct_runner_boot=True,sandbox_projection_exact=True,sandbox_members=634,sandbox_receipt_blob=RECEIPT,actual_read_results_recomputed=8,additional_independent_negative_fixtures=12,prior_runner=RUNNER,prior_boot=BOOT,independent_boot=boot(),parent_evidence=PARENT,main_compatibility=main_compatibility(repo))
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="run":run(*(Path(x).resolve() for x in sys.argv[2:6]),sys.argv[6],int(sys.argv[7]),int(sys.argv[8]),*sys.argv[9:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
