"""R59 independent reconstruction of the joined scoped research qualification.
Positive local eligibility is not dispatch, a bearer credential or production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r59-r1-48783798573-1/"
PIN="bfca961d9589c0314c7cca28a9d1b8248ccc33f2"
TESTED="2e98f5646fb9220ec2102fafaf09fe4627642dc4"
ZIP="deb0d54a0afa34cc032660d466427df017f499d34ba0f60526f7ca2bd45b707a"
BOOT="0d7bdf39-0b06-444c-bc41-3b2f161c7f90"
RUNNER="GitHub Actions 1000448342"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
POLICY_SHA="acc9e035553a5b4e9774820a383ed51425f5178a11b8ab343fd7131f5812590d"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
MODES=("normal","optimized")
NS=1000000;GUARD=100000000;CPU=180000000;WALL=240000000000;CF=100000;WF=250000000
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def fixed_policy(repo):
    b=(repo/DIR/"r59_scoped_research_operation_policy.json").read_bytes();p=json.loads(b)
    need(b==raw(p) and h(b)==POLICY_SHA and hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==POLICY_BLOB,"HOLD:r59i_policy")
    need(p["operation"]==OP and p["permitted_checkpoint_records"]==9 and p["cpu_demand_usec"]==100000 and p["elapsed_demand_ns"]==GUARD and p["clock_guard_ns"]==GUARD and p["service_cpu_limit_usec"]==10000000 and p["supervisor_cpu_reserve_usec"]==5000000 and p["qualification_is_not_bearer_token"] is True and p["recheck_at_use"] is True,"HOLD:r59i_policy")
    need(all(p[k] is False for k in ("arbitrary_path_allowed","network_allowed","shell_allowed","external_effects_allowed","production_authority","execution_permission")),"HOLD:r59i_policy")
    return p
def compare(a,z):
    for x in (a,z):
        need(set(x)=={"boot_id","boot_before_ns","boot_after_ns","wall_ns"} and all(type(x[k]) is int and x[k]>=0 for k in ("boot_before_ns","boot_after_ns","wall_ns")) and 0<=x["boot_after_ns"]-x["boot_before_ns"]<=GUARD,"HOLD:r59i_clock")
    lo=z["boot_before_ns"]-a["boot_after_ns"];hi=z["boot_after_ns"]-a["boot_before_ns"];w=z["wall_ns"]-a["wall_ns"]
    need(a["boot_id"]==z["boot_id"] and 0<=lo<=hi<=WALL and w>=0 and lo-GUARD<=w<=hi+GUARD,"HOLD:r59i_clock")
    return dict(wall_elapsed_ns=w,boot_elapsed_lower_ns=lo,boot_elapsed_upper_ns=hi)
def window(c,x):
    lo=x["wall_ns"]-GUARD;hi=x["wall_ns"]+GUARD;start=c["valid_from_ms"]*NS;end=c["expires_at_ms"]*NS
    if hi<start:return "NOT_YET_VALID"
    if lo>=end:return "EXPIRED"
    if lo>=start and hi<end:return "IN_WINDOW"
    return "BOUNDARY_UNCERTAIN"
def nonpromotion(x):
    need(x["authority"] is False and x["execution_permission"] is False and x["actual_read_operation_executed"] is False and x["current_native_execution_eligibility"]=="HOLD" and x["production_resource_policy"]=="HOLD" and x["production_clock_validated"] is False and x["external_time_authority_verified"] is False and x["production_issuer_authenticated"] is False and x["production_contract_renewed"] is False and x["requires_fresh_qualification_at_use"] is True and x["qualification_is_not_bearer_token"] is True,"HOLD:r59i_nonpromotion")
def inspect(ds,pol,anchor,head,mode,req,reply,x,service_pid,expected_index):
    base,native,clock,core=ds;_,pub,cust,ind,r,p,j,g,q,k,c=core;t,m,l,n=native
    nonpromotion(x)
    e=reply["r58_contract_receipt"];scope=req["scope"];auth=x["subject"];snap=reply["snapshot"]
    need(reply["op"]==req["op"]=="verify" and reply["ok"] is True and req["expected"]==reply["checkpoint_tip"] and reply["records"]==expected_index+1,"HOLD:r59i_checkpoint")
    expected=dict(schema="r59-scoped-operation-subject-v1",policy_blob=POLICY_BLOB,policy_sha256=POLICY_SHA,issuer=pol["issuer"],operation=OP,object=pol["object"],head=head,mode=mode,scope=scope,
        peer_pid=scope["root_identity"]["pid"],peer_uid=reply["first"]["peer_uid"],service_pid=service_pid,context=req["context"],store_id=reply["store_id"],checkpoint_tip=req["expected"],
        request_sha256=pin(req),contract_receipt_sha256=e["sha256"],authority_scope=pol["authority_scope"])
    need(auth==expected and type(auth["peer_uid"]) is int and auth["peer_uid"]>0 and service_pid not in (scope["root_identity"]["pid"],scope["worker_identity"]["pid"]),"HOLD:r59i_subject")
    need(all(z["scope"]==scope and z["peer_uid"]==auth["peer_uid"] and z["peer_pid"]==auth["peer_pid"] and z["service_pid"]==service_pid for z in (reply["first"],reply["last"])),"HOLD:r59i_principal")
    need(e["index"]==expected_index and e["sha256"]==pin({a:b for a,b in e.items() if a!="sha256"}) and e["checkpoint_tip"]==req["expected"] and e["context"]==req["context"]==reply["context"] and e["store_id"]==auth["store_id"],"HOLD:r59i_contract_binding")
    contract=e["contract"];state=e["state"]
    need(not t.validate_mission_contract(contract) and not m.validate_mission_state(state,contract) and x["contract_digest"]==contract["mission_contract_digest"] and x["contract_state_digest"]==state["mission_state_digest"] and e["authority"] is False and e["execution_permission"] is False,"HOLD:r59i_contract")
    rb=bytes.fromhex(req["reservation"]);qb=bytes.fromhex(req["qualification"])
    need(k.snapshot(r,p,j,g,q,auth["store_id"],rb,qb)==snap and x["qualification_tip"]==snap["qualification_tip"] and x["reservation_tip"]==snap["reservation_tip"],"HOLD:r59i_pair")
    rec=r.replay(p,j,rb,snap["reservation_tip"]);src=q.source(r,p,j,rb,snap["reservation_tip"]);qs=q.replay(r,p,j,g,src,qb,snap["qualification_tip"])
    need(rec["state"]["scope"]==scope and rec["state"]["anchor"]==anchor,"HOLD:r59i_journal")
    a=x["clock_first"];z=x["clock_last"];s=x["resource_sample"];j.check_sample(s)
    need(r.domain(s)==scope and a["boot_id"]==z["boot_id"]==scope["boot_id"],"HOLD:r59i_scope")
    need(reply["last"]["observed_ns"]<=e["observed"]["boot_before_ns"]<=e["observed"]["boot_after_ns"]<=a["boot_before_ns"]<=a["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"]<=z["boot_before_ns"],"HOLD:r59i_interval")
    compare(anchor["start"],a);delta=compare(a,z);windows=[window(contract,y) for y in (a,z)]
    need(x["clock_delta"]==delta and x["clock_windows"]==windows,"HOLD:r59i_clock_result")
    demand={"cpu_usec":pol["cpu_demand_usec"],"elapsed_ns":pol["elapsed_demand_ns"]}
    cpu=s["cpu"]["usage_usec"];elapsed=s["boot_after_ns"]-anchor["start"]["boot_before_ns"]
    remain={"cpu_usec":CPU-cpu,"elapsed_ns":WALL-elapsed};slack={"cpu_usec":remain["cpu_usec"]-CF-demand["cpu_usec"],"elapsed_ns":remain["elapsed_ns"]-WF-demand["elapsed_ns"]}
    fit=all(v>=0 for v in slack.values());rr=x["resource"]
    need(rr["cpu_used_usec"]==cpu and rr["elapsed_upper_ns"]==elapsed and rr["cpu_remaining_usec"]==remain["cpu_usec"] and rr["elapsed_remaining_ns"]==remain["elapsed_ns"] and rr["cpu_slack_after_request_and_floor_usec"]==slack["cpu_usec"] and rr["elapsed_slack_after_request_and_floor_ns"]==slack["elapsed_ns"] and rr["numerical_headroom_observed"] is fit and rr["sample_sha256"]==pin(s) and rr["anchor_sha256"]==pin(anchor) and rr["policy_sha256"]==h(p.policy_bytes()) and all(rr["demand"][n]==v for n,v in demand.items()),"HOLD:r59i_resource")
    reasons=[];active=rec["state"]["active"];diag=None;rid=None
    if reply["records"]!=pol["permitted_checkpoint_records"]:reasons.append("OPERATION_STAGE_NOT_PERMITTED")
    if state["lifecycle_state"]!="active" or e["contract_condition_met"] is not True:reasons.append("CONTRACT_INACTIVE")
    if windows!=["IN_WINDOW","IN_WINDOW"] or z["wall_ns"]+GUARD+demand["elapsed_ns"]>=contract["expires_at_ms"]*NS:reasons.append("CLOCK_WINDOW_NOT_GUARDED")
    if active is None:reasons.append("NO_OPEN_RESERVATION")
    else:
        rid=active["id"];entry=qs["state"]["entries"].get(rid)
        if entry is None or entry["status"]!="OPEN_DIAGNOSTIC":reasons.append("DIAGNOSTIC_NOT_OPEN")
        else:
            win=entry["window"];start=active["start"];prior=rec["state"]["last"]
            need(prior["boot_after_ns"]<=s["boot_before_ns"] and all(prior["cpu"][k]<=s["cpu"][k] for k in s["cpu"]) and s["boot_before_ns"]>=win["start_ns"] and rec["state"]["blocked"] is False,"HOLD:r59i_reservation_sample")
            used={"cpu_usec":cpu-start["cpu"]["usage_usec"],"elapsed_ns":s["boot_after_ns"]-start["boot_after_ns"]}
            held=active["demand"];unused={k:max(0,held[k]-used[k]) for k in held};overrun={k:max(0,used[k]-held[k]) for k in held}
            need(all(v>=0 for v in used.values()),"HOLD:r59i_reservation_sample")
            after={"cpu_usec":remain["cpu_usec"]-CF,"elapsed_ns":remain["elapsed_ns"]-WF};unallocated={k:after[k]-unused[k] for k in after}
            if s["boot_after_ns"]>=win["expires_ns"]:reasons.append("HOLD:r47_window_expired")
            elif any(overrun.values()) or any(v<=0 for v in unused.values()):reasons.append("HOLD:r47_reservation_exhausted")
            elif any(v<0 for v in after.values()) or any(v<0 for v in unallocated.values()):reasons.append("HOLD:r47_resource_headroom")
            else:
                diag=x["diagnostic"]
                need(isinstance(diag,dict) and diag["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and diag["reservation_id"]==rid and diag["window_sha256"]==win["sha256"] and diag["journal_tip"]==rec["tip"] and diag["sample_sha256"]==pin(s) and diag["scope"]==scope and diag["authority"] is False and diag["execution_permission"] is False,"HOLD:r59i_diagnostic")
                need(diag["accounting"]==dict(requested=held,consumed_group_delta=used,unused=unused,overrun=overrun) and diag["balance"]==dict(cumulative_group_consumption={"cpu_usec":cpu,"elapsed_ns":elapsed},remaining_after_floor=after,outstanding=unused,unallocated=unallocated),"HOLD:r59i_accounting")
                if any(unused[k]<demand[k] for k in demand) or s["boot_after_ns"]+demand["elapsed_ns"]>=win["expires_ns"]:reasons.append("RESERVATION_INSUFFICIENT_FOR_OPERATION")
    need(x["diagnostic"]==diag and x["reservation_id"]==rid,"HOLD:r59i_reservation_binding")
    service_cpu=x["service_cpu_usec"];total=cpu+pol["service_cpu_limit_usec"]+pol["supervisor_cpu_reserve_usec"]+demand["cpu_usec"]+CF
    need(type(service_cpu) is int and service_cpu>=0 and x["prospective_cpu_with_reserved_overheads_usec"]==total,"HOLD:r59i_total_cpu")
    if not fit or total>CPU or service_cpu>pol["service_cpu_limit_usec"]:reasons.append("RESOURCE_POLICY_INSUFFICIENT")
    good=not reasons
    need(x["obstructions"]==reasons and x["scoped_research_operation_eligible"] is good and x["status"]==("ELIGIBLE_FIXED_LOCAL_READ_AT_SAMPLE" if good else "HOLD"),"HOLD:r59i_eligibility")
    return dict(eligible=good,status=x["status"],obstructions=reasons,subject_sha256=pin(auth),sample_sha256=pin(s))
def audit(repo,root,d,head):
    old=mod(repo,"r59_scoped_research_operation_qualification");ds=old.deps(repo,root);pol=fixed_policy(repo)
    v=read(d/"r59-result.json");pa=read(d/"r59-parent-audit.json")
    need(v["status"]=="R59_R1_SCOPED_RESEARCH_OPERATION_QUALIFICATION_SANDBOX_PASS" and v["independent_runner_certified"] is False and v["live_clock_resource_contract_joined"] is True and v["scoped_research_authority_policy_bound"] is True and v["actual_read_operation_executed"] is False and v["authority"] is False and v["execution_permission"] is False and v["current_native_execution_eligibility"]=="HOLD" and v["policy_blob"]==POLICY_BLOB and v["policy_sha256"]==POLICY_SHA,"r59i_report")
    need(v["eligible_fixed_local_read_observations"]==2 and v["service_observations"]==v["worker_reobservations"]==20 and v["fixture_refusals"]==16 and pa["members"]==356 and pa["exact_git_bytes"] is True and pa["policy_blob"]==POLICY_BLOB,"r59i_parent")
    native=mod(repo,"r58_bounded_native_research_contract_independent").audit(repo,root,d,head)
    need(native==read(d/"r58-independent-result.json")["independent_audit"] and native["boot"]==v["fresh_boot"],"r59i_r58_reconstruction")
    stats={};prior_cases=[];extra_cases=[];semantic=[]
    for mode in MODES:
        wd=d/("r53-"+mode);sd=d/("r57-service-"+mode);bd=read(sd/"binding.json");meter=read(sd/"meter.json");anchor=read(d/("supervisor-anchor-"+mode+".json"))["anchor"]
        rb=(wd/"reservation.jsonl").read_bytes().splitlines(keepends=True);qb=(wd/"qualification.jsonl").read_bytes().splitlines(keepends=True)
        data=(sd/"r59-qualification.jsonl").read_bytes();rows=[json.loads(x) for x in data.splitlines()]
        need(len(rows)==10 and data==b"".join(raw(x) for x in rows) and bd["head"]==head and bd["scope"]["boot_id"]==native["boot"],"r59i_domain")
        logs=[json.loads(x) for x in (sd/"service.jsonl").read_bytes().splitlines()]
        vs=[x for x in logs if x["reply"].get("ok") is True and x["reply"]["op"]=="verify"]
        need(len(vs)==10,"r59i_service_domain")
        positive=0;statuses=[];prev=None;prior_start=len(prior_cases);extra_start=len(extra_cases)
        def reject(target,name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));target.append(dict(mode=mode,case=name,reason=reason))
            else:raise ValueError("unexpected_accept:"+name)
        for i,(nr,nq) in enumerate(STAGES):
            row=read(wd/("checkpoint-%02d.json"%i));reply=row["verify"];u=read(wd/("r59-use-%02d.json"%i))
            req=dict(op="verify",scope=bd["scope"],expected=reply["checkpoint_tip"],reservation=b"".join(rb[:nr]).hex(),qualification=b"".join(qb[:nq]).hex(),context=row["context"])
            obs=rows[i];cur=u["current"];log=vs[i]
            need(obs==reply["r59_qualification"] and log["reply"]==reply and log["request_sha256"]==pin(req) and u["index"]==i and u["service_qualification_sha256"]==pin(obs) and obs["subject"]==cur["subject"],"r59i_exact_receipts")
            for x in (obs,cur):
                a=inspect(ds,pol,anchor,head,mode,req,reply,x,meter["service_pid"],i)
                replay=old.evaluate(ds,pol,anchor,head,mode,req,reply,x["subject"],x["clock_first"],x["clock_last"],x["resource_sample"],x["service_cpu_usec"],OP,req["expected"])
                need(replay==x and a["eligible"]==(i==8) and row["first"]["boot_after_ns"]<=x["clock_first"]["boot_before_ns"]<=x["clock_last"]["boot_after_ns"]<=row["last"]["boot_before_ns"],"r59i_reconstruction")
            need(obs["clock_last"]["boot_after_ns"]<=cur["clock_first"]["boot_before_ns"] and all(obs["resource_sample"]["cpu"][k]<=cur["resource_sample"]["cpu"][k] for k in cur["resource_sample"]["cpu"]) and obs["service_cpu_usec"]==cur["service_cpu_usec"] and obs["service_cpu_usec"]<=meter["service_cpu_usec"],"r59i_fresh_use")
            need(prev is None or prev["clock_last"]["boot_after_ns"]<=obs["clock_first"]["boot_before_ns"],"r59i_monotone")
            if i==8:
                auth=cur["subject"];a=cur["clock_first"];z=cur["clock_last"];sample=cur["resource_sample"]
                def test(pol0=pol,auth0=auth,a0=a,z0=z,s0=sample,op=OP,tip=req["expected"],cpu=cur["service_cpu_usec"]):
                    return old.evaluate(ds,pol0,anchor,head,mode,req,reply,auth0,a0,z0,s0,cpu,op,tip)
                reject(prior_cases,"arbitrary_operation",lambda:test(op="ARBITRARY_READ"),"HOLD:r59_operation")
                reject(prior_cases,"policy_substitution",lambda:test(pol0=dict(pol,network_allowed=True)),"HOLD:r59_policy_pin")
                reject(prior_cases,"stale_checkpoint",lambda:test(tip="0"*64),"HOLD:r59_checkpoint_tip")
                reject(prior_cases,"foreign_principal",lambda:test(auth0=dict(auth,peer_uid=0)),"HOLD:r59_principal")
                reject(prior_cases,"foreign_scope",lambda:test(s0=dict(sample,boot_id="0"*36)),"HOLD:r59_sample_scope")
                reject(prior_cases,"stale_clock",lambda:test(a0=obs["clock_first"],s0=sample,z0=obs["clock_last"]),"HOLD:r59_sample_interval")
                for name,x in (("service_budget_exceeded",test(cpu=pol["service_cpu_limit_usec"]+1)),("cpu_exhausted",test(s0=dict(sample,cpu=dict(sample["cpu"],usage_usec=CPU))))):
                    need(x["scoped_research_operation_eligible"] is False and "RESOURCE_POLICY_INSUFFICIENT" in x["obstructions"],"r59i_prior_budget_refusal")
                    prior_cases.append(dict(mode=mode,case=name,reason="RESOURCE_POLICY_INSUFFICIENT"))
                need(u["refusals"]==[{k:v for k,v in x.items() if k!="mode"} for x in prior_cases[prior_start:]],"r59i_prior_refusals")
                def check(x):return inspect(ds,pol,anchor,head,mode,req,reply,x,meter["service_pid"],i)
                def mutate(key,value):
                    x=copy.deepcopy(cur);x[key]=value;return x
                foreign="optimized" if mode=="normal" else "normal"
                other=read(d/("r53-"+foreign)/"r59-use-08.json")["current"]
                reject(extra_cases,"actual_foreign_invocation",lambda:check(other),"HOLD:r59i_subject")
                reject(extra_cases,"actual_prior_checkpoint_observation",lambda:check(prev),"HOLD:r59i_subject")
                reject(extra_cases,"forged_operation_subject",lambda:check(mutate("subject",dict(auth,operation="SHELL"))),"HOLD:r59i_subject")
                reject(extra_cases,"authority_promotion",lambda:check(mutate("execution_permission",True)),"HOLD:r59i_nonpromotion")
                reject(extra_cases,"contract_digest_substitution",lambda:check(mutate("contract_digest","0"*64)),"HOLD:r59i_contract")
                reject(extra_cases,"qualification_tip_substitution",lambda:check(mutate("qualification_tip","0"*64)),"HOLD:r59i_pair")
                reject(extra_cases,"resource_scope_substitution",lambda:check(mutate("resource_sample",dict(sample,boot_id="other"))),"HOLD:r59i_scope")
                reject(extra_cases,"clock_classification_forgery",lambda:check(mutate("clock_windows",["EXPIRED","EXPIRED"])),"HOLD:r59i_clock_result")
                reject(extra_cases,"resource_arithmetic_forgery",lambda:check(mutate("resource",dict(cur["resource"],cpu_remaining_usec=0))),"HOLD:r59i_resource")
                reject(extra_cases,"diagnostic_accounting_forgery",lambda:check(mutate("diagnostic",dict(cur["diagnostic"],accounting={}))),"HOLD:r59i_accounting")
            else:need(u["refusals"]==[],"r59i_unexpected_refusals")
            positive+=int(cur["scoped_research_operation_eligible"]);statuses.append(cur["status"]);prev=cur
        need(positive==1 and len(prior_cases)-prior_start==8 and len(extra_cases)-extra_start==10,"r59i_count")
        total=sum(meter[x] for x in ("native_cpu_usec","service_cpu_usec","supervisor_cpu_usec"))
        need(total==meter["total_cpu_usec"] and 0<total<=CPU and 0<meter["elapsed_ns"]<=WALL and 0<meter["service_cpu_usec"]<=pol["service_cpu_limit_usec"] and 0<meter["supervisor_cpu_usec"]<=pol["supervisor_cpu_reserve_usec"],"r59i_budget")
        stats[mode]=dict(scope=bd["scope"],service_observations=10,worker_reobservations=10,eligible_observations=positive,fixture_refusals=8,statuses=statuses,
            qualification_chain_sha256=h(data),total_cpu_usec=total,elapsed_ns=meter["elapsed_ns"],service_cpu_usec=meter["service_cpu_usec"],supervisor_cpu_usec=meter["supervisor_cpu_usec"])
        semantic.append(dict(mode=mode,statuses=statuses,positive_stage=8,operation=OP,actual_read_operation_executed=False))
    need(stats==v["mode_stats"] and len(prior_cases)==16 and len(extra_cases)==20,"r59i_final")
    return dict(boot=native["boot"],mode_stats=stats,semantic=semantic,prior_refusals=prior_cases,additional_fixture_refusals=extra_cases)
def parent_bytes(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="343ce3487788b63579bb6b765879a3582e1b395d","r59i_parent_receipt")
    need(v["status"]=="R59_R1_SCOPED_RESEARCH_OPERATION_QUALIFICATION_SANDBOX_PASS" and v["tested_head"]==TESTED and v["run_id"]=="48783798573" and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==381 and h(archive.read_bytes())==ZIP,"r59i_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"r59i_runner")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==381 and set(names)==set(v["files"]) and z.testzip() is None,"r59i_parent_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"r59i_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r59i_parent_bytes:"+n)
    need(all(v[k]==x for k,x in read(d/"r59-result.json").items()),"r59i_receipt_binding")
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    fixed_policy(repo)
    put(out/"r59-independent-parent-bytes.json",dict(members=381,crc=True,archive_sha256=ZIP,exact_git_bytes=True,authority=False,execution_permission=False))
def parent_audit(repo,root,out):
    a=audit(repo,root,repo/P,TESTED);v=read(repo/P/"receipt.json");b=read(out/"r59-independent-parent-bytes.json")
    need(a["boot"]==BOOT and a["mode_stats"]==v["mode_stats"] and b["members"]==381 and b["exact_git_bytes"] is True,"r59i_parent_reconstruction")
    put(out/"r59-independent-parent-audit.json",dict(**b,**a))
def finish(repo,root,out):
    a=audit(repo,root,out,os.environ["GITHUB_SHA"]);pa=read(out/"r59-independent-parent-audit.json")
    need(pa["members"]==381 and pa["exact_git_bytes"] is True and a["boot"]==boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"r59i_fresh_runner")
    for n in ("semantic","prior_refusals","additional_fixture_refusals"):need(a[n]==pa[n],"r59i_fresh_semantic:"+n)
    for mode in MODES:need(a["mode_stats"][mode]["scope"]["boot_id"]!=pa["mode_stats"][mode]["scope"]["boot_id"] and a["mode_stats"][mode]["qualification_chain_sha256"]!=pa["mode_stats"][mode]["qualification_chain_sha256"],"r59i_no_history_reuse")
    v=read(out/"r59-result.json");v.update(status="R59_R1_SCOPED_RESEARCH_OPERATION_QUALIFICATION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=381,parent_sandbox_exact_git_bytes=True,independent_service_observations=20,
        independent_worker_reobservations=20,independent_eligible_fixed_local_read_observations=2,prior_refusals_rederived=16,additional_fixture_refusals=20,independent_audit=a)
    put(out/"r59-independent-result.json",v)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent-bytes":parent_bytes(*map(Path,sys.argv[2:]))
    elif op=="parent-audit":parent_audit(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
