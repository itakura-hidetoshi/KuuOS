"""R62 candidate binding, exact replay and Sandbox receipts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
This does not certify an independent R62 runner or grant execution authority.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q

HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a";HISTORICAL="699921d822f298cb7c7b6a7925963d4df2da4d04"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73";ROOT_TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="5576b0d8e85e47e19357bf8d4d94f3d8090d2672"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r61-objective-uncertain-decision-value-independent-49289908403-1"
ZIP="7f00781feee009dcdceb317bedee8184d0dddcecfeba2e191670a2743426b1be"
IR="89ebefda4fc1dec0665b1ed03fa41b7cb749bcff026837f5ce319fa542bdca32"
PRE="d4a1eecf07937abd3a7951f0c97a4bf80bf4f100"
FINAL="18aeea20b57be4624bc090656658f9ce4843a1d4"
AUDIT="4a576b221235274011c49cd0f1c646ca332ab1dd"
REPORT="72e91cf44f16c18e2bc934466b03908036fa2be94c119a7b26c3ba5e2375dc56"
FILES={"r61-input.json":"0e3b0b09a4bcefabd285dd738a440bc2f44e2ab6ea6ee6bb1b4c19f289d28599","r61-normal.json":REPORT,"r61-optimized.json":REPORT,"r60-normal.json":"f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e","r58-normal.json":"9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700","r57-normal.json":"0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab","r56-normal.json":"1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37","r59-r1-git-obstruction.json":"cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556","r58-independent-r1-failure.zip":"feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"}

def need(ok,label):
    if not ok:raise ValueError("R62:"+label)

def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r61_objective_uncertain_decision_value_independent.py","d0161af4c9f40169af71c995063a8aa6e4594896","r62_a61")
def core():return load("runtime/kuuos_native_active_self_organization_robust_objective_mixture_v0_23.py","f6451e23e87d205299b58aa977a3744352ad865a","r62_core")
def steps(a):return tuple(a.STEPS)+("R62_BIND","R62_POLICY","R62_RESTORE","R62_CERTIFICATE")
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def bind(z,out):
    a=oracle();c=core()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49289908403-zip-audit.json"),"parent_final_receipts")
    need(fr["status"]=="R61_OBJECTIVE_UNCERTAIN_INDEPENDENT_PASS" and fr["run_id"]=="49289908403" and fr["tested_head"]=="83f4323db8596ccb91f8aec7a2982e82cc009122" and fr["artifact_id"]=="16753896115" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="dd6d2c8fa1820a610d481a805b0274d4a13fcb7f" and fr["evidence_tree"]=="c160e771c0a67698c846abb70d22c7ffce4c5444" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["current_main_certified"] is False and fr["observed_main"]==MAIN,"parent_final")
    need(z.stat().st_size==2798304 and sha(z.read_bytes())==ZIP,"parent_zip")
    api=read(out/"49289908403-run.json")
    need(api["id"]==49289908403 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==296 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes(),"parent_preupload")
        need(set(names)==set(pre["files"])|{"receipt.json"} and "receipt.json" not in pre["files"],"parent_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"archive_member:"+n)
        rb=f.read("r61-independent-result.json");old=a.final_gate(pre,rb,aa,fr["steps"],scope)
        need(sha(rb)==IR==fr["independent_result_sha256"],"parent_result")
        for n,h in FILES.items():need(sha(f.read(n))==h and pre["files"][n]==h and f.read(n)==(out/n).read_bytes(),"parent_input:"+n)
    now=read(out/"r61-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_parent")
    need(now["main_context"]==a.oracle().context()==read(out/"r60-main-context.json") and now["current_main_certified"] is False,"main_context")
    put(out/"r62-parent-binding.json",dict(status="R61_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",old_run=old["run_id"],old_runner=old["runner"],old_boot=old["boot"],fresh_run=now["run_id"],fresh_runner=now["runner"],fresh_boot=now["boot"],archive_sha256=ZIP,old_independent_result_sha256=IR,fresh_independent_result_sha256=sha((out/"r61-independent-result.json").read_bytes()),prior_git_archives=52,parent_final_receipt_blob=FINAL,parent_zip_audit_blob=AUDIT,**a.FLAGS))
    put(out/"r62-input.json",dict(schema="r62-exact-robust-objective-mixture-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(read(out/"r61-normal.json")),parent_summary_digest=c.dig(old["fresh"]),parent_file_sha256=FILES,parent_independent_result_sha256=IR,parent_final_receipt_blob=FINAL,parent_zip_sha256=ZIP,fixed_native_root=ROOT,fixed_native_tree=ROOT_TREE,prior_git_archives=52,raw_failure_artifacts=1))

def replay(out,dst):
    a=oracle();c=core();x=read(out/"r62-input.json")
    need(x["parent_file_sha256"]==FILES and all(sha((out/n).read_bytes())==h for n,h in FILES.items()) and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blob"]==FINAL and x["parent_zip_sha256"]==ZIP and x["fixed_native_root"]==ROOT and x["fixed_native_tree"]==ROOT_TREE,"binding")
    binding=read(out/"r62-parent-binding.json")
    need(binding["status"]=="R61_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and binding["fresh_independent_result_sha256"]==sha((out/"r61-independent-result.json").read_bytes()) and all(binding[k]==v for k,v in a.FLAGS.items()) and read(out/"r60-main-context.json")==a.oracle().context(),"fresh_binding")
    r,ir,p,q,s,g=(read(out/n) for n in ("r61-normal.json","r61-independent-result.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json"))
    c.selftest()
    for label,xx,rr in (("memory",dict(x,memory_head="0"*64),r),("authority",x,dict(r,authority=True)),("archive",dict(x,prior_git_archives=51),r),("calibration",x,dict(r,actual_probability_model="CALIBRATED"))):
        try:c.evaluate(xx,rr,ir,p,q,s,g,a)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,c.evaluate(x,r,ir,p,q,s,g,a))

def verify_result(r,parent,a):
    """Recalculate all finite LP certificates from the archived vectors.
    This checks algebra and coverage, not an independent Bellman run.
    """
    need(r["status"]=="R62_CONDITIONAL_EXACT_ROBUST_OBJECTIVE_MIXTURE" and r["schema"]=="r62-exact-robust-objective-mixture-v1" and r["memory_head"]==a.JOIN and r["checkpoint_digest"]==a.CHECKPOINT and r["prior_git_archives"]==52 and r["raw_failure_artifacts"]==1 and r["group_cases"]==len(r["groups"])==36 and r["catalogue_rows"]==432 and r["historical_obstructions"]==6,"report")
    need(all(r[k]==v for k,v in a.FLAGS.items()) and all(r[k]==v for k,v in a.SCOPE.items()),"scope")
    need(r["objective_scope"]=="R61_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and r["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE" and r["policy_scope"]=="R61_FIXED_HORIZON_SUCCESS_PRESERVING_FORCED_CONTINUATION_CLASS","policy_scope")
    pg={(g["budget"],g["prior_id"]):g for g in parent["group_results"]};pp={(p["budget"],p["prior_id"],p["mode"]):p for p in parent["policy_results"]}
    seen=set();mixed=pure=closed=rounds=added=0
    def vec(d):return tuple(map(Q,d))
    def primal(mu,cols,w,t):
        ids=[m["id"] for m in mu];p=[Q(m["probability"]) for m in mu]
        need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and sum(p)==1 and min(p)>0 and all(i in cols for i in ids),"primal_distribution")
        need(all(vec(m["regrets"])==cols[m["id"]] and dot(w,cols[m["id"]])==t for m in mu),"primal_support")
        v=tuple(sum((z*cols[i][j] for z,i in zip(p,ids,strict=True)),Q()) for j in range(3))
        need(max(v)==dot(w,v)==t and all(w[j]==0 or v[j]==t for j in range(3)),"primal_dual")
        return v
    for g in r["groups"]:
        k=(g["budget"],g["prior_id"]);need(k in pg and k not in seen and g["execution_permission"] is False,"group_key");seen.add(k);old=pg[k]
        ol=Q(old["unrestricted_common_policy_minimax_regret_lower"]);ou=Q(old["catalogue_minimax_regret_upper"])
        need((Q(g["old_lower"]),Q(g["old_upper"]),Q(g["old_gap"]))==(ol,ou,ou-ol) and g["historical_obstruction_preserved"]==(ol<ou),"old_bounds")
        cols={m["id"]:vec(m["regrets"]) for m in g["initial_columns"]}
        need(list(cols)==list(a.MODES) and len(g["initial_columns"])==12 and all(cols[m]==tuple(Q(x["regret_vs_known_objective"]) for x in pp[k+(m,)]["reward_evaluations"]) for m in a.MODES),"parent_vectors")
        seq=g["rounds"];new=g["added_columns"];need(1<=len(seq)<=r["pricing_limit"]==64,"rounds")
        cursor=0
        for n,rr in enumerate(seq):
            w=vec(rr["dual_weights"]);t=Q(rr["restricted_value"]);need(rr["round"]==n and len(w)==3 and min(w)>=0 and sum(w)==1 and t==min(dot(w,d) for d in cols.values()),"dual")
            v=primal(rr["restricted_mixture"],cols,w,t)
            need(v==vec(rr["restricted_expected_regret"]),"expected_regret")
            p=rr["pricing"];d=vec(p["regrets"]);lo=dot(w,d)
            need(p["execution_permission"] is False and vec(p["weights"])==w and len(d)==3 and min(d)>=0 and Q(p["weighted_regret"])==lo<=t and rr["strict_violation"]==(lo<t) and p["conditional_success"]==pp[k+(a.MODES[0],)]["conditional_review_probability"] and len(p["policy_digest"])==64 and all(0<=Q(c)<=k[0] for c in p["conditional_cost"]) and Q(p["expected_cost"])==dot(vec(g["joint_prior"]),vec(p["conditional_cost"])),"price_witness")
            if n+1<len(seq):
                need(lo<t and d not in cols.values() and cursor<len(new) and new[cursor]==dict(id="PRICE_"+str(n),**p),"new_column")
                cols[new[cursor]["id"]]=d;cursor+=1
            else:need(lo==t or (len(seq)==64 and lo<t),"stop")
        need(cursor==len(new),"column_coverage")
        L=max(ol,lo);U=t;pu=min(max(d) for d in cols.values())
        need(ol<=L<=U<=pu<=ou and (Q(g["lower"]),Q(g["upper"]),Q(g["gap"]),Q(g["pricing_lower"]))==(L,U,U-L,lo) and g["dual_weights"]==rr["dual_weights"] and g["mixture"]==rr["restricted_mixture"] and vec(g["expected_regret"])==v,"final_bounds")
        need(g["mixed_status"]==("EXACT_FULL_STATED_FINITE_CLASS" if lo==t else "BOUNDED_PRICING_CAP") and Q(g["deterministic_lower"])==L and Q(g["deterministic_upper"])==pu and g["deterministic_status"]==("EXACT_BOUNDS_MEET" if L==pu else "BOUNDED_NOT_CERTIFIED_OPTIMAL"),"status")
        mixed+=int(lo==t);pure+=int(L==pu);closed+=int(ol<ou and lo==t);rounds+=len(seq);added+=len(new)
    need(seen==set(pg) and (mixed,pure,closed,rounds,added)==tuple(r[k] for k in ("mixed_exact_cases","deterministic_exact_cases","historical_mixed_closed","pricing_rounds","new_columns")),"coverage")
    return dict(status="R62_EXACT_FINITE_LP_CERTIFICATES_PASS",group_cases=36,catalogue_rows=432,pricing_rounds=rounds,new_columns=added,mixed_exact_cases=mixed,deterministic_exact_cases=pure,historical_mixed_closed=closed,independent_bellman_recomputed=False,**a.FLAGS)

def certificate(out):
    a=oracle()
    p=out/"r62-normal.json";need(p.read_bytes()==(out/"r62-optimized.json").read_bytes(),"optimized_bytes")
    summary=verify_result(read(p),read(out/"r61-normal.json"),a)
    put(out/"r62-certificate-audit.json",dict(report_sha256=sha(p.read_bytes()),**summary))

def preupload(out):
    a=oracle();st={k:os.environ[k] for k in steps(a)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        p=out/"r62-normal.json";need(p.read_bytes()==(out/"r62-optimized.json").read_bytes(),"replay")
        need(read(out/"r62-certificate-audit.json")==dict(report_sha256=sha(p.read_bytes()),**verify_result(read(p),read(out/"r61-normal.json"),a)),"certificate")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R62_PREUPLOAD_PASS" if ok else "R62_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**a.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,audit,st,scope,d,a):
    need(pre["status"]=="R62_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(a),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["historical_main"]==HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"final_scope")
    need(audit["status"]=="R37_UPLOADED_ZIP_PASS" and all(audit[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and audit["git_commit"]==scope["evidence_commit"] and audit["git_subtree"]==scope["evidence_tree"] and audit["zip_sha256"]==scope["artifact_digest"] and audit["exact_member_count"]==len(pre["files"])+1,"final_zip")
    need(pre["files"]["r62-normal.json"]==pre["files"]["r62-optimized.json"]==sha(rb) and all(pre["files"][n]==h for n,h in FILES.items()),"final_binding")
    need(read(d/"r62-certificate-audit.json")==dict(report_sha256=sha(rb),**verify_result(json.loads(rb),read(d/"r61-normal.json"),a)),"final_certificate")

def final(f):
    a=oracle();d=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(d/"r62-normal.json").read_bytes();audit=read(f/"final-zip-audit.json");final_gate(pre,rb,audit,st,scope,d,a)
        for n,v in pre["files"].items():need(sha((d/n).read_bytes())==v,"persisted:"+n)
        need(read(d/"r60-main-context.json")==a.oracle().context(),"context")
        for bs,aa,ss0 in ((rb+b" ",audit,scope),(rb,dict(audit,git_subtree="0"*40),scope),(rb,dict(audit,zip_sha256="0"*64),scope),(rb,audit,dict(scope,observed_main=HISTORICAL))):
            try:final_gate(pre,bs,aa,st,ss0,d,a)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R62_EXACT_ROBUST_MIXTURE_SANDBOX_PASS" if ok else "R62_EXACT_ROBUST_MIXTURE_SANDBOX_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=HISTORICAL,current_main_certified=False,result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=why,**a.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","certificate","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
