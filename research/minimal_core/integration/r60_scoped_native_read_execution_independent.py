"""R60 independent audit of scoped Native read execution.
The fixed operation is the protected checkpoint digest; no general permission,
production activation, or crash-spanning exactly-once guarantee follows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r60-r1-48798188393-1/"
PIN="4b631562c2c64d035540675fb0f425f2853cbfec"
TESTED="7e928d359d8b436d321ecc1b479de979cd17541e"
ZIP="f2c9aceef829cdeb9b132cdad4886f3f1e55d9518809caea9fbca9a5a4745843"
BOOT="b8889250-eae5-4f06-bb4d-6b105369472a"
RUNNER="GitHub Actions 1000448351"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
POLICY_SHA="acc9e035553a5b4e9774820a383ed51425f5178a11b8ab343fd7131f5812590d"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
MODES=("normal","optimized")
ZERO="0"*64
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def chain(data):
    es=[json.loads(l) for l in data.splitlines()]
    need(len(es)==2 and data==b"".join(raw(e) for e in es),"HOLD:r60i_chain_domain")
    for i,e in enumerate(es):
        need(set(e)=={"schema","seq","prev","kind","payload","sha256"} and e["schema"]=="r60-execution-journal-v1" and type(e["seq"]) is int and e["seq"]==i and e["prev"]==(ZERO if i==0 else es[i-1]["sha256"]) and e["sha256"]==pin({k:v for k,v in e.items() if k!="sha256"}),"HOLD:r60i_chain")
    need([e["kind"] for e in es]==["INTENT_CONSUMED","COMPLETED"],"HOLD:r60i_completion")
    return es
def request(reply):
    return dict(op="r60_execute",operation=OP,expected=reply["checkpoint_tip"],store_id=reply["store_id"],
        context=reply["context"],observation_sha256=pin(reply["r59_qualification"]))
def validate_result(x,prefix,req,auth,pol):
    need(x["operation"]==OP and x["request_sha256"]==pin(req) and x["checkpoint_tip"]==req["expected"] and x["subject"]==auth,"HOLD:r60i_execution_binding")
    need(all(x[k] is True for k in ("actual_read_operation_executed","scoped_research_operation_completed","checkpoint_unchanged")) and all(x[k] is False for k in ("authority","execution_permission","production_activation","raw_bytes_returned")),"HOLD:r60i_nonpromotion")
    obj=x["object"]
    need(set(obj)=={"device","inode","bytes","uid","mode","mtime_ns"} and all(type(v) is int for v in obj.values()) and obj["device"]>=0 and obj["inode"]>0 and obj["uid"]==0 and obj["mode"]==0o600 and obj["mtime_ns"]>0 and obj["bytes"]==len(prefix),"HOLD:r60i_object")
    need(x["result"]==dict(bytes=len(prefix),sha256=h(prefix)),"HOLD:r60i_result_bytes")
    need(type(x["operation_cpu_usec"]) is int and 0<=x["operation_cpu_usec"]<=pol["cpu_demand_usec"] and type(x["operation_elapsed_ns"]) is int and 0<=x["operation_elapsed_ns"]<=pol["elapsed_demand_ns"],"HOLD:r60i_operation_budget")
def validate_gates(i59,ds,pol,anchor,head,mode,v,reply,x,worker_post,meter,row,previous):
    gates=[x["initial"],x["pre"],x["post"],worker_post]
    for y in gates:
        need(y["subject"]==reply["r59_qualification"]["subject"],"HOLD:r60i_gate_subject")
        a=i59.inspect(ds,pol,anchor,head,mode,v,reply,y,meter["service_pid"],8)
        need(a["eligible"] is True and y["service_cpu_usec"]<=meter["service_cpu_usec"],"HOLD:r60i_gate")
        need(previous["clock_last"]["boot_after_ns"]<=y["clock_first"]["boot_before_ns"] and all(previous["resource_sample"]["cpu"][k]<=y["resource_sample"]["cpu"][k] for k in previous["resource_sample"]["cpu"]) and previous["service_cpu_usec"]<=y["service_cpu_usec"],"HOLD:r60i_gate_order")
        previous=y
    first=x["read_first"];last=x["read_last"]
    need(row["first"]["boot_after_ns"]<=gates[0]["clock_first"]["boot_before_ns"] and gates[1]["clock_last"]["boot_after_ns"]<=first["boot_before_ns"]<=first["boot_after_ns"]<=last["boot_before_ns"]<=last["boot_after_ns"]<=gates[2]["clock_first"]["boot_before_ns"] and gates[3]["clock_last"]["boot_after_ns"]<=row["last"]["boot_before_ns"],"HOLD:r60i_read_interval")
    i59.compare(gates[1]["clock_last"],first);i59.compare(first,last);i59.compare(last,gates[2]["clock_first"])
    c=reply["r58_contract_receipt"]["contract"]
    need(i59.window(c,first)==i59.window(c,last)=="IN_WINDOW","HOLD:r60i_read_clock")
    need(x["operation_elapsed_ns"]==last["boot_after_ns"]-first["boot_before_ns"],"HOLD:r60i_elapsed")
def protocol_reason(req,latest,used):
    # Historical reconstruction of the fixed protocol; never an operation dispatcher.
    if set(req)!={"op","operation","expected","store_id","context","observation_sha256"}:return "HOLD:r60_request_domain"
    if req["op"]!="r60_execute" or req["operation"]!=OP:return "HOLD:r60_operation"
    if req!=request(latest):return "HOLD:r60_request_binding"
    if not latest["r59_qualification"]["scoped_research_operation_eligible"] or latest["records"]!=9:return "HOLD:r60_not_eligible"
    if used:return "HOLD:r60_consumed_intent"
    return None
def audit_mode(repo,root,d,head,mode,old,i59,ds,pol):
    wd=d/("r53-"+mode);sd=d/("r57-service-"+mode);bd=read(sd/"binding.json");anchor=read(d/("supervisor-anchor-"+mode+".json"))["anchor"]
    row=read(wd/"checkpoint-08.json");reply=row["verify"];obs=reply["r59_qualification"];auth=obs["subject"]
    early=read(wd/"checkpoint-00.json")["verify"];terminal=read(wd/"checkpoint-09.json")["verify"]
    use=read(wd/"r60-execution-use.json");req=request(reply)
    need(use["request"]==req and bd["head"]==head and bd["scope"]==auth["scope"] and auth["mode"]==mode and auth["policy_blob"]==POLICY_BLOB and auth["policy_sha256"]==POLICY_SHA,"r60i_scope")
    data=(sd/"r60-execution.jsonl").read_bytes();intent,done=chain(data);x=done["payload"]
    need(use["reply"]==dict(ok=True,status="COMPLETED_FIXED_LOCAL_READ",intent=intent,execution=done,authority=False,execution_permission=False),"r60i_receipt")
    need(intent["payload"]==dict(request_sha256=pin(req),subject=auth,initial_qualification_sha256=pin(x["initial"]),checkpoint_tip=req["expected"],store_id=req["store_id"],object=x["object"],operation=OP,authority_scope=pol["authority_scope"]) and x["intent_sha256"]==intent["sha256"],"r60i_intent")
    full=(sd/"checkpoint.jsonl").read_bytes().splitlines(keepends=True)
    need(len(full)==10 and json.loads(full[8])["sha256"]==req["expected"],"r60i_checkpoint_prefix")
    prefix=b"".join(full[:9]);validate_result(x,prefix,req,auth,pol)
    rb=(wd/"reservation.jsonl").read_bytes().splitlines(keepends=True);qb=(wd/"qualification.jsonl").read_bytes().splitlines(keepends=True);nr,nq=i59.STAGES[8]
    v=dict(op="verify",scope=bd["scope"],expected=req["expected"],reservation=b"".join(rb[:nr]).hex(),qualification=b"".join(qb[:nq]).hex(),context=row["context"])
    meter=read(sd/"meter.json");previous=read(wd/"r59-use-08.json")["current"]
    validate_gates(i59,ds,pol,anchor,head,mode,v,reply,x,use["worker_post"],meter,row,previous)
    attempts=read(wd/"r60-refusal-00.json")+use["attempts"]+read(wd/"r60-refusal-09.json")
    log=(sd/"r60-requests.jsonl").read_bytes();logs=[json.loads(l) for l in log.splitlines()]
    cases=["early_stage","arbitrary_operation","caller_path","stale_checkpoint","wrong_observation","execute","duplicate_execution","revoked_contract","old_completed_request"]
    inputs=[request(early),dict(req,operation="ARBITRARY_READ"),dict(req,path="/not-an-authorized-object"),dict(req,expected=ZERO),dict(req,observation_sha256=ZERO),req,req,request(terminal),req]
    need(len(attempts)==len(logs)==len(cases)==len(inputs)==9 and log==b"".join(raw(l) for l in logs),"r60i_protocol_domain")
    prior=[];consumed=False
    for i,(name,want,a,l) in enumerate(zip(cases,inputs,attempts,logs)):
        need(a["case"]==name and a["request"]==want and l==dict(seq=i,request=want,request_sha256=pin(want),peer_pid=auth["peer_pid"],peer_uid=auth["peer_uid"],reply=a["reply"]),"r60i_protocol_binding")
        reason=protocol_reason(want,early if i==0 else terminal if i>=7 else reply,consumed)
        if reason is None:
            need(i==5 and not consumed and a["reply"]==use["reply"],"r60i_single_dispatch");consumed=True
        else:
            need(a["reply"]==dict(ok=False,reason=reason,authority=False,execution_permission=False),"r60i_refusal")
            prior.append(dict(mode=mode,case=name,reason=reason))
    need(consumed and len(prior)==8,"r60i_protocol_count")
    end=read(wd/"r59-use-09.json")["current"]
    need(end["scoped_research_operation_eligible"] is False and "CONTRACT_INACTIVE" in end["obstructions"] and "NO_OPEN_RESERVATION" in end["obstructions"],"r60i_terminal")
    extra=[]
    def reject(name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));extra.append(dict(mode=mode,case=name,reason=reason))
        else:raise ValueError("unexpected_accept:"+name)
    def check(key,val):return validate_result(dict(x,**{key:val}),prefix,req,auth,pol)
    reject("torn_journal",lambda:chain(data[:-1]),"HOLD:r60i_chain_domain")
    reject("intent_only",lambda:chain(raw(intent)),"HOLD:r60i_chain_domain")
    bad=copy.deepcopy(done);bad["payload"]["operation_elapsed_ns"]+=1
    reject("forged_event",lambda:chain(raw(intent)+raw(bad)),"HOLD:r60i_chain")
    reject("digest_substitution",lambda:check("result",dict(bytes=len(prefix),sha256=ZERO)),"HOLD:r60i_result_bytes")
    reject("execution_authority_promotion",lambda:check("execution_permission",True),"HOLD:r60i_nonpromotion")
    reject("raw_bytes_release_claim",lambda:check("raw_bytes_returned",True),"HOLD:r60i_nonpromotion")
    reject("wrong_object_owner",lambda:check("object",dict(x["object"],uid=1001)),"HOLD:r60i_object")
    reject("cpu_exceeded",lambda:check("operation_cpu_usec",pol["cpu_demand_usec"]+1),"HOLD:r60i_operation_budget")
    other="optimized" if mode=="normal" else "normal"
    foreign=read(d/("r53-"+other)/"r60-execution-use.json")["reply"]["execution"]["payload"]
    reject("actual_other_worker_result",lambda:validate_result(foreign,prefix,req,auth,pol),"HOLD:r60i_execution_binding")
    reject("old_gate_reuse",lambda:validate_gates(i59,ds,pol,anchor,head,mode,v,reply,dict(x,pre=x["initial"]),use["worker_post"],meter,row,previous),"HOLD:r60i_gate_order")
    need(len(extra)==10,"r60i_extra_count")
    total=sum(meter[n] for n in ("native_cpu_usec","service_cpu_usec","supervisor_cpu_usec"))
    need(total==meter["total_cpu_usec"] and 0<total<=i59.CPU and 0<meter["elapsed_ns"]<=i59.WALL and meter["service_cpu_usec"]<=pol["service_cpu_limit_usec"] and meter["supervisor_cpu_usec"]<=pol["supervisor_cpu_reserve_usec"],"r60i_total_budget")
    stats=dict(scope=bd["scope"],operation=OP,actual_read_operations=1,completed_operations=1,actual_protocol_refusals=8,execution_receipt_sha256=done["sha256"],intent_sha256=intent["sha256"],result=x["result"],
        execution_journal_sha256=h(data),request_log_sha256=h(log),operation_cpu_usec=x["operation_cpu_usec"],operation_elapsed_ns=x["operation_elapsed_ns"],total_cpu_usec=total,elapsed_ns=meter["elapsed_ns"],
        service_cpu_usec=meter["service_cpu_usec"],supervisor_cpu_usec=meter["supervisor_cpu_usec"],post_requalification=True,terminal_ineligible=True)
    need(stats==old.verify_mode(repo,root,d,head,mode),"r60i_separate_reconstruction_agreement")
    return stats,prior,extra
def audit(repo,root,d,head):
    old=mod(repo,"r60_scoped_native_read_execution");i59=mod(repo,"r59_scoped_research_operation_qualification_independent")
    ds=old.deps(repo,root);pol=i59.fixed_policy(repo)
    v=read(d/"r60-result.json");pa=read(d/"r60-parent-audit.json")
    need(v["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_SANDBOX_PASS" and v["independent_runner_certified"] is False and v["policy_blob"]==POLICY_BLOB and v["policy_sha256"]==POLICY_SHA and v["read_operation"]==OP,"r60i_report")
    need(all(v[k] is True for k in ("scoped_research_operation_execution_constructed","actual_read_operation_executed","dispatch_fixed_object_only","requalification_at_use","post_execution_requalification","checkpoint_unchanged","no_retry_after_consumed_intent","live_service_single_invocation_only")) and all(v[k] is False for k in ("raw_bytes_returned","global_exactly_once_proved","crash_recovery_qualification_certified","authority","execution_permission","production_activation","external_time_authority_verified","production_clock_validated","production_contract_renewed","production_issuer_authenticated","native_reservation")) and v["production_resource_policy"]==v["current_native_execution_eligibility"]=="HOLD","r60i_scope_report")
    need(v["actual_read_operations"]==v["completed_operations"]==v["consumed_intents"]==v["completed_receipts"]==v["worker_post_reobservations"]==2 and v["actual_protocol_refusals"]==16 and pa["members"]==384 and pa["exact_git_bytes"] is True and pa["policy_blob"]==POLICY_BLOB,"r60i_counts")
    native=i59.audit(repo,root,d,head)
    need(native==read(d/"r59-independent-result.json")["independent_audit"] and native["boot"]==v["fresh_boot"],"r60i_r59_reconstruction")
    stats={};prior=[];extra=[];semantic=[]
    for mode in MODES:
        st,pr,ex=audit_mode(repo,root,d,head,mode,old,i59,ds,pol)
        stats[mode]=st;prior.extend(pr);extra.extend(ex)
        semantic.append(dict(mode=mode,operation=OP,actual_read_operations=1,completed_operations=1,post_requalification=True,terminal_ineligible=True))
    need(stats==v["mode_stats"] and len(prior)==16 and len(extra)==20 and stats["normal"]["scope"]!=stats["optimized"]["scope"],"r60i_final")
    return dict(boot=native["boot"],mode_stats=stats,semantic=semantic,prior_protocol_refusals=prior,additional_fixture_refusals=extra)
def parent_bytes(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="30bbbefd2bc156bfc2e0dd8e5aab81d3da3368f3","r60i_parent_receipt")
    need(v["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_SANDBOX_PASS" and v["run_id"]=="48798188393" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==397 and h(archive.read_bytes())==ZIP,"r60i_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"r60i_runner")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==397 and set(names)==set(v["files"]) and z.testzip() is None,"r60i_parent_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"r60i_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r60i_parent_bytes:"+n)
    need(all(v[k]==x for k,x in read(d/"r60-result.json").items()),"r60i_receipt_binding")
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    put(out/"r60-independent-parent-bytes.json",dict(members=397,crc=True,exact_git_bytes=True,archive_sha256=ZIP,authority=False,execution_permission=False))
def parent_audit(repo,root,out):
    a=audit(repo,root,repo/P,TESTED);v=read(repo/P/"receipt.json");b=read(out/"r60-independent-parent-bytes.json")
    need(a["boot"]==BOOT and a["mode_stats"]==v["mode_stats"] and b["members"]==397 and b["exact_git_bytes"] is True,"r60i_parent_reconstruction")
    put(out/"r60-independent-parent-audit.json",dict(**b,**a))
def finish(repo,root,out):
    a=audit(repo,root,out,os.environ["GITHUB_SHA"]);pa=read(out/"r60-independent-parent-audit.json")
    need(pa["members"]==397 and pa["exact_git_bytes"] is True and a["boot"]==boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"r60i_fresh_runner")
    for n in ("semantic","prior_protocol_refusals","additional_fixture_refusals"):need(a[n]==pa[n],"r60i_fresh_semantic:"+n)
    for mode in MODES:
        need(a["mode_stats"][mode]["scope"]["boot_id"]!=pa["mode_stats"][mode]["scope"]["boot_id"] and a["mode_stats"][mode]["execution_journal_sha256"]!=pa["mode_stats"][mode]["execution_journal_sha256"],"r60i_no_history_reuse")
    v=read(out/"r60-result.json");v.update(status="R60_R1_SCOPED_NATIVE_READ_EXECUTION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=397,parent_sandbox_exact_git_bytes=True,
        independent_actual_read_operations=2,independent_completed_operations=2,independent_worker_post_reobservations=2,independent_actual_protocol_refusals=16,
        prior_protocol_refusals_rederived=16,additional_fixture_refusals=20,independent_audit=a)
    put(out/"r60-independent-result.json",v)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent-bytes":parent_bytes(*map(Path,sys.argv[2:]))
    elif op=="parent-audit":parent_audit(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
