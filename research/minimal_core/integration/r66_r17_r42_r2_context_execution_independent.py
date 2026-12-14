"""R42 R2 independent oracle: raw parent receipts and contextual policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Same frozen history; distinguish independent repeat from sequential learning.
"""
import hashlib,json,math,os,sys,zipfile
from fractions import Fraction as F
from pathlib import Path
RUNNER="GitHub Actions 1000449566"
BOOT="04f7e78c-a82a-47c8-ba4f-b08fdc23794c"
R1_RUNNER="GitHub Actions 1000449546"
R1_BOOT="78ec4b42-7ee4-40c2-bd0d-81bed2424135"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
BASE_HEAD="dce47eaa8f6389be2f55f031c185887887db6ec2f5bf2602b7494292893f8db4"
PINS=((1746338,503,"60fdcfd0cf66610840363c2a60ba6b6ef22e30875e0effe6f0fdf97ba3cea0dc","49181261237","0287d2380fdde1dbffbb9ed471bce11b8ef3e6bf","R42_PREUPLOAD_FAILURE",R1_RUNNER,R1_BOOT),(1754459,509,"c7da97a1be3e1522f7746737f2084d92a62f1ae9123eb6be4747bc5b757ae4c9","49182646781","9260e8d9114ff5eb5e13b4058e18ccbb068f58e6","R42_R2_PREUPLOAD_PASS",RUNNER,BOOT))
FLAGS=("authority","execution_permission","production_activation","adoption","performance_certified","native_whole_cycle_executed","active_now")
def need(ok,label):
    if not ok:raise ValueError("R42-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def canon(x):return json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False).encode()
def dig(x):return sha(canon(x)+b"\n")
def near(a,b):
    need(math.isfinite(a) and math.isfinite(b) and abs(a-b)<=1e-12,"numeric")
def flags(x):
    need(all(x[k] is False for k in FLAGS) and x["future_only"] is True,"authority")
def likelihood(p,r,k):
    return ((1-p)*(1-p+r*p),2*(1-r)*p*(1-p),p*(p+r*(1-p)))[k]
def H(p):return -sum(v*math.log(v) for v in (p,1-p) if v)
def context(x,rows,allocation):
    profile,mode,rho=x["profile"],x["mode"],F(str(x["rho"]))
    need(profile in ("R39_WIDE","COMPACT_TRIAL") and mode in ("normal","optimized") and rho in (F(0),F(1,4),F(1,2)),"context")
    odds=F(1);counts=[];costs=[]
    for r in rows:
        if r["profile"]!=profile or (r.get("mode") is not None and r["mode"]!=mode):continue
        pp=[r["pairs"][mode+"-"+str(i)] for i in (1,2)];k=0
        for y in pp:
            a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
            need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"pair_margin")
            k+=y["pass_margin"]
        counts.append(k);costs.append(sum(y["baseline_cpu_usec"]+y["candidate_cpu_usec"] for y in pp))
        odds*=likelihood(F(4,5),rho,k)/likelihood(F(1,5),rho,k)
    need(bool(costs),"clusters");q=float(odds/(1+odds))
    a,b=float(likelihood(F(4,5),rho,2)),float(likelihood(F(1,5),rho,2))
    s=q*a+(1-q)*b;amb=q*H(a)+(1-q)*H(b);mi=H(s)-amb
    ce=-s*math.log(.65)-(1-s)*math.log(.10);risk=ce-H(s);g=ce-mi
    m,n=allocation["digest_mib"],allocation["digest_entries"]
    cost=round(sum(costs)/len(costs));penalty=.05*cost/720000000+.05*(m/64+n/512)
    scores=dict(NO_CHANGE=-math.log(.25),REQUEST_MODE_DIAGNOSTIC=g+penalty)
    choice=min(scores,key=lambda k:(scores[k],k))
    need(x["status"]=="MODEL_ONLY" and x["model_calibrated"] is False and x["allocation"]==allocation and x["runner_pass_counts"]==counts and x["predicted_cpu_usec"]==cost and x["selected"]==choice,"model")
    near(x["belief"][0],q);near(x["belief"][1],1-q);near(x["pass_two_prediction"],s);near(x["cost_penalty"],penalty)
    for k,v in scores.items():near(x["scores"][k],v)
    mt=x["metrics"]
    for k,v in dict(ambiguity_nats=amb,outcome_risk_nats=risk,expected_information_gain_nats=mi,mutual_information_nats=mi,entropy_difference_nats=mi,preference_cross_entropy_nats=ce,efe_risk_plus_ambiguity_nats=risk+amb,efe_cross_entropy_minus_information_nats=g,posterior_entropy_nats=H(q),expected_posterior_entropy_nats=H(q)-mi).items():near(mt[k],v)
    need(mt["identities_verified"] is True and mt["information_gain_subtracted_twice"] is False,"information")
    flags(x)
    return scores["REQUEST_MODE_DIAGNOSTIC"]
