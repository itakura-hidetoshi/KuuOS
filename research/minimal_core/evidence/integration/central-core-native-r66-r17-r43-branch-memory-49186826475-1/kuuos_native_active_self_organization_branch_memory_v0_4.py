"""R43: append-only union of audited sibling observations, not sequential replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Admission here is model evidence only; certificate provenance is bound by caller.
"""
import json,hashlib
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
BASE="dce47eaa8f6389be2f55f031c185887887db6ec2f5bf2602b7494292893f8db4"
STATUS=("OBSERVED_MAIN_GATE_FAILED","SANDBOX_PASS","INDEPENDENT_PASS")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
def need(ok,label):
    if not ok:raise ValueError("R43:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def hexid(x,n=64):return type(x) is str and len(x)==n and all(c in "0123456789abcdef" for c in x)
def validate_branch(packet,b,cycle):
    row=b["row"];cert=b["certificate"];node=b["branch_node"]
    need(cert["state"] in STATUS and cert["raw_semantics_reaudited"] is True and cert["numeric_oracle_reaudited"] is True,"admission")
    need(type(cert["run_id"]) is int and cert["run_id"]>0 and hexid(cert["zip_sha256"]) and hexid(cert["receipt_blob"],40) and hexid(cert["tested_head"],40) and hexid(cert["evidence_tree"],40),"certificate_binding")
    need(cert["state"]=="OBSERVED_MAIN_GATE_FAILED" and cert["ci_conclusion"]=="failure" and cert["main_gate_matches"] is False or cert["state"] in STATUS[1:] and cert["ci_conclusion"]=="success" and cert["main_gate_matches"] is True,"certificate_state")
    need(row["source"]=="R42_ACTUAL_SCOPED_PARENT_TRIAL" and row["profile"]=="COMPACT_TRIAL" and row["mode"]=="normal" and row["allocation"]==dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382),"fixed_sibling_scope")
    need(row["cycle"]==3 and row["eligible_from"]==4 and cycle>=4 and row["full_coverage"] is False and row["semantic_exact"] is True and row["resource_checks_passed"] is True,"future_scope")
    need(hexid(row["evidence_sha256"]) and hexid(row["plan_digest"]) and row["runner"]==cert["runner"] and row["boot"]==cert["boot"] and bool(row["boot"]),"identity")
    need(set(row["pairs"])=={"normal-1","normal-2"},"pair_scope")
    for v in row["pairs"].values():
        a,z=v["baseline_cpu_usec"],v["candidate_cpu_usec"]
        need(type(a) is int and type(z) is int and 0<a<=180000000 and 0<z<=180000000 and v["pass_margin"] is (100*z<=95*a),"raw_margin")
    n=dict(parent=BASE,row_digest=digest(row),eligible_from=4,scope="MODE_ONLY")
    need(node==dict(n,head=digest(n)),"original_branch")
    need(cert["observation_sha256"]==row["evidence_sha256"] and cert["branch_head"]==node["head"],"receipt_observation")
def checkpoint(packet,branches,cycle,c,prior=None):
    need(type(cycle) is int and cycle>=4 and type(branches) is list and packet["root"]==ROOT and packet["base_journal_head"]==BASE,"checkpoint_scope")
    rows=packet["rows"];j=c.journal(rows,2)
    need(len(rows)==4 and j["head"]==BASE,"base_history")
    boots={x["boot"] for x in rows};hashes={x["evidence_sha256"] for x in rows};runs=set();heads=set()
    ordered=sorted(branches,key=lambda x:x["certificate"]["run_id"])
    nodes=[];prev=BASE
    for b in ordered:
        validate_branch(packet,b,cycle)
        row=b["row"];cert=b["certificate"];head=b["branch_node"]["head"]
        need(row["boot"] not in boots and row["evidence_sha256"] not in hashes and cert["run_id"] not in runs and head not in heads,"duplicate_observation")
        boots.add(row["boot"]);hashes.add(row["evidence_sha256"]);runs.add(cert["run_id"]);heads.add(head)
        n=dict(previous_union_head=prev,original_branch_parent=BASE,original_branch_head=head,entry_digest=digest(b),run_id=cert["run_id"],admission="MODEL_EVIDENCE_ONLY",certificate_state=cert["state"])
        prev=digest(n);nodes.append(dict(n,head=prev))
    if prior is not None:
        # Recompute the entire previous checkpoint, rather than trust a head field.
        need(type(prior["cycle"]) is int and prior["cycle"]<=cycle and len(prior["branches"])<=len(ordered),"restore_domain")
        old=checkpoint(packet,prior["branches"],prior["cycle"],c)
        need(old==prior and ordered[:len(prior["branches"])]==prior["branches"] and nodes[:len(prior["nodes"])]==prior["nodes"],"restore_prefix")
    return dict(schema="r43-branch-checkpoint-v1",cycle=cycle,base_journal=j,base_packet_digest=digest(packet),branches=ordered,nodes=nodes,union_head=prev,unique_runner_clusters=len(boots),sibling_observations=len(ordered),sequential_native_cycles_executed=False,**FLAGS)
def project(packet,cp,c,r42,m):
    need(checkpoint(packet,cp["branches"],cp["cycle"],c)==cp,"checkpoint_rederived")
    views=[]
    for label,include in (("ALL_AUDITED_OBSERVATIONS",True),("R42_FINAL_PASS_ONLY",False)):
        admitted=[b["row"] for b in cp["branches"] if include or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        rows=packet["rows"]+admitted
        contexts=[]
        for profile in c.PROFILES:
            allocation=dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352) if profile=="R39_WIDE" else c.structure(packet["demand"]["peak_bytes"],packet["demand"]["peak_entries"])
            for mode in c.MODES:
                # Project before invoking R41; no fabricated unobserved pairs.
                local=[row for row in rows if row["profile"]==profile and row.get("mode",mode)==mode]
                contexts.extend(c.context(local,profile,mode,rho,m,allocation) for rho in (0.,.25,.5))
        opts,selected=r42.choose(contexts)
        views.append(dict(view=label,base_rows=4,admitted_R42_rows=len(admitted),contexts=contexts,options=opts,selected=selected,**FLAGS))
    keys=[(v["selected"]["action"],v["selected"]["profile"],v["selected"]["mode"],v["selected"]["allocation"]) for v in views]
    same=keys[0]==keys[1]
    selected=views[0]["selected"] if same else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    return dict(status="R43_BRANCH_MEMORY_PROJECTED",cycle=cp["cycle"],union_head=cp["union_head"],views=views,view_selection_agrees=same,selected=selected,global_action="NO_CHANGE",global_performance_gate_observed=False,model_calibrated=False,conditional_runner_independence_assumed_not_certified=True,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
