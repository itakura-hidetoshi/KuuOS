"""R23: preserve exact R22 non-adoption and rederive its complete prior audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,shutil,subprocess,sys,tempfile,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
E="87eaf0bf69ab67ba04002e68a1e8bd6b0ec809c1"
H="6e13f081c24b0ca905d7c4d58f2c6c4eb117e02c"
REL="research/minimal_core/evidence/integration/central-core-native-r66-r17-r22-r2-private-path-copy-49078132255-1"
ZIP="dde06cf922c17f924967b77aa02bee3529095a8728f88a5a015f5e8fa7f83ed9"
def need(x,why):
    if not x:raise ValueError("r23_prior:"+why)
def sha(x):return hashlib.sha256(x).hexdigest()
def blob(x):return hashlib.sha1(b"blob "+str(len(x)).encode()+b"\0"+x).hexdigest()
def read(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"path:"+p.name);return p.read_bytes()
def doc(p):return json.loads(read(p))
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def load(n,pin):
    p=HERE.with_name(n);b=read(p);need(blob(b)==pin,"source:"+n)
    s=importlib.util.spec_from_file_location("r23_prior_"+n[:-3],p)
    m=importlib.util.module_from_spec(s);sys.modules[s.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
def audit(repo,z22,z21,z20,z22r1):
    base=repo/REL;data=read(z22);rb=read(base/"receipt.json");r=json.loads(rb)
    need(len(data)==34401 and sha(data)==ZIP and blob(rb)=="d0093a790e8c0a921dcb9c0d3ebc2c48a42947dd"
         and r["tested_head"]==H and r["status"]=="R22_DIAGNOSTIC_COMPLETE" and r["R22_attempt"]==2
         and r["R22_R1_failure_reaudit_present"] is True and all(v=="success" for v in r["steps"].values())
         and r["native_cycle_executed"] is False,"R22_receipt")
    need(git(repo,"rev-parse",E+"^").decode().strip()==H
         and git(repo,"rev-parse","HEAD:"+REL)==git(repo,"rev-parse",E+":"+REL),"retained_tree")
    entries={}
    for row in git(repo,"ls-tree","-rz",E+":"+REL).split(b"\0"):
        if row:
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(mode=="100644" and kind=="blob" and Path(n).name==n and n not in entries,"Git_member")
            entries[n]=oid
    need(len(entries)==10 and set(entries)==set(r["files"])|{"receipt.json"},"inventory")
    with zipfile.ZipFile(z22) as a:
        names=[i.filename for i in a.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==10 and set(names)==set(entries) and a.testzip() is None,"CRC_members")
        for n in names:
            v=a.read(n)
            need(v==read(base/n) and blob(v)==entries[n] and (n=="receipt.json" or sha(v)==r["files"][n]),"exact_bytes:"+n)
    old=load("r66_r17_r22_private_path_copy.py","3f91a389efdb87ebf7899fa3fb0c437f96ec9d77")
    result=doc(base/"result.json")
    need(result==r["result"] and result["next_trial_candidate"]=="NO_CHANGE"
         and result["training"]["selected"] is None and result["heldout"]=={}
         and result["R21_NO_CHANGE_preserved"] is True,"R22_nonadoption")
    with tempfile.TemporaryDirectory(prefix="r23_R22_rederive_") as t:
        t=Path(t).resolve()
        required=("prior-audit.json","frozen.json","train-normal.json","train-optimized.json")
        for n in required:
            shutil.copyfile(base/n,t/n);need(read(t/n)==read(base/n),"exact_dependency:"+n)
        need({x.name for x in t.iterdir()}==set(required),"dependency_domain")
        need(old.finish(t)==result and doc(t/"result.json")==result,"R22_exact_rederived")
        need({x.name for x in t.iterdir()}==set(required)|{"result.json"},"output_domain")
    stats=result["training"]["stats"]
    need(len(stats)==4 and all(not v["pass_margin"] and v["total_nonworsening"] for v in stats.values())
         and sum(v["clone_calls"] for v in stats.values())==18432
         and sum(v["shared_steps"] for v in stats.values())==15360
         and sum(v["shared_edges"] for v in stats.values())==178176
         and sum(v["paired_replay_improvements"] for v in stats.values())==18
         and all(v["fallbacks"]==0 for v in stats.values()),"R22_limited_observation")
    faults={}
    for mode in ("normal","optimized"):
        f=doc(base/("train-"+mode+".json"))["faults"]
        need(f["every_prefix_from_scratch"]==26 and f["observable_alias_graphs"]==26
             and f["intermediate_version_comparisons"]==132 and f["signed_and_transition_refusals"]==14
             and f["cross_invocation_mutation_isolated"] is True and f["universal_refinement_claimed"] is False,"R22_finite_scope")
        faults[mode]=f
    oldprior=load("r66_r17_r22_r2_prior_audit.py","555a18474f18ac9c47ae8a0c7f3d299f9c8bbe10")
    p=oldprior.audit(repo,z21,z20,z22r1)
    need(p==doc(base/"prior-audit.json") and p["R21_NO_CHANGE_preserved"]
         and p["R22_R1_failure_reaudit"]["status"]=="R22_R1_PRE_TRAIN_FAILURE_RETAINED"
         and p["R20_archive_members"]==1654 and p["R20_prefix_rows"]=={"parent":235,"child":243}
         and p["R20_active_observations"]==16,"complete_prior_rederived")
    return dict(status="R22_NO_CHANGE_AND_COMPLETE_PRIOR_REAUDITED",R22_Git_files=10,
        R22_artifact_sha256=ZIP,R22_result_sha256=sha(read(base/"result.json")),R22_stats=stats,R22_finite_tests=faults,
        R22_NO_CHANGE_preserved=True,R22_heldout_not_executed=True,R21_NO_CHANGE_preserved=True,
        R22_R1_failure_preserved=True,R20_archive_members=1654,R20_four_CPU_censors_retained=True,
        R20_prefix_rows=p["R20_prefix_rows"],R20_active_observations=16,
        native_cycle_executed=False,authority=False,execution_permission=False,production_activation=False,
        independent_runner_certified=False)
if __name__=="__main__":
    need(len(sys.argv)==6,"args")
    print(json.dumps(audit(*(Path(x).resolve() for x in sys.argv[1:])),sort_keys=True,allow_nan=False))