def choices(plan,rows):
    groups={};seen=set()
    for x in plan["contexts"]:
        profile,mode,rho=x["profile"],x["mode"],x["rho"];key=(profile,mode)
        need((profile,mode,rho) not in seen,"unique_context");seen.add((profile,mode,rho))
        m,n=(4,32) if profile=="R39_WIDE" else (2,2)
        allocation=dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n)
        s=context(x,rows,allocation)
        groups.setdefault(key,[]).append((rho,s,allocation))
    need(set(groups)=={(p,m) for p in ("R39_WIDE","COMPACT_TRIAL") for m in ("normal","optimized")} and len(seen)==12,"context_coverage")
    expected=[dict(action="NO_CHANGE",score=-math.log(.25),profile=None,mode=None,allocation=None)]
    for (p,m),g in sorted(groups.items()):
        need({r for r,_,_ in g}=={0.,.25,.5} and len(g)==3,"rho_coverage")
        expected.append(dict(action="REQUEST_MODE_DIAGNOSTIC",profile=p,mode=m,allocation=g[0][2],score=max(s for _,s,_ in g)))
    for x,y in zip(plan["options"],expected,strict=True):
        need({k:v for k,v in x.items() if k!="score"}=={k:v for k,v in y.items() if k!="score"},"option_identity");near(x["score"],y["score"])
    # Compare using independent scores; a floating-point tie is not a certified preference.
    ordered=sorted(expected,key=lambda x:(x["score"],x["action"],x["profile"] or "",x["mode"] or ""))
    need(ordered[1]["score"]-ordered[0]["score"]>1e-12,"ambiguous_ranking")
    selected=ordered[0]
    need({k:v for k,v in plan["selected"].items() if k!="score"}=={k:v for k,v in selected.items() if k!="score"},"choice")
    near(plan["selected"]["score"],selected["score"])
    return selected
