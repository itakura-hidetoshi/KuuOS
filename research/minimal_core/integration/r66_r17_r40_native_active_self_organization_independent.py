"""Independent numerical and receipt oracle for R40.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No controller import; the Native replay remains separately bound to the fixed root.
"""
import hashlib,json,math,os,sys,zipfile
from pathlib import Path
OLD_BOOT="f8778f0d-a0f2-4b2c-ac39-4cfab210d058"
OLD_RUNNER="GitHub Actions 1000449520"
OLD_HEAD="c9340bdf6495e9bed2025ac95abdc33fa7de6ab5"
OLD_RUN="49172918151"
ZIP_SHA="aa0739fbfe81ebb095750ef8541f68fcbd4f6128513c28d9fbde07dc198b9863"
NAMES={"normal-1","normal-2","optimized-1","optimized-2"}
BASE={"digest_mib":0,"digest_entries":0,"shared_mib":36,"shared_entries":384}
COMPACT={"digest_mib":2,"digest_entries":2,"shared_mib":34,"shared_entries":382}
PROTECTED={"total_mib":64,"total_entries":512,"group_mib":8,"group_entries":64,"other_mib":20,"other_entries":64,"worker_cpu_usec":175000000,"monitor_cpu_usec":5000000,"wall_ns":240000000000,"headroom_cpu_usec":135000000,"checks_preserved":1,"margin_percent":5}
FALSE=("authority","execution_permission","production_activation","adoption","performance_certified","native_whole_cycle_executed","active_now","current_main_certified","current_reads_skipped","qualification_results_cached")
def need(ok,label):
    if not ok:raise ValueError("R40-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def canonical(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def near(a,b):
    return math.isfinite(a) and math.isfinite(b) and math.isclose(a,b,rel_tol=0,abs_tol=1e-10)
def put(p,v):
    with p.open("x") as f:json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def flags(x):
    need(all(x[k] is False for k in FALSE) and x["future_only"] is True,"authority_boundary")
def margin(p):
    need(set(p)==NAMES,"four_conditions")
    for x in p.values():
        a,b=x["baseline_cpu_usec"],x["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000,"cpu")
        need(x["pass_margin"] is (100*b<=95*a),"margin")
    return all(x["pass_margin"] for x in p.values())
def expected(history,cycle,plan):
    odds=1.;costs=[];seen=set()
    need(len(history)==cycle+1 and cycle in (1,2),"history_length")
    for h,u in zip(history,plan["belief_updates"],strict=True):
        need(h["boot"] not in seen and h["cycle"]<h["eligible_from"]<=cycle,"future_or_duplicate")
        seen.add(h["boot"]);before=odds/(1+odds);ok=margin(h["pairs"])
        odds*=4 if ok else .25
        q=odds/(1+odds)
        need(u["source"]==h["source"] and u["evidence_sha256"]==h["evidence_sha256"] and u["pass_all"] is ok and u["eligible_from"]==h["eligible_from"],"update_binding")
        need(all(near(a,b) for a,b in zip(u["prior"],(before,1-before),strict=True)) and all(near(a,b) for a,b in zip(u["posterior"],(q,1-q),strict=True)),"bayes_update")
        costs.append(sum(v["baseline_cpu_usec"]+v["candidate_cpu_usec"] for v in h["pairs"].values()))
    q=odds/(1+odds);p=.2+.6*q
    need(all(near(a,b) for a,b in zip(plan["belief"],(q,1-q),strict=True)),"belief")
    need(plan["history_digest"]==sha(canonical(history)) and plan["cycle"]==cycle,"plan_history")
    need(plan["model_calibrated"] is False and plan["shared_family_transfer_hypothesis"] is True and plan["current_structure_changed"] is False,"model_scope")
    risk=p*math.log(p/.65)+(1-p)*math.log((1-p)/.10)
    ambiguity=-.8*math.log(.8)-.2*math.log(.2)
    eig=-p*math.log(p)-(1-p)*math.log(1-p)-ambiguity
    prediction=round(sum(costs)/len(costs))
    penalty=.05*prediction/(8*180000000)+.05*(2/64+2/512)
    scores={"NO_CHANGE":-math.log(.25),"TEST_COMPACT":risk+ambiguity+penalty}
    opts={x["action"]:x for x in plan["options"]}
    need(len(plan["options"])==2 and set(opts)==set(scores),"options")
    for k,x in opts.items():
        need(x["admissible"] is True and near(x["score"],scores[k]),"score:"+k)
        need(x["allocation"]==(COMPACT if k=="TEST_COMPACT" else BASE),"allocation")
        c=dict(x["structure"]["coordinates"])
        need(all(c[n]==v for n,v in PROTECTED.items()),"protected")
        need(c["digest_mib"]==x["allocation"]["digest_mib"] and c["digest_entries"]==x["allocation"]["digest_entries"],"structure_allocation")
    m=opts["TEST_COMPACT"]["metrics"]
    need(opts["TEST_COMPACT"]["predicted_cpu_usec"]==prediction and near(opts["TEST_COMPACT"]["cost_penalty"],penalty),"cost")
    need(near(m["outcome_risk_nats"],risk) and near(m["ambiguity_nats"],ambiguity) and near(m["expected_information_gain_nats"],eig) and near(m["efe_risk_plus_ambiguity_nats"],risk+ambiguity) and near(m["efe_cross_entropy_minus_information_nats"],risk+ambiguity),"efe")
    need(m["information_gain_subtracted_twice"] is False and m["identities_verified"] is True,"efe_identity")
    selected=min(scores,key=lambda k:(scores[k],k))
    need(plan["selected"]==opts[selected] and plan["committed_structure"]==plan["original_structure"],"selection")
    flags(plan)
    return dict(belief=[q,1-q],scores=scores,selected=selected)
def evaluate(read):
    def j(n):return json.loads(read(n))
    ev=j("r40-evidence.json");plan=j("r40-plan.json");obs=j("actual-observation.json");result=j("result.json")
    hist=ev["history"];ident=ev["current_identity"];boot=ident["boot"];runner=ident["runner"]
    need(ev["independent_failure_retained"] is True and ev["R39_NOT_ADOPTED"] is True and ev["peak_bytes"]==1622391 and ev["peak_entries"]==2,"historical_scope")
    need([h["source"] for h in hist]==["R39_SANDBOX","R39_INDEPENDENT_FAILURE"] and margin(hist[0]["pairs"]) and not margin(hist[1]["pairs"]),"positive_negative")
    need(boot not in {h["boot"] for h in hist},"distinct_history_boot")
    pre=expected(hist,1,plan)
    need(pre["selected"]=="TEST_COMPACT","initial_selection")
    need(obs["plan_sha256"]==sha(canonical(plan)) and result["initial_plan"]==plan and result["actual_observation_sha256"]==sha(read("actual-observation.json")),"result_binding")
    need(result["status"]=="R40_NATIVE_ACTIVE_SELF_ORGANIZATION_LOOP_COMPLETE" and result["actual_worker_trials"]==8 and result["actual_structure_selected_by_controller"] is True and result["closed_observation_feedback"] is True,"closed_loop")
    need(result["existing_R6_private_cache_full_resident_accounting"]=="NO_DATA" and result["full_native_cycle"]=="NO_DATA","unobserved")
    groups=set();pairs={}
    for k in sorted(NAMES):
        mode,i=k.rsplit("-",1);p={}
        for arm in ("baseline","candidate"):
            d="pair"+i+"-"+arm+"/"+mode+"/"
            mb=read(d+"meter.json");m=json.loads(mb);wb=read(d+"r40-digest.json");w=json.loads(wb)
            need(m["boot_id"]==boot and m["cgroup"] not in groups and m["arm"]==arm and m["mode"]==mode,"worker_identity")
            groups.add(m["cgroup"])
            cpu=m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"]
            need(m["total_observed_cpu_usec"]==cpu and 0<cpu<=180000000 and 0<m["monitor_cpu_usec"]<=5000000 and m["elapsed_ns"]<=240000000000 and m["limits"]=={"cpu_usec":175000000,"wall_ns":240000000000} and m["refusal"] is None and m["exit_code"]==0 and m["drained"] is True and m["descendants_observed"]>0,"raw_meter")
            need(w["status"]=="PASS" and w["actual_allocation"]==(COMPACT if arm=="candidate" else BASE) and w["plan_sha256"]==obs["plan_sha256"] and w["selected_structure_digest"]==plan["selected"]["structure_digest"] and w["native_worker_policy_rederived"] is True and w["current_checks_unchanged"] is True,"worker_structure")
            saved=obs["pairs"][k][arm]
            need(saved["cpu_usec"]==cpu and saved["meter_sha256"]==sha(mb) and saved["worker_receipt_sha256"]==sha(wb) and saved["allocation"]==w["actual_allocation"],"raw_binding")
            need(saved["semantic_sha256"]==ev["R30_reference"][mode+"-1"]["semantic_sha256"],"semantic_anchor")
            if arm=="candidate":
                g=w["digest"]
                need(g["stats"]["hits"]==9038 and g["stats"]["original_calls"]==4593 and g["stats"]["rechecks"]==71 and g["peak_bytes"]<=2*1024*1024 and g["peak_entries"]<=2 and g["original_alias_restored"] is True and g["cycle_policy_not_cached"] is True,"exact_digest")
            else:need(w["digest"] is None,"baseline_digest")
            p[arm]=cpu
        a,b=p["baseline"],p["candidate"]
        pairs[k]=dict(baseline_cpu_usec=a,candidate_cpu_usec=b,pass_margin=100*b<=95*a)
        need(all(obs["pairs"][k][n]==v for n,v in pairs[k].items()),"pair")
    need(len(groups)==8 and obs["original_oracle_and_semantics_exact"] is True,"scope")
    completion=result["completion"];row=completion["observation"]
    need(row["pairs"]==pairs and row["evidence_sha256"]==sha(read("actual-observation.json")) and row["plan_sha256"]==obs["plan_sha256"] and row["source"]=="R40_ACTUAL_COMPACT_PARENT_TRIAL" and row["profile"]=="COMPACT_TRIAL" and row["boot"]==boot and row["cycle"]==1 and row["eligible_from"]==2,"feedback")
    after=expected(hist+[row],2,completion["future_plan"])
    passed=margin(pairs)
    need(completion["history"]==hist+[row] and completion["status"]==("FUTURE_CANDIDATE_ONLY" if passed else "NO_CHANGE") and completion["same_cycle_learning_applied"] is False and completion["committed_structure"]==plan["committed_structure"],"future_only")
    need(all(near(a,b) for a,b in zip(completion["future_belief"],after["belief"],strict=True)),"future_belief")
    for x in (ev,obs,result,completion):flags(x)
    return dict(boot=boot,runner=runner,prior=pre,future=after,pairs=pairs,all_margins=passed,pass_count=sum(x["pass_margin"] for x in pairs.values()),completion_status=completion["status"],semantic_anchor_checked=8,raw_meter_count=8,observation_sha256=sha(read("actual-observation.json")))
def audit(zp,out):
    b=zp.read_bytes();need(len(b)==3395870 and sha(b)==ZIP_SHA,"sandbox_zip_digest")
    with zipfile.ZipFile(zp) as z:
        names=z.namelist();need(len(names)==len(set(names))==945 and z.testzip() is None,"zip_members")
        receipt=json.loads(z.read("receipt.json"))
        need(receipt["tested_head"]==OLD_HEAD and receipt["run_id"]==OLD_RUN and receipt["runner"]==OLD_RUNNER and receipt["status"]=="R40_ACTIVE_PREUPLOAD_REAUDIT_PASS" and all(v=="success" for v in receipt["steps"].values()),"sandbox_receipt")
        need(set(receipt["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==h for n,h in receipt["files"].items()),"receipt_bytes")
        old=evaluate(z.read);ev=json.loads(z.read("r40-evidence.json"))
    live=json.loads((out/"r40-evidence.json").read_bytes())
    need(all(live[k]==ev[k] for k in ("history","peak_bytes","peak_entries","R30_reference")),"historical_inputs")
    ident=live["current_identity"]
    need(old["boot"]==OLD_BOOT and old["runner"]==OLD_RUNNER and old["pass_count"]==3 and old["completion_status"]=="NO_CHANGE","sandbox_observation")
    need(ident["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and ident["runner"]==os.environ["RUNNER_NAME"] and ident["boot"]!=OLD_BOOT and ident["runner"]!=OLD_RUNNER,"separate_runner")
    put(out/"r40-independent-prior.json",dict(status="PASS",sandbox=old,live_identity=ident,zip_sha256=ZIP_SHA,receipt_files=944,zip_members=945))
def verify(out):
    old=json.loads((out/"r40-independent-prior.json").read_bytes());need(old["status"]=="PASS","prior")
    live=evaluate(lambda n:(out/n).read_bytes())
    need(live["boot"]==old["live_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]!=OLD_BOOT and live["runner"]!=OLD_RUNNER,"fresh_identity")
    need(live["prior"]==old["sandbox"]["prior"],"same_frozen_initial_policy")
    put(out/"independent-result.json",dict(status="R40_INDEPENDENT_CLOSED_LOOP_PASS",sandbox=old["sandbox"],fresh=live,independent_numeric_oracle=True,independent_parent_loop_reproduced=True,performance_margin_reproduced=live["all_margins"],full_resident_accounting="NO_DATA",full_native_cycle="NO_DATA",future_only=True,authority=False,adoption=False,performance_certified=False,production_activation=False))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(Path(a[0]),Path(a[1]))
    elif op=="verify":verify(Path(a[0]))
    else:raise ValueError("command")
