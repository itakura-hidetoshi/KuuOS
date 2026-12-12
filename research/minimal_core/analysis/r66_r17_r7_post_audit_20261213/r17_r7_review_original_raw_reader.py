"""R64 R1 independent runner: unchanged live replay and direct raw wire oracle.
Audit the actual ten-row transcript without deleting or renumbering rows.
Additional negative fixtures are offline oracle tests, not live requests.
No resource changes, old completion inference, or production activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="97ca9d8dccc228d4f828bc69cfa37b221aec1556"
PARENT_TREE="fc2336498697c5a749f88257788b5b071b6dbd7b"
TESTED="b0853bd367fc6470fc3efcd86a62c12a23473302"
TESTED_TREE="b70a952e8b844d10a1f5a852953ec9fc1ba15008"
MAIN="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
TREE="eb12826b3ea259e30d17fd4135be8b514cb11166"
SOURCE="r64_live_stale_request_rejection.py"
SOURCE_BLOB="5b0f3a3d7725a45ea3b67743595f1f2ca6c5edcc"
SANDBOX=E+"central-core-native-r21-r64-r1-48907750571-1/"
RECEIPT="91b16263852e58a06be5f4b4971416b30b36d979"
RECEIPT_SHA="46f0e5e5b4af1b38a36ca1eda592e905a3c98758ea443a87019f2b7b1b878626"
ZIP="1354e66ea95a6db8ec0d34ae9b7ef1ed69ed22bc0d70fce9370f63b319e62cbe"
BOOT="680bd6ce-2b45-4f42-b93a-a1140e075c04"
RUNNER="GitHub Actions 1000448833"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R60_SOURCE="r60_scoped_native_read_execution.py"
R60_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
FALSE_FIELDS=("authority","execution_permission","production_activation")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(out,n,x):
    with (out/n).open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
    fd=os.open(out,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
def rev(p,r):return subprocess.check_output(["git","-C",str(p),"rev-parse",r]).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def fixed_check(fixed,root):
    need(rev(fixed,"HEAD")==TESTED and rev(fixed,"HEAD^{tree}")==TESTED_TREE and rev(fixed,"HEAD:"+D+SOURCE)==SOURCE_BLOB and blob((fixed/D/SOURCE).read_bytes())==SOURCE_BLOB,"fixed_R64")
    need(rev(root,"HEAD")==MAIN and rev(root,"HEAD^{tree}")==TREE and rev(root,"HEAD:"+D+R60_SOURCE)==R60_BLOB and blob((root/D/R60_SOURCE).read_bytes())==R60_BLOB,"canonical_service")
    load(fixed/D/SOURCE,SOURCE_BLOB,"r64_fixed_boundary").canonical_check(root)
def refuse(reason):return dict(ok=False,reason=reason,authority=False,execution_permission=False)
def request(reply):
    return dict(op="r60_execute",operation=OP,expected=reply["checkpoint_tip"],store_id=reply["store_id"],context=reply["context"],observation_sha256=pin(reply["r59_qualification"]))
def chain(b,kinds):
    rows=[json.loads(l) for l in b.splitlines()]
    need(b==b"".join(raw(x) for x in rows) and [x["kind"] for x in rows]==kinds,"journal_domain")
    prev="0"*64
    for i,x in enumerate(rows):
        need(set(x)=={"schema","seq","prev","kind","payload","sha256"} and x["schema"]=="r60-execution-journal-v1" and x["seq"]==i and x["prev"]==prev and x["sha256"]==pin({k:v for k,v in x.items() if k!="sha256"}),"journal_chain")
        prev=x["sha256"]
    return rows
def transcript(rows,requests,replies,auth):
    need(len(rows)==len(requests)==len(replies)==10,"wire_domain")
    for i,(row,req,ans) in enumerate(zip(rows,requests,replies,strict=True)):
        need(row==dict(seq=i,request=req,request_sha256=pin(req),peer_pid=auth["peer_pid"],peer_uid=auth["peer_uid"],reply=ans),"wire_binding:"+str(i))
    return True
def temporal(wire,q,done):
    need(q["scoped_research_operation_eligible"] is True and q["clock_last"]["boot_after_ns"]<=wire["first_ns"]<=wire["last_ns"]<=done["payload"]["initial"]["clock_first"]["boot_before_ns"],"wire_temporal_order")
def budget(total,supervisor,service,elapsed):
    need(0<total<=180000000 and 0<supervisor<=5000000 and 0<service<=10000000 and 0<elapsed<=240000000000,"per_invocation_budget")
def rejected(fn,label,out):
    try:fn()
    except ValueError as exc:out.append(dict(case=label,reason=str(exc)))
    else:raise ValueError("negative_fixture_accepted:"+label)
def audit(p,head,expected_boot):
    r=read(p/"result.json")
    need(r["status"]=="R64_R1_LIVE_STALE_REQUEST_REJECTION_SANDBOX_PASS" and r["canonical_main"]==MAIN and r["canonical_tree"]==TREE and r["independent_runner_certified"] is False and r["actual_stale_request_at_qualified_new_service_tested"] is True and r["actual_stale_requests_at_qualified_new_service_refused"]==r["actual_old_service_sigkills"]==r["actual_new_completed_operations"]==r["actual_new_worker_post_reobservations"]==2 and r["old_completion_receipts"]==0 and r["actual_fresh_protocol_refusals_including_probe"]==18,"result_scope")
    need(all(r[k] is False for k in (*FALSE_FIELDS,"old_store_or_qualification_restored","global_cycle_budget_certified","global_exactly_once_proved","power_loss_durability_certified")) and r["raw_wire_logs_retained"] is True and r["canonical_service_dispatch_unchanged"] is True and r["old_request_probe_not_old_retry"] is True and r["normal_optimized_semantics_exact"] is True,"no_promotion")
    rows={};sem={}
    for mode in MODES:
        t=p/"replay";cr=t/"crash";fr=t/"fresh";oldpath=cr/("r62-old-service-"+mode);service=fr/("r57-service-"+mode);worker=fr/("r53-"+mode)
        cut=read(oldpath/"r62-cut.json");d=read(cr/("r62-"+mode+".json"));seal=read(t/("r63-sealed-old-"+mode+".json"));link=read(t/("r63-continuity-"+mode+".json"))
        wire=read(worker/"r64-stale-wire.json");inp=read(fr/("r64-probe-input-"+mode+".json"))
        early=read(worker/"checkpoint-00.json")["verify"];latest=read(worker/"checkpoint-08.json")["verify"];terminal=read(worker/"checkpoint-09.json")["verify"];q=latest["r59_qualification"];auth=q["subject"];oldreq=cut["request"];fresh=request(latest);use=read(worker/"r60-execution-use.json")
        need(latest["records"]==9 and q["scoped_research_operation_eligible"] is True and early["r59_qualification"]["scoped_research_operation_eligible"] is False and terminal["r59_qualification"]["scoped_research_operation_eligible"] is False and use["request"]==fresh and oldreq!=fresh and oldreq["store_id"]!=fresh["store_id"],"fresh_qualified_request")
        oa=cut["gates"][1]["subject"];og=cut["gates"][1]
        need(auth["head"]==oa["head"]==seal["head"]==head and auth["scope"]["boot_id"]==oa["scope"]["boot_id"]==cut["boot_id"]==d["boot"]==seal["boot"]==link["boot"]==expected_boot and auth["peer_pid"]!=oa["peer_pid"] and auth["scope"]["cgroup"]!=oa["scope"]["cgroup"] and auth["service_pid"]!=oa["service_pid"] and auth["contract_receipt_sha256"]!=oa["contract_receipt_sha256"],"fresh_execution_context")
        need(all(q[k]!=og[k] for k in ("reservation_id","reservation_tip","qualification_tip","contract_digest")),"fresh_qualification_context")
        need(d["actual_service_sigkill"] is True and d["completion_unconfirmed"] is True and d["cgroup"]["drained"] is True and cut["completion_written"] is cut["worker_reply_sent"] is False,"old_crash")
        t0=read(cr/("r2-old-terminal-"+mode+".json"));t1=read(cr/("r2-new-terminal-"+mode+".json"))
        need(t0["exit"]==-9 and t1["exit"]==0 and t0["forced_cleanup"] is t1["forced_cleanup"] is False and t0["service_pid"]==d["old_service_pid"] and t1["service_pid"]==d["new_service_pid"],"actual_terminal")
        need(pin(seal)==link["seal_sha256"] and seal["supervisor_pid"]==link["supervisor_pid"]==cut["supervisor_pid"]==d["supervisor_pid"] and seal["supervisor_start_ticks"]==link["supervisor_start_ticks"] and link["old_invocation_completed"] is link["old_retry_performed"] is link["old_store_or_qualification_restored"] is False and link["old_request_passed_only_as_rejection_probe"] is link["old_export_unchanged"] is True,"supervisor_continuity")
        for name,meta in seal["old_files"].items():
            f=cr/name;need(f.is_file() and not f.is_symlink() and h(f.read_bytes())==meta["sha256"] and f.stat().st_size==meta["bytes"],"sealed_old_bytes:"+name)
        olddata=(oldpath/"r60-execution.jsonl").read_bytes();newdata=(service/"r60-execution.jsonl").read_bytes()
        oi=chain(olddata,["INTENT_CONSUMED"])[0];ni,nc=chain(newdata,["INTENT_CONSUMED","COMPLETED"]);x=nc["payload"]
        need(oi==cut["intent"] and oi["payload"]["request_sha256"]==pin(oldreq) and ni["payload"]["request_sha256"]==x["request_sha256"]==pin(fresh) and ni["sha256"]==x["intent_sha256"] and ni["sha256"]!=oi["sha256"] and use["reply"]==dict(ok=True,status="COMPLETED_FIXED_LOCAL_READ",intent=ni,execution=nc,authority=False,execution_permission=False),"intent_completion_binding")
        oldcp=(oldpath/"checkpoint.jsonl").read_bytes();full=(service/"checkpoint.jsonl").read_bytes().splitlines(keepends=True);prefix=b"".join(full[:9])
        need(len(oldcp.splitlines())==9 and len(full)==10 and cut["actual_read_result"]==dict(bytes=len(oldcp),sha256=h(oldcp)) and x["result"]==dict(bytes=len(prefix),sha256=h(prefix)) and h(oldcp)!=h(prefix) and x["subject"]==auth and x["actual_read_operation_executed"] is x["scoped_research_operation_completed"] is x["checkpoint_unchanged"] is True and x["raw_bytes_returned"] is False and use["worker_post"]["scoped_research_operation_eligible"] is True,"read_and_post")
        need(inp==dict(request=oldreq,request_sha256=pin(oldreq),seal_sha256=pin(seal)) and wire["probe_input_sha256"]==pin(inp) and seal["old_request_sha256"]==pin(oldreq) and wire["old_request"]==oldreq and wire["fresh_request"]==fresh and wire["old_request_sha256"]==pin(oldreq) and wire["fresh_request_sha256"]==pin(fresh) and wire["eligible_reply_sha256"]==pin(latest) and wire["qualification_sha256"]==pin(q) and wire["peer_pid"]==auth["peer_pid"] and wire["peer_uid"]==auth["peer_uid"] and wire["service_pid"]==auth["service_pid"] and wire["reply"]==refuse("HOLD:r60_request_binding"),"wire_exact_subject")
        temporal(wire,q,nc)
        reqs=[request(early),dict(fresh,operation="ARBITRARY_READ"),dict(fresh,path="/not-an-authorized-object"),dict(fresh,expected="0"*64),dict(fresh,observation_sha256="0"*64),oldreq,fresh,fresh,request(terminal),fresh]
        replies=[refuse("HOLD:r60_not_eligible"),refuse("HOLD:r60_operation"),refuse("HOLD:r60_request_domain"),refuse("HOLD:r60_request_binding"),refuse("HOLD:r60_request_binding"),refuse("HOLD:r60_request_binding"),use["reply"],refuse("HOLD:r60_consumed_intent"),refuse("HOLD:r60_not_eligible"),refuse("HOLD:r60_request_binding")]
        data=(service/"r60-requests.jsonl").read_bytes();log=[json.loads(l) for l in data.splitlines()]
        need(data==b"".join(raw(a) for a in log),"wire_encoding")
        transcript(log,reqs,replies,auth)
        need(sum(a["request"]==oldreq for a in log)==1 and sum(a["reply"]["ok"] is True for a in log)==1,"one_probe_one_execution")
        attempts=read(worker/"r60-refusal-00.json")+use["attempts"]+read(worker/"r60-refusal-09.json")
        need(len(attempts)==9 and all(a["request"]==reqs[i] and a["reply"]==replies[i] for a,i in zip(attempts,[0,1,2,3,4,6,7,8,9],strict=True)),"worker_attempts")
        meter=read(service/"meter.json");cg=read(fr/("cgroup-"+mode+".json"))
        need(cg["root_identity"]["ppid"]==seal["supervisor_pid"] and cg["drained"] is True and cg["exit_code"]==0 and meter["service_exit"]==0 and meter["service_pid"]==auth["service_pid"]==link["fresh_service_pid"] and auth["service_pid"] not in (d["old_service_pid"],d["new_service_pid"]),"new_service_lifecycle")
        budget(d["total_cpu_usec"],d["supervisor_cpu_usec"],d["old_service_cpu_usec"]+d["new_service_cpu_usec"],d["elapsed_ns"]);budget(meter["total_cpu_usec"],meter["supervisor_cpu_usec"],meter["service_cpu_usec"],meter["elapsed_ns"])
        need(meter["total_cpu_usec"]==sum(meter[k] for k in ("native_cpu_usec","service_cpu_usec","supervisor_cpu_usec")) and d["total_cpu_usec"]==d["cgroup"]["cpu_delta"]["usage_usec"]+d["old_service_cpu_usec"]+d["new_service_cpu_usec"]+d["supervisor_cpu_usec"]+d["client"]["client_cpu_usec"] and link["two_metered_invocation_cpu_sum_usec"]==d["total_cpu_usec"]+meter["total_cpu_usec"],"resource_accounting")
        st=r["mode_stats"][mode];wa=r["wire_audit"][mode]
        projection=b"".join(raw(dict(a,seq=i)) for i,a in enumerate(log[:5]+log[6:]))
        need(wa["raw_request_log_sha256"]==h(data) and wa["baseline_projection_sha256"]==h(projection) and wa["old_request_sha256"]==pin(oldreq) and wa["fresh_request_sha256"]==pin(fresh) and wa["fresh_completion_sha256"]==nc["sha256"] and wa["old_intent_sha256"]==oi["sha256"] and st["new_result"]==x["result"] and st["old_cpu_usec"]==d["total_cpu_usec"] and st["fresh_cpu_usec"]==meter["total_cpu_usec"],"recorded_audit")
        faults=[]
        bad=copy.deepcopy(log);bad[5]["request"]=fresh;bad[5]["request_sha256"]=pin(fresh)
        rejected(lambda:transcript(bad,reqs,replies,auth),"old_request_substitution",faults)
        bad=copy.deepcopy(log);bad[5]["reply"]=use["reply"]
        rejected(lambda:transcript(bad,reqs,replies,auth),"forged_old_success",faults)
        bad=copy.deepcopy(log);bad[5],bad[6]=bad[6],bad[5]
        bad[5]["seq"]=5;bad[6]["seq"]=6
        rejected(lambda:transcript(bad,reqs,replies,auth),"probe_after_new_execution",faults)
        bad=copy.deepcopy(log);bad[5]["peer_pid"]=oa["peer_pid"]
        rejected(lambda:transcript(bad,reqs,replies,auth),"foreign_peer",faults)
        rejected(lambda:chain(olddata+raw(nc),["INTENT_CONSUMED"]),"old_completion_promotion",faults)
        rejected(lambda:temporal(dict(wire,last_ns=nc["payload"]["initial"]["clock_first"]["boot_before_ns"]+1),q,nc),"late_probe",faults)
        rejected(lambda:budget(meter["total_cpu_usec"],5000001,meter["service_cpu_usec"],meter["elapsed_ns"]),"supervisor_limit",faults)
        need(len(faults)==7,"fixture_count")
        sem[mode]=dict(actual_old_crash=True,actual_stale_request_refused=True,qualified_fresh_peer=True,refusal_before_fresh_intent=True,old_completion_unconfirmed=True,fresh_completion=True,post_reobserved=True,raw_rows=10,actual_refusals=9,old_retry=False,**FLAGS)
        rows[mode]=dict(old_request_sha256=pin(oldreq),fresh_request_sha256=pin(fresh),old_intent_sha256=oi["sha256"],new_intent_sha256=ni["sha256"],new_completion_sha256=nc["sha256"],old_read_sha256=h(oldcp),new_read_sha256=h(prefix),raw_wire_sha256=h(data),probe_elapsed_ns=wire["last_ns"]-wire["first_ns"],old_cpu_usec=d["total_cpu_usec"],fresh_cpu_usec=meter["total_cpu_usec"],old_supervisor_cpu_usec=d["supervisor_cpu_usec"],fresh_supervisor_cpu_usec=meter["supervisor_cpu_usec"],additional_fixture_refusals=faults)
    need(sem["normal"]==sem["optimized"],"normal_optimized_semantics")
    return dict(boot=expected_boot,mode_stats=rows,projection=sem["normal"],raw_request_rows_audited=20,actual_reads_recomputed=4,additional_negative_fixture_refusals=14,**FLAGS)
def stage(repo,fixed,root,out,archive):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==TESTED and rev(repo,"HEAD:"+D+SOURCE)==SOURCE_BLOB,"independent_parent")
    fixed_check(fixed,root)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"independent_runner")
    arc=load(root/D/R62_SOURCE,R62_BLOB,"archive_oracle")
    r=arc.archive(repo,archive,SANDBOX,PARENT,RECEIPT,ZIP,649)
    need(h((repo/SANDBOX/"receipt.json").read_bytes())==RECEIPT_SHA and r["tested_head"]==TESTED and r["run_id"]=="48907750571" and r["runner"]==RUNNER and r["status"]=="R64_R1_LIVE_STALE_REQUEST_REJECTION_SANDBOX_PASS" and r["current_base_matches"] is True and r["wire_audit"]==read(repo/SANDBOX/"result.json")["wire_audit"],"sandbox_receipt")
    a=audit(repo/SANDBOX,TESTED,BOOT)
    put(out,"r64-sandbox-audit.json",dict(archive_members=649,archive_sha256=ZIP,receipt_blob=RECEIPT,receipt_sha256=RECEIPT_SHA,exact_git_bytes=True,prior_runner=RUNNER,**a))
def finish(repo,fixed,root,out):
    fixed_check(fixed,root)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"independent_runner")
    historical=read(out/"r64-sandbox-audit.json")
    current=audit(out/"reexecution",os.environ["GITHUB_SHA"],boot())
    need(historical["archive_members"]==649 and historical["exact_git_bytes"] is True and historical["boot"]==BOOT and historical["projection"]==current["projection"],"independent_projection")
    for mode in MODES:
        a=historical["mode_stats"][mode];b=current["mode_stats"][mode]
        need(all(a[k]!=b[k] for k in ("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")),"not_historical_reuse:"+mode)
    put(out,"r64-independent-raw-wire-audit.json",current)
    r=read(out/"reexecution/result.json")
    result=dict(r,status="R64_R1_LIVE_STALE_REQUEST_REJECTION_INDEPENDENT_PASS",independent_runner_certified=True,distinct_runner_boot=True,independent_boot=boot(),prior_boot=BOOT,prior_runner=RUNNER,sandbox_members=649,sandbox_receipt_blob=RECEIPT,sandbox_projection_exact=True,raw_request_rows_independently_audited=40,actual_read_results_recomputed=8,additional_independent_fixture_refusals=28,parent_evidence=PARENT)
    put(out,"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