def evaluate(read,names):
    def j(n):return json.loads(read(n))
    packet=j("r42-input.json");p=j("r42-plan.json");result=j("result.json");obs=j("actual-observation.json");f=result["future_plan"];row=f["scoped_row"]
    for x in (p,result,obs,f):flags(x)
    need(result["status"]=="R42_CONTEXT_EXECUTION_COMPLETE" and result["actual_worker_trials"]==4 and result["semantic_members_per_worker"]==106 and result["full_resident_accounting"]==result["full_native_cycle"]=="NO_DATA","result_scope")
    need(result["initial_plan"]==p and p["packet_digest"]==dig(packet) and p["journal_head"]==packet["base_journal_head"]==BASE_HEAD and p["cycle"]==3 and len(packet["rows"])==4,"initial_binding")
    prev="0"*64
    for old in packet["rows"]:
        prev=dig(dict(parent=prev,row_digest=dig(old),eligible_from=old["eligible_from"]))
    need(prev==BASE_HEAD and len({old["boot"] for old in packet["rows"]})==4,"prior_journal")
    initial=choices(p,packet["rows"])
    need(initial["profile"]=="COMPACT_TRIAL" and initial["mode"]=="normal","initial_choice")
    mode=row["mode"];cfg=initial["allocation"];boot=row["boot"];runner=row["runner"];groups=set()
    need(mode==initial["mode"] and row["profile"]==initial["profile"] and row["allocation"]==cfg and row["source"]=="R42_ACTUAL_SCOPED_PARENT_TRIAL" and row["cycle"]==3 and row["eligible_from"]==4 and row["full_coverage"] is False and row["semantic_exact"] is True and row["resource_checks_passed"] is True,"scoped_row")
    need(packet["current_identity"]==dict(boot=boot,runner=runner) and boot not in {x["boot"] for x in packet["rows"]},"runner_identity")
    need(row["evidence_sha256"]==result["actual_observation_sha256"]==sha(read("actual-observation.json")) and row["plan_digest"]==obs["plan_digest"]==dig(p) and obs["mode"]==mode and obs["profile"]==row["profile"] and obs["full_coverage"] is False and obs["semantic_exact"] is True and obs["resource_checks_passed"] is True,"observation_binding")
    ref=j("r40-evidence.json")["R30_reference"][mode+"-1"]
    inner=j("r40-plan.json");pairs={}
    need(inner["selected"]["allocation"]==cfg,"inner_plan")
    for i in (1,2):
        pair={};k=mode+"-"+str(i)
        for arm in ("baseline","candidate"):
            d="pair"+str(i)+"-"+arm+"/"+mode+"/"
            mb=read(d+"meter.json");mt=json.loads(mb);wb=read(d+"r42-context-worker.json");w=json.loads(wb);rb=read(d+"r40-digest.json");r=json.loads(rb);rr=j(d+"r30-worker.json");wr=j(d+"worker-report.json")
            cpu=mt["cpu_delta"]["usage_usec"]+mt["monitor_cpu_usec"]
            need(mt["boot_id"]==boot and mt["cgroup"] not in groups and mt["arm"]==arm and mt["mode"]==mode and mt["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000) and mt["descendants_observed"]>0 and mt["exit_code"]==0 and mt["refusal"] is None and mt["drained"] is True and 0<mt["monitor_cpu_usec"]<=5000000 and 0<cpu<=180000000 and 0<mt["elapsed_ns"]<=240000000000 and mt["total_observed_cpu_usec"]==cpu,"raw_meter")
            groups.add(mt["cgroup"]);allocation=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(w["status"]==r["status"]==wr["status"]=="PASS" and w["mode"]==r["mode"]==mode and w["arm"]==r["arm"]==arm and w["profile"]==row["profile"] and w["plan_digest"]==dig(p) and w["r40_worker_sha256"]==sha(rb) and w["actual_allocation"]==r["actual_allocation"]==allocation and r["plan_sha256"]==dig(inner) and r["selected_structure_digest"]==inner["selected"]["structure_digest"] and r["native_worker_policy_rederived"] is True and r["current_checks_unchanged"] is True and rr["original_R36_oracle"] is True and rr["actual_nested_R6_source_bound"] is True,"worker")
            need(rr["shared_reservation"]==dict(bytes=allocation["shared_mib"]*1048576,entries=allocation["shared_entries"]),"named_reservation")
            prefix=d+"live-"+mode+"/"
            sem={n[len(prefix):]:sha(read(n)) for n in names if n.startswith(prefix) and n.rsplit("/",1)[-1]!="resource-measurements.json"}
            semsha=sha(canon(sem));need(len(sem)==ref["semantic_members"]==106 and semsha==ref["semantic_sha256"],"semantic_bytes")
            st=rr["aliases"][0]["stats"];need({n:st[n] for n in ref["candidate_counts"]}==ref["candidate_counts"],"R30_counts")
            if arm=="candidate":
                g=r["digest"];need(g["stats"]==dict(calls=13560,hit_bytes=7326867093,hits=9038,input_bytes=7331394800,misses=2,original_calls=4593,rechecks=71,size_bypass=4520) and g["guard_bypass"]==0 and g["peak_bytes"]<=cfg["digest_mib"]*1048576 and g["peak_entries"]<=cfg["digest_entries"] and g["cycle_policy_not_cached"] is True and g["original_alias_restored"] is True,"exact_digest")
            else:need(r["digest"] is None,"baseline")
            saved=obs["pairs"][k][arm]
            records=[x["archive"] for x in wr["R6_records"] if x["audit_passed"] is True]
            need(len(records)==1 and saved["R6_private_digest_stats"]=={n:records[0][n] for n in ("sha","gitblob","r22_sha")},"R6_record")
            need(saved["cpu_usec"]==cpu and saved["allocation"]==allocation and saved["digest"]==r["digest"] and saved["semantic_sha256"]==semsha and saved["meter_sha256"]==sha(mb) and saved["context_receipt_sha256"]==sha(wb),"saved_binding")
            pair[arm]=cpu
        a,b=pair["baseline"],pair["candidate"]
        pairs[k]=dict(baseline_cpu_usec=a,candidate_cpu_usec=b,pass_margin=100*b<=95*a)
        need(all(obs["pairs"][k][n]==v for n,v in pairs[k].items()),"pair_rederived")
    need(len(groups)==4 and set(obs["pairs"])==set(pairs) and row["pairs"]==pairs,"raw_domain")
    need(f["cycle"]==4 and f["prior_journal_head"]==BASE_HEAD and f["global_action"]==p["global_action"]=="NO_CHANGE" and f["global_performance_gate_observed"] is False and f["full_coverage_observed"] is False and f["same_cycle_learning_applied"] is False and f["model_calibrated"] is False and result["new_structure_adopted"] is False,"future_boundary")
    node=dict(parent=BASE_HEAD,row_digest=dig(row),eligible_from=4,scope="MODE_ONLY");need(f["journal_extension"]==dict(node,head=dig(node)),"journal_extension")
    after=choices(f,packet["rows"]+[row])
    updated=[];retained=[]
    for x,y in zip(p["contexts"],f["contexts"],strict=True):
        key=(x["profile"],x["mode"],x["rho"]);need(key==(y["profile"],y["mode"],y["rho"]),"context_order")
        if key[:2]==(row["profile"],mode):
            updated.append(dict(profile=key[0],mode=key[1],rho=key[2],before=x["belief"],after=y["belief"]))
        else:
            need(x==y,"unobserved_context_changed")
            retained.append(dict(profile=key[0],mode=key[1],rho=key[2],digest=dig(x)))
    need(len(updated)==3 and len(retained)==9 and f["updated_contexts"]==updated and f["retained_contexts"]==retained and result["refusals"]==dict(full_coverage_claim=True,historical_boot=True,same_cycle=True,wrong_mode=True),"scope_feedback")
    return dict(boot=boot,runner=runner,initial=initial,future=after,pairs=pairs,pass_count=sum(v["pass_margin"] for v in pairs.values()),raw_workers=4,semantic_members=424,updated_contexts=3,retained_contexts=9,history=packet["rows"],journal_head=dig(node),observation_sha256=row["evidence_sha256"],global_action="NO_CHANGE")
def historical(path,pin):
    size,count,h,run,head,status,runner,boot=pin
    need(path.stat().st_size==size and sha(path.read_bytes())==h,"archive")
    with zipfile.ZipFile(path) as z:
        names=z.namelist();need(len(names)==len(set(names))==count and z.testzip() is None,"members")
        receipt=json.loads(z.read("receipt.json"))
        need(receipt["status"]==status and receipt["run_id"]==run and receipt["tested_head"]==head and receipt["observed_main"]==MAIN and receipt["runner"]==runner and all(v=="success" for v in receipt["steps"].values()),"historical_receipt")
        need(set(receipt["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in receipt["files"].items()),"receipt_hashes")
        x=evaluate(z.read,names);need(x["boot"]==boot and x["runner"]==runner,"historical_identity");return x
def run(z1,z2,out):
    a,b=[historical(z,p) for z,p in zip((z1,z2),PINS,strict=True)]
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=evaluate(lambda n:(out/n).read_bytes(),names)
    need(a["history"]==b["history"]==live["history"] and a["initial"]==b["initial"]==live["initial"],"same_frozen_history")
    need(a["pass_count"]==1 and a["future"]["mode"]=="optimized" and b["pass_count"]==2 and b["future"]["mode"]=="normal","historical_branch_contrast")
    need(live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"] not in (BOOT,R1_BOOT) and live["runner"] not in (RUNNER,R1_RUNNER),"independence")
    need(len({a["observation_sha256"],b["observation_sha256"],live["observation_sha256"]})==3,"observation_distinct")
    # These are separate branches of the same experiment, not a merged journal.
    result=dict(status="R42_R2_INDEPENDENT_SCOPED_EXECUTION_PASS",r1=a,sandbox=b,fresh=live,independent_numeric_oracle=True,independent_raw_semantics=True,independent_parent_loop_reproduced=True,same_initial_history=True,historical_failure_retained=True,local_performance_margin_reproduced=live["pass_count"]==2,global_action="NO_CHANGE",performance_certified=False,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",authority=False,adoption=False,production_activation=False)
    with (out/"independent-result.json").open("x") as f:json.dump(result,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
if __name__=="__main__":run(*(Path(x) for x in sys.argv[1:]))
