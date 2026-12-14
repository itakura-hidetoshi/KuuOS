"""R63 separate-runner normalized posterior-loss and robust signal audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No actual objective query, resource grant, calibration or execution.
"""
import copy,hashlib,importlib.util,itertools,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache

HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r63-robust-objective-clarification-49297246585-1"
RUN=49297246585;HEAD="6f3251a39d4b7420ed61f84364356974f2ec351e"
RUNNER="GitHub Actions 1000449749";BOOT="b4ce5ea7-3dad-413e-9a9c-7d87ba140b8c"
ZIP="5fa759944fa487d3a1b18c75c9c979b7e329da182330f349b96ca772b849231c"
PRE="328b298df544f8a8a7f8a9afa46ff2943baca925";FINAL="f36da852aa91f184ea05c142b3132a0c9af7f710";AUDIT="f5381eeb134726af270840dd11b76b3eb35ac953"
REPORT="ed6e4e92778e0f0d3843bde785f0132e0d2ddabf14723fe9ea4a84518fe857de"
INPUT="69f044963334c134516bc4ee64359a826d6c22753c51402f2a9c36f68d65cebc"
CERT="4c4e365423636b214127bd3117359c7a5454009fc131fa6dd3b396a8f88f1d7e"
C={
    "SKIP":((F(1),),(F(1),),(F(1),)),
    "ERASURE":((F(1,4),F(0),F(0),F(3,4)),(F(0),F(1,4),F(0),F(3,4)),(F(0),F(0),F(1,4),F(3,4))),
    "NOISY":((F(3,4),F(1,8),F(1,8)),(F(1,8),F(3,4),F(1,8)),(F(1,8),F(1,8),F(3,4))),
}
FEES=(F(0),F(1,1024),F(1,64));MUL={"SKIP":0,"ERASURE":1,"NOISY":2}
UNIFORM=(F(1,3),)*3

