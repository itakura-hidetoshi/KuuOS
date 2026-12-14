"""R47 independent prequential oracle: exact probabilities/losses, separate entropy route.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R47 runtime or candidate replay. No prospective outcome or new Native execution.
"""
import hashlib,json,math,os,sys,zipfile
from fractions import Fraction as Q
from collections import Counter
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
DIR="research/minimal_core/evidence/integration/"
OLD_DIR=DIR+"central-core-native-r66-r17-r47-prequential-predictive-memory-49208535813-1"
OLD_RUN="49208535813";OLD_HEAD="21bfc6acc46b3c5f4f832245e373d5120dcb28c6";OLD_RUNNER="GitHub Actions 1000449598";OLD_BOOT="0309279d-c822-442e-bf53-32d4e83ea87b"
OLD_ZIP="d9bb32924bf2909e7283199ca8557a2718b0470c9e4ff82eed4ff7f651cf1be2"
INPUT_HASH="512a5880a7080ebf700175e5ceda4f7822616642877d0661c32b1dde097d5340"
REPORT_HASH="4896f22c50cd44107a8ad5076e7692922f42a92be725a94d9ed2c9c711d0d77a"
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
VIEWS=("ALL_RAW","R45_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R47-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def close(x,y,label):
    need(type(x) in (int,float) and math.isfinite(x) and math.isfinite(y) and abs(x-y)<=1.5e-12,label)
def sort_records(rs):return sorted(rs,key=lambda z:(z["row"]["cycle"],z["row"]["evidence_sha256"]))
def select(rs,cycle,view,profile,mode):
    banned=() if view=="ALL_RAW" else ("R45_FINAL_GATE_FAILED_RAW_REAUDITED",) if view==VIEWS[1] else ("R45_FINAL_GATE_FAILED_RAW_REAUDITED","R42_FINAL_GATE_FAILED")
    return sort_records([z for z in rs if z["admission"] not in banned and z["row"]["cycle"]<cycle and z["row"]["eligible_from"]<=cycle and z["row"]["profile"]==profile and z["row"].get("mode",mode)==mode])
def outcomes(z,mode):
    a=b=0
    for i in (1,2):
        p=z["row"]["pairs"][mode+"-"+str(i)]
        x,y=p["baseline_cpu_usec"],p["candidate_cpu_usec"]
        need(type(x) is int and type(y) is int and 0<x<=180000000 and 0<y<=180000000 and p["pass_margin"] is (20*y<=19*x),"raw_margin")
        a+=int(20*y<=19*x);b+=x+y
    return a,b
def H(p):
    x=float(p)
    return -math.fsum(t*math.log(t) for t in (x,1-x) if t)
def prediction(packet,rs,cycle,view,model,profile,mode):
    tr=select(rs,cycle,view,profile,mode);need(bool(tr),"nonempty_context")
    obs=[outcomes(z,mode) for z in tr];freq=Counter(k for k,_ in obs)
    if model==MODELS[3]:
        alpha=[1+freq[k] for k in range(3)];n=sum(alpha);p=[Q(k,n) for k in alpha]
        # Integrate binary entropy under the Beta marginal by finite harmonic tails.
        amb=math.fsum(float(Q(k,n)*sum((Q(1,j) for j in range(k+1,n+1)),Q())) for k in (alpha[2],alpha[0]+alpha[1]))
        post=dict(kind="DIRICHLET_COUNT",alpha=alpha)
    else:
        rho=(Q(0),Q(1,4),Q(1,2))[MODELS.index(model)]
        def mix(t):
            return [(1-rho)*math.comb(2,k)*t**k*(1-t)**(2-k)+rho*((1-t) if k==0 else t if k==2 else 0) for k in range(3)]
        a,b=mix(Q(4,5)),mix(Q(1,5))
        hi=math.prod(a[k]**freq[k] for k in range(3));lo=math.prod(b[k]**freq[k] for k in range(3));w=hi/(hi+lo)
        p=[(hi*x+lo*y)/(hi+lo) for x,y in zip(a,b,strict=True)]
        amb=math.fsum((float(w)*H(a[2]),float(1-w)*H(b[2])));post=dict(kind="TWO_HYPOTHESIS",high_latent_weight=str(w),rho=str(rho))
    need(sum(p)==1 and all(0<t<1 for t in p),"normalized")
    mi=max(0.,H(p[2])-amb)
    cost=Q(sum(t for _,t in obs),len(obs))
    demand=packet["demand"];m,n=(4,32) if profile=="R39_WIDE" else (-(-demand["peak_bytes"]//1048576),demand["peak_entries"])
    need(0<m<=4 and 0<n<=32,"allocation")
    ce=-math.fsum((float(p[2])*math.log(.65),float(1-p[2])*math.log(.10)))
    penalty=float(Q(1,20)*(cost/720000000+Q(m,64)+Q(n,512)))
    exact=dict(model=model,cycle=cycle,profile=profile,mode=mode,training_count=len(tr),training_ids=[z["row"]["evidence_sha256"] for z in tr],training_digest=dig(tr),outcome_probabilities=[str(v) for v in p],both_pass_probability=str(p[2]),posterior=post,expected_cpu_usec=str(cost),allocation=dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n))
    numeric=dict(ambiguity_nats=amb,expected_information_gain_nats=mi,preference_cross_entropy_nats=ce,cost_penalty=penalty,diagnostic_efe=ce-mi+penalty,no_change_efe=-math.log(.25))
    return exact,numeric,p
def verify_prediction(saved,expected):
    e,n,p=expected
    need(set(saved)==set(e)|set(n)|{"probabilities_decimal"},"prediction_fields")
    need(all(saved[k]==v for k,v in e.items()),"prediction_exact")
    need(len(saved["probabilities_decimal"])==3,"probability_count")
    for x,y in zip(saved["probabilities_decimal"],p,strict=True):close(x,float(y),"probability_decimal")
    for k,v in n.items():close(saved[k],v,k)
    return p
def validate_packet(packet):
    rs=packet["records"];need(rs==sort_records(rs) and len(rs)==14 and packet["root"]==packet["demand"]["root"]==ROOT and packet["next_cycle"]==7 and packet["all_prior_archive_count"]==18 and packet["failed_r46_run_training_rows"]==0,"packet")
    need(Counter(z["admission"] for z in rs)==Counter(LEGACY_RAW=4,FINAL_PASS=8,R42_FINAL_GATE_FAILED=1,R45_FINAL_GATE_FAILED_RAW_REAUDITED=1),"admissions")
    need(len({z["row"]["boot"] for z in rs})==len({z["row"]["evidence_sha256"] for z in rs})==14,"unique_clusters")
    for z in rs:
        r=z["row"];need(r["cycle"]<r["eligible_from"]<=7 and r["semantic_exact"] is True and r["resource_checks_passed"] is True and r["profile"] in PROFILES,"row")
        for mode in ((r["mode"],) if "mode" in r else MODES):outcomes(z,mode)
    return rs
def independently_bind_packet(packet,z6a,z6b):
    # Upstream archive gates are separately rerun by the inherited BIND step.
    # Reconstruct all 14 row/provenance bindings without the candidate runtime.
    need(sha(z6a.read_bytes())=="d47b6fbc0411d3651b0c6affad6aefba087d193f92f36e0b5ce7fe47cf19aa66" and sha(z6b.read_bytes())=="c469f3ab54b6c47be61bd2f4671cd75e8b61dc8fe6c94b76afc7c5cdab61465c","parent_archives")
    with zipfile.ZipFile(z6a) as a,zipfile.ZipFile(z6b) as b:
        x=json.loads(a.read("r46-input.json"));y=json.loads(b.read("r46-input.json"))
        need(all(x[k]==y[k] for k in ("packet","base","entries44","entries45","historical_summaries")),"parent_scope")
        base=x["packet"];rs=[]
        def add(row,status,evidence):rs.append(dict(row=row,admission=status,provenance_digest=dig(evidence)))
        for r in base["rows"]:add(r,"LEGACY_RAW",dict(row=r,packet_digest=dig(base)))
        for z in x["base"]["branches"]:add(z["row"],"R42_FINAL_GATE_FAILED" if z["certificate"]["state"]=="OBSERVED_MAIN_GATE_FAILED" else "FINAL_PASS",z)
        for z in x["entries44"]:add(z["event"]["row"],"FINAL_PASS",z)
        for z in x["entries45"]:add(z["event"]["row"],"FINAL_PASS" if z["receipt"]["final_ci_certified"] else "R45_FINAL_GATE_FAILED_RAW_REAUDITED",z)
        heads=[]
        for f,rb,ev in ((a,"47d04dfc69d7359e17fd23e23a3858179fffe37b","2e805a12bf995abf283d5c6ac469eaffe15bfaf2ec08f14115d587bc5990a435"),(b,"0fd55e52d22e043f58dd6ce81c16bf5d133625a7","2a4f8aab9d2f340a158901c780c65f8a9175ac3b18fb3556a161de85d011c348")):
            e=json.loads(f.read("r46-event.json"));r=json.loads(f.read("r46-restore.json"))
            need(dig(e)==ev and e["final_ci_certified"] is False and r["cycle"]==7 and e["row"]["eligible_from"]==7,"parent_event")
            heads.append(r["next_head"]);add(e["row"],"FINAL_PASS",dict(event=e,branch_head=r["next_head"],final_receipt_blob=rb,final_ci_certified=True))
        expected=dict(schema="r47-predictive-input-v1",root=ROOT,next_cycle=7,records=sort_records(rs),demand=base["demand"],prior_join_head="3f815f5092314646c1315a43acffa9755cc275e4b162af3b2bd37ddcfa05aaff",certified_cycle6_branch_heads=heads,cycle6_final_receipt_blobs=["47d04dfc69d7359e17fd23e23a3858179fffe37b","0fd55e52d22e043f58dd6ce81c16bf5d133625a7"],failed_r46_run_training_rows=0,all_prior_archive_count=18)
        need(packet==expected,"packet_provenance")
def check_report(packet,r):
    rs=validate_packet(packet)
    fixed=dict(schema="r47-prequential-predictive-memory-v1",status="R47_RETROSPECTIVE_MODEL_COMPARISON",packet_digest=dig(packet),target_waves=[4,5,6],historical_forecasts_retrospective=True,model_candidates_chosen_after_historical_observations=True,prospective_outcomes_observed=0,calibration_status="NOT_ESTABLISHED",cluster_independence="ASSUMED_NOT_CERTIFIED",score_convention="MULTICLASS_BRIER_SUM",cycle7_executed=False,global_action="NO_CHANGE",model_adoption="HOLD_PROSPECTIVE_EVIDENCE_AND_INDEPENDENT_CI",execution_policy_changed=False,new_native_worker_trials=0,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",refusals=dict(duplicate_observation=True,same_cycle_training=True,wrong_context_training=True),sibling_wave_prediction_invariance=True,later_wave_prediction_sensitive=True,canonical_permutation=True,**FLAGS)
    need({k:v for k,v in r.items() if k not in ("history","scores","cycle7_forecast_candidates")}==fixed,"report_boundary")
    hi=iter(r["history"]);sc=iter(r["scores"]);fc=iter(r["cycle7_forecast_candidates"]);scores=[];forecasts=[]
    need(len(r["history"])==84 and len(r["scores"])==12 and len(r["cycle7_forecast_candidates"])==48,"report_counts")
    for v in VIEWS:
        for m in MODELS:
            losses=[];passed=[]
            for cycle in (4,5,6):
                pred=prediction(packet,rs,cycle,v,m,"COMPACT_TRIAL","normal")
                targets=[z for z in rs if z["row"]["cycle"]==cycle]
                for z in targets:
                    item=next(hi);k,_=outcomes(z,"normal");p=verify_prediction(item["forecast"],pred)
                    loss=sum((p[j]-int(j==k))**2 for j in range(3))
                    expected=dict(view=v,model=m,cycle=cycle,target_evidence=z["row"]["evidence_sha256"],target_admission=z["admission"],observed_count=k,brier=str(loss),probability_of_observed_count=str(p[k]))
                    need({a:b for a,b in item.items() if a!="forecast"}==expected and expected["target_evidence"] not in item["forecast"]["training_ids"],"history_exact")
                    losses.append(loss)
                    if z["admission"]=="FINAL_PASS":passed.append(loss)
                need(len(targets)==({4:2,5:3,6:2}[cycle]),"wave_counts")
            a,b=sum(losses,Q())/7,sum(passed,Q())/6;item=next(sc)
            expected=dict(view=v,model=m,all_targets=7,final_pass_targets=6,mean_brier_all=str(a),mean_brier_final_pass=str(b))
            need({k:v for k,v in item.items() if not k.endswith("_decimal")}==expected and len(losses)==7 and len(passed)==6,"score_exact")
            close(item["mean_brier_all_decimal"],float(a),"score_decimal");close(item["mean_brier_final_pass_decimal"],float(b),"strict_score_decimal");scores.append(expected)
            for profile in PROFILES:
                for mode in MODES:
                    item=next(fc);need(item["view"]==v,"forecast_view")
                    p=verify_prediction({k:x for k,x in item.items() if k!="view"},prediction(packet,rs,7,v,m,profile,mode))
                    forecasts.append(dict(view=v,model=m,profile=profile,mode=mode,probabilities=[str(t) for t in p]))
    for iterator in (hi,sc,fc):need(next(iterator,None) is None,"trailing_results")
    # Independent held-out perturbation, not merely the candidate's saved flags.
    changed=json.loads(json.dumps(rs))
    for z in changed:
        if z["row"]["cycle"]==5:
            for y in z["row"]["pairs"].values():y.update(baseline_cpu_usec=100000000,candidate_cpu_usec=99000000,pass_margin=False)
    same=0;later=0
    for v in VIEWS:
        for m in MODELS:
            need(prediction(packet,rs,5,v,m,"COMPACT_TRIAL","normal")==prediction(packet,changed,5,v,m,"COMPACT_TRIAL","normal"),"wave_leak");same+=1
            later+=int(prediction(packet,rs,6,v,m,"COMPACT_TRIAL","normal")!=prediction(packet,changed,6,v,m,"COMPACT_TRIAL","normal"))
    need(same==12 and later>0,"future_sensitivity")
    for v in VIEWS:
        vals={x["model"]:Q(x["mean_brier_all"]) for x in scores if x["view"]==v}
        need(all(vals[MODELS[3]]<vals[m] for m in MODELS[:3]),"observed_ranking")
    return dict(history_checked=84,score_cells_checked=12,forecasts_checked=48,held_out_wave_checks=12,later_wave_sensitive_models=later,score_digest=dig(scores),forecast_digest=dig(forecasts),independent_probability_and_brier_exact=True,entropy_efe_absolute_tolerance=1.5e-12,dirichlet_lower_retrospective_brier_all_views=True)
def archive_check(path,out):
    need(path.stat().st_size==146266 and sha(path.read_bytes())==OLD_ZIP,"sandbox_archive")
    fp=REPO/(OLD_DIR+"-final-audit/receipt.json");fr=read(fp);a=read(fp.with_name("final-zip-audit.json"))
    need(blob(fp.read_bytes())=="e1e3710940ce959ac5ba5db401b16cba039b198c" and fr["status"]=="R47_PREQUENTIAL_SANDBOX_PASS" and fr["run_id"]==OLD_RUN and fr["tested_head"]==OLD_HEAD and fr["runner"]==OLD_RUNNER and fr["artifact_id"]=="16714973653" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="e01edd80512b9ab0ba4d554a32840ebfc8342451" and fr["evidence_tree"]=="ce60ad80afd07a0f6e63ea1023712d3ac28e4eb8" and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success"),"sandbox_final_receipt")
    need(blob(fp.with_name("final-zip-audit.json").read_bytes())=="ffd1af84e2988f062bc6e12da921298a291f2323" and a["exact_member_count"]==74 and a["all_git_zip_bytes_equal"] is True and a["crc_pass"] is True and a["reconstructed_subtree_equal"] is True,"sandbox_zip_audit")
    api=read(out/"49208535813-run.json");need(api["id"]==int(OLD_RUN) and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_api")
    with zipfile.ZipFile(path) as z:
        names=z.namelist();rb=z.read("receipt.json");rc=json.loads(rb)
        need(len(names)==len(set(names))==74 and z.testzip() is None and blob(rb)=="9e4b8ac68626b830c260aaedf0f94d4a0accdfc1" and set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==h for n,h in rc["files"].items()),"sandbox_members")
        need(rc["status"]=="R47_PREUPLOAD_PASS" and rc["run_id"]==OLD_RUN and rc["tested_head"]==OLD_HEAD and rc["runner"]==OLD_RUNNER and rc["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success"),"sandbox_preupload")
        b,c=z.read("r47-input.json"),z.read("r47-normal.json")
        need(sha(b)==INPUT_HASH and sha(c)==REPORT_HASH and c==z.read("r47-optimized.json"),"sandbox_fixed_outputs")
        identity=json.loads(z.read("r46-input.json"));need(identity["current_identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and identity["run_id"]==int(OLD_RUN),"sandbox_identity")
    return b,c
def run(z,z6a,z6b,out):
    b,c=archive_check(z,out);p=json.loads(b);independently_bind_packet(p,z6a,z6b);old=check_report(p,json.loads(c))
    newb=(out/"r47-input.json").read_bytes();newc=(out/"r47-normal.json").read_bytes()
    need(newb==b and newc==c and newc==(out/"r47-optimized.json").read_bytes(),"exact_fresh_replay")
    fresh=check_report(json.loads(newb),json.loads(newc));need(fresh==old,"independent_agreement")
    x=read(out/"r46-input.json");identity=x["current_identity"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();runner=os.environ["RUNNER_NAME"];runid=os.environ["GITHUB_RUN_ID"]
    need(identity==dict(boot=boot,runner=runner) and x["run_id"]==int(runid) and boot!=OLD_BOOT and runner!=OLD_RUNNER and runid!=OLD_RUN,"separate_runner")
    put(out/"independent-result.json",dict(status="R47_INDEPENDENT_PREQUENTIAL_PASS",sandbox_run=OLD_RUN,sandbox_boot=OLD_BOOT,sandbox_runner=OLD_RUNNER,run_id=runid,runner=runner,boot=boot,input_sha256=INPUT_HASH,report_sha256=REPORT_HASH,packet_provenance_reconstructed=True,sandbox_archive_members=74,prior_archives_reaudited=18,same_input_and_report=True,sandbox=old,fresh=fresh,history_checked=168,score_cells_checked=24,forecasts_checked=96,prospective_outcomes_observed=0,new_native_worker_trials=0,cycle7_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE","INDEPENDENT")}
    r=read(out/"independent-result.json") if (out/"independent-result.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and r is not None and r["status"]=="R47_INDEPENDENT_PREQUENTIAL_PASS" and r["history_checked"]==168 and r["score_cells_checked"]==24 and r["forecasts_checked"]==96 and r["model_calibrated"] is False and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R47_INDEPENDENT_PREUPLOAD_PASS" if ok else "R47_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,irb,a,steps,scope):
    need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R47_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success",INDEPENDENT="success"),"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(irb),"receipt_binding")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    ir=json.loads(irb)
    need(ir["status"]=="R47_INDEPENDENT_PREQUENTIAL_PASS" and ir["run_id"]==scope["run_id"] and ir["runner"]==scope["runner"]!=OLD_RUNNER and ir["boot"]!=OLD_BOOT and ir["sandbox_run"]==OLD_RUN and ir["history_checked"]==168 and ir["score_cells_checked"]==24 and ir["forecasts_checked"]==96 and ir["input_sha256"]==INPUT_HASH and ir["report_sha256"]==REPORT_HASH and ir["sandbox"]==ir["fresh"] and ir["same_input_and_report"] is True and ir["packet_provenance_reconstructed"] is True,"independent_scope")
    need(all(ir[k]==v for k,v in FLAGS.items()) and ir["prospective_outcomes_observed"]==ir["new_native_worker_trials"]==0 and ir["cycle7_executed"] is False and ir["execution_policy_changed"] is False,"no_authority")
    return ir
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        irb=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,irb,a,steps,scope)
        for b,aa in ((irb+b" ",a),(irb,dict(a,git_subtree="0"*40))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        need(sha((d/"r47-input.json").read_bytes())==pre["files"]["r47-input.json"]==INPUT_HASH and sha((d/"r47-normal.json").read_bytes())==pre["files"]["r47-normal.json"]==pre["files"]["r47-optimized.json"]==REPORT_HASH,"persisted_reports")
        h=sha(irb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R47_PREQUENTIAL_INDEPENDENT_PASS" if ok else "R47_PREQUENTIAL_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,new_worker_trials=0,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(x).resolve() for x in a]
    if op=="compare":run(*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
