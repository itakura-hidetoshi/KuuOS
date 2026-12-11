"""R61-R63 formal preparation R2, actual candidate-root live reexecution.
Historical fixed checkouts are used only to authenticate prior evidence and
stage pinned verification inputs. Candidate execution loads unchanged R63,
R62 and R60 bytes from the exact R1 candidate. The three candidate audit
functions below retain the historical verifier checks with explicit new
candidate identity and result domains; no historical source is edited and
no historical root is relabeled. No production activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,stat,subprocess,sys,tempfile,zipfile
from pathlib import Path,PurePosixPath
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="826f6bd1870cf03a0296bb840edc1a231a80c292"
PARENT_TREE="7882904d9f5093310c67d1f32f35358a22226299"
BASE="1ed442fbe647f3b99f1e81e2ded643d5a92f710e"
BASE_TREE="620c7e78b0e7650a23121411b39b963593bc7934"
CANDIDATE="2b55074611f0b5bc300714f33975c9033892435c"
CTREE="eb12826b3ea259e30d17fd4135be8b514cb11166"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json"
MBLOB="84a9e4fc6f698887747a588270c00fc7e2b7385c"
MSHA="a31c9aafd82514963b4fe9be88701d6b15f10602a155d30ec6cd8b56b1f16b7d"
R1=E+"central-core-native-r63-formal-preparation-r1-48899644474-1/"
R1_RECEIPT="edcdbc2717ba9cbe495c998364e10a9ccef13ad9"
R1_ZIP="569a25bb70e3aadf50fddb8475c13a5ce9f72cb72790b30b4a98f03b67cb6473"
R63I=E+"central-core-native-r21-r63-r2-independent-48897846196-1/"
R63I_HEAD="a33c90ef43e718036f6734eaab7c1c336b3d37fc"
R63I_RECEIPT="3565b389380c89290a621c6482b2c951f08e54df"
R63I_ZIP="d73cc824035ab9408cda3e9c8985cda447147123fdafa9f0c7900031ff931f5b"
R63I_BOOT="9378c2d5-4eb4-48ae-ac3c-5019be40e2bc"
R63I_RUNNER="GitHub Actions 1000448627"
OLD_MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
OLD_TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
F63="3f9b5f656eb838cc17f09e5a498a2c393de010d3"
F63I="8490bda5a8bdb63ece3aa658c3ebdb6fa90d78ea"
F62="a69d5c42a59aec1c63787396605481f1bf78d378"
HIST="dae017a705a8edb3587db5dca916a91a24714855"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R63_SOURCE="r63_fresh_native_invocation_after_crash_r2.py"
R63_BLOB="306cc0cd28934610cff9faed01e11d23fb5c0a49"
R63I_SOURCE="r63_fresh_native_invocation_after_crash_independent.py"
R63I_BLOB="7539a8c899500b94be9cd65781b3c3a3958c6f73"
R1_SOURCE="prepare_central_core_native_r63_formal_candidate_r1.py"
R1_SOURCE_BLOB="57e7203d285ae5d0290699c1910d23d22bc55fcb"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,x):
    with (out/n).open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*a,env=None,data=None):return subprocess.check_output(["git","-C",str(p),*a],env=env,input=data)
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source_blob:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def candidate_check(root):
    need(rev(root,"HEAD")==CANDIDATE and rev(root,"HEAD^{tree}")==CTREE and not git(root,"diff","--name-only","HEAD","--"),"candidate_identity")
    mb=(root/MANIFEST).read_bytes();m=json.loads(mb)
    need(blob(mb)==MBLOB and h(mb)==MSHA and m["base"]==BASE and len(m["source_members"])==9,"candidate_manifest")
    for n,v in m["source_members"].items():
        b=(root/n).read_bytes()
        need(blob(b)==v["git_blob"]==rev(root,"HEAD:"+n) and h(b)==v["sha256"],"candidate_source:"+n)
    return m
def fixture_check(root,inputs):
    rows=read(inputs/"candidate-fixture-inventory.json")
    need(len(rows)==17416,"fixture_domain")
    for n,v in rows.items():
        p=root/n
        need(p.is_file() and not p.is_symlink() and h(p.read_bytes())==v["sha256"] and stat.S_IMODE(p.stat().st_mode)==v["mode"],"candidate_fixture:"+n)
    return rows
def stage(repo,f63i,f63,f62,oldroot,historical,root,out,*zips):
    need(len(zips)==9 and rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,BASE+"^{tree}")==BASE_TREE,"parent_identity")
    need(rev(f63i,"HEAD")==F63I and rev(f63,"HEAD")==F63 and rev(f62,"HEAD")==F62 and rev(oldroot,"HEAD")==OLD_MAIN and rev(oldroot,"HEAD^{tree}")==OLD_TREE and rev(historical,"HEAD")==HIST,"historical_roots")
    need(boot()!=R63I_BOOT and os.environ["RUNNER_NAME"]!=R63I_RUNNER,"distinct_formal_runner")
    a61,a6,a1,a2,ai,a63,asandbox,aind,aformal=zips
    arc=load(f62/D/R62_SOURCE,R62_BLOB,"r62_archive")
    prior=arc.archive(repo,aind,R63I,R63I_HEAD,R63I_RECEIPT,R63I_ZIP,638)
    r1=arc.archive(repo,aformal,R1,PARENT,R1_RECEIPT,R1_ZIP,5)
    need(prior["status"]=="R63_R2_FRESH_NATIVE_INVOCATION_AFTER_CRASH_INDEPENDENT_PASS" and prior["independent_runner_certified"] is True and prior["independent_boot"]==R63I_BOOT and prior["runner"]==R63I_RUNNER and prior["actual_new_completed_operations"]==2 and prior["old_completion_receipts"]==0,"R63_independent_scope")
    need(r1["status"]=="R63_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS" and r1["candidate_commit"]==CANDIDATE and r1["candidate_tree"]==CTREE and r1["candidate_manifest_blob"]==MBLOB and r1["candidate_manifest_sha256"]==MSHA and r1["source_review_certified"] is True and r1["candidate_live_reexecution_certified"] is False and r1["current_base_matches"] is True,"R1_scope")
    review=load(repo/D/R1_SOURCE,R1_SOURCE_BLOB,"r1_tree_oracle")
    mb=(repo/R1/"candidate-manifest.json").read_bytes();m=json.loads(mb)
    need(blob(mb)==MBLOB and h(mb)==MSHA,"R1_manifest")
    adds={n:v["git_blob"] for n,v in m["source_members"].items()}
    need(len(adds)==9 and all(blob((repo/n).read_bytes())==v for n,v in adds.items()),"R1_source_domain")
    oid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()
    need(oid==MBLOB and review.tree(repo,BASE,{**adds,MANIFEST:oid})==CTREE,"exact_candidate_tree")
    diff=git(repo,"diff","--no-renames","--name-status",BASE,CTREE).decode().splitlines()
    need(len(diff)==10 and set(diff)=={"A\t"+p for p in (*adds,MANIFEST)},"candidate_delta")
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-12T00:00:00Z","GIT_COMMITTER_DATE":"2026-12-12T00:00:00Z"}
    commit=git(repo,"commit-tree",CTREE,"-p",BASE,"-m","R61-R63 fixed formal source-review candidate",env=env).decode().strip()
    need(commit==CANDIDATE,"exact_candidate_commit")
    git(repo,"worktree","add","--detach",str(root),commit)
    candidate_check(root);need(review.retained(root,"HEAD")==m["retained_prior_source_members"],"retained_sources")
    # Historical stage validates all pinned archives and installs the original
    # R60 inputs without changing its historical checkout identity.
    independent=load(root/D/R63I_SOURCE,R63I_BLOB,"r63_historical_stage")
    independent.stage(f63i,f63,f62,oldroot,historical,out,a61,a6,a1,a2,ai,a63,asandbox)
    staged=read(f62/arc.R6/"r3-staged-verification-inputs.json")["files"]
    modes=read(f62/arc.R6/"r4-staged-file-modes.json")["modes"]
    need(len(staged)==17416 and set(staged)==set(modes),"historical_fixture_domain")
    rows={}
    for n,digest in sorted(staged.items()):
        q=PurePosixPath(n);need(not q.is_absolute() and ".." not in q.parts and q.as_posix()==n,"fixture_path")
        src=oldroot/n;dst=root/n;mode=modes[n];data=src.read_bytes()
        need(src.is_file() and not src.is_symlink() and h(data)==digest and stat.S_IMODE(src.stat().st_mode)==mode and mode&0o400 and not mode&0o7002,"fixture_source:"+n)
        need(not dst.is_symlink(),"candidate_fixture_symlink")
        if dst.exists():need(dst.is_file() and dst.read_bytes()==data and stat.S_IMODE(dst.stat().st_mode)==mode,"fixture_collision:"+n)
        else:
            dst.parent.mkdir(parents=True,exist_ok=True)
            with dst.open("xb") as f:f.write(data)
            dst.chmod(mode)
        rows[n]=dict(sha256=digest,mode=mode)
    put(out,"candidate-fixture-inventory.json",rows);fixture_check(root,out);candidate_check(root)
    put(out,"candidate-binding.json",dict(candidate_commit=CANDIDATE,candidate_tree=CTREE,base=BASE,manifest_blob=MBLOB,root=str(root),historical_reference_root=str(oldroot),historical_reference_head=OLD_MAIN,verification_head=os.environ["GITHUB_SHA"],R1_archive_members=5,R63_independent_members=638,source_members=9,retained_sources=167,fixture_members=17416,**FLAGS))
def boundary(root,out,label):
    m=candidate_check(root);fixture_check(root,out);b=read(out/"candidate-binding.json")
    need(b["root"]==str(root) and b["verification_head"]==os.environ["GITHUB_SHA"],"candidate_boundary")
    put(out,"candidate-boundary-"+label+".json",dict(label=label,candidate_commit=CANDIDATE,candidate_tree=CTREE,root=str(root),entrypoint=str(root/D/R63_SOURCE),native_root=str(root),code_root=str(root),verification_head=os.environ["GITHUB_SHA"],source_members=len(m["source_members"]),fixture_members=17416,**FLAGS))
def run(root,out,mode,uid,gid,home,head):
    # No Git command as root. The nonroot boundary pins the worktree and
    # the certified R63 entrypoint independently binds R62 and R60 bytes.
    b=read(out/"candidate-binding.json")
    need(b["root"]==str(root) and b["candidate_commit"]==CANDIDATE and b["verification_head"]==head and blob((root/MANIFEST).read_bytes())==MBLOB,"candidate_run_binding")
    r63=load(root/D/R63_SOURCE,R63_BLOB,"r63_candidate_live")
    r63.run(root,root,out/"replay",mode,uid,gid,home,head)
# The following audit bodies are append-only candidate-context adaptations of
# the fixed R62, R63 and independent R63 verifiers. Historical identities are
# checked in stage, and candidate identity is checked separately here.
def candidate_crash_audit(repo,root,out):
    candidate_check(root)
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
    result=dict(status="R62_CANDIDATE_LIVE_CRASH_REPLAY_PASS",candidate_base=BASE,candidate_commit=CANDIDATE,candidate_tree=CTREE,historical_execution_main=MAIN,historical_execution_tree=TREE,parent_evidence=PARENT,parent_R61_members=11,parent_R6_members=419,prior_R1_failure_members=109,sandbox_R2_members=290,sandbox_projection_exact=True,distinct_runner_boot=True,fresh_request_intent_read_bytes=True,exact_dispatch_signature_bound=True,forced_cleanup_not_counted_as_injected_crash=True,actual_native_service_sigkills=2,actual_live_reads_before_crash=2,consumed_intents=2,completion_receipts=0,actual_new_service_starts=2,actual_old_request_refusals=6,actual_old_endpoint_refusals=2,actual_private_uid_denials=4,normal_optimized_semantics_exact=True,old_invocation_completion_unconfirmed=True,fresh_native_qualification_constructed=False,actual_new_native_operation_after_restart=False,redispatch_performed=False,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,candidate_live_crash_replay=True,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
def candidate_composition_audit(repo,fixed,root,out):
    candidate_check(root)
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
    need(cr["status"]=="R62_CANDIDATE_LIVE_CRASH_REPLAY_PASS" and cr["actual_native_service_sigkills"]==2 and cr["completion_receipts"]==0 and cr["fresh_native_qualification_constructed"] is False,"R62_replay_scope")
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
    candidate_check(root)
    result=dict(status="R63_CANDIDATE_FRESH_NATIVE_INVOCATION_AFTER_CRASH_PASS",candidate_base=BASE,candidate_commit=CANDIDATE,candidate_tree=CTREE,historical_execution_main=MAIN,historical_execution_tree=TREE,parent_evidence=PARENT,parent_R62_members=291,prior_R63_R1_failure_members=148,prior_failed_runner_distinct=True,monitoring_unchanged=True,actual_old_service_sigkills=2,actual_new_qualified_native_invocations=2,actual_new_completed_operations=2,actual_new_worker_post_reobservations=2,old_completion_receipts=0,actual_old_empty_service_request_refusals=6,actual_fresh_R60_protocol_refusals=16,additional_fresh_R60_fixture_refusals=20,offline_old_request_fresh_context_refusals=2,same_supervisor_generation=True,old_exported_evidence_unchanged=True,old_original_private_directory_retention_certified=False,old_retry_performed=False,new_invocation_resource_policy_unchanged=True,two_metered_invocations_not_single_budget=True,global_cycle_budget_certified=False,actual_stale_request_at_qualified_new_service_tested=False,normal_optimized_semantics_exact=True,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=False,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
def candidate_oracle(p,root,head,expected_boot):
    mod=load(root/D/R63I_SOURCE,R63I_BLOB,"r63_candidate_oracle")
    read,fixed,need,chain,raw,pin,h,budget=mod.read,mod.fixed,mod.need,mod.chain,mod.raw,mod.pin,mod.h,mod.budget
    I60_SOURCE,I60_BLOB,MODES,FLAGS=mod.I60_SOURCE,mod.I60_BLOB,mod.MODES,mod.FLAGS
    result=read(p/"result.json");oracle=fixed(root/D/I60_SOURCE,I60_BLOB,"independent_protocol_oracle")
    need(result["status"]=="R63_CANDIDATE_FRESH_NATIVE_INVOCATION_AFTER_CRASH_PASS" and result["independent_runner_certified"] is False and result["old_completion_receipts"]==0 and result["actual_old_service_sigkills"]==result["actual_new_qualified_native_invocations"]==result["actual_new_completed_operations"]==result["actual_new_worker_post_reobservations"]==2,"replay_scope")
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
def finish(repo,f62,root,out):
    m=candidate_check(root);fixture_check(root,out)
    review=load(repo/D/R1_SOURCE,R1_SOURCE_BLOB,"r1_final_tree_oracle")
    need(review.retained(root,"HEAD")==m["retained_prior_source_members"],"retained_sources_final")
    for label in ("normal-before","normal-after","optimized-before","optimized-after"):
        v=read(out/("candidate-boundary-"+label+".json"))
        need(v["candidate_commit"]==CANDIDATE and v["candidate_tree"]==CTREE and v["code_root"]==v["native_root"]==str(root) and v["verification_head"]==os.environ["GITHUB_SHA"],"candidate_boundary:"+label)
    candidate_composition_audit(repo,f62,root,out/"replay")
    prior=read(repo/R63I/"result.json");live=read(out/"replay/result.json")
    oracle=candidate_oracle(out/"replay",root,os.environ["GITHUB_SHA"],boot())
    need(live["projection"]==prior["projection"] and live["normal_optimized_semantics_exact"] is True and prior["independent_runner_certified"] is True and boot()!=R63I_BOOT and os.environ["RUNNER_NAME"]!=R63I_RUNNER,"independent_projection")
    for mode in ("normal","optimized"):
        old=prior["mode_stats"][mode];new=live["mode_stats"][mode]
        need(all(old[k]!=new[k] for k in ("old_intent_sha256","new_intent_sha256","new_receipt_sha256","new_request_sha256")) and old["new_result"]["sha256"]!=new["new_result"]["sha256"],"fresh_not_historical:"+mode)
    put(out,"candidate-independent-oracle.json",oracle);candidate_check(root);fixture_check(root,out)
    put(out,"result.json",dict(status="R63_FORMAL_PREPARATION_R2_CANDIDATE_LIVE_REEXECUTION_PASS",base=BASE,base_tree=BASE_TREE,candidate_commit=CANDIDATE,candidate_tree=CTREE,candidate_manifest_blob=MBLOB,candidate_manifest_sha256=MSHA,source_additions=9,manifest_additions=1,replacements=0,deletions=0,retained_prior_sources=167,staged_verification_inputs=17416,actual_candidate_source_and_native_root=True,historical_reference_only=True,actual_old_service_sigkills=2,actual_new_completed_operations=2,actual_new_worker_post_reobservations=2,old_completion_receipts=0,actual_old_empty_service_request_refusals=6,actual_fresh_R60_protocol_refusals=16,offline_old_request_fresh_context_refusals=2,additional_fixture_refusals=26,independent_projection_exact=True,mode_stats=live["mode_stats"],fresh_boot=boot(),fresh_runner=os.environ["RUNNER_NAME"],candidate_live_reexecution_certified=True,formal_candidate_ready_for_governance_review=True,governance_certified=False,global_cycle_budget_certified=False,actual_stale_request_at_qualified_new_service_tested=False,**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4])
    elif op=="run":run(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4],int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
