"""R63 fixed parent archive binding, Sandbox replay and receipt gates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r62-exact-robust-objective-mixture-independent-49294840510-1"
RUN=49294840510;HEAD="d919edd1bc16e2f43ff3314efd50c53579c4a66d"
RUNNER="GitHub Actions 1000449748";BOOT="c32217e2-5e20-4738-ae51-eb2e99625c89"
ZIP="d44c31c884be52ba564375e3596ecbbe3c9b2c5e59f609f0c85498e84092c344"
PRE="e5211c58fa2fb15970653624e51d481246d95977";FINAL="f186ca3eb888b444508af28c31f37b81c5d8ff48";AUDIT="7e2dc5d1b316b378082d6d9ebbc75918e31e8100"
REPORT="9905edea7bd5ca29cbb801869258a62189a82f996f22239d6f91cd40e7a8eb1d"
IR="f1aec86ca916bc9600e6d5e08150e1a9e8addd361979749b1015f9f79ba96493"
INPUT="45a760d82ebecd74d5c402ccdbf20c6f120d6f1a99364883aaedaebd9ca839e5"
CERT="d50bcc1487964a68f30d6b76d31e20cb66e86b7ffb007182ba1e20c6474129e9"

def need(ok,label):
    if not ok:raise ValueError("R63:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent():return load("research/minimal_core/integration/r66_r17_r62_exact_robust_objective_mixture_independent.py","826876b852b182c19bcc027d67ee4e5f392a0bde","r63_a62")
def core():return load("runtime/kuuos_native_active_self_organization_objective_clarification_v0_24.py","06ee023509f13271140c5e6692f830c625ab47ae","r63_core")
def steps(a,d,ref):return a.all_steps(d,ref)+("R63_BIND","R63_POLICY","R63_RESTORE","R63_CERTIFICATE")
def vec(v):return tuple(map(Q,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def fixed_files(d):
    return dict(d.FILES,**{"r62-input.json":INPUT,"r62-normal.json":REPORT,"r62-optimized.json":REPORT,"r62-certificate-audit.json":CERT})

def bind(z,out):
    a=parent();d=a.driver();ref=d.oracle();c=d.core()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49294840510-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R62_EXACT_ROBUST_MIXTURE_INDEPENDENT_PASS" and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16754154047" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="bc81126f46b22a6fa991424d38e7bea13df7fab0" and fr["evidence_tree"]=="c3449cfede362c08bc80d1671d773b9261dc5165" and fr["independent_result_sha256"]==IR and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49294840510-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    need(z.stat().st_size==2881803 and sha(z.read_bytes())==ZIP,"parent_zip")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==313 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"parent_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"parent_member:"+n)
        rb=f.read("r62-independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        a.final_gate(pre,rb,aa,fr["steps"],scope,d,ref);need(sha(rb)==IR,"parent_result")
        old=json.loads(rb)
        for n,h in fixed_files(d).items():need(sha(f.read(n))==h and pre["files"][n]==h and f.read(n)==(out/n).read_bytes(),"fixed_file:"+n)
    now=read(out/"r62-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and old["boot"]==BOOT,"fresh_parent")
    need(now["main_context"]==ref.oracle().context()==read(out/"r60-main-context.json") and now["current_main_certified"] is False,"main_context")
    put(out/"r63-parent-binding.json",dict(status="R62_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",old_run=RUN,old_runner=RUNNER,old_boot=BOOT,fresh_run=now["run_id"],fresh_runner=now["runner"],fresh_boot=now["boot"],archive_sha256=ZIP,old_independent_result_sha256=IR,fresh_independent_result_sha256=sha((out/"r62-independent-result.json").read_bytes()),prior_git_archives=54,parent_final_receipt_blob=FINAL,parent_zip_audit_blob=AUDIT,**ref.FLAGS))
    put(out/"r63-input.json",dict(schema="r63-robust-objective-clarification-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(read(out/"r62-normal.json")),parent_summary_digest=c.dig(old["fresh"]),parent_file_sha256=fixed_files(d),parent_independent_result_sha256=IR,parent_final_receipt_blob=FINAL,parent_zip_sha256=ZIP,fixed_native_root=d.ROOT,fixed_native_tree=d.ROOT_TREE,prior_git_archives=54,raw_failure_artifacts=1))

def replay(out,dst):
    a=parent();d=a.driver();ref=d.oracle();c=d.core();r=core();x=read(out/"r63-input.json")
    need(x["parent_file_sha256"]==fixed_files(d) and all(sha((out/n).read_bytes())==h for n,h in fixed_files(d).items()) and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blob"]==FINAL and x["parent_zip_sha256"]==ZIP and x["fixed_native_root"]==d.ROOT and x["fixed_native_tree"]==d.ROOT_TREE,"binding")
    b=read(out/"r63-parent-binding.json")
    need(b["status"]=="R62_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and b["fresh_independent_result_sha256"]==sha((out/"r62-independent-result.json").read_bytes()) and all(b[k]==v for k,v in ref.FLAGS.items()) and read(out/"r60-main-context.json")==ref.oracle().context(),"fresh_binding")
    order=("r62-normal.json","r62-independent-result.json","r61-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    args=[read(out/n) for n in order]
    for label,xx,rr in (("memory",dict(x,memory_head="0"*64),args[0]),("authority",x,dict(args[0],authority=True)),("archive",dict(x,prior_git_archives=53),args[0])):
        try:r.evaluate(xx,rr,*args[1:],c,ref)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,r.evaluate(x,*args,c,ref))

def verify(report,parent_report,ref):
    """Verify all exact game witnesses and conditional signal composition.
    Pricing Bellman values are replayed by the runtime and not independently
    reconstructed in this Sandbox certificate checker.
    """
    C=core();C.channel_check()
    need(report["status"]=="R63_CONDITIONAL_ROBUST_OBJECTIVE_CLARIFICATION" and report["schema"]=="r63-robust-objective-clarification-v1" and report["memory_head"]==ref.JOIN and report["checkpoint_digest"]==ref.CHECKPOINT and report["prior_git_archives"]==54 and report["raw_failure_artifacts"]==1,"report")
    need(all(report[k]==v for k,v in ref.FLAGS.items()) and all(report[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(report["channels"]=={k:[C.ss(r) for r in v] for k,v in C.CHANNELS.items()} and report["fee_units"]==C.ss(C.FEES) and report["fee_multipliers"]==C.MULT and report["pricing_limit"]==C.LIMIT,"menu")
    need(report["objective_scope"]=="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and report["clarification_scope"]=="AT_MOST_ONE_PRE_ACQUISITION_SYNTHETIC_OBJECTIVE_SIGNAL_CONDITIONALLY_INDEPENDENT_OF_LATENT_ACQUISITION_STATE" and report["fee_scope"]=="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION" and report["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE","study_scope")
    pg={(g["budget"],g["prior_id"]):g for g in parent_report["groups"]};seen=set()
    counts=dict(exact_cases=0,strict_net_improvement_cases=0,query_used_cases=0,pricing_rounds=0,new_columns=0,mandatory_cases=0,optional_cases=0)
    def column(c,fee,allowed,success,basecols,p,w=None):
        action=c["action"];need(action in allowed and c["execution_permission"] is False,"column")
        gross=vec(c["gross_regrets"]);d=vec(c["regrets"]);f=fee*C.MULT[action]
        need(len(gross)==3 and min(gross)>=0 and Q(c["fee"])==f and d==tuple(x+f for x in gross),"fee")
        source=c["source"]
        if "parent_policy" in source:
            need(w is None and action=="SKIP" and gross==basecols[source["parent_policy"]] and c["id"]=="BASE_"+source["parent_policy"],"parent_column")
            return
        weights=vec(source["weights"]);need(source["action"]==action and len(weights)==3 and min(weights)>=0 and sum(weights)==1 and source["execution_permission"] is False and (w is None or weights==w),"price_weights")
        kernel=C.CHANNELS[action];branches=source["branches"];need(len(branches)==len(kernel[0]) and source["conditional_success"]==success,"signal_count")
        composed=[Q()]*3;mass=Q()
        for s,br in enumerate(branches):
            raw=tuple(weights[r]*kernel[r][s] for r in range(3));q=sum(raw);post=tuple(x/q for x in raw) if q else C.UNIFORM
            need(br["signal"]==s and Q(br["dual_signal_probability"])==q and vec(br["posterior_weights"])==post and br["zero_dual_mass"]==(q==0),"posterior")
            policy=br["policy"];v=vec(policy["regrets"]);cost=vec(policy["conditional_cost"])
            need(len(v)==3 and min(v)>=0 and policy["execution_permission"] is False and vec(policy["weights"])==post and Q(policy["weighted_regret"])==dot(post,v) and policy["conditional_success"]==success and len(cost)==4 and all(x>=0 for x in cost) and Q(policy["expected_cost"])==dot(p,cost) and len(policy["policy_digest"])==64,"policy")
            for r in range(3):composed[r]+=kernel[r][s]*v[r]
            mass+=q
        need(mass==1 and tuple(composed)==gross==vec(source["gross_regrets"]),"signal_composition")
    def game(row,allowed,fee,base,success,basecols,p):
        need(row["menu"]==list(allowed) and Q(row["fee_unit"])==fee and row["execution_permission"] is False,"game")
        cols={c["id"]:c for c in row["initial_columns"]};need(len(cols)==len(row["initial_columns"])>0,"initial_ids")
        for c in cols.values():column(c,fee,allowed,success,basecols,p)
        lows=[];added=row["added_columns"];cursor=0;rounds=row["rounds"];need(1<=len(rounds)<=C.LIMIT,"rounds")
        for n,rr in enumerate(rounds):
            w=vec(rr["dual_weights"]);t=Q(rr["restricted_value"]);need(rr["round"]==n and len(w)==3 and min(w)>=0 and sum(w)==1 and min(dot(w,vec(c["regrets"])) for c in cols.values())==t,"dual")
            mu=rr["mixture"];ids=[m["id"] for m in mu];prob=[Q(m["probability"]) for m in mu]
            need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and min(prob)>0 and sum(prob)==1 and all(i in cols for i in ids),"primal")
            expected=tuple(sum(z*Q(cols[i]["regrets"][r]) for z,i in zip(prob,ids,strict=True)) for r in range(3))
            need(expected==vec(rr["expected_regret"]) and max(expected)==dot(w,expected)==t and all(dot(w,vec(cols[i]["regrets"]))==t for i in ids),"duality")
            offers=rr["all_action_prices"];need([c["action"] for c in offers]==list(allowed),"offers")
            for c in offers:column(c,fee,allowed,success,basecols,p,w)
            best=min(offers,key=lambda c:(dot(w,vec(c["regrets"])),allowed.index(c["action"])))
            lo=dot(w,vec(best["regrets"]));lows.append(lo)
            need(0<=lo<=t and Q(rr["pricing_lower"])==lo and rr["best_action"]==best["action"] and rr["strict_violation"]==(lo<t),"separation")
            if n+1<len(rounds):
                need(lo<t and cursor<len(added) and added[cursor]==best and best["id"] not in cols and vec(best["regrets"]) not in [vec(c["regrets"]) for c in cols.values()],"new_column");cols[best["id"]]=best;cursor+=1
            else:need(lo==t or len(rounds)==C.LIMIT,"stop")
        L=max(lows);U=t
        need(cursor==len(added) and Q(row["lower"])==L<=U==Q(row["upper"]) and Q(row["gap"])==U-L and row["status"]==("EXACT_FULL_STATED_FINITE_CLASS" if lo==t else "BOUNDED_PRICING_CAP") and row["mixture"]==mu,"bounds")
        masses={a:sum((z for z,i in zip(prob,ids,strict=True) if cols[i]["action"]==a),Q()) for a in allowed}
        need({a:str(z) for a,z in masses.items()}==row["action_probabilities"] and Q(row["expected_query_fee"])==sum(z*fee*C.MULT[a] for a,z in masses.items()) and Q(row["net_improvement_lower"])==base-U and Q(row["net_improvement_upper"])==base-L,"improvement")
        counts["exact_cases"]+=int(lo==t);counts["pricing_rounds"]+=len(rounds);counts["new_columns"]+=len(added)
        if allowed==tuple(C.CHANNELS):
            need(U<=base,"optional_dominates_skip");counts["optional_cases"]+=1;counts["strict_net_improvement_cases"]+=int(base>U);counts["query_used_cases"]+=int(sum(z for a,z in masses.items() if a!="SKIP")>0)
        else:
            counts["mandatory_cases"]+=1;need(Q(row["signal_ignoring_upper"])==base and Q(row["effective_upper"])==min(base,U) and L<=min(base,U),"mandatory_bound")
        return L,U
    for g in report["groups"]:
        k=g["budget"],g["prior_id"];need(k in pg and k not in seen and g["execution_permission"] is False,"group");seen.add(k);parent=pg[k]
        p=vec(g["joint_prior"]);base=Q(parent["upper"]);need(p==vec(parent["joint_prior"]) and base==Q(parent["lower"])==Q(g["baseline_robust_regret"]) and g["historical_deterministic_obstruction"]==(parent["deterministic_status"]!="EXACT_BOUNDS_MEET"),"parent_group")
        success=parent["rounds"][0]["pricing"]["conditional_success"];basecols={c["id"]:vec(c["regrets"]) for c in parent["initial_columns"]+parent["added_columns"]}
        need(len(g["mandatory"])==2 and len(g["optional"])==3,"menus")
        for action,row in zip(("ERASURE","NOISY"),g["mandatory"],strict=True):
            l,u=game(row,(action,),Q(0),base,success,basecols,p)
            if action=="ERASURE":need(l<=base*Q(3,4)<=min(u,base),"analytic_erasure")
        opt=[game(row,tuple(C.CHANNELS),fee,base,success,basecols,p) for fee,row in zip(C.FEES,g["optional"],strict=True)]
        need(all(x[0]<=y[1] for x,y in zip(opt,opt[1:])) and (base!=0 or all(x[1]==0 for x in opt)),"monotonic")
    need(seen==set(pg) and len(seen)==report["group_cases"]==36 and counts["mandatory_cases"]==72 and counts["optional_cases"]==108 and all(report[k]==v for k,v in counts.items()),"coverage")
    return dict(status="R63_EXACT_GAME_AND_SIGNAL_CERTIFICATES_PASS",group_cases=36,independent_bellman_recomputed=False,**counts,**ref.FLAGS)

def certificate(out):
    a=parent();d=a.driver();ref=d.oracle();p=out/"r63-normal.json"
    need(p.read_bytes()==(out/"r63-optimized.json").read_bytes(),"optimized")
    put(out/"r63-certificate-audit.json",dict(report_sha256=sha(p.read_bytes()),**verify(read(p),read(out/"r62-normal.json"),ref)))

def preupload(out):
    a=parent();d=a.driver();ref=d.oracle();st={k:os.environ[k] for k in steps(a,d,ref)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==d.MAIN,"steps")
        p=out/"r63-normal.json";need(p.read_bytes()==(out/"r63-optimized.json").read_bytes() and read(out/"r63-certificate-audit.json")==dict(report_sha256=sha(p.read_bytes()),**verify(read(p),read(out/"r62-normal.json"),ref)),"certificate");ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R63_PREUPLOAD_PASS" if ok else "R63_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=d.HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,aa,st,scope,p,a,d,ref):
    need(pre["status"]=="R63_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(a,d,ref),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==d.MAIN and pre["historical_main"]==d.HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r63-normal.json"]==pre["files"]["r63-optimized.json"]==sha(rb) and all(pre["files"][n]==h for n,h in fixed_files(d).items()),"binding")
    need(read(p/"r63-certificate-audit.json")==dict(report_sha256=sha(rb),**verify(json.loads(rb),read(p/"r62-normal.json"),ref)),"certificate")

def final(f):
    a=parent();d=a.driver();ref=d.oracle();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r63-normal.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,scope,p,a,d,ref)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        need(read(p/"r60-main-context.json")==ref.oracle().context(),"context")
        for bs,zz,ss in ((rb+b" ",aa,scope),(rb,dict(aa,git_subtree="0"*40),scope),(rb,dict(aa,zip_sha256="0"*64),scope),(rb,aa,dict(scope,observed_main=d.HISTORICAL))):
            try:final_gate(pre,bs,zz,st,ss,p,a,d,ref)
            except ValueError:pass
            else:need(False,"tamper")
        ok=True;h=sha(rb)
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R63_ROBUST_OBJECTIVE_CLARIFICATION_SANDBOX_PASS" if ok else "R63_ROBUST_OBJECTIVE_CLARIFICATION_SANDBOX_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=d.HISTORICAL,current_main_certified=False,result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","certificate","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
