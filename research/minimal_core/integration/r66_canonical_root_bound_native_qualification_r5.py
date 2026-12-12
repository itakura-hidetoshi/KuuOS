"""R66 R5: deterministic reconstruction of R3 CPU evidence; retain R4 reuse.
R4 stopped before live execution on nondeterministic ordering of ties in a
presentation-only inclusive top-20 table. Revalidate all exact bytes and all
raw sample counts, require the exact top-k rank relation, retain all tied
alternatives and a deterministic full-count representation. R4 remains failed.
The R4 live optimization code and resource contract are retained unchanged.
Revalidate R1-R4, including all raw R3 CPU stack samples. Reuse only an
immutable serialization string for an exact typed input to six pinned seal
functions. All original reads, guards, digest comparisons and authority
checks still execute. No process-shared or cross-invocation cache, no digest
as a key, and no failed serialization cached. Retain the full R65 oracle.
Retain exact R65 formal R2 verification, resource and real IPC checks.
Authenticate the prior formal live archive, preserve historical fixtures,
and run the merged canonical source root, not the old candidate root.
Cross-root historical requests are compared OFFLINE only; same-root stale
requests are actually transmitted. No general execution or production authority.
Derived from the retained formal R2 adapter a0efebaf82d114c21b23c6d02c82d58ea890cb93.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,stat,subprocess,sys,time,threading,pickle,math
from collections import Counter,OrderedDict
from pathlib import Path,PurePosixPath
from contextlib import contextmanager
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="8fd7df23199f9a7dc048a529c5dd29b6ec20e253"
PARENT_TREE="a3a177393104c30313064179f02615fa851be77d"
BASE="071957504b510c9e92544f9b7f08d1f2c5f2b318"
BASE_TREE="ddfcd09f741e299d4731ccebd99e3e08dad03e76"
OLD_CANDIDATE="7866fa132c5eba34ce34863304330960bba92bac"
OLD_CTREE="e21f376d187f8e0c20d29c076c4c3dec2a6e4acb"
CANDIDATE="78697db8eae1471c7291e5d3c8d204175c529a73"
CTREE="f2d111b66287503712e4722eb736583a3f1213d7"
R66_PARENT="4343ac6f41b51e3cbe10203217270c5a308fae46"
R66_PARENT_TREE="f53b8d0279b36389df1c9d6cce840c50de67acee"
R66_R3_EHEAD="c82cee00fec517ba61038619920857553e18f33b"
R66_R4_TESTED="a37b7345d2d82aa7dba1221763a31fb1a8ab470d"
R66_R4_BLOB="b362379e50f184c1a34c187fc249638e62f1bbaa"
R66_R4_SOURCE="r66_canonical_root_bound_native_qualification_r4.py"
R66_R4_E=E+"central-core-native-r66-r4-canonical-root-bound-native-qualification-48951082811-1/"
R66_R4_RECEIPT="ce0ebbfb0872ec09cf287451c1e66e3192d70a6c"
R66_R4_ZIP="185b956c481a2d4ca37ba93ca63fbdeef1f4df8c9ede52e9218a8a7f7a06badb"
R66_R4_BOOT="22d71f29-4dc9-4414-9bcf-2607171a2afd"
R66_R4_RUNNER="GitHub Actions 1000449162"
R66_R2_EHEAD="828e3ce27b8ab7f79af9cd58dd3b38c506cde1fd"
R66_R3_TESTED="33dfcaeb32127c044e1ec896af783cbc5b1d3b0a"
R66_R3_BLOB="65352ccc69a8326c9bfb7294064e9cd7aa00e2b7"
R66_R3_SOURCE="r66_canonical_root_bound_native_qualification_r3.py"
R66_R3_E=E+"central-core-native-r66-r3-canonical-root-bound-native-qualification-48948747460-1/"
R66_R3_RECEIPT="a8e6b7083aae70de89e6b84699ed2fd7d190222f"
R66_R3_ZIP="6ff1fc1c273f53afbfe44edfaea773f0c75525399c85c633086ad073085bff63"
R66_R3_BOOT="f2c9e347-721b-4fff-b38d-1063931dd6a3"
R66_R3_RUNNER="GitHub Actions 1000449157"
SEAL_PINS={
 "research/minimal_core/r33_r3/bound_archive.py":"d7d6f9d57e137c7df95295cef59a5a909a850bc2",
 "runtime/kuuos_minimal_core_reassembly_v9.py":"716af346ec734defa72e6e9942c2d2b99824f1d7",
 "runtime/kuuos_minimal_core_reassembly_v9_r20.py":"392206ff8913e4c0e98ab80d0e16b4bd101ce356",
 "research/minimal_core/r23/memory_image.py":"558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
 "research/minimal_core/r3/typed_handoff_adapter.py":"2bb836f8c4970adc56c27d18b465452046af6093",
 "research/minimal_core/memoryos/inputs.py":"aca97f457aeccb2146d19eecbfed83e73f67b1d2"}
SEAL_KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
CACHE_BYTES=64*1024*1024
CACHE_COUNT=512
KEY_MAX=1024*1024
RECHECK_EVERY=256
R66_R1_EHEAD="1d8f1cb697019ff35c1b71c360285c3700a1a7e4"
R66_R2_TESTED="e216404341745e2a1a322ff5c0be7b6dfce90cb4"
R66_R2_BLOB="2e536dcb3e0c153b3e8722662598e8c1449c9162"
R66_R2_SOURCE="r66_canonical_root_bound_native_qualification_r2.py"
R66_R2_E=E+"central-core-native-r66-r2-canonical-root-bound-native-qualification-48946131558-1/"
R66_R2_RECEIPT="6084507f3eef0786f2bbc1145e7a2240b3b96d14"
R66_R2_ZIP="69eb2631e23c28f8205e9023a918061f0b092daca12660e69a0fe5e2ac91662b"
R66_R2_BOOT="0026accb-a8f3-4f4d-b5db-a61401d11590"
R66_R2_RUNNER="GitHub Actions 1000449152"
PROFILE_INTERVAL=.5
R66_R1_TESTED="3fcf2374825f9e2b8ea9a58e733950f79c0b71a4"
R66_R1_BLOB="05f277bc7224913b7ad189c18a067d732f52515d"
R66_R1_SOURCE="r66_canonical_root_bound_native_qualification.py"
R66_R1_E=E+"central-core-native-r66-canonical-root-bound-native-qualification-48945256622-1/"
R66_R1_RECEIPT="a0b4ca4a8585e25c9d5a5b2d21097ea4e8dbbe4a"
R66_R1_ZIP="50af6fbf8abb42aefdfc6eaf1c3274e89f41029d4dd914c13dd1f00d63b04856"
R66_R1_BOOT="944efa4f-21a7-4cae-a7fe-d8a37aad5f85"
R66_R1_RUNNER="GitHub Actions 1000449150"
PRIOR_FORMAL_EHEAD="fc06e09e11ddfde62bee1f94dc82c736d60e0753"
PRIOR_TESTED="69436a33db0e932870561a6df9b9a50509f53f14"
PRIOR_E=E+"central-core-native-r65-formal-preparation-r2-48936537911-1/"
PRIOR_RECEIPT="3ee3039297ae8741d7961688a0732670ed2725ad"
PRIOR_SHA="212d336cf55e50e41a60dcabf9e26748b0bd5aecb33139937f10020750e31e56"
PRIOR_ZIP="1e95a1d4f2012833d257b0b8bd241b0a0c15a99c15a085099efb62c2c1479c19"
PRIOR_BOOT="39f3f7b3-5272-4787-8312-97b4e1fe92f1"
PRIOR_RUNNER="GitHub Actions 1000448926"
QI_ADDED="formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean"
R60I="r60_scoped_native_read_execution_independent.py"
R60I_BLOB="d194fa8e3787772ab8d32247444b334c9d552d30"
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
    if not ok:raise ValueError("r66:"+why)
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
        p=root/n;need(p.is_file() and not p.is_symlink() and h(p.read_bytes())==v["sha256"] and blob(p.read_bytes())==v["git_blob"]==rev(root,"HEAD:"+n),"candidate_member:"+n)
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
    need(boot() not in (R6_BOOT,I6_BOOT,PRIOR_BOOT,R66_R1_BOOT,R66_R2_BOOT,R66_R3_BOOT,R66_R4_BOOT) and os.environ["RUNNER_NAME"] not in (R6_RUNNER,I6_RUNNER,PRIOR_RUNNER,R66_R1_RUNNER,R66_R2_RUNNER,R66_R3_RUNNER,R66_R4_RUNNER),"distinct_runner")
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
def stage(repo,ref,hist,root,out,a1,a6,ai,ap,af,af2,af3,af4):
    need(rev(repo,"HEAD^")==R66_PARENT and rev(repo,R66_PARENT+"^{tree}")==R66_PARENT_TREE and rev(repo,R66_PARENT+"^")==R66_R4_TESTED and rev(repo,R66_R3_EHEAD+"^")==R66_R3_TESTED and rev(repo,R66_R2_EHEAD+"^")==R66_R2_TESTED and rev(repo,R66_R1_EHEAD+"^")==R66_R1_TESTED and rev(repo,PRIOR_FORMAL_EHEAD+"^")==PRIOR_TESTED and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R1_TESTED and rev(repo,BASE+"^{tree}")==BASE_TREE and rev(ref,"HEAD")==R6_TESTED and rev(ref,"HEAD^{tree}")==R6_TREE,"parent")
    distinct();historical_check(hist)
    arc=load(hist/D/R62,R62_BLOB,"r65_formal_archive")
    r1=arc.archive(repo,a1,R1,PARENT,R1_RECEIPT,R1_ZIP,4)
    need(r1["status"]=="R65_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS" and r1["source_review_certified"] is True and r1["candidate_live_reexecution_certified"] is False and r1["candidate_commit"]==OLD_CANDIDATE and r1["candidate_tree"]==OLD_CTREE and r1["candidate_manifest_blob"]==MBLOB and r1["candidate_manifest_sha256"]==MSHA and r1["current_base_matches"] is True,"R1_scope")
    s=arc.archive(repo,a6,R6_SANDBOX,R6_EHEAD,R6_RECEIPT,R6_ZIP,691)
    i=arc.archive(repo,ai,I6_E,I6_EHEAD,I6_RECEIPT,I6_ZIP,694)
    need(s["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS" and s["tested_head"]==R6_TESTED and s["runner"]==R6_RUNNER and s["independent_runner_certified"] is False,"sandbox_scope")
    need(h((repo/I6_E/"receipt.json").read_bytes())==I6_SHA and i["status"]=="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_INDEPENDENT_PASS" and i["tested_head"]==I6_TESTED and i["independent_boot"]==I6_BOOT and i["runner"]==I6_RUNNER and i["independent_runner_certified"] is True and i["sandbox_projection_exact"] is True and i["fixed_R6_source_blob"]==R6_BLOB and i["current_base_matches"] is True,"independent_scope")
    oracle=load(repo/D/I6,I6_BLOB,"r65_formal_historical_oracle")
    prior=oracle.audit(repo,repo/I6_E,I6_TESTED,I6_BOOT)
    sandbox=oracle.audit(repo,repo/R6_SANDBOX,R6_TESTED,R6_BOOT)
    need(prior==read(repo/I6_E/"r65-r6-independent-current-audit.json") and sandbox==read(repo/I6_E/"r65-r6-independent-prior-audit.json")["audit"] and prior["raw"]["projection"]==sandbox["raw"]["projection"] and prior["history"]==sandbox["history"],"prior_rederived")
    put(out/"r65-formal-prior-audit.json",dict(R1_members=4,sandbox_members=691,independent_members=694,exact_git_bytes=True,prior_boot=I6_BOOT,prior_runner=I6_RUNNER,prior=prior,sandbox=sandbox,**FLAGS))
    # A distinct runner must rederive the actual obstruction from every
    # persisted R1 member; successful staging cannot promote the failed run.
    f=arc.archive(repo,af,R66_R1_E,R66_R1_EHEAD,R66_R1_RECEIPT,R66_R1_ZIP,317)
    fd=repo/R66_R1_E
    need(rev(repo,R66_R1_TESTED+":"+D+R66_R1_SOURCE)==R66_R1_BLOB==blob((repo/D/R66_R1_SOURCE).read_bytes()),"R66_R1_source")
    need(f["status"]=="R66_R1_HOLD" and f["tested_head"]==R66_R1_TESTED and f["run_id"]=="48945256622" and f["runner"]==R66_R1_RUNNER and f["observed_main_at_publication"]==CANDIDATE and f["current_base_matches"] is True and f["canonical_scoped_live_reexecution_certified"] is f["canonical_scoped_qualification_observed"] is f["independent_runner_certified"] is False and all(f[k]==v for k,v in FLAGS.items()),"R66_R1_receipt")
    c=read(fd/"r65-cycle-normal.json")
    old=read(fd/"reexecution/replay/crash/r62-normal.json")
    hist1=read(fd/"reexecution/replay/crash/r65-r6-history-normal.json")
    admission=read(fd/"r65-fresh-admission-normal.json")
    need(c["boot"]==old["boot"]==hist1["boot"]==R66_R1_BOOT and c["mode"]=="normal" and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c["poll_interval_ms"]==20 and c["total_cpu_usec"]==180036607==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["monitor_cpu_usec"]==1716612 and c["elapsed_ns"]==177469029177 and c["refusal"]=="CPU_BUDGET" and c["exit_code"]==-9 and c["drained"] is c["kill_issued"] is True,"R66_R1_cycle")
    need(c["remaining_child_groups"] and all(g["populated"]==0 for g in c["remaining_child_groups"].values()),"R66_R1_residual_group_not_live")
    need(old["total_cpu_usec"]==90256044 and old["actual_service_sigkill"] is old["completion_unconfirmed"] is old["old_requests_refused"] is True and admission["remaining_cpu_usec"]==89631359,"R66_R1_old_budget")
    ar=hist1["records"][0]["archive"]
    need(hist1["audit_passed"] is True and ar["calls"]==ar["fresh_prefix_calls"]==663 and ar["hits"]==662 and ar["misses"]==1 and ar["actual_r22_inputs_calls"]==663 and ar["full_bytes_key"] is ar["fresh_prefix_every_reuse"] is True,"R66_R1_optimization_retained")
    fresh=fd/"reexecution/replay/fresh/r53-normal"
    need((fresh/"r59-use-07.json").is_file() and not (fresh/"r59-use-08.json").exists() and not (fresh/"r60-execution-use.json").exists() and not (fresh/"r64-stale-wire.json").exists() and not (fd/"r65-cycle-optimized.json").exists() and not (fd/"r66-result.json").exists(),"R66_R1_not_completed")
    need("whole_cycle_result:CPU_BUDGET" in (fd/"reexecution/replay/normal.log").read_text(),"R66_R1_failure_log")
    put(out/"r66-r2-prior-R1-audit.json",dict(archive_members=317,archive_sha256=R66_R1_ZIP,receipt_blob=R66_R1_RECEIPT,exact_git_bytes=True,prior_boot=R66_R1_BOOT,prior_runner=R66_R1_RUNNER,prior_cpu_usec=c["total_cpu_usec"],prior_old_cpu_usec=old["total_cpu_usec"],prior_elapsed_ns=c["elapsed_ns"],prior_archive_calls=ar["calls"],prior_archive_hits=ar["hits"],prior_last_fresh_stage=7,prior_R1_remains_failed=True,live_algorithm_changed=False,resource_contract_changed=False,root_unchanged=True,causal_attribution_certified=False,**FLAGS))
    f2=arc.archive(repo,af2,R66_R2_E,R66_R2_EHEAD,R66_R2_RECEIPT,R66_R2_ZIP,307)
    fd2=repo/R66_R2_E
    need(rev(repo,R66_R2_TESTED+":"+D+R66_R2_SOURCE)==R66_R2_BLOB==blob((repo/D/R66_R2_SOURCE).read_bytes()),"R66_R2_source")
    need(f2["status"]=="R66_R2_HOLD" and f2["tested_head"]==R66_R2_TESTED and f2["run_id"]=="48946131558" and f2["runner"]==R66_R2_RUNNER and f2["observed_main_at_publication"]==CANDIDATE and f2["current_base_matches"] is True and f2["canonical_scoped_live_reexecution_certified"] is f2["canonical_scoped_qualification_observed"] is f2["independent_runner_certified"] is False and all(f2[k]==v for k,v in FLAGS.items()),"R66_R2_receipt")
    c2=read(fd2/"r65-cycle-normal.json");old2=read(fd2/"reexecution/replay/crash/r62-normal.json");hist2=read(fd2/"reexecution/replay/crash/r65-r6-history-normal.json");ad2=read(fd2/"r65-fresh-admission-normal.json")
    need(c2["boot"]==old2["boot"]==hist2["boot"]==R66_R2_BOOT and c2["mode"]=="normal" and c2["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c2["poll_interval_ms"]==20 and c2["total_cpu_usec"]==180045879==c2["cgroup_cpu"]["usage_usec"]+c2["monitor_cpu_usec"] and c2["monitor_cpu_usec"]==1621630 and c2["elapsed_ns"]==172729656433 and c2["refusal"]=="CPU_BUDGET" and c2["exit_code"]==-9 and c2["drained"] is c2["kill_issued"] is True,"R66_R2_cycle")
    need(c2["remaining_child_groups"] and all(g["populated"]==0 for g in c2["remaining_child_groups"].values()),"R66_R2_residual_group_not_live")
    need(old2["total_cpu_usec"]==117437076 and old2["actual_service_sigkill"] is old2["completion_unconfirmed"] is old2["old_requests_refused"] is True and ad2["remaining_cpu_usec"]==62416500,"R66_R2_old_budget")
    ar2=hist2["records"][0]["archive"]
    need(hist2["audit_passed"] is True and ar2["calls"]==ar2["fresh_prefix_calls"]==663 and ar2["hits"]==662 and ar2["misses"]==1 and ar2["actual_r22_inputs_calls"]==663 and ar2["full_bytes_key"] is ar2["fresh_prefix_every_reuse"] is True,"R66_R2_optimization_retained")
    fresh2=fd2/"reexecution/replay/fresh/r53-normal"
    need((fresh2/"r59-use-04.json").is_file() and not (fresh2/"r59-use-05.json").exists() and not (fresh2/"r60-execution-use.json").exists() and not (fresh2/"r64-stale-wire.json").exists() and not (fd2/"r65-cycle-optimized.json").exists() and not (fd2/"r66-result.json").exists(),"R66_R2_not_completed")
    need("whole_cycle_result:CPU_BUDGET" in (fd2/"reexecution/replay/normal.log").read_text(),"R66_R2_failure_log")
    r1audit=read(fd2/"r66-r2-prior-R1-audit.json")
    need(r1audit["archive_members"]==317 and r1audit["exact_git_bytes"] is r1audit["prior_R1_remains_failed"] is True,"R66_R2_prior_R1_audit")
    put(out/"r66-r3-prior-R2-audit.json",dict(archive_members=307,archive_sha256=R66_R2_ZIP,receipt_blob=R66_R2_RECEIPT,exact_git_bytes=True,prior_boot=R66_R2_BOOT,prior_runner=R66_R2_RUNNER,prior_cpu_usec=c2["total_cpu_usec"],prior_old_cpu_usec=old2["total_cpu_usec"],prior_elapsed_ns=c2["elapsed_ns"],prior_archive_calls=ar2["calls"],prior_archive_hits=ar2["hits"],prior_last_fresh_stage=4,prior_R2_remains_failed=True,prior_R1_remains_failed=True,causal_attribution_certified=False,**FLAGS))
    f3=arc.archive(repo,af3,R66_R3_E,R66_R3_EHEAD,R66_R3_RECEIPT,R66_R3_ZIP,652)
    fd3=repo/R66_R3_E
    need(rev(repo,R66_R3_TESTED+":"+D+R66_R3_SOURCE)==R66_R3_BLOB==blob((repo/D/R66_R3_SOURCE).read_bytes()),"R66_R3_source")
    need(f3["status"]=="R66_R3_HOLD" and f3["tested_head"]==R66_R3_TESTED and f3["run_id"]=="48948747460" and f3["runner"]==R66_R3_RUNNER and f3["observed_main_at_publication"]==CANDIDATE and f3["current_base_matches"] is True and f3["canonical_scoped_live_reexecution_certified"] is f3["canonical_scoped_qualification_observed"] is f3["independent_runner_certified"] is False and all(f3[k]==v for k,v in FLAGS.items()),"R66_R3_receipt")
    cn=read(fd3/"r65-cycle-normal.json");co=read(fd3/"r65-cycle-optimized.json")
    need(cn["boot"]==co["boot"]==R66_R3_BOOT and cn["total_cpu_usec"]==178295767 and co["total_cpu_usec"]==180037917 and cn["exit_code"]==0 and cn["refusal"] is None and cn["drained"] is True and cn["kill_issued"] is False and not cn["remaining_child_groups"] and co["exit_code"]==-9 and co["refusal"]=="CPU_BUDGET" and co["drained"] is co["kill_issued"] is True,"R66_R3_cycles")
    for c3 in (cn,co):
        need(c3["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c3["poll_interval_ms"]==20 and c3["total_cpu_usec"]==c3["cgroup_cpu"]["usage_usec"]+c3["monitor_cpu_usec"],"R66_R3_contract")
    fresh3=fd3/"reexecution/replay/fresh"
    use3=read(fresh3/"r53-normal/r60-execution-use.json");wire3=read(fresh3/"r53-normal/r64-stale-wire.json")
    need(use3["reply"]["ok"] is True and use3["reply"]["status"]=="COMPLETED_FIXED_LOCAL_READ" and use3["reply"]["execution"]["payload"]["subject"]["head"]==CANDIDATE and wire3["reply"]["ok"] is False and wire3["reply"]["reason"]=="HOLD:r60_request_binding" and (fresh3/"r53-optimized/r59-use-07.json").is_file() and not (fresh3/"r53-optimized/r59-use-08.json").exists() and not (fresh3/"r53-optimized/r60-execution-use.json").exists() and not (fd3/"r66-result.json").exists(),"R66_R3_partial_progress")
    f4=arc.archive(repo,af4,R66_R4_E,R66_PARENT,R66_R4_RECEIPT,R66_R4_ZIP,22)
    fd4=repo/R66_R4_E
    src4=(repo/D/R66_R4_SOURCE).read_bytes()
    need(rev(repo,R66_R4_TESTED+":"+D+R66_R4_SOURCE)==R66_R4_BLOB==blob(src4),"R66_R4_source")
    need(f4["status"]=="R66_R4_HOLD" and f4["tested_head"]==R66_R4_TESTED and f4["run_id"]=="48951082811" and f4["runner"]==R66_R4_RUNNER and f4["observed_main_at_publication"]==CANDIDATE and f4["current_base_matches"] is True and f4["canonical_scoped_live_reexecution_certified"] is f4["canonical_scoped_qualification_observed"] is f4["independent_runner_certified"] is False and all(f4[k]==v for k,v in FLAGS.items()),"R66_R4_receipt")
    runner4=read(fd4/"r65-r3-runner-observation.json")
    need(runner4["boot"]==R66_R4_BOOT and runner4["runner"]==R66_R4_RUNNER and runner4["diagnostic_only"] is True,"R66_R4_runner")
    sum4=read(fd4/"r66-r4-seal-summary.json")
    need(sum4["schema"]=="r66-r4-serialization-observation-v1" and sum4["missing_reports_retained"] is True and sum4["reports"]=={k+"-"+m:None for k in ("old","fresh") for m in MODES} and all(sum4[k]==v for k,v in FLAGS.items()) and not (fd4/"r66-r4-prior-R3-audit.json").exists() and not (fd4/"r66-r4-seal-preflight.json").exists() and not (fd4/"r65-cycle-normal.json").exists() and not (fd4/"r65-cycle-optimized.json").exists() and not (fd4/"r66-result.json").exists(),"R66_R4_no_live_evaluation")
    need(b'inclusive.update(set(keys))' in src4 and b'raw(p3)==raw(prof["profiles"][key])' in src4,"R66_R4_order_sensitive_source")
    # The complete raw counts, not the historical top-20 projection, are
    # the authority for the rank comparison. Historical artifact bytes
    # and all non-ranking metadata remain exact.
    prof=read(fd3/"r66-r3-profile-summary.json");pcounts=Counter();n3=0
    profile_audits={}
    need(set(prof["profiles"])=={k+"-"+m for k in ("old","fresh") for m in MODES},"R66_R3_profile_domain")
    for mode in MODES:
        for kind in ("old","fresh"):
            key=kind+"-"+mode;p3=profile_rows(fd3,kind,mode,R66_R3_BOOT)
            need(p3 is not None,"R66_R3_profile_missing:"+key)
            meta,leaf,inclusive=p3
            saved=prof["profiles"][key]
            need(meta["samples"]>0 and raw(meta)==raw({k:v for k,v in saved.items() if k not in ("top_leaf","top_inclusive")}),"R66_R3_profile_metadata_exact:"+key)
            # Leaf ties follow sample insertion order and remain byte-exact.
            need(raw(leaf.most_common(20))==raw(saved["top_leaf"]),"R66_R3_leaf_exact:"+key)
            ia=rank_audit(inclusive,saved["top_inclusive"],20)
            la=rank_audit(leaf,saved["top_leaf"],20)
            n3+=meta["samples"];pcounts.update(leaf)
            profile_audits[key]=dict(metadata=meta,leaf=la,inclusive=ia)
    tests=rank_selftest()
    put(out/"r66-r5-profile-rank-audit.json",dict(profiles=profile_audits,samples=n3,full_leaf_counts=sorted(pcounts.items()),rank_selftest=tests,raw_metadata_exact=True,all_historical_selected_counts_exact=True,presentation_ties_not_semantic_difference=True,**FLAGS))
    put(out/"r66-r5-prior-R4-audit.json",dict(archive_members=22,archive_sha256=R66_R4_ZIP,receipt_blob=R66_R4_RECEIPT,exact_git_bytes=True,prior_boot=R66_R4_BOOT,prior_runner=R66_R4_RUNNER,prior_R4_remains_failed=True,prior_R4_live_evaluation_performed=False,prior_R4_report_summary_missing=True,order_sensitive_comparison_observed_in_source=True,historical_rank_domain_reconstructed=True,profile_rank_audit_sha256=h((out/"r66-r5-profile-rank-audit.json").read_bytes()),**FLAGS))
    need(n3==418 and pcounts["external:encoder.py:iterencode"]==185 and pcounts["external:decoder.py:raw_decode"]==53 and pcounts["research/minimal_core/r33_r3/bound_archive.py:sha"]==52 and prof["sampling_not_exact_function_cost"] is True and prof["optimization_certified"] is False,"R66_R3_profile_counts")
    put(out/"r66-r4-prior-R3-audit.json",dict(archive_members=652,archive_sha256=R66_R3_ZIP,receipt_blob=R66_R3_RECEIPT,exact_git_bytes=True,prior_boot=R66_R3_BOOT,prior_runner=R66_R3_RUNNER,normal_cpu_usec=cn["total_cpu_usec"],optimized_cpu_usec=co["total_cpu_usec"],normal_live_completion_observed=True,prior_R3_remains_failed=True,profile_samples=n3,json_iterencode_samples=185,json_raw_decode_samples=53,archive_sha_samples=52,profile_summary_sha256=h((fd3/"r66-r3-profile-summary.json").read_bytes()),causal_attribution_certified=False,**FLAGS))
    pr=arc.archive(repo,ap,PRIOR_E,PRIOR_FORMAL_EHEAD,PRIOR_RECEIPT,PRIOR_ZIP,702)
    need(h((repo/PRIOR_E/"receipt.json").read_bytes())==PRIOR_SHA and pr["status"]=="R65_FORMAL_PREPARATION_R2_CANDIDATE_LIVE_REEXECUTION_PASS" and pr["tested_head"]==PRIOR_TESTED and pr["run_id"]=="48936537911" and pr["fresh_boot"]==PRIOR_BOOT and pr["fresh_runner"]==PRIOR_RUNNER and pr["candidate_commit"]==OLD_CANDIDATE and pr["candidate_tree"]==OLD_CTREE and pr["candidate_live_reexecution_certified"] is True and pr["actual_new_completed_operations"]==2 and pr["old_completion_receipts"]==0 and all(pr[k]==v for k,v in FLAGS.items()),"prior_formal_scope")
    prior_dir=repo/PRIOR_E
    old_i=load(repo/D/I6,I6_BLOB,"r66_prior_formal_oracle")
    original_load=old_i.load
    def old_loader(path,sha,name):
        m=original_load(path,sha,name)
        if name=="r65i_raw_wire":
            need(sha==I64_BLOB,"prior_wire_pin");m.MAIN=OLD_CANDIDATE;m.TREE=OLD_CTREE
        return m
    old_i.load=old_loader
    old_a=old_i.audit(repo,prior_dir,OLD_CANDIDATE,PRIOR_BOOT)
    a_path=prior_dir/"r65-formal-candidate-audit.json"
    need(old_a==read(a_path) and h(a_path.read_bytes())==pr["candidate_audit_sha256"] and old_a["raw"]["projection"]==prior["raw"]["projection"] and old_a["history"]==prior["history"],"prior_formal_rederived")
    put(out/"r66-prior-formal-audit.json",dict(archive_members=702,receipt_sha256=PRIOR_SHA,archive_sha256=PRIOR_ZIP,exact_git_bytes=True,prior_head=OLD_CANDIDATE,prior_tree=OLD_CTREE,prior_boot=PRIOR_BOOT,prior_runner=PRIOR_RUNNER,audit=old_a,**FLAGS))
    mb=(repo/R1/"candidate-manifest.json").read_bytes();m=json.loads(mb);r=review()
    need(blob(mb)==MBLOB and h(mb)==MSHA,"manifest_bytes")
    adds={n:v["git_blob"] for n,v in m["source_members"].items()}
    need(len(adds)==9 and all(blob((repo/n).read_bytes())==v==rev(repo,PARENT+":"+n) for n,v in adds.items()),"source_pins")
    need(git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()==MBLOB and r.tree(repo,BASE,{**adds,MANIFEST:MBLOB})==OLD_CTREE,"reconstructed_tree")
    diff=git(repo,"diff","--no-renames","--name-status",BASE,OLD_CTREE).decode().splitlines()
    need(len(diff)==10 and set(diff)=={"A\t"+n for n in (*adds,MANIFEST)},"append_only")
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-12T00:00:00Z","GIT_COMMITTER_DATE":"2026-12-12T00:00:00Z"}
    c=git(repo,"commit-tree",OLD_CTREE,"-p",BASE,"-m","R64-R65 fixed formal source-review candidate",env=env).decode().strip()
    need(c==OLD_CANDIDATE and not root.exists(),"prior_candidate_commit")
    need(rev(repo,CANDIDATE+"^{tree}")==CTREE and rev(repo,CANDIDATE+"^1")=="cf3b8520b860678f4c0a6f7692124e187ffb11cf" and rev(repo,CANDIDATE+"^2")=="121cfcdbc7645cdc5885d4d8b05a0ed397742919","merged_root_parents")
    need(git(repo,"diff","--no-renames","--name-status",OLD_CTREE,CTREE).decode().splitlines()==["A\t"+QI_ADDED],"canonical_delta")
    for n in ("research","docs","runtime",".github"):
        need(rev(repo,OLD_CTREE+":"+n)==rev(repo,CTREE+":"+n),"retained_subtree:"+n)
    root.parent.mkdir(parents=True,exist_ok=True);git(repo,"worktree","add","--detach",str(root),CANDIDATE)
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
class SealMemo:
    """Memoize only an exact input's immutable serialization, not evidence.
    No file reads, verification decisions, digest comparisons, mutable values,
    current-state objects, or operational authority are memoized as results.
    Owner PID/thread and serializer implementation identity are checked.
    """
    def __init__(self,r6,original):
        self.r6=r6;self.original=original
        self.owner=(os.getpid(),threading.get_ident())
        self.encoder=json.JSONEncoder
        self.c_encoder=json.encoder.c_make_encoder
        self.cache=OrderedDict();self.bytes=0
        self.stats=Counter();self.sites=Counter();self.first=None
    def active(self):
        return (os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1 and json.JSONEncoder is self.encoder and json.encoder.c_make_encoder is self.c_encoder
    def encode(self,site,value):
        self.stats["calls"]+=1;self.sites[site]+=1
        start=time.process_time_ns()
        try:key=self.r6.fast_key(value)
        except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
            self.stats["key_ns"]+=time.process_time_ns()-start
            self.stats["unsupported_bypasses"]+=1
            return self.original(value,**SEAL_KW)
        self.stats["key_ns"]+=time.process_time_ns()-start
        if len(key)<256 or len(key)>KEY_MAX:
            self.stats["size_bypasses"]+=1
            return self.original(value,**SEAL_KW)
        found=self.cache.get(key)
        if found is not None:
            self.stats["hits"]+=1;self.cache.move_to_end(key)
            result=found[0]
            if self.stats["hits"]%RECHECK_EVERY==0:
                start=time.process_time_ns()
                need(self.original(value,**SEAL_KW)==result,"seal_periodic_original_equivalence")
                self.stats["audit_ns"]+=time.process_time_ns()-start
                self.stats["periodic_rechecks"]+=1
            return result
        self.stats["misses"]+=1
        start=time.process_time_ns()
        result=self.original(value,**SEAL_KW)
        self.stats["original_ns"]+=time.process_time_ns()-start
        # Cache only original-success outputs. The admitted key is from the
        # pinned R6 strict built-in Pickler, and contains no user reducers.
        # Recompute key on misses to detect mutation during original encoding.
        start=time.process_time_ns()
        need(self.r6.fast_key(value)==key,"seal_input_changed")
        self.stats["key_ns"]+=time.process_time_ns()-start
        cost=len(key)+sys.getsizeof(result)+128
        if cost<=CACHE_BYTES:
            while self.cache and (len(self.cache)>=CACHE_COUNT or self.bytes+cost>CACHE_BYTES):
                _,(_,n)=self.cache.popitem(last=False);self.bytes-=n;self.stats["evictions"]+=1
            self.cache[key]=(result,cost);self.bytes+=cost
            if self.first is None:
                self.r6.verify_encoding(key)
                self.first=(key,result)
            self.stats["admissions"]+=1
        return result
    def report(self):
        return dict(calls=self.stats["calls"],hits=self.stats["hits"],misses=self.stats["misses"],size_bypasses=self.stats["size_bypasses"],unsupported_bypasses=self.stats["unsupported_bypasses"],admissions=self.stats["admissions"],evictions=self.stats["evictions"],periodic_rechecks=self.stats["periodic_rechecks"],key_cpu_ns=self.stats["key_ns"],original_cpu_ns=self.stats["original_ns"],audit_cpu_ns=self.stats["audit_ns"],entries=len(self.cache),accounted_cache_bytes=self.bytes,sites=dict(self.sites),full_typed_keys=True,immutable_serialization_only=True,failed_results_cached=False)
    def audit(self):
        need(self.first is not None and self.stats["hits"]>0 and self.stats["periodic_rechecks"]>0 and self.active(),"seal_actual_reuse_missing")
        key,value=self.first;self.r6.verify_encoding(key)
        # Original comparisons use independently built objects, never decode
        # a pickle key. Check mutation, typed distinctions and rejected values.
        x=dict(text="日本語"*256,number=1,flag=True)
        a=self.encode("audit",x);need(a==self.original(x,**SEAL_KW),"seal_audit_original")
        x["number"]=2;b=self.encode("audit",x)
        need(a!=b and b==self.original(x,**SEAL_KW),"seal_audit_changed_input")
        x["number"]=1;need(self.encode("audit",x)==a,"seal_audit_restore")
        invalid=dict(text="x"*1024,bad=float("nan"));before=len(self.cache)
        errors=[]
        for f in (lambda:self.original(invalid,**SEAL_KW),lambda:self.encode("audit",invalid)):
            try:f()
            except ValueError as e:errors.append((type(e).__name__,str(e)))
            else:raise ValueError("seal_invalid_input_accepted")
        need(errors[0]==errors[1] and len(self.cache)==before,"seal_failed_result_not_cached")
        return dict(original_equivalence=True,changed_input_recomputed=True,repeated_input_exact=True,invalid_refusal_unchanged=True,typed_key_selftest=self.r6.key_selftest())

def seal_sources(root):
    for n,oid in SEAL_PINS.items():
        p=root/n
        need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==oid,"seal_source:"+n)
    return {str(root/n):n for n in SEAL_PINS}

def seal_preflight(root,out):
    r6=load(root/D/R6,R6_BLOB,"r66_seal_preflight_R6")
    seal_sources(root)
    memo=SealMemo(r6,json.dumps)
    paths=(root/"research/minimal_core/memoryos/data/r23/root-inventory.json",root/"research/minimal_core/memoryos/data/r23/provenance-image.json")
    values=[read(p) for p in paths]
    t=time.process_time_ns();base=[json.dumps(v,**SEAL_KW) for _ in range(4) for v in values];orig=time.process_time_ns()-t
    t=time.process_time_ns();candidate=[memo.encode("preflight",v) for _ in range(4) for v in values];fast=time.process_time_ns()-t
    need(base==candidate and memo.stats["hits"]>0,"seal_actual_input_preflight")
    put(out/"r66-r4-seal-preflight.json",dict(actual_fixture_inputs=[p.relative_to(root).as_posix() for p in paths],exact_serializations=True,baseline_cpu_ns=orig,candidate_cpu_ns=fast,stats=memo.report(),typed_key_selftest=r6.key_selftest(),source_pins=SEAL_PINS,**FLAGS))

def seal_worker(kind,repo,root,out,mode,*args):
    need(kind in ("old","fresh") and mode in MODES and repo==root and os.geteuid()>0 and bool(sys.flags.optimize)==(mode=="optimized"),"seal_worker_scope")
    r6=load(root/D/R6,R6_BLOB,"r66_seal_canonical_R6")
    sites=seal_sources(root);original=json.dumps;memo=SealMemo(r6,original)
    def dispatch(value,*a,**kw):
        if not a and kw==SEAL_KW and memo.active():
            f=sys._getframe(1)
            try:
                code=f.f_code;site=sites.get(code.co_filename) if code.co_name=="seal" else None
            finally:del f
            if site is not None:
                return memo.encode(site,value)
        return original(value,*a,**kw)
    json.dumps=dispatch
    failed=False;start=time.process_time_ns()
    try:r6.worker(kind,repo,root,out,mode,*args)
    except BaseException:
        failed=True;raise
    finally:
        need(json.dumps is dispatch,"seal_dispatch_identity")
        json.dumps=original
        measured=memo.report();audit=None;error=None
        try:
            seal_sources(root);audit=memo.audit()
        except BaseException as exc:
            error=repr(exc)
            if not failed:raise
        finally:
            put(out/("r66-r4-seal-"+mode+".json"),dict(schema="r66-r4-exact-serialization-reuse-v1",kind=kind,mode=mode,boot=boot(),pid=os.getpid(),root_head=CANDIDATE,root_tree=CTREE,source_pins=SEAL_PINS,R6_blob=R6_BLOB,worker_exception=failed,worker_cpu_ns=time.process_time_ns()-start,stats=measured,audit=audit,audit_error=error,cache_process_local=True,cache_shared_across_invocations=False,current_read_checks_skipped=False,qualification_results_cached=False,**FLAGS))
            memo.cache.clear()

def profile_rows(out,kind,mode,expected_boot):
    sub="crash" if kind=="old" else "fresh"
    p=out/"reexecution/replay"/sub/("r66-r3-profile-"+mode+".jsonl")
    if not p.is_file():return None
    b=p.read_bytes();parts=b.splitlines()
    need(bool(parts),"profile_empty")
    truncated_tail=not b.endswith(b"\n")
    if truncated_tail:parts=parts[:-1]
    rows=[json.loads(x) for x in parts]
    need(bool(rows),"profile_missing_header")
    header=rows[0]
    need(header["type"]=="header" and header["schema"]=="r66-r3-cpu-stack-samples-v1" and header["kind"]==kind and header["mode"]==mode and header["boot"]==expected_boot and header["root_head"]==CANDIDATE and header["root_tree"]==CTREE and header["R6_blob"]==R6_BLOB and header["interval_cpu_seconds"]==PROFILE_INTERVAL and all(header[k]==v for k,v in FLAGS.items()),"profile_header")
    leaf=Counter();inclusive=Counter();previous=header["cpu_ns"];n=0;terminal=None
    for row in rows[1:]:
        need(terminal is None and row["cpu_ns"]>=previous,"profile_order")
        previous=row["cpu_ns"]
        if row["type"]=="terminal":
            need(row["sample_count"]==n,"profile_terminal_count");terminal=row;continue
        n+=1;need(row["type"]=="sample" and row["seq"]==n and isinstance(row["stack"],list) and 0<len(row["stack"])<=16,"profile_sample")
        keys=[]
        for frame in row["stack"]:
            need(type(frame) is list and len(frame)==3 and type(frame[0]) is type(frame[1]) is str and type(frame[2]) is int,"profile_frame")
            keys.append(frame[0]+":"+frame[1])
        leaf[keys[0]]+=1
        inclusive.update(sorted(set(keys)))
    return dict(path=p.relative_to(out).as_posix(),sha256=h(b),header=header,samples=n,terminal=terminal,truncated_tail=truncated_tail,last_sample_or_terminal_cpu_ns=previous),leaf,inclusive

def rank_audit(counts,saved,k):
    need(type(k) is int and k>0 and type(saved) is list,"rank_shape")
    full=sorted(counts.items(),key=lambda x:(-x[1],x[0]))
    need(bool(full) and len(saved)==min(k,len(full)),"rank_length")
    need(all(type(row) is list and len(row)==2 and type(row[0]) is str and type(row[1]) is int and row[1]>0 for row in saved),"rank_row")
    selected=dict(saved)
    need(len(selected)==len(saved) and all(counts.get(name)==n for name,n in saved),"rank_exact_counts")
    cutoff=full[len(saved)-1][1]
    need(all(n>=cutoff for _,n in saved) and all(saved[i-1][1]>=saved[i][1] for i in range(1,len(saved))),"rank_order")
    need(all(name in selected for name,n in full if n>cutoff),"rank_missing_higher")
    return dict(full_counts=full,canonical_top=full[:k],saved_top=saved,cutoff=cutoff,cutoff_ties=[name for name,n in full if n==cutoff],exact_counts=True,all_strictly_higher_included=True)

def rank_selftest():
    counts=Counter({"a":4,"b":2,"c":2,"d":1})
    need(rank_audit(counts,[["a",4],["b",2]],2)["canonical_top"]==rank_audit(counts,[["a",4],["c",2]],2)["canonical_top"],"rank_tie_alternative")
    faults=([["a",4],["b",1]],[["b",2],["c",2]],[["a",4],["d",1]],[["a",4],["a",4]],[["b",2],["a",4]])
    for x in faults:
        try:rank_audit(counts,x,2)
        except ValueError:pass
        else:raise ValueError("rank_fault_accepted")
    return dict(tied_alternatives_admitted=2,invalid_rankings_refused=len(faults),exact_full_domain=True)

def seal_summary(out):
    reports={}
    for mode in MODES:
        for kind,sub in (("old","crash"),("fresh","fresh")):
            p=out/"reexecution/replay"/sub/("r66-r4-seal-"+mode+".json")
            reports[kind+"-"+mode]=dict(sha256=h(p.read_bytes()),report=read(p)) if p.is_file() else None
    put(out/"r66-r4-seal-summary.json",dict(schema="r66-r4-serialization-observation-v1",reports=reports,missing_reports_retained=True,**FLAGS))

def cycle(op,fixed,root,out,mode,uid,gid,*args):
    need(fixed==root and root.parent/"r64-fixed"==root and mode in MODES and os.geteuid()==0,"live_scope")
    source_manifest(root)
    b=read(out/"r65-formal-candidate-binding.json")
    need(b["root"]==str(root) and b["candidate_commit"]==CANDIDATE and b["candidate_tree"]==CTREE and b["wire_subject_head"]==args[1]==CANDIDATE,"live_binding")
    r6=load(root/D/R6,R6_BLOB,"r65_formal_live_R6")
    v=load(root/D/R2,R2_BLOB,"r65_formal_live_R2")
    original_redirect=r6.redirect
    def seal_redirect(argv,expected,kind):
        original_redirect(argv,expected,kind)
        target=str(root/D/R6);need(argv.count(target)==1,"seal_redirect_target")
        i=argv.index(target);need(argv[i+1]=="worker","seal_redirect_op")
        argv[i:i+2]=[str(HERE),"seal-worker"]
    r6.redirect=seal_redirect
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
    failure=read(out/"r66-r2-prior-R1-audit.json");need(failure["exact_git_bytes"] is failure["prior_R1_remains_failed"] is True and failure["prior_boot"]!=boot() and failure["prior_runner"]!=os.environ["RUNNER_NAME"],"R66_R1_failure_revalidated")
    failure2=read(out/"r66-r3-prior-R2-audit.json");need(failure2["exact_git_bytes"] is failure2["prior_R2_remains_failed"] is True and failure2["prior_boot"]!=boot() and failure2["prior_runner"]!=os.environ["RUNNER_NAME"],"R66_R2_failure_revalidated")
    failure3=read(out/"r66-r4-prior-R3-audit.json");need(failure3["exact_git_bytes"] is failure3["prior_R3_remains_failed"] is True and failure3["prior_boot"]!=boot() and failure3["prior_runner"]!=os.environ["RUNNER_NAME"] and failure3["profile_samples"]==418,"R66_R3_failure_revalidated")
    failure4=read(out/"r66-r5-prior-R4-audit.json");rank5=read(out/"r66-r5-profile-rank-audit.json")
    need(failure4["exact_git_bytes"] is failure4["prior_R4_remains_failed"] is True and failure4["prior_R4_live_evaluation_performed"] is False and failure4["prior_boot"]!=boot() and failure4["prior_runner"]!=os.environ["RUNNER_NAME"] and rank5["samples"]==418 and rank5["raw_metadata_exact"] is rank5["all_historical_selected_counts_exact"] is True and rank5["rank_selftest"]==rank_selftest() and failure4["profile_rank_audit_sha256"]==h((out/"r66-r5-profile-rank-audit.json").read_bytes()),"R66_R4_failure_revalidated")
    pre4=read(out/"r66-r4-seal-preflight.json");need(pre4["exact_serializations"] is True and pre4["source_pins"]==SEAL_PINS,"seal_preflight")
    seal_reports={}
    for mode in MODES:
        for kind,sub in (("old","crash"),("fresh","fresh")):
            path=out/"reexecution/replay"/sub/("r66-r4-seal-"+mode+".json")
            p=read(path);history=read(out/"reexecution/replay"/sub/("r65-r6-history-"+mode+".json"))
            need(p["schema"]=="r66-r4-exact-serialization-reuse-v1" and p["kind"]==kind and p["mode"]==mode and p["boot"]==boot() and p["pid"]==history["pid"] and p["worker_exception"]==history["original_worker_exception"] and p["root_head"]==CANDIDATE and p["root_tree"]==CTREE and p["source_pins"]==SEAL_PINS and p["R6_blob"]==R6_BLOB and p["audit_error"] is None,"seal_complete_binding")
            st=p["stats"];au=p["audit"]
            need(st["hits"]>0 and st["periodic_rechecks"]>0 and st["accounted_cache_bytes"]<=CACHE_BYTES and st["entries"]<=CACHE_COUNT and st["full_typed_keys"] is st["immutable_serialization_only"] is True and st["failed_results_cached"] is False and all(au[k] is True for k in ("original_equivalence","changed_input_recomputed","repeated_input_exact","invalid_refusal_unchanged")) and p["cache_process_local"] is True and p["cache_shared_across_invocations"] is p["current_read_checks_skipped"] is p["qualification_results_cached"] is False,"seal_audit")
            seal_reports[kind+"-"+mode]=dict(sha256=h(path.read_bytes()),stats=st)
    old_formal=read(out/"r66-prior-formal-audit.json");need(old_formal["exact_git_bytes"] is True and old_formal["prior_boot"]==PRIOR_BOOT,"prior_formal_binding")
    old=prior["prior"]
    need(old_formal["audit"]["raw"]["projection"]==a["raw"]["projection"] and old_formal["audit"]["history"]==a["history"],"prior_formal_semantics")
    need(old["raw"]["projection"]==a["raw"]["projection"] and old["history"]==a["history"] and a["boot"]==boot() and a["boot"] not in (R6_BOOT,I6_BOOT),"same_semantics")
    fields=("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")
    for mode in MODES:
        need(all(old["raw"]["mode_stats"][mode][k]!=a["raw"]["mode_stats"][mode][k] and prior["sandbox"]["raw"]["mode_stats"][mode][k]!=a["raw"]["mode_stats"][mode][k] and old_formal["audit"]["raw"]["mode_stats"][mode][k]!=a["raw"]["mode_stats"][mode][k] for k in fields),"fresh_bytes:"+mode)
    put(out/"r65-formal-candidate-audit.json",a)
    r=read(out/"r65-r6-result.json")
    need(r["fixed_execution_main"]==CANDIDATE and r["fixed_execution_tree"]==CTREE and r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==r["actual_new_completed_operations"]==r["actual_stale_request_refusals"]==2 and r["old_completion_receipts"]==0,"candidate_result")
    candidate_check(root);fixture_check(root,out/"reexecution");historical_check(hist)
    # Historical prior-root requests are exact authenticated bytes, but the
    # comparator is offline, not an additional live service dispatch.
    comparator=load(root/D/R60I,R60I_BLOB,"r66_cross_root_comparator")
    cross={}
    for mode in MODES:
        old_path=repo/PRIOR_E/"reexecution/replay/fresh"/("r53-"+mode)
        new_path=out/"reexecution/replay/fresh"/("r53-"+mode)
        old_reply=read(old_path/"checkpoint-08.json")["verify"];new_reply=read(new_path/"checkpoint-08.json")["verify"]
        old_use=read(old_path/"r60-execution-use.json");new_use=read(new_path/"r60-execution-use.json")
        old_q=old_reply["r59_qualification"];new_q=new_reply["r59_qualification"]
        need(old_q["subject"]["head"]==OLD_CANDIDATE and new_q["subject"]["head"]==CANDIDATE and new_q["scoped_research_operation_eligible"] is True and new_use["reply"]["execution"]["payload"]["subject"]==new_q["subject"],"fresh_canonical_subject")
        need(old_use["request"]==comparator.request(old_reply) and new_use["request"]==comparator.request(new_reply),"cross_root_exact_requests")
        reason=comparator.protocol_reason(old_use["request"],new_reply,False)
        need(reason=="HOLD:r60_request_binding" and comparator.protocol_reason(new_use["request"],new_reply,False) is None,"cross_root_offline_refusal")
        cross[mode]=dict(prior_head=OLD_CANDIDATE,canonical_head=CANDIDATE,prior_request_sha256=h(raw(old_use["request"])),fresh_request_sha256=h(raw(new_use["request"])),fresh_qualification_sha256=h(raw(new_q)),reason=reason,actual_IPC=False,**FLAGS)
    put(out/"r66-cross-root-offline.json",cross)
    result=dict(r,status="R66_R5_EXACT_SERIALIZATION_CANONICAL_SCOPED_LIVE_PASS",base=BASE,base_tree=BASE_TREE,candidate_commit=CANDIDATE,candidate_tree=CTREE,candidate_manifest_blob=MBLOB,candidate_manifest_sha256=MSHA,source_review_certified=True,candidate_live_reexecution_certified=True,governance_certified=False,formal_candidate_ready_for_governance_review=False,candidate_root=str(root),wire_subject_head=CANDIDATE,verification_head=verify_head,source_members=9,retained_sources=176,fixture_members=17416,R6_source_blob=R6_BLOB,historical_reference_main=HIST_MAIN,historical_reference_tree=HIST_TREE,historical_relations_are_reference_only=True,identity_adapter_only=True,prior_independent_members=694,prior_sandbox_members=691,prior_R1_members=4,distinct_runner_boot=True,fresh_boot=boot(),fresh_runner=os.environ["RUNNER_NAME"],prior_semantic_projection_exact=True,candidate_audit_sha256=h((out/"r65-formal-candidate-audit.json").read_bytes()),candidate_source_unchanged=True,full_live_dependency_closure_certified=False)
    result.update(canonical_root=CANDIDATE,canonical_root_tree=CTREE,prior_candidate_root=OLD_CANDIDATE,prior_candidate_tree=OLD_CTREE,canonical_scoped_live_reexecution_certified=True,scoped_qualified_operations_completed=2,actual_cross_root_IPC_refusals=0,offline_cross_root_refusals=2,cross_root_offline_sha256=h((out/"r66-cross-root-offline.json").read_bytes()),current_unrestricted_execution_certified=False,prior_formal_audit_sha256=h((out/"r66-prior-formal-audit.json").read_bytes()))
    result.update(prior_R66_R1_failure_revalidated=True,prior_R66_R1_remains_failed=True,prior_R66_R1_failure_members=317,prior_R66_R1_audit_sha256=h((out/"r66-r2-prior-R1-audit.json").read_bytes()),distinct_R66_R1_runner=True,live_algorithm_changed_from_R1=True,resource_contract_changed=False,performance_fix_certified=False,runner_variance_causal_attribution_certified=False)
    result.update(prior_R66_R2_failure_revalidated=True,prior_R66_R2_remains_failed=True,prior_R66_R2_failure_members=307,prior_R66_R2_audit_sha256=h((out/"r66-r3-prior-R2-audit.json").read_bytes()),worker_cpu_stack_sampling=False,identity_adapter_only=False,universal_speedup_certified=False,optimization_evaluated_in_bounded_cycles=True)
    result.update(prior_R66_R3_failure_revalidated=True,prior_R66_R3_remains_failed=True,prior_R66_R3_failure_members=652,prior_R66_R3_audit_sha256=h((out/"r66-r4-prior-R3-audit.json").read_bytes()),seal_source_pins=SEAL_PINS,seal_preflight_sha256=h((out/"r66-r4-seal-preflight.json").read_bytes()),seal_reports=seal_reports,exact_typed_serialization_reuse=True,validation_checks_unchanged=True,independent_runner_certified=False)
    result.update(prior_R66_R4_failure_revalidated=True,prior_R66_R4_remains_failed=True,prior_R66_R4_failure_members=22,prior_R66_R4_audit_sha256=h((out/"r66-r5-prior-R4-audit.json").read_bytes()),profile_rank_audit_sha256=h((out/"r66-r5-profile-rank-audit.json").read_bytes()),live_optimization_unchanged_from_R4=True)
    put(out/"r66-result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4])
    elif op in ("outer","inner"):cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="seal-worker":seal_worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    elif op=="seal-preflight":seal_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="seal-summary":seal_summary(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
