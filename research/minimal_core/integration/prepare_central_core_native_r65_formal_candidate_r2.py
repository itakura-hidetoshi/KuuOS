"""R64-R65 formal R2: exact candidate-root bounded-cycle live reexecution.
Historical worktrees authenticate prior evidence only. Actual R2/R64/R6
execution and R6 workers load the candidate source closure. Explicit adapters
bind candidate identity, retaining the original resource and wire checks.
No production activation. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,stat,subprocess,sys
from pathlib import Path,PurePosixPath
from contextlib import contextmanager
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="8fd7df23199f9a7dc048a529c5dd29b6ec20e253"
PARENT_TREE="a3a177393104c30313064179f02615fa851be77d"
BASE="071957504b510c9e92544f9b7f08d1f2c5f2b318"
BASE_TREE="ddfcd09f741e299d4731ccebd99e3e08dad03e76"
CANDIDATE="7866fa132c5eba34ce34863304330960bba92bac"
CTREE="e21f376d187f8e0c20d29c076c4c3dec2a6e4acb"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json"
MBLOB="5b353dedea054d75cd20815ee9439622e2da4b1f"
MSHA="5629b11a0432a5d7fa548149fadb44cbb92c98f2ece4aa4b052e63076555a730"
R1=E+"central-core-native-r65-formal-preparation-r1-48934389567-1/"
R1_TESTED="01333543ad15b7030dcf5cc7691492f10da2142e"
R1_RECEIPT="e2014e5abc5dd2596a4b2ddd591773189174e7ce"
R1_ZIP="b19517aeeac471f6607bfb139dbf3860bd1ec426a935e140020838303f1a4169"
R1_SOURCE="prepare_central_core_native_r65_formal_candidate_r1.py"
R1_BLOB="f604c00a6a6e6e1abb4498049e2583db44324935"
R6="r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
R6_TESTED="29f25121b8ec7dff9b7b8d5768a26a58075ed43d"
R6_TREE="5929d04b54bd350af12576bc67df5694277a4663"
R6_SANDBOX=E+"central-core-native-r21-r65-r6-48931342304-1/"
R6_EHEAD="1c805f1cd1d5aab912b3726d6177de241fb94c73"
R6_RECEIPT="852e1a2b2639bdf7375a931bf24267e1a8c895dd"
R6_ZIP="a703a58b0b21d3a698f9ec8b4d1d6f72f34ae6ff120897384b0a34f9cfbd4236"
R6_BOOT="aa1ac5cb-51e0-486d-b8a6-df8d1a72c6f2"
R6_RUNNER="GitHub Actions 1000448911"
I6="r65_bounded_whole_cycle_native_r6_independent.py"
I6_BLOB="5480fcb289a031fe3743b397355dc3eda96dcb85"
I6_TESTED="4255760b0d699e47d170ed8339d4a04a2ef9c3fc"
I6_EHEAD="4a3b3c6f79f358c4f82e618a3d6af1c54e9504d6"
I6_E=E+"central-core-native-r21-r65-r6-independent-48932802407-1/"
I6_RECEIPT="1f108ad3dfafb32e5a0c881e1780f52ed3c1c350"
I6_ZIP="61a60205a276016d0b97049a8179b2dcf92e3e425c53109e78a4c9754a7ddddf"
I6_SHA="7861dfeee1a7923afbe33c2b8a7e975fabe8448a4faca9fe11067531f99e2207"
I6_BOOT="bb41dfe7-9e2b-47c7-9741-4cfac39793ab"
I6_RUNNER="GitHub Actions 1000448915"
R2="r65_bounded_whole_cycle_native_r2.py"
R2_BLOB="cf7641f9a12b6aa7e7a417dff5f99b018c0f5717"
R3="r65_bounded_whole_cycle_native_r3.py"
R3_BLOB="6d02f84899f46bc2704bc6fa41c02b0d3763b113"
R64="r64_live_stale_request_rejection.py"
R64_BLOB="5b0f3a3d7725a45ea3b67743595f1f2ca6c5edcc"
I64="r64_live_stale_request_rejection_independent.py"
I64_BLOB="fed17406b94d10b8f67648fc94f10431caa1e92d"
R62="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
HIST_MAIN="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
HIST_TREE="eb12826b3ea259e30d17fd4135be8b514cb11166"
HERE=Path(__file__).resolve()
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError("r65formal:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*a,env=None,data=None):return subprocess.check_output(["git","-C",str(p),*a],env=env,input=data)
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def review():return load(HERE.parent/R1_SOURCE,R1_BLOB,"r65_formal_R1_review")
def source_manifest(root):
    b=(root/MANIFEST).read_bytes();m=json.loads(b)
    need(blob(b)==MBLOB and h(b)==MSHA and m["base"]==BASE and len(m["source_members"])==9,"manifest")
    need(root.name=="r64-fixed","candidate_R6_worker_path")
    for n,v in m["source_members"].items():
        p=root/n;need(p.is_file() and not p.is_symlink() and h(p.read_bytes())==v["sha256"] and blob(p.read_bytes())==v["git_blob"],"candidate_member:"+n)
    return m
def candidate_check(root):
    m=source_manifest(root)
    need(rev(root,"HEAD")==CANDIDATE and rev(root,"HEAD^{tree}")==CTREE and not git(root,"diff","--name-only","HEAD","--"),"candidate_identity")
    need(review().retained(root,"HEAD")==m["retained_prior_source_members"] and sum(m["retained_prior_source_members"].values())==176,"retained")
    return m
def historical_check(root):
    need(rev(root,"HEAD")==HIST_MAIN and rev(root,"HEAD^{tree}")==HIST_TREE and not git(root,"diff","--name-only","HEAD","--"),"historical_identity")
def fixture_check(root,out):
    rows=read(out/"candidate-fixture-inventory.json");need(len(rows)==17416,"fixture_count")
    for n,v in rows.items():
        q=PurePosixPath(n);p=root/n
        need(not q.is_absolute() and ".." not in q.parts and q.as_posix()==n and p.is_file() and not p.is_symlink() and h(p.read_bytes())==v["sha256"] and stat.S_IMODE(p.stat().st_mode)==v["mode"],"fixture:"+n)
    return rows
def distinct():
    need(boot() not in (R6_BOOT,I6_BOOT) and os.environ["RUNNER_NAME"] not in (R6_RUNNER,I6_RUNNER),"distinct_runner")
@contextmanager
def candidate_head():
    saved=os.environ["GITHUB_SHA"];os.environ["GITHUB_SHA"]=CANDIDATE
    try:yield saved
    finally:os.environ["GITHUB_SHA"]=saved
def r64_at(root):
    r=load(root/D/R64,R64_BLOB,"r65_formal_candidate_R64")
    r.MAIN64=CANDIDATE;r.TREE64=CTREE
    return r
def i64_at(root):
    r=load(root/D/I64,I64_BLOB,"r65_formal_candidate_I64")
    r.MAIN=CANDIDATE;r.TREE=CTREE
    return r
def stage(repo,ref,hist,root,out,a1,a6,ai):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R1_TESTED and rev(repo,BASE+"^{tree}")==BASE_TREE and rev(ref,"HEAD")==R6_TESTED and rev(ref,"HEAD^{tree}")==R6_TREE,"parent")
    distinct();historical_check(hist)
    arc=load(hist/D/R62,R62_BLOB,"r65_formal_archive")
    r1=arc.archive(repo,a1,R1,PARENT,R1_RECEIPT,R1_ZIP,4)
    need(r1["status"]=="R65_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS" and r1["source_review_certified"] is True and r1["candidate_live_reexecution_certified"] is False and r1["candidate_commit"]==CANDIDATE and r1["candidate_tree"]==CTREE and r1["candidate_manifest_blob"]==MBLOB and r1["candidate_manifest_sha256"]==MSHA and r1["current_base_matches"] is True,"R1_scope")
    s=arc.archive(repo,a6,R6_SANDBOX,R6_EHEAD,R6_RECEIPT,R6_ZIP,691)
    i=arc.archive(repo,ai,I6_E,I6_EHEAD,I6_RECEIPT,I6_ZIP,694)
    need(s["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS" and s["tested_head"]==R6_TESTED and s["runner"]==R6_RUNNER and s["independent_runner_certified"] is False,"sandbox_scope")
    need(h((repo/I6_E/"receipt.json").read_bytes())==I6_SHA and i["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_INDEPENDENT_PASS" and i["tested_head"]==I6_TESTED and i["independent_boot"]==I6_BOOT and i["runner"]==I6_RUNNER and i["independent_runner_certified"] is True and i["sandbox_projection_exact"] is True and i["fixed_R6_source_blob"]==R6_BLOB and i["current_base_matches"] is True,"independent_scope")
    oracle=load(repo/D/I6,I6_BLOB,"r65_formal_historical_oracle")
    prior=oracle.audit(repo,repo/I6_E,I6_TESTED,I6_BOOT)
    sandbox=oracle.audit(repo,repo/R6_SANDBOX,R6_TESTED,R6_BOOT)
    need(prior==read(repo/I6_E/"r65-r6-independent-current-audit.json") and sandbox==read(repo/I6_E/"r65-r6-independent-prior-audit.json")["audit"] and prior["raw"]["projection"]==sandbox["raw"]["projection"] and prior["history"]==sandbox["history"],"prior_rederived")
    put(out/"r65-formal-prior-audit.json",dict(R1_members=4,sandbox_members=691,independent_members=694,exact_git_bytes=True,prior_boot=I6_BOOT,prior_runner=I6_RUNNER,prior=prior,sandbox=sandbox,**FLAGS))
    mb=(repo/R1/"candidate-manifest.json").read_bytes();m=json.loads(mb);r=review()
    need(blob(mb)==MBLOB and h(mb)==MSHA,"manifest_bytes")
    adds={n:v["git_blob"] for n,v in m["source_members"].items()}
    need(len(adds)==9 and all(blob((repo/n).read_bytes())==v==rev(repo,PARENT+":"+n) for n,v in adds.items()),"source_pins")
    need(git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()==MBLOB and r.tree(repo,BASE,{**adds,MANIFEST:MBLOB})==CTREE,"reconstructed_tree")
    diff=git(repo,"diff","--no-renames","--name-status",BASE,CTREE).decode().splitlines()
    need(len(diff)==10 and set(diff)=={"A\t"+n for n in (*adds,MANIFEST)},"append_only")
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-12T00:00:00Z","GIT_COMMITTER_DATE":"2026-12-12T00:00:00Z"}
    c=git(repo,"commit-tree",CTREE,"-p",BASE,"-m","R64-R65 fixed formal source-review candidate",env=env).decode().strip()
    need(c==CANDIDATE and not root.exists(),"candidate_commit")
    root.parent.mkdir(parents=True,exist_ok=True);git(repo,"worktree","add","--detach",str(root),c)
    candidate_check(root)
    live=out/"reexecution";rows=fixture_check(hist,live)
    for n,v in sorted(rows.items()):
        src=hist/n;dst=root/n;b=src.read_bytes();mode=v["mode"]
        need(not dst.is_symlink() and h(b)==v["sha256"],"copy_fixture:"+n)
        if dst.exists():need(dst.is_file() and dst.read_bytes()==b and stat.S_IMODE(dst.stat().st_mode)==mode,"fixture_collision:"+n)
        else:
            dst.parent.mkdir(parents=True,exist_ok=True)
            with dst.open("xb") as f:f.write(b)
            dst.chmod(mode)
    fixture_check(root,live);candidate_check(root);historical_check(hist)
    # Preserve the exact historical staging record at a distinct path;
    # never relabel it as the candidate's live binding.
    old=live/"r64-binding.json";old_bytes=old.read_bytes();v=json.loads(old_bytes)
    need(v["canonical_main"]==HIST_MAIN and v["canonical_tree"]==HIST_TREE and v["root"]==str(hist),"historical_binding")
    preserved=live/"r64-historical-binding.json";need(not preserved.exists(),"binding_collision");old.rename(preserved)
    need(preserved.read_bytes()==old_bytes,"preserve_historical_binding")
    put(old,dict(v,canonical_main=CANDIDATE,canonical_tree=CTREE,root=str(root),verification_head=CANDIDATE,formal_adapter_head=os.environ["GITHUB_SHA"],historical_reference_root=str(hist),historical_binding_sha256=h(old_bytes),candidate_context=True))
    put(out/"r65-formal-candidate-binding.json",dict(candidate_commit=CANDIDATE,candidate_tree=CTREE,base=BASE,root=str(root),manifest_blob=MBLOB,verification_head=os.environ["GITHUB_SHA"],wire_subject_head=CANDIDATE,historical_reference_root=str(hist),historical_reference_head=HIST_MAIN,source_members=9,retained_sources=176,fixture_members=len(rows),historical_binding_sha256=h(old_bytes),R6_source_blob=R6_BLOB,**FLAGS))
def boundary(root,out,label):
    candidate_check(root);fixture_check(root,out/"reexecution")
    b=read(out/"r65-formal-candidate-binding.json")
    need(b["root"]==str(root) and b["verification_head"]==os.environ["GITHUB_SHA"] and b["wire_subject_head"]==CANDIDATE,"candidate_boundary")
    with candidate_head():r64_at(root).boundary(root,out/"reexecution",label)
    put(out/("r65-formal-boundary-"+label+".json"),dict(label=label,candidate_commit=CANDIDATE,candidate_tree=CTREE,root=str(root),worker_entrypoint=str(root/D/R6),wire_subject_head=CANDIDATE,verification_head=os.environ["GITHUB_SHA"],fixture_members=17416,**FLAGS))
def cycle(op,fixed,root,out,mode,uid,gid,*args):
    need(fixed==root and root.parent/"r64-fixed"==root and mode in MODES and os.geteuid()==0,"live_scope")
    source_manifest(root)
    b=read(out/"r65-formal-candidate-binding.json")
    need(b["root"]==str(root) and b["candidate_commit"]==CANDIDATE and b["candidate_tree"]==CTREE and b["wire_subject_head"]==args[1]==CANDIDATE,"live_binding")
    r6=load(root/D/R6,R6_BLOB,"r65_formal_live_R6")
    v=load(root/D/R2,R2_BLOB,"r65_formal_live_R2")
    need((v.CPU,v.WALL,v.SUP,v.SERVICE,v.POLL)==(180000000,240000000000,5000000,10000000,.02),"unchanged_budget")
    # R2 outer reenters this adapter after the original namespace creation.
    # The exact R6 redirect uses its own candidate-root __file__, so both
    # actual workers enter the reviewed R6 source, not a historical checkout.
    v.__file__=str(HERE);v.table=lambda path:r6.fast_table(v.__dict__,path)
    if op=="outer":v.outer(root,root,out,mode,uid,gid,*args)
    else:
        original=v.load
        def loader(path,sha,name):
            r=original(path,sha,name)
            if name=="exact_r64_cycle":
                need(path==root/D/R64 and sha==R64_BLOB,"candidate_R64_entry")
                r.MAIN64=CANDIDATE;r.TREE64=CTREE
                r6.install_cycle(r,root,root)
            return r
        v.load=loader
        put(out/("r65-formal-inner-binding-"+mode+".json"),dict(root=str(root),candidate_commit=CANDIDATE,candidate_tree=CTREE,boot=boot(),pid=os.getpid(),R2_entrypoint=str(root/D/R2),R2_blob=R2_BLOB,R64_entrypoint=str(root/D/R64),R64_blob=R64_BLOB,R6_entrypoint=str(root/D/R6),R6_blob=R6_BLOB,**FLAGS))
        v.inner(root,root,out,mode,uid,gid,args[0],args[1],int(args[2]))
def finish(repo,ref,hist,root,out):
    distinct();candidate_check(root);historical_check(hist);fixture_check(root,out/"reexecution")
    prior=read(out/"r65-formal-prior-audit.json")
    need(prior["exact_git_bytes"] is True and prior["independent_members"]==694 and prior["prior_boot"]==I6_BOOT,"prior")
    binding=read(out/"r65-formal-candidate-binding.json");verify_head=os.environ["GITHUB_SHA"]
    need(binding["verification_head"]==verify_head and binding["root"]==str(root) and binding["candidate_tree"]==CTREE,"final_binding")
    for mode in MODES:
        b=read(out/("r65-formal-inner-binding-"+mode+".json"));c=read(out/("r65-cycle-"+mode+".json"))
        need(b["root"]==str(root) and b["candidate_commit"]==CANDIDATE and b["candidate_tree"]==CTREE and b["boot"]==c["boot"]==boot() and b["pid"]==c["inner_pid"] and b["R6_entrypoint"]==str(root/D/R6) and b["R6_blob"]==R6_BLOB,"inner_binding")
        for suffix in ("before","after"):
            a=read(out/("r65-formal-boundary-"+mode+"-"+suffix+".json"))
            need(a["candidate_tree"]==CTREE and a["root"]==str(root) and a["verification_head"]==verify_head and a["wire_subject_head"]==CANDIDATE,"boundary")
    # All live oracles come from the candidate. Historical relation checks
    # still use the unchanged historical roots; their outputs remain labeled.
    hr2=hist.parent/"r65-r2-fixed";hr3=hist.parent/"r65-r3-fixed";hr64=hist.parent/"r64-fixed";hf62=hist.parent/"r64-r62-fixed"
    r6=load(root/D/R6,R6_BLOB,"r65_formal_R6_final")
    v=load(root/D/R2,R2_BLOB,"r65_formal_R2_final")
    historical_v=load(hr2/D/R2,R2_BLOB,"r65_historical_R2_relation")
    original_main=r6.main_relation
    def main_relation(repo0,root0):
        need(root0==root,"R6_candidate_relation");candidate_check(root)
        return original_main(repo0,hist)
    r6.main_relation=main_relation
    def relation(repo0,root0,fixed0):
        need(root0==root and fixed0==hr64,"R2_candidate_relation");candidate_check(root)
        return historical_v.canonical_relation(repo0,hist,fixed0)
    v.canonical_relation=relation;v.FIXED_MAIN=CANDIDATE;v.FIXED_TREE=CTREE
    original_load=v.load
    def loader(path,sha,name):
        if name=="raw_wire_independent":
            need(sha==I64_BLOB,"R2_wire_pin");return i64_at(root)
        return original_load(path,sha,name)
    v.load=loader
    def r2_at(p):
        need(p==hr2 and rev(p,"HEAD")==r6.R2_TESTED,"R2_reference");return v
    r6.r2_at=r2_at
    original_r3=r6.r3_at
    def r3_at(p):
        need(p==hr3,"R3_reference")
        r=original_r3(p);original=r.fixed_check
        def check(repo0,r20,fixed0,root0):
            need(root0==root,"R3_candidate_relation");candidate_check(root)
            return original(repo0,r20,fixed0,hist)
        r.fixed_check=check;return r
    r6.r3_at=r3_at
    i=load(root/D/I6,I6_BLOB,"r65_formal_I6")
    iload=i.load
    def independent_load(path,sha,name):
        if name=="r65i_raw_wire":
            need(sha==I64_BLOB,"independent_wire_pin");return i64_at(root)
        return iload(path,sha,name)
    i.load=independent_load
    with candidate_head():
        r64_at(root).finish(hr64,hf62,root,out/"reexecution")
        r6.finish(ref,hr2,hr64,root,out)
        a=i.audit(root,out,CANDIDATE,boot())
    old=prior["prior"]
    need(old["raw"]["projection"]==a["raw"]["projection"] and old["history"]==a["history"] and a["boot"]==boot() and a["boot"] not in (R6_BOOT,I6_BOOT),"same_semantics")
    fields=("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")
    for mode in MODES:
        need(all(old["raw"]["mode_stats"][mode][k]!=a["raw"]["mode_stats"][mode][k] and prior["sandbox"]["raw"]["mode_stats"][mode][k]!=a["raw"]["mode_stats"][mode][k] for k in fields),"fresh_bytes:"+mode)
    put(out/"r65-formal-candidate-audit.json",a)
    r=read(out/"r65-r6-result.json")
    need(r["fixed_execution_main"]==CANDIDATE and r["fixed_execution_tree"]==CTREE and r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==r["actual_new_completed_operations"]==r["actual_stale_request_refusals"]==2 and r["old_completion_receipts"]==0,"candidate_result")
    candidate_check(root);fixture_check(root,out/"reexecution");historical_check(hist)
    result=dict(r,status="R65_FORMAL_PREPARATION_R2_CANDIDATE_LIVE_REEXECUTION_PASS",base=BASE,base_tree=BASE_TREE,candidate_commit=CANDIDATE,candidate_tree=CTREE,candidate_manifest_blob=MBLOB,candidate_manifest_sha256=MSHA,source_review_certified=True,candidate_live_reexecution_certified=True,governance_certified=False,formal_candidate_ready_for_governance_review=False,candidate_root=str(root),wire_subject_head=CANDIDATE,verification_head=verify_head,source_members=9,retained_sources=176,fixture_members=17416,R6_source_blob=R6_BLOB,historical_reference_main=HIST_MAIN,historical_reference_tree=HIST_TREE,historical_relations_are_reference_only=True,identity_adapter_only=True,prior_independent_members=694,prior_sandbox_members=691,prior_R1_members=4,distinct_runner_boot=True,fresh_boot=boot(),fresh_runner=os.environ["RUNNER_NAME"],prior_semantic_projection_exact=True,candidate_audit_sha256=h((out/"r65-formal-candidate-audit.json").read_bytes()),candidate_source_unchanged=True,full_live_dependency_closure_certified=False)
    put(out/"r65-formal-result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4])
    elif op in ("outer","inner"):cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
