"""R46 independent raw execution and cycle-6 causal memory oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Does not import the R46 candidate runtime or executor.
The two R46 trials are siblings; both have a certified cycle-5 ancestry.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
DIR="research/minimal_core/evidence/integration/"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
JOIN45="c3c51ccf6d061aba9166c8c7a960d3e900ef7bedd2eadc871338e30a0761065e"
JOIN46="3f815f5092314646c1315a43acffa9755cc275e4b162af3b2bd37ddcfa05aaff"
OLD_RUN=49205418379
OLD_HEAD="8fdcef4f717d40dd7637ca991c4e45edc9966739"
OLD_RUNNER="GitHub Actions 1000449592"
OLD_BOOT="4764a639-1e99-49d1-b05e-c2e868dc81e2"
OLD_ZIP="d47b6fbc0411d3651b0c6affad6aefba087d193f92f36e0b5ce7fe47cf19aa66"
OLD_DIR=DIR+"central-core-native-r66-r17-r46-certified-sequential-learning-49205418379-1"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
# run, folder, archive size/count/digest, pre-receipt blob/status, final receipt blob/status,
# event digest, branch head, admission scope, CI conclusion, artifact, evidence commit/tree, tested head
PINS=(
(49194833667,"central-core-native-r66-r17-r45-r2-causal-memory-49194833667-1",1913232,583,"b1a1bb09a6bc8a0a9858365919d0ed4db3be02d1b2f8a440e66d941bf55b3a7f","8f666658db9649072f19d8afcdda65d09d7f336a","R45_R2_PREUPLOAD_PASS","6e3cefeeff7dc2b64035e17e6f40238ac4624cd8","R45_R2_CAUSAL_CYCLE5_SANDBOX_PASS","86e33fca47676beb12c49c2eb76f2082b29434b0dbd314671664a477da9cfb8e","44768a07fcd63dde8c1d73a17d0bb46b3feac5ed52e3fe4fb58a2f7c20208a57","FINAL_SANDBOX_PASS","success",16710371914,"02f4d2a3938ba0ab35bea1e9ad0b8211955a66d2","1719f15f86ba41430ed9864c5ca6a1a4d8fb39c0","c4789371988e1275e757dbc2d0ff8c23e7e653f1"),
(49202625889,"central-core-native-r66-r17-r45-r2-causal-memory-independent-49202625889-1",1925878,589,"df24167541e67bd58352ce187f7606bdeff0747f9745a2f5b9c510ee51bdbdb6","834c064b6d44f5c691a524604c8540fea88c58a3","R45_R2_INDEPENDENT_PREUPLOAD_PASS","31d200d3188da3ebfc25d99324327298bc2e3a92","R45_R2_CAUSAL_CYCLE5_INDEPENDENT_FAILURE","4ed73b086f1185301c9039e2caea73f29ceb7c52860b6f69fd21ca6c7c8e6283","92e7b8debededb2aea636b737f88331e3c46eb93a7269ff32c04d345b502d35a","FINAL_GATE_FAILED_RAW_REAUDITED","failure",16713766193,"dbdc0c813b34abb4d4d2cb752e845844ad4b20f9","87ff18fb8c81047f831270856b8555d266ce57d1","5b8f9e745b93522e548d713493158ea06de0fcf4"),
(49204042665,"central-core-native-r66-r17-r45-r2-causal-memory-independent-r2-49204042665-1",1932008,594,"3e1d80be278d3cb38b80b5a560baf7760fe75b5272af8f53cdc0da326091e6ec","5c662a1fefd3c3e29648fda4435f652e6d8ded6f","R45_R2_INDEPENDENT_PREUPLOAD_PASS","918b63ffe38c03a2bafa1331d4aa894f20c11cdb","R45_R2_CAUSAL_CYCLE5_INDEPENDENT_PASS","c4d780492feaae20572f6176686fb3743758ea68c78aefceb145c8e1395e7b23","fd7c680e11aa44f1425af985d1b3f3733112d5e2c8503990b772bc35db395516","FINAL_INDEPENDENT_PASS","success",16713768113,"0d4dcd3eaeb7f64fd8cbf9532f3c5aa38066d906","9e86c1a0bf4ae1ff5b004b798de28d87d6f9b38d","2dad628e386d825a0c3f9c8cc8dc3677d91e3f07"))
def need(ok,label):
    if not ok:raise ValueError("R46-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def key(s):return (s["action"],s["profile"],s["mode"],s["allocation"])
def node(**kw):return dict(kw,head=dig(kw))
def load(name,pin,mod):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    s=importlib.util.spec_from_file_location(mod,p);m=importlib.util.module_from_spec(s);sys.modules[mod]=m;s.loader.exec_module(m);return m
def oracles():
    q=load("r66_r17_r45_r2_causal_memory_independent.py","f32f0a3a446080ee9c00c0eaf1a9d047a4ec115c","r46_independent_q45")
    fix=load("r66_r17_r45_r2_independent_final_receipt_repair.py","7ee3cd112506e0346a29c583a20adcf12a78a316","r46_independent_final_fix")
    r44,o=q.load_oracle()
    return q,fix,r44,o
def zip_binding(a,fr,pre,count):
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and a["crc_pass"] is True and a["all_git_zip_bytes_equal"] is True and a["reconstructed_subtree_equal"] is True,"zip_exact")
    need(a["git_commit"]==fr["evidence_commit"] and a["git_subtree"]==fr["evidence_tree"] and a["zip_sha256"]==fr["artifact_digest"] and a["exact_member_count"]==count==len(pre["files"])+1,"zip_binding")
def parents(q,fix,r44,o,z44a,z44b,z45a,z45b,z45c,out):
    prior=q.parents(r44,o,z44a,z44b);packet,base,e44,_=prior
    entries=[];summaries=[]
    for i,(z,pin) in enumerate(zip((z45a,z45b,z45c),PINS,strict=True)):
        run,folder,size,count,h,preblob,prestatus,rb,st,ev,bh,scope,conclusion,artifact,commit,tree,head=pin
        pre=q.archive(z,size,count,h,preblob,prestatus)
        fp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
        need(blob(fp.read_bytes())==rb and fr["status"]==st and fr["run_id"]==pre["run_id"]==str(run) and fr["tested_head"]==pre["tested_head"]==head and fr["runner"]==pre["runner"] and fr["artifact_id"]==str(artifact) and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["observed_main"]==MAIN and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is (i==2),"parent_receipt")
        need(sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"parent_audit_hash");zip_binding(a,fr,pre,count)
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]==conclusion,"parent_run")
        with zipfile.ZipFile(z) as f:
            s=q.evaluate(o,f.read,f.namelist(),prior);e=json.loads(f.read("r45-event.json"))
            need(s["run_id"]==run and s["runner"]==fr["runner"] and s["event_digest"]==dig(e)==ev and s["next_head"]==bh and s["raw_workers"]==4 and s["semantic_members"]==424 and e["row"]["cycle"]==5 and e["row"]["eligible_from"]==6 and e["final_ci_certified"] is False,"parent_raw_replay")
            if i:
                irb=f.read("independent-result.json");ir=json.loads(irb)
                need(ir["sandbox"]==summaries[0] and ir["fresh"]==s and ir["sandbox_failed_margin_retained"] is True,"parent_independent_contrast")
                need(blob(irb)==("ae0605943693f90ce3c4c543cde1ea8d3ebb56bb" if i==1 else "b959d16ce73d2728d3c623237ebc973d4f994771"),"parent_independent_pin")
                if i==2:need(fr["independent_result_sha256"]==sha(irb) and fix.independent_gate(pre,irb,a,fr["steps"],fix.scope_of(fr))==ir,"parent_final_gate")
            entries.append(dict(event=e,receipt=dict(run_id=run,event_digest=ev,branch_head=bh,receipt_blob=rb,zip_sha256=h,status=scope,final_ci_certified=conclusion=="success",raw_oracle_reaudited=True)));summaries.append(s)
    need([s["pass_count"] for s in summaries]==[0,2,1] and all(s["initial_head"]==JOIN45 for s in summaries) and len({s["initial_plan_digest"] for s in summaries})==len({s["initial_checkpoint_digest"] for s in summaries})==1,"preserved_siblings")
    return prior,entries,summaries
def joined(q,prior,e45):
    packet,base,e44,_=prior;previous=q.joined(packet,base,e44)
    need(previous["head"]==JOIN45 and previous["cycle"]==5 and previous["unique_runner_clusters"]==9,"parent_join")
    annotations=[]
    for b in e45:
        e,r=b["event"],b["receipt"]
        need(e["parent_head"]==JOIN45 and e["row"]["cycle"]==5 and e["row"]["eligible_from"]==6 and e["final_ci_certified"] is False and e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and r["event_digest"]==dig(e),"immutable_event")
        n=node(parent=JOIN45,event_digest=dig(e),cycle=5,eligible_from=6,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
        need(n["head"]==r["branch_head"],"branch_head")
        annotations.append(node(parent=n["head"],event_digest=dig(e),receipt_digest=dig(r),eligible_from=6,scope="FINAL_RECEIPT_STATUS_ONLY",final_ci_certified=r["final_ci_certified"]))
    need([b["receipt"]["final_ci_certified"] for b in e45]==[True,False,True],"qualified_siblings")
    j=node(parents=[a["head"] for a in annotations],prior_head=previous["head"],cycle=6,scope="SIBLING_JOIN_WITH_FINAL_STATUS",event_digests=[dig(b["event"]) for b in e45])
    need(j["head"]==JOIN46,"joined_digest")
    return dict(schema="r46-causal-checkpoint-v1",cycle=6,packet_digest=dig(packet),base_checkpoint_digest=dig(base),prior_r45_checkpoint=previous,entries45=e45,receipt_nodes=annotations,join_node=j,events=[],nodes=[],head=j["head"],unique_runner_clusters=12,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",**FLAGS)
def check_plan(o,p,packet,base,s):
    need(p["schema"]=="r46-successor-plan-v1" and p["cycle"]==s["cycle"] and p["memory_head"]==s["head"] and p["checkpoint_digest"]==dig(s) and p["global_action"]=="NO_CHANGE" and p["global_performance_gate_observed"] is False and p["model_calibrated"] is False and p["conditional_runner_independence_assumed_not_certified"] is True and p["full_native_cycle"]==p["full_resident_accounting"]=="NO_DATA","plan_scope")
    o.flags(p);choices=[]
    scopes=(("ALL_RAW_AUDITED_MODEL_EVIDENCE",False,True),("R45_FINAL_PASS_ONLY_INHERITED_RAW",False,False),("INHERITED_STRICT_AND_R45_FINAL_PASS_ONLY",True,False))
    for v,(label,strict,raw) in zip(p["views"],scopes,strict=True):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if not strict or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        rows += [b["event"]["row"] for b in s["prior_r45_checkpoint"]["entries"]]
        rows += [b["event"]["row"] for b in s["entries45"] if raw or b["receipt"]["final_ci_certified"]]
        if raw:rows += [e["row"] for e in s["events"]]
        need(all(r["eligible_from"]<=s["cycle"] for r in rows) and v["view"]==label and v["observations"]==len(rows),"view_admission")
        choices.append(o.choices(v,rows));o.flags(v)
    agree=all(key(x)==key(choices[0]) for x in choices)
    expected=p["views"][0]["selected"] if agree else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    need(p["views_agree"] is agree and p["selected"]==expected,"view_consensus")
    support=agree and key(expected)==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382))
    need(p["diagnostic_dispatch_supported"] is support,"dispatch")
    return dict(selection=expected,views_agree=agree,dispatch_supported=support,view_observations=[v["observations"] for v in p["views"]])
def evaluate_historical_nested_r45(q,o,read_bytes,names,prior):
    # This path is exclusively for the fixed R46 Sandbox archive.
    # Every R45 observation, model, event, result and checkpoint is rederived.
    # The standalone R45 receipt was never emitted in this nested execution.
    # R46's outer restore receipt is checked exactly by evaluate() below.
    need=q.need;joined=q.joined;check_plan=q.check_plan;unique=q.unique;history=q.history
    key=q.key;dig=q.dig;sha=q.sha;node=q.node;FLAGS=q.FLAGS;UNION=q.UNION
    need("r45-restore.json" not in names and "r46-restore.json" in names,"nested_receipt_scope")
    def j(n):return json.loads(read_bytes(n))
    packet,base,entries,summaries=prior;x=j("r45-input.json");s=j("r45-checkpoint-start.json");p=j("r45-plan.json")
    need(x["packet"]==packet and x["base"]==base and x["entries"]==entries and x["historical_summaries"]==summaries,"parent_replay")
    need(s==joined(packet,base,entries)==j("r45-joined.json") and p==j("r45-joined-plan.json"),"independent_join")
    need([b["certificate"]["state"] for b in base["branches"]]==["OBSERVED_MAIN_GATE_FAILED","SANDBOX_PASS","INDEPENDENT_PASS"],"old_failure")
    repair=j("r45-r2-repair.json");failure=j("r45-r1-failure-reobservation.json")
    need(repair==dict(status="EXACT_PREUPLOAD_KIND_REPAIR_PASS",sandbox_status="R44_PREUPLOAD_PASS",independent_status="R44_INDEPENDENT_PREUPLOAD_PASS",r1_predicate_reproduced=True,swapped_kind_refused=True,failed_archive_reaudited=True,failed_archive_training_rows_added=0),"repair_scope")
    need(failure==dict(status="R45_R1_FAILURE_REAUDITED",run_id=49192848684,artifact_id=16709270956,archive_sha256="d3c8e7a91abf47cfe07006024b1a24c58512d37bfd2d90eebc13685edaa8921a",source_blob="fd9ef0f461aba8676c8d7cd93b097465bce3c70a",raw_worker_observations=0,training_rows_added=0,obstruction="R45:preupload"),"R1_not_training")
    initial=check_plan(o,p,packet,base,s)
    need(initial["dispatch_supported"] and initial["view_observations"]==[9,8],"initial")
    raw=o.evaluate(read_bytes,names)
    need(raw==j("r44-inner-audit.json") and raw["history"]==packet["rows"] and raw["raw_workers"]==4 and raw["semantic_members"]==424 and key(raw["initial"])==key(p["selected"]),"raw_native")
    need(x["current_identity"]==dict(boot=raw["boot"],runner=raw["runner"]) and type(x["run_id"]) is int and x["run_id"]>0,"identity")
    mode=p["selected"]["mode"];cfg=p["selected"]["allocation"];receipts={}
    innerplan=j("r44-plan.json");need(innerplan["memory_head"]==UNION and key(innerplan["selected"])==key(p["selected"]),"inner_scope")
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d="pair"+str(i)+"-"+arm+"/"+mode+"/"
            expected=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            i44=d+"r44-context-worker.json";i45=d+"r45-context-worker.json"
            need(j(i44)==dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],memory_head=UNION,plan_digest=dig(innerplan),inner_receipt_sha256=sha(read_bytes(d+"r42-context-worker.json")),actual_allocation=expected,**FLAGS),"inner_worker_binding")
            need(j(i45)==dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],memory_head=s["head"],plan_digest=dig(p),inner_receipt_sha256=sha(read_bytes(i44)),actual_allocation=expected,**FLAGS),"outer_worker_binding")
            receipts[i45]=sha(read_bytes(i45))
    h=sha(read_bytes("r44-inner-audit.json"))
    expected_obs=dict(status="RAW_SCOPED_OBSERVATION",memory_head=s["head"],plan_digest=dig(p),inner_observation_sha256=raw["observation_sha256"],inner_audit_sha256=h,worker_receipts=receipts,pairs=raw["pairs"],semantic_members=424,boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],**FLAGS)
    need(j("r45-observation.json")==expected_obs,"observation")
    row=dict(source="R45_CAUSAL_SCOPED_PARENT_TRIAL",boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=mode,allocation=cfg,cycle=5,eligible_from=6,plan_digest=dig(p),evidence_sha256=sha(read_bytes("r45-observation.json")),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=raw["pairs"])
    e=dict(row=row,parent_head=s["head"],frozen_plan_digest=dig(p),inner_observation_sha256=raw["observation_sha256"],inner_audit_sha256=h,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    need(j("r45-event.json")==e,"event_exact")
    unique(history(packet,base,entries)+[row],[b["event"] for b in entries]+[e],base)
    n=node(parent=s["head"],event_digest=dig(e),cycle=5,eligible_from=6,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
    nxt=dict(s,cycle=6,events=[e],nodes=[n],head=n["head"],unique_runner_clusters=10)
    need(j("r45-checkpoint-next.json")==nxt,"checkpoint_exact")
    f=j("r45-next-plan.json");post=check_plan(o,f,packet,base,nxt)
    need(post["view_observations"]==[10,8] and f["views"][1]==p["views"][1],"pending_not_final")
    changed=[];retained=0
    for a,b in zip(p["views"][0]["contexts"],f["views"][0]["contexts"],strict=True):
        need((a["profile"],a["mode"],a["rho"])==(b["profile"],b["mode"],b["rho"]),"context_order")
        if (a["profile"],a["mode"])==(row["profile"],row["mode"]):
            need(b["runner_pass_counts"]==a["runner_pass_counts"]+[raw["pass_count"]],"one_cluster")
            changed.append(dict(rho=a["rho"],belief_before=a["belief"],belief_after=b["belief"],scores_before=a["scores"],scores_after=b["scores"],numerical_effect=(a["belief"]!=b["belief"] or a["scores"]!=b["scores"])))
        else:need(a==b,"noninterference");retained+=1
    need(len(changed)==3 and retained==9,"context_delta")
    refusals=dict(drop_history=True,duplicate_event=True,duplicate_sibling=True,false_certificate=True,false_final=True,same_cycle=True,wrong_parent=True)
    expected_result=dict(status="R45_CAUSAL_CYCLE5_COMPLETE",initial_memory_head=s["head"],new_memory_head=nxt["head"],event_digest=dig(e),actual_worker_trials=4,semantic_members=424,unique_runner_clusters=10,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",cycle5_executed=True,cycle6_plan_generated=True,cycle6_executed=False,raw_inner_observation_used_once=True,changed_contexts=changed,retained_contexts=retained,numerical_learning_effect=any(y["numerical_effect"] for y in changed),historical_refutation_retained=True,old_policy=p["selected"],future_policy=f["selected"],future_dispatch_supported=post["dispatch_supported"],refusals=refusals,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
    need(j("r45-result.json")==expected_result,"result_exact")
    # Do not synthesize or pretend to read a missing R45 receipt.
    # R45 checkpoint and next policy were compared exactly above.
    need(blob(read_bytes("r66_r17_r46_certified_sequential_learning.py"))=="315293cf7b119b1e2dba4b1b611c2f6ad3358561","nested_restore_source")
    need(j("r46-input.json")["run_id"]==OLD_RUN and x["run_id"]==OLD_RUN and x["current_identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER),"historical_nested_identity")
    outer=j("r46-restore.json")
    need(outer["status"]=="R46_SEPARATE_PROCESS_RESTORE_PASS" and outer["raw_observation_reaudited"] is True and outer["cycle"]==7 and outer["cycle7_executed"] is False,"outer_restore_present")
    return dict(run_id=x["run_id"],runner=row["runner"],boot=row["boot"],initial_head=s["head"],next_head=nxt["head"],initial_checkpoint_digest=dig(s),initial_plan_digest=dig(p),event_digest=dig(e),observation_sha256=row["evidence_sha256"],inner_observation_sha256=raw["observation_sha256"],pairs=raw["pairs"],pass_count=raw["pass_count"],initial=initial,future=post,context_models_checked=48,semantic_members=424,raw_workers=4,unique_runner_clusters=10,numerical_learning_effect=expected_result["numerical_learning_effect"],cycle6_executed=False,global_action="NO_CHANGE")

def evaluate(q,o,read_bytes,names,parents):
    def j(n):return json.loads(read_bytes(n))
    prior,e45,summaries=parents;packet,base,e44,_=prior
    x=j("r46-input.json");s=j("r46-checkpoint-start.json");p=j("r46-plan.json")
    need(x["packet"]==packet and x["base"]==base and x["entries44"]==e44 and x["entries45"]==e45 and x["historical_summaries"]==summaries,"parent_replay")
    need(s==joined(q,prior,e45)==j("r46-joined.json") and p==j("r46-joined-plan.json"),"independent_join")
    initial=check_plan(o,p,packet,base,s)
    need(initial["dispatch_supported"] and initial["view_observations"]==[12,11,10],"initial")
    historical_nested=x["run_id"]==OLD_RUN
    if historical_nested:
        raw=evaluate_historical_nested_r45(q,o,read_bytes,names,prior)
    else:
        need("r45-restore.json" in names,"live_inner_separate_process_receipt")
        raw=q.evaluate(o,read_bytes,names,prior)
    need(raw["raw_workers"]==4 and raw["semantic_members"]==424 and key(raw["initial"]["selection"])==key(p["selected"]) and raw["run_id"]==x["run_id"] and x["current_identity"]==dict(boot=raw["boot"],runner=raw["runner"]),"raw_native")
    mode=p["selected"]["mode"];cfg=p["selected"]["allocation"];receipts={}
    ip=j("r45-plan.json");need(ip["memory_head"]==JOIN45 and key(ip["selected"])==key(p["selected"]),"inner_scope")
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d="pair"+str(i)+"-"+arm+"/"+mode+"/";n=d+"r46-context-worker.json";inner=d+"r45-context-worker.json"
            allocation=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(j(n)==dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],memory_head=s["head"],plan_digest=dig(p),inner_receipt_sha256=sha(read_bytes(inner)),actual_allocation=allocation,**FLAGS),"outer_worker_binding");receipts[n]=sha(read_bytes(n))
    h=sha(read_bytes("r44-inner-audit.json"));ie=j("r45-event.json")
    need(ie["inner_observation_sha256"]==raw["inner_observation_sha256"] and ie["row"]["pairs"]==raw["pairs"],"inner_observation")
    obs=dict(status="RAW_SCOPED_OBSERVATION",memory_head=s["head"],plan_digest=dig(p),inner_observation_sha256=raw["inner_observation_sha256"],inner_audit_sha256=h,inner_R45_event_digest=dig(ie),worker_receipts=receipts,pairs=raw["pairs"],semantic_members=424,boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],**FLAGS)
    need(j("r46-observation.json")==obs,"observation")
    row=dict(source="R46_CAUSAL_SCOPED_PARENT_TRIAL",boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=mode,allocation=cfg,cycle=6,eligible_from=7,plan_digest=dig(p),evidence_sha256=sha(read_bytes("r46-observation.json")),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=raw["pairs"])
    e=dict(row=row,parent_head=s["head"],frozen_plan_digest=dig(p),inner_observation_sha256=raw["inner_observation_sha256"],inner_audit_sha256=h,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    need(j("r46-event.json")==e,"event")
    events=[b["event"] for b in e44]+[b["event"] for b in e45]+[e]
    rows=packet["rows"]+[b["row"] for b in base["branches"]]+[v["row"] for v in events]
    need(len(rows)==13,"cluster_count");q.unique(rows,events,base)
    n=node(parent=s["head"],event_digest=dig(e),cycle=6,eligible_from=7,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
    nxt=dict(s,cycle=7,events=[e],nodes=[n],head=n["head"],unique_runner_clusters=13)
    need(j("r46-checkpoint-next.json")==nxt,"checkpoint")
    f=j("r46-next-plan.json");post=check_plan(o,f,packet,base,nxt)
    need(post["view_observations"]==[13,11,10] and f["views"][1:]==p["views"][1:],"future_admission")
    changed=[];retained=0
    for a,b in zip(p["views"][0]["contexts"],f["views"][0]["contexts"],strict=True):
        need((a["profile"],a["mode"],a["rho"])==(b["profile"],b["mode"],b["rho"]),"context_order")
        if (a["profile"],a["mode"])==(row["profile"],mode):
            need(b["runner_pass_counts"]==a["runner_pass_counts"]+[raw["pass_count"]],"once_only")
            changed.append(dict(rho=a["rho"],belief_before=a["belief"],belief_after=b["belief"],scores_before=a["scores"],scores_after=b["scores"],numerical_effect=(a["belief"]!=b["belief"] or a["scores"]!=b["scores"])))
        else:need(a==b,"noninterference");retained+=1
    need(len(changed)==3 and retained==9,"context_delta")
    refusals=dict.fromkeys(("failed_receipt_promoted","dropped_sibling","duplicate_sibling","wrong_parent","same_cycle","false_final","duplicate_event","drop_history"),True)
    res=dict(status="R46_CAUSAL_CYCLE6_COMPLETE",initial_memory_head=s["head"],new_memory_head=nxt["head"],event_digest=dig(e),actual_worker_trials=4,semantic_members=424,unique_runner_clusters=13,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",cycle5_final_receipts_bound=True,cycle6_executed=True,cycle7_plan_generated=True,cycle7_executed=False,raw_inner_observation_used_once=True,changed_contexts=changed,retained_contexts=retained,numerical_learning_effect=any(v["numerical_effect"] for v in changed),historical_refutation_retained=True,failed_final_receipt_retained_not_certified=True,old_policy=p["selected"],future_policy=f["selected"],future_dispatch_supported=post["dispatch_supported"],refusals=refusals,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
    need(j("r46-result.json")==res,"result")
    need(j("r46-restore.json")==dict(status="R46_SEPARATE_PROCESS_RESTORE_PASS",initial_head=s["head"],next_head=nxt["head"],cycle=7,checkpoint_digest=dig(nxt),future_plan_digest=dig(f),raw_observation_reaudited=True,unique_runner_clusters=13,cycle7_executed=False,global_action="NO_CHANGE",**FLAGS),"restore")
    return dict(run_id=x["run_id"],runner=row["runner"],boot=row["boot"],initial_head=s["head"],next_head=nxt["head"],initial_checkpoint_digest=dig(s),initial_plan_digest=dig(p),event_digest=dig(e),observation_sha256=row["evidence_sha256"],inner_observation_sha256=raw["inner_observation_sha256"],pairs=raw["pairs"],pass_count=raw["pass_count"],initial=initial,future=post,context_models_checked=72,semantic_members=424,raw_workers=4,unique_runner_clusters=13,numerical_learning_effect=res["numerical_learning_effect"],cycle7_executed=False,global_action="NO_CHANGE",nested_R45_checkpoint_and_policy_rederived=True,inner_restore_scope="OUTER_R46_RESTORE_BOUND_HISTORICAL" if historical_nested else "ACTUAL_STANDALONE_R45_AND_OUTER_R46_RECEIPTS")
def historical(q,o,z,prior,out):
    pre=q.archive(z,2020345,619,OLD_ZIP,"ddf163ed620df148a8023e4303f8267a08efe0cb","R46_PREUPLOAD_PASS")
    fp=REPO/(OLD_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())=="47d04dfc69d7359e17fd23e23a3858179fffe37b" and fr["status"]=="R46_CAUSAL_CYCLE6_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["artifact_id"]=="16715110711" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="13ec7d6c627d792ded464556704b9e63c32f8453" and fr["evidence_tree"]=="ad5235e9395e10484a7cafe44ead05091ae0bbfa" and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is False,"sandbox_final_receipt")
    need(sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"sandbox_audit_hash");zip_binding(a,fr,pre,619)
    api=read(out/"49205418379-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:s=evaluate(q,o,f.read,f.namelist(),prior)
    need(s["run_id"]==OLD_RUN and s["runner"]==OLD_RUNNER and s["boot"]==OLD_BOOT and s["initial_head"]==JOIN46 and s["next_head"]=="924e133445f3b0a1428d4ee6c0517871f00352e35cc712360655eeefa918dbdd" and s["event_digest"]=="2e805a12bf995abf283d5c6ac469eaffe15bfaf2ec08f14115d587bc5990a435" and s["pass_count"]==1 and s["numerical_learning_effect"] is True,"sandbox_fixed_result")
    return s
def reaudit_failure(q,o,z,failed,parents,out):
    failed_run=49206727798;failed_head="bda0ebc4b1e5cccacd3faad7893caf4de8f30c5b"
    h="ff6d0e9e2444285eb5e5d9bed73317586b856a135f281631d6e491ff3a8e87e9"
    folder=DIR+"central-core-native-r66-r17-r46-certified-sequential-learning-independent-49206727798-1"
    commit="f42b05c95950b2df0da3c0c71a56b4c044e93fe1";tree="b12b9cceeb6c52c4480747dcf39a95f9e129d5f7"
    fp=REPO/(folder+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())=="eb14bc5996283f0c9267961079cee0a9a7345bce" and fr["status"]=="R46_CAUSAL_CYCLE6_INDEPENDENT_FAILURE" and fr["run_id"]==str(failed_run) and fr["tested_head"]==failed_head and fr["artifact_id"]=="16714788629" and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["independent_runner_certified"] is False and fr["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success"),"failed_final_receipt")
    need(blob(ap.read_bytes())=="46e461f0ca6762a1f492e7aa76c7cb8f12987336" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"failed_final_audit")
    api=read(out/"49206727798-run.json");need(api["id"]==failed_run and api["head_sha"]==failed_head and api["status"]=="completed" and api["conclusion"]=="failure","failed_api")
    need(failed.stat().st_size==114724 and sha(failed.read_bytes())==h,"failed_archive")
    with zipfile.ZipFile(failed) as f:
        names=f.namelist();rb=f.read("receipt.json");pre=json.loads(rb)
        need(len(names)==len(set(names))==64 and f.testzip() is None and blob(rb)=="beac6185eaeb788926c5e3946d40ef327d1869e7" and set(pre["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==v for n,v in pre["files"].items()),"failed_bytes")
        need(pre["status"]=="R46_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==dict(BIND="success",FEEDBACK="skipped",HISTORY="failure",INDEPENDENT="skipped",MEASURE="skipped",REPLAY="skipped",RESTORE="skipped") and pre["new_worker_trials"] is None and pre["run_id"]==str(failed_run) and pre["tested_head"]==failed_head and pre["runner"]==fr["runner"],"failed_scope")
        zip_binding(a,fr,pre,64)
        need("r46-event.json" not in names and "independent-result.json" not in names,"failed_no_training")
        old=f.read("r66_r17_r46_certified_sequential_learning_independent.py")
        need(blob(old)=="8ec4a213cacf797b3d56369452b3336ed02a6fde" and b'raw=q.evaluate(o,read_bytes,names,prior)' in old,"failed_source")
    prior,e45,summaries=parents
    with zipfile.ZipFile(z) as f:
        names=f.namelist()
        need("r45-restore.json" not in names and "r46-restore.json" in names,"historical_receipt_shape")
        try:q.evaluate(o,f.read,names,prior)
        except KeyError as exc:need("r45-restore.json" in str(exc),"exact_old_obstruction")
        else:need(False,"old_failure_not_reproduced")
        fixed=evaluate(q,o,f.read,names,parents)
        need(fixed["run_id"]==OLD_RUN and fixed["inner_restore_scope"]=="OUTER_R46_RESTORE_BOUND_HISTORICAL" and fixed["nested_R45_checkpoint_and_policy_rederived"] is True,"repaired_nested_evaluation")
        # Reproduce refusal of tampered actual outer receipt; no synthetic inner receipt.
        def altered(n):
            b=f.read(n)
            if n=="r46-restore.json":
                x=json.loads(b);x["checkpoint_digest"]="0"*64;return json.dumps(x).encode()
            return b
        try:evaluate(q,o,altered,names,parents)
        except ValueError:pass
        else:need(False,"tampered_outer_restore")
    return dict(status="R46_INDEPENDENT_R1_FAILURE_REAUDITED",failed_run=failed_run,failed_archive_sha256=h,failed_archive_members=64,failed_receipt_hashes=63,failed_ci_conclusion="failure",historical_failure_unchanged=True,old_missing_inner_receipt_reproduced=True,historical_nested_reconstruction_pass=True,actual_outer_restore_required=True,tampered_outer_restore_refused=True,historical_standalone_inner_receipt_present=False,synthetic_receipt_created=False,failed_trial_training_rows_added=0)

def run(op,z44a,z44b,z45a,z45b,z45c,z46,failed,out):
    q,fix,r44,o=oracles();prior=parents(q,fix,r44,o,z44a,z44b,z45a,z45b,z45c,out);old=historical(q,o,z46,prior,out)
    repair=reaudit_failure(q,o,z46,failed,prior,out)
    if op=="history":
        put(out/"r46-independent-r1-failure-reaudit.json",repair);put(out/"r46-independent-historical.json",old);return
    need(read(out/"r46-independent-r1-failure-reaudit.json")==repair,"repair_replay")
    need(op=="compare" and read(out/"r46-independent-historical.json")==old,"historical_replay")
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=evaluate(q,o,lambda n:(out/n).read_bytes(),names,prior)
    need(live["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["runner"]!=old["runner"] and live["boot"]!=old["boot"] and live["run_id"]!=old["run_id"],"independent_runner")
    need(all(old[k]==live[k] for k in ("initial_head","initial_checkpoint_digest","initial_plan_digest","initial")),"same_certified_start")
    need(all(old[k]!=live[k] for k in ("next_head","event_digest","observation_sha256","inner_observation_sha256")),"distinct_cycle6_siblings")
    need(old["inner_restore_scope"]=="OUTER_R46_RESTORE_BOUND_HISTORICAL" and live["inner_restore_scope"]=="ACTUAL_STANDALONE_R45_AND_OUTER_R46_RECEIPTS","restore_scope_separation")
    result=dict(status="R46_INDEPENDENT_CAUSAL_CYCLE6_PASS",historical_nested_restore_reaudited=True,live_inner_restore_receipt_observed=True,failed_independent_trial_reaudited=True,sandbox=old,fresh=live,independent_raw_oracle=True,independent_join_reconstructed=True,independent_checkpoint_rederived=True,context_models_checked=144,semantic_members_reaudited=848,prior_R45_context_models_reaudited=144,prior_R45_semantic_members_reaudited=1272,prior_R44_context_models_reaudited=96,prior_R44_semantic_members_reaudited=848,same_certified_start=True,cycle5_final_receipts_bound=True,successor_siblings_not_sequentially_merged=True,cycle6_executed=True,cycle7_executed=False,failed_final_receipt_retained_not_certified=True,sandbox_failed_margin_retained=True,all_local_margins_passed=False,fresh_local_margin_pass_count=live["pass_count"],global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
    put(out/"independent-result.json",result)
def final_gate(pre,irb,a,steps,scope):
    need(set(steps)=={"PERSIST","UPLOAD","FINALZIP"} and all(v=="success" for v in steps.values()),"final_steps")
    need(pre["status"]=="R46_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(("BIND","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT"),"success") and pre["new_worker_trials"]==4 and pre["independent_runner_certified"] is False,"preupload")
    for k in ("run_id","attempt","tested_head","runner","observed_main"):need(pre[k]==scope[k],"pre_scope:"+k)
    need(scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(irb),"persisted_result_hash")
    ir=json.loads(irb);old=ir["sandbox"];live=ir["fresh"]
    need(ir["status"]=="R46_INDEPENDENT_CAUSAL_CYCLE6_PASS" and ir["context_models_checked"]==144 and ir["semantic_members_reaudited"]==848 and ir["prior_R45_context_models_reaudited"]==144 and ir["prior_R45_semantic_members_reaudited"]==1272 and ir["prior_R44_context_models_reaudited"]==96 and ir["prior_R44_semantic_members_reaudited"]==848,"independent_counts")
    for k in ("independent_raw_oracle","independent_join_reconstructed","independent_checkpoint_rederived","same_certified_start","cycle5_final_receipts_bound","cycle6_executed","successor_siblings_not_sequentially_merged","failed_final_receipt_retained_not_certified","sandbox_failed_margin_retained"):need(ir[k] is True,"independent_flag:"+k)
    need(old["run_id"]==OLD_RUN and old["runner"]==OLD_RUNNER and old["boot"]==OLD_BOOT and old["pass_count"]==1 and str(live["run_id"])==scope["run_id"] and live["runner"]==scope["runner"] and live["boot"]!=OLD_BOOT and live["runner"]!=OLD_RUNNER and live["raw_workers"]==4 and old["initial_head"]==live["initial_head"]==JOIN46 and old["initial_plan_digest"]==live["initial_plan_digest"],"independent_scope")
    need(ir["cycle7_executed"] is False and ir["all_local_margins_passed"] is False and ir["global_action"]=="NO_CHANGE","research_only")
    need(ir["historical_nested_restore_reaudited"] is True and ir["live_inner_restore_receipt_observed"] is True and ir["failed_independent_trial_reaudited"] is True and old["inner_restore_scope"]=="OUTER_R46_RESTORE_BOUND_HISTORICAL" and live["inner_restore_scope"]=="ACTUAL_STANDALONE_R45_AND_OUTER_R46_RECEIPTS","restore_scope")
    for x in (pre,ir,a):
        for k in ("authority","adoption","performance_certified","production_activation","native_whole_cycle_executed"):need(x[k] is False,"authority:"+k)
    zip_binding(a,scope,pre,len(pre["files"])+1)
    return ir
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    pre=read(d/"receipt.json");ok=False;obstruction=None;irhash=None
    try:
        irb=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json")
        ir=final_gate(pre,irb,a,steps,scope)
        rp=d/"r46-independent-r1-failure-reaudit.json";rr=read(rp)
        need(pre["files"][rp.name]==sha(rp.read_bytes()) and rr["status"]=="R46_INDEPENDENT_R1_FAILURE_REAUDITED" and rr["synthetic_receipt_created"] is False and rr["failed_trial_training_rows_added"]==0,"failure_reattachment")
        inner=d/"r45-restore.json"
        need(pre["files"][inner.name]==sha(inner.read_bytes()),"actual_inner_restore_hash")
        # Check altered persisted result and archive identity do not pass.
        for label,b,aa in (("changed_result",irb+b" ",a),("changed_tree",irb,dict(a,git_subtree="0"*40)),("changed_zip",irb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,label)
        irhash=sha(irb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as exc:obstruction=str(exc)
    r=dict(status="R46_CAUSAL_CYCLE6_INDEPENDENT_PASS" if ok else "R46_CAUSAL_CYCLE6_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],zip_audit_legacy_label="R37_UPLOADED_ZIP_PASS",new_worker_trials=pre["new_worker_trials"],independent_runner_certified=ok,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,independent_result_sha256=irhash,final_gate_tamper_checks_passed=ok,nested_restore_repair=ok,failed_independent_run=49206727798,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()})
    put(f/"receipt.json",r)
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="final":final(Path(a[0]).resolve())
    else:run(op,*(Path(x).resolve() for x in a))
