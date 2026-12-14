"""R56: obstruction-directed research planning on certified R55 finite scope.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Refinement is conditional on separately supplied objective evidence, never
an instruction to manufacture preferences. Resource examples are not grants.
A dependency DAG describes evidence obligations, not a dispatch mechanism.
"""
import hashlib,itertools,json
from fractions import Fraction as Q
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
RULES=("INTERVAL_DOMINANCE","ENVELOPE_MINIMAX","PAIRED_SCENARIO_MINIMAX","ALL_THREE_AGREE")
HOLD="HOLD_NO_CONDITIONAL_SELECTION"
# All requirements are scoped to a particular proposed conditional diagnostic.
# They are not certifications of the stochastic model or authorizations to act.
TASKS=(
 ("objective_spec","EXTERNAL_SCOPE_AUTHORITY",()),
 ("criterion_spec","EXTERNAL_SCOPE_AUTHORITY",("objective_spec",)),
 ("conditional_model_scope","EXTERNAL_SCOPE_AUTHORITY",("objective_spec",)),
 ("executor_binding","CURRENT_OBSERVATION",()),
 ("current_evidence_binding","CURRENT_OBSERVATION",()),
 ("total_resource_bound","RESOURCE_BOUND_EVIDENCE",("executor_binding",)),
 ("objective_recheck","CONDITIONAL_COMPUTATION",("objective_spec","criterion_spec","conditional_model_scope")),
 ("resource_grant","EXTERNAL_RESOURCE_AUTHORITY",("objective_spec","total_resource_bound")),
 ("request_review","EXTERNAL_REVIEW",("objective_recheck","resource_grant","executor_binding","current_evidence_binding")),
)
def need(ok,label):
    if not ok:raise ValueError("R56-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def preference(row):
    a,b,c=(row[k] for k in ("interval_dominance","envelope_minimax_preference","paired_scenario_minimax_preference"))
    need(a in (1,2,"HOLD_NO_INTERVAL_DOMINANCE") and b in (1,2,"HOLD_REGRET_BANDS_OVERLAP") and c in (1,2,"HOLD_REGRET_BANDS_OVERLAP"),"selector_domain")
    d=(a if a==b==c and a in (1,2) else HOLD)
    return dict(zip(RULES,(a,b,c,d),strict=True))
def maximal_subintervals(candidates):
    # Sort by increasing left endpoint and decreasing right endpoint.
    # Only intervals with a new greatest right endpoint can be maximal.
    result=[];right=-1
    for lo,hi in sorted(candidates,key=lambda t:(t[0],-t[1])):
        if hi>right:result.append((lo,hi));right=hi
    need(all(any(a<=l<=h<=b for a,b in result) for l,h in candidates),"refinement_cover")
    need(all(not (a<=l and h<=b) for l,h in result for a,b in result if (a,b)!=(l,h)),"refinement_antichain")
    return result
def task_graph():
    names=[t[0] for t in TASKS];pre={t[0]:set(t[2]) for t in TASKS}
    need(len(names)==len(set(names))==9 and all(pre[t]<=set(names[:i]) for i,t in enumerate(names)),"topological_graph")
    downsets=[];blocked=0
    for bits in itertools.product((False,True),repeat=len(names)):
        done={t for t,b in zip(names,bits,strict=True) if b}
        if any(not pre[t]<=done for t in done):blocked+=1;continue
        frontier=[t for t in names if t not in done and pre[t]<=done]
        need(bool(frontier) or len(done)==len(names),"frontier")
        downsets.append(dict(synthetic_completed=[t for t in names if t in done],next_evidence_obligations=frontier,request_review_completed="request_review" in done,synthetic_only=True,execution_permission=False))
    # A complete request-review path necessarily contains every ancestor,
    # and conditional computation cannot produce an external grant.
    need(sum(t["request_review_completed"] for t in downsets)==1 and downsets[-1]["synthetic_completed"]==names,"review_closure")
    return dict(tasks=[dict(id=t,kind=k,requires=list(ps)) for t,k,ps in TASKS],synthetic_completion_subsets=2**len(names),causally_closed_subsets=len(downsets),rejected_nonclosed_subsets=blocked,closed_states=downsets,actual_completed=[],actual_frontier=[t for t in names if not pre[t]],actual_request_ready=False,actual_dispatch_allowed=False,scope="OBLIGATION_ORDER_ONLY_NO_AUTHENTICATION_OR_EXECUTION")
def evaluate(inp,r):
    need(inp["schema"]=="r56-obstruction-input-v1" and inp["memory_head"]==r["memory_head"]==JOIN and inp["checkpoint_digest"]==r["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r) and inp["prior_archive_count"]==39,"fixed_parent")
    need(r["status"]=="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY" and r["unique_runner_clusters"]==19 and r["cycle"]==9 and r["cycle9_executed"] is False and r["objective_weight_authorized"] is False and r["total_cpu_budget_authorized"] is False and r["dependence_identified"] is False and r["stochastic_independence_certified"] is False and r["unrestricted_dependence_bounds_retained"] is True and r["new_native_workers"]==r["new_observation_clusters"]==0,"parent_scope")
    need(r["actual_gate_status"]==dict(tokens=dict.fromkeys(("current_evidence_scope","executor_qualification","objective_scope","resource_grant"),"MISSING"),status="HOLD_MISSING_QUALIFICATION",execution_permission=False),"actual_qualification")
    pts=tuple(Q(x) for x in r["weight_endpoints"]);need(len(pts)==24 and pts==tuple(sorted(set(pts))) and pts[0]==0 and pts[-1]==1,"endpoint_domain")
    pos={str(x):i for i,x in enumerate(pts)};rows=r["interval_results"];domain=list(itertools.combinations_with_replacement(range(len(pts)),2))
    need(len(rows)==len(domain)==300,"interval_domain")
    choices={};descs={}
    for key,row in zip(domain,rows,strict=True):
        need((pos[row["lo"]],pos[row["hi"]])==key,"ordered_interval")
        choices[key]=preference(row);descs[key]=row
    byrule={rule:{n:[key for key in domain if choices[key][rule]==n] for n in (1,2)} for rule in RULES}
    ref=[];ref_total=0;no_ref=0
    for l,h in domain:
        groups=[]
        for rule in RULES:
            for n in (1,2):
                cand=[(a,b) for a,b in byrule[rule][n] if l<=a<=b<=h]
                maximal=maximal_subintervals(cand)
                ref_total+=len(maximal);no_ref+=int(not maximal)
                groups.append(dict(criterion=rule,clusters=n,maximal_subintervals=[dict(lo=str(pts[a]),hi=str(pts[b])) for a,b in maximal],candidate_subinterval_count=len(cand),conditional_on_external_refinement=True))
        ref.append(dict(lo=str(pts[l]),hi=str(pts[h]),current_preferences=choices[l,h],refinement_alternatives=groups))
    full=ref[domain.index((0,len(pts)-1))]
    need(full["current_preferences"]==dict(INTERVAL_DOMINANCE="HOLD_NO_INTERVAL_DOMINANCE",ENVELOPE_MINIMAX=1,PAIRED_SCENARIO_MINIMAX=2,ALL_THREE_AGREE=HOLD),"full_uncertainty")
    budgets=r["budget_cases"];need([b["illustrative_total_worker_cpu_budget"] for b in budgets]==["0","360","700","719","720","1439","1440"] and all(b["grant_present"] is False and b["actual_total_feasibility"]=="NO_DATA" for b in budgets),"budget_domain")
    summaries=[];matrix=[]
    for b in budgets:
        B=b["illustrative_total_worker_cpu_budget"];reserved=b["worker_cpu_cap_reservation_candidates"]
        need(reserved==[n for n in (1,2) if Q(B)>=720*n],"reservation")
        for rule in RULES:
            counts=dict(CONDITIONAL_CANDIDATE_1=0,CONDITIONAL_CANDIDATE_2=0,HOLD_OBJECTIVE_SELECTION=0,HOLD_WORKER_RESERVATION=0)
            for key in domain:
                choice=choices[key][rule]
                status=("HOLD_OBJECTIVE_SELECTION" if choice not in (1,2) else "CONDITIONAL_CANDIDATE_"+str(choice) if choice in reserved else "HOLD_WORKER_RESERVATION")
                counts[status]+=1
                matrix.append(dict(lo=str(pts[key[0]]),hi=str(pts[key[1]]),criterion=rule,illustrative_worker_cpu_budget=B,preference=choice,conditional_status=status,execution_permission=False))
            need(sum(counts.values())==300,"conditional_matrix")
            summaries.append(dict(criterion=rule,illustrative_worker_cpu_budget=B,counts=counts))
    need(len(matrix)==8400 and len(summaries)==28,"matrix_domain")
    # The dependency evidence is deliberately not declared complete. Its
    # non-identification is not repaired by choosing a conditional research law.
    empirical=dict(dependence_identified=False,unrestricted_dependence_bounds_retained=True,repair_requirement="NEW_IDENTIFYING_OBSERVATIONS_AND_VALIDATED_MODEL_SCOPE_NOT_IMPLIED_BY_CONDITIONAL_ACCEPTANCE",new_observation_authority=False)
    graph=task_graph()
    return dict(schema="r56-obstruction-directed-exploration-v1",status="R56_CONDITIONAL_OBSTRUCTION_PLANNING",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),prior_archive_count=39,unique_runner_clusters=19,interval_count=300,criteria=list(RULES),refinement_scope="MAXIMAL_SUBINTERVALS_OF_FIXED_24_POINT_DOMAIN_NOT_ALL_REAL_INTERVALS",refinement_results=ref,refinement_group_count=2400,maximal_refinement_intervals=ref_total,empty_refinement_groups=no_ref,full_objective_uncertainty=full,conditional_matrix_count=len(matrix),conditional_matrix_digest=dig(matrix),conditional_matrix_summaries=summaries,resource_scope="ILLUSTRATIVE_WORKER_CPU_RESERVATION_NOT_TOTAL_COST_OR_GRANT",obligation_graph=graph,empirical_obstruction=empirical,actual_gate_status=r["actual_gate_status"],objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_EVIDENCE_OBLIGATIONS_UNDISCHARGED",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
