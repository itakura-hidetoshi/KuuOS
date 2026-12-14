"""Independent R54 audit: interval feasibility of affine minimizers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Exact rational calculations on recorded rounded information, not log enclosures.
No R54 runtime imported; no objective, resource or dispatch authority inferred.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r54-objective-conditioned-selection-49252439784-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49252439784;OLD_HEAD="813c735b23c59ad2b6a0c717f68cbed25727adee"
OLD_RUNNER="GitHub Actions 1000449664";OLD_BOOT="51a42d5a-4370-4b3b-987d-6bc4a4373434"
ZIP="6d0bcd01838b06db3db3642b8600f98077cf6bfc363acee3be072fc433ca6760"
INPUT="2156abdb83497d7ea7f15b7b261967d38b67a9f3ba668ed17981ac50a817e466"
REPORT="6079b27be9c2f3154a7c5b2da47160f6da657b6ae84a5b73ed4aaf81dd787127"
PINPUT="77643168d7dae67141be9a7489d8b1cf7c7b4b1cde6c013ba09db78afac20f20"
PREPORT="1379691e80cb68b5b7a04eff3e1fe73cfaeb06c0c8009638c0f03101368a705a"
PIR="9366e4788a97832a248273709d68a1e8b5d592fd0555d639459451d835de247a"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PRIORS=("1/4","1/2","3/4")
EPS=Q(1,500000000000)
BANDS=("central","lower","upper")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R54-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def archive_oracle():
    a=load("research/minimal_core/integration/r66_r17_r51_epistemic_native_execution_independent.py","00aac897a20ce41fe7212d5f133bb2d3eca8aa44","r54_independent_a51")
    return a.oracles()[0]
def close(x,y,tol,label):
    need(type(x) in (float,int) and math.isfinite(x) and abs(x-float(y))<=tol,label)
def affine(f,x):return (1-x)*f[0]+x*f[1]
def slope(f):return f[1]-f[0]
def intersection(f,g):
    s=slope(f)-slope(g)
    return (g[0]-f[0])/s if s else None
def feasible_minimizers(fs):
    # Different algorithm: intersect all affine half-space constraints for
    # each candidate minimizer, instead of enumerating all crossings.
    unique=sorted(set(fs));out=[]
    for f in unique:
        lo,hi=Q(),Q(1);possible=True
        for g in unique:
            a=f[0]-g[0];b=slope(f)-slope(g)
            if b>0:hi=min(hi,-a/b)
            elif b<0:lo=max(lo,-a/b)
            elif a>0:possible=False;break
            if lo>hi:possible=False;break
        if possible and lo<hi:
            need(0<=lo<hi<=1,"minimizer_interval")
            out.append((lo,hi,f))
    out.sort()
    need(out and out[0][0]==0 and out[-1][1]==1 and all(a[1]==b[0] for a,b in zip(out,out[1:])),"cover")
    for lo,hi,f in out:
        for x in (lo,hi):
            need(affine(f,x)==min(affine(g,x) for g in unique),"envelope_endpoint")
    return out
def saved_env(e):
    return [dict(lo=str(lo),hi=str(hi),intercept=str(f[0]),slope=str(slope(f))) for lo,hi,f in e]
def compute_cuts(env):
    cuts={Q(),Q(1)}
    for e in env.values():
        for lo,hi,_ in e:cuts.update((lo,hi))
    # Intersect active segments directly for each comparison pair.
    for a,b in (((1,"lower"),(2,"upper")),((2,"lower"),(1,"upper")),((1,"central"),(2,"central"))):
        for l,h,f in env[a]:
            for l2,h2,g in env[b]:
                lo,hi=max(l,l2),min(h,h2)
                x=intersection(f,g)
                if x is not None and lo<x<hi:cuts.add(x)
    return sorted(cuts)
def decision(lines,x):
    s={k:min(affine(f,x) for f in fs) for k,fs in lines.items()}
    need(all(s[n,"lower"]<=s[n,"central"]<=s[n,"upper"] for n in (1,2)),"band")
    a,b=s[1,"central"],s[2,"central"]
    return dict(conditional_preference=1 if s[1,"lower"]>s[2,"upper"] else 2 if s[2,"lower"]>s[1,"upper"] else "HOLD_AUDIT_BAND_OVERLAP",nominal_preference=1 if a>b else 2 if b>a else "TIE")
def evaluate(inp,r,p):
    need(inp==dict(schema="r54-objective-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_independent_result_sha256=PIR,parent_final_receipt_blobs=["8a7da58c03328fed2420ea15d2c8d62f2e625819","c810ad087286ccb4c1c126ec20abcc4456e01670"],prior_archive_count=34),"input")
    need(p["memory_head"]==JOIN and p["checkpoint_digest"]==CHECKPOINT and p["cycle"]==9 and p["unique_runner_clusters"]==19 and p["cycle9_executed"] is False and p["dependence_identified"] is False and p["stochastic_independence_certified"] is False and p["unrestricted_dependence_bounds"]=="ALL_MODEL_COORDINATES_0_TO_1_RETAINED","parent")
    data={1:[],2:[]};keys=list(itertools.product(VIEWS,PRIORS,PRIORS));need(len(p["cases"])==len(keys)==36,"cases")
    for t,key in zip(p["cases"],keys,strict=True):
        need((t["view"],t["dirichlet_family_prior"],t["shared_dependence_prior"])==key and len(t["future_options"])==2,"domain")
        for n,opt in enumerate(t["future_options"],1):
            c=Q(opt["expected_cpu_usec"])/1000000;z=opt["predictive"]["information_nats"]
            d,j=Q(str(z["dependence"])),Q(str(z["joint"]))
            need(opt["clusters"]==n and opt["worker_trials"]==4*n and opt["new_observation"] is False and 0<d<=j and 0<c<=720*n,"option")
            close(opt["dependence_information_per_cpu_second"],d/c,2e-15,"D_rate")
            close(opt["joint_information_per_cpu_second"],j/c,2e-15,"J_rate")
            data[n].append((c,d,j))
        need(data[2][-1][0]==2*data[1][-1][0],"cost_ratio")
    D=max(d/c for n in data for c,d,j in data[n]);J=max(j/c for n in data for c,d,j in data[n])
    need(r["normalizers"]==dict(dependence_rate=str(D),joint_rate=str(J)),"normalizers")
    lines={};front=[]
    for n in (1,2):
        a=data[n]
        for band,sgn in (("central",0),("lower",-1),("upper",1)):
            lines[n,band]=[(max(Q(),j+sgn*EPS)/c/J,max(Q(),d+sgn*EPS)/c/D) for c,d,j in a]
        md=min(d/c for c,d,j in a);mj=min(j/c for c,d,j in a)
        close(p["options"][n-1]["worst_dependence_information_per_cpu_second"],md,2e-15,"prior_D")
        close(p["options"][n-1]["worst_joint_information_per_cpu_second"],mj,2e-15,"prior_J")
        front.append(dict(clusters=n,worker_trials=4*n,worst_dependence_rate=str(md),worst_joint_rate=str(mj),min_historical_mean_cpu_seconds=str(min(c for c,d,j in a)),max_historical_mean_cpu_seconds=str(max(c for c,d,j in a))))
    need(Q(front[0]["worst_dependence_rate"])<Q(front[1]["worst_dependence_rate"]) and Q(front[0]["worst_joint_rate"])>Q(front[1]["worst_joint_rate"]),"pareto")
    env={k:feasible_minimizers(fs) for k,fs in lines.items()}
    expected=[dict(clusters=n,band=b,segments=saved_env(env[n,b])) for n in (1,2) for b in BANDS]
    need(r["envelopes"]==expected and sum(len(e) for e in env.values())==30,"envelopes")
    cuts=compute_cuts(env)
    points=[dict(weight=str(x),**decision(lines,x)) for x in cuts];intervals=[]
    for lo,hi in zip(cuts,cuts[1:]):
        d=decision(lines,(lo+hi)/2)
        # Exact sign at two interior locations, with every affine crossing
        # already excluded by the complete partition.
        need(d==decision(lines,(3*lo+hi)/4)==decision(lines,(lo+3*hi)/4),"interval")
        intervals.append(dict(lo=str(lo),hi=str(hi),**d))
    need(len(points)==21 and len(intervals)==20 and r["weight_points"]==points and r["open_weight_intervals"]==intervals,"partition")
    hold=[Q(t["weight"]) for t in points if t["conditional_preference"]=="HOLD_AUDIT_BAND_OVERLAP"]
    ties=[Q(t["weight"]) for t in points if t["nominal_preference"]=="TIE"]
    need(len(hold)==3 and len(ties)==1 and hold[0]<ties[0]<hold[-1],"hold_boundaries")
    for t in points:
        x=Q(t["weight"]);need(t["conditional_preference"]==(1 if x<hold[0] else 2 if x>hold[-1] else "HOLD_AUDIT_BAND_OVERLAP"),"point_regions")
    for t in intervals:
        x=(Q(t["lo"])+Q(t["hi"]))/2;need(t["conditional_preference"]==(1 if x<hold[0] else 2 if x>hold[-1] else "HOLD_AUDIT_BAND_OVERLAP"),"open_regions")
    scenarios=[]
    for i,key in enumerate(keys):
        f,g=lines[1,"central"][i],lines[2,"central"][i];x=intersection(f,g)
        scenarios.append(dict(view=key[0],dirichlet_family_prior=key[1],shared_dependence_prior=key[2],historical_mean_cpu_seconds=[str(data[n][i][0]) for n in (1,2)],normalized_joint_rate=[str(f[0]),str(g[0])],normalized_dependence_rate=[str(f[1]),str(g[1])],nominal_crossing=str(x) if x is not None and 0<=x<=1 else None))
    need(r["scenario_tradeoffs"]==scenarios,"scenario_tradeoffs")
    gaps=[]
    for n in (1,2):
        fs=lines[n,"central"];axis=(min(f[0] for f in fs),min(f[1] for f in fs))
        samples={x for l,h,_ in env[n,"central"] for x in (l,h,(l+h)/2)}
        delta=[(min(affine(f,x) for f in fs)-affine(axis,x),x) for x in samples]
        need(all(a>=0 for a,_ in delta),"separate_minima_lower_bound")
        gap,x=max(delta);gaps.append(dict(clusters=n,weight=str(x),strict_gap=str(gap),strict_witness=gap>0))
    budgets=[]
    for B in map(Q,(0,360,720,1440)):
        f=[n for n in (1,2) if all(c<=B for c,d,j in data[n])]
        budgets.append(dict(example_total_cpu_seconds=str(B),proxy_feasible_clusters=f,conditional_choice=("HOLD_NO_PROXY_FEASIBLE_EXPERIMENT" if not f else f[0] if len(f)==1 else "USE_OBJECTIVE_WEIGHT_REGION"),actual_execution_feasibility="NO_DATA"))
    need(r==dict(schema="r54-objective-conditioned-selection-v1",status="R54_CONDITIONAL_OBJECTIVE_REGIONS",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),prior_archive_count=34,unique_runner_clusters=19,scenario_count=36,alternative_clusters=[1,2],objective_weight_scope="ALPHA_ON_NORMALIZED_DEPENDENCE_RATE_ONE_MINUS_ALPHA_ON_NORMALIZED_JOINT_RATE_NOT_AUTHORIZED",normalization_scope="MAX_RECORDED_RATE_ACROSS_72_SCENARIO_OPTIONS_FIXED_NOT_VALUE_AUTHORITY",normalizers=dict(dependence_rate=str(D),joint_rate=str(J)),audit_sensitivity_nats=str(EPS),arithmetic_scope="EXACT_RATIONAL_ON_ROUNDED_INFORMATION_NOT_RIGOROUS_LOG_ENCLOSURE",robust_score="MIN_OVER_36_COMMON_SCENARIO_WEIGHTED_RATES",pareto_front=front,pareto_nondominated_clusters=[1,2],envelopes=expected,weight_points=points,open_weight_intervals=intervals,scenario_tradeoffs=scenarios,illustrative_budget_sensitivity=budgets,performance_objective="NO_DATA_CERTIFIED_IMPROVEMENT_HOLD",objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_OBJECTIVE_AUTHORITY_AND_DEPENDENCE_UNRESOLVED",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS),"report")
    return dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,scenario_count=36,option_rates_checked=72,envelopes_checked=6,affine_segments_checked=30,weight_points_checked=21,open_intervals_checked=20,budget_cases_checked=4,nominal_switch=str(ties[0]),hold_lower=str(hold[0]),hold_upper=str(hold[-1]),separate_minima_gap_witnesses=gaps,pareto_nondominated_clusters=[1,2],exact_rational_on_recorded_information=True,rigorous_log_enclosure=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def compare(z,out):
    a=archive_oracle();pre=a.archive(z,699461,162,ZIP,"c2f8528a29baefdf40bbbc955024f05faa33144b")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="6930e391aa312ad11e1cb8b5fe02bfba0e2cb0cf" and blob(ap.read_bytes())=="c7212486c38e114f87b73ad8ed73ddc3de018909" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49252439784-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R54_OBJECTIVE_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16734556179" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="f908f9889b827eff472083623151da38bd0eb485" and fr["evidence_tree"]=="0b0e4098de62e9d23587e67bd77fd4c50693679e" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R54_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==162 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49252439784-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r54-input.json");r=f.read("r54-normal.json");p=f.read("r53-normal.json");ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(r)==REPORT and sha(p)==PREPORT and sha(f.read("r53-input.json"))==PINPUT and r==f.read("r54-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        old=evaluate(json.loads(b),json.loads(r),json.loads(p))
    for name,bs in (("r54-input.json",b),("r54-normal.json",r),("r54-optimized.json",r),("r53-normal.json",p)):
        need((out/name).read_bytes()==bs,"exact_replay:"+name)
    need(sha((out/"r53-input.json").read_bytes())==PINPUT,"prior_input")
    inp=json.loads(b);report=json.loads(r);parent=json.loads(p)
    fresh=evaluate(inp,report,parent);need(old==fresh,"independent_agreement")
    for label in ("envelope","boundary","authority","budget"):
        bad=json.loads(r)
        if label=="envelope":bad["envelopes"][0]["segments"][0]["slope"]="0"
        elif label=="boundary":bad["weight_points"].pop(1)
        elif label=="authority":bad["objective_weight_authorized"]=True
        else:bad["illustrative_budget_sensitivity"][1]["proxy_feasible_clusters"]=[1,2]
        try:evaluate(inp,bad,parent)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r54-independent-result.json",dict(status="R54_INDEPENDENT_OBJECTIVE_REGIONS_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=35,scenario_count=72,option_rates_checked=144,envelopes_checked=12,affine_segments_checked=60,weight_points_checked=42,open_intervals_checked=40,budget_cases_checked=8,independent_tamper_refusals=True,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r54-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R54_INDEPENDENT_OBJECTIVE_REGIONS_PASS" and r.get("open_intervals_checked")==40 and r.get("weight_points_checked")==42 and r.get("objective_weight_authorized") is False and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R54_INDEPENDENT_PREUPLOAD_PASS" if ok else "R54_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R54_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r54-independent-result.json"]==sha(rb) and pre["files"]["r54-input.json"]==INPUT and pre["files"]["r54-normal.json"]==pre["files"]["r54-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R54_INDEPENDENT_OBJECTIVE_REGIONS_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==35 and r["scenario_count"]==72 and r["option_rates_checked"]==144 and r["envelopes_checked"]==12 and r["affine_segments_checked"]==60 and r["weight_points_checked"]==42 and r["open_intervals_checked"]==40 and r["budget_cases_checked"]==8 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["sandbox"],r["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and t["objective_weight_authorized"] is False and t["total_cpu_budget_authorized"] is False and t["dependence_identified"] is False and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==t["new_observation_clusters"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    need(Q(r["fresh"]["hold_lower"])<Q(r["fresh"]["nominal_switch"])<Q(r["fresh"]["hold_upper"]) and r["fresh"]["rigorous_log_enclosure"] is False,"conditional_scope")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r54-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R54_OBJECTIVE_INDEPENDENT_PASS" if ok else "R54_OBJECTIVE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
