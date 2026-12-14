"""R44 independent raw-observation, causal-checkpoint and policy oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The two actual successors are siblings, not a two-cycle sequential history.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
UNION="05fd2130f8ab05768b5448e0f1d7d47d89d000cc09b689167580badd3284e0b2"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
OLD_RUN="49189203166"
OLD_HEAD="85b8515b76545cf1a6920157152af37fc82accb3"
OLD_RUNNER="GitHub Actions 1000449576"
OLD_BOOT="b2ced642-676a-4c02-a682-6eb0711a441e"
OLD_ZIP="50d2043bb453b4186975f17b6b82db3c489a6ab77f948876d9fd907d96ba97db"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
def need(ok,label):
    if not ok:raise ValueError("R44-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def key(x):return (x["action"],x["profile"],x["mode"],x["allocation"])
def read(p):return json.loads(p.read_bytes())
def oracle():
    p=HERE.with_name("r66_r17_r42_r2_context_execution_independent.py")
    need(blob(p.read_bytes())=="e2d1576646c4972a83770fb987dbde023c3262cd","oracle_pin")
    s=importlib.util.spec_from_file_location("r44_independent_raw_oracle",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def check_plan(o,plan,packet,base,state):
    need(plan["schema"]=="r44-successor-plan-v1" and plan["cycle"]==state["cycle"] and plan["memory_head"]==state["head"] and plan["checkpoint_digest"]==dig(state) and plan["global_action"]=="NO_CHANGE" and plan["global_performance_gate_observed"] is False and plan["model_calibrated"] is False and plan["conditional_runner_independence_assumed_not_certified"] is True,"plan_boundary")
    need(plan["full_native_cycle"]==plan["full_resident_accounting"]=="NO_DATA","plan_scope")
    selected=[]
    need(len(plan["views"])==2,"views")
    for v,(label,include) in zip(plan["views"],(("ALL_RAW_AUDITED_MODEL_EVIDENCE",True),("R42_FINAL_PASS_ONLY_NO_NEW_PENDING",False)),strict=True):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if include or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        if include:rows += [e["row"] for e in state["events"]]
        need(v["view"]==label and v["observations"]==len(rows),"view_admission")
        selected.append(o.choices(v,rows))
        o.flags(v)
    agree=key(selected[0])==key(selected[1])
    expected=plan["views"][0]["selected"] if agree else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    need(plan["views_agree"] is agree and plan["selected"]==expected,"view_consensus")
    supported=agree and key(expected)==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382))
    need(plan["diagnostic_dispatch_supported"] is supported,"dispatch_scope")
    o.flags(plan)
    return dict(selection=expected,views_agree=agree,dispatch_supported=supported,view_observations=[v["observations"] for v in plan["views"]])
def evaluate(o,read_bytes,names):
    def j(n):return json.loads(read_bytes(n))
    x=j("r44-input.json");packet=x["packet"];base=x["base"];s=j("r44-checkpoint-start.json");p=j("r44-plan.json");e=j("r44-event.json");nxt=j("r44-checkpoint-next.json");future=j("r44-next-plan.json");res=j("r44-result.json");restore=j("r44-restore.json")
    r43=j("r43-replay.json");r43inp=j("r43-input.json")
    need(base==r43["checkpoint"] and packet==r43inp["packet"] and base["union_head"]==UNION and base["unique_runner_clusters"]==7 and base["cycle"]==4 and base["branches"]==r43inp["branches"] and x["base_replay_sha256"]==sha(read_bytes("r43-replay.json")),"base_binding")
    need([b["certificate"]["state"] for b in base["branches"]]==["OBSERVED_MAIN_GATE_FAILED","SANDBOX_PASS","INDEPENDENT_PASS"],"preserve_failure")
    expected=dict(schema="r44-sequential-checkpoint-v1",cycle=4,base_union=UNION,base_checkpoint_digest=dig(base),packet_digest=dig(packet),events=[],nodes=[],head=UNION,unique_runner_clusters=7,**FLAGS)
    need(s==expected,"initial_checkpoint")
    prior=check_plan(o,p,packet,base,s)
    need(prior["dispatch_supported"] is True and prior["view_observations"]==[7,6],"initial_policy")
    need([v["contexts"] for v in p["views"]]==[v["contexts"] for v in r43["policy"]["views"]] and key(p["selected"])==key(r43["policy"]["selected"]),"restored_base_policy")
    raw=o.evaluate(read_bytes,names);row=e["row"];ob=j("r44-observation.json")
    need(raw==j("r44-inner-audit.json") and raw["raw_workers"]==4 and raw["semantic_members"]==424 and key(raw["initial"])==key(p["selected"]),"raw_oracle")
    need(raw["boot"]==row["boot"]==x["current_identity"]["boot"] and raw["runner"]==row["runner"]==x["current_identity"]["runner"] and row["run_id"]==x["run_id"],"identity")
    historical=packet["rows"]+[b["row"] for b in base["branches"]]
    need(len({v["boot"] for v in historical})==7 and row["boot"] not in {v["boot"] for v in historical} and row["runner"] not in {b["row"]["runner"] for b in base["branches"]} and row["run_id"] not in {b["certificate"]["run_id"] for b in base["branches"]},"fresh_observation")
    receipts={}
    mode=p["selected"]["mode"];cfg=p["selected"]["allocation"]
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d="pair"+str(i)+"-"+arm+"/"+mode+"/";name=d+"r44-context-worker.json";b=read_bytes(name);w=json.loads(b)
            expected_allocation=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(w["status"]=="PASS" and w["mode"]==mode and w["arm"]==arm and w["profile"]==p["selected"]["profile"] and w["memory_head"]==UNION and w["plan_digest"]==dig(p) and w["inner_receipt_sha256"]==sha(read_bytes(d+"r42-context-worker.json")) and w["actual_allocation"]==expected_allocation,"worker_outer_binding")
            o.flags(w);receipts[name]=sha(b)
    expected_obs=dict(status="RAW_SCOPED_OBSERVATION",memory_head=UNION,plan_digest=dig(p),inner_observation_sha256=raw["observation_sha256"],inner_audit_sha256=sha(read_bytes("r44-inner-audit.json")),worker_receipts=receipts,pairs=raw["pairs"],semantic_members=424,boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],**FLAGS)
    need(ob==expected_obs,"outer_raw")
    expected_row=dict(source="R44_CAUSAL_SCOPED_PARENT_TRIAL",boot=raw["boot"],runner=raw["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=mode,allocation=cfg,cycle=4,eligible_from=5,plan_digest=dig(p),evidence_sha256=sha(read_bytes("r44-observation.json")),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=raw["pairs"])
    need(row==expected_row and row["evidence_sha256"]!=raw["observation_sha256"] and row["evidence_sha256"] not in {v["evidence_sha256"] for v in historical} and raw["observation_sha256"] not in {v["evidence_sha256"] for v in historical},"once_only")
    expected_event=dict(row=row,parent_head=UNION,frozen_plan_digest=dig(p),inner_observation_sha256=raw["observation_sha256"],inner_audit_sha256=sha(read_bytes("r44-inner-audit.json")),admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    need(e==expected_event,"event")
    node=dict(parent=UNION,event_digest=dig(e),cycle=4,eligible_from=5,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"]);head=dig(node)
    need(nxt==dict(s,cycle=5,events=[e],nodes=[dict(node,head=head)],head=head,unique_runner_clusters=8),"causal_checkpoint")
    post=check_plan(o,future,packet,base,nxt)
    need(post["view_observations"]==[8,6] and p["views"][1]["contexts"]==future["views"][1]["contexts"],"strict_projection")
    updated=retained=0
    for a,b in zip(p["views"][0]["contexts"],future["views"][0]["contexts"],strict=True):
        need((a["profile"],a["mode"],a["rho"])==(b["profile"],b["mode"],b["rho"]),"context_order")
        if (a["profile"],a["mode"])==(row["profile"],row["mode"]):
            need(b["runner_pass_counts"]==a["runner_pass_counts"]+[raw["pass_count"]],"new_cluster_once");updated+=1
        else:need(a==b,"noninterference");retained+=1
    need(updated==3 and retained==9,"context_count")
    need(res["status"]=="R44_CAUSAL_SUCCESSOR_COMPLETE" and res["initial_memory_head"]==UNION and res["new_memory_head"]==head and res["actual_worker_trials"]==4 and res["semantic_members"]==424 and res["unique_runner_clusters"]==8 and res["raw_inner_observation_used_once"] is True and res["inner_r42_result_is_not_a_separate_training_row"] is True and res["updated_contexts"]==3 and res["retained_contexts"]==9 and res["strict_view_retained_contexts"]==12 and res["old_policy"]==p["selected"] and res["future_policy"]==future["selected"] and res["future_views_agree"] is post["views_agree"] and res["future_dispatch_supported"] is post["dispatch_supported"] and res["event_digest"]==dig(e) and res["local_observation_final_certified"] is False and res["global_action"]=="NO_CHANGE","result")
    need(res["refusals"]==dict(dropped_history=True,duplicate=True,false_final=True,future_or_same_cycle=True,tampered_restore=True,wrong_parent=True),"refusals")
    expected_restore=dict(status="R44_SEPARATE_PROCESS_RESTORE_PASS",initial_head=UNION,next_head=head,cycle=5,checkpoint_digest=dig(nxt),future_plan_digest=dig(future),raw_observation_reaudited=True,unique_runner_clusters=8,local_observation_final_certified=False,global_action="NO_CHANGE",**FLAGS)
    need(restore==expected_restore,"restore")
    for a in (s,nxt,res,restore,ob):o.flags(a)
    return dict(run_id=x["run_id"],runner=row["runner"],boot=row["boot"],initial_head=UNION,next_head=head,initial_checkpoint_digest=dig(s),initial_plan_digest=dig(p),event_digest=dig(e),observation_sha256=row["evidence_sha256"],inner_observation_sha256=raw["observation_sha256"],pairs=raw["pairs"],pass_count=raw["pass_count"],initial=prior,future=post,context_models_checked=48,raw_workers=4,semantic_members=424,unique_runner_clusters=8,raw_observation_used_once=True,global_action="NO_CHANGE")
def historical(o,path):
    need(path.stat().st_size==1826338 and sha(path.read_bytes())==OLD_ZIP,"sandbox_zip")
    with zipfile.ZipFile(path) as z:
        names=z.namelist();need(len(names)==len(set(names))==546 and z.testzip() is None,"sandbox_members")
        rb=z.read("receipt.json");rec=json.loads(rb)
        need(blob(rb)=="47c3f705ce86e5b09275d8ff1babb1a786d9724c" and rec["run_id"]==OLD_RUN and rec["tested_head"]==OLD_HEAD and rec["observed_main"]==MAIN and rec["runner"]==OLD_RUNNER and rec["status"]=="R44_PREUPLOAD_PASS" and all(v=="success" for v in rec["steps"].values()),"sandbox_receipt")
        need(set(rec["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==v for n,v in rec["files"].items()),"sandbox_hashes")
        x=evaluate(o,z.read,names)
        need(str(x["run_id"])==OLD_RUN and x["runner"]==OLD_RUNNER and x["boot"]==OLD_BOOT and x["next_head"]=="c4d7ded80c34ef74ae2c7abf872a338cb5f38be0a7a66d2d0c930ae8713df398" and x["pass_count"]==2,"historical_identity")
        return x
def run(path,out):
    o=oracle();old=historical(o,path)
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=evaluate(o,lambda n:(out/n).read_bytes(),names)
    need(live["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["runner"]!=OLD_RUNNER and live["boot"]!=OLD_BOOT,"independent_runner")
    need(old["initial_checkpoint_digest"]==live["initial_checkpoint_digest"] and old["initial_plan_digest"]==live["initial_plan_digest"] and old["initial"]==live["initial"],"same_certified_start")
    need(old["event_digest"]!=live["event_digest"] and old["observation_sha256"]!=live["observation_sha256"] and old["inner_observation_sha256"]!=live["inner_observation_sha256"] and old["next_head"]!=live["next_head"],"distinct_siblings")
    result=dict(status="R44_INDEPENDENT_CAUSAL_SUCCESSOR_PASS",sandbox=old,fresh=live,independent_raw_oracle=True,independent_parent_loop_reproduced=True,independent_checkpoint_rederived=True,context_models_checked=96,semantic_members_reaudited=848,same_certified_start=True,successor_siblings_not_sequentially_merged=True,local_performance_margin_reproduced=live["pass_count"]==2,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",authority=False,adoption=False,performance_certified=False,production_activation=False)
    with (out/"independent-result.json").open("x") as f:json.dump(result,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
if __name__=="__main__":run(*(Path(x) for x in sys.argv[1:]))
