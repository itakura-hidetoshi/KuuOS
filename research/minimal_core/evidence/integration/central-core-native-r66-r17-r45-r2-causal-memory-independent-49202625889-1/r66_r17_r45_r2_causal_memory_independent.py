"""R45 R2 independent oracle: audited sibling join and real cycle-5 successor.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of the R45 candidate runtime or integration executor.
The two independently measured cycle-5 events are siblings, not cycles 5 and 6.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
DIR="research/minimal_core/evidence/integration/"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
UNION="05fd2130f8ab05768b5448e0f1d7d47d89d000cc09b689167580badd3284e0b2"
JOIN="c3c51ccf6d061aba9166c8c7a960d3e900ef7bedd2eadc871338e30a0761065e"
OLD_RUN=49194833667
OLD_HEAD="c4789371988e1275e757dbc2d0ff8c23e7e653f1"
OLD_RUNNER="GitHub Actions 1000449580"
OLD_BOOT="b560f5e0-0603-4247-9862-7e0cb98e6a28"
OLD_ZIP="b1a1bb09a6bc8a0a9858365919d0ed4db3be02d1b2f8a440e66d941bf55b3a7f"
OLD_DIR=DIR+"central-core-native-r66-r17-r45-r2-causal-memory-49194833667-1"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
PINS=(
 (49189203166,1826338,546,"50d2043bb453b4186975f17b6b82db3c489a6ab77f948876d9fd907d96ba97db","ee9d69c790db528c27f74cad2028f0c60ac8db81","47c3f705ce86e5b09275d8ff1babb1a786d9724c","R44_PREUPLOAD_PASS","R44_SEQUENTIAL_MEMORY_SANDBOX_PASS","central-core-native-r66-r17-r44-sequential-memory-49189203166-1"),
 (49190619479,1837253,551,"2e1e5f7b5f2526785ed7395040351994a8eec1f9292221ed2861eb98bd6c2fe8","61169fc9f3f21389d1db78424cd7b2ac347df059","67c4478fea9c90128895e11d4a55ad3bc7010b6b","R44_INDEPENDENT_PREUPLOAD_PASS","R44_SEQUENTIAL_MEMORY_INDEPENDENT_PASS","central-core-native-r66-r17-r44-sequential-memory-independent-49190619479-1"))
def need(ok,label):
    if not ok:raise ValueError("R45-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def key(s):return (s["action"],s["profile"],s["mode"],s["allocation"])
def load_oracle():
    p=HERE.with_name("r66_r17_r44_sequential_memory_independent.py")
    need(blob(p.read_bytes())=="611723cc4143340ec0eb3736826c202ac9ab2cda","R44_oracle_pin")
    spec=importlib.util.spec_from_file_location("r45_independent_r44_oracle",p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    return m,m.oracle()
def archive(z,size,count,h,rc_blob,status):
    need(z.stat().st_size==size and sha(z.read_bytes())==h,"archive_digest")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();rb=f.read("receipt.json");rc=json.loads(rb)
        need(len(names)==len(set(names))==count and f.testzip() is None and blob(rb)==rc_blob and rc["status"]==status,"archive_members")
        need(set(rc["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==s for n,s in rc["files"].items()),"receipt_hashes")
        need(all(v=="success" for v in rc["steps"].values()) and rc["new_worker_trials"]==4 and rc["observed_main"]==MAIN,"receipt_scope")
    return rc
def parents(r44,o,z1,z2):
    entries=[];summaries=[];packet=None;base=None
    for idx,(z,pin) in enumerate(zip((z1,z2),PINS,strict=True)):
        run,size,count,h,rb,pre,prestatus,st,folder=pin
        rc=archive(z,size,count,h,pre,prestatus)
        fp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(fp)
        need(blob(fp.read_bytes())==rb and fr["run_id"]==str(run)==rc["run_id"] and fr["status"]==st and fr["artifact_digest"]==h and fr["tested_head"]==rc["tested_head"] and fr["runner"]==rc["runner"] and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is (idx==1),"parent_receipt")
        with zipfile.ZipFile(z) as f:
            s=r44.evaluate(o,f.read,f.namelist());e=json.loads(f.read("r44-event.json"));x=json.loads(f.read("r44-input.json"))
            need(s["run_id"]==run and s["event_digest"]==dig(e) and s["runner"]==fr["runner"],"parent_raw")
            if idx==0:packet=x["packet"];base=x["base"]
            else:
                need(x["packet"]==packet and x["base"]==base,"same_R43_base")
                ir=json.loads(f.read("independent-result.json"))
                need(blob(f.read("independent-result.json"))=="9ec06f3cad39f0fa34807a2ebeee630ee8232153" and ir["sandbox"]==summaries[0] and ir["fresh"]==s and ir["local_performance_margin_reproduced"] is False,"parent_refutation")
            entries.append(dict(event=e,certificate=dict(run_id=run,event_digest=s["event_digest"],branch_head=s["next_head"],receipt_blob=rb,zip_sha256=h,status=st,raw_oracle_reaudited=True)))
            summaries.append(s)
    need([s["pass_count"] for s in summaries]==[2,1] and summaries[0]["initial_plan_digest"]==summaries[1]["initial_plan_digest"],"retained_contrast")
    return packet,base,entries,summaries
def node(**kw):return dict(kw,head=dig(kw))
def joined(packet,base,entries):
    need(packet["root"]==ROOT and base["union_head"]==UNION and base["cycle"]==4 and base["unique_runner_clusters"]==7,"base")
    need([e["event"]["row"]["run_id"] for e in entries]==[49189203166,49190619479],"canonical_siblings")
    certnodes=[]
    for b in entries:
        e,c=b["event"],b["certificate"]
        need(e["parent_head"]==UNION and e["row"]["cycle"]==4 and e["row"]["eligible_from"]==5 and e["final_ci_certified"] is False and e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and c["event_digest"]==dig(e),"certificate_not_rewrite")
        bn=node(parent=UNION,event_digest=dig(e),cycle=4,eligible_from=5,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
        need(bn["head"]==c["branch_head"],"branch_head")
        certnodes.append(node(parent=bn["head"],event_digest=dig(e),certificate_digest=dig(c),eligible_from=5,scope="OBSERVATION_FINAL_RECEIPT_ONLY"))
    j=node(parents=[c["head"] for c in certnodes],base_union=UNION,cycle=5,scope="CERTIFIED_SIBLING_JOIN",event_digests=[dig(b["event"]) for b in entries])
    need(j["head"]==JOIN,"join_digest")
    return dict(schema="r45-causal-checkpoint-v1",cycle=5,base_union=UNION,packet_digest=dig(packet),base_checkpoint_digest=dig(base),entries=entries,certificate_nodes=certnodes,join_node=j,events=[],nodes=[],head=j["head"],unique_runner_clusters=9,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",**FLAGS)
def history(packet,base,entries):
    return packet["rows"]+[b["row"] for b in base["branches"]]+[b["event"]["row"] for b in entries]
def unique(rows,events,base):
    names=[r["runner"] for r in rows if r.get("runner") is not None]
    runs=[b["certificate"]["run_id"] for b in base["branches"]]+[e["row"]["run_id"] for e in events]
    hs={r["evidence_sha256"] for r in rows};inner=[e["inner_observation_sha256"] for e in events]
    need(len({r["boot"] for r in rows})==len(hs)==len(rows) and len(set(names))==len(names) and len(set(runs))==len(runs) and len(set(inner))==len(inner) and not hs.intersection(inner),"unique_observation")
def check_plan(o,p,packet,base,s):
    need(p["schema"]=="r45-successor-plan-v1" and p["cycle"]==s["cycle"] and p["memory_head"]==s["head"] and p["checkpoint_digest"]==dig(s) and p["global_action"]=="NO_CHANGE" and p["global_performance_gate_observed"] is False and p["model_calibrated"] is False and p["conditional_runner_independence_assumed_not_certified"] is True and p["full_native_cycle"]==p["full_resident_accounting"]=="NO_DATA","plan_scope")
    o.flags(p);choices=[]
    need(len(p["views"])==2,"two_views")
    for v,raw,label in zip(p["views"],(True,False),("ALL_RAW_AUDITED_MODEL_EVIDENCE","FINAL_PASS_ONLY_NO_NEW_PENDING"),strict=True):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if raw or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]+[b["event"]["row"] for b in s["entries"]]
        if raw:rows += [e["row"] for e in s["events"]]
        need(all(r["eligible_from"]<=s["cycle"] for r in rows) and v["view"]==label and v["observations"]==len(rows),"view_admission")
        choices.append(o.choices(v,rows));o.flags(v)
    agree=key(choices[0])==key(choices[1])
    expected=p["views"][0]["selected"] if agree else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    need(p["views_agree"] is agree and p["selected"]==expected,"view_consensus")
    support=agree and key(expected)==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382))
    need(p["diagnostic_dispatch_supported"] is support,"dispatch")
    return dict(selection=expected,views_agree=agree,dispatch_supported=support,view_observations=[v["observations"] for v in p["views"]])
def evaluate(o,read_bytes,names,prior):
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
    need(j("r45-restore.json")==dict(status="R45_SEPARATE_PROCESS_RESTORE_PASS",initial_head=s["head"],next_head=nxt["head"],cycle=6,checkpoint_digest=dig(nxt),future_plan_digest=dig(f),raw_observation_reaudited=True,unique_runner_clusters=10,cycle6_executed=False,global_action="NO_CHANGE",**FLAGS),"restore_exact")
    return dict(run_id=x["run_id"],runner=row["runner"],boot=row["boot"],initial_head=s["head"],next_head=nxt["head"],initial_checkpoint_digest=dig(s),initial_plan_digest=dig(p),event_digest=dig(e),observation_sha256=row["evidence_sha256"],inner_observation_sha256=raw["observation_sha256"],pairs=raw["pairs"],pass_count=raw["pass_count"],initial=initial,future=post,context_models_checked=48,semantic_members=424,raw_workers=4,unique_runner_clusters=10,numerical_learning_effect=expected_result["numerical_learning_effect"],cycle6_executed=False,global_action="NO_CHANGE")
def historical(o,path,prior,out):
    fp=REPO/(OLD_DIR+"-final-audit/receipt.json");fr=read(fp)
    rc=archive(path,1913232,583,OLD_ZIP,"8f666658db9649072f19d8afcdda65d09d7f336a","R45_R2_PREUPLOAD_PASS")
    need(blob(fp.read_bytes())=="6e3cefeeff7dc2b64035e17e6f40238ac4624cd8" and fr["status"]=="R45_R2_CAUSAL_CYCLE5_SANDBOX_PASS" and fr["run_id"]==rc["run_id"]==str(OLD_RUN) and fr["tested_head"]==rc["tested_head"]==OLD_HEAD and fr["runner"]==rc["runner"]==OLD_RUNNER and fr["artifact_id"]=="16710371914" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="02f4d2a3938ba0ab35bea1e9ad0b8211955a66d2" and fr["evidence_tree"]=="1719f15f86ba41430ed9864c5ca6a1a4d8fb39c0" and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is False,"R45_final_receipt")
    api=read(out/"49194833667-run.json")
    need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","R45_run_api")
    with zipfile.ZipFile(path) as z:s=evaluate(o,z.read,z.namelist(),prior)
    need(s["run_id"]==OLD_RUN and s["runner"]==OLD_RUNNER and s["boot"]==OLD_BOOT and s["initial_head"]==JOIN and s["next_head"]=="44768a07fcd63dde8c1d73a17d0bb46b3feac5ed52e3fe4fb58a2f7c20208a57" and s["pass_count"]==0 and s["numerical_learning_effect"] is True,"historical_pin")
    return s
def run(op,z1,z2,z3,out):
    r44,o=load_oracle();prior=parents(r44,o,z1,z2);old=historical(o,z3,prior,out)
    if op=="history":
        put(out/"r45-independent-historical.json",old);return
    need(op=="compare" and read(out/"r45-independent-historical.json")==old,"historical_recheck")
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=evaluate(o,lambda n:(out/n).read_bytes(),names,prior)
    need(live["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["runner"]!=old["runner"] and live["boot"]!=old["boot"] and live["run_id"]!=old["run_id"],"independent_runner")
    need(all(old[k]==live[k] for k in ("initial_head","initial_checkpoint_digest","initial_plan_digest","initial")),"same_certified_start")
    need(all(old[k]!=live[k] for k in ("next_head","event_digest","observation_sha256","inner_observation_sha256")),"distinct_siblings")
    result=dict(status="R45_R2_INDEPENDENT_CAUSAL_CYCLE5_PASS",sandbox=old,fresh=live,independent_raw_oracle=True,independent_join_reconstructed=True,independent_checkpoint_rederived=True,context_models_checked=96,semantic_members_reaudited=848,prior_R44_context_models_reaudited=96,prior_R44_semantic_members_reaudited=848,same_certified_start=True,successor_siblings_not_sequentially_merged=True,cycle6_executed=False,sandbox_failed_margin_retained=True,all_local_margins_passed=False,fresh_local_margin_pass_count=live["pass_count"],global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
    put(out/"independent-result.json",result)
if __name__=="__main__":run(sys.argv[1],*(Path(x).resolve() for x in sys.argv[2:]))
