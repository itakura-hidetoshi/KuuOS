"""R17: reobserve saved R16 actual worker observations and cost obstructions.

Audit both exact historical artifact inventories against Git bytes. No historical
clock/runner substitution, missing qualification context reconstruction, or
Native cycle promotion. Derive a future-only, uncalibrated cost-model candidate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
from pathlib import Path,PurePosixPath
import shutil
import statistics
import subprocess
import sys
import tempfile
import zipfile

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
REL16="research/minimal_core/evidence/integration/central-core-native-r66-r17-r16-native-active-inference-49064932533-1"
REL15="research/minimal_core/evidence/integration/central-core-native-r66-r17-r15-active-experiment-49060928676-1"
PINS={
 "r66_r17_r16_active_observation.py":"64c5758873164c33aa6d7db165419c0f77dec724",
 "r66_r17_r16_native_child_integration.py":"7f86a9aa580e661f0ee4c46d6c2c39323ee9386a",
 "r66_r17_r16_trial_audit.py":"5f97aebd16476e96fac0747a4657fa948f7f8aa5",
 "r66_r17_r10_native_cost_observer.py":"1c43a976e4d85345ad413e2d5a51a74b2df28413",
 "r66_r17_r15_active_experiment_model.py":"180d848f60aa26ac81f1ffda6cd7d06e597a856f"}
R15_RECEIPT="a9135432142fb023822eda57dcc6d1ef2bf42081"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    new_native_cycles_executed=False,full_original_native_oracle_completed=False,
    future_only=True,active_now=False)

def need(ok,why):
    if not ok:raise ValueError("r66r17r17_prior:"+why)
def raw(x):
    return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def bound(name):
    p=HERE.parent/name;b=p.read_bytes()
    need(p.is_file() and not p.is_symlink() and blob(b)==PINS[name],"source:"+name)
    spec=importlib.util.spec_from_file_location("r17_saved_"+name[:-3],p)
    m=importlib.util.module_from_spec(spec)
    exec(compile(b,str(p),"exec",optimize=sys.flags.optimize),vars(m))
    return m

def inventory(repo,rel,z,expected_hash,size,expected_count,receipt_pin):
    base=repo/rel;receipt=base/"receipt.json";r=read(receipt)
    need(blob(receipt.read_bytes())==receipt_pin,"receipt_pin")
    need(len(z.read_bytes())==size and sha(z.read_bytes())==expected_hash,"artifact_bytes")
    committed={}
    for line in git(repo,"ls-tree","-r","-z","HEAD","--",rel).split(b"\0"):
        if not line:continue
        metadata,path=line.split(b"\t",1);mode,kind,pin=metadata.decode().split()
        need(mode=="100644" and kind=="blob","regular_git_file")
        key=path.decode()[len(rel)+1:];committed[key]=pin
    expected=r["files"]
    need(len(expected)==expected_count and set(committed)==set(expected)|{"receipt.json"},"exact_Git_inventory")
    with zipfile.ZipFile(z) as a:
        infos=[i for i in a.infolist() if not i.is_dir()]
        names=[i.filename for i in infos]
        need(len(names)==len(set(names))==expected_count and set(names)==set(expected)
             and a.testzip() is None,"ZIP_inventory_and_CRC")
        for i in infos:
            key=i.filename;q=PurePosixPath(key)
            need(not q.is_absolute() and ".." not in q.parts and q.as_posix()==key,"archive_path")
            p=base/key
            need(p.is_file() and not p.is_symlink(),"regular_evidence_file")
            b=p.read_bytes()
            need(b==a.read(i) and sha(b)==expected[key] and blob(b)==committed[key],"exact_bytes:"+key)
    need(blob(receipt.read_bytes())==committed["receipt.json"],"receipt_git_binding")
    return dict(status="PASS",members=expected_count,git_blobs=expected_count+1,
        artifact_sha256=expected_hash,artifact_bytes=size,receipt_blob=receipt_pin,
        ZIP_CRC="PASS",all_exact_bytes=True)

def audit(repo,z16,z15,out):
    a16=inventory(repo,REL16,z16,"43e28c4c74b5b34ebc820891946a5016d4b8cbf4f454afd7d8239b9d3a1748d1",
                  6179336,939,"a79af9e7fe6e27aeb956c56180c7d24cc9c2bb5c")
    # R15's receipt contains 20 archive file hashes, and itself is the 21st Git blob.
    a15=inventory(repo,REL15,z15,"f7e4c15cc83cb66a01239b6942f02374ca54e1b9c76e958aecd73f92eb54bff7",
                  144730,20,R15_RECEIPT)
    base=repo/REL16;ctrl=base/"r17-control-evidence";receipt=read(base/"receipt.json")
    need(receipt["tested_head"]=="05665f1345212a0d79d613cca0dbe962b4d861d5"
         and receipt["status"]=="R66_R17_R10_COST_OBSERVATION_FAILURE"
         and receipt["serializer_selected"] is None and receipt["cycle_records"]["candidate"]=={}
         and receipt["full_original_native_oracle_completed"] is False,"retained_failed_scope")
    active=bound("r66_r17_r16_active_observation.py")
    integration=bound("r66_r17_r16_native_child_integration.py")
    trial=bound("r66_r17_r16_trial_audit.py")
    native=bound("r66_r17_r10_native_cost_observer.py")
    for path,pin in integration.SOURCE_PINS.items():
        need(git(repo,"rev-parse",ROOT+":"+path).decode().strip()==pin,"fixed_native_source")
    for path,pin in native.SOURCE_PINS.items():
        need(git(repo,"rev-parse",ROOT+":"+path).decode().strip()==pin,"fixed_cost_source")
    saved=read(base/"r66-r17-r16-active-audit.json")
    # Invoke the original saved-prefix audit on an isolated exact copy,
    # without modifying the immutable historical packet.
    with tempfile.TemporaryDirectory(prefix="r17_saved_active_") as td:
        candidate=Path(td)/"candidate";control=Path(td)/"control"
        candidate.mkdir();control.mkdir()
        for p in ctrl.glob("reexecution/replay/*/r66-r17-*.jsonl"):
            if "r66-r17-r16-active-" not in p.name and "r66-r17-child-" not in p.name:continue
            q=control/p.relative_to(ctrl);q.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,q)
        again=active.audit(candidate,control)
        need(again==saved,"original_active_audit_exact_rederived")
    cycles={}
    for mode in ("normal","optimized"):
        row=read(ctrl/("r65-cycle-"+mode+".json"))
        c=trial.inspect_cycle(row,mode,receipt["boot"],1)
        need(c["status"]=="CENSORED_CPU_BUDGET"
             and c["total_cpu_usec"]==receipt["cycle_records"]["control"][mode]["total_cpu_usec"]
             and c["original_native_oracle_completed"] is False,"retained_CPU_censor")
        cycles[mode]=c
    groups={};counts=0;costs={"admin":[],"read":[]}
    for p in sorted(ctrl.glob("reexecution/replay/*/r66-r17-r16-active-*.jsonl")):
        rows=[json.loads(x) for x in p.read_bytes().splitlines()]
        need(len(rows)==4,"two_observations_per_worker")
        c=rows[0]["context"];ident=c["identity"];mode=c["mode"];kind=c["kind"]
        prefix=p.parent/("r66-r17-child-"+mode+"-"+str(ident["pid"])+".jsonl")
        pr=[json.loads(x) for x in prefix.read_bytes().splitlines()]
        integration._validate_checkpoint_schedule(pr)
        prev=None
        for row in pr:
            need(row["identity"]==ident and row["candidate_main_blob"]==receipt["main_blob"]
                 and row["plan_sha256"]==receipt["child_plan_sha256"],"saved_prefix_identity")
            native.validate_report(row["native_cost"],ident,previous=prev)
            prev=row["native_cost"];counts+=1
        contexts=sorted((p.parent/("r53-"+mode)).glob("context-*.json"))
        qualified_context_joined=False
        if kind=="old":
            need(len(contexts)==2,"two_saved_old_contexts")
            for f in contexts:
                s=read(f)["scope"]
                need(s["worker_identity"]["pid"]==ident["pid"]
                     and s["worker_identity"]["start_ticks"]==ident["start_ticks"]
                     and s["worker_identity"]["cgroup"]==ident["cgroup"]
                     and s["root_identity"]["pid"]==ident["parent_pid"]
                     and s["boot_id"]==ident["boot_id"],"old_context_join")
            qualified_context_joined=True
        else:
            need(kind=="fresh" and not contexts,"fresh_missing_context_retained")
        observations=[]
        for k in (0,2):
            plan,outcome=rows[k:k+2];ctx=plan["context"];channel=ctx["channel"]
            obs=outcome["observation"]
            need(channel==("admin" if k==0 else "read") and obs is not None
                 and ctx["identity"]==ident,"exact_sequence")
            before=next(r for r in pr if r["event"]==channel+"_before_send")
            after=next(r for r in pr if r["ipc_forwarded"][channel]>=1
                       and r["process_cpu_ns"]>=obs["process_cpu_ns"])
            need(before["process_cpu_ns"]<=ctx["process_cpu_ns"]<=obs["process_cpu_ns"]<=after["process_cpu_ns"]
                 and before["archive"]["calls"]<=obs["archive_calls"]<=after["archive"]["calls"]
                 and before["archive"]["total_cpu_ns"]<=obs["archive_total_cpu_ns"]<=after["archive"]["total_cpu_ns"],
                 "optional_observation_bracketed_by_mandatory_prefixes")
            value=outcome["measured_optional_cpu_ns_before_write"]
            costs[channel].append(value)
            observations.append(dict(channel=channel,cpu_ns_before_final_write=value,
                observation=obs,posterior=outcome["future_candidate"],
                before_sequence=before["sequence"],after_sequence=after["sequence"]))
        groups[mode+"-"+kind]=dict(identity=ident,prefix_rows=len(pr),
            original_context_joined=qualified_context_joined,
            original_context_status="OBSERVED_IDENTITY_JOIN" if qualified_context_joined else "NO_DATA_CPU_CENSORED",
            observations=observations,latest_seal_self_cpu_ns=pr[-1]["native_cost"]["targets"]["seal"]["counters"]["self_cpu_ns"],
            latest_seal_calls=pr[-1]["native_cost"]["targets"]["seal"]["counters"]["calls"])
    need(set(groups)=={"normal-old","normal-fresh","optimized-old","optimized-fresh"}
         and counts==116 and all(len(v)==4 for v in costs.values()),"exact_live_domain")
    cost_candidate={k:dict(n=len(v),observed_min_ns=min(v),observed_max_ns=max(v),
                           observed_median_ns=statistics.median(v),
                           planning_parameter_ns=2*max(v),
                           prediction_not_upper_bound=True,final_outcome_write_excluded=True)
                    for k,v in costs.items()}
    result=dict(schema="r66-r17-r17-saved-live-audit-v1",status="PASS",
        R16_artifact=a16,R15_artifact=a15,original_R16_active_audit_exact=True,
        original_R16_prefix_reports_validated=counts,actual_workers=4,optional_observations=8,
        historical_CPU_censors=cycles,worker_observations=groups,
        fresh_qualification_contexts_missing_preserved=True,
        prior_cost_prediction_ns=2000000,future_cost_model_candidate=cost_candidate,
        candidate_cost_rule="two times observed maximum; uncalibrated hypothesis for future validation",
        posterior_observations_pooled_as_independent=False,
        historical_failure_rewritten=False,original_native_adoption_gate_changed=False,**FLAGS)
    with (out/"r66-r17-r17-prior-live-audit.json").open("xb") as f:f.write(raw(result))
    return result

if __name__=="__main__":
    need(len(sys.argv)==5,"arguments")
    sys.stdout.buffer.write(raw(audit(*(Path(x).resolve() for x in sys.argv[1:]))))
