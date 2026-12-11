"""R63 R2: new Native invocation after genuine R62 service crash.

One surviving research supervisor runs the unmodified certified R62 replay and
then a separate unmodified canonical R60 invocation. Old exported evidence is
pinned before the second invocation; no old store, contract, reservation,
request or qualification is admitted into the new service. The second invocation
has its own freshly measured resource envelope and operation subject.
The old request is additionally compared with the fresh eligible reply by the
canonical independent protocol oracle (offline, not an added wire request).
No production activation, universal cycle budget, or old completion inference.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,stat,subprocess,sys,time
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
PARENT="4036cb7b077e1a8903df12630f8a640ae4bc2044"
PARENT_TREE="a66bb4562a89d552cd5dee72c1fb410cd335d1f6"
R62_TESTED="a69d5c42a59aec1c63787396605481f1bf78d378"
R62=E+"central-core-native-r21-r62-r2-independent-48888192308-1/"
R62_RECEIPT="48164c82f8ea7c36bd8c36bc3ba9e88159bc5b3d"
R62_RECEIPT_SHA="c5e06333e4d515a4d833f0d26cc8baa2339686920751913aa04f6c9ccd33af74"
R62_ZIP="4de19935dbc22d5ea2fac857b468bb38ec79bd520f7b89fc156aabb7ed461f97"
R62_BOOT="b571b488-e943-4ba4-8818-6b2d2e9a376d"
R62_RUNNER="GitHub Actions 1000448603"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R60_SOURCE="r60_scoped_native_read_execution.py"
R60_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
R60I_SOURCE="r60_scoped_native_read_execution_independent.py"
R60I_BLOB="d194fa8e3787772ab8d32247444b334c9d552d30"
R59I_SOURCE="r59_scoped_research_operation_qualification_independent.py"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
R1_HEAD="cc3fb50276ff76efcc8038a4a0a46ea225253c88"
R1_TREE="4c2acbdd068cf19b118d598eefd8f2b338268f3f"
R1_TESTED="ca5c0efa0e8cc2f187e6b18e1fe72e578dca0abf"
R1_TESTED_TREE="7468c5f8b73dfffdd68fb50a51eb93d7016e9297"
R1=E+"central-core-native-r21-r63-r1-48890374654-1/"
R1_RECEIPT="f9cfb65577d9459b18b0a5bd9fc169496d29ce74"
R1_RECEIPT_SHA="ac8777dd6ca2ad1a9befd3cf7b44147b27f8c258fb4e0969bc695fc19f8b10fa"
R1_ZIP="b6fc86865513b74d7c16a50498a802446481d93d812a90013c62a4f83472cf4c"
R1_BOOT="06e834f7-24a3-47ef-b316-5f05ee7da5d7"
R1_RUNNER="GitHub Actions 1000448606"
R1_SOURCE="r63_fresh_native_invocation_after_crash.py"
R1_BLOB="75b7fddd1f960db6b9f8fcf1306b43adfee861cd"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
    fd=os.open(p.parent,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)
def process_start(pid):return int((Path("/proc")/str(pid)/"stat").read_text().rsplit(")",1)[1].split()[19])
def module(path,name):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def bound(path,sha,name):
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes())==sha,"source_blob:"+str(path))
    return module(path,name)
def fixed_sources(fixed,root):
    need(rev(fixed,"HEAD")==R62_TESTED and not git(fixed,"diff","--name-only","HEAD","--"),"R62_fixed_checkout")
    need(rev(root,"HEAD")==MAIN and rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"canonical_identity")
    for n,oid in ((R60_SOURCE,R60_BLOB),(R60I_SOURCE,R60I_BLOB),("r59_scoped_research_operation_policy.json",POLICY_BLOB)):
        need(rev(root,"HEAD:"+D+n)==oid and blob((root/D/n).read_bytes())==oid,"canonical_blob:"+n)
    need(rev(fixed,"HEAD:"+D+R62_SOURCE)==R62_BLOB and blob((fixed/D/R62_SOURCE).read_bytes())==R62_BLOB,"fixed_R62_replay")
def events(b):
    rows=[json.loads(x) for x in b.splitlines()]
    need(b==b"".join(raw(x) for x in rows),"journal_encoding")
    for i,e in enumerate(rows):
        need(set(e)=={"schema","seq","prev","kind","payload","sha256"} and e["schema"]=="r60-execution-journal-v1" and e["seq"]==i and e["prev"]==("0"*64 if i==0 else rows[i-1]["sha256"]) and e["sha256"]==pin({k:v for k,v in e.items() if k!="sha256"}),"journal_chain")
    return rows
def failure_audit(repo,old,archive_path,out):
    r=old.archive(repo,archive_path,R1,R1_HEAD,R1_RECEIPT,R1_ZIP,148)
    p=repo/R1
    need(h((p/"receipt.json").read_bytes())==R1_RECEIPT_SHA and r["status"]=="R63_R1_HOLD" and r["tested_head"]==R1_TESTED and r["run_id"]=="48890374654" and r["runner"]==R1_RUNNER and r["authority"] is False and r["execution_permission"] is False and r["production_activation"] is False,"R63_R1_failure_scope")
    need(boot()!=R1_BOOT and os.environ["RUNNER_NAME"]!=R1_RUNNER,"R63_R2_distinct_failed_runner")
    d=read(p/"crash/r62-normal.json")
    sd=p/"crash/r62-old-service-normal"
    cut=read(sd/"r62-cut.json");cp=(sd/"checkpoint.jsonl").read_bytes()
    es=events((sd/"r60-execution.jsonl").read_bytes())
    t0=read(p/"crash/r2-old-terminal-normal.json");t1=read(p/"crash/r2-new-terminal-normal.json")
    need(d["boot"]==cut["boot_id"]==R1_BOOT and d["supervisor_cpu_usec"]==6002053 and d["old_service_cpu_usec"]==1376360 and d["new_service_cpu_usec"]==419335 and d["total_cpu_usec"]==132877583 and d["elapsed_ns"]==126063857706,"R63_R1_measured_resources")
    need(d["supervisor_cpu_usec"]>5000000 and 0<d["old_service_cpu_usec"]+d["new_service_cpu_usec"]<=10000000 and 0<d["total_cpu_usec"]<=180000000 and 0<d["elapsed_ns"]<=240000000000,"R63_R1_supervisor_only_budget_obstruction")
    need((p/"normal.log").read_text().rstrip().endswith("ValueError: R62_unchanged_budget"),"R63_R1_terminal_exception")
    need(d["actual_service_sigkill"] is True and t0["exit"]==-9 and t1["exit"]==0 and t0["forced_cleanup"] is t1["forced_cleanup"] is False and d["cgroup"]["drained"] is True and d["old_requests_refused"] is True and len(d["client"]["replies"])==3 and all(x["ok"] is False for x in d["client"]["replies"]),"R63_R1_crash_scope")
    need(len(es)==1 and es[0]==cut["intent"] and es[0]["kind"]=="INTENT_CONSUMED" and cut["actual_read_result"]==dict(bytes=len(cp),sha256=h(cp)) and len(cp.splitlines())==9 and cut["completion_written"] is False and cut["worker_reply_sent"] is False and d["completion_unconfirmed"] is True,"R63_R1_unconfirmed_completion")
    need(not (p/"optimized.log").exists() and not (p/"r63-sealed-old-normal.json").exists() and not (p/"result.json").exists() and not (p/"fresh").exists(),"R63_R1_no_fresh_or_optimized")
    put(out/"r63-r1-failure-audit.json",dict(archive_members=148,archive_sha256=R1_ZIP,receipt_blob=R1_RECEIPT,exact_git_bytes=True,prior_boot=R1_BOOT,prior_runner=R1_RUNNER,prior_supervisor_cpu_usec=d["supervisor_cpu_usec"],supervisor_limit_usec=5000000,prior_total_cpu_usec=d["total_cpu_usec"],prior_elapsed_ns=d["elapsed_ns"],old_completion_unconfirmed=True,prior_fresh_invocation_reached=False,prior_optimized_executed=False,monitoring_unchanged=True,resource_limits_unchanged=True,**FLAGS))
def stage(repo,fixed,root,historical,out,a61,a6,a1,a2,ai,a63):
    need(rev(repo,"HEAD^")==R1_HEAD and rev(repo,R1_HEAD+"^{tree}")==R1_TREE and rev(repo,R1_HEAD+"^")==R1_TESTED and rev(repo,R1_TESTED+"^{tree}")==R1_TESTED_TREE and rev(repo,R1_TESTED+"^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R62_TESTED,"R63_parent_identity")
    need(rev(repo,"HEAD:"+D+R1_SOURCE)==R1_BLOB and blob((repo/D/R1_SOURCE).read_bytes())==R1_BLOB,"R63_R1_source_preserved")
    fixed_sources(fixed,root)
    old=bound(fixed/D/R62_SOURCE,R62_BLOB,"r62_fixed_stage")
    failure_audit(repo,old,a63,out)
    r=old.archive(repo,ai,R62,PARENT,R62_RECEIPT,R62_ZIP,291)
    need(h((repo/R62/"receipt.json").read_bytes())==R62_RECEIPT_SHA and r["tested_head"]==R62_TESTED and r["run_id"]=="48888192308" and r["status"]=="R62_R2_LIVE_NATIVE_SERVICE_CRASH_REENTRY_INDEPENDENT_PASS" and r["independent_runner_certified"] is True and r["distinct_runner_boot"] is True and r["actual_native_service_sigkills"]==r["actual_live_reads_before_crash"]==r["actual_new_service_starts"]==2 and r["completion_receipts"]==0 and r["actual_old_request_refusals"]==6 and r["fresh_native_qualification_constructed"] is False and r["authority"] is False and r["execution_permission"] is False,"R62_independent_scope")
    need(boot()!=R62_BOOT and os.environ["RUNNER_NAME"]!=R62_RUNNER==r["runner"],"fresh_runner")
    rows={}
    for mode in MODES:
        p=repo/R62;sd=p/("r62-old-service-"+mode);nd=p/("r62-new-service-"+mode)
        d=read(p/("r62-"+mode+".json"));cut=read(sd/"r62-cut.json")
        journal=(sd/"r60-execution.jsonl").read_bytes();es=events(journal);cp=(sd/"checkpoint.jsonl").read_bytes()
        need(d["boot"]==cut["boot_id"]==R62_BOOT and len(es)==1 and es[0]==cut["intent"] and es[0]["kind"]=="INTENT_CONSUMED" and cut["actual_read_result"]==dict(bytes=len(cp),sha256=h(cp)) and len(cp.splitlines())==9 and cut["completion_written"] is False and cut["worker_reply_sent"] is False,"R62_independent_read")
        t0=read(p/("r2-old-terminal-"+mode+".json"));t1=read(p/("r2-new-terminal-"+mode+".json"))
        need(t0["exit"]==-9 and t1["exit"]==0 and t0["forced_cleanup"] is t1["forced_cleanup"] is False and d["cgroup"]["drained"] is True and not (nd/"r60-execution.jsonl").exists(),"R62_independent_terminal")
        rows[mode]=dict(request_sha256=pin(cut["request"]),intent_sha256=es[0]["sha256"],checkpoint_sha256=h(cp),boot=R62_BOOT)
    # The prior independent stage requires its original tested checkout, not
    # the R63 research HEAD. No rewriting of the prior source or its pins.
    old.stage(fixed,root,historical,out/"crash",a61,a6,a1,a2)
    put(out/"r63-parent-audit.json",dict(R62_independent_members=291,R62_archive_sha256=R62_ZIP,receipt_blob=R62_RECEIPT,exact_git_bytes=True,prior_boot=R62_BOOT,prior_runner=R62_RUNNER,old_modes=rows,canonical_main=MAIN,canonical_tree=TREE,**FLAGS))
def old_inventory(crash,mode):
    files=[crash/("r62-"+mode+".json"),crash/("r2-old-terminal-"+mode+".json"),crash/("r2-new-terminal-"+mode+".json")]
    for directory in ("r62-old-service-"+mode,"r62-new-service-"+mode):
        files+=sorted((crash/directory).rglob("*"))
    rows={}
    for p in files:
        if p.is_dir():continue
        s=p.lstat();need(stat.S_ISREG(s.st_mode) and s.st_nlink==1,"exported_evidence_identity")
        rows[p.relative_to(crash).as_posix()]=dict(sha256=h(p.read_bytes()),bytes=s.st_size,device=s.st_dev,inode=s.st_ino,mode=stat.S_IMODE(s.st_mode))
    return rows
def run(fixed,root,out,mode,uid,gid,home,head):
    need(os.geteuid()==0 and uid>0 and gid>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"R63_mode")
    need(len(head)==40 and all(x in "0123456789abcdef" for x in head),"R63_head")
    os.environ["GITHUB_SHA"]=head
    old=bound(fixed/D/R62_SOURCE,R62_BLOB,"r62_fixed_run")
    fresh=bound(root/D/R60_SOURCE,R60_BLOB,"r60_canonical_fresh")
    crash=out/"crash";new=out/"fresh";sup=os.getpid();st=process_start(sup)
    started=now()
    old.run(root,crash,mode,uid,gid,home,head)
    d=read(crash/("r62-"+mode+".json"))
    sd=crash/("r62-old-service-"+mode);cut=read(sd/"r62-cut.json")
    need(d["supervisor_pid"]==sup and cut["supervisor_pid"]==sup and d["cgroup"]["root_identity"]["ppid"]==sup and d["old_service_exit"]==-9 and d["completion_unconfirmed"] is True,"old_same_supervisor")
    need(process_start(sup)==st and d["boot"]==boot(),"supervisor_generation")
    before=old_inventory(crash,mode)
    journal=(sd/"r60-execution.jsonl").read_bytes();es=events(journal)
    need(len(es)==1 and es[0]==cut["intent"] and es[0]["kind"]=="INTENT_CONSUMED","old_consumed_only")
    seal=dict(schema="r63-surviving-supervisor-seal-v1",head=head,mode=mode,boot=boot(),supervisor_pid=sup,supervisor_start_ticks=st,old_service_pid=d["old_service_pid"],retired_empty_service_pid=d["new_service_pid"],old_request_sha256=pin(cut["request"]),old_store_id=cut["request"]["store_id"],old_intent_sha256=es[0]["sha256"],old_read_sha256=cut["actual_read_result"]["sha256"],old_files=before,supervisor_started_ns=started,sealed_ns=now(),**FLAGS)
    put(out/("r63-sealed-old-"+mode+".json"),seal)
    # Separate invocation. The new service receives only the canonical root,
    # new output root, and new supervisor-created anchor. The old request and
    # old journal are never supplied to the new worker or its service.
    fresh.measure(root,root,new,uid,gid,mode,home,sys.executable)
    after=old_inventory(crash,mode)
    need(after==before and process_start(sup)==st and boot()==seal["boot"],"old_export_or_supervisor_changed")
    c=read(new/("cgroup-"+mode+".json"));m=read(new/("r57-service-"+mode)/"meter.json")
    use=read(new/("r53-"+mode)/"r60-execution-use.json")
    need(c["root_identity"]["ppid"]==sup and c["result"]=="OBSERVED_RESEARCH_ONLY" and c["refusal"] is None and c["drained"] is True and c["exit_code"]==0 and m["service_exit"]==0,"fresh_native_worker_and_service")
    need(m["service_pid"] not in (d["old_service_pid"],d["new_service_pid"]) and use["request"]["store_id"]!=seal["old_store_id"] and pin(use["request"])!=seal["old_request_sha256"],"distinct_fresh_service_subject")
    need(0<m["supervisor_cpu_usec"]<=5000000 and 0<m["service_cpu_usec"]<=10000000 and 0<m["total_cpu_usec"]<=180000000 and 0<m["elapsed_ns"]<=240000000000,"fresh_resource_limits")
    put(out/("r63-continuity-"+mode+".json"),dict(schema="r63-crash-to-fresh-continuity-v1",seal_sha256=pin(seal),mode=mode,boot=boot(),supervisor_pid=sup,supervisor_start_ticks=st,after_ns=now(),fresh_service_pid=m["service_pid"],fresh_cgroup=c["cgroup"],fresh_request_sha256=pin(use["request"]),fresh_store_id=use["request"]["store_id"],old_export_unchanged=True,old_invocation_completed=False,fresh_invocation_separate=True,old_data_not_passed_to_fresh_invocation=True,old_retry_performed=False,per_invocation_cpu_limit_usec=180000000,per_invocation_supervisor_limit_usec=5000000,two_metered_invocation_cpu_sum_usec=d["total_cpu_usec"]+m["total_cpu_usec"],sum_not_single_invocation_budget=True,**FLAGS))
    print("R63",mode,"old crash retained; new invocation completed; CPU",d["total_cpu_usec"],m["total_cpu_usec"],flush=True)
def finish(repo,fixed,root,out):
    fixed_sources(fixed,root)
    fa=read(out/"r63-r1-failure-audit.json")
    need(fa["archive_members"]==148 and fa["receipt_blob"]==R1_RECEIPT and fa["prior_boot"]!=boot() and fa["prior_runner"]!=os.environ["RUNNER_NAME"] and fa["exact_git_bytes"] is True and fa["monitoring_unchanged"] is True and fa["resource_limits_unchanged"] is True,"R63_R1_failure_revalidated")
    parent=read(out/"r63-parent-audit.json")
    need(parent["R62_independent_members"]==291 and parent["prior_boot"]!=boot() and parent["prior_runner"]!=os.environ["RUNNER_NAME"],"R63_parent_revalidated")
    old=bound(fixed/D/R62_SOURCE,R62_BLOB,"r62_fixed_finish")
    old.finish(fixed,root,out/"crash")
    # The subordinate replay is independent of the prior R62 Sandbox. It is
    # not independent certification of this new R63 composition.
    cr=read(out/"crash/result.json")
    need(cr["status"]=="R62_R2_LIVE_NATIVE_SERVICE_CRASH_REENTRY_INDEPENDENT_PASS" and cr["actual_native_service_sigkills"]==2 and cr["completion_receipts"]==0 and cr["fresh_native_qualification_constructed"] is False,"R62_replay_scope")
    r60=bound(root/D/R60_SOURCE,R60_BLOB,"r60_canonical_finish")
    i60=bound(root/D/R60I_SOURCE,R60I_BLOB,"r60i_canonical_finish")
    i59=module(root/D/R59I_SOURCE,"r59i_canonical_finish")
    ds=r60.deps(root,root);pol=i59.fixed_policy(root)
    stats={};projections={};head=os.environ["GITHUB_SHA"]
    for mode in MODES:
        c=out/"crash";n=out/"fresh"
        d=read(c/("r62-"+mode+".json"));sd=c/("r62-old-service-"+mode);cut=read(sd/"r62-cut.json")
        seal=read(out/("r63-sealed-old-"+mode+".json"));link=read(out/("r63-continuity-"+mode+".json"))
        need(link["seal_sha256"]==pin(seal) and seal["head"]==head and seal["boot"]==link["boot"]==d["boot"]==boot() and seal["supervisor_pid"]==link["supervisor_pid"]==d["supervisor_pid"]==cut["supervisor_pid"] and seal["supervisor_start_ticks"]==link["supervisor_start_ticks"] and link["old_export_unchanged"] is True,"continuity_seal")
        # chown for publication is outside the operation. Rehash the bytes
        # from the original supervisor's inventory, not current ownership.
        need(set(seal["old_files"])==set(old_inventory(c,mode)) and all(h((c/x).read_bytes())==v["sha256"] and (c/x).stat().st_size==v["bytes"] for x,v in seal["old_files"].items()),"old_export_bytes")
        oi=events((sd/"r60-execution.jsonl").read_bytes())
        need(len(oi)==1 and oi[0]==cut["intent"] and oi[0]["sha256"]==seal["old_intent_sha256"] and cut["completion_written"] is False and cut["worker_reply_sent"] is False,"old_completion_not_promoted")
        old_req=cut["request"];old_auth=cut["gates"][1]["subject"];old_gate=cut["gates"][1]
        need(pin(old_req)==seal["old_request_sha256"] and old_req["store_id"]==seal["old_store_id"] and old_auth["head"]==head,"old_scope_binding")
        s,refusals,extra=i60.audit_mode(root,root,n,head,mode,r60,i59,ds,pol)
        use=read(n/("r53-"+mode)/"r60-execution-use.json");reply=read(n/("r53-"+mode)/"checkpoint-08.json")["verify"]
        new_req=use["request"];done=use["reply"]["execution"];ni=use["reply"]["intent"];x=done["payload"];auth=x["subject"];gate=x["pre"]
        meter=read(n/("r57-service-"+mode)/"meter.json");cg=read(n/("cgroup-"+mode+".json"));anchor=read(n/("supervisor-anchor-"+mode+".json"))["anchor"]
        need(cg["root_identity"]["ppid"]==seal["supervisor_pid"] and anchor!=d["old_anchor"] and anchor["start"]["boot_before_ns"]>=seal["sealed_ns"] and anchor["start"]["boot_after_ns"]<=gate["clock_first"]["boot_before_ns"]<=link["after_ns"],"fresh_invocation_temporal_boundary")
        need(s["scope"]==auth["scope"] and auth["scope"]["boot_id"]==old_auth["scope"]["boot_id"]==boot() and auth["scope"]!=old_auth["scope"] and auth["scope"]["cgroup"]!=old_auth["scope"]["cgroup"] and auth["peer_pid"]!=old_auth["peer_pid"] and auth["service_pid"]==meter["service_pid"]==link["fresh_service_pid"] and auth["service_pid"] not in (seal["old_service_pid"],seal["retired_empty_service_pid"]),"fresh_process_scope")
        need(auth["store_id"]==new_req["store_id"]==link["fresh_store_id"] and new_req["store_id"]!=old_req["store_id"] and pin(new_req)==link["fresh_request_sha256"] and pin(new_req)!=pin(old_req) and new_req["expected"]!=old_req["expected"] and ni["sha256"]!=oi[0]["sha256"],"fresh_request_intent_store")
        need(gate["reservation_id"]!=old_gate["reservation_id"] and gate["reservation_tip"]!=old_gate["reservation_tip"] and gate["qualification_tip"]!=old_gate["qualification_tip"] and gate["contract_digest"]!=old_gate["contract_digest"] and auth["contract_receipt_sha256"]!=old_auth["contract_receipt_sha256"],"fresh_contract_reservation_qualification")
        need(s["result"]["sha256"]!=cut["actual_read_result"]["sha256"] and x["actual_read_operation_executed"] is True and x["scoped_research_operation_completed"] is True and x["raw_bytes_returned"] is False and s["post_requalification"] is True and s["terminal_ineligible"] is True,"fresh_operation_only")
        # Independent historical comparator, not an additional actual wire
        # request. The earlier R62 empty-service refusals were actual IPC.
        need(reply["r59_qualification"]["scoped_research_operation_eligible"] is True and i60.protocol_reason(old_req,reply,False)=="HOLD:r60_request_binding" and i60.protocol_reason(new_req,reply,False) is None,"old_request_foreign_to_fresh_qualification")
        need(len(refusals)==8 and len(extra)==10 and s["total_cpu_usec"]==meter["total_cpu_usec"] and link["two_metered_invocation_cpu_sum_usec"]==d["total_cpu_usec"]+meter["total_cpu_usec"],"fresh_budget_and_refusals")
        projections[mode]=dict(old_service_crash=True,old_consumed_intent_preserved=True,old_completion_unconfirmed=True,same_supervisor_generation=True,fresh_worker_and_service=True,fresh_contract_reservation_qualification=True,fresh_store_and_request=True,new_operation_completed=True,new_worker_post_reobserved=True,old_request_foreign_offline=True,old_retry_performed=False,**FLAGS)
        stats[mode]=dict(old_cpu_usec=d["total_cpu_usec"],fresh_cpu_usec=s["total_cpu_usec"],old_supervisor_cpu_usec=d["supervisor_cpu_usec"],fresh_supervisor_cpu_usec=s["supervisor_cpu_usec"],fresh_service_cpu_usec=s["service_cpu_usec"],old_request_sha256=pin(old_req),new_request_sha256=pin(new_req),old_intent_sha256=oi[0]["sha256"],new_intent_sha256=ni["sha256"],new_receipt_sha256=done["sha256"],new_result=s["result"],old_store_id=old_req["store_id"],new_store_id=new_req["store_id"],old_reservation_id=old_gate["reservation_id"],new_reservation_id=gate["reservation_id"],supervisor_pid=seal["supervisor_pid"],two_metered_invocation_cpu_sum_usec=link["two_metered_invocation_cpu_sum_usec"])
    need(projections["normal"]==projections["optimized"],"normal_optimized_projection")
    fixed_sources(fixed,root)
    result=dict(status="R63_R2_FRESH_NATIVE_INVOCATION_AFTER_CRASH_SANDBOX_PASS",canonical_main=MAIN,canonical_tree=TREE,parent_evidence=PARENT,parent_R62_members=291,prior_R63_R1_failure_members=148,prior_failed_runner_distinct=True,monitoring_unchanged=True,actual_old_service_sigkills=2,actual_new_qualified_native_invocations=2,actual_new_completed_operations=2,actual_new_worker_post_reobservations=2,old_completion_receipts=0,actual_old_empty_service_request_refusals=6,actual_fresh_R60_protocol_refusals=16,additional_fresh_R60_fixture_refusals=20,offline_old_request_fresh_context_refusals=2,same_supervisor_generation=True,old_exported_evidence_unchanged=True,old_original_private_directory_retention_certified=False,old_retry_performed=False,new_invocation_resource_policy_unchanged=True,two_metered_invocations_not_single_budget=True,global_cycle_budget_certified=False,actual_stale_request_at_qualified_new_service_tested=False,normal_optimized_semantics_exact=True,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="run":run(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
