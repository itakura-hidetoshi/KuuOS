"""R57 independent likelihood-mass audit of finite acquisition policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Uses integer likelihood weights and unnormalized mass recursion, not R57 runtime.
All kernels, costs and transitions are synthetic. No real retry, grant or dispatch.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile
from functools import lru_cache
from fractions import Fraction as Q
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r57-evidence-acquisition-policy-49265572552-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49265572552;OLD_HEAD="d83ac6914f18533dfe715b90fb1bcbba19b67613"
OLD_RUNNER="GitHub Actions 1000449689";OLD_BOOT="624954d3-fbe7-4222-a5a4-7a567eb64dcd"
ZIP="65a50232f51e602fc1cf6e63e874239afca991351cb6ea75e76df5f152cc05a2"
INPUT="85e74dcef03219ddf91f2cb1acdd0ad0589e3ccc96a929faeaf6248ce27db84f"
REPORT="0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab"
PINPUT="9e0436aa13a40618d30960f5443a2e8dd6b6e18fdcee183907121be76143313c"
PREPORT="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
PIR="cec1f67b87461ee28482e21a7027fd0e7ebd29e91b5476e1e55e0c46aea7560b"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
OUT=("SYNTHETIC_COMPLETED","NO_DATA","DECLINED")
# Integer numerators with common denominator eight.
MODELS=(("BASE_SYNTHETIC",((2,4,2),(6,1,1)),((4,4,0),(7,1,0))),("CONSERVATIVE_SYNTHETIC",((1,4,3),(4,2,2)),((3,5,0),(6,2,0))))
PRIORS=(Q(1,4),Q(1,2),Q(3,4));BUDGETS=(0,4,13,14,16,18)
ALL=511
def need(ok,label):
    if not ok:raise ValueError("R57-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def archive_oracle():
    p=HERE.with_name("r66_r17_r51_epistemic_native_execution_independent.py")
    need(blob(p.read_bytes())=="00aac897a20ce41fe7212d5f133bb2d3eca8aa44","oracle_pin")
    s=importlib.util.spec_from_file_location("r57_independent_a51",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m.oracles()[0]
def graph(parent):
    g=parent["obligation_graph"];tasks=g["tasks"]
    need(tuple(t["id"] for t in tasks)==NAMES and tuple(tuple(NAMES.index(x) for x in t["requires"]) for t in tasks)==PRE,"task_graph")
    req=[sum(1<<j for j in p) for p in PRE]
    states={}
    for mask in range(512):
        if all(not mask>>i&1 or mask&req[i]==req[i] for i in range(9)):
            states[mask]=tuple(i for i in range(9) if not mask>>i&1 and mask&req[i]==req[i])
    observed={}
    for t in g["closed_states"]:
        m=sum(1<<NAMES.index(x) for x in t["synthetic_completed"])
        need(m not in observed and t["synthetic_only"] is True and t["execution_permission"] is False and t["request_review_completed"]==bool(m&256),"parent_state")
        observed[m]=tuple(NAMES.index(x) for x in t["next_evidence_obligations"])
    need(observed==states and len(states)==47 and sum(map(len,states.values()))==104 and all(m|1<<i in states for m,f in states.items() for i in f),"graph_match")
    need(g["actual_completed"]==[] and g["actual_frontier"]==list(map(NAMES.__getitem__,states[0]))==["objective_spec","executor_binding","current_evidence_binding"] and g["actual_request_ready"] is False and g["actual_dispatch_allowed"] is False,"actual_scope")
    return states
def weights(model,i):return model[1] if EXT[i] else model[2]
def local_metrics(model,i,q):
    a,b=weights(model,i)
    need(sum(a)==sum(b)==8 and min(a+b)>=0 and 0<=q<=1,"kernel")
    joint=[(Q(a[k],8)*(1-q),Q(b[k],8)*q) for k in range(3)]
    marg=[x+y for x,y in joint];post=[y/p if p else None for (x,y),p in zip(joint,marg,strict=True)]
    need(sum(marg)==1 and sum(y for x,y in joint)==q and sum(p*t for p,t in zip(marg,post,strict=True) if p)==q,"posterior")
    var=sum(p*t*t for p,t in zip(marg,post,strict=True) if p)-q*q
    need(0<=var<=q*(1-q),"variance")
    mi=math.fsum(float(x)*math.log(float(x/(p*w))) for (a0,a1),p in zip(joint,marg,strict=True) for x,w in ((a0,1-q),(a1,q)) if x)
    def H(v):return -math.fsum(float(x)*math.log(float(x)) for x in (v,1-v) if x)
    need(mi>=-2e-12 and abs(mi-(H(q)-math.fsum(float(p)*H(t) for p,t in zip(marg,post,strict=True) if p)))<=2e-12,"information_identity")
    return marg,post,var,round(max(0.,mi),15)
def mass_solver(model,frontier):
    remaining={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    def scale_solve(mask,b,l,h):
        g=math.gcd(l,h);need(g>0,"positive_mass")
        p,c,first=value(mask,b,l//g,h//g)
        return p*g,c*g,first
    def action(mask,b,l,h,i):
        need(i in frontier[mask] and b>=COST[i],"action_domain")
        a,z=weights(model,i);total=l+h
        success=Q();spend=Q(total*COST[i])
        for k in range(3):
            u,v=l*a[k],h*z[k]
            if u+v==0 or k==2:continue
            target=mask|1<<i if k==0 else mask
            p,c,_=scale_solve(target,b-COST[i],u,v)
            success+=p/8;spend+=c/8
        need(0<=success<=total and 0<=spend<=b*total,"unnormalized_mass_bounds")
        return success,spend
    @lru_cache(maxsize=None)
    def value(mask,b,l,h):
        total=l+h
        need(mask in frontier and b>=0 and l>=0 and h>=0 and math.gcd(l,h)==1,"primitive_mass")
        if mask==ALL:return Q(total),Q(),()
        if b<remaining[mask]:return Q(),Q(),()
        values=[(Q(),Q(),None)]
        for i in frontier[mask]:
            if COST[i]<=b:
                p,c=action(mask,b,l,h,i);values.append((p,c,i))
        # Lexicographic optimization in unnormalized mass units.
        p,c,_=max(values,key=lambda t:(t[0],-t[1]))
        if p==0:return Q(),Q(),()
        return p,c,tuple(i for v,w,i in values if i is not None and (v,w)==(p,c))
    def root(b,q):
        l=q.denominator-q.numerator;h=q.numerator
        p,c,first=scale_solve(0,b,l,h)
        return p/(l+h),c/(l+h),first
    def root_actions(b,q):
        l=q.denominator-q.numerator;h=q.numerator;opts=[]
        for i in frontier[0]:
            if COST[i]>b:continue
            p,c=action(0,b,l,h,i);_,_,v,mi=local_metrics(model,i,q)
            opts.append(dict(task=NAMES[i],cost=COST[i],review_probability=str(p/(l+h)),expected_spend=str(c/(l+h)),information_nats=mi,posterior_variance_reduction=str(v),variance_reduction_per_cost=str(v/COST[i])))
        return opts
    return root,root_actions,value
def check_equal(a,b,label="report"):
    # Only numerical Shannon information uses a declared float tolerance.
    if isinstance(b,dict):
        need(isinstance(a,dict) and set(a)==set(b),label+":fields")
        for k,v in b.items():
            if k=="information_nats":
                x=a[k];need(type(x) in (int,float) and math.isfinite(x) and abs(x-v)<=2e-12,label+":information")
            else:check_equal(a[k],v,label+"."+k)
    elif isinstance(b,list):
        need(isinstance(a,list) and len(a)==len(b),label+":length")
        for x,y in zip(a,b,strict=True):check_equal(x,y,label+"[]")
    else:need(type(a)==type(b) and a==b,label)
def derive(inp,parent):
    need(inp==dict(schema="r57-acquisition-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(parent),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_independent_result_sha256=PIR,parent_final_receipt_blobs=["3c23b1ae73510992cdd7126316ea8fd5bdbf76b6","f3761c4d495aaa96b16a18f22fe7042f17f642c5"],prior_archive_count=41),"input")
    need(parent["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and parent["memory_head"]==JOIN and parent["checkpoint_digest"]==CHECKPOINT and parent["cycle"]==9 and parent["unique_runner_clusters"]==19 and parent["cycle9_executed"] is False and parent["objective_weight_authorized"] is False and parent["total_cpu_budget_authorized"] is False and parent["dependence_identified"] is False and parent["stochastic_independence_certified"] is False and parent["unrestricted_dependence_bounds_retained"] is True and parent["new_native_workers"]==parent["new_observation_clusters"]==0,"parent")
    states=graph(parent);need(sum(COST)==14,"minimum_cost")
    local=[];plans=[];mismatch=0;zero=0;bounds=0;positive=0;perfect_equal=0;floor_checks=0;cache_sizes=[]
    for model in MODELS:
        root,alternatives,cache=mass_solver(model,states)
        for mask in sorted(states):
            for i in states[mask]:
                for q in PRIORS:
                    p,t,v,mi=local_metrics(model,i,q);zero+=int(mi==0)
                    local.append(dict(model=model[0],completed=[NAMES[j] for j in range(9) if mask>>j&1],task=NAMES[i],prior_ready=str(q),cost=COST[i],outcomes=[dict(outcome=o,probability=str(a),posterior_ready=str(b) if b is not None else None) for o,a,b in zip(OUT,p,t,strict=True)],information_nats=mi,posterior_variance_reduction=str(v),variance_reduction_per_cost=str(v/COST[i]),synthetic_only=True,execution_permission=False))
        for q in PRIORS:
            previous=Q()
            for b in BUDGETS:
                p,c,first=root(b,q);opts=alternatives(b,q)
                informed=(1-q)*root(b,Q())[0]+q*root(b,Q(1))[0]
                need(previous<=p<=informed<=1 and 0<=c<=b,"budget_information_bound")
                previous=p;bounds+=1;perfect_equal+=int(p==informed)
                if b<14:need(p==c==0 and not first,"unreachable_budget")
                else:
                    positive+=1;need(p>0 and first and p==max(Q(a["review_probability"]) for a in opts),"root_optimality")
                if b==14:
                    # Exactly one successful outcome per task is necessary.
                    # The conditional probability of all nine successes is
                    # independent of their permitted topological order.
                    def complete(z):
                        return math.prod(Q(weights(model,i)[z][0],8) for i in range(9))
                    need(p==(1-q)*complete(0)+q*complete(1),"no_retry_floor_product")
                    floor_checks+=1
                v=max((Q(a["variance_reduction_per_cost"]) for a in opts),default=Q())
                greedy=[a["task"] for a in opts if v>0 and Q(a["variance_reduction_per_cost"])==v]
                names=list(map(NAMES.__getitem__,first));disagree=bool(greedy and names and set(greedy).isdisjoint(names));mismatch+=int(disagree)
                plans.append(dict(model=model[0],prior_ready=str(q),budget=b,review_probability=str(p),expected_spend=str(c),perfect_information_upper_bound=str(informed),optimal_first_tasks=names,one_step_variance_greedy_tasks=greedy,disjoint_preferences=disagree,alternatives=opts,synthetic_only=True,execution_permission=False))
        cache_sizes.append(cache.cache_info().currsize);cache.cache_clear()
    need((len(local),len(plans),bounds,positive,mismatch,zero,floor_checks,perfect_equal)==(624,36,36,18,12,0,6,36),"coverage")
    report=dict(schema="r57-evidence-acquisition-policy-v1",status="R57_CONDITIONAL_EVIDENCE_ACQUISITION",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(parent),prior_archive_count=41,unique_runner_clusters=19,synthetic_model_scope="TWO_ILLUSTRATIVE_FIXED_LATENT_READINESS_MODELS_NOT_EMPIRICAL",cost_scope="ILLUSTRATIVE_ABSTRACT_COST_UNITS_NOT_CPU_OR_RESOURCE_GRANT",models=[dict(id=m[0],external_low=[str(Q(t,8)) for t in m[1][0]],external_high=[str(Q(t,8)) for t in m[1][1]],evidence_low=[str(Q(t,8)) for t in m[2][0]],evidence_high=[str(Q(t,8)) for t in m[2][1]]) for m in MODELS],outcome_order=list(OUT),task_costs=dict(zip(NAMES,COST,strict=True)),task_external=dict(zip(NAMES,EXT,strict=True)),one_step_information_scope="SHANNON_NUMERICAL_AND_EXACT_POSTERIOR_VARIANCE_REDUCTION_DISTINCT",policy_scope="FINITE_BUDGET_BAYES_ADAPTIVE_REVIEW_COMPLETION_PROBABILITY_THEN_MIN_EXPECTED_COST",retry_scope="SYNTHETIC_NO_DATA_RETRY_ONLY_DECLINED_TERMINATES_NO_REAL_AUTHORIZATION",closed_states=47,graph_transitions=104,local_information_cases=624,local_information=local,local_zero_information_cases=zero,policy_cases=36,policy_results=plans,budget_and_information_bounds_checked=bounds,disjoint_local_global_preferences=mismatch,actual_frontier=parent["obligation_graph"]["actual_frontier"],actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NO_ACTUAL_ACQUISITION_MODEL_OR_AUTHORITY",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
    summary=dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,closed_states_checked=47,graph_transitions_checked=104,local_information_cases_checked=624,policy_cases_checked=36,budget_information_bounds_checked=36,positive_review_cases=18,disjoint_local_global_preferences=12,no_retry_floor_product_checks=6,perfect_information_equal_cases=36,unnormalized_mass_cache_sizes=cache_sizes,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
    return report,summary
def compare(z,out):
    a=archive_oracle();pre=a.archive(z,984923,206,ZIP,"e42e1569499db081c6d5e84725eff357d3eb6cfc")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="a2cb807f36ce8859c154105fc2f663645323a874" and blob(ap.read_bytes())=="ba6b7128aae2d37d056db2beee456ab4f3d937c4" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49265572552-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R57_ACQUISITION_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16738674347" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="92719b7cbf6960c320b06c581da2a19e7af31371" and fr["evidence_tree"]=="1eaa300eb4ac0340a47c8a225e8606d8458b021a" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R57_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==206 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49265572552-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r57-input.json");r=f.read("r57-normal.json");p=f.read("r56-normal.json");ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(r)==REPORT and sha(p)==PREPORT and sha(f.read("r56-input.json"))==PINPUT and r==f.read("r57-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        expected,old=derive(json.loads(b),json.loads(p));check_equal(json.loads(r),expected)
    for name,bs in (("r57-input.json",b),("r57-normal.json",r),("r57-optimized.json",r),("r56-normal.json",p)):
        need((out/name).read_bytes()==bs,"exact_replay:"+name)
    need(sha((out/"r56-input.json").read_bytes())==PINPUT,"prior_input")
    expected2,fresh=derive(read(out/"r57-input.json"),read(out/"r56-normal.json"))
    check_equal(read(out/"r57-normal.json"),expected2);need(expected==expected2 and old==fresh,"independent_agreement")
    for label in ("posterior","policy","retry","scope","authority"):
        bad=json.loads(r)
        if label=="posterior":bad["local_information"][0]["outcomes"][0]["posterior_ready"]="0"
        elif label=="policy":bad["policy_results"][3]["review_probability"]="1"
        elif label=="retry":bad["retry_scope"]="REAL_RETRY_AUTHORIZED"
        elif label=="scope":bad["actual_probability_model"]="CALIBRATED"
        else:bad["execution_permission"]=True
        try:check_equal(bad,expected)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r57-independent-result.json",dict(status="R57_INDEPENDENT_EVIDENCE_ACQUISITION_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=42,local_information_cases_checked=1248,policy_cases_checked=72,budget_information_bounds_checked=72,no_retry_floor_product_checks=12,perfect_information_equal_cases=72,independent_tamper_refusals=True,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r57-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R57_INDEPENDENT_EVIDENCE_ACQUISITION_PASS" and r.get("local_information_cases_checked")==1248 and r.get("policy_cases_checked")==72 and r.get("no_retry_floor_product_checks")==12 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R57_INDEPENDENT_PREUPLOAD_PASS" if ok else "R57_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R57_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r57-independent-result.json"]==sha(rb) and pre["files"]["r57-input.json"]==INPUT and pre["files"]["r57-normal.json"]==pre["files"]["r57-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R57_INDEPENDENT_EVIDENCE_ACQUISITION_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==42 and r["local_information_cases_checked"]==1248 and r["policy_cases_checked"]==72 and r["budget_information_bounds_checked"]==72 and r["no_retry_floor_product_checks"]==12 and r["perfect_information_equal_cases"]==72 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["sandbox"],r["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and t["objective_weight_authorized"] is False and t["total_cpu_budget_authorized"] is False and t["dependence_identified"] is False and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==t["new_observation_clusters"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    f=r["fresh"];need(f["positive_review_cases"]==18 and f["disjoint_local_global_preferences"]==12 and f["actual_probability_model"]==f["actual_acquisition_cost"]=="NO_DATA" and f["actual_review_ready"] is f["actual_dispatch_allowed"] is False,"conditional_scope")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r57-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R57_ACQUISITION_INDEPENDENT_PASS" if ok else "R57_ACQUISITION_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
