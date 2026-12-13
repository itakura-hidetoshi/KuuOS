"""R21: exact R20 archive and original prefix validators, no live replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE=Path(__file__).resolve()
EVIDENCE="f22c6d1f13a11a5bc44e254fa71b1e5a62249957"
TARGET="14fd9c79de3b522a34e13898537e85fe1ce8d65f"
REL="research/minimal_core/evidence/integration/central-core-native-r66-r17-r20-guarded-native-type-walk-49073867017-1"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
ZIP_SHA="2190186054baf5c40285e700fb2d8bf87994b1e685ca5b536f2837c4899e29e4"
PINS={
 "r66_r17_r20_trial_audit.py":"a756eb748e38f169f840aac61e252d3b95c3f012",
 "r66_r17_r20_native_child_integration.py":"1f7d857bd8537deef5348021c9e01b3ccf31356a",
 "r66_r17_r20_native_cost_observer.py":"4199c09144918fc6292c8a12113ebe3ff66f2095",
 "r66_r17_r14_native_cost_observer.py":"ef6edc70f2fcd93abbe4be69d73b65902ef7b283",
 "r66_r17_r10_parent_cost_checkpoints.py":"56d3650bcd0ee4f9899502d1546e156f0d6b9f47",
 "r66_r17_r6_wrapper_cost_observer.py":"c02bc6922d7f239222a530db69f79b89da12a563",
 "r66_r17_r8_wrapper_aux_cost_observer.py":"a5209776dbe7fcfea75deb5e655bb41a19f1f9c1",
 "r66_r17_r16_active_observation.py":"64c5758873164c33aa6d7db165419c0f77dec724"}
def need(ok,why):
    if not ok:raise ValueError("r21_prior:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"file:"+p.name)
    return p.read_bytes()
def doc(p):return json.loads(read(p))
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def load(name):
    p=HERE.parent/name;b=read(p)
    need(blob(b)==PINS[name],"source:"+name)
    spec=importlib.util.spec_from_file_location("r21_saved_"+name[:-3],p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m))
    return m
def audit(repo,z,out):
    base=repo/REL
    receipt_bytes=read(base/"receipt.json");r=json.loads(receipt_bytes)
    need(blob(receipt_bytes)=="74bd94fdf41681be997ab84ce72a1f60e5d0799b","receipt")
    need(r["tested_head"]==TARGET and r["status"]=="R66_R17_R20_CANDIDATE_NATIVE_FAILURE"
         and r["cost_observation_status"]=="PREFIX_COST_OBSERVATIONS_REDERIVED"
         and r["candidate_original_native_oracle_completed"] is False
         and r["control_original_native_oracle_completed"] is False
         and r["completed_control_performance_available"] is False
         and r["R18_R1_failure_reaudit_present"] is True
         and r["R20_R19_R18_reaudit_present"] is True and r["R20_preflight_admission_present"] is True
         and r["R20_type_walk_native_adopted"] is False,"retained_failure")
    need(git(repo,"rev-parse",EVIDENCE+"^").decode().strip()==TARGET
         and git(repo,"rev-parse","HEAD:"+REL)==git(repo,"rev-parse",EVIDENCE+":"+REL),"retained_tree")
    need(len(read(z))==9585634 and sha(read(z))==ZIP_SHA,"archive_bytes")
    entries={}
    for row in git(repo,"ls-tree","-rz",EVIDENCE+":"+REL).split(b"\0"):
        if row:
            meta,key=row.split(b"\t",1);mode,kind,oid=meta.decode().split();key=key.decode()
            need(mode=="100644" and kind=="blob" and key not in entries,"Git_inventory")
            entries[key]=oid
    need(len(r["files"])==1654 and set(entries)==set(r["files"])|{"receipt.json"}
         and entries["receipt.json"]==blob(receipt_bytes),"exact_inventory")
    with zipfile.ZipFile(z) as a:
        names=[i.filename for i in a.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==1654 and set(names)==set(r["files"]) and a.testzip() is None,"CRC_members")
        for key in names:
            p=PurePosixPath(key)
            need(not p.is_absolute() and ".." not in p.parts and p.as_posix()==key,"archive_path")
            b=a.read(key)
            need(b==read(base/key) and sha(b)==r["files"][key] and blob(b)==entries[key],"exact_bytes:"+key)
    trial=load("r66_r17_r20_trial_audit.py");integration=load("r66_r17_r20_native_child_integration.py")
    wrapper=load("r66_r17_r6_wrapper_cost_observer.py");aux=load("r66_r17_r8_wrapper_aux_cost_observer.py")
    checkpoints=load("r66_r17_r10_parent_cost_checkpoints.py")
    native={"candidate":load("r66_r17_r20_native_cost_observer.py"),"control":load("r66_r17_r14_native_cost_observer.py")}
    cost=doc(base/"r66-r17-r10-cost-audit.json")
    need(sha(read(base/"r66-r17-r10-cost-audit.json"))==r["cost_audit_sha256"]
         and cost["pairs"]==8 and cost["parent_records"]==235 and cost["child_records"]==243
         and not cost["pair_failures"] and cost["cycle_records"]==r["cycle_records"],"saved_cost_binding")
    cycles={};counts={"child":0,"parent":0};prefixes={};ids=set()
    outcomes=doc(base/"r66-r17-r4-trial-outcomes.json")
    for arm in ("control","candidate"):
        ar=base if arm=="candidate" else base/"r17-control-evidence"
        for mode in ("normal","optimized"):
            raw=read(ar/("r65-cycle-"+mode+".json"))
            attempt=outcomes["trials"][arm][mode]
            need(sha(raw)==attempt["cycle_sha256"],"cycle_hash")
            row=trial.inspect_cycle(json.loads(raw),mode,r["boot"],attempt["exit_code"])
            saved=r["cycle_records"][arm][mode]
            need(all(saved[k]==v for k,v in row.items()) and row["status"]=="CENSORED_CPU_BUDGET","four_CPU_censors")
            cycles[arm+"-"+mode]=row
            for kind,sub in (("old","crash"),("fresh","fresh")):
                key=arm+"-"+mode+"-"+kind;pair=cost["parent_child_pairs"][key];directory=ar/"reexecution/replay"/sub
                need(pair["identity_joined"] is True and pair["original_context_status"]=="ORIGINAL_CONTEXT_IDENTITY_JOINED","saved_scope_join")
                rows={}
                for domain in ("child","parent"):
                    desc=pair[domain+"_stream"];b=read(directory/desc["path"])
                    need(sha(b)==desc["sha256"] and blob(b)==desc["git_blob"] and len(b)==desc["bytes"],"stream_bytes")
                    rows[domain]=[json.loads(x) for x in b.splitlines()]
                    need(len(rows[domain])==desc["records"],"stream_count")
                    counts[domain]+=len(rows[domain])
                ctx=pair["parent_context"];ident=pair["child_identity"]
                inc=(ident["boot_id"],ident["pid"],ident["start_ticks"])
                need(inc not in ids and ident["boot_id"]==r["boot"] and ident["parent_pid"]==ctx["pid"],"worker_incarnation")
                ids.add(inc)
                need(checkpoints.validate_rows(rows["parent"],ctx)==pair["parent_prefix_validation"],"parent_schedule")
                integration._validate_checkpoint_schedule(rows["child"])
                prior=paux=pnative=None
                for x in rows["parent"]:
                    need(x["context"]==ctx and row["start_ns"]<=x["monotonic_ns"]<=row["end_ns"],"parent_scope")
                    wrapper.validate_report(x["wrapper_cost"],ctx["pid"],expected_thread=ctx["thread_id"],previous=prior,expected_observer_blob=PINS["r66_r17_r6_wrapper_cost_observer.py"])
                    aux.validate_report(x["wrapper_aux_cost"],ctx["pid"],expected_thread=ctx["thread_id"],previous=paux,expected_observer_blob=PINS["r66_r17_r8_wrapper_aux_cost_observer.py"])
                    prior=x["wrapper_cost"];paux=x["wrapper_aux_cost"]
                for x in rows["child"]:
                    need(x["identity"]==ident and x["trial"]==arm and x["mode"]==mode and x["kind"]==kind
                         and x["plan_sha256"]==r["child_plan_sha256"]
                         and row["start_ns"]<=x["monotonic_ns"]<=row["end_ns"],"child_scope")
                    nv=native[arm].validate_report(x["native_cost"],ident,previous=pnative)
                    pnative=x["native_cost"]
                need(pnative==pair["native_cost_latest"] and prior==pair["wrapper_cost_latest"]
                     and paux==pair["wrapper_aux_cost_latest"] and nv==pair["native_cost_validation"],"latest_reports")
                n=pnative.get("retained_observer_report",pnative);s=n["targets"]["seal"]["counters"]
                last=rows["child"][-1]
                walk=n.get("type_walk_contract")
                if arm=="candidate":
                    need(walk["calls"]>=s["calls"]>0 and walk["fallback_calls"]==0 and walk["source_contract_ok"] is True,"actual_R20_type_walk")
                else:need(walk is None,"control_original_type_walk")
                prefixes[key]=dict(seal_calls=s["calls"],seal_self_cpu_ns=s["self_cpu_ns"],
                    type_walk_calls=None if walk is None else walk["calls"],
                    type_walk_fallbacks=None if walk is None else walk["fallback_calls"],
                    step_calls=n["targets"]["step"]["counters"]["calls"],
                    step_inclusive_cpu_ns=n["targets"]["step"]["counters"]["inclusive_cpu_ns"],
                    step_self_cpu_ns=n["targets"]["step"]["counters"]["self_cpu_ns"],
                    step_seal_self_cpu_ns=n["seal_contexts"]["replay_step"]["self_cpu_ns"],
                    child_process_cpu_ns=last["process_cpu_ns"],
                    child_terminal=last["terminal"],read_returned=last["ipc_forwarded"]["read"],
                    archive_calls=last["archive"]["calls"],archive_hits=last["archive"]["hits"],
                    archive_guard_cpu_ns=last["archive"]["guard_cpu_ns"],
                    shared_encode_calls=prior["metrics"]["shared_encode_inclusive"]["calls"],
                    shared_encode_inclusive_cpu_ns=prior["metrics"]["shared_encode_inclusive"]["cpu_ns"],
                    parent_process_cpu_ns=rows["parent"][-1]["process_cpu_ns"])
    need(counts=={"child":243,"parent":235} and len(ids)==8,"all_prefix_reports")
    active=load("r66_r17_r16_active_observation.py")
    with tempfile.TemporaryDirectory(prefix="r21_R20_audit_") as t:
        t=Path(t).resolve();o=t/"candidate";c=t/"control";o.mkdir();c.mkdir()
        for original,dest in ((base,o),(base/"r17-control-evidence",c)):
            for p in original.glob("reexecution/replay/*/*.jsonl"):
                if not (p.name.startswith("r66-r17-r16-active-") or p.name.startswith("r66-r17-child-")):continue
                q=dest/p.relative_to(original);q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,q)
        again=active.audit(o,c)
        need(again==doc(base/"r66-r17-r16-active-audit.json") and len(again["findings"])==16,"active_exact_rederived")
    admission=doc(base/"r66-r17-r20-preflight-admission.json")
    need(admission["status"]=="ADMITTED_FOR_BOUNDED_NATIVE_DIAGNOSTIC"
         and len(admission["stats"])==8 and all(v["nonworsening"] for v in admission["stats"].values()),"R20_preflight_scope")
    return dict(status="R20_SAVED_EVIDENCE_REAUDITED",R20_preflight=admission["stats"],artifact_sha256=ZIP_SHA,archive_members=1654,
        Git_blobs=1655,CRC="PASS",exact_bytes=True,cycles=cycles,validated_prefix_rows=counts,
        worker_prefixes=prefixes,active_observations=16,active_audit_exact_rederived=True,
        full_native_oracle_completed=False,completed_performance_comparison=False,
        nested_CPU_added=False,original_context_join_claim_is_historical=True,
        current_native_execution_performed=False,authority=False,execution_permission=False,
        current_main_certified=False,independent_runner_certified=False)
if __name__=="__main__":
    need(len(sys.argv)==3,"arguments")
    print(json.dumps(audit(*(Path(x).resolve() for x in sys.argv[1:]),None),sort_keys=True,allow_nan=False))
