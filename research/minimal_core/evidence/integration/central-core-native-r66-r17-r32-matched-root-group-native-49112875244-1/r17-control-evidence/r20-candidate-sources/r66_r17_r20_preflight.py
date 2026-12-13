"""R20: historical R19 evidence audit and current guarded preflight.
The exact R14 observer is the control. Only a fresh bounded diagnostic may
follow a nonworsening preflight; whole-cycle adoption gates stay unchanged.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import pickle
import shutil
import statistics
import subprocess
import sys
import tempfile
import threading
import time
import zipfile

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
R19_HEAD="d93231048db6852725d667e8ca2c29e683aa06b9"
R19_EVIDENCE="d5c19ad5c65abfc5a5885184097874e9fced8179"
R19_REL="research/minimal_core/evidence/integration/central-core-native-r66-r17-r19-exact-json-type-walk-49072900427-1"
R19_SHA="df6fb712d3ff6cf3a6163dd20c1a8cae88e92754c55f062658976e7004e945a5"
R19_PIN="a82684544ed941fa36be7f65fd89916432a89f24"
OBS={"control":("r66_r17_r14_native_cost_observer.py","ef6edc70f2fcd93abbe4be69d73b65902ef7b283"),
     "candidate":("r66_r17_r20_native_cost_observer.py","4199c09144918fc6292c8a12113ebe3ff66f2095")}
MODES=("normal","optimized")
PHASES=("train","heldout")
ORDERS=("observed","reversed")
ROUNDS=4
REPEATS=32
OUTPUT="r66-r17-r20-preflight-admission.json"
PRIOR="r66-r17-r20-prior-audit.json"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    independent_runner_certified=False,current_main_certified=False,performance_certified=False,
    native_cycle_executed=False,full_original_native_oracle_completed=False,future_only=True,
    extra_result_cache_entries=0)
def need(v,why):
    if not v:raise ValueError("r20_preflight:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def file(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"file:"+p.name)
    return p.read_bytes()
def read(p):return json.loads(file(p))
def put(p,v):
    with p.open("xb") as f:f.write(raw(v));f.flush();os.fsync(f.fileno())
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def load(n,pin):
    p=HERE.with_name(n);b=file(p);need(blob(b)==pin,"pin:"+n)
    spec=importlib.util.spec_from_file_location("r20_preflight_"+n[:-3],p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
def r19():return load("r66_r17_r19_exact_json_type_walk.py",R19_PIN)
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def prior(repo,z19,z18,out):
    data=file(z19);base=repo/R19_REL;rbytes=file(base/"receipt.json");r=json.loads(rbytes)
    need(len(data)==33390 and sha(data)==R19_SHA
         and blob(rbytes)=="5fc46f9c041b5038ff9005609b73df712df5d9cb"
         and r["tested_head"]==R19_HEAD and r["status"]=="R19_DIAGNOSTIC_COMPLETE"
         and all(v=="success" for v in r["steps"].values()),"R19_exact_archive_receipt")
    need(git(repo,"rev-parse",R19_EVIDENCE+"^").decode().strip()==R19_HEAD
         and git(repo,"rev-parse","HEAD:"+R19_REL)==git(repo,"rev-parse",R19_EVIDENCE+":"+R19_REL),"R19_tree")
    entries={}
    for row in git(repo,"ls-tree","-rz",R19_EVIDENCE+":"+R19_REL).split(b"\0"):
        if row:
            meta,key=row.split(b"\t",1);mode,kind,oid=meta.decode().split();key=key.decode()
            need(mode=="100644" and kind=="blob" and Path(key).name==key and key not in entries,"R19_Git_domain")
            entries[key]=oid
    need(len(entries)==11 and set(entries)==set(r["files"])|{"receipt.json"},"R19_inventory")
    with zipfile.ZipFile(z19) as a:
        names=[x.filename for x in a.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==11 and set(names)==set(entries) and a.testzip() is None,"R19_CRC")
        for key in names:
            b=a.read(key)
            need(b==file(base/key) and blob(b)==entries[key]
                 and (key=="receipt.json" or sha(b)==r["files"][key]),"R19_bytes:"+key)
    old=r19();result=read(base/"result.json")
    need(result==r["result"] and result["next_trial_candidate"]=="REVIEW_NATIVE_TYPED_VALIDATOR_INTEGRATION"
         and result["native_cycle_executed"] is result["whole_native_improvement_certified"] is False,"R19_local_only")
    with tempfile.TemporaryDirectory(prefix="r20_R19_rederive_") as t:
        t=Path(t).resolve()
        for name in ("frozen.json","train-normal.json","train-optimized.json","heldout-normal.json","heldout-optimized.json"):
            shutil.copyfile(base/name,t/name)
        need(old.finish(t)==result,"R19_rederived_result")
    audit=load("r66_r17_r19_saved_native_audit.py","64548d7720c246b3e6aab7ffcf1d8d53db1912e7")
    r18=audit.audit(repo,z18,None)
    need(r18==read(base/"prior-audit.json"),"R18_exact_reaudit")
    report=dict(status="R19_AND_R18_REAUDITED",R19_artifact_sha256=R19_SHA,R19_Git_files=11,
        R19_result_sha256=sha(file(base/"result.json")),R19_heldout=result["heldout"],
        R18_archive_members=r18["archive_members"],R18_validated_prefix_rows=r18["validated_prefix_rows"],
        R18_active_observations=r18["active_observations"],all_four_R18_censors_retained=True,**FLAGS)
    put(out/PRIOR,report);return report
def outcome(fn,*args):
    try:return ("return",fn(*args))
    except Exception as exc:return ("raise",type(exc).__name__,exc.args)
def measure(root,archive,out,mode):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    need(git(root,"rev-parse","HEAD").decode().strip()==ROOT and git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"fixed_root")
    evidence=read(out/PRIOR);need(evidence["status"]=="R19_AND_R18_REAUDITED","prior")
    old=r19();s=old.selector()
    modules={a:load(n,pin) for a,(n,pin) in OBS.items()}
    report_rows=[];training=();fault_counts={}
    for phase in PHASES:
        core,typed,seq,_,inputs=s._materialize(root,archive,phase,training)
        if phase=="train":training=inputs["measured_acceptance_sha256"]
        # Same old signed fixtures as R19, not a newly independent dataset.
        orig=(core.seal,core.replay_rows,typed.seal,typed._json_type)
        identity=dict(pid=os.getpid(),thread_id=threading.get_ident())
        invalid=[{1:"x"},{"x":object()},{"x":(1,)},float("nan"),"\ud800"]
        expected_faults=[outcome(typed.seal,v) for v in invalid]
        faults=[]
        for item in seq:
            args=list(item["args"])
            for ix in (3,5):
                a=list(args);rows=list(a[4]);v=list(rows[0]);v[ix]="0"*len(v[ix]);rows[0]=tuple(v);a[4]=rows;faults.append((a,outcome(core.replay_rows,*a)))
        o=modules["candidate"].NativeCostObserver(root,context=dict(probe="R20_fault",phase=phase)).install()
        try:
            need([outcome(typed.seal,v) for v in invalid]==expected_faults
                 and all(outcome(core.replay_rows,*a)==exp and exp[0]=="raise" for a,exp in faults),"original_refusals")
            rep=o.report();modules["candidate"].validate_report(rep,identity)
            changed=json.loads(raw(rep));changed["retained_observer_report"]["type_walk_contract"]["calls"]=-1
            try:modules["candidate"].validate_report(changed,identity)
            except ValueError:pass
            else:raise ValueError("R20_bad_counter_accepted")
            # Fault on a fresh, disposable observer below. No source file mutation.
        finally:need(o.uninstall(),"original_alias_restore")
        need((core.seal,core.replay_rows,typed.seal,typed._json_type)==orig,"exact_original_aliases")
        o=modules["candidate"].NativeCostObserver(root,context=dict(probe="R20_drift",phase=phase)).install()
        walk=o._retained._type_walk.walk;old_code=walk.__code__
        def changed_walk(value,depth):return None
        try:
            walk.__code__=changed_walk.__code__
            damaged=o.report()
            need(damaged["source_contract_ok"] is False,"actual_walk_drift_detected")
            try:modules["candidate"].validate_report(damaged,identity)
            except ValueError:pass
            else:raise ValueError("R20_drift_report_accepted")
        finally:
            walk.__code__=old_code
            need(o.uninstall() is False,"sticky_obstruction")
            need((core.seal,core.replay_rows,typed.seal,typed._json_type)==orig,"fault_alias_restore")
        fault_counts[phase]=dict(finite_refusals=len(invalid),signed_refusals=len(faults),counter_mutation_refused=True,actual_walk_drift_refused=True)
        for order in ORDERS:
            items=seq if order=="observed" else list(reversed(seq))
            expected=[x["expected"] for _ in range(REPEATS) for x in items]
            args_before=pickle.dumps([x["args"] for x in items],protocol=5)
            for i in range(ROUNDS):
                arms=("control","candidate") if i%2==0 else ("candidate","control")
                times={};digests={};calls=None;seal_counts={}
                for arm in arms:
                    start=time.process_time_ns()
                    ob=modules[arm].NativeCostObserver(root,context=dict(probe="R20_bound_replay",phase=phase,order=order,round=i)).install()
                    try:
                        t=time.process_time_ns()
                        values=[core.replay_rows(*x["args"]) for _ in range(REPEATS) for x in items]
                        replay=time.process_time_ns()-t
                        report=ob.report()
                        modules[arm].validate_report(report,identity)
                    finally:need(ob.uninstall(),"observer_cleanup")
                    total=time.process_time_ns()-start
                    need(values==expected and all(v is not e for v,e in zip(values,expected))
                         and pickle.dumps([x["args"] for x in items],protocol=5)==args_before
                         and (core.seal,core.replay_rows,typed.seal,typed._json_type)==orig and 0<replay<=total,"exact_replay_and_restoration")
                    nested=report["retained_observer_report"]
                    seal_counts[arm]=nested["targets"]["seal"]["counters"]["calls"]
                    if arm=="candidate":
                        calls=nested["type_walk_contract"]["calls"]
                        need(calls>=seal_counts[arm]>0 and nested["type_walk_contract"]["source_contract_ok"] is True,"actual_candidate_calls")
                    times[arm]=dict(replay_cpu_ns=replay,total_cpu_ns=total)
                    digests[arm]=sha(pickle.dumps(values,protocol=5))
                need(digests["control"]==digests["candidate"] and seal_counts["control"]==seal_counts["candidate"],"paired_exact_results_and_original_seal_counts")
                report_rows.append(dict(phase=phase,order=order,round=i,arm_order=list(arms),times=times,
                    result_sha256=digests["control"],exact_replays=len(expected),candidate_type_calls=calls,original_seal_calls=seal_counts["control"]))
    r=dict(status="PASS",mode=mode,boot=boot(),runner=os.environ["RUNNER_NAME"],source_blob=blob(file(HERE)),
        prior_sha256=sha(file(out/PRIOR)),observer_pins={k:list(v) for k,v in OBS.items()},rows=report_rows,
        faults=fault_counts,reused_R19_journals=True,new_independent_dataset=False,**FLAGS)
    put(out/("r66-r17-r20-preflight-"+mode+".json"),r);return r
def derive(out,expected_runner):
    results={};bindings={}
    for mode in MODES:
        p=out/("r66-r17-r20-preflight-"+mode+".json");r=read(p)
        need(r["status"]=="PASS" and r["mode"]==mode and r["boot"]==boot() and r["runner"]==expected_runner
             and r["source_blob"]==blob(file(HERE)) and r["prior_sha256"]==sha(file(out/PRIOR))
             and r["observer_pins"]=={k:list(v) for k,v in OBS.items()} and all(r[k]==v for k,v in FLAGS.items())
             and len(r["rows"])==len(PHASES)*len(ORDERS)*ROUNDS,"current_measurement_binding")
        bindings[mode]=sha(file(p))
        for phase in PHASES:
            for order in ORDERS:
                rows=[v for v in r["rows"] if v["phase"]==phase and v["order"]==order]
                need(len(rows)==ROUNDS and all(v["round"]==i and v["exact_replays"]==2*REPEATS
                     and v["candidate_type_calls"]>=v["original_seal_calls"]>0
                     and v["arm_order"]==(["control","candidate"] if i%2==0 else ["candidate","control"]) for i,v in enumerate(rows)),"pairs")
                med={a:{k:statistics.median(v["times"][a][k] for v in rows) for k in ("replay_cpu_ns","total_cpu_ns")} for a in OBS}
                need(all(x>0 for a in med.values() for x in a.values()),"positive_CPU")
                results[mode+"-"+phase+"-"+order]=dict(medians=med,
                    replay_reduction_fraction=1-med["candidate"]["replay_cpu_ns"]/med["control"]["replay_cpu_ns"],
                    nonworsening=all(med["candidate"][k]<=med["control"][k] for k in med["control"]))
    ok=all(v["nonworsening"] for v in results.values())
    return dict(status="ADMITTED_FOR_BOUNDED_NATIVE_DIAGNOSTIC" if ok else "NO_CHANGE",
        boot=boot(),runner=expected_runner,source_blob=blob(file(HERE)),
        prior_sha256=sha(file(out/PRIOR)),reports=bindings,stats=results,
        original_whole_cycle_five_percent_gate_retained=True,original_headroom_135_retained=True,
        preflight_nonworsening_required=True,previous_R19_five_percent_gate_retained=True,**FLAGS)
def live(out,expected_runner):
    need(type(expected_runner) is str and bool(expected_runner)
         and os.environ.get("RUNNER_NAME",expected_runner)==expected_runner,"runner")
    r=read(out/OUTPUT)
    need(r==derive(out,expected_runner) and r["status"]=="ADMITTED_FOR_BOUNDED_NATIVE_DIAGNOSTIC","R20_admission")
    return r,sha(file(out/OUTPUT))
if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd=="prior":
        need(len(sys.argv)==6,"prior_args");r=prior(*(Path(x).resolve() for x in sys.argv[2:]))
    elif cmd=="measure":
        need(len(sys.argv)==6,"measure_args");r=measure(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif cmd=="freeze":
        need(len(sys.argv)==3,"freeze_args");out=Path(sys.argv[2]).resolve();r=derive(out,os.environ["RUNNER_NAME"]);put(out/OUTPUT,r)
    else:raise ValueError("command")
    print(json.dumps(r,sort_keys=True,allow_nan=False))
    if cmd=="freeze":need(r["status"]=="ADMITTED_FOR_BOUNDED_NATIVE_DIAGNOSTIC","guarded_preflight_nonworsening")
