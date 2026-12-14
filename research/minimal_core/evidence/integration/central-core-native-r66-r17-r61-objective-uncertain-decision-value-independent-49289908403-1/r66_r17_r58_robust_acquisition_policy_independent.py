"""R58 independent audit: normalized scalar Bellman recursion, fixed-policy
conditional replay and exact per-task retry-cost convolution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Synthetic evidence acquisition only; no actual authority or empirical inference.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile,copy
from fractions import Fraction as Q
from functools import lru_cache
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r58-robust-acquisition-policy-49272509666-1"
OLD_RUN=49272509666;OLD_HEAD="1828be617398e8f2aea15b898d69e584c2678fde"
OLD_RUNNER="GitHub Actions 1000449698";OLD_BOOT="66c53220-8f85-4075-aafe-06b6e014460b"
ZIP="8fcfb938d88df8ce3e0c1d1fef97e13d2235ee81ab68c7ad7d3c1463649acf50"
INPUT="c83b4980bd91a7f68e50536a808901c60929c7c3daebf9afbeb2edd7add896c2"
REPORT="9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700"
PARENT="0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab"
GRAPH="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
REGRESSION="7f7152758c6f25465dd753bdc6c2283b8d56840d9c156015193ff6802b47db5d"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE")
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
COST=(2,2,2,1,1,1,1,2,2);EXT=(True,True,True,False,False,False,False,True,True)
OUT=("SYNTHETIC_COMPLETED","NO_DATA","DECLINED")
MOD=("BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC")
BUDGETS=(13,14,16,18); PRIORS=(Q(1,4),Q(1,2),Q(3,4))
ALL=511
def need(ok,label):
    if not ok: raise ValueError("R58-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def parent_oracle():
    p=HERE.with_name("r66_r17_r57_evidence_acquisition_policy_independent.py")
    need(blob(p.read_bytes())=="c2ba90ea22df45fd66fbc417723bd62aea81eb46","parent_oracle_pin")
    s=importlib.util.spec_from_file_location("r58_independent_parent",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def check(a,b,label="report"):
    if isinstance(b,dict):
        need(isinstance(a,dict) and set(a)==set(b),label+":fields")
        for k,v in b.items():check(a[k],v,label+"."+k)
    elif isinstance(b,list):
        need(isinstance(a,list) and len(a)==len(b),label+":length")
        for x,y in zip(a,b,strict=True):check(x,y,label+"[]")
    elif isinstance(b,float):
        need(type(a) in (int,float) and math.isfinite(a) and abs(a-b)<=2e-12,label+":numerical")
    else:need(type(a)==type(b) and a==b,label)
def strings(x):return list(map(str,x))
def dot(p,v):return sum((x*y for x,y in zip(p,v,strict=True)),Q())
def marg(p,model):
    return (p[0]+p[1],p[2]+p[3]) if model else (p[0]+p[2],p[1]+p[3])
def prior(l,q):return ((1-l)*(1-q),(1-l)*q,l*(1-q),l*q)
def local(p,L,i):
    j=tuple(tuple(p[h]*L[h][k] for h in range(4)) for k in range(3))
    y=tuple(sum(row) for row in j);t=tuple(tuple(x/v for x in row) if v else None for row,v in zip(j,y,strict=True))
    need(sum(y)==1 and tuple(sum(row[h] for row in j) for h in range(4))==p,"joint")
    def mi(rows):
        cols=tuple(sum(row[h] for row in rows) for h in range(len(rows[0])))
        return math.fsum(float(x)*math.log(float(x/(y[k]*cols[h]))) for k,row in enumerate(rows) for h,x in enumerate(row) if x)
    a=mi(j);m=mi(tuple(marg(row,True) for row in j));z=mi(tuple(marg(row,False) for row in j))
    # Direct conditional MI on the joint table, not subtraction.
    def cond(by_model):
        group=lambda h:h//2 if by_model else h%2
        gp=marg(p,by_model)
        return math.fsum(float(x)*math.log(float(x*gp[group(h)]/(p[h]*sum(row[u] for u in range(4) if group(u)==group(h))))) for row in j for h,x in enumerate(row) if x)
    zm=cond(True);mz=cond(False)
    need(min(a,m,z,zm,mz)>=-2e-12 and abs(a-m-zm)<=2e-12 and abs(a-z-mz)<=2e-12,"chain_rule")
    cov=[str(v[3]-marg(v,True)[1]*marg(v,False)[1]) if v is not None else None for v in t]
    # Exact posterior variance reduction, separately recorded from Shannon information.
    variance=[]
    for by_model in (True,False):
        q=marg(p,by_model)[1]
        second=sum(y[k]*marg(v,by_model)[1]**2 for k,v in enumerate(t) if v is not None)
        reduction=second-q*q
        expected=sum(y[k]*marg(v,by_model)[1]*(1-marg(v,by_model)[1]) for k,v in enumerate(t) if v is not None)
        need(0<=reduction<=q*(1-q) and reduction+expected==q*(1-q),"variance_total")
        variance.append(str(reduction))
    row=dict(task=NAMES[i],outcomes=[dict(outcome=OUT[k],probability=str(y[k]),joint_posterior=strings(v) if v is not None else None,model_posterior=strings(marg(v,True)) if v is not None else None,readiness_posterior=strings(marg(v,False)) if v is not None else None,posterior_model_readiness_covariance=cov[k]) for k,v in enumerate(t)],information_nats={k:round(max(0.,v),15) for k,v in zip(("joint","model","readiness","readiness_given_model","model_given_readiness"),(a,m,z,zm,mz),strict=True)},synthetic_only=True,execution_permission=False)
    return row,variance
def solve_system(frontier,K):
    floor={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    @lru_cache(None)
    def convolution(rem,b,h):
        if b<0:return Q()
        if rem==0:return Q(1)
        i=(rem&-rem).bit_length()-1
        s,n,_=K[i][h]
        # k failures of type NO_DATA followed by one success; DECLINED contributes zero.
        return sum((n**k*s*convolution(rem^(1<<i),b-(k+1)*COST[i],h) for k in range(b//COST[i])),Q())
    def joint(m,b,p,i,k):
        mass=tuple(p[h]*K[i][h][k] for h in range(4));a=sum(mass)
        if not a:return None
        return a,m|1<<i if k==0 else m,b-COST[i],tuple(v/a for v in mass)
    @lru_cache(None)
    def scalar(m,b,p):
        need(m in frontier and b>=0 and sum(p)==1 and all(v>0 for v in p),"belief_state")
        if m==ALL:return Q(1),Q(),()
        if b<floor[m]:return Q(),Q(),()
        options=[]
        expected=dot(p,tuple(convolution(ALL^m,b,h) for h in range(4)))
        for i in frontier[m]:
            if COST[i]>b:continue
            v=Q();c=Q(COST[i])
            for k in (0,1):
                t=joint(m,b,p,i,k)
                if t:
                    a,mm,bb,pp=t;sv,sc,_=scalar(mm,bb,pp);v+=a*sv;c+=a*sc
            need(v==expected and 0<v<=1 and 0<=c<=b,"convolution_vs_bellman_every_action")
            options.append((v,c,i))
        need(bool(options),"feasible_frontier")
        best=max(v for v,c,i in options);cost=min(c for v,c,i in options if v==best)
        return best,cost,tuple(i for v,c,i in options if (v,c)==(best,cost))
    @lru_cache(None)
    def fixed(m,b,p,h):
        v,c,actions=scalar(m,b,p)
        if not actions:return (Q(1) if m==ALL else Q()),Q()
        i=min(actions);success=Q();cost=Q(COST[i])
        for k in (0,1):
            t=joint(m,b,p,i,k)
            if t:
                _,mm,bb,pp=t;z,u=fixed(mm,bb,pp,h)
                success+=K[i][h][k]*z;cost+=K[i][h][k]*u
        need(success==convolution(ALL^m,b,h) and 0<=cost<=b,"conditional_fixed_policy")
        return success,cost
    return scalar,fixed,convolution
def derive(inp,p,g,report):
    need(inp==dict(schema="r58-robust-acquisition-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),parent_input_sha256="85e74dcef03219ddf91f2cb1acdd0ad0589e3ccc96a929faeaf6248ce27db84f",parent_report_sha256=PARENT,parent_graph_report_sha256=GRAPH,parent_independent_result_sha256="80281a3b68daa82513b595a632a681ee944fe1d39920e2a3985fc4a41f8aa409",parent_final_receipt_blobs=["a2cb807f36ce8859c154105fc2f663645323a874","9390ded5e52fca34d3c229a13e124e23f31e22c7"],prior_archive_count=43),"input")
    need(p["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and p["memory_head"]==g["memory_head"]==JOIN and p["checkpoint_digest"]==g["checkpoint_digest"]==CHECKPOINT and all(p[k]==v for k,v in SCOPE.items()) and all(p[k]==v for k,v in FLAGS.items()),"parent_scope")
    need(tuple(m["id"] for m in p["models"])==MOD and p["task_costs"]==dict(zip(NAMES,COST)) and p["task_external"]==dict(zip(NAMES,EXT)) and p["outcome_order"]==list(OUT),"parent_model")
    K=tuple(tuple(tuple(map(Q,m[("external" if EXT[i] else "evidence")+"_"+z])) for m in p["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(r)==1 and min(r)>=0 and min(r[:2])>0 for L in K for r in L),"kernel")
    frontier=parent_oracle().graph(g);grid=[(l,q,prior(l,q)) for l,q in itertools.product(PRIORS,PRIORS)]
    local_rows=[];variance=[];cov=0
    for j,(l,q,w) in enumerate(grid):
        for i in range(9):
            row,var=local(w,K[i],i);cov+=sum(x["posterior_model_readiness_covariance"] not in (None,"0") for x in row["outcomes"])
            local_rows.append(dict(prior_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=strings(w),**row))
            variance.append(dict(prior_id=j,task=NAMES[i],model_reduction=var[0],readiness_reduction=var[1]))
    check(report["local_information"],local_rows,"local")
    scalar,fixed,conv=solve_system(frontier,K)
    parent={(t["model"],Q(t["prior_ready"]),t["budget"]):t for t in p["policy_results"]}
    plans=[];cross=[];robust=[];oracle_checks=0;equal=0;convolution_rows=[]
    for b in BUDGETS:
        cat=[]
        cv=tuple(conv(ALL,b,h) for h in range(4))
        convolution_rows.append(dict(budget=b,conditional_success=strings(cv)))
        for j,(l,q,w) in enumerate(grid):
            prob,spend,ties=scalar(0,b,w);vs,cs=zip(*(fixed(0,b,w,h) for h in range(4)),strict=True)
            need(vs==cv and prob==dot(w,vs) and spend==dot(w,cs),"root_fixed")
            upper=(1-l)*Q(parent[MOD[0],q,b]["review_probability"])+l*Q(parent[MOD[1],q,b]["review_probability"])
            for m in range(2):
                o=parent[MOD[m],q,b];v=(1-q)*vs[2*m]+q*vs[2*m+1];c=(1-q)*cs[2*m]+q*cs[2*m+1]
                need(v<=Q(o["review_probability"]) and (v<Q(o["review_probability"]) or c>=Q(o["expected_spend"])),"model_upper")
                oracle_checks+=1
            need(prob<=upper,"bayes_upper");equal+=int(prob==upper)
            row=dict(budget=b,policy_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=strings(w),conditional_review_probability=strings(vs),conditional_expected_spend=strings(cs),review_probability=str(prob),expected_spend=str(spend),model_revealed_upper_bound=str(upper),optimal_first_tasks=[NAMES[i] for i in ties],deterministic_first_task=NAMES[min(ties)] if ties else None,synthetic_only=True,execution_permission=False)
            plans.append(row);cat.append((vs,cs,row))
        scores=[]
        for j,(vs,cs,row) in enumerate(cat):
            rows=[]
            for k,(l,q,w) in enumerate(grid):
                pr=dot(w,vs);cost=dot(w,cs);best=Q(cat[k][2]["review_probability"]);bc=Q(cat[k][2]["expected_spend"])
                need(pr<=best and (pr<best or cost>=bc),"cross_prior")
                rows.append(dict(budget=b,policy_id=j,evaluation_prior_id=k,review_probability=str(pr),expected_spend=str(cost),regret=str(best-pr)))
            cross.extend(rows)
            scores.append(dict(policy_id=j,worst_grid_review_probability=str(min(Q(t["review_probability"]) for t in rows)),worst_grid_expected_spend=str(max(Q(t["expected_spend"]) for t in rows)),max_grid_probability_regret=str(max(Q(t["regret"]) for t in rows)),worst_four_state_probability=str(min(vs))))
        best=max(Q(t["worst_grid_review_probability"]) for t in scores);cost=min(Q(t["worst_grid_expected_spend"]) for t in scores if Q(t["worst_grid_review_probability"])==best);reg=min(Q(t["max_grid_probability_regret"]) for t in scores);upper=min(Q(t[2]["review_probability"]) for t in cat)
        need(best==upper and reg==0,"finite_grid_closed_gap")
        robust.append(dict(budget=b,catalogue_scores=scores,finite_catalogue_maximin_probability=str(best),maximin_then_cost_policy_ids=[t["policy_id"] for t in scores if (Q(t["worst_grid_review_probability"]),Q(t["worst_grid_expected_spend"]))==(best,cost)],finite_catalogue_minimax_regret=str(reg),minimax_regret_policy_ids=[t["policy_id"] for t in scores if Q(t["max_grid_probability_regret"])==reg],unrestricted_grid_maximin_upper_bound=str(upper),unrestricted_grid_maximin_gap=str(upper-best),selection_status="HOLD_NO_REVIEW_PATH" if best==0 else "CONDITIONAL_CATALOGUE_ONLY",execution_permission=False))
    check(report["policy_results"],plans,"plans");check(report["cross_prior_results"],cross,"cross");check(report["robust_results"],robust,"robust")
    need((len(local_rows),cov,len(plans),len(cross),len(robust),oracle_checks,equal)==(81,207,36,324,4,72,36),"coverage")
    check({k:report[k] for k in SCOPE},SCOPE,"scope");check({k:report[k] for k in FLAGS},FLAGS,"flags")
    need(report["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and report["schema"]=="r58-robust-acquisition-policy-v1" and report["memory_head"]==JOIN and report["checkpoint_digest"]==CHECKPOINT and report["cycle"]==9 and report["parent_report_digest"]==dig(p) and report["prior_archive_count"]==43 and report["model_scope"]=="FIXED_SYNTHETIC_MODEL_AND_READINESS_LATENT_NOT_EMPIRICAL" and report["prior_scope"]=="NINE_FACTORIZED_PRIORS_POSTERIOR_NOT_FACTORIZED" and report["robust_scope"]=="FINITE_DETERMINISTIC_BAYES_POLICY_CATALOGUE_AND_NINE_PRIORS_NOT_UNRESTRICTED_MINIMAX" and report["retry_scope"]==p["retry_scope"] and report["cost_scope"]==p["cost_scope"] and report["dispatch_decision"]=="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY","report_scope")
    check([report[k] for k in ("local_information_cases","nonzero_posterior_covariances","policy_cases","cross_prior_cases","robust_budget_cases","conditional_oracle_checks","model_revealed_bound_equal_cases")],[81,207,36,324,4,72,36],"report_counts")
    need(report["actual_frontier"]==g["obligation_graph"]["actual_frontier"] and report["hypothesis_order"]==[dict(model=m,readiness=z) for m in MOD for z in ("LOW","HIGH")] and report["tie_scope"]=="LOWEST_TASK_INDEX_AMONG_EQUAL_BAYES_PROBABILITY_AND_EXPECTED_COST","report_binding")
    summary=dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,local_information_cases_checked=81,nonzero_posterior_covariances=207,policy_cases_checked=36,cross_prior_cases_checked=324,robust_budget_cases_checked=4,conditional_oracle_checks=72,model_revealed_bound_equal_cases=36,zero_grid_maximin_gap_cases=4,conditional_convolution_root_checks=144,scalar_cache_states=scalar.cache_info().currsize,fixed_policy_cache_states=fixed.cache_info().currsize,convolution_cache_states=conv.cache_info().currsize,convolution_rows=convolution_rows,exact_variance_reductions=variance,**SCOPE,**FLAGS)
    scalar.cache_clear();fixed.cache_clear();conv.cache_clear()
    return summary,dict(local_information=local_rows,policy_results=plans,cross_prior_results=cross,robust_results=robust)
def compare(z,out):
    pre=parent_oracle().archive_oracle().archive(z,1049083,224,ZIP,"a452ec004bbd389f25679358c3f1b04eb33bb815")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="776ddb48a27da5c8df2cd873f27d1585da6a83ec" and blob(ap.read_bytes())=="e3c4f0e632c82de11b5355b422c17ccf1f89da34" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49272509666-zip-audit.json"),"receipts")
    need(pre["status"]=="R58_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["status"]=="R58_ROBUST_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["artifact_id"]=="16743221697" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="01edb24cca0842d2b3aaa936976f24b2c5e214cb" and fr["evidence_tree"]=="5df879a88cc2eacef63a71126003ef619934d274" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_gate")
    api=read(out/"49272509666-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    files={"r58-input.json":INPUT,"r58-normal.json":REPORT,"r58-optimized.json":REPORT,"r57-normal.json":PARENT,"r56-normal.json":GRAPH,"r58-r1-path-regression.json":REGRESSION}
    with zipfile.ZipFile(z) as f:
        data={name:f.read(name) for name in files}
        for name,digest in files.items():need(sha(data[name])==digest and pre["files"][name]==digest and data[name]==(out/name).read_bytes(),"exact:"+name)
        oldplan=json.loads(f.read("r51-frozen-plan.json"))
        need(oldplan["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and oldplan["run_id"]==OLD_RUN and f.testzip() is None,"sandbox_identity")
    old,expected=derive(*(json.loads(data[n]) for n in ("r58-input.json","r57-normal.json","r56-normal.json","r58-normal.json")))
    fresh,expected2=derive(*(read(out/n) for n in ("r58-input.json","r57-normal.json","r56-normal.json","r58-normal.json")))
    need(old==fresh and expected==expected2,"fresh_agreement")
    for section,path in (("local_information","joint"),("policy_results","policy"),("cross_prior_results","cross"),("robust_results","robust")):
        bad=copy.deepcopy(expected[section])
        if path=="joint":bad[0]["outcomes"][0]["joint_posterior"][0]="0"
        elif path=="policy":bad[9]["conditional_review_probability"][0]="1"
        elif path=="cross":bad[0]["review_probability"]="1"
        else:bad[0]["unrestricted_grid_maximin_gap"]="1"
        try:check(bad,expected[section])
        except ValueError:pass
        else:need(False,"tamper:"+section)
    for flags,key in ((FLAGS,"execution_permission"),(SCOPE,"actual_probability_model")):
        bad=dict(flags);bad[key]=True if key=="execution_permission" else "CALIBRATED"
        try:check(bad,flags)
        except ValueError:pass
        else:need(False,"scope_tamper")
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r58-independent-result.json",dict(status="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=45,local_information_cases_checked=162,policy_cases_checked=72,cross_prior_cases_checked=648,robust_budget_cases_checked=8,conditional_convolution_root_checks=288,independent_tamper_refusals=True,**SCOPE,**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r58-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS" and r.get("local_information_cases_checked")==162 and r.get("policy_cases_checked")==72 and r.get("cross_prior_cases_checked")==648 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R58_INDEPENDENT_PREUPLOAD_PASS" if ok else "R58_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R58_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r58-independent-result.json"]==sha(rb) and pre["files"]["r58-input.json"]==INPUT and pre["files"]["r58-normal.json"]==pre["files"]["r58-optimized.json"]==REPORT and pre["files"]["r58-r1-path-regression.json"]==REGRESSION,"binding")
    r=json.loads(rb)
    need(r["status"]=="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox_runner"]==OLD_RUNNER and r["sandbox_boot"]==OLD_BOOT and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==45 and r["local_information_cases_checked"]==162 and r["policy_cases_checked"]==72 and r["cross_prior_cases_checked"]==648 and r["robust_budget_cases_checked"]==8 and r["conditional_convolution_root_checks"]==288 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["fresh"],r["sandbox"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"no_authority")
    need(r["fresh"]["model_revealed_bound_equal_cases"]==36 and r["fresh"]["zero_grid_maximin_gap_cases"]==4 and r["fresh"]["nonzero_posterior_covariances"]==207 and len(r["fresh"]["exact_variance_reductions"])==81,"numerical_coverage")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r58-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for bs,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,bs,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R58_ROBUST_INDEPENDENT_PASS" if ok else "R58_ROBUST_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
