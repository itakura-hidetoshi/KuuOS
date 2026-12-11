"""R37 source/evidence preflight and semantic reconciliation.
No prior receipt is a substitute for the actual cgroup-scoped invocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys
from pathlib import Path
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
TREE="00f1bd628817bf0e9cd4f7b42b67eb6f29915dc2"
HISTORY="17e9f3d0cadb0de91bf51b6eae3eac7694b34ae9"
PARENT="research/minimal_core/evidence/integration/"
R36=PARENT+"reassembly-v9-r21-native-integration-r36-independent"
R4=PARENT+"reassembly-v9-r21-native-v022-r36-formal-preparation-r4"
MANIFEST="docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json"
def need(ok,why):
    if not ok: raise ValueError(why)
def h(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x): return (json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False)+"\n").encode()
def git(root,*args): return subprocess.check_output(["git","-C",str(root),*args])
def inventory(root,exclude=()):
    return {x.relative_to(root).as_posix():h(x.read_bytes()) for x in root.rglob("*")
            if x.is_file() and x.name not in exclude}
def receipt(root,relative,sha,count,status):
    d=root/relative; b=(d/"receipt.json").read_bytes(); j=json.loads(b)
    need(h(b)==sha and j["status"]==status and len(j["files"])==count and
         inventory(d,("receipt.json",))==j["files"],"r37_parent_receipt:"+relative)
    return j
def verify_sources(root):
    need(git(root,"rev-parse","HEAD").decode().strip()==MAIN and
         git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"r37_main_identity")
    data=(root/MANIFEST).read_bytes()
    need(blob(data)=="b7a58912858de5defc2ea70c95abb360ed9d39d0","r37_manifest")
    m=json.loads(data)
    need(len(m["source_members"])==95 and m["execution_permission"] is False and
         m["current_native_execution_eligibility"]=="HOLD","r37_manifest_scope")
    for name,row in m["source_members"].items():
        p=root/name
        b=os.fsencode(os.readlink(p)) if p.is_symlink() else p.read_bytes()
        need(blob(b)==row["git_blob"] and h(b)==row["sha256"],"r37_source_member:"+name)
    need(not git(root,"diff","--name-only","HEAD","--"),"r37_canonical_tracked_mutation")
    return m
def prepare(repo,root,out):
    m=verify_sources(root)
    r=receipt(repo,R36,"49e621c1c6ecbb11079ac2433fbf8d66865d2fdfa4df73d2bce4492711cc5986",219,
              "SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_INDEPENDENT_PASS")
    f=receipt(repo,R4,"222653467bbf31c83b6a3a2a30d766b8f30165921ba912bd5382d85197fc489d",240,
              "NATIVE_V022_R36_FORMAL_CANDIDATE_PREPARATION_PASS")
    need(r["independent_runner_certified"] is True and r["whole_worker_cpu_metered"] is False and
         f["prospective_merge_tree"]=="4a1dd87de7f80854febcc8a648da2bb5f9e81de2","r37_parent_scope")
    c=json.loads((repo/R4/"source-closure.json").read_bytes())
    images=json.loads((repo/R4/"historical-source-image-fixtures.json").read_bytes())
    names=c["test_only_source_members"]+list(images)
    need(len(names)==8 and not set(names)&set(m["source_members"]),"r37_fixture_scope")
    rows={}
    for name in names:
        b=git(repo,"show",HISTORY+":"+name); p=root/name
        need(not p.exists() and not p.is_symlink(),"r37_fixture_collision")
        p.parent.mkdir(parents=True,exist_ok=True)
        with p.open("xb") as fh: fh.write(b)
        p.chmod(0o444)
        if name in images: need(blob(b)==images[name]["git_blob"] and h(b)==images[name]["sha256"],"r37_image")
        rows[name]=h(b)
    for name in ("research/minimal_core/evidence","research/minimal_core/memoryos/data"):
        # The exact historical archive is staged outside the committed main tree.
        archive=git(repo,"archive",HISTORY,name)
        # Git archive content is trusted pinned repository data, not user upload.
        subprocess.run(["tar","-x","-C",str(root)],input=archive,check=True)
    verify_sources(root)
    # Verify the restored R36 receipt and all of its contents again in the worktree.
    receipt(root,R36,"49e621c1c6ecbb11079ac2433fbf8d66865d2fdfa4df73d2bce4492711cc5986",219,
            "SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_INDEPENDENT_PASS")
    rows.update({name: h((root/name).read_bytes()) for name in names})
    (out/"inputs.json").write_bytes(raw(dict(main=MAIN,main_tree=TREE,source_members=95,fixture_members=rows,
         r36_receipt_members=219,r4_receipt_members=240,staged_evidence=inventory(root/"research/minimal_core/evidence"),
         staged_memory=inventory(root/"research/minimal_core/memoryos/data"))))
def reconcile(root,out):
    verify_sources(root)
    inp=json.loads((out/"inputs.json").read_bytes())
    need(all(h((root/p).read_bytes())==v for p,v in inp["fixture_members"].items()),"r37_fixture_mutation")
    need(inventory(root/"research/minimal_core/evidence")==inp["staged_evidence"] and
         inventory(root/"research/minimal_core/memoryos/data")==inp["staged_memory"],"r37_history_mutation")
    reports={}
    flags=("authority","execution_permission","host_invoked","native_mission_event","production_activation","current_compute_admission","active_now","production_clock_validated","hard_preemption")
    for mode,why in (("normal",None),("optimized",None),("cpu","CPU_BUDGET"),("wall","WALL_BUDGET"),("nonzero","WORKER_NONZERO")):
        p=out/("cgroup-"+mode+".json"); d=json.loads(p.read_bytes())
        need(d["refusal"]==why and d["drained"] is True and d["source_main"]==MAIN and
             all(d[k] is False for k in flags) and d["current_native_execution_eligibility"]=="HOLD" and
             d["production_resource_policy"]=="HOLD" and d["native_promotion"]=="HOLD","r37_scope:"+mode)
        for k,v in d["cpu_delta"].items():
            need(type(v) is int and v>=0 and v==d["end_cpu"][k]-d["start_cpu"][k],"r37_delta")
        need(d["cpu_delta"]["usage_usec"]>0,"r37_cpu_empty")
        if why is None:
            q=out/("live-"+mode)
            b=(q/"independent-result.json").read_bytes(); j=json.loads(b)
            need(d["r36_result_sha256"]==h(b) and d["r36_observation_sha256"]==h((q/"fresh/integration-observations.json").read_bytes()) and
                 d["descendants_observed"]>0 and d["exit_code"]==0 and
                 d["cpu_delta"]["usage_usec"]<=d["limits"]["cpu_usec"] and d["elapsed_ns"]<=d["limits"]["wall_ns"] and
                 j["actual_worker_boots"]==1 and j["independent_integrated_observations"]==3 and
                 j["new_native_events"]==0 and j["current_native_execution_eligibility"]=="HOLD" and
                 all(j[k] is False for k in ("authority","execution_permission","host_invoked","production_activation")),"r37_r36_binding")
        elif mode=="cpu": need(d["cpu_delta"]["usage_usec"]>d["limits"]["cpu_usec"],"r37_cpu_refusal")
        elif mode=="wall": need(d["elapsed_ns"]>d["limits"]["wall_ns"],"r37_wall_refusal")
        else: need(d["exit_code"]==9,"r37_exit_refusal")
        reports[mode]=h(p.read_bytes())
    need(inventory(out/"live-normal",("resource-measurements.json",))==
         inventory(out/"live-optimized",("resource-measurements.json",)),"r37_mode_semantics")
    result=dict(status="R37_WHOLE_WORKER_OBSERVATION_SANDBOX_PASS",main=MAIN,main_tree=TREE,
        fixed_r36_members=219,fixed_r4_members=240,source_members=95,worker_boots=2,
        fresh_integrated_observations=6,actual_fault_refusals=3,normal_optimized_semantic_exact=True,
        measured_scope="dedicated_cgroup_v2_invocation_including_descendants",
        observation_not_capability=True,resource_receipt_sha256=reports,
        independent_runner_certified=False,current_native_execution_eligibility="HOLD",
        native_promotion="HOLD",production_resource_policy="HOLD",new_native_events=0,
        **{k:False for k in flags})
    (out/"result.json").write_bytes(raw(result));print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="prepare": prepare(*map(Path,sys.argv[2:]))
    elif op=="reconcile": reconcile(*map(Path,sys.argv[2:]))
    else: raise SystemExit("unknown operation")
