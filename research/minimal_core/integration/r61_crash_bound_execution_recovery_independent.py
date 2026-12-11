"""R61 R1 distinct-runner independent process-crash recovery certification.
Revalidate actual R6 and R61 Sandbox bytes, replay fixed R61 source unchanged,
rederive classifications independently, and test post-crash rollback and context
substitution. Historical payloads confer no current operation authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,shutil,stat,subprocess,sys,tempfile,zipfile
from pathlib import Path,PurePosixPath
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
P=E+"central-core-native-r21-r61-r1-48881046221-1/"
P6=E+"central-core-native-r60-formal-preparation-r6-48873268075-1/"
PARENT="653d1355fcc1dc7beaedac5ea0c50ea6835d9483"
PARENT_TREE="e510c8c7f0d518fa3b3c5988e2252f0ad7789241"
TESTED="b4bc64815afcd576915b55d800ef32a3b526c361"
MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
R6_HEAD="2192eadbd74381f99d5b74d6e2cc3d615c47d3c1"
ZIP="03069f099329c0f95128188cfb30a6227f2172d5d40d4e2ba40e79a44fc5bf1a"
ZIP6="90801cc16eb951046b5cc15962cb87841aca6d9154919d6b8b7b3b08468af8c2"
RECEIPT="5e456b5c85d1d3b4e3571b64166787db3258569a"
RECEIPT6="3b44bcc6a0c243868755896ba8301e4921be5ef1"
CORE="r61_crash_bound_execution_recovery.py"
SANDBOX="r61_crash_bound_execution_recovery_sandbox.py"
MODES=("normal","optimized")
FLAGS=("authority","execution_permission","production_activation","retry_permitted","redispatch_performed","fresh_native_qualification_constructed","completion_of_interrupted_invocation_certified","cross_supervisor_rollback_protection_certified","power_loss_durability_certified","global_exactly_once_proved")
EXPECTED={
"before_intent":(0,-9,"NO_DURABLE_INTENT_OBSERVED","MISSING_JOURNAL_NOT_RETRY_PERMISSION"),
"torn_intent":(0,-9,"HOLD_TORN_INTENT","PARTIAL_OR_EMPTY_JOURNAL"),
"after_intent":(1,-9,"HOLD_CONSUMED_INDETERMINATE","INTENT_WITHOUT_COMPLETION"),
"after_read":(1,-9,"HOLD_CONSUMED_INDETERMINATE","INTENT_WITHOUT_COMPLETION"),
"torn_completion":(1,-9,"HOLD_TORN_COMPLETION","PARTIAL_COMPLETION_BYTES"),
"after_completion":(2,-9,"HISTORICAL_COMPLETION_RETAINED","EXACT_CERTIFIED_HISTORICAL_BYTES_ONLY"),
"after_obstruction":(1,-9,"HOLD_EXPLICIT_OBSTRUCTION","CONSUMED_OBSTRUCTION"),
"clean_exit":(2,0,"HISTORICAL_COMPLETION_RETAINED","EXACT_CERTIFIED_HISTORICAL_BYTES_ONLY")}
NEG={
"deleted_consumed":(1,"HOLD_EVIDENCE_BOUNDARY","CONSUMED_FLOOR_ROLLBACK"),
"rollback_completion":(2,"HOLD_EVIDENCE_BOUNDARY","COMPLETION_FLOOR_ROLLBACK"),
"empty_journal":(0,"HOLD_TORN_INTENT","PARTIAL_OR_EMPTY_JOURNAL"),
"foreign_mode":(0,"HOLD_DIVERGENT_JOURNAL","UNRECOGNIZED_INTENT"),
"trailing_bytes":(2,"HOLD_DIVERGENT_JOURNAL","UNRECOGNIZED_SUFFIX"),
"rehashed_completion":(1,"HOLD_DIVERGENT_JOURNAL","UNRECOGNIZED_SUFFIX"),
"changed_checkpoint":(0,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_INPUT_BYTES"),
"symlink_journal":(0,"HOLD_EVIDENCE_BOUNDARY","OSError"),
"hardlink_journal":(0,"HOLD_EVIDENCE_BOUNDARY","MEMBER_IDENTITY:r60-execution.jsonl"),
"changed_mode":(0,"HOLD_EVIDENCE_BOUNDARY","MEMBER_IDENTITY:r60-execution.jsonl"),
"changed_anchor":(0,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_PIN")}
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x))
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def mod(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def sandbox(repo):return mod(repo/D/SANDBOX,"r61_fixed_sandbox")
def fixed_sources(repo,root):
    need(rev(root,"HEAD")==MAIN and rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"canonical_identity")
    for n,oid in ((CORE,"312cef070a2c7c08b77af73bd1d6ecc6bb71b775"),(SANDBOX,"48cfab7b49681afe650a02bdd413a4f191497c59")):
        b=(repo/D/n).read_bytes()
        need(blob(b)==oid and rev(repo,TESTED+":"+D+n)==oid and b==git(repo,"show",TESTED+":"+D+n),"fixed_R61_source:"+n)
    sandbox(repo).sources(root)
def archive_check(repo,archive,path,commit,receipt_blob,zip_sha,count):
    d=repo/path;rb=(d/"receipt.json").read_bytes()
    need(blob(rb)==receipt_blob and rb==git(repo,"show",commit+":"+path+"receipt.json"),"receipt_binding:"+path)
    r=json.loads(rb);need(h(archive.read_bytes())==zip_sha,"archive_sha:"+path)
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and set(ns)==set(r["files"]) and z.testzip() is None,"archive_domain:"+path)
        for n in ns:
            p=PurePosixPath(n)
            need(n not in ("",".") and not p.is_absolute() and ".." not in p.parts and p.as_posix()==n,"archive_path")
            b=z.read(n)
            need(h(b)==r["files"][n] and b==(d/n).read_bytes() and blob(b)==rev(repo,commit+":"+path+n),"archive_member:"+n)
    return r
def check_recovery(x,floor,status,reason,completion):
    a,b=x["first"],x["second"]
    need(x["input_unchanged"] is True and a["recovery_pid"]!=b["recovery_pid"],"independent_process_pair")
    need({k:v for k,v in a.items() if k!="recovery_pid"}=={k:v for k,v in b.items() if k!="recovery_pid"},"independent_idempotence")
    for v in (a,b):
        need(v["status"]==status and v["reason"]==reason and v["observed_floor_records"]==floor and all(v[k] is False for k in FLAGS) and v["current_native_execution_eligibility"]=="HOLD" and v["process_crash_scope_only"] is True,"independent_recovery_scope:"+status)
        need(v["historical_completion"]==completion,"independent_historical_completion")
    return [floor,status,reason,completion is not None]
def oracle(repo,root,out,mode,expected_boot):
    sb=sandbox(repo);_,ref,cp=sb.input_data(repo,root,mode,out)
    v=read(out/("r61-"+mode+".json"))
    need(v["boot_id"]==expected_boot and v["mode"]==mode and v["actual_writer_sigkills"]==7 and v["clean_writer_exits"]==1 and v["actual_private_uid_denials"]==1 and v["negative_cases"]==11 and v["recovery_processes"]==38 and v["historical_payloads_only"] is True and v["actual_live_native_service_restart_certified"] is False and v["authority"] is False and v["execution_permission"] is False,"independent_mode_scope")
    completion={"receipt_sha256":ref["completion"]["sha256"],"result":ref["completion"]["payload"]["result"],"source_mode":mode}
    expected_digest={"bytes":len(cp),"sha256":h(cp)}
    rows={};pids=set()
    need([x["case"] for x in v["mode_cases"]]==list(EXPECTED) and [x["case"] for x in v["negative"]]==list(NEG),"independent_case_domain")
    for x in v["mode_cases"]:
        n=x["case"];floor,code,status,reason=EXPECTED[n];w=x["writer"];bar=w["barrier"]
        need(w["writer_exit"]==code and w["actual_sigkill"]==(code==-9) and w["observed_floor_records"]==floor and bar["label"]==n and bar["pid"]==w["writer_pid"],"independent_crash:"+n)
        need(bar["fixture_read_result"]==(expected_digest if n in ("after_read","after_completion","clean_exit") else None),"independent_read:"+n)
        rec=x["recovery"];need(all(rec[k]["recovery_pid"]!=w["writer_pid"] for k in ("first","second")),"independent_writer_generation")
        rows[n]=[code,*check_recovery(rec,floor,status,reason,completion if floor==2 else None)]
        for k in ("first","second"):pids.add(rec[k]["recovery_pid"])
    for x in v["negative"]:
        n=x["case"];floor,status,reason=NEG[n];rec=x["recovery"]
        rows[n]=check_recovery(rec,floor,status,reason,None)
        for k in ("first","second"):pids.add(rec[k]["recovery_pid"])
    need(len(pids)==38,"independent_distinct_recovery_pids")
    return rows
def parent(repo,root,r6archive,r1archive,out):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==TESTED,"independent_parent")
    fixed_sources(repo,root)
    r=archive_check(repo,r1archive,P,PARENT,RECEIPT,ZIP,7)
    r6=archive_check(repo,r6archive,P6,R6_HEAD,RECEIPT6,ZIP6,419)
    need(r["status"]=="R61_R1_CRASH_BOUND_EXECUTION_RECOVERY_SANDBOX_PASS" and r["tested_head"]==TESTED and r["run_id"]=="48881046221" and r["canonical_main"]==MAIN and r["canonical_tree"]==TREE and r["actual_writer_sigkills"]==14 and r["negative_recovery_cases"]==22 and r["fresh_recovery_processes"]==76 and r["independent_runner_certified"] is False and r["authority"] is False and r["execution_permission"] is False,"sandbox_scope")
    need(r6["status"]=="R60_FORMAL_PREPARATION_R6_CANDIDATE_LIVE_REEXECUTION_PASS" and r6["candidate_tree"]==TREE and r6["authority"] is False and r6["execution_permission"] is False,"R6_scope")
    need(boot()!=r["boot_id"]!=r6["fresh_boot"] and boot()!=r6["fresh_boot"] and os.environ["RUNNER_NAME"] not in (r["runner"],r6["runner"]),"distinct_runner")
    old,ind=sandbox(repo).sources(root);c=mod(repo/D/CORE,"r61_fixed_core")
    p6=repo/P6;rows={}
    for mode in MODES:
        sd=p6/("r57-service-"+mode);wd=p6/("r53-"+mode)
        j=(sd/"r60-execution.jsonl").read_bytes();i,z=ind.chain(j)
        u=read(wd/"r60-execution-use.json");req=u["request"];cp=(sd/"checkpoint.jsonl").read_bytes()[:10834]
        need(u["reply"]["execution"]==z and u["reply"]["intent"]==i and len(cp.splitlines())==9,"R6_operation_binding")
        ind.validate_result(z["payload"],cp,req,i["payload"]["subject"],old.fixed_policy(root))
        ref={"schema":"r61-fixed-R6-historical-reference-v1","source_evidence":R6_HEAD,"source_receipt_sha256":c.R6_RECEIPT,"mode":mode,"intent":i,"completion":z,"request":req,"checkpoint_sha256":h(cp)}
        c.reference(raw(ref),cp)
        rows[mode]={"reference_sha256":pin(ref),"checkpoint_sha256":h(cp),"execution_journal_sha256":h(j)}
    prior=read(repo/P/"parent-audit.json")
    need(prior["modes"]==rows and prior["archive_members"]==419 and prior["exact_git_blob_and_sha256"] is True,"R6_rederive")
    (out/"parent-audit.json").write_bytes((repo/P/"parent-audit.json").read_bytes())
    prev={m:oracle(repo,root,repo/P,m,r["boot_id"]) for m in MODES}
    need(prev["normal"]==prev["optimized"],"prior_projection")
    put(out/"sandbox-audit.json",{"sandbox_receipt_blob":RECEIPT,"sandbox_archive_sha256":ZIP,"sandbox_members":7,"R6_members":419,"exact_git_blob_and_sha256":True,"prior_boot":r["boot_id"],"prior_runner":r["runner"],"projection":prev["normal"],"authority":False,"execution_permission":False})
def extra(repo,root,out,mode):
    need(os.geteuid()==0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"extra_mode")
    sb=sandbox(repo);old,v,cp=sb.input_data(repo,root,mode,out);rows=[]
    with tempfile.TemporaryDirectory(prefix="r61i-") as t:
        rootdir=Path(t)
        def trial(name,case,floor,status,reason,change,probe_floor=None):
            p=rootdir/name;anchor=sb.fixture(repo,p,v,cp)
            w=sb.actual_crash(old,p,v,case,floor) if case is not None else None
            jp=p/"r60-execution.jsonl";pre=jp.read_bytes() if jp.exists() else None
            if w is not None:need(w["actual_sigkill"] is True and w["writer_exit"]==-9,"extra_actual_death")
            path,ap=change(p,anchor)
            f=floor if probe_floor is None else probe_floor
            after=(path/"r60-execution.jsonl").read_bytes() if (path/"r60-execution.jsonl").exists() else None
            result=sb.check_recovery(repo,path,ap,f,mode,status,w)
            check_recovery(result,f,status,reason,None)
            rows.append({"case":name,"crash":w,"before_journal_sha256":None if pre is None else h(pre),"after_journal_sha256":None if after is None else h(after),"recovery":result})
        def delete(p,a):
            (p/"r60-execution.jsonl").unlink();return p,a
        def rollback(p,a):
            (p/"r60-execution.jsonl").write_bytes(raw(v["intent"]));return p,a
        def checkpoint(p,a):
            q=p/"checkpoint.jsonl";b=q.read_bytes();q.write_bytes(bytes([b[0]^1])+b[1:]);return p,a
        def tear(p,a):
            (p/"r60-execution.jsonl").write_bytes(raw(v["intent"])+raw(v["completion"])[:31]);return p,a
        def wrong_parent(p,a):
            q=p/"anchor.json";x=read(q);x["supervisor_start_ticks"]+=1;q.write_bytes(raw(x));return p,pin(x)
        def relocate(p,a):
            q=p.with_name(p.name+"-replacement");shutil.copytree(p,q);return q,a
        def wrong_pin(p,a):return p,"0"*64
        def reference(p,a):
            q=p/"reference.json";x=read(q);x["checkpoint_sha256"]="0"*64;q.write_bytes(raw(x));return p,a
        trial("actual_consumed_deleted","after_intent",1,"HOLD_EVIDENCE_BOUNDARY","CONSUMED_FLOOR_ROLLBACK",delete)
        trial("actual_completion_rollback","after_completion",2,"HOLD_EVIDENCE_BOUNDARY","COMPLETION_FLOOR_ROLLBACK",rollback)
        trial("actual_read_checkpoint_changed","after_read",1,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_INPUT_BYTES",checkpoint)
        trial("actual_completion_torn_after_observed","after_completion",2,"HOLD_EVIDENCE_BOUNDARY","COMPLETION_FLOOR_ROLLBACK",tear)
        trial("wrong_supervisor_generation",None,0,"HOLD_EVIDENCE_BOUNDARY","SURVIVING_SUPERVISOR",wrong_parent)
        trial("replacement_directory",None,0,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_SCOPE",relocate)
        trial("wrong_external_anchor",None,0,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_PIN",wrong_pin)
        trial("changed_reference",None,0,"HOLD_EVIDENCE_BOUNDARY","ANCHOR_INPUT_BYTES",reference)
    need(len(rows)==8 and sum(x["crash"] is not None for x in rows)==4,"extra_case_domain")
    put(out/("independent-extra-"+mode+".json"),{"mode":mode,"boot":boot(),"cases":rows,"actual_additional_sigkills":4,"additional_recovery_processes":16,"authority":False,"execution_permission":False})
def finish(repo,root,out):
    fixed_sources(repo,root);prev=read(out/"sandbox-audit.json")
    need(prev["prior_boot"]!=boot() and prev["prior_runner"]!=os.environ["RUNNER_NAME"],"fresh_independent")
    projection={m:oracle(repo,root,out,m,boot()) for m in MODES}
    need(projection["normal"]==projection["optimized"]==prev["projection"],"fresh_oracle_matches")
    extra={}
    for m in MODES:
        x=read(out/("independent-extra-"+m+".json"))
        need(x["boot"]==boot() and x["actual_additional_sigkills"]==4 and x["additional_recovery_processes"]==16 and len(x["cases"])==8,"extra_scope")
        extra[m]=[[y["case"],y["recovery"]["first"]["status"],y["recovery"]["first"]["reason"]] for y in x["cases"]]
        need(all(y["recovery"]["first"]["retry_permitted"] is False and y["recovery"]["first"]["authority"] is False for y in x["cases"]),"extra_nonpromotion")
    need(extra["normal"]==extra["optimized"],"extra_mode_projection")
    r={"status":"R61_R1_CRASH_BOUND_EXECUTION_RECOVERY_INDEPENDENT_PASS","canonical_main":MAIN,"canonical_tree":TREE,"sandbox_tested_head":TESTED,"sandbox_evidence":PARENT,"sandbox_members_rehashed":7,"R6_members_rehashed":419,"independent_runner_certified":True,"independent_runner":os.environ["RUNNER_NAME"],"independent_boot":boot(),"replayed_actual_sigkills":14,"additional_actual_sigkills":8,"actual_writer_sigkills":22,"replayed_negative_cases":22,"additional_negative_cases":16,"actual_private_uid_denials":2,"fresh_recovery_processes":108,"normal_optimized_semantics_exact":True,"historical_payloads_only":True,"supervisor_survival_required":True,"external_floor_required_for_rollback_detection":True,"actual_live_native_service_restart_certified":False,"completion_of_interrupted_invocation_certified":False,"read_only_recovery":True,"redispatch_performed":False,"retry_permitted":False,"fresh_native_qualification_constructed":False,"cross_supervisor_rollback_protection_certified":False,"power_loss_durability_certified":False,"global_exactly_once_proved":False,"authority":False,"execution_permission":False,"production_activation":False,"current_native_execution_eligibility":"HOLD","projection":projection["normal"],"additional_projection":extra["normal"]}
    put(out/"independent-result.json",r);print(raw(r).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="extra":extra(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
