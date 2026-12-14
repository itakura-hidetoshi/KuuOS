"""R56 independent finite obstruction audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R56 candidate runtime imported. Maximality by direct inclusion,
obligation closure by reachable-state traversal. No grants or dispatch.
"""
import hashlib,importlib.util,itertools,json,os,sys,zipfile
from collections import Counter
from fractions import Fraction as Q
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r56-obstruction-directed-exploration-49262916309-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49262916309;OLD_HEAD="4e7cb0dbb8b2212530938fe8fb9b1f924ec5e255"
OLD_RUNNER="GitHub Actions 1000449678";OLD_BOOT="9782c200-4f3c-4359-bce9-b6d4dd03fa4f"
ZIP="03dbce01d680736b0d92689e8f497a81d1c034439d866a52b58b215ad7aa943b"
INPUT="9e0436aa13a40618d30960f5443a2e8dd6b6e18fdcee183907121be76143313c"
REPORT="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
PINPUT="e92ffcad5c9390886d653735b5648e8a3fbd623336be1216a27a0a7b5fcfcb73"
PREPORT="2a86f17b56080a3e43791dbceab7bfc172f7b74ef586046f3762ce4019649b01"
PIR="2c8907537ecf950630f8982be491c00513e991764ebdb8f46d223fd0dc754ae3"
FAILURE="206abf512843ac3346051b58cd313f9f006b01700fc1fefd8301994740346c17"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
RULES=("INTERVAL_DOMINANCE","ENVELOPE_MINIMAX","PAIRED_SCENARIO_MINIMAX","ALL_THREE_AGREE")
HOLD="HOLD_NO_CONDITIONAL_SELECTION"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT")
# Explicit fixed graph contract, independently encoded by predecessor masks.
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
KINDS=("EXTERNAL_SCOPE_AUTHORITY","EXTERNAL_SCOPE_AUTHORITY","EXTERNAL_SCOPE_AUTHORITY","CURRENT_OBSERVATION","CURRENT_OBSERVATION","RESOURCE_BOUND_EVIDENCE","CONDITIONAL_COMPUTATION","EXTERNAL_RESOURCE_AUTHORITY","EXTERNAL_REVIEW")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
def need(ok,label):
    if not ok:raise ValueError("R56-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def oracle():
    p=HERE.with_name("r66_r17_r55_objective_resource_eligibility_independent_r2.py")
    need(blob(p.read_bytes())=="ff2eab24ff534b1ff24c3a7bd3dc154e656cf236","oracle_pin")
    s=importlib.util.spec_from_file_location("r56_independent_a55",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def graph():
    bits=[1<<(8-i) for i in range(9)];masks=[sum(bits[j] for j in p) for p in PRE]
    need(all(all(j<i for j in p) for i,p in enumerate(PRE)),"acyclic")
    def nexts(mask):
        return [i for i,b in enumerate(bits) if not mask&b and mask&masks[i]==masks[i]]
    reached={0};work=[0];edges=0
    while work:
        mask=work.pop()
        for i in nexts(mask):
            nxt=mask|bits[i];edges+=1
            if nxt not in reached:reached.add(nxt);work.append(nxt)
    # Traverse reachable states first, then independently check every subset
    # against the direct closure predicate.
    for mask in range(512):
        closed=all(not mask&b or mask&masks[i]==masks[i] for i,b in enumerate(bits))
        need(closed==(mask in reached),"reachability_closure_equivalence")
    need(len(reached)==47 and {x for x in reached if x&bits[-1]}=={511},"review_ancestors")
    states=[dict(synthetic_completed=[name for i,name in enumerate(NAMES) if mask&bits[i]],next_evidence_obligations=[NAMES[i] for i in nexts(mask)],request_review_completed=bool(mask&bits[-1]),synthetic_only=True,execution_permission=False) for mask in sorted(reached)]
    tasks=[dict(id=n,kind=k,requires=[NAMES[j] for j in p]) for n,k,p in zip(NAMES,KINDS,PRE,strict=True)]
    return dict(tasks=tasks,synthetic_completion_subsets=512,causally_closed_subsets=47,rejected_nonclosed_subsets=465,closed_states=states,actual_completed=[],actual_frontier=[NAMES[i] for i in nexts(0)],actual_request_ready=False,actual_dispatch_allowed=False,scope="OBLIGATION_ORDER_ONLY_NO_AUTHENTICATION_OR_EXECUTION"),edges
def derive_preference(t):
    a=t["interval_dominance"];b=t["envelope_minimax_preference"];c=t["paired_scenario_minimax_preference"]
    need(a in (1,2,"HOLD_NO_INTERVAL_DOMINANCE") and b in (1,2,"HOLD_REGRET_BANDS_OVERLAP") and c in (1,2,"HOLD_REGRET_BANDS_OVERLAP"),"preference_domain")
    unanimous=next((n for n in (1,2) if [a,b,c]==[n]*3),HOLD)
    return dict(zip(RULES,(a,b,c,unanimous),strict=True))
def contained(a,b):
    return b[0]<=a[0] and a[1]<=b[1]
def maximal(candidates):
    # Direct pairwise strict-containment test, not the R56 sweep algorithm.
    return sorted(x for x in candidates if not any(x!=y and contained(x,y) for y in candidates))
def evaluate(inp,r,p):
    need(inp==dict(schema="r56-obstruction-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_independent_result_sha256=PIR,parent_failure_reaudit_sha256=FAILURE,parent_final_receipt_blobs=["aa92cfc68a222dc53b7fe09901c5dff7050f9140","b19767395f82104dbb7c175417b391a675c6557b"],prior_archive_count=39),"input")
    need(p["status"]=="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY" and p["memory_head"]==JOIN and p["checkpoint_digest"]==CHECKPOINT and p["cycle"]==9 and p["unique_runner_clusters"]==19 and p["cycle9_executed"] is False and p["objective_weight_authorized"] is False and p["total_cpu_budget_authorized"] is False and p["dependence_identified"] is False and p["stochastic_independence_certified"] is False and p["unrestricted_dependence_bounds_retained"] is True and p["new_native_workers"]==p["new_observation_clusters"]==0,"parent")
    actual=dict(tokens=dict.fromkeys(("current_evidence_scope","executor_qualification","objective_scope","resource_grant"),"MISSING"),status="HOLD_MISSING_QUALIFICATION",execution_permission=False)
    need(p["actual_gate_status"]==actual,"actual_gate")
    pts=tuple(Q(x) for x in p["weight_endpoints"])
    need(len(pts)==24 and tuple(sorted(set(pts)))==pts and pts[0]==0 and pts[-1]==1,"points")
    domain=[(l,h) for l in pts for h in pts if l<=h]
    parent_rows={(Q(x["lo"]),Q(x["hi"])):x for x in p["interval_results"]}
    need(len(p["interval_results"])==len(parent_rows)==len(domain)==300 and set(parent_rows)==set(domain),"domain")
    prefs={x:derive_preference(parent_rows[x]) for x in domain}
    u=Counter(t["ALL_THREE_AGREE"] for t in prefs.values());need(u=={1:49,2:45,HOLD:206},"unanimity")
    ref=[];ntotal=empty=0
    for box in domain:
        inside=[x for x in domain if contained(x,box)]
        groups=[]
        for rule,n in itertools.product(RULES,(1,2)):
            candidates=[x for x in inside if prefs[x][rule]==n]
            m=maximal(candidates)
            need(all(any(contained(x,y) for y in m) for x in candidates),"maximal_cover")
            ntotal+=len(m);empty+=int(not m)
            groups.append(dict(criterion=rule,clusters=n,maximal_subintervals=[dict(lo=str(a),hi=str(b)) for a,b in m],candidate_subinterval_count=len(candidates),conditional_on_external_refinement=True))
        ref.append(dict(lo=str(box[0]),hi=str(box[1]),current_preferences=prefs[box],refinement_alternatives=groups))
    need((ntotal,empty)==(1576,824) and r["refinement_results"]==ref,"refinements")
    full=ref[domain.index((Q(),Q(1)))]
    need(full["current_preferences"]==dict(INTERVAL_DOMINANCE="HOLD_NO_INTERVAL_DOMINANCE",ENVELOPE_MINIMAX=1,PAIRED_SCENARIO_MINIMAX=2,ALL_THREE_AGREE=HOLD),"full_uncertainty")
    need([x["maximal_subintervals"] for x in full["refinement_alternatives"] if x["criterion"]=="ALL_THREE_AGREE"]==[[dict(lo="0",hi="546365895649388267413188513622302/1060349491462130533795789212820417")],[dict(lo="154493516161320310763962392071115157639978303/164985610947067289632214886350664827413706963",hi="1")]],"unanimous_maximal_regions")
    budgets=("0","360","700","719","720","1439","1440");need(tuple(b["illustrative_total_worker_cpu_budget"] for b in p["budget_cases"])==budgets,"budgets")
    for b in p["budget_cases"]:
        B=Q(b["illustrative_total_worker_cpu_budget"]);need(b["grant_present"] is False and b["actual_total_feasibility"]=="NO_DATA" and b["worker_cpu_cap_reservation_candidates"]==[n for n in (1,2) if 4*n*180<=B],"reservation")
    rows=[];summaries=[];status_names=("CONDITIONAL_CANDIDATE_1","CONDITIONAL_CANDIDATE_2","HOLD_OBJECTIVE_SELECTION","HOLD_WORKER_RESERVATION")
    for B,rule in itertools.product(budgets,RULES):
        bucket=[]
        for l,h in domain:
            choice=prefs[l,h][rule]
            if choice not in (1,2):status=status_names[2]
            elif Q(B)<4*choice*180:status=status_names[3]
            else:status=status_names[choice-1]
            bucket.append(dict(lo=str(l),hi=str(h),criterion=rule,illustrative_worker_cpu_budget=B,preference=choice,conditional_status=status,execution_permission=False))
        counts=Counter(t["conditional_status"] for t in bucket)
        summaries.append(dict(criterion=rule,illustrative_worker_cpu_budget=B,counts={k:counts[k] for k in status_names}))
        rows+=bucket
    need(len(rows)==8400 and len(summaries)==28 and dig(rows)=="bb7d3ed0333476c5aca74c5e83f218c5c764471bba1b35e3a4aaeedd8c2afc0f","matrix_digest")
    g,edges=graph()
    empirical=dict(dependence_identified=False,unrestricted_dependence_bounds_retained=True,repair_requirement="NEW_IDENTIFYING_OBSERVATIONS_AND_VALIDATED_MODEL_SCOPE_NOT_IMPLIED_BY_CONDITIONAL_ACCEPTANCE",new_observation_authority=False)
    need(r==dict(schema="r56-obstruction-directed-exploration-v1",status="R56_CONDITIONAL_OBSTRUCTION_PLANNING",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),prior_archive_count=39,unique_runner_clusters=19,interval_count=300,criteria=list(RULES),refinement_scope="MAXIMAL_SUBINTERVALS_OF_FIXED_24_POINT_DOMAIN_NOT_ALL_REAL_INTERVALS",refinement_results=ref,refinement_group_count=2400,maximal_refinement_intervals=ntotal,empty_refinement_groups=empty,full_objective_uncertainty=full,conditional_matrix_count=len(rows),conditional_matrix_digest=dig(rows),conditional_matrix_summaries=summaries,resource_scope="ILLUSTRATIVE_WORKER_CPU_RESERVATION_NOT_TOTAL_COST_OR_GRANT",obligation_graph=g,empirical_obstruction=empirical,actual_gate_status=actual,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_EVIDENCE_OBLIGATIONS_UNDISCHARGED",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS),"report")
    return dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,intervals_checked=300,refinement_groups_checked=2400,maximal_refinements_checked=1576,empty_refinement_groups_checked=824,conditional_matrix_rows_checked=8400,conditional_matrix_digest=dig(rows),synthetic_graph_subsets_checked=512,reachable_closed_states=47,rejected_nonclosed_states=465,graph_transitions_checked=edges,unanimous_intervals=dict(single=49,double=45,hold=206),actual_frontier=g["actual_frontier"],actual_request_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def compare(z,out):
    a=oracle();pre=a.oracle().archive_oracle().archive(z,935624,193,ZIP,"f88ae93817e221f5846b22483af2205fb73cdf07")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="3c23b1ae73510992cdd7126316ea8fd5bdbf76b6" and blob(ap.read_bytes())=="1ab300b60ef6d0ca95e53d66d3a20f279b234aaa" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49262916309-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R56_OBSTRUCTION_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16738354781" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="080a6ac4c76f2a0a18617e6b0fee845efabd1868" and fr["evidence_tree"]=="910f1b7e2dba7a2e4b3816b445aa135ec2e48791" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R56_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==193 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49262916309-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r56-input.json");r=f.read("r56-normal.json");p=f.read("r55-normal.json");ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(r)==REPORT and sha(p)==PREPORT and sha(f.read("r55-input.json"))==PINPUT and sha(f.read("r55-independent-r1-failure-reaudit.json"))==FAILURE and r==f.read("r56-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        old=evaluate(json.loads(b),json.loads(r),json.loads(p))
    for name,bs in (("r56-input.json",b),("r56-normal.json",r),("r56-optimized.json",r),("r55-normal.json",p)):
        need((out/name).read_bytes()==bs,"exact_replay:"+name)
    need(sha((out/"r55-input.json").read_bytes())==PINPUT and sha((out/"r55-independent-r1-failure-reaudit.json").read_bytes())==FAILURE,"prior_input")
    inp=json.loads(b);report=json.loads(r);parent=json.loads(p)
    fresh=evaluate(inp,report,parent);need(old==fresh,"independent_agreement")
    for label in ("refinement","matrix","graph","authority","dependence"):
        bad=json.loads(r)
        if label=="refinement":bad["refinement_results"][0]["refinement_alternatives"][0]["candidate_subinterval_count"]+=1
        elif label=="matrix":bad["conditional_matrix_digest"]="0"*64
        elif label=="graph":bad["obligation_graph"]["closed_states"].pop()
        elif label=="authority":bad["execution_permission"]=True
        else:bad["dependence_identified"]=True
        try:evaluate(inp,bad,parent)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r56-independent-result.json",dict(status="R56_INDEPENDENT_OBSTRUCTION_PLANNING_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=40,intervals_checked=600,refinement_groups_checked=4800,maximal_refinements_checked=3152,empty_refinement_groups_checked=1648,conditional_matrix_rows_checked=16800,synthetic_graph_subsets_checked=1024,reachable_closed_states_checked=94,rejected_nonclosed_states_checked=930,independent_tamper_refusals=True,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r56-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R56_INDEPENDENT_OBSTRUCTION_PLANNING_PASS" and r.get("refinement_groups_checked")==4800 and r.get("conditional_matrix_rows_checked")==16800 and r.get("synthetic_graph_subsets_checked")==1024 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R56_INDEPENDENT_PREUPLOAD_PASS" if ok else "R56_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R56_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r56-independent-result.json"]==sha(rb) and pre["files"]["r56-input.json"]==INPUT and pre["files"]["r56-normal.json"]==pre["files"]["r56-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R56_INDEPENDENT_OBSTRUCTION_PLANNING_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==40 and r["intervals_checked"]==600 and r["refinement_groups_checked"]==4800 and r["maximal_refinements_checked"]==3152 and r["empty_refinement_groups_checked"]==1648 and r["conditional_matrix_rows_checked"]==16800 and r["synthetic_graph_subsets_checked"]==1024 and r["reachable_closed_states_checked"]==94 and r["rejected_nonclosed_states_checked"]==930 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["sandbox"],r["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and t["objective_weight_authorized"] is False and t["total_cpu_budget_authorized"] is False and t["dependence_identified"] is False and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==t["new_observation_clusters"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    f=r["fresh"];need(f["actual_frontier"]==["objective_spec","executor_binding","current_evidence_binding"] and f["actual_request_ready"] is f["actual_dispatch_allowed"] is False,"conditional_scope")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r56-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R56_OBSTRUCTION_INDEPENDENT_PASS" if ok else "R56_OBSTRUCTION_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
