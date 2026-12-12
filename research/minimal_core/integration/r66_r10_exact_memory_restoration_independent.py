"""R66 R10 independent runner: exact saved artifact and fresh semantic replay.
The R10 source is unchanged. Recompute both raw IPC/resource audits with the
retained canonical R65 independent oracle, check the selection and cache
accounting, and compare only the scoped semantic projections. Fresh request
bytes must differ. No current production authority or universal performance
claim. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,statistics,sys
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
TESTED="904b4664b4705f4e0337ab2a0ad7c3058ea20446"
TESTED_TREE="00bdbf4bdbd1f1b2acb3cb65eb9a0af3e06f871d"
PARENT="99c5fe8e6c70123aca34c85f3bac97ae22c9192d"
PARENT_TREE="28d8b076ce3431bf1c9a69b322e4b390a0fecad5"
SOURCE="r66_r10_exact_memory_restoration.py"
SOURCE_BLOB="70f8937d069d157c716ca61b987e2ba46099f273"
REL=E+"central-core-native-r66-r10-exact-memory-restoration-48961204501-1/"
RECEIPT="552257e40a6d345dd28c57345d680896707b415e"
RESULT="ed27f56203781dfbe6666351a838065c34513d71"
ZIP="4dbd9ec63b71fcb9b2ff829f1b1e64880dc420d221f7637628b9a9113fa65e75"
BOOT="ec8d4635-ff48-4be2-8ff9-27d61fc4c4ba"
RUNNER="GitHub Actions 1000449173"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
STATUS="R66_R10_EXACT_MEMORY_RESTORATION_CANONICAL_SCOPED_LIVE_PASS"
def need(ok,why):
    if not ok:raise ValueError("r66r10i:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def fixed(repo,root):
    p=repo/D/SOURCE;need(not p.is_symlink() and blob(p.read_bytes())==SOURCE_BLOB,"R10_source")
    spec=importlib.util.spec_from_file_location("r66r10i_fixed",p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    r=m.r9_at()
    need(r.rev(repo,"HEAD^")==PARENT and r.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r.rev(repo,PARENT+"^")==TESTED and r.rev(repo,TESTED+"^{tree}")==TESTED_TREE and r.rev(repo,TESTED+":"+D+SOURCE)==r.rev(repo,"HEAD:"+D+SOURCE)==SOURCE_BLOB,"fixed_lineage")
    # Every pre-existing R10 execution input is unchanged. The only new
    # pre-run additions relative to TESTED are the preserved Sandbox evidence
    # and this independent source/workflow.
    diff=r.git(repo,"diff","--no-renames","--name-status",TESTED,"HEAD").decode().splitlines()
    additions=[x.split("\t",1) for x in diff]
    allowed={D+"r66_r10_exact_memory_restoration_independent.py",".github/workflows/central-core-native-r66-r10-exact-memory-restoration-independent.yml"}
    need(all(len(x)==2 and x[0]=="A" and (x[1].startswith(REL) or x[1] in allowed) for x in additions) and {x[1] for x in additions if not x[1].startswith(REL)}==allowed,"append_only")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"distinct_runner")
    r.candidate_check(root)
    return m,r

def audit_plan(m,p,res,expected_boot,expected_runner):
    frozen=p/"r66-r10-frozen-plan.json";live=p/"r66-r10-live-plan.json";f=read(frozen);v=read(live)
    need(h(live.read_bytes())==res["restoration_plan_sha256"] and h(frozen.read_bytes())==v["frozen_plan_sha256"],"plan_hashes")
    need(f["provisional_candidate"]==v["selected"]=="exact_restore" and f["future_only"] is v["future_only"] is True and f["active_now"] is v["active_now"] is v["rollback_performed"] is False and v["source_pins"]==m.PINS and (v["restore_bytes"],v["restore_entries"],v["shared_bytes"],v["shared_entries"])==(m.RESTORE_CAP,m.RESTORE_ENTRIES,m.SHARED_CAP,m.SHARED_ENTRIES),"plan_scope")
    ratios={};comparisons={}
    for phase,names in (("train",m.TRAIN),("heldout",m.HELD)):
        for mode in MODES:
            q=p/("r66-r10-"+phase+"-"+mode+".json");r=read(q)
            need(h(q.read_bytes())==(f["training_receipts"][mode] if phase=="train" else v["heldout_receipts"][mode]),"shadow_hash")
            need(r["mode"]==mode and r["phase"]==phase and r["boot"]==expected_boot and r["runner"]==expected_runner and r["root"]==MAIN and r["tree"]==TREE and r["source_pins"]==m.PINS and r["fixture_pins"]=={n:m.FIXTURES[n] for n in names} and set(r["measurements"])==set(names) and r["tests"]==dict(fresh_copy=True,mutation_isolated=True,exact_refusals=3) and all(r[k]==x for k,x in FLAGS.items()),"shadow_scope")
            need(r["frozen_plan_sha256"]==(None if phase=="train" else h(frozen.read_bytes())),"shadow_binding")
            for name,row in r["measurements"].items():
                need(set(row)=={"original","exact_restore"},"shadow_domain")
                for method,z in row.items():
                    need(len(z["trials"])==m.TRIALS and z["median_cpu_ns"]==int(statistics.median(x["cpu_ns"] for x in z["trials"])) and all(x["cpu_ns"]>0 and x["exact_results"]==m.REPEAT for x in z["trials"]),"shadow_medians")
                    if method=="exact_restore":need(all(x["stats"]["hits"]==m.REPEAT-1 and x["stats"]["misses"]==1 and x["stats"]["peak_accounted_cache_bytes"]<=m.RESTORE_CAP for x in z["trials"]),"shadow_reuse")
                old=row["original"]["median_cpu_ns"];new=row["exact_restore"]["median_cpu_ns"]
                need(new*100<=old*95,"shadow_margin")
                if phase=="train":ratios[mode+"-"+name]=new/old
                else:comparisons[mode+"-"+name]=dict(original_cpu_ns=old,candidate_cpu_ns=new,retained=True)
    need(ratios==f["ratios"] and comparisons==v["comparisons"],"plan_rederived")
    return dict(selected=v["selected"],training_contexts=len(ratios),heldout_contexts=len(comparisons),comparisons=comparisons,plan_sha256=h(live.read_bytes()))

def audit(m,r,root,p,expected_boot,expected_runner):
    rp=p/"r66-r10-result.json";res=read(rp)
    need(res["status"]==STATUS and res["fresh_boot"]==expected_boot and res["fresh_runner"]==expected_runner and res["canonical_root"]==MAIN and res["canonical_root_tree"]==TREE and res["canonical_scoped_live_reexecution_certified"] is res["whole_cycle_budget_certified"] is res["normal_optimized_semantics_exact"] is True and res["scoped_qualified_operations_completed"]==res["actual_new_completed_operations"]==res["actual_stale_request_refusals"]==res["actual_whole_cycle_budget_passes"]==2 and res["actual_nested_fault_refusals"]==3 and res["old_completion_receipts"]==res["actual_cross_root_IPC_refusals"]==0 and res["offline_cross_root_refusals"]==2 and res["independent_runner_certified"] is res["current_unrestricted_execution_certified"] is res["active_now"] is res["resource_contract_changed"] is False and all(res[k]==v for k,v in FLAGS.items()),"R10_scope")
    need(res["selected_plan"]==r.R8_PLAN and res["selected_sites"]==list(r.R8_SITES) and res["R8_source_blob"]==r.R8_BLOB and (res["combined_cache_bytes"],res["combined_cache_entries"])==(m.TOTAL,512),"R10_budget")
    need(res["prior_R8_selection_revalidated"] is res["prior_R9_failure_revalidated"] is res["prior_R9_remains_failed"] is res["prior_R6_R7_rollbacks_preserved"] is True,"retained_obstructions")
    need(h((p/"r66-result.json").read_bytes())==res["R9_full_oracle_sha256"],"R9_oracle_bytes")
    oracle=r.load(root/D/r.I6,r.I6_BLOB,"r66r10i_canonical_oracle");orig=oracle.load
    def loader(path,sha,name):
        if name=="r65i_raw_wire":
            need(sha==r.I64_BLOB,"wire_oracle_pin");return r.i64_at(root)
        return orig(path,sha,name)
    oracle.load=loader
    a=oracle.audit(root,p,MAIN,expected_boot)
    aq=p/"r65-formal-candidate-audit.json"
    need(h(aq.read_bytes())==res["candidate_audit_sha256"] and raw(a)==raw(read(aq)),"independent_raw_oracle")
    plan=audit_plan(m,p,res,expected_boot,expected_runner)
    restored={};share={};fresh={}
    for mode in MODES:
        for kind,sub in (("old","crash"),("fresh","fresh")):
            key=kind+"-"+mode;d=p/"reexecution/replay"/sub
            q=d/("r66-r10-restore-"+mode+".json");w=d/("r66-r9-shared-"+mode+".json");x=read(q);y=read(w);st=x["stats"];sh=y["stats"]
            z=read(d/("r65-r6-history-"+mode+".json"))
            need(x["kind"]==y["kind"]==kind and x["mode"]==y["mode"]==mode and x["boot"]==y["boot"]==z["boot"]==expected_boot and x["pid"]==y["pid"]==z["pid"] and x["root_head"]==y["root_head"]==MAIN and x["root_tree"]==y["root_tree"]==TREE and x["plan_sha256"]==plan["plan_sha256"] and x["source_pins"]==m.PINS and y["source_pins"]==r.SEAL_PINS and y["plan"]==r.R8_PLAN and y["selected_sites"]==list(r.R8_SITES) and x["worker_exception"]==y["worker_exception"]==z["original_worker_exception"] and x["audit_error"] is y["audit_error"] is None and x["cache_process_local"] is y["cache_process_local"] is True and x["current_read_checks_skipped"] is x["qualification_results_cached"] is y["current_read_checks_skipped"] is y["qualification_results_cached"] is False and y["cache_shared_across_invocations"] is False and y["unobserved_sites_original"] is True,"worker_scope:"+key)
            need((st["calls"],st["hits"],st["misses"],st["bypasses"],st["evictions"],st["entries"],st["periodic_original_rechecks"])==(660,654,6,0,0,6,6) and st["full_immutable_input"] is st["fresh_result_copy"] is st["pins_checked_on_every_hit"] is True and st["external_pickle_loaded"] is st["failed_results_cached"] is False,"restore_exact:"+key)
            need(sum(y["calls"].values())==sh["hits"]+sh["misses"]+sh["bypasses"] and sh["cross_site_hits"]==sum(row[2] for row in sh["overlap_pairs"]) and sh["cross_site_hits"]>0 and sh["checked_overlap_pairs"]==[row[:2] for row in sh["overlap_pairs"]],"shared_overlap:"+key)
            need(st["peak_accounted_cache_bytes"]<=m.RESTORE_CAP and sh["peak_accounted_cache_bytes"]<=m.SHARED_CAP and st["peak_accounted_cache_bytes"]+sh["peak_accounted_cache_bytes"]<=m.TOTAL and st["entries"]<=m.RESTORE_ENTRIES and sh["entries"]<=m.SHARED_ENTRIES,"combined_cap:"+key)
            need(res["actual_memory_restoration_reports"][key]==dict(sha256=h(q.read_bytes()),stats=st,shared_peak=sh["peak_accounted_cache_bytes"]) and res["seal_reports"][key]==dict(sha256=h(w.read_bytes()),stats=sh,calls=y["calls"]),"worker_receipt:"+key)
            restored[key]=st;share[key]=dict(stats=sh,calls=y["calls"])
        fresh[mode]=a["raw"]["mode_stats"][mode]
    return dict(result_sha256=h(rp.read_bytes()),boot=expected_boot,runner=expected_runner,oracle=a,plan=plan,restored=restored,shared=share,fresh_raw=fresh)

def stage(repo,root,out,archive):
    m,r=fixed(repo,root);r.fixture_check(root,out/"reexecution")
    arc=r.load(root/D/r.R62,r.R62_BLOB,"r66r10i_archive")
    prior=arc.archive(repo,archive,REL,PARENT,RECEIPT,ZIP,733)
    p=repo/REL;res=read(p/"r66-r10-result.json")
    need(blob((p/"r66-r10-result.json").read_bytes())==RESULT and all(prior[k]==v for k,v in res.items()) and prior["tested_head"]==TESTED and prior["run_id"]=="48961204501" and prior["runner"]==RUNNER and prior["observed_main_at_publication"]==MAIN and prior["current_base_matches"] is prior["canonical_scoped_qualification_observed"] is True,"prior_receipt")
    a=audit(m,r,root,p,BOOT,RUNNER)
    put(out/"r66-r10-independent-prior-audit.json",dict(archive_members=733,archive_sha256=ZIP,receipt_blob=RECEIPT,result_blob=RESULT,exact_git_bytes=True,independent_raw_reconstruction=True,prior=a,**FLAGS))

def finish(repo,root,out):
    m,r=fixed(repo,root);r.fixture_check(root,out/"reexecution")
    pp=out/"r66-r10-independent-prior-audit.json";p=read(pp);old=p["prior"]
    need(p["archive_members"]==733 and p["exact_git_bytes"] is p["independent_raw_reconstruction"] is True and old["boot"]==BOOT and old["runner"]==RUNNER,"prior_audit")
    new=audit(m,r,root,out,boot(),os.environ["RUNNER_NAME"])
    need(new["oracle"]["raw"]["projection"]==old["oracle"]["raw"]["projection"] and new["oracle"]["history"]==old["oracle"]["history"] and new["restored"]==old["restored"] and new["plan"]["selected"]==old["plan"]["selected"]=="exact_restore","independent_semantics")
    fields=("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")
    for mode in MODES:need(all(new["fresh_raw"][mode][k]!=old["fresh_raw"][mode][k] for k in fields),"fresh_wire:"+mode)
    # Additional exact-refusal and mutation-isolation tests in a cold
    # independent process against all four retained actual products.
    mem=m.memory_at(root)
    negatives={n:m.refusal_tests(mem,m.fixture(root,mem,n)) for n in sorted(m.FIXTURES)}
    need(all(x==dict(fresh_copy=True,mutation_isolated=True,exact_refusals=3) for x in negatives.values()),"extra_refusals")
    put(out/"r66-r10-independent-current-audit.json",dict(audit=new,extra_restore_refusals=negatives,**FLAGS))
    res=read(out/"r66-r10-result.json")
    res.update(status="R66_R10_EXACT_MEMORY_RESTORATION_CANONICAL_SCOPED_INDEPENDENT_PASS",independent_runner_certified=True,independent_boot=boot(),independent_runner=os.environ["RUNNER_NAME"],sandbox_tested_head=TESTED,sandbox_archive_members=733,sandbox_archive_sha256=ZIP,sandbox_receipt_blob=RECEIPT,fixed_R10_source_blob=SOURCE_BLOB,sandbox_projection_exact=True,sandbox_restore_counts_exact=True,independent_raw_oracle_reconstructed=True,independent_prior_audit_sha256=h(pp.read_bytes()),independent_current_audit_sha256=h((out/"r66-r10-independent-current-audit.json").read_bytes()),additional_restore_refusals=12,**FLAGS)
    put(out/"r66-r10-independent-result.json",res)
    print(res["status"],flush=True)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
