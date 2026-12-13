"""R34: exact R30/R33 partition and hook-composition preflight.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No live Native entry or authority. Parent/child fixture tests are separate.
"""
import copy, hashlib, importlib, importlib.util, json, os, pickle, subprocess, sys, threading, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
MIB=1024*1024
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
R33_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r33-independent-49118371008-1"
PINS={
 "r66_r17_r31_parent_integration_bridge.py":"bc42abc33fe4b130d030ce3b610c562721c647e8",
 "r66_r17_r32_group_bridge.py":"e9a8c5b9cfb2df493513aff4a0a1e22e04f4a667",
 "r66_r17_r33_historical_signed_json_demand.py":"0eff23ac8290bea532586ce101af2d5011ab6be7",
 "r66_r17_r4_child_selection.py":"f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f",
 "r66_r17_child_exact_restore_cache.py":"15518ad69a54263d999828bc5b0b674406c334d5",
 "r66_r17_r20_native_cost_observer.py":"4199c09144918fc6292c8a12113ebe3ff66f2095",
 "r66_r17_r19_exact_json_type_walk.py":"a82684544ed941fa36be7f65fd89916432a89f24",
 "r66_r17_r33_artifact_reaudit_r2.py":"9251dfa096490106009a2af5a971305943bc7e70",
 "r66_r17_r32_native_child_integration.py":"b12a143145d0f22bb1e06657ceea834a377161a3",
 "r66_r17_r32_native_child_restoration.py":"79fc0f88ba577efb569c67669b45b9dad41b9ffd",
}
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,live_child_attachment_installed=False,active_now=False,
 future_only=True,current_reads_skipped=False,qualification_results_cached=False)
