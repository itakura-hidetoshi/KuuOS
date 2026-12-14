"""R55 R2 independent audit: exact interval maxima and eligibility truth table.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R55 runtime imported. Arithmetic is on rounded recorded information.
Synthetic qualification tokens are not grants. No Native dispatch or new learning.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile
from fractions import Fraction as Q
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r55-objective-resource-eligibility-49258381108-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49258381108;OLD_HEAD="a29c3a45ef3c930505410e3a2a3c35e2ef5b63c0"
OLD_RUNNER="GitHub Actions 1000449668";OLD_BOOT="4b19e529-c26b-4eec-9189-ef51123fa5a4"
ZIP="dbcb9a71f91e8ab0bfd6e9d29577ec1dab98f3533d9710e32b7e547c6d8b6649"
INPUT="e92ffcad5c9390886d653735b5648e8a3fbd623336be1216a27a0a7b5fcfcb73"
REPORT="2a86f17b56080a3e43791dbceab7bfc172f7b74ef586046f3762ce4019649b01"
PINPUT="2156abdb83497d7ea7f15b7b261967d38b67a9f3ba668ed17981ac50a817e466"
PREPORT="6079b27be9c2f3154a7c5b2da47160f6da657b6ae84a5b73ed4aaf81dd787127"
PRIOR="1379691e80cb68b5b7a04eff3e1fe73cfaeb06c0c8009638c0f03101368a705a"
PIR="5024024faa9f32f230b01775ea1a19c97cf182c5ce33b836cfe4ac57dd1640c4"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
GATES=("objective_scope","resource_grant","executor_qualification","current_evidence_scope")
STATES=("MISSING","DENIED","VERIFIED")
BANDS=("lower","central","upper")
EPS=Q(1,500000000000)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R55-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def oracle():
    p=HERE.with_name("r66_r17_r54_objective_conditioned_selection_independent.py")
    need(blob(p.read_bytes())=="4e6b7cc921c0631beb70128d9f0c209d04d8a34e","oracle_pin")
    s=importlib.util.spec_from_file_location("r55_independent_a54",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def affine(f,x):return f[0]+(f[1]-f[0])*x
def pairmax(a,b):return a if a>=b else b
def triplet(v):return dict(zip(BANDS,map(str,v),strict=True))
def choose(x,y):
    # Strict comparison of the complete regret bands.
    return 1 if x[2]<y[0] else 2 if y[2]<x[0] else "HOLD_REGRET_BANDS_OVERLAP"
def reconstruct(parent,prior,o):
    # Rebuild the scenario-aligned affine laws from R53, and independently
    # obtain the active envelope domains using R54's certified half-space oracle.
    need(len(prior["cases"])==len(parent["scenario_tradeoffs"])==36,"case_count")
    D=Q(parent["normalizers"]["dependence_rate"]);J=Q(parent["normalizers"]["joint_rate"])
    need(D>0 and J>0 and Q(parent["audit_sensitivity_nats"])==EPS,"normalizers")
    f={(n,b):[] for n in (1,2) for b in BANDS};cost={1:[],2:[]};base=[]
    for t,r in zip(prior["cases"],parent["scenario_tradeoffs"],strict=True):
        need(all(t[k]==r[k] for k in ("view","dirichlet_family_prior","shared_dependence_prior")) and len(t["future_options"])==2,"scenario_alignment")
        for n,a in enumerate(t["future_options"],1):
            c=Q(a["expected_cpu_usec"])/1000000;j=Q(str(a["predictive"]["information_nats"]["joint"]));d=Q(str(a["predictive"]["information_nats"]["dependence"]))
            need(a["clusters"]==n and a["worker_trials"]==4*n and a["new_observation"] is False and 0<c<=720*n and 0<d<=j,"option")
            need(c==Q(r["historical_mean_cpu_seconds"][n-1]) and j/c/J==Q(r["normalized_joint_rate"][n-1]) and d/c/D==Q(r["normalized_dependence_rate"][n-1]),"rates")
            need(abs(float(j/c)-a["joint_information_per_cpu_second"])<=2e-15 and abs(float(d/c)-a["dependence_information_per_cpu_second"])<=2e-15,"rate_tolerance")
            cost[n].append(c);base.append((c,j,d))
            for b,delta in (("lower",-EPS),("central",Q()),("upper",EPS)):
                f[n,b].append((max(Q(),j+delta)/c/J,max(Q(),d+delta)/c/D))
        need(cost[2][-1]==2*cost[1][-1],"cost_ratio")
    need(D==max(d/c for c,j,d in base) and J==max(j/c for c,j,d in base),"scale_rederived")
    env={k:o.feasible_minimizers(v) for k,v in f.items()}
    expected=[dict(clusters=n,band=b,segments=o.saved_env(env[n,b])) for n in (1,2) for b in ("central","lower","upper")]
    need(parent["envelopes"]==expected and sum(map(len,env.values()))==30,"parent_envelopes")
    pc=o.compute_cuts(env)
    need([str(x) for x in pc]==[t["weight"] for t in parent["weight_points"]] and len(pc)==21,"parent_partition")
    points=sorted(set(pc)|{Q(1,4),Q(1,2),Q(3,4)})
    knots=sorted({x for e in env.values() for l,h,_ in e for x in (l,h)})
    need(len(points)==24 and points[0]==0 and points[-1]==1,"endpoint_domain")
    return f,cost,points,knots
def evaluate(inp,r,parent,prior,o):
    need(inp==dict(schema="r55-objective-resource-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(parent),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_independent_result_sha256=PIR,parent_final_receipt_blobs=["6930e391aa312ad11e1cb8b5fe02bfba0e2cb0cf","a638975f11ea7ce375a308d2daa0c6bd9a035d76"],prior_archive_count=36),"input")
    need(parent["status"]=="R54_CONDITIONAL_OBJECTIVE_REGIONS" and parent["memory_head"]==prior["memory_head"]==JOIN and parent["checkpoint_digest"]==prior["checkpoint_digest"]==CHECKPOINT and parent["cycle"]==9 and parent["unique_runner_clusters"]==19 and parent["cycle9_executed"] is False and parent["objective_weight_authorized"] is False and parent["total_cpu_budget_authorized"] is False and parent["dependence_identified"] is False and parent["stochastic_independence_certified"] is False and parent["unrestricted_dependence_bounds_retained"] is True,"parent")
    fs,cost,points,knots=reconstruct(parent,prior,o);grid=sorted(set(points)|set(knots))
    need(len(grid)>=24,"grid")
    # Compute scores directly from all 36 common scenarios, without using
    # candidate envelope lookup or candidate interval-maximization routines.
    raw={(n,b,x):tuple(affine(f,x) for f in fs[n,b]) for n in (1,2) for b in BANDS for x in grid}
    mins={k:min(v) for k,v in raw.items()}
    rel={};paired={}
    for n in (1,2):
        for band,a,b in (("lower","lower","upper"),("central","central","central"),("upper","upper","lower")):
            for x in grid:
                v=raw[3-n,a,x];w=raw[n,b,x]
                rel[n,band,x]=min(v)-min(w)
                if x in points:
                    paired[n,band,x]=max(t-s for t,s in zip(v,w,strict=True))
    # Dynamic range maxima: as the right endpoint advances, add each newly
    # included grid knot once. Paired regret is a maximum of affine laws, so
    # its interval maximum is at an endpoint, with the larger weight on ties.
    results=[];counts=dict(dominance_1=0,dominance_2=0,dominance_hold=0,robust_regret_1=0,robust_regret_2=0,robust_regret_hold=0,scenario_regret_1=0,scenario_regret_2=0,scenario_regret_hold=0,regret_preference_disagreements=0)
    for i,lo in enumerate(points):
        best={k:(rel[k[0],k[1],lo],lo) for k in itertools.product((1,2),BANDS)};last=lo
        for hi in points[i:]:
            for x in grid:
                if last<x<=hi:
                    for n,b in best:best[n,b]=pairmax(best[n,b],(rel[n,b,x],x))
            last=hi;rg={};pg={};ws={}
            for n in (1,2):
                a=[];b=[];w=[]
                for band in BANDS:
                    v,x=best[n,band]
                    q,y=pairmax((paired[n,band,lo],lo),(paired[n,band,hi],hi))
                    a.append(max(Q(),v));b.append(max(Q(),q))
                    w.append(dict(band=band,envelope_worst_weight=str(x),scenario_worst_weight=str(y)))
                need(0<=a[0]<=a[1]<=a[2] and 0<=b[0]<=b[1]<=b[2] and a[1]<=b[1],"regret_bounds")
                rg[n]=a;pg[n]=b;ws[str(n)]=w
            dom=1 if best[1,"upper"][0]<0 else 2 if best[2,"upper"][0]<0 else "HOLD_NO_INTERVAL_DOMINANCE"
            rr=choose(rg[1],rg[2]);sr=choose(pg[1],pg[2])
            for k,v in (("dominance",dom),("robust_regret",rr),("scenario_regret",sr)):
                counts[k+("_"+str(v) if v in (1,2) else "_hold")]+=1
            counts["regret_preference_disagreements"]+=int(rr!=sr)
            results.append(dict(lo=str(lo),hi=str(hi),interval_dominance=dom,envelope_regret={str(n):triplet(rg[n]) for n in (1,2)},paired_scenario_regret={str(n):triplet(pg[n]) for n in (1,2)},envelope_minimax_preference=rr,paired_scenario_minimax_preference=sr,worst_weight_witnesses=ws))
    need(len(results)==300 and r["interval_results"]==results and counts==dict(dominance_1=78,dominance_2=45,dominance_hold=177,robust_regret_1=219,robust_regret_2=75,robust_regret_hold=6,scenario_regret_1=49,scenario_regret_2=251,scenario_regret_hold=0,regret_preference_disagreements=176),"exact_intervals")
    full=next(t for t in results if t["lo"]=="0" and t["hi"]=="1")
    need(full["interval_dominance"]=="HOLD_NO_INTERVAL_DOMINANCE" and full["envelope_minimax_preference"]==1 and full["paired_scenario_minimax_preference"]==2,"unresolved_objective")
    budgets=[]
    for B in map(Q,(0,360,700,719,720,1439,1440)):
        p=[n for n in (1,2) if all(c<=B for c in cost[n])]
        reserved=[n for n in (1,2) if n*4*180<=B]
        need(set(reserved)<=set(p),"reservation")
        budgets.append(dict(illustrative_total_worker_cpu_budget=str(B),historical_mean_proxy_candidates=p,worker_cpu_cap_reservation_candidates=reserved,proxy_only_candidates=[n for n in p if n not in reserved],actual_total_feasibility="NO_DATA",grant_present=False))
    need([t["worker_cpu_cap_reservation_candidates"] for t in budgets]==[[],[],[],[],[1],[1],[1,2]],"reservation_boundary")
    gate_rows=[]
    for ts in itertools.product(STATES,repeat=len(GATES)):
        # Independent count-based classification. No tokens are trusted
        # receipts and even the all-verified synthetic case cannot dispatch.
        v=ts.count("VERIFIED");d=ts.count("DENIED")
        label="CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH" if v==len(GATES) else "NOT_ELIGIBLE_DECLARED_DENIAL" if d else "HOLD_MISSING_QUALIFICATION"
        gate_rows.append(dict(synthetic_tokens=dict(zip(GATES,ts,strict=True)),conditional_status=label,synthetic_only=True,execution_permission=False))
    gc=dict(NOT_ELIGIBLE_DECLARED_DENIAL=3**4-2**4,HOLD_MISSING_QUALIFICATION=2**4-1,CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH=1)
    need(len(gate_rows)==81 and all(sum(t["conditional_status"]==k for t in gate_rows)==v for k,v in gc.items()) and r["synthetic_gate_cases"]==gate_rows,"truth_table")
    actual=dict(tokens=dict.fromkeys(GATES,"MISSING"),status="HOLD_MISSING_QUALIFICATION",execution_permission=False)
    need(r==dict(schema="r55-objective-resource-eligibility-v1",status="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(parent),prior_archive_count=36,unique_runner_clusters=19,objective_interval_scope="ALL_300_CLOSED_INTERVALS_WITH_ENDPOINTS_IN_FIXED_24_POINT_SET",regret_scope="ENVELOPE_RELATIVE_AND_PAIRED_SCENARIO_RELATIVE_RECORDED_PROXIES_DISTINCT",arithmetic_scope=parent["arithmetic_scope"],audit_sensitivity_nats=str(EPS),scenario_count=36,weight_endpoints=list(map(str,points)),interval_count=300,interval_counts=counts,interval_results=results,full_objective_uncertainty=full,illustrative_budget_scope="WORKER_CPU_ONLY_HISTORICAL_MEAN_VERSUS_180_SECOND_PER_WORKER_CAP_NO_GRANT",budget_cases=budgets,synthetic_gate_cases=gate_rows,synthetic_gate_counts=gc,actual_gate_status=actual,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NO_BOUND_OBJECTIVE_RESOURCE_EXECUTOR_OR_CURRENT_SCOPE_GRANT",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS),"report")
    return dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,scenario_count=36,option_rates_checked=72,affine_segments_checked=30,weight_endpoints_checked=24,intervals_checked=300,regret_band_values_checked=300*2*2*3,interval_counts=counts,regret_preference_disagreements=176,full_objective_uncertainty=full,budget_cases_checked=7,synthetic_gate_cases_checked=81,synthetic_gate_counts=gc,actual_gate_status=actual,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def reaudit_failure(z,out,o):
    # Preserve and reproduce the historical pre-evaluation implementation error.
    # No historical failed run is promoted to an independent certificate.
    d=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r55-objective-resource-eligibility-independent-49259758128-1"
    pre=o.archive_oracle().archive(z,851223,179,"40b78e7780bc194d1ddae2cff1d24e8762da59bfb237a3467b12dc1a98f6964a","5248f6e2871d3a961810411c769610450275bf8a")
    fp=d.with_name(d.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="ba01682e8a42d5ca84df58b8b359ca619a447b9c" and blob(ap.read_bytes())=="aab791e84cd8d4383bc31d2592b81c53176fa73f" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49259758128-zip-audit.json"),"failure_receipt_pins")
    need(fr["status"]=="R55_ELIGIBILITY_INDEPENDENT_FAILURE" and fr["run_id"]==pre["run_id"]=="49259758128" and fr["tested_head"]==pre["tested_head"]=="60c64e314aa35baf4551c63a1293195371b033d8" and fr["runner"]==pre["runner"]=="GitHub Actions 1000449670" and fr["artifact_id"]=="16737194652" and fr["artifact_digest"]=="40b78e7780bc194d1ddae2cff1d24e8762da59bfb237a3467b12dc1a98f6964a" and fr["evidence_commit"]=="72988608615bf8c689923f2b8180a6d66f6a5903" and fr["evidence_tree"]=="19b793564c4d0a776883bf61680629bb3e56d0c6" and fr["independent_runner_certified"] is False and fr["independent_result_sha256"] is None and fr["final_gate_tamper_checks_passed"] is False,"failure_scope")
    need(pre["status"]=="R55_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==dict(dict.fromkeys(STEPS,"success"),R55_INDEPENDENT="failure") and fr["steps"]==dict(PERSIST="failure",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==179 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"failure_gate")
    api=read(out/"49259758128-run.json");need(api["id"]==49259758128 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="failure","failure_run")
    path=HERE.with_name("r66_r17_r55_objective_resource_eligibility_independent.py")
    need(blob(path.read_bytes())=="2cc0c06741cba6b4becd91cab84775bf723a15e9","old_source")
    spec=importlib.util.spec_from_file_location("r55_independent_failed_r1",path)
    old=importlib.util.module_from_spec(spec);sys.modules[spec.name]=old;spec.loader.exec_module(old)
    with zipfile.ZipFile(z) as f:
        need("r55-independent-result.json" not in f.namelist() and f.read(path.name)==path.read_bytes(),"failed_source_and_missing_result")
        inp=f.read("r55-input.json");r=f.read("r55-normal.json");p=f.read("r54-normal.json");q=f.read("r53-normal.json")
        ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(inp)==INPUT and sha(r)==REPORT and r==f.read("r55-optimized.json") and sha(p)==PREPORT and sha(q)==PRIOR and ip["identity"]==dict(boot="e2d68502-5087-492f-a6a6-2fbfb6483b9f",runner=fr["runner"]) and ip["run_id"]==49259758128,"failure_inputs")
        try:old.evaluate(json.loads(inp),json.loads(r),json.loads(p),json.loads(q),o)
        except AttributeError as exc:need(str(exc)=="'str' object has no attribute 'hexdigest'","old_failure_exact")
        else:need(False,"old_failure_not_reproduced")
        expected=json.loads(inp)["parent_report_digest"]
        need(expected=="5c6addaada300191001d010c187a3b844594ffda8231de0e2a3d3db72a5a0a47" and dig(json.loads(p))==expected,"corrected_digest")
        for sample in ({},dict(a=1),dict(a="空"),json.loads(p)):
            need(dig(sample)==hashlib.sha256((json.dumps(sample,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest() and len(dig(sample))==64,"digest_contract")
    put(out/"r55-independent-r1-failure-reaudit.json",dict(status="R55_R1_DIGEST_CONTRACT_FAILURE_REPRODUCED",run_id=49259758128,old_source_blob="2cc0c06741cba6b4becd91cab84775bf723a15e9",archive_sha256="40b78e7780bc194d1ddae2cff1d24e8762da59bfb237a3467b12dc1a98f6964a",exact_members=179,exception_type="AttributeError",exception_message="'str' object has no attribute 'hexdigest'",corrected_parent_digest=expected,corrected_digest_contract_checks=4,certificate_promoted=False,new_observation_clusters=0,**FLAGS))
def compare(z,failed,out):
    o=oracle();reaudit_failure(failed,out,o);pre=o.archive_oracle().archive(z,839631,175,ZIP,"d2d367e2b447e570fe8a6ffd60a8ab543cf55626")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="aa92cfc68a222dc53b7fe09901c5dff7050f9140" and blob(ap.read_bytes())=="c4bb55ade9c7769d51e0c5b8436080baccd4bd33" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49258381108-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R55_ELIGIBILITY_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16737515709" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="85ced5ec1e2ad6236810aac4e34395127ceffd8e" and fr["evidence_tree"]=="b4a094ea37c74d856edb8bdc2db7150d35016ef1" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R55_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==175 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49258381108-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r55-input.json");r=f.read("r55-normal.json");p=f.read("r54-normal.json");q=f.read("r53-normal.json");ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(r)==REPORT and sha(p)==PREPORT and sha(q)==PRIOR and sha(f.read("r54-input.json"))==PINPUT and r==f.read("r55-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        old=evaluate(json.loads(b),json.loads(r),json.loads(p),json.loads(q),o)
    for name,bs in (("r55-input.json",b),("r55-normal.json",r),("r55-optimized.json",r),("r54-normal.json",p),("r53-normal.json",q)):
        need((out/name).read_bytes()==bs,"exact_replay:"+name)
    need(sha((out/"r54-input.json").read_bytes())==PINPUT,"prior_input")
    inp=json.loads(b);report=json.loads(r);parent=json.loads(p);prior=json.loads(q)
    fresh=evaluate(inp,report,parent,prior,o);need(old==fresh,"independent_agreement")
    for label in ("regret","interval","budget","gate","authority"):
        bad=json.loads(r)
        if label=="regret":bad["interval_results"][0]["envelope_regret"]["1"]["central"]="99"
        elif label=="interval":bad["interval_results"].pop()
        elif label=="budget":bad["budget_cases"][1]["worker_cpu_cap_reservation_candidates"]=[1]
        elif label=="gate":bad["synthetic_gate_cases"][-1]["execution_permission"]=True
        else:bad["execution_permission"]=True
        try:evaluate(inp,bad,parent,prior,o)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT and run!=49259758128 and runner!="GitHub Actions 1000449670" and boot!="e2d68502-5087-492f-a6a6-2fbfb6483b9f","separate_runner")
    put(out/"r55-independent-result.json",dict(status="R55_INDEPENDENT_OBJECTIVE_RESOURCE_ELIGIBILITY_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=38,option_rates_checked=144,intervals_checked=600,regret_band_values_checked=7200,budget_cases_checked=14,synthetic_gate_cases_checked=162,independent_tamper_refusals=True,r1_failure_reaudited=True,r1_failure_reaudit_sha256=sha((out/"r55-independent-r1-failure-reaudit.json").read_bytes()),objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r55-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R55_INDEPENDENT_OBJECTIVE_RESOURCE_ELIGIBILITY_PASS" and r.get("intervals_checked")==600 and r.get("regret_band_values_checked")==7200 and r.get("synthetic_gate_cases_checked")==162 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R55_INDEPENDENT_PREUPLOAD_PASS" if ok else "R55_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R55_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r55-independent-result.json"]==sha(rb) and pre["files"]["r55-input.json"]==INPUT and pre["files"]["r55-normal.json"]==pre["files"]["r55-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R55_INDEPENDENT_OBJECTIVE_RESOURCE_ELIGIBILITY_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==38 and r["option_rates_checked"]==144 and r["intervals_checked"]==600 and r["regret_band_values_checked"]==7200 and r["budget_cases_checked"]==14 and r["synthetic_gate_cases_checked"]==162 and r["independent_tamper_refusals"] is True and r["r1_failure_reaudited"] is True and r["r1_failure_reaudit_sha256"]==pre["files"]["r55-independent-r1-failure-reaudit.json"],"coverage")
    for t in (r,r["sandbox"],r["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and t["objective_weight_authorized"] is False and t["total_cpu_budget_authorized"] is False and t["dependence_identified"] is False and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==t["new_observation_clusters"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    f=r["fresh"];need(f["regret_preference_disagreements"]==176 and f["actual_gate_status"]["execution_permission"] is False and f["actual_gate_status"]["status"]=="HOLD_MISSING_QUALIFICATION","conditional_scope")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r55-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R55_ELIGIBILITY_INDEPENDENT_PASS" if ok else "R55_ELIGIBILITY_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
