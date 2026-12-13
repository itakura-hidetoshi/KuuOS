"""R22 exact R21 NO_CHANGE and retained R20 evidence; no new Native replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,shutil,subprocess,sys,tempfile,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
E="c5df50ad930c1de951c1ef9781687dc61e03ffd3"
H="f7fdb79727568539cb2760dbc804024f4518ab97"
REL="research/minimal_core/evidence/integration/central-core-native-r66-r17-r21-exact-state-clone-49077341017-1"
ZIP="7dbd9d87ebc9e39ee2b2b307d2155140b81a5d8fb557fb71c3fcec50f905ea07"
def need(x,why):
    if not x:raise ValueError("r22_prior:"+why)
def sha(x):return hashlib.sha256(x).hexdigest()
def blob(x):return hashlib.sha1(b"blob "+str(len(x)).encode()+b"\0"+x).hexdigest()
def read(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"path");return p.read_bytes()
def doc(p):return json.loads(read(p))
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def load(n,pin):
    p=HERE.with_name(n);b=read(p);need(blob(b)==pin,"source:"+n)
    s=importlib.util.spec_from_file_location("r22_prior_"+n[:-3],p)
    m=importlib.util.module_from_spec(s);sys.modules[s.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
def reaudit_r1(repo,z22):
    """Bind actual saved unstarted R1; empty stdout is not an audit result."""
    rel="research/minimal_core/evidence/integration/central-core-native-r66-r17-r22-private-path-copy-49077913778-1"
    evidence="f3abf3427d6f7264ed9b7ceb3142558d4ddb1c5f"
    target="9be49c2f7fa3e7cef62410781960db9240171414"
    base=repo/rel
    rb=read(base/"receipt.json");r=json.loads(rb);archive=read(z22)
    need(len(archive)==17414 and sha(archive)=="95b39b3fe5ab780c5e0e18bd6ac71a7cac3dcac7e7f378efaa64a44808c4bca8"
         and blob(rb)=="24529d5fbff42cf1a24d8275b58c4b25ca1b96aa"
         and r["tested_head"]==target and r["run_id"]=="49077913778"
         and r["status"]=="R22_DIAGNOSTIC_FAILURE" and r["result"] is None
         and r["steps"]==dict(AUDIT="failure",BINDING="success",FINISH="skipped",HELDOUT="skipped",TRAIN="skipped")
         and all(r[k] is False for k in ("native_cycle_executed","full_original_native_oracle_completed",
             "performance_certified","independent_runner_certified","authority","execution_permission","production_activation")),"R22_R1_unstarted_receipt")
    need(git(repo,"rev-parse",evidence+"^").decode().strip()==target
         and git(repo,"rev-parse","HEAD:"+rel)==git(repo,"rev-parse",evidence+":"+rel),"R22_R1_retained_tree")
    entries={}
    for row in git(repo,"ls-tree","-rz",evidence+":"+rel).split(b"\0"):
        if row:
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(mode=="100644" and kind=="blob" and Path(n).name==n and n not in entries,"R22_R1_Git_member")
            entries[n]=oid
    need(len(entries)==5 and set(entries)==set(r["files"])|{"receipt.json"},"R22_R1_inventory")
    with zipfile.ZipFile(z22) as a:
        names=[i.filename for i in a.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==5 and set(names)==set(entries) and a.testzip() is None,"R22_R1_CRC_members")
        for n in names:
            v=a.read(n)
            need(v==read(base/n) and blob(v)==entries[n]
                 and (n=="receipt.json" or sha(v)==r["files"][n]),"R22_R1_exact_bytes:"+n)
    need(read(base/"prior-audit.json")==b""
         and "train-normal.json" not in entries and "result.json" not in entries,"R22_R1_no_completed_audit_or_trial")
    return dict(status="R22_R1_PRE_TRAIN_FAILURE_RETAINED",artifact_id=16660019293,Git_files=5,
        archive_sha256=sha(archive),receipt_blob=blob(rb),failed_head=target,evidence_commit=evidence,
        prior_audit_stdout_empty=True,training_not_executed=True,Native_not_executed=True,
        historical_failure_preserved=True,authority=False)

def audit(repo,z21,z20,z22):
    failure=reaudit_r1(repo,z22)
    base=repo/REL;b=read(z21);rb=read(base/"receipt.json");r=json.loads(rb)
    need(len(b)==36669 and sha(b)==ZIP and blob(rb)=="3fe05007c7a403d73aaf0d5647ec87585c8d140a"
         and r["tested_head"]==H and r["status"]=="R21_DIAGNOSTIC_COMPLETE"
         and all(v=="success" for v in r["steps"].values()) and r["native_cycle_executed"] is False,"R21_receipt")
    need(git(repo,"rev-parse",E+"^").decode().strip()==H
         and git(repo,"rev-parse","HEAD:"+REL)==git(repo,"rev-parse",E+":"+REL),"retained_tree")
    entries={}
    for row in git(repo,"ls-tree","-rz",E+":"+REL).split(b"\0"):
        if row:
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(mode=="100644" and kind=="blob" and Path(n).name==n and n not in entries,"Git_member")
            entries[n]=oid
    need(len(entries)==10 and set(entries)==set(r["files"])|{"receipt.json"},"inventory")
    with zipfile.ZipFile(z21) as a:
        names=[i.filename for i in a.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==10 and set(names)==set(entries) and a.testzip() is None,"CRC_members")
        for n in names:
            v=a.read(n)
            need(v==read(base/n) and blob(v)==entries[n] and (n=="receipt.json" or sha(v)==r["files"][n]),"exact_bytes:"+n)
    old=load("r66_r17_r21_exact_state_clone.py","557c6430bcc56bf7d4a7a26ee576d55d9f02b428")
    result=doc(base/"result.json")
    need(result==r["result"] and result["next_trial_candidate"]=="NO_CHANGE"
         and result["training"]["selected"] is None and result["heldout"]=={},"R21_nonadoption")
    with tempfile.TemporaryDirectory(prefix="r22_R21_rederive_") as t:
        t=Path(t).resolve()
        inputs=("prior-audit.json","frozen.json","train-normal.json","train-optimized.json")
        for n in inputs:
            shutil.copyfile(base/n,t/n)
            need(read(t/n)==read(base/n) and sha(read(t/n))==r["files"][n],"R21_exact_reconstruction_dependency:"+n)
        need({x.name for x in t.iterdir()}==set(inputs),"R21_reconstruction_input_domain")
        need(old.finish(t)==result and doc(t/"result.json")==result,"R21_exact_rederived")
        need({x.name for x in t.iterdir()}==set(inputs)|{"result.json"},"R21_reconstruction_output_domain")
    stats=result["training"]["stats"]
    need(len(stats)==4 and not stats["normal-observed"]["pass_margin"]
         and sum(v["paired_replay_improvements"] for v in stats.values())==24
         and sum(v["clone_calls"] for v in stats.values())==18432
         and all(v["fallbacks"]==0 for v in stats.values()),"R21_observed_partial_gain")
    retained=load("r66_r17_r21_saved_native_audit.py","a836f524e720c48fb56208f3effcc3f33e759c90")
    r20=retained.audit(repo,z20,None)
    need(r20==doc(base/"prior-audit.json") and r20["archive_members"]==1654
         and r20["validated_prefix_rows"]=={"parent":235,"child":243}
         and r20["active_observations"]==16,"R20_rederived")
    return dict(status="R21_NO_CHANGE_AND_R20_REAUDITED",R22_R1_failure_reaudit=failure,
        R21_rederived_dependencies=list(inputs),R21_Git_files=10,R21_artifact_sha256=ZIP,
        R21_result_sha256=sha(read(base/"result.json")),R21_stats=stats,R21_NO_CHANGE_preserved=True,
        R21_heldout_not_executed=True,R20_archive_members=1654,R20_prefix_rows=r20["validated_prefix_rows"],
        R20_active_observations=16,R20_four_CPU_censors_retained=True,current_Native_execution_performed=False,
        authority=False,execution_permission=False,production_activation=False,independent_runner_certified=False)
if __name__=="__main__":
    need(len(sys.argv)==5,"args")
    print(json.dumps(audit(*(Path(x).resolve() for x in sys.argv[1:])),sort_keys=True,allow_nan=False))
