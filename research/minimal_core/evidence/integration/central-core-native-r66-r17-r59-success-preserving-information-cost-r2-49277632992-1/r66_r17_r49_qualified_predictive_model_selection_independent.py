"""R49 independent qualification, rational score and robust preference audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of the R49 candidate runtime or replay. Shadow ranking is not authority.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
DIR="research/minimal_core/evidence/integration/"
OLD_DIR=DIR+"central-core-native-r66-r17-r49-qualified-predictive-model-selection-49234542430-1"
LIVE_DIR=DIR+"central-core-native-r66-r17-r48-prospective-prediction-execution-independent-r2-49223224143-1"
OLD_RUN=49234542430
OLD_HEAD="2128f6070f00b7581056593276cfc92aa455cffd"
OLD_RUNNER="GitHub Actions 1000449639"
OLD_BOOT="61071cc8-0a44-4acc-ba63-1c586c3764b9"
OLD_ZIP="b46f9d48e695df8f061436ba2bef62ceacd6ac81f7b1b8410d42f93a54113cb0"
INPUT_SHA="7c88f3de06dc8bbf935b4694b6e9da2a610f68af553f3390d9046fe53c522e83"
REPORT_SHA="a4da6acb138aeba3e64336e9d36a8e89f99430c38d5dca3aaf769118af002e5d"
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
OLD_VIEWS=("ALL_RAW","ALL_RAW","R45_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
FAILURES=("R48_FINAL_GATE_FAILED_RAW_REAUDITED","R45_FINAL_GATE_FAILED_RAW_REAUDITED","R42_FINAL_GATE_FAILED")
PINS=(
(49220014765,"0206f2b5802916afd4834426898c6d673af7a20ddc815c0453c72cd3832a29f9","32b566adbe1f5fa47002c6090787b62fb11f7eff3ed17b51fd445521acb39a52","75ea39ca52584d5da77914b86284a5fde08a9e3b","FINAL_PASS",True),
(49221836292,"e43df1f7ad3599aeb44eea5748d7c1ce6752d0814df4a10d0754b9b5b8e0508e","247dff2883b5fed753e7a136c0791411a0ffe983482c1a28a45246d5ece7be59","7f2e8ff8938260381c00af38f95f5c513c3211e8","R48_FINAL_GATE_FAILED_RAW_REAUDITED",False),
(49223224143,"2dba4abb1d1cf81ac39a0cdbf8eda6628906a8652fafd0de551ae5445cbacaf7","f73556a4f5235ea49851450e1651d40e3d8afbf78d94976b7939c3e14be8c508","bb8b75c7fd57a515b53ae1bc15ef02dd4fb2f48b","FINAL_PASS",True))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R49-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def node(**x):return dict(x,head=dig(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def repair():
    p=HERE.with_name("r66_r17_r48_independent_main_context_repair.py")
    need(blob(p.read_bytes())=="59c7dc32eefff90812791b0305a288a2915a880b","repair_pin")
    s=importlib.util.spec_from_file_location("r49_independent_prior",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent_data(paths,out):
    # Nine fixed parent archives followed by R48 Sandbox, failed independent, and repaired independent.
    need(len(paths)==12,"parent_archive_count")
    r=repair();q=r.oracle();data=q.parent_data(paths[:9],out);old=q.historical(data,paths[9],out)
    failure=r.reaudit(q,data,old,paths[10],out);ctx=r.context()
    need(failure["historical_final_certificate"] is False and failure["training_rows_added"]==0 and failure["failed_observation_retained_not_certified"] is True and ctx==read(out/"r48-main-context.json"),"failure_context")
    z=paths[11];h="68aa012b99c54a0d47af41c5defcd828fef90e2277797778d4ba5edb4ea2d153"
    pre=q.archive(z,2230842,687,h,"84094039a5ae22a8943c2ac14a57481d8745df92")
    fp=REPO/(LIVE_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())==PINS[2][3] and fr["status"]=="R48_PROSPECTIVE_INDEPENDENT_PASS" and fr["run_id"]==str(PINS[2][0]) and fr["tested_head"]=="18945397daf07bd39a4347e66b33ac28b2498238" and fr["artifact_id"]=="16722401896" and fr["artifact_digest"]==h and fr["evidence_commit"]=="ae3261364ba546a3204baf7e8bcb6d37c3cd912e" and fr["evidence_tree"]=="f47f2d2476d590c8490417127859ce259e86acfa" and fr["independent_runner_certified"] is True and fr["main_context_transition_verified"] is True and fr["final_gate_tamper_checks_passed"] is True,"prior_final")
    need(blob(ap.read_bytes())=="4c72b796f97f8ecd4b120c326b15c348f49cef46" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"prior_audit")
    api=read(out/"49223224143-run.json");need(api["id"]==PINS[2][0] and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","prior_run")
    with zipfile.ZipFile(z) as f:
        ib=f.read("independent-result.json");live=q.evaluate(data,f.read,f.namelist())
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=r.final_gate(pre,ib,a,fr["steps"],scope)
        need(blob(ib)=="9649ba2d37630c21681539f589bced8d814e4f33" and sha(ib)==fr["independent_result_sha256"] and ir["sandbox"]==old and ir["fresh"]==live and ir["failed_final_gate_sibling"]==failure["failed_sibling"],"prior_raw")
    packet,report,previous=data[5:];branches=[]
    for z,s,(run,ev,bh,rb,ad,ok) in zip(paths[9:],(old,failure["failed_sibling"],live),PINS,strict=True):
        with zipfile.ZipFile(z) as f:e=json.loads(f.read("r48-event.json"))
        need(dig(e)==ev and s["event_digest"]==ev and s["next_head"]==bh and s["run_id"]==run,"fixed_branch")
        branches.append(dict(event=e,receipt=dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,admission=ad,final_ci_certified=ok),summary=s))
    x=dict(schema="r49-qualified-input-v1",packet=packet,report=report,prior_checkpoint=previous,branches=branches,prior_independent_result_sha256=sha(ib),prior_independent_final_receipt_blob=blob(fp.read_bytes()),main_context=ctx,all_prior_archive_count=23)
    need(read(out/"r49-r48-failure-reaudit.json")==failure,"failed_evidence")
    return q,data[1],x
def admitted(rs,v):return [z for z in rs if z["admission"] not in FAILURES[:VIEWS.index(v)]]
def reconstruct(x,o):
    p=x["packet"];prev=x["prior_checkpoint"];report=x["report"];bs=sorted(x["branches"],key=lambda b:b["event"]["row"]["run_id"])
    need(prev["head"]=="1c747ade6746ace12bf62c46a2cd00b4b39885305b01ac99caf6d8949ca7317a" and prev["cycle"]==7 and prev["unique_runner_clusters"]==14 and prev["packet_digest"]==dig(p)==report["packet_digest"],"parent")
    need(len(bs)==3 and [b["event"]["row"]["run_id"] for b in bs]==[z[0] for z in PINS],"domain")
    rs=list(p["records"]);ns=[];targets=[f for f in report["cycle7_forecast_candidates"] if (f["profile"],f["mode"])==("COMPACT_TRIAL","normal")]
    for b,(run,ev,bh,rb,ad,ok) in zip(bs,PINS,strict=True):
        e,s,c=b["event"],b["summary"],b["receipt"];row=e["row"]
        need(dig(e)==ev and e["parent_head"]==prev["head"] and e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["final_ci_certified"] is False and row["cycle"]==7 and row["eligible_from"]==8 and row["run_id"]==run,"immutable_event")
        need(c==dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,admission=ad,final_ci_certified=ok),"exact_certificate")
        n=node(parent=prev["head"],event_digest=ev,cycle=7,eligible_from=8,scope="PROSPECTIVE_MODEL_OBSERVATION",admission=e["admission"])
        need(n["head"]==bh and s["next_head"]==bh and s["event_digest"]==ev and s["pairs"]==row["pairs"] and s["forecast_digest"]==dig(report["cycle7_forecast_candidates"]) and s["target_forecast_digest"]==dig(targets),"sibling_scope")
        k,_=o.outcomes(dict(row=row),"normal");need(s["observed_count"]==k,"observed_count")
        for f,score in zip(targets,s["scores"],strict=True):
            probs=[Q(t) for t in f["outcome_probabilities"]];loss=sum((v-int(i==k))**2 for i,v in enumerate(probs))
            need(score==dict(view=f["view"],model=f["model"],observed_count=k,forecast_digest=dig(f),probability_of_observed_count=str(probs[k]),brier=str(loss),brier_decimal=round(float(loss),12)),"prospective_score")
        rs.append(dict(row=row,admission=ad,provenance_digest=dig(dict(event=e,receipt=c))))
        ns.append(node(parent=bh,event_digest=ev,receipt_digest=dig(c),eligible_from=8,scope="FINAL_RECEIPT_STATUS_ONLY",final_ci_certified=ok))
    rs=o.sort_records(rs);rows=[z["row"] for z in rs]
    need(len(rows)==len({r["boot"] for r in rows})==len({r["evidence_sha256"] for r in rows})==17,"unique_clusters")
    need([len(admitted(rs,v)) for v in VIEWS]==[17,16,15,14],"views")
    j=node(parents=[n["head"] for n in ns],prior_head=prev["head"],cycle=8,scope="PROSPECTIVE_SIBLING_JOIN_WITH_FINAL_STATUS",records_digest=dig(rs))
    return dict(schema="r49-qualified-checkpoint-v1",cycle=8,head=j["head"],join_node=j,receipt_nodes=ns,prior_checkpoint_digest=dig(prev),prior_packet_digest=dig(p),records=rs,branches=bs,unique_runner_clusters=17,**FLAGS)
def check_report(x,z,o):
    s=reconstruct(x,o);need(z["checkpoint"]==s and s["head"]==JOIN,"checkpoint")
    r=z["comparison"];rs=s["records"];p=x["packet"];report=x["report"];bs=s["branches"]
    scores=[];preds=[];numeric_checks=0
    it=iter(r["cycle8_forecasts"])
    for v,oldv in zip(VIEWS,OLD_VIEWS,strict=True):
        for m in o.MODELS:
            t=next(t for t in report["scores"] if (t["view"],t["model"])==(oldv,m))
            losses=[Q(next(y["brier"] for y in b["summary"]["scores"] if (y["view"],y["model"])==(oldv,m))) for b in bs]
            scores.append(dict(view=v,model=m,prior_training_view=oldv,retrospective_mean_brier=t["mean_brier_all"],retrospective_final_target_mean_brier=t["mean_brier_final_pass"],prospective_final_clusters=2,prospective_raw_clusters=3,prospective_final_mean_brier=str((losses[0]+losses[2])/2),prospective_all_raw_mean_brier=str(sum(losses,Q())/3)))
            for profile in o.PROFILES:
                for mode in o.MODES:
                    f=next(it);need(f["view"]==v,"forecast_view")
                    e,n,probs=o.prediction(p,admitted(rs,v),8,"ALL_RAW",m,profile,mode)
                    o.verify_prediction({k:b for k,b in f.items() if k!="view"},(e,n,probs))
                    preds.append(f);numeric_checks+=1
    need(next(it,None) is None and len(preds)==64 and r["scores"]==scores,"score_and_forecast_domain")
    # The earlier forecasts must still be exactly the same rational predictions.
    for f in report["cycle7_forecast_candidates"]:
        o.verify_prediction({k:b for k,b in f.items() if k!="view"},o.prediction(p,rs,7,f["view"],f["model"],f["profile"],f["mode"]))
    metrics=("retrospective_mean_brier","retrospective_final_target_mean_brier","prospective_final_mean_brier","prospective_all_raw_mean_brier")
    table={(v,m):tuple(Q(next(t[k] for t in scores if (t["view"],t["model"])==(v,m))) for k in metrics) for v in VIEWS for m in o.MODELS}
    rank=[]
    for m in o.MODELS:
        dom=[n for n in o.MODELS if m!=n and all(all(a<b for a,b in zip(table[v,m],table[v,n],strict=True)) for v in VIEWS)]
        rank.append(dict(model=m,strictly_dominates_all_observed_score_views=dom))
    winners=[x["model"] for x in rank if len(x["strictly_dominates_all_observed_score_views"])==3]
    need(winners==[o.MODELS[3]],"observed_dominance")
    # The option EFE is the maximum of independently checked numeric forecast fields.
    families=[]
    for label,models in (("INHERITED_ROBUST",o.MODELS[:3]),("DIRICHLET_SHADOW",(o.MODELS[3],))):
        opts=[dict(action="NO_CHANGE",profile=None,mode=None,allocation=None,worst_efe=round(-math.log(.25),12),training_counts=[],new_structure_observed=False)]
        for profile in o.PROFILES:
            for mode in o.MODES:
                fs=[f for f in preds if f["model"] in models and (f["profile"],f["mode"])==(profile,mode)]
                need(len(fs)==4*len(models) and all(f["allocation"]==fs[0]["allocation"] for f in fs),"family_domain")
                opts.append(dict(action="REQUEST_MODE_DIAGNOSTIC",profile=profile,mode=mode,allocation=fs[0]["allocation"],worst_efe=max(f["diagnostic_efe"] for f in fs),training_counts=[f["training_count"] for f in fs],new_structure_observed=False))
        ordered=sorted(opts,key=lambda f:(f["worst_efe"],f["action"],f["profile"] or "",f["mode"] or ""));gap=ordered[1]["worst_efe"]-ordered[0]["worst_efe"]
        families.append(dict(family=label,options=opts,selected=ordered[0] if gap>1e-12 else None,ranking_gap=round(gap,12),scope="CONDITIONAL_MODEL_PREFERENCE_ONLY"))
    need(families[0]["selected"]["profile"]=="COMPACT_TRIAL" and families[0]["selected"]["mode"]=="optimized" and families[1]["selected"]["action"]=="NO_CHANGE","preference_disagreement")
    # Independently reproduce refusal tests without rewriting historical records.
    altered=json.loads(json.dumps(x));altered["branches"][1]["receipt"]["final_ci_certified"]=True
    refusals={}
    for label,y in (("false_final_promotion",altered),("duplicate_sibling",dict(x,branches=[bs[0],bs[0],bs[2]])),("dropped_sibling",dict(x,branches=bs[:2]))):
        try:reconstruct(y,o)
        except ValueError:refusals[label]=True
        else:need(False,label)
    need(reconstruct(dict(x,branches=list(reversed(bs))),o)==s,"permutation")
    expected=dict(schema="r49-qualified-predictive-comparison-v1",status="R49_QUALIFIED_SHADOW_MODEL_COMPARISON",cycle=8,memory_head=s["head"],checkpoint_digest=dig(s),view_cluster_counts={v:len(admitted(rs,v)) for v in VIEWS},scores=scores,model_dominance=rank,shadow_candidate=winners[0],shadow_candidate_basis="OBSERVED_STRICT_SCORE_DOMINANCE_NOT_CALIBRATION",cycle8_forecasts=preds,structure_mode_families=families,model_preferences_agree=False,model_adoption="HOLD_MORE_PROSPECTIVE_WAVES_AND_INDEPENDENT_CI",dispatch_decision="HOLD_MODEL_PREFERENCE_DISAGREEMENT",global_action="NO_CHANGE",execution_policy_changed=False,cycle8_executed=False,prospective_final_clusters=2,prospective_raw_clusters=3,prospective_waves=1,new_native_worker_trials=0,new_structure_executed=False,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",independent_arithmetic_forecasts_checked=64,prior_forecasts_unchanged=48,canonical_sibling_permutation=True,refusals=refusals,**FLAGS)
    need(r==expected,"complete_comparison")
    return dict(qualified_clusters=17,view_cluster_counts=expected["view_cluster_counts"],forecast_checks=numeric_checks,prior_forecast_checks=48,score_cells_checked=16,scalar_brier_aggregates_checked=64,refusals=refusals,checkpoint_digest=dig(s),forecast_digest=dig(preds),scores_digest=dig(scores),family_digest=dig(families),shadow_candidate=winners[0],dispatch_decision=expected["dispatch_decision"],independent_arithmetic=True,entropy_efe_absolute_tolerance=1.5e-12)
def archive_check(q,z,out):
    pre=q.archive(z,242890,99,OLD_ZIP,"be26bd08a6da10dc37f1b46223896e8962c1d690")
    fp=REPO/(OLD_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())=="8488c03fdcbad8590da9778c374de74d91108e14" and fr["status"]=="R49_QUALIFIED_MODEL_SANDBOX_PASS" and fr["run_id"]==str(OLD_RUN) and fr["tested_head"]==OLD_HEAD and fr["runner"]==OLD_RUNNER and fr["artifact_id"]=="16727240969" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="178c969039af86d3060e2e5c4fb499e3ef945c98" and fr["evidence_tree"]=="cabd4b851f63a4b51fdb83ee3d5fd6c81a61dda1" and fr["independent_runner_certified"] is False and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success"),"sandbox_final")
    need(pre["status"]=="R49_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success") and pre["run_id"]==str(OLD_RUN) and pre["runner"]==OLD_RUNNER and pre["tested_head"]==OLD_HEAD and pre["observed_main"]==fr["observed_main"]==MAIN and pre["new_worker_trials"]==0,"sandbox_pre")
    need(blob(ap.read_bytes())=="98a9bea0bf6d572c76c39e25eb6b220b12ba606f" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"sandbox_audit")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==fr["evidence_commit"] and a["git_subtree"]==fr["evidence_tree"] and a["zip_sha256"]==OLD_ZIP and a["exact_member_count"]==99,"sandbox_zip")
    api=read(out/"49234542430-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r49-input.json");c=f.read("r49-normal.json");x=json.loads(f.read("r48-input.json"))
        need(sha(b)==INPUT_SHA and sha(c)==REPORT_SHA and c==f.read("r49-optimized.json") and x["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and x["run_id"]==OLD_RUN,"sandbox_fixed")
    return b,c
def run(*args):
    *paths,z,out=args;q,o,x=parent_data(paths,out);b,c=archive_check(q,z,out)
    need(json.loads(b)==x==read(out/"r49-input.json"),"independent_input")
    old=check_report(x,json.loads(c),o)
    newb=(out/"r49-input.json").read_bytes();newc=(out/"r49-normal.json").read_bytes()
    need(newb==b and newc==c and newc==(out/"r49-optimized.json").read_bytes(),"exact_replay")
    fresh=check_report(json.loads(newb),json.loads(newc),o);need(fresh==old,"independent_agreement")
    identity=read(out/"r48-input.json");run=os.environ["GITHUB_RUN_ID"];runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(identity["identity"]==dict(boot=boot,runner=runner) and identity["run_id"]==int(run) and int(run)!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"independent-result.json",dict(status="R49_INDEPENDENT_QUALIFIED_MODEL_PASS",sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT_SHA,report_sha256=REPORT_SHA,sandbox=old,fresh=fresh,qualified_clusters=17,forecast_checks=128,prior_forecast_checks=96,score_cells_checked=32,scalar_brier_aggregates_checked=128,prior_archives_reaudited=24,model_family_preference_disagreement_retained=True,dispatch_decision="HOLD_MODEL_PREFERENCE_DISAGREEMENT",shadow_candidate="DIRICHLET_COUNT_111",prospective_final_clusters=2,prospective_raw_clusters=3,prospective_waves=1,new_native_worker_trials=0,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE","INDEPENDENT")}
    r=read(out/"independent-result.json") if (out/"independent-result.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and r is not None and r["status"]=="R49_INDEPENDENT_QUALIFIED_MODEL_PASS" and r["forecast_checks"]==128 and r["score_cells_checked"]==32 and r["dispatch_decision"]=="HOLD_MODEL_PREFERENCE_DISAGREEMENT" and r["model_calibrated"] is False and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R49_INDEPENDENT_PREUPLOAD_PASS" if ok else "R49_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,ib,a,steps,scope):
    need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R49_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success",INDEPENDENT="success") and pre["new_worker_trials"]==0,"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(ib),"scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    r=json.loads(ib)
    need(r["status"]=="R49_INDEPENDENT_QUALIFIED_MODEL_PASS" and r["run_id"]==scope["run_id"] and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT_SHA and r["report_sha256"]==REPORT_SHA and r["qualified_clusters"]==17 and r["forecast_checks"]==128 and r["prior_forecast_checks"]==96 and r["score_cells_checked"]==32 and r["scalar_brier_aggregates_checked"]==128,"independent_scope")
    need(all(r[k]==v for k,v in FLAGS.items()) and r["model_family_preference_disagreement_retained"] is True and r["dispatch_decision"]=="HOLD_MODEL_PREFERENCE_DISAGREEMENT" and r["cycle8_executed"] is False and r["execution_policy_changed"] is False and r["new_native_worker_trials"]==0 and r["prospective_waves"]==1,"no_authority")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        b=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,b,a,steps,scope)
        for name,h0 in (("r49-input.json",INPUT_SHA),("r49-normal.json",REPORT_SHA),("r49-optimized.json",REPORT_SHA)):need(sha((d/name).read_bytes())==pre["files"][name]==h0,"persisted:"+name)
        for bb,aa in ((b+b" ",a),(b,dict(a,git_subtree="0"*40))):
            try:final_gate(pre,bb,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        h=sha(b);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R49_QUALIFIED_MODEL_INDEPENDENT_PASS" if ok else "R49_QUALIFIED_MODEL_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,new_worker_trials=0,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(v).resolve() for v in a]
    if op=="compare":run(*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
