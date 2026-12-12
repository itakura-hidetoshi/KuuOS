"""R64 R1: actual old request IPC at a fresh qualified Native Service.
A test-only wrapper on the new worker sends exactly one old request at the
eligible stage before the legitimate new operation. Canonical service,
dispatch, budgets, and old crash source are not modified. Preserve the raw
wire log, validate its extra row, then use a separately identified projection
for the unchanged R60 baseline audit. No old completion inference or retry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,shutil,stat,subprocess,sys,tempfile,time
from pathlib import Path,PurePosixPath
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="03ecba124df54e32f2f754ee616d54c11fe28a65"
PARENT_TREE="b5ea9f87a09e8168b1f78043089483ba78d487e2"
MAIN64="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
TREE64="eb12826b3ea259e30d17fd4135be8b514cb11166"
FORMAL="0f914aa760d57a98f42b0aaa0788d4da939f6ba2"
FORMAL_SOURCE="prepare_central_core_native_r63_formal_candidate_r2.py"
FORMAL_BLOB="0dda052528302c23770322ffa2193438342d53a4"
FORMAL_EVIDENCE=E+"central-core-native-r63-formal-preparation-r2-48901515355-1/"
FORMAL_RECEIPT="80363e18e2e0b0cde2c71a77dd7ac219e29e4c16"
FORMAL_ZIP="591d6d68d95a2ead7c0522bc6d0dd924145c11725c3f7b07165b5b90ee63814e"
FORMAL_BOOT="7e62346b-a557-4de0-8fc1-7fde5e1bf6ad"
FORMAL_RUNNER="GitHub Actions 1000448637"
R63_SOURCE="r63_fresh_native_invocation_after_crash_r2.py"
R63_BLOB="306cc0cd28934610cff9faed01e11d23fb5c0a49"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R63I_SOURCE="r63_fresh_native_invocation_after_crash_independent.py"
R63I_BLOB="7539a8c899500b94be9cd65781b3c3a3958c6f73"
R60_SOURCE="r60_scoped_native_read_execution.py"
R60_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
R57="r57_live_native_qualification_checkpoint"
R57_BLOB="7cef596a8ffb3d9360d288b3a66edd1ed75a3927"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json"
MBLOB="84a9e4fc6f698887747a588270c00fc7e2b7385c"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
MODES=("normal","optimized")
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
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source_blob:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def canonical_check(root):
    need(rev(root,"HEAD")==MAIN64 and rev(root,"HEAD^{tree}")==TREE64 and not git(root,"diff","--name-only","HEAD","--"),"canonical_identity")
    b=(root/MANIFEST).read_bytes();need(blob(b)==MBLOB,"manifest_blob");m=json.loads(b)
    for n,v in m["source_members"].items():
        data=(root/n).read_bytes();need(h(data)==v["sha256"] and blob(data)==v["git_blob"]==rev(root,"HEAD:"+n),"source_member:"+n)
    for n,oid in ((R60_SOURCE,R60_BLOB),(R57+".py",R57_BLOB)):
        need(blob((root/D/n).read_bytes())==oid==rev(root,"HEAD:"+D+n),"canonical_runtime:"+n)
    return m
def fixtures(root,out):
    inventory=read(out/"candidate-fixture-inventory.json")
    need(len(inventory)==17416,"fixture_count")
    for n,v in inventory.items():
        p=root/n
        need(p.is_file() and not p.is_symlink() and h(p.read_bytes())==v["sha256"] and stat.S_IMODE(p.stat().st_mode)==v["mode"],"fixture:"+n)
    return inventory
def stage(repo,formal,f63i,f63,f62,oldroot,historical,review,root,out,*zips):
    need(len(zips)==10 and rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(formal,"HEAD")==FORMAL,"parent")
    canonical_check(root)
    need(boot()!=FORMAL_BOOT and os.environ["RUNNER_NAME"]!=FORMAL_RUNNER,"new_runner")
    arc=load(f62/D/R62_SOURCE,R62_BLOB,"historical_archive")
    prior=arc.archive(repo,zips[-1],FORMAL_EVIDENCE,PARENT,FORMAL_RECEIPT,FORMAL_ZIP,644)
    need(prior["status"]=="R63_FORMAL_PREPARATION_R2_CANDIDATE_LIVE_REEXECUTION_PASS" and prior["candidate_tree"]==TREE64 and prior["candidate_live_reexecution_certified"] is True and prior["fresh_boot"]==FORMAL_BOOT and prior["fresh_runner"]==FORMAL_RUNNER and prior["actual_stale_request_at_qualified_new_service_tested"] is False and prior["old_completion_receipts"]==0,"formal_scope")
    f=load(formal/D/FORMAL_SOURCE,FORMAL_BLOB,"fixed_formal_stage")
    f.stage(formal,f63i,f63,f62,oldroot,historical,review,out,*zips[:-1])
    inventory=f.fixture_check(review,out)
    for n,v in sorted(inventory.items()):
        q=PurePosixPath(n);need(not q.is_absolute() and ".." not in q.parts and q.as_posix()==n,"fixture_path")
        src=review/n;dst=root/n;b=src.read_bytes();mode=v["mode"]
        need(not dst.is_symlink() and h(b)==v["sha256"],"fixture_source")
        if dst.exists():need(dst.is_file() and dst.read_bytes()==b and stat.S_IMODE(dst.stat().st_mode)==mode,"fixture_collision")
        else:
            dst.parent.mkdir(parents=True,exist_ok=True)
            with dst.open("xb") as fh:fh.write(b)
            dst.chmod(mode)
    fixtures(root,out);canonical_check(root)
    put(out,"r64-binding.json",dict(canonical_main=MAIN64,canonical_tree=TREE64,root=str(root),formal_reference=str(review),formal_evidence_commit=PARENT,formal_members=644,formal_zip_sha256=FORMAL_ZIP,formal_receipt_blob=FORMAL_RECEIPT,fixture_members=17416,verification_head=os.environ["GITHUB_SHA"],**FLAGS))
def boundary(root,out,label):
    canonical_check(root);fixtures(root,out)
    b=read(out/"r64-binding.json");need(b["root"]==str(root) and b["verification_head"]==os.environ["GITHUB_SHA"],"binding")
    put(out,"r64-boundary-"+label+".json",dict(label=label,canonical_main=MAIN64,canonical_tree=TREE64,root=str(root),verification_head=os.environ["GITHUB_SHA"],**FLAGS))
def measure_fresh(fresh,repo,out,uid,gid,mode,home,py):
    # Same R60 measurement and service implementation; only the worker
    # test entrypoint is replaced to add an actual negative IPC request.
    old=fresh.mod(repo,"r53_same_native_worker_qualification");loader=old.module
    def load_meter(path,name):
        m=loader(path,name)
        if name=="r40_fixed_meter":
            original=m.observation
            m.observation=lambda *a:fresh.observed(repo,out,mode,original,*a)
        return m
    old.module=load_meter;old.__file__=__file__
    old.measure(repo,repo,out,uid,gid,mode,home,py)
def worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head):
    need(repo==root and mode in MODES and os.geteuid()>0,"fresh_worker_scope")
    r60=load(root/D/R60_SOURCE,R60_BLOB,"canonical_r60_worker")
    probe=read(out/("r64-probe-input-"+mode+".json"));old=probe["request"]
    need(pin(old)==probe["request_sha256"] and set(old)=={"op","operation","expected","store_id","context","observation_sha256"} and old["op"]=="r60_execute" and old["operation"]==r60.OP,"old_request_domain")
    latest=None;sent=False;loader=r60.mod
    def mod(repo0,name):
        nonlocal latest,sent
        m=loader(repo0,name)
        if name!=R57:return m
        need(blob((repo0/D/(name+".py")).read_bytes())==R57_BLOB,"R57_source")
        original=m.request
        def traced(label0,v,pid):
            nonlocal latest,sent
            if v.get("op")=="r60_execute" and latest is not None and latest["r59_qualification"]["scoped_research_operation_eligible"] is True and v==r60.execution_request(latest) and not sent:
                auth=latest["r59_qualification"]["subject"]
                need(auth["peer_pid"]==os.getpid() and auth["peer_uid"]==os.geteuid() and auth["service_pid"]==int(service_pid)==pid and latest["records"]==9 and old!=v and old["store_id"]!=v["store_id"],"probe_fresh_eligible_principal")
                first=now()
                answer=original(label0,old,pid)
                last=now()
                need(answer==dict(ok=False,reason="HOLD:r60_request_binding",authority=False,execution_permission=False),"actual_stale_request_not_refused:"+str(answer))
                put(out/("r53-"+mode),"r64-stale-wire.json",dict(old_request=old,old_request_sha256=pin(old),fresh_request=v,fresh_request_sha256=pin(v),eligible_reply_sha256=pin(latest),qualification_sha256=pin(latest["r59_qualification"]),probe_input_sha256=pin(probe),reply=answer,peer_pid=os.getpid(),peer_uid=os.geteuid(),service_pid=pid,first_ns=first,last_ns=last,**FLAGS))
                sent=True
            ans=original(label0,v,pid)
            if v.get("op")=="verify" and ans.get("ok") is True:latest=ans
            elif v.get("op")=="commit" and ans.get("ok") is True:latest=None
            return ans
        m.request=traced;return m
    r60.mod=mod
    r60.worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head)
    need(sent,"actual_stale_probe_missing")
def run(root,out,mode,uid,gid,home,head):
    mod=load(root/D/R63_SOURCE,R63_BLOB,"r63_fixed_run_contract")
    bound,need,process_start,now,read,boot,old_inventory,events,put,pin=mod.bound,mod.need,mod.process_start,mod.now,mod.read,mod.boot,mod.old_inventory,mod.events,mod.put,mod.pin
    R62_SOURCE,R62_BLOB,R60_SOURCE,R60_BLOB,MODES,FLAGS=mod.R62_SOURCE,mod.R62_BLOB,mod.R60_SOURCE,mod.R60_BLOB,mod.MODES,mod.FLAGS
    binding=read(out/"r64-binding.json")
    need(binding["canonical_main"]==MAIN64 and binding["canonical_tree"]==TREE64 and binding["root"]==str(root) and binding["verification_head"]==head,"R64_root_binding")
    out=out/"replay"
    need(os.geteuid()==0 and uid>0 and gid>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"R63_mode")
    need(len(head)==40 and all(x in "0123456789abcdef" for x in head),"R63_head")
    os.environ["GITHUB_SHA"]=head
    old=bound(root/D/R62_SOURCE,R62_BLOB,"r62_fixed_run")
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
    # Only the exact old request is supplied to the fresh worker as a
    # rejection probe. No old store, reservation, contract or qualification
    # is restored into the fresh service. The service dispatch is unchanged.
    probe=new/("r64-probe-input-"+mode+".json")
    put(probe,dict(request=cut["request"],request_sha256=pin(cut["request"]),seal_sha256=pin(seal)))
    probe.chmod(0o444)
    measure_fresh(fresh,root,new,uid,gid,mode,home,sys.executable)
    after=old_inventory(crash,mode)
    need(after==before and process_start(sup)==st and boot()==seal["boot"],"old_export_or_supervisor_changed")
    c=read(new/("cgroup-"+mode+".json"));m=read(new/("r57-service-"+mode)/"meter.json")
    use=read(new/("r53-"+mode)/"r60-execution-use.json")
    need(c["root_identity"]["ppid"]==sup and c["result"]=="OBSERVED_RESEARCH_ONLY" and c["refusal"] is None and c["drained"] is True and c["exit_code"]==0 and m["service_exit"]==0,"fresh_native_worker_and_service")
    need(m["service_pid"] not in (d["old_service_pid"],d["new_service_pid"]) and use["request"]["store_id"]!=seal["old_store_id"] and pin(use["request"])!=seal["old_request_sha256"],"distinct_fresh_service_subject")
    need(0<m["supervisor_cpu_usec"]<=5000000 and 0<m["service_cpu_usec"]<=10000000 and 0<m["total_cpu_usec"]<=180000000 and 0<m["elapsed_ns"]<=240000000000,"fresh_resource_limits")
    put(out/("r63-continuity-"+mode+".json"),dict(schema="r63-crash-to-fresh-continuity-v1",seal_sha256=pin(seal),mode=mode,boot=boot(),supervisor_pid=sup,supervisor_start_ticks=st,after_ns=now(),fresh_service_pid=m["service_pid"],fresh_cgroup=c["cgroup"],fresh_request_sha256=pin(use["request"]),fresh_store_id=use["request"]["store_id"],old_export_unchanged=True,old_invocation_completed=False,fresh_invocation_separate=True,old_data_not_passed_to_fresh_invocation=False,old_request_passed_only_as_rejection_probe=True,old_store_or_qualification_restored=False,old_retry_performed=False,per_invocation_cpu_limit_usec=180000000,per_invocation_supervisor_limit_usec=5000000,two_metered_invocation_cpu_sum_usec=d["total_cpu_usec"]+m["total_cpu_usec"],sum_not_single_invocation_budget=True,**FLAGS))
    print("R64",mode,"old crash retained; new invocation completed after rejection probe; CPU",d["total_cpu_usec"],m["total_cpu_usec"],flush=True)
# The audit bodies below retain the formal R2 checks in the current canonical
# context. Their R60 protocol check is run on a declared baseline projection,
# never by replacing or silently rewriting a saved raw wire log.
def candidate_crash_audit(repo,root,out):
    canonical_check(root)
    mod=load(root/D/R62_SOURCE,R62_BLOB,"r62_candidate_audit")
    get_source,read,need,raw,pin,h,put,boot=mod.get_source,mod.read,mod.need,mod.raw,mod.pin,mod.h,mod.put,mod.boot
    R60,R59I,R6,R2_BOOT,R2_RUNNER,PARENT,MAIN,TREE,MODES,FLAGS=mod.R60,mod.R59I,mod.R6,mod.R2_BOOT,mod.R2_RUNNER,mod.PARENT,mod.MAIN,mod.TREE,mod.MODES,mod.FLAGS
    old=get_source(root,R60);i59=get_source(root,R59I);ds=old.deps(root,root);pol=old.fixed_policy(root)
    _,_,_,core=ds;_,pub,cust,ind,r,p,j,g,q,k,c=core
    staged=read(repo/R6/"r3-staged-verification-inputs.json")["files"];modes=read(repo/R6/"r4-staged-file-modes.json")["modes"]
    need(all(h((root/n).read_bytes())==v and stat.S_IMODE((root/n).stat().st_mode)==modes[n] for n,v in staged.items()),"staged_inputs_unchanged")
    projections={};stats={}
    for mode in MODES:
        d=read(out/("r62-"+mode+".json"));sd=out/("r62-old-service-"+mode);nd=out/("r62-new-service-"+mode);cut=read(sd/"r62-cut.json")
        journal=(sd/"r60-execution.jsonl").read_bytes();intent=json.loads(journal)
        need(journal==raw(intent) and intent==cut["intent"] and intent["schema"]=="r60-execution-journal-v1" and intent["seq"]==0 and intent["prev"]=="0"*64 and intent["kind"]=="INTENT_CONSUMED" and intent["sha256"]==pin({a:b for a,b in intent.items() if a!="sha256"}),"independent_intent")
        v,reply=cut["verify_request"],cut["verify_reply"];req=cut["request"];auth=reply["r59_qualification"]["subject"]
        need(req==old.execution_request(reply) and reply["records"]==9 and intent["payload"]["request_sha256"]==pin(req) and intent["payload"]["subject"]==auth and intent["payload"]["store_id"]==req["store_id"] and auth["service_pid"]==d["old_service_pid"] and auth["scope"]["boot_id"]==boot(),"independent_live_binding")
        gates=cut["gates"];need(len(gates)==2 and intent["payload"]["initial_qualification_sha256"]==pin(gates[0]) and all(x["subject"]==auth for x in gates),"independent_gate_binding")
        for x in [reply["r59_qualification"],*gates]:
            a=i59.inspect(ds,pol,d["old_anchor"],auth["head"],mode,v,reply,x,d["old_service_pid"],8);need(a["eligible"] is True,"independent_live_gate")
        need(gates[0]["clock_last"]["boot_after_ns"]<=gates[1]["clock_first"]["boot_before_ns"] and gates[1]["clock_last"]["boot_after_ns"]<=cut["read_start_ns"]<=cut["read_end_ns"],"independent_read_order")
        cp=(sd/"checkpoint.jsonl").read_bytes();st,snap=k.audit(r,p,j,g,q,req["store_id"],cp,bytes.fromhex(v["reservation"]),bytes.fromhex(v["qualification"]),req["expected"])
        need(st["next_seq"]==9 and st["latest"]==snap==reply["snapshot"] and len(cp.splitlines())==9 and cut["actual_read_result"]=={"bytes":len(cp),"sha256":h(cp)} and cut["object"]==intent["payload"]["object"] and cut["object"]["bytes"]==len(cp),"independent_checkpoint_read")
        need(cut["completion_written"] is False and cut["worker_reply_sent"] is False and not (out/("r53-"+mode)/"r60-execution-use.json").exists(),"independent_no_completion")
        ot=read(out/("r2-old-terminal-"+mode+".json"));nt=read(out/("r2-new-terminal-"+mode+".json"))
        need(ot["forced_cleanup"] is False and nt["forced_cleanup"] is False and ot["exit"]==-9 and nt["exit"]==0 and ot["service_pid"]==d["old_service_pid"] and nt["service_pid"]==d["new_service_pid"],"R2_actual_death_not_cleanup")
        need(d["old_service_exit"]==-9 and d["new_service_exit"]==0 and d["old_service_pid"]!=d["new_service_pid"] and d["cgroup"]["drained"] is True and d["cgroup"]["refusal"]=="WORKER_NONZERO","independent_service_lifecycle")
        for name,row in d["old_private_inventory"].items():need(h((sd/name).read_bytes())==row["sha256"],"old_bytes_retained")
        for name,row in d["new_private_inventory"].items():need(h((nd/name).read_bytes())==row["sha256"],"new_bytes_retained")
        newexec=[json.loads(l) for l in (nd/"r60-requests.jsonl").read_bytes().splitlines()]
        newverify=[json.loads(l) for l in (nd/"service.jsonl").read_bytes().splitlines()]
        need(len(newexec)==2 and len(newverify)==1 and all(x["request"]==req and x["reply"]["reason"]=="HOLD:r60_no_current_observation" for x in newexec) and newverify[0]["request_sha256"]==pin(v) and newverify[0]["reply"]["reason"]=="HOLD:r57_peer_binding","independent_restart_protocol")
        need(not any((nd/n).exists() for n in ("checkpoint.jsonl","binding.json","r60-execution.jsonl")) and d["client"]["private_uid_denials"]==[True,True],"independent_no_inherited_store")
        need(d["old_service_cpu_usec"]+d["new_service_cpu_usec"]<=10000000 and d["supervisor_cpu_usec"]<=5000000 and d["total_cpu_usec"]<=180000000 and d["elapsed_ns"]<=240000000000,"independent_budget")
        projections[mode]=dict(actual_read_before_crash=True,consumed_intent=True,completion_unconfirmed=True,worker_failed_closed=True,new_service_started=True,old_endpoint_refused=True,old_requests_refused=3,private_uid_denials=2,new_service_no_inherited_state=True,redispatch_performed=False,**FLAGS)
        stats[mode]={x:d[x] for x in ("old_service_cpu_usec","new_service_cpu_usec","supervisor_cpu_usec","total_cpu_usec","elapsed_ns")}
    need(projections["normal"]==projections["optimized"]==read(out/"r2-sandbox-audit.json")["projection"],"normal_optimized_and_sandbox_semantics")
    need(boot()!=R2_BOOT and os.environ["RUNNER_NAME"]!=R2_RUNNER,"final_independent_runner")
    prior=read(out/"r2-sandbox-audit.json")["mode_results"]
    for mode in MODES:
        cut=read(out/("r62-old-service-"+mode)/"r62-cut.json")
        need(cut["boot_id"]!=R2_BOOT and pin(cut["request"])!=prior[mode]["request_sha256"] and cut["intent"]["sha256"]!=prior[mode]["intent_sha256"] and cut["actual_read_result"]["sha256"]!=prior[mode]["read_sha256"],"fresh_not_replayed_bytes:"+mode)
    result=dict(status="R64_CRASH_REPLAY_PASS",canonical_main=MAIN64,canonical_tree=TREE64,historical_execution_main=MAIN,historical_execution_tree=TREE,parent_evidence=PARENT,parent_R61_members=11,parent_R6_members=419,prior_R1_failure_members=109,sandbox_R2_members=290,sandbox_projection_exact=True,distinct_runner_boot=True,fresh_request_intent_read_bytes=True,exact_dispatch_signature_bound=True,forced_cleanup_not_counted_as_injected_crash=True,actual_native_service_sigkills=2,actual_live_reads_before_crash=2,consumed_intents=2,completion_receipts=0,actual_new_service_starts=2,actual_old_request_refusals=6,actual_old_endpoint_refusals=2,actual_private_uid_denials=4,normal_optimized_semantics_exact=True,old_invocation_completion_unconfirmed=True,fresh_native_qualification_constructed=False,actual_new_native_operation_after_restart=False,redispatch_performed=False,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,candidate_live_crash_replay=True,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
def candidate_composition_audit(repo,fixed,root,out):
    canonical_check(root)
    mod=load(root/D/R63_SOURCE,R63_BLOB,"r63_candidate_audit")
    read,need,boot,bound,pin,old_inventory,h,events,module,put,raw=mod.read,mod.need,mod.boot,mod.bound,mod.pin,mod.old_inventory,mod.h,mod.events,mod.module,mod.put,mod.raw
    R1_RECEIPT,R62_SOURCE,R62_BLOB,R60_SOURCE,R60_BLOB,R60I_SOURCE,R60I_BLOB,R59I_SOURCE,MAIN,TREE,PARENT,MODES,FLAGS=mod.R1_RECEIPT,mod.R62_SOURCE,mod.R62_BLOB,mod.R60_SOURCE,mod.R60_BLOB,mod.R60I_SOURCE,mod.R60I_BLOB,mod.R59I_SOURCE,mod.MAIN,mod.TREE,mod.PARENT,mod.MODES,mod.FLAGS
    fa=read(out/"r63-r1-failure-audit.json")
    need(fa["archive_members"]==148 and fa["receipt_blob"]==R1_RECEIPT and fa["prior_boot"]!=boot() and fa["prior_runner"]!=os.environ["RUNNER_NAME"] and fa["exact_git_bytes"] is True and fa["monitoring_unchanged"] is True and fa["resource_limits_unchanged"] is True,"R63_R1_failure_revalidated")
    parent=read(out/"r63-parent-audit.json")
    need(parent["R62_independent_members"]==291 and parent["prior_boot"]!=boot() and parent["prior_runner"]!=os.environ["RUNNER_NAME"],"R63_parent_revalidated")
    candidate_crash_audit(fixed,root,out/"crash")
    # The subordinate replay is independent of the prior R62 Sandbox. It is
    # not independent certification of this new R63 composition.
    cr=read(out/"crash/result.json")
    need(cr["status"]=="R64_CRASH_REPLAY_PASS" and cr["actual_native_service_sigkills"]==2 and cr["completion_receipts"]==0 and cr["fresh_native_qualification_constructed"] is False,"R62_replay_scope")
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
    canonical_check(root)
    result=dict(status="R64_BASELINE_PROJECTION_PASS",canonical_main=MAIN64,canonical_tree=TREE64,historical_execution_main=MAIN,historical_execution_tree=TREE,parent_evidence=PARENT,parent_R62_members=291,prior_R63_R1_failure_members=148,prior_failed_runner_distinct=True,monitoring_unchanged=True,actual_old_service_sigkills=2,actual_new_qualified_native_invocations=2,actual_new_completed_operations=2,actual_new_worker_post_reobservations=2,old_completion_receipts=0,actual_old_empty_service_request_refusals=6,actual_fresh_R60_protocol_refusals=16,additional_fresh_R60_fixture_refusals=20,offline_old_request_fresh_context_refusals=2,same_supervisor_generation=True,old_exported_evidence_unchanged=True,old_original_private_directory_retention_certified=False,old_retry_performed=False,new_invocation_resource_policy_unchanged=True,two_metered_invocations_not_single_budget=True,global_cycle_budget_certified=False,actual_stale_request_at_qualified_new_service_tested=False,normal_optimized_semantics_exact=True,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
def candidate_oracle(p,root,head,expected_boot):
    mod=load(root/D/R63I_SOURCE,R63I_BLOB,"r63_candidate_oracle")
    read,fixed,need,chain,raw,pin,h,budget=mod.read,mod.fixed,mod.need,mod.chain,mod.raw,mod.pin,mod.h,mod.budget
    I60_SOURCE,I60_BLOB,MODES,FLAGS=mod.I60_SOURCE,mod.I60_BLOB,mod.MODES,mod.FLAGS
    result=read(p/"result.json");oracle=fixed(root/D/I60_SOURCE,I60_BLOB,"independent_protocol_oracle")
    need(result["status"]=="R64_BASELINE_PROJECTION_PASS" and result["independent_runner_certified"] is False and result["old_completion_receipts"]==0 and result["actual_old_service_sigkills"]==result["actual_new_qualified_native_invocations"]==result["actual_new_completed_operations"]==result["actual_new_worker_post_reobservations"]==2,"replay_scope")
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
        need(link["old_invocation_completed"] is False and link["old_retry_performed"] is False and link["old_export_unchanged"] is True and link["old_data_not_passed_to_fresh_invocation"] is False and link["old_request_passed_only_as_rejection_probe"] is True and link["old_store_or_qualification_restored"] is False,"no_old_promotion")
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
def audit_wire(live,projected,mode):
    c=live/"crash";n=live/"fresh";p=projected/"fresh";sd=n/("r57-service-"+mode);wd=n/("r53-"+mode)
    cut=read(c/("r62-old-service-"+mode)/"r62-cut.json");seal=read(live/("r63-sealed-old-"+mode+".json"))
    input0=read(n/("r64-probe-input-"+mode+".json"));wire=read(wd/"r64-stale-wire.json");use=read(wd/"r60-execution-use.json");reply=read(wd/"checkpoint-08.json")["verify"]
    auth=reply["r59_qualification"]["subject"];old=cut["request"];fresh=use["request"];ans=dict(ok=False,reason="HOLD:r60_request_binding",authority=False,execution_permission=False)
    need(input0==dict(request=old,request_sha256=pin(old),seal_sha256=pin(seal)) and wire["probe_input_sha256"]==pin(input0) and seal["old_request_sha256"]==pin(old),"wire_old_identity")
    need(wire["old_request"]==old and wire["old_request_sha256"]==pin(old) and wire["fresh_request"]==fresh and wire["fresh_request_sha256"]==pin(fresh) and wire["reply"]==ans and old!=fresh and old["store_id"]!=fresh["store_id"],"wire_request_binding")
    need(reply["r59_qualification"]["scoped_research_operation_eligible"] is True and reply["records"]==9 and wire["eligible_reply_sha256"]==pin(reply) and wire["qualification_sha256"]==pin(reply["r59_qualification"]) and wire["peer_pid"]==auth["peer_pid"] and wire["peer_uid"]==auth["peer_uid"] and wire["service_pid"]==auth["service_pid"],"wire_eligible_context")
    done=use["reply"]["execution"];intent=use["reply"]["intent"]
    need(reply["r59_qualification"]["clock_last"]["boot_after_ns"]<=wire["first_ns"]<=wire["last_ns"]<=done["payload"]["initial"]["clock_first"]["boot_before_ns"],"probe_before_new_intent")
    log=(sd/"r60-requests.jsonl").read_bytes();rows=[json.loads(l) for l in log.splitlines()]
    need(len(rows)==10 and log==b"".join(raw(x) for x in rows) and all(x["seq"]==i and x["request_sha256"]==pin(x["request"]) and x["peer_pid"]==auth["peer_pid"] and x["peer_uid"]==auth["peer_uid"] for i,x in enumerate(rows)),"raw_wire_domain")
    need(rows[5]==dict(seq=5,request=old,request_sha256=pin(old),peer_pid=auth["peer_pid"],peer_uid=auth["peer_uid"],reply=ans) and rows[6]["request"]==fresh and rows[6]["reply"]==use["reply"] and sum(x["request"]==old for x in rows)==1,"exact_probe_wire_position")
    journal=(sd/"r60-execution.jsonl").read_bytes()
    need(journal==raw(intent)+raw(done) and intent["kind"]=="INTENT_CONSUMED" and done["kind"]=="COMPLETED" and intent["payload"]["request_sha256"]==pin(fresh) and done["payload"]["request_sha256"]==pin(fresh) and done["payload"]["intent_sha256"]==intent["sha256"],"only_fresh_intent_and_completion")
    oldjournal=(c/("r62-old-service-"+mode)/"r60-execution.jsonl").read_bytes()
    need(oldjournal==raw(cut["intent"]) and cut["completion_written"] is False,"old_not_completed")
    projected_bytes=b"".join(raw(dict(x,seq=i)) for i,x in enumerate(rows[:5]+rows[6:]))
    (p/("r57-service-"+mode)/"r60-requests.jsonl").write_bytes(projected_bytes)
    need((sd/"r60-requests.jsonl").read_bytes()==log,"raw_log_unchanged")
    return dict(mode=mode,raw_request_log_sha256=h(log),baseline_projection_sha256=h(projected_bytes),raw_rows=10,baseline_rows=9,removed_probe_row=5,old_request_sha256=pin(old),fresh_request_sha256=pin(fresh),old_intent_sha256=cut["intent"]["sha256"],fresh_intent_sha256=intent["sha256"],fresh_completion_sha256=done["sha256"],fresh_worker_pid=auth["peer_pid"],fresh_service_pid=auth["service_pid"],actual_refusal=ans["reason"],probe_before_new_intent=True,actual_new_completion=True,old_completion_unconfirmed=True,**FLAGS)
def finish(repo,f62,root,out):
    canonical_check(root);fixtures(root,out)
    for label in ("normal-before","normal-after","optimized-before","optimized-after"):
        b=read(out/("r64-boundary-"+label+".json"));need(b["root"]==str(root) and b["canonical_main"]==MAIN64 and b["canonical_tree"]==TREE64 and b["verification_head"]==os.environ["GITHUB_SHA"],"boundary:"+label)
    live=out/"replay"
    with tempfile.TemporaryDirectory(prefix="r64-baseline-projection-") as t:
        p=Path(t)/"replay";shutil.copytree(live,p)
        rows={m:audit_wire(live,p,m) for m in MODES}
        candidate_composition_audit(repo,f62,root,p)
        baseline=read(p/"result.json")
        oracle=candidate_oracle(p,root,os.environ["GITHUB_SHA"],boot())
        prior=read(repo/FORMAL_EVIDENCE/"replay/result.json")
        need(baseline["projection"]==prior["projection"] and baseline["normal_optimized_semantics_exact"] is True,"baseline_projection_semantics")
        put(out,"r64-baseline-projected-audit.json",baseline);put(out,"r64-baseline-independent-oracle.json",oracle);put(out,"r64-wire-audit.json",rows)
    canonical_check(root);fixtures(root,out)
    for m,x in rows.items():
        need(h((live/"fresh"/("r57-service-"+m)/"r60-requests.jsonl").read_bytes())==x["raw_request_log_sha256"],"raw_log_retained")
    put(out,"result.json",dict(status="R64_R1_LIVE_STALE_REQUEST_REJECTION_SANDBOX_PASS",canonical_main=MAIN64,canonical_tree=TREE64,formal_evidence=PARENT,actual_old_service_sigkills=2,actual_stale_request_at_qualified_new_service_tested=True,actual_stale_requests_at_qualified_new_service_refused=2,actual_new_completed_operations=2,actual_new_worker_post_reobservations=2,old_completion_receipts=0,actual_fresh_protocol_refusals_including_probe=18,old_request_probe_not_old_retry=True,old_store_or_qualification_restored=False,raw_wire_logs_retained=True,baseline_projection_explicit=True,canonical_service_dispatch_unchanged=True,normal_optimized_semantics_exact=True,global_cycle_budget_certified=False,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,mode_stats=baseline["mode_stats"],wire_audit=rows,**FLAGS))
    print(raw(read(out/"result.json")).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4])
    elif op=="run":run(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4],int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="worker":worker(*(Path(x).resolve() for x in sys.argv[2:5]),*sys.argv[5:]) 
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