COUNTS=dict(replay_rows=64,authenticate=768,step=768,seal=3136)
def need(ok,why):
    if not ok:raise ValueError("R34:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(Path(p).read_bytes())
def load(stem):
    name=stem+".py";p=HERE.with_name(name)
    need(blob(p.read_bytes())==PINS[name],"source:"+name)
    spec=importlib.util.spec_from_file_location("r34_"+stem,p);m=importlib.util.module_from_spec(spec)
    sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def rootcheck(root):
    def rev(ref):return subprocess.check_output(["git","-C",str(root),"rev-parse",ref]).decode().strip()
    need(rev("HEAD")==ROOT and rev("HEAD^{tree}")==TREE,"root")
    for n,b in PINS.items():need(blob(HERE.with_name(n).read_bytes())==b,"source:"+n)
def allocation(config):
    sel=load("r66_r17_r4_child_selection")
    br=load("r66_r17_r32_group_bridge")
    d=br.budget(sel.budget(config),"candidate")
    d["shared_bytes"]-=4*MIB;d["shared_entries"]-=32
    d.update(seal_bytes=4*MIB,seal_entries=32)
    need(d["shared_bytes"]>0 and d["shared_entries"]>0
         and sum(d[k+"_bytes"] for k in ("restore","parse","shared","group","child","seal"))==64*MIB
         and sum(d[k+"_entries"] for k in ("restore","parse","shared","group","child","seal"))==512,
         "combined_budget")
    return d
def configs():
    s=load("r66_r17_r4_child_selection")
    return dict(no_change=dict(cap_bytes=0,max_entries=0,audit_every=16),**s.CONFIGS)
def audit(repo,z30,z33,out):
    r31=load("r66_r17_r31_parent_integration_bridge")
    r31.audit(repo,z30,out)
    repair=load("r66_r17_r33_artifact_reaudit_r2")
    q=repair.audit_zip(repo,z33,"da3d573eded8f3a1e4363d84d5e141ac5b59b9a9",R33_E,
        "8d4ef4c055b117afe97b0af10687db13001a89d6","0d598c3a31558f8192cf458d5c9b6754fe5d33f9e27976070289b9aa99ff2575")
    need(q["exact_member_count"]==17 and q["members"]["independent-result.json"]["blob"]=="3846d6228c7babf116c575df20d169dc0135c716","independent_zip")
    p=repo/(R33_E+"-final-audit");raw=(p/"receipt.json").read_bytes();receipt=json.loads(raw)
    need(blob(raw)=="8523b1f6397615fefc59a5740561f6b6169d612a"
         and receipt["historical_independent_performance_certified"] is True
         and receipt["status"]=="R33_INDEPENDENT_EVIDENCE_REPAIR_PASS"
         and receipt["original_conclusion"]=="failure" and receipt["adoption"] is False
         and set(receipt["files"])=={x.name for x in p.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((p/n).read_bytes())==v for n,v in receipt["files"].items()),"final_receipt")
    with zipfile.ZipFile(z33) as z:
        result=json.loads(z.read("independent-result.json"))
        need(result["historical_replay_performance_reproduced"] is True and result["exact_arm_comparisons"]==64
             and len(result["summary"])==8 and all(v["pass_margin"] for v in result["summary"].values())
             and result["original_call_counts"]==COUNTS,"historical_scope")
    put(out/"r33-independent-audit.json",dict(status="PASS",audit=q,receipt_blob=blob(raw),**FLAGS))
def parent(root,out):
    rootcheck(root);r31=load("r66_r17_r31_parent_integration_bridge")
    # Only the partition function is replaced in a fresh diagnostic module.
    # R31's actual R9/R10 observer and R30 GroupMemo tests remain intact.
    original=r31.partition
    try:
        r31.partition=allocation
        r31.preflight(root,out)
    finally:r31.partition=original
def child(root,archive,out):
    rootcheck(root)
    r33=load("r66_r17_r33_historical_signed_json_demand")
    r31=load("r66_r17_r31_parent_integration_bridge")
    r6=r31.candidate().prior().r28_at().load(root/r33.R6,r33.R6_BLOB,"r34_r6")
    selector=load("r66_r17_r19_exact_json_type_walk").selector()
    obs=load("r66_r17_r20_native_cost_observer")
    Memo=load("r66_r17_child_exact_restore_cache").ChildRestoreMemo
    core,typed,seq,_,inputs=selector._materialize(root,archive,"train",())
    training=inputs["measured_acceptance_sha256"]
    core2,typed2,held,_,heldinputs=selector._materialize(root,archive,"heldout",training)
    need(core2 is core and typed2 is typed,"same_typed_core")
    sys.path.insert(0,str(root/"research/minimal_core/r33_r3"))
    bound=importlib.import_module("bound_archive");codec=sys.modules["memory_image"]
    need(Path(bound.__file__).resolve()==root/"research/minimal_core/r33_r3/bound_archive.py"
         and blob(Path(bound.__file__).read_bytes())=="d7d6f9d57e137c7df95295cef59a5a909a850bc2"
         and blob(Path(codec.__file__).read_bytes())=="558ea0c5707d87ec90b36b8e6944f6f909f1cfce","actual_bound_codec")
    a=object.__new__(bound.Archive);a.codec=codec
    with zipfile.ZipFile(archive) as z:
        a._image_bytes=z.read("memory-image.json");a._inventory_bytes=z.read("root-inventory.json")
        a._graph_bytes=z.read("provenance-image.json")
    key="r22-first-g3/memorial";need(len(a.inventory())==25 and key in a.inventory(),"root_domain")
    original_restore=bound.Archive.restore;expected=original_restore(a,key)
    missing=r33.outcome(original_restore,a,"missing");need(missing[0]=="raise","missing_root")
    original_dumps=json.dumps
    # Reproduce the old ordering's guard refusal without changing the guard.
    old=Memo(bound,codec,cap_bytes=8*MIB,max_entries=32,audit_every=16)
    old.install()
    late=r33.SealDemand(typed,r6,"candidate")
    try:
        need(a.restore(key)==a.restore(key)==expected and old.report()["hits"]==1,"old_order_warm")
        late.install()
        need(a.restore(key)==expected,"old_order_original_output")
        old_stats=old.report()
        need(old_stats["hits"]==1 and old_stats["bypasses"]==1,"late_json_hook_bypasses_restore")
    finally:
        try:
            if json.dumps is late.dispatch:late.finish()
        finally:need(old.uninstall(),"old_order_restore")
    need(json.dumps is original_dumps and bound.Archive.restore is original_restore,"old_order_cleanup")
    records={}
    for phase,sequence,meta in (("train",seq,inputs),("heldout",held,heldinputs)):
        bad=list(copy.deepcopy(sequence[0]["args"]));rows=list(bad[4]);row=list(rows[0]);row[3]="0"*len(row[3]);rows[0]=tuple(row);bad[4]=rows
        bad_expected=r33.outcome(core.replay_rows,*bad);need(bad_expected[0]=="raise","tampered_signed_fixture")
        invalid_expected=r33.outcome(typed.seal,{1:"x"});need(invalid_expected[0]=="raise","invalid_typed_fixture")
        for label,conf in sorted(configs().items()):
            reserve=allocation(conf);arms={}
            for arm in ("control","candidate"):
                originals=(core.seal,core.replay_rows,core.step,core.authenticate,typed.seal,typed._json_type)
                memo=r33.SealDemand(typed,r6,arm);restore=None;observer=None
                memo.install()
                try:
                    # Capture the stable dispatcher before observer and archive installation.
                    if conf["cap_bytes"]:restore=Memo(bound,codec,**conf)
                    observer=obs.NativeCostObserver(root,context=dict(probe="R34_joint_fixture",phase=phase,configuration=label,arm=arm)).install()
                    if restore is not None:restore.install()
                    for _ in range(3):need(a.restore(key)==expected,"archive_exact_before")
                    # Unrelated serialization is not eligible.
                    before=dict(memo.stats)
                    need(typed.seal(["outside","replay"])==originals[0](["outside","replay"]),"outside_seal")
                    need(dict(memo.stats)==before,"outside_scope")
                    memo.active=True
                    try:values=[core.replay_rows(*x["args"]) for _ in range(32) for x in sequence]
                    finally:memo.active=False
                    ex=[x["expected"] for _ in range(32) for x in sequence]
                    need(values==ex and all(x is not y for x,y in zip(values,ex)),"historical_output")
                    report=observer.report();obs.validate_report(report,dict(pid=os.getpid(),thread_id=threading.get_ident()))
                    targets=report["retained_observer_report"]["targets"]
                    # Two additional outside-scope seal calls above; do not count them as replay demand.
                    contexts=report["retained_observer_report"]["seal_contexts"]
                    seal_replay=sum(contexts[k]["calls"] for k in ("replay_direct","replay_step","replay_authenticate"))
                    counts={k:targets[k]["counters"]["calls"] for k in ("replay_rows","authenticate","step")}
                    counts["seal"]=seal_replay
                    need(counts==COUNTS and all(targets[k]["counters"]["calls"]==targets[k]["counters"]["original_calls"] for k in COUNTS),"original_calls")
                    st=dict(memo.stats)
                    if arm=="candidate":need(st["calls"]==3136 and st["hits"]==704 and st["rechecks"]==6
                        and st["peak_bytes"]<=reserve["seal_bytes"] and st["peak_entries"]<=reserve["seal_entries"],"seal_budget_hits")
                    else:need(st==dict(calls=3136,original_only=3136),"control_no_seal_cache")
                    # The signature/type rejection still goes through the original call path.
                    memo.active=True
                    try:
                        need(r33.outcome(core.replay_rows,*bad)==bad_expected
                             and r33.outcome(typed.seal,{1:"x"})==invalid_expected,"refusals")
                        need(core.replay_rows(*sequence[0]["args"])==sequence[0]["expected"],"post_fault_replay")
                    finally:memo.active=False
                    for _ in range(3):need(a.restore(key)==expected,"archive_exact_after")
                    need(r33.outcome(a.restore,"missing")==missing,"missing_refusal")
                    rs=None if restore is None else restore.report()
                    if rs is not None:
                        need(rs["hits"]==5 and rs["bypasses"]==0 and rs["peak_accounted_cache_bytes"]<=reserve["child_bytes"]
                             and rs["entries"]<=reserve["child_entries"],"joint_archive_reuse")
                    need(memo.stats.get("peak_bytes",0)<=reserve["seal_bytes"] and memo.stats.get("peak_entries",0)<=reserve["seal_entries"],"post_fault_seal_budget")
                    final=observer.report();obs.validate_report(final,dict(pid=os.getpid(),thread_id=threading.get_ident()))
                    arms[arm]=dict(output_sha256=sha(pickle.dumps(values,protocol=5)),counts=counts,
                      seal_stats=st,child_stats=None if rs is None else {k:rs[k] for k in ("calls","hits","bypasses","entries","peak_accounted_cache_bytes","recheck_calls")},
                      original_observer_retained=True,refusals_retained=True)
                finally:
                    try:
                        if observer is not None:need(observer.uninstall(),"observer_uninstall")
                    finally:
                        try:
                            if restore is not None and restore._installed:need(restore.uninstall(),"archive_uninstall")
                        finally:memo.finish()
                need(json.dumps is original_dumps and bound.Archive.restore is original_restore
                     and originals==(core.seal,core.replay_rows,core.step,core.authenticate,typed.seal,typed._json_type),"all_aliases_restored")
            need(arms["control"]["output_sha256"]==arms["candidate"]["output_sha256"],"paired_exact")
            records[phase+"-"+label]=dict(reservation=reserve,arms=arms,input_metadata=meta)
    put(out,dict(status="R34_CHILD_FIXTURE_PREFLIGHT_PASS",old_order_guard_bypass_observed=True,
        old_order_original_output_retained=True,stable_dispatcher_order_tested=True,records=records,**FLAGS))
def finish(out):
    a=read(out/"r30-independent-audit.json");b=read(out/"r33-independent-audit.json")
    need(a["status"]==b["status"]=="PASS","prior_audits")
    conf=configs();records={}
    for mode in ("normal","optimized"):
        p=read(out/("parent-"+mode+".json"));c=read(out/("child-"+mode+".json"))
        need(p["status"]=="R31_BRIDGE_PREFLIGHT_PASS" and set(p["configs"])==set(conf)
             and c["status"]=="R34_CHILD_FIXTURE_PREFLIGHT_PASS" and c["old_order_guard_bypass_observed"] is True
             and set(c["records"])=={phase+"-"+k for phase in ("train","heldout") for k in conf},"configuration_domain")
        for k,v in conf.items():
            p0=p["configs"][k];d=allocation(v)
            need(p0["reservation"]==d and p0["observed_group"]["stats"]["root_hits"]==26
                 and p0["original_shared_observer"]["guard_checks_passed"] is True,"parent_reservation")
            for phase in ("train","heldout"):
                key=phase+"-"+k;r=c["records"][key];need(r["reservation"]==d,"child_reservation")
                dig=r["arms"]["candidate"]["output_sha256"]
                if mode=="normal":records[key]=dig
                else:need(records[key]==dig,"cross_mode_outputs")
    put(out/"result.json",dict(status="R34_JOINT_DEMAND_PREFLIGHT_PASS",parent_configurations=14,
        child_configurations=28,paired_child_arms=56,old_order_obstruction_reproduced=True,
        new_order_fixture_compatibility=True,combined_reserved_bytes=64*MIB,combined_reserved_entries=512,
        simultaneous_process_execution_tested=False,original_native_oracle_executed=False,
        full_native_cycle="NO_DATA",**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:];p=list(map(lambda x:Path(x).resolve(),args))
    if op=="audit":audit(*p)
    elif op=="parent":parent(*p)
    elif op=="child":child(*p)
    elif op=="finish":finish(*p)
    else:raise ValueError("command")