def need(ok,label):
    if not ok:raise ValueError("R63-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def vec(v):return tuple(map(F,v))
def ss(v):return list(map(str,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
def driver():
    p=REPO/"research/minimal_core/integration/r66_r17_r63_robust_objective_clarification.py"
    need(blob(p.read_bytes())=="e5bdcedcc4e0228197bf52e9ee85f2d004cf441f","driver")
    s=importlib.util.spec_from_file_location("r63_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def steps(x,a,d,ref):return x.steps(a,d,ref)+("R63_INDEPENDENT",)
def fixed_files(x,d):
    return dict(x.fixed_files(d),**{"r63-input.json":INPUT,"r63-normal.json":REPORT,"r63-optimized.json":REPORT,"r63-certificate-audit.json":CERT})

def derive(report,parent,r60,r58,p57,g,a,ref):
    """Reconstruct full menu pricing using R62's independently certified
    normalized posterior opportunity-loss recursion, not R63's runtime.
    Restricted game optimality is checked by primal/dual witnesses.
    """
    need(report["status"]=="R63_CONDITIONAL_ROBUST_OBJECTIVE_CLARIFICATION" and report["schema"]=="r63-robust-objective-clarification-v1" and report["memory_head"]==ref.JOIN and report["checkpoint_digest"]==ref.CHECKPOINT,"report")
    for t in (report,parent,r60):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(report["channels"]=={k:[ss(r) for r in z] for k,z in C.items()} and report["fee_units"]==ss(FEES) and report["fee_multipliers"]==MUL and report["prior_git_archives"]==54 and report["raw_failure_artifacts"]==1 and report["pricing_limit"]==32,"fixed_menu")
    need(report["objective_scope"]=="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and report["clarification_scope"]=="AT_MOST_ONE_PRE_ACQUISITION_SYNTHETIC_OBJECTIVE_SIGNAL_CONDITIONALLY_INDEPENDENT_OF_LATENT_ACQUISITION_STATE" and report["fee_scope"]=="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION" and report["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE","research_scope")
    price,clear=a.model(r60,r58,p57,g)
    pg={(x["budget"],x["prior_id"]):x for x in parent["groups"]}
    known={(x["reward"],x["budget"],x["prior_id"],x["mode"]):x for x in r60["policy_results"]}
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(a.PRIORS,a.PRIORS)]
    need(len(pg)==36 and len(known)==972,"parent_coverage")
    seen=set();games=round_count=added_count=signal_checks=bellman_count=0
    mandatory_count=optional_count=0
    fee_summary=[dict(fee=str(f),strict_improvement=0,query_used=0) for f in FEES]
    positive=[];erasure_exact=0
    for group in report["groups"]:
        b,j=group["budget"],group["prior_id"];key=(b,j)
        need(key in pg and key not in seen and group["execution_permission"] is False,"group");seen.add(key)
        old=pg[key];p=grid[j];base=F(old["upper"])
        need(vec(group["joint_prior"])==p and base==F(old["lower"])==F(group["baseline_robust_regret"]) and old["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS" and group["historical_deterministic_obstruction"]==(old["deterministic_status"]!="EXACT_BOUNDS_MEET"),"baseline")
        vstar=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in a.REWARDS)
        basecols={c["id"]:vec(c["regrets"]) for c in old["initial_columns"]+old["added_columns"]}
        success=old["rounds"][0]["pricing"]["conditional_success"]
        @lru_cache(None)
        def child(w):return price(b,j,p,w,vstar)
        def check_col(col,fee,allowed,w0=None):
            nonlocal signal_checks
            action=col["action"];need(action in allowed and col["execution_permission"] is False,"column")
            fee0=fee*MUL[action];d=vec(col["regrets"]);gross=vec(col["gross_regrets"])
            need(len(d)==len(gross)==3 and min(gross)>=0 and F(col["fee"])==fee0 and d==tuple(v+fee0 for v in gross),"fee")
            s=col["source"]
            if "parent_policy" in s:
                need(w0 is None and action=="SKIP" and col["id"]=="BASE_"+s["parent_policy"] and basecols[s["parent_policy"]]==gross,"parent_column")
                return d
            w=vec(s["weights"]);need(min(w)>=0 and len(w)==3 and sum(w)==1 and (w0 is None or w0==w) and s["action"]==action and s["conditional_success"]==success and s["execution_permission"] is False,"query_source")
            K=C[action];br=s["branches"];need(len(br)==len(K[0]),"signals")
            # Enumerate the conditional state of the objective under each
            # signal. Price each branch by an independent Bellman method.
            probs=[];posteriors=[];values=[]
            for k,branch in enumerate(br):
                joint=tuple(w[r]*K[r][k] for r in range(3));q=sum(joint)
                posterior=tuple(z/q for z in joint) if q else UNIFORM
                need(branch["signal"]==k and F(branch["dual_signal_probability"])==q and vec(branch["posterior_weights"])==posterior and branch["zero_dual_mass"]==(q==0),"signal_posterior")
                actual=child(posterior);need(actual==branch["policy"] and actual["conditional_success"]==success,"independent_bellman_policy:"+str(key)+":"+action+":"+str(k))
                probs.append(q);posteriors.append(posterior);values.append(vec(actual["regrets"]));signal_checks+=1
            need(sum(probs)==1 and tuple(sum(q*z[r] for q,z in zip(probs,posteriors,strict=True)) for r in range(3))==w,"martingale")
            # Check both coordinate-wise and scalar disintegration.
            independent=tuple(sum(K[r][k]*values[k][r] for k in range(len(br))) for r in range(3))
            need(independent==gross==vec(s["gross_regrets"]) and dot(w,gross)==sum(q*dot(z,v) for q,z,v in zip(probs,posteriors,values,strict=True)),"regret_disintegration")
            return d
        def game(row,allowed,fee):
            nonlocal games,round_count,added_count
            need(row["menu"]==list(allowed) and F(row["fee_unit"])==fee and row["execution_permission"] is False,"menu")
            cols={};actions={}
            for c in row["initial_columns"]:
                need(c["id"] not in cols,"initial_id")
                cols[c["id"]]=check_col(c,fee,allowed);actions[c["id"]]=c["action"]
            need(bool(cols),"initial")
            rounds=row["rounds"];add=row["added_columns"];cursor=0;lows=[]
            need(1<=len(rounds)<=32,"round_count")
            for i,rr in enumerate(rounds):
                w=vec(rr["dual_weights"]);t=F(rr["restricted_value"])
                need(rr["round"]==i and len(w)==3 and min(w)>=0 and sum(w)==1 and min(dot(w,d) for d in cols.values())==t,"dual")
                mu=rr["mixture"];ids=[m["id"] for m in mu];mass=[F(m["probability"]) for m in mu]
                need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and all(k in cols for k in ids) and min(mass)>0 and sum(mass)==1,"primal")
                e=tuple(sum(z*cols[k][r] for k,z in zip(ids,mass,strict=True)) for r in range(3))
                need(e==vec(rr["expected_regret"]) and max(e)==dot(w,e)==t and all(dot(w,cols[k])==t for k in ids),"weak_duality_equality")
                offers=rr["all_action_prices"]
                need([c["action"] for c in offers]==list(allowed),"all_actions")
                q=[dot(w,check_col(c,fee,allowed,w)) for c in offers]
                lo=min(q);best=offers[q.index(lo)];lows.append(lo)
                need(0<=lo<=t and F(rr["pricing_lower"])==lo and rr["best_action"]==best["action"] and rr["strict_violation"]==(lo<t),"separation")
                if i+1<len(rounds):
                    need(lo<t and cursor<len(add) and add[cursor]==best and best["id"] not in cols and vec(best["regrets"]) not in cols.values(),"append")
                    cols[best["id"]]=vec(best["regrets"]);actions[best["id"]]=best["action"];cursor+=1
                else:need(lo==t,"global_exactness")
            need(cursor==len(add) and max(lows)==lo==t and F(row["lower"])==F(row["upper"])==t and F(row["gap"])==0 and row["status"]=="EXACT_FULL_STATED_FINITE_CLASS" and row["mixture"]==mu,"full_game")
            m={a0:sum((z for k,z in zip(ids,mass,strict=True) if actions[k]==a0),F(0)) for a0 in allowed}
            need(row["action_probabilities"]=={a0:str(z) for a0,z in m.items()} and F(row["expected_query_fee"])==sum(z*fee*MUL[a0] for a0,z in m.items()) and F(row["net_improvement_lower"])==F(row["net_improvement_upper"])==base-t,"net_value")
            games+=1;round_count+=len(rounds);added_count+=cursor
            return t,m
        need(len(group["mandatory"])==2 and len(group["optional"])==3,"menus")
        for action,row in zip(("ERASURE","NOISY"),group["mandatory"],strict=True):
            t,m=game(row,(action,),F(0));mandatory_count+=1
            need(t<=base and F(row["signal_ignoring_upper"])==base and F(row["effective_upper"])==t,"ignore_signal")
            if action=="ERASURE":
                need(t==F(3,4)*base,"analytic_erasure");erasure_exact+=1
        values=[]
        for i,(fee,row) in enumerate(zip(FEES,group["optional"],strict=True)):
            t,m=game(row,tuple(C),fee);optional_count+=1;values.append(t)
            need(t<=base,"skip_bound")
            used=m["SKIP"]<1;improved=t<base
            fee_summary[i]["strict_improvement"]+=int(improved);fee_summary[i]["query_used"]+=int(used)
            if improved:positive.append(dict(budget=b,prior_id=j,fee=str(fee),baseline=str(base),value=str(t),improvement=str(base-t),action_probabilities={k:str(z) for k,z in m.items()}))
        need(values==sorted(values),"fee_monotonicity")
        bellman_count+=child.cache_info().currsize;child.cache_clear()
    clear()
    need(seen==set(pg) and (games,mandatory_count,optional_count,round_count,added_count,erasure_exact,len(positive))==(180,72,108,192,12,36,11),"observed_counts")
    need([(x["strict_improvement"],x["query_used"]) for x in fee_summary]==[(6,6),(4,4),(1,1)],"observed_fee_cases")
    need(tuple(report[k] for k in ("group_cases","mandatory_cases","optional_cases","exact_cases","pricing_rounds","new_columns","strict_net_improvement_cases","query_used_cases"))==(36,72,108,180,192,12,11,11),"report_counts")
    return dict(group_cases=36,mandatory_cases=72,optional_cases=108,exact_cases=180,pricing_rounds=192,new_columns=12,strict_net_improvement_cases=11,query_used_cases=11,analytic_erasure_checks=36,signal_policy_checks=signal_checks,distinct_bellman_weights=bellman_count,fee_summary=fee_summary,positive_improvement_cases=positive,method="INDEPENDENT_NORMALIZED_POSTERIOR_LOSS_BELLMAN_AND_SIGNAL_DISINTEGRATION_WEAK_DUALITY",**ref.SCOPE,**ref.FLAGS)

def compare(z,out):
    x=driver();a=x.parent();d=a.driver();ref=d.oracle()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49297246585-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R63_ROBUST_OBJECTIVE_CLARIFICATION_SANDBOX_PASS" and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16756233486" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="b5eae8c76c31cff2ce485c419a4ef90a1200aed3" and fr["evidence_tree"]=="4b0a67685eb2baab62e9daaf14b415e50813e17f" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_final")
    api=read(out/"49297246585-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    need(z.stat().st_size==3369387 and sha(z.read_bytes())==ZIP,"sandbox_zip")
    order=("r63-normal.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==324 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        rb=f.read("r63-normal.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        x.final_gate(pre,rb,aa,fr["steps"],scope,D,a,d,ref)
        for n,h in fixed_files(x,d).items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fresh_fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        old=derive(*(json.loads(f.read(n)) for n in order),a,ref)
    args=[read(out/n) for n in order];fresh=derive(*args,a,ref);need(old==fresh,"independent_reproduction")
    for label,mut in (("authority",lambda t:t.update(authority=True)),("channel",lambda t:t["channels"]["ERASURE"][0].__setitem__(0,"1")),("fee",lambda t:t["groups"][0]["mandatory"][0]["initial_columns"][0].update(fee="1")),("pricing",lambda t:t["groups"][0]["mandatory"][0]["rounds"][0]["all_action_prices"][0]["source"]["branches"][0]["policy"].update(weighted_regret="1"))):
        bad=copy.deepcopy(args[0]);mut(bad)
        try:derive(bad,*args[1:],a,ref)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run!=RUN and runner!=RUNNER and boot!=BOOT and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    ctx=ref.oracle().context();need(ctx==read(out/"r60-main-context.json"),"context")
    put(out/"r63-independent-result.json",dict(status="R63_INDEPENDENT_ROBUST_OBJECTIVE_CLARIFICATION_PASS",sandbox=old,fresh=fresh,sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=55,raw_failure_artifacts=1,group_cases_checked=72,exact_cases_checked=360,pricing_rounds_checked=384,new_column_checks=24,strict_net_improvement_checks=22,analytic_erasure_checks=72,signal_policy_checks=old["signal_policy_checks"]+fresh["signal_policy_checks"],distinct_bellman_weights_checked=old["distinct_bellman_weights"]+fresh["distinct_bellman_weights"],independent_tamper_refusals=True,main_context=ctx,current_main_certified=False,**ref.SCOPE,**ref.FLAGS))

def valid(r,ref,scope):
    need(r["status"]=="R63_INDEPENDENT_ROBUST_OBJECTIVE_CLARIFICATION_PASS" and r["sandbox"]==r["fresh"] and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(scope["run_id"])!=RUN and r["runner"]==scope["runner"]!=RUNNER and r["boot"]!=BOOT and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    req=dict(prior_git_archives_reaudited=55,raw_failure_artifacts=1,group_cases_checked=72,exact_cases_checked=360,pricing_rounds_checked=384,new_column_checks=24,strict_net_improvement_checks=22,analytic_erasure_checks=72,independent_tamper_refusals=True,current_main_certified=False)
    need(all(r[k]==v for k,v in req.items()) and r["main_context"]==ref.oracle().context(),"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    f=r["fresh"];need(tuple(f[k] for k in ("group_cases","mandatory_cases","optional_cases","exact_cases","pricing_rounds","new_columns","strict_net_improvement_cases","query_used_cases","analytic_erasure_checks"))==(36,72,108,180,192,12,11,11,36) and len(f["positive_improvement_cases"])==11 and all(F(x["improvement"])>0 for x in f["positive_improvement_cases"]) and [(v["strict_improvement"],v["query_used"]) for v in f["fee_summary"]]==[(6,6),(4,4),(1,1)] and r["signal_policy_checks"]==2*f["signal_policy_checks"]>0 and r["distinct_bellman_weights_checked"]==2*f["distinct_bellman_weights"]>0,"summary")

def preupload(out):
    x=driver();a=x.parent();d=a.driver();ref=d.oracle();st={k:os.environ[k] for k in steps(x,a,d,ref)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==d.MAIN,"steps")
        r=read(out/"r63-independent-result.json");valid(r,ref,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        need(all(sha((out/n).read_bytes())==h for n,h in fixed_files(x,d).items()),"fixed")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R63_INDEPENDENT_PREUPLOAD_PASS" if ok else "R63_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=d.HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,aa,st,scope,x,a,d,ref):
    need(pre["status"]=="R63_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(x,a,d,ref),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==d.MAIN and pre["historical_main"]==d.HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r63-independent-result.json"]==sha(rb) and all(pre["files"][n]==h for n,h in fixed_files(x,d).items()),"binding")
    valid(json.loads(rb),ref,scope)

def final(f):
    x=driver();a=x.parent();d=a.driver();ref=d.oracle();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r63-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,scope,x,a,d,ref)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        need(read(p/"r60-main-context.json")==ref.oracle().context(),"context")
        for bs,zz,ss0 in ((rb+b" ",aa,scope),(rb,dict(aa,git_subtree="0"*40),scope),(rb,dict(aa,zip_sha256="0"*64),scope),(rb,aa,dict(scope,observed_main=d.HISTORICAL))):
            try:final_gate(pre,bs,zz,st,ss0,x,a,d,ref)
            except ValueError:pass
            else:need(False,"tamper")
        ok=True;h=sha(rb)
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R63_ROBUST_OBJECTIVE_CLARIFICATION_INDEPENDENT_PASS" if ok else "R63_ROBUST_OBJECTIVE_CLARIFICATION_INDEPENDENT_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=d.HISTORICAL,current_main_certified=False,independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
