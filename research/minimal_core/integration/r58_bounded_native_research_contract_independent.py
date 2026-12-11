"""R58 independent reconstruction of bounded Native research contract lifecycles.
Stored observations are historical evidence, not a current grant or a production issuer.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r58-r2-48779996186-1/"
PIN="d6401a144fc6529a89b74b2072e253a5ecb45453"
TESTED="2aadc1aaadff55ae419d7794bb976712b6a151f2"
ZIP="225c2c81e8b981fdde63a7263cbc779c56b64de04311238563204f4c6c8bef2b"
BOOT="8cef6a13-4922-4119-88d4-de9b0e05e014"
RUNNER="GitHub Actions 1000448318"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
ISSUER="R58_FIXED_CI_RESEARCH_ISSUER";ROLE="r58_research_issuer"
MODES=("normal","optimized")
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
def nonauthority(x):
    need(x["authority"] is False and x["execution_permission"] is False,"HOLD:r58i_nonpromotion")
def policy(bd,anchor,mode,head):
    return dict(schema="r58-fixed-research-issuer-policy-v1",issuer=ISSUER,role=ROLE,head=head,mode=mode,
        scope=bd["scope"],anchor_sha256=pin(anchor),publication_floor=FLOOR,contract_domain=["native_research_non_effect"],
        requested_capabilities=[],max_renewals=1,max_invocation_wall_ms=240000,wall_deadline_ms=anchor["start"]["wall_ns"]//1000000+240000,
        governance_scope="fixed_ci_research_only",historical_archive_mutation=False,production_issuer_authenticated=False,authority=False,execution_permission=False)
def initial(t,m,pol,kind,at,end):
    lineage="r58-"+kind+"-"+pin(pol)
    c=t.build_mission_contract(mission_id=lineage,lineage_id=lineage,revision=0,parent_contract_digest="",issuer_id=ISSUER,issuer_role=ROLE,
        governance_root_digest=pin(pol),purpose="Observe and validate bounded Native research contract conditions without effects",
        success_criteria=["contract_and_receipts_validate"],failure_criteria=["source_or_scope_binding_failed"],invariants=["append_only","lower_authority_preserved"],
        prohibited_outcomes=["host_invoke","external_effect","memory_overwrite","production_promotion"],
        resource_envelope=t.build_resource_envelope(max_total_cost=1,max_cycle_cost=1,max_cycles_before_renewal=1,max_active_goals=1,max_goal_count=1,cost_unit="research_contract_only"),
        authority_scope=t.build_authority_scope(domain_scope=["native_research_non_effect"],requested_capabilities=[]),
        renewal_policy=t.build_renewal_policy(max_renewals=int(kind=="primary"),renewal_window_ms=240000,authorized_roles=[ROLE],allow_resource_increase=False),
        override_policy=t.build_override_policy({ROLE:["renew","terminate"]}),
        evidence_policy=t.build_evidence_policy(completion_roles=[ROLE],failure_roles=[ROLE],invariant_roles=[ROLE]),goal_policy=t.build_goal_policy(),
        created_at_ms=at,valid_from_ms=at,expires_at_ms=end)
    return c,m.build_initial_mission_state(c,now_ms=at)
def validate(t,m,pol,c,s):
    need(c["issuer_id"]==ISSUER and c["issuer_role"]==ROLE and c["governance_root_digest"]==pin(pol),"HOLD:r58i_issuer")
    need(not t.validate_mission_contract(c) and not m.validate_mission_state(s,c),"HOLD:r58i_native")
    need(c["non_authority"]==t.NON_AUTHORITY_FLAGS and c["authority_scope"]["domain_scope"]==["native_research_non_effect"] and c["authority_scope"]["requested_capabilities"]==[] and all(v is False for k,v in c["authority_scope"].items() if k.endswith("_granted")),"HOLD:r58i_nonpromotion")
    need(c["expires_at_ms"]<=pol["wall_deadline_ms"] and c["revision"] in (0,1) and s["used_cost"]==0 and s["completed_cycles"]==0,"HOLD:r58i_envelope")
def bind(mods,e,reply,pol,prev,i,local,row):
    t,m,l,n=mods
    need(e["sha256"]==pin({k:v for k,v in e.items() if k!="sha256"}) and e["schema"]=="r58-native-research-contract-event-v1" and e["index"]==i and e["prev"]==prev,"HOLD:r58i_chain")
    need(e["policy"]==pol and e["checkpoint_tip"]==reply["checkpoint_tip"] and e["context"]==reply["context"]==row["context"] and e["store_id"]==reply["store_id"] and reply["first"]["scope"]==reply["last"]["scope"]==pol["scope"],"HOLD:r58i_binding")
    nonauthority(e);nonauthority(reply)
    need(e["production_contract_renewed"] is False,"HOLD:r58i_nonpromotion")
    c,s=e["contract"],e["state"];validate(t,m,pol,c,s)
    a=e["observed"]
    need(a["boot_id"]==local["boot_id"]==pol["scope"]["boot_id"] and row["first"]["boot_after_ns"]<=reply["first"]["observed_ns"]<=reply["last"]["observed_ns"]<=a["boot_before_ns"]<=a["boot_after_ns"]<=local["boot_before_ns"]<=local["boot_after_ns"]<=row["last"]["boot_before_ns"] and a["wall_ms"]<=local["wall_ms"],"HOLD:r58i_clock")
    need(c["valid_from_ms"]<=a["wall_ms"]<=local["wall_ms"]<c["expires_at_ms"] and e["clock_window"]==n.clock_window(c,a["wall_ms"])==n.clock_window(c,local["wall_ms"])=="IN_WINDOW","HOLD:r58i_window")
    active=s["lifecycle_state"]=="active"
    need(s["lifecycle_state"]==("terminated" if i==9 else "active") and active==e["contract_condition_met"],"HOLD:r58i_lifecycle")
    return dict(contract_condition_met=active,local_clock_window="IN_WINDOW",local_clock=local,contract_digest=c["mission_contract_digest"],lifecycle_state=s["lifecycle_state"],authority=False,execution_permission=False,production_clock_validated=False)
def command(m,c,s,pol,e,kind,expiry=None):
    args=dict(policy_sha256=pin(pol),checkpoint_tip=e["checkpoint_tip"])
    if kind=="renew":args["requested_expiry_ms"]=expiry
    return m.build_mission_command(contract=c,state=s,actor_id=ISSUER,actor_role=ROLE,command=kind,
        reason="fixed scoped research lifecycle transition" if kind=="renew" else "fixed research invocation closure",
        issued_at_ms=e["observed"]["wall_ms"],payload=args)
def renew(mods,c,s,pol,e,cmd,expiry,envelope=None):
    t,m,l,n=mods;at=e["observed"]["wall_ms"]
    need(cmd["actor_id"]==ISSUER and cmd["actor_role"]==ROLE and cmd["payload"]==dict(policy_sha256=pin(pol),checkpoint_tip=e["checkpoint_tip"],requested_expiry_ms=expiry) and cmd["issued_at_ms"]==at,"HOLD:r58_renewal_issuer")
    need(n.clock_window(c,at)=="IN_WINDOW" and s["lifecycle_state"]=="active" and c["expires_at_ms"]<expiry<=pol["wall_deadline_ms"],"HOLD:r58i_renewal_window")
    return l.build_successor_mission_contract(parent_contract=c,parent_state=s,renewal_command=cmd,created_at_ms=at,valid_from_ms=at,expires_at_ms=expiry,resource_envelope=envelope)
def rehash(e):e["sha256"]=pin({k:v for k,v in e.items() if k!="sha256"});return e
def audit(repo,root,d,head):
    old=mod(repo,"r58_bounded_native_research_contract_r2");mods=old.runtime(root);t,m,l,n=mods
    v=read(d/"r58-result.json")
    need(v["status"]=="R58_R2_BOUNDED_NATIVE_RESEARCH_CONTRACT_SANDBOX_PASS" and v["independent_runner_certified"] is False and v["source_main"]==old.ROOT_SHA and v["r1_obstruction_revalidated"] is True and v["fixed_native_bootstrap_verified"] is True and v["genuine_native_contract_api"] is True and v["local_live_contract_condition_constructed"] is True,"r58i_report")
    nonauthority(v)
    need(v["production_issuer_authenticated"] is False and v["production_contract_renewed"] is False and v["production_clock_validated"] is False and v["production_resource_policy"]=="HOLD" and v["current_native_execution_eligibility"]=="HOLD" and v["native_reservation"] is False and v["historical_native_contract_unchanged"] is True,"r58i_scope")
    need(v["actual_issues"]==v["actual_renewals"]==v["actual_revocations"]==v["actual_expiry_observations"]==2 and v["positive_contract_observations"]==v["refusal_checks"]==18,"r58i_counts")
    na=mod(repo,"r57_live_native_qualification_checkpoint_independent").live_audit(repo,d,head)
    nrep=read(d/"r57-independent-result.json")
    need(na==nrep["independent_audit"] and na["mode_stats"]==v["native_checkpoint_mode_stats"] and na["boot"]==v["fresh_boot"],"r58i_native_checkpoint_reconstruction")
    pa=read(d/"r58-parent-audit.json");ob=read(d/"r58-r1-obstruction.json")
    need(pa["members"]==326 and pa["exact_git_bytes"] is True and ob["members"]==31 and ob["exact_git_bytes"] is True and ob["native_contract_evaluation_not_reached"] is True,"r58i_retained_parents")
    stats={};refusals=[];extra=[];semantic=[];chains={}
    for mode in MODES:
        wd=d/("r53-"+mode);sd=d/("r57-service-"+mode)
        bd=read(sd/"binding.json");anchor=read(d/("supervisor-anchor-"+mode+".json"))["anchor"];pol=policy(bd,anchor,mode,head)
        bs=read(d/("r58-r2-bootstrap-"+mode+".json"))
        need(bs["mode"]==mode and bs["boot_id"]==na["boot"] and bs["fixed_bootstrap"] is True and bs["isolated"] is True and bs["common_service"]=="research/minimal_core/r52/common_service.py","r58i_bootstrap")
        data=(sd/"r58-contracts.jsonl").read_bytes();es=[json.loads(x) for x in data.splitlines()]
        need(len(es)==10 and data==b"".join(raw(x) for x in es),"r58i_chain_domain")
        logs=[json.loads(x) for x in (sd/"service.jsonl").read_bytes().splitlines()]
        replies=[x["reply"] for x in logs if x["reply"].get("ok") is True and x["reply"]["op"]=="verify"]
        need(len(replies)==10 and [x["records"] for x in replies]==list(range(1,11)),"r58i_service_domain")
        rows=[read(wd/("checkpoint-%02d.json"%i)) for i in range(10)]
        uses=[read(wd/("r58-use-%02d.json"%i)) for i in range(10)]
        prev="0"*64;prior=None;probe=None;last=None;positive=0;action_list=[];begin=len(refusals);extra_begin=len(extra)
        def reject(target,name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));target.append(dict(mode=mode,case=name,reason=reason))
            else:raise ValueError("unexpected_accept:"+name)
        for i,e in enumerate(es):
            row=rows[i];u=uses[i];reply=replies[i];loc=u["result"]["local_clock"];at=e["observed"]["wall_ms"]
            need(row["verify"]==reply and reply["r58_contract_receipt"]==e and u["index"]==i and u["receipt_sha256"]==e["sha256"] and u["checkpoint_tip"]==e["checkpoint_tip"],"r58i_exact_receipt")
            need(last is None or (last["wall_ms"]<=at and last["boot_after_ns"]<=e["observed"]["boot_before_ns"]),"r58i_monotone")
            checked=bind(mods,e,reply,pol,prev,i,loc,row);need(checked==u["result"],"r58i_worker_result")
            c,s=e["contract"],e["state"];cmd=decision=None;action="observe";expected_refusals=[];expected_uses=[]
            if i==0:
                action="issue";a,b=initial(t,m,pol,"primary",at,min(at+120000,pol["wall_deadline_ms"]))
                expected_uses=[dict(case="private_contract_uid_denial",reason="PermissionError")]*3
                for f in expected_uses:refusals.append(dict(mode=mode,**f))
            elif i==2:
                action="renew";oc,os0=prior["contract"],prior["state"];expiry=min(at+180000,pol["wall_deadline_ms"])
                cmd=command(m,oc,os0,pol,e,"renew",expiry)
                a=renew(mods,oc,os0,pol,e,cmd,expiry);b=l.build_successor_mission_state(parent_state=os0,successor_contract=a,now_ms=at)
                need(a["revision"]==oc["revision"]+1==1 and a["parent_contract_digest"]==oc["mission_contract_digest"] and b["predecessor_state_digest"]==os0["mission_state_digest"],"r58i_revision")
                need(all(a[k]==oc[k] for k in ("mission_id","lineage_id","governance_root_digest","authority_scope","resource_envelope","renewal_policy","override_policy","non_authority","boundary")),"r58i_tighten")
                start=len(refusals)
                forged=copy.deepcopy(cmd);forged["actor_id"]="untrusted-worker";forged["mission_command_digest"]=t.command_digest(forged)
                reject(refusals,"forged_actor_with_valid_digest",lambda:renew(mods,oc,os0,pol,e,forged,expiry),"HOLD:r58_renewal_issuer")
                stale=copy.deepcopy(cmd);stale["source_state_digest"]="0"*64;stale["mission_command_digest"]=t.command_digest(stale)
                reject(refusals,"stale_state",lambda:renew(mods,oc,os0,pol,e,stale,expiry),"command_source_state_stale")
                reject(refusals,"resource_increase",lambda:renew(mods,oc,os0,pol,e,cmd,expiry,dict(oc["resource_envelope"],max_total_cost=2.0)),"renewal_resource_increase_forbidden:max_total_cost")
                expected_refusals=[{k:x[k] for k in ("case","reason")} for x in refusals[start:]]
                start=len(refusals)
                reject(refusals,"old_receipt",lambda:old.receipt_check(mods,prior,reply,pol,prior["prev"],prior["index"],loc),"HOLD:r58_receipt_binding")
                x=copy.deepcopy(e);x["execution_permission"]=True;rehash(x)
                reject(refusals,"authority_promotion",lambda:old.receipt_check(mods,x,reply,pol,prev,i,loc),"HOLD:r58_nonpromotion")
                x=copy.deepcopy(e);x["contract"]["issuer_id"]="forged";x["contract"]["mission_contract_digest"]=t.contract_digest(x["contract"])
                x["state"]["contract_digest"]=x["contract"]["mission_contract_digest"];x["state"]["mission_state_digest"]=t.state_digest(x["state"]);rehash(x)
                reject(refusals,"issuer_substitution",lambda:old.receipt_check(mods,x,reply,pol,prev,i,loc),"HOLD:r58_issuer")
                expected_uses=[{k:x[k] for k in ("case","reason")} for x in refusals[start:]]
            elif i==9:
                action="revoke";a=prior["contract"]
                cmd=command(m,a,prior["state"],pol,e,"terminate")
                decision=l.evaluate_mission_lifecycle(contract=a,state=prior["state"],now_ms=at,command=cmd)
                b=l.apply_mission_decision(contract=a,state=prior["state"],decision=decision)["result_state"]
                need(decision["reason"]=="explicit_command:terminate" and b["lifecycle_state"]=="terminated","r58i_revoke")
            else:a,b=prior["contract"],prior["state"]
            need(c==a and s==b and e["action"]==action and e["command"]==cmd and e["decision"]==decision and e["refusals"]==expected_refusals and u["refusals"]==expected_uses,"r58i_transition_reconstruction")
            if i==5:
                pc,ps=initial(t,m,pol,"expiry-probe",at,min(at+100,pol["wall_deadline_ms"]))
                probe=dict(action="issue",contract=pc,state=ps,observed=e["observed"],clock_window="IN_WINDOW",decision=None)
                need(e["expiry_probe"]==probe and pc["mission_id"]!=c["mission_id"] and n.clock_window(pc,at)=="IN_WINDOW","r58i_probe_issue")
            elif i==6:
                pc,ps=probe["contract"],probe["state"];pd=l.evaluate_mission_lifecycle(contract=pc,state=ps,now_ms=at)
                end=l.apply_mission_decision(contract=pc,state=ps,decision=pd)["result_state"]
                need(n.clock_window(pc,at)=="EXPIRED" and pd["reason"]=="mission_contract_expired" and end["lifecycle_state"]=="renewal_required","r58i_probe_expiry")
                need(e["expiry_probe"]==dict(action="expire",contract=pc,state=end,observed=e["observed"],clock_window="EXPIRED",decision=pd),"r58i_probe_reconstruction")
            else:need(e["expiry_probe"] is None,"r58i_probe_domain")
            positive+=int(checked["contract_condition_met"]);action_list.append(action);prev=e["sha256"];prior=e;last=e["observed"]
        need(positive==9 and len(refusals)-begin==9,"r58i_positive_count")
        def test(i,e=None,loc=None):
            return bind(mods,es[i] if e is None else e,replies[i],pol,"0"*64 if i==0 else es[i-1]["sha256"],i,uses[i]["result"]["local_clock"] if loc is None else loc,rows[i])
        other="optimized" if mode=="normal" else "normal"
        foreign=json.loads((d/("r57-service-"+other)/"r58-contracts.jsonl").read_bytes().splitlines()[0])
        reject(extra,"actual_other_worker_receipt",lambda:test(0,foreign),"HOLD:r58i_binding")
        reject(extra,"actual_old_revision_receipt",lambda:test(2,es[1]),"HOLD:r58i_chain")
        x=copy.deepcopy(es[2]);x["checkpoint_tip"]="0"*64;rehash(x)
        reject(extra,"checkpoint_substitution",lambda:test(2,x),"HOLD:r58i_binding")
        x=copy.deepcopy(es[2]);x["execution_permission"]=True;rehash(x)
        reject(extra,"contract_as_effect_authority",lambda:test(2,x),"HOLD:r58i_nonpromotion")
        x=copy.deepcopy(es[2]);x["contract"]["issuer_id"]="untrusted";x["contract"]["mission_contract_digest"]=t.contract_digest(x["contract"])
        x["state"]["contract_digest"]=x["contract"]["mission_contract_digest"];x["state"]["mission_state_digest"]=t.state_digest(x["state"]);rehash(x)
        reject(extra,"untrusted_issuer_valid_digests",lambda:test(2,x),"HOLD:r58i_issuer")
        loc=dict(uses[2]["result"]["local_clock"],boot_id="0"*36)
        reject(extra,"foreign_boot_use",lambda:test(2,loc=loc),"HOLD:r58i_clock")
        loc=dict(uses[2]["result"]["local_clock"],wall_ms=es[2]["contract"]["expires_at_ms"])
        reject(extra,"expired_use_boundary",lambda:test(2,loc=loc),"HOLD:r58i_window")
        x=copy.deepcopy(es[9]);x["state"]=es[8]["state"];x["contract_condition_met"]=True;rehash(x)
        reject(extra,"revoked_reopen",lambda:test(9,x),"HOLD:r58i_lifecycle")
        x=copy.deepcopy(es[2]);x["action"]="forged"
        reject(extra,"tampered_chain",lambda:test(2,x),"HOLD:r58i_chain")
        c,s=es[3]["contract"],es[3]["state"];at=es[3]["observed"]["wall_ms"]
        cmd=command(m,c,s,pol,es[3],"renew",c["expires_at_ms"])
        reject(extra,"renewal_limit",lambda:l.build_successor_mission_contract(parent_contract=c,parent_state=s,renewal_command=cmd,created_at_ms=at,valid_from_ms=at,expires_at_ms=c["expires_at_ms"]),"renewal_limit_reached")
        need(len(extra)-extra_begin==10,"r58i_extra_count")
        stats[mode]=dict(issues=1,renewals=1,revocations=1,expiries=1,positive_contract_observations=positive,refusals=9,receipt_tip=prev,contract_chain_sha256=h(data),scope=bd["scope"],final_lifecycle_state="terminated")
        chains[mode]=dict(primary_lineage=es[0]["contract"]["lineage_id"],successor_digest=es[2]["contract"]["mission_contract_digest"],receipt_tip=prev)
        semantic.append(dict(mode=mode,actions=action_list,revisions=[x["contract"]["revision"] for x in es],conditions=[x["contract_condition_met"] for x in es],probe=["IN_WINDOW","EXPIRED"],terminal="terminated"))
    need(stats==v["mode_stats"] and chains["normal"]["primary_lineage"]!=chains["optimized"]["primary_lineage"] and len(refusals)==18 and len(extra)==20,"r58i_final_domain")
    return dict(boot=na["boot"],mode_stats=stats,native_checkpoint_mode_stats=na["mode_stats"],chains=chains,semantic=semantic,prior_refusals=refusals,additional_fixture_refusals=extra)
def parent_bytes(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="3bb03943041c41391d89707fb1a458cdccdbea0e","parent_receipt_pin")
    need(v["status"]=="R58_R2_BOUNDED_NATIVE_RESEARCH_CONTRACT_SANDBOX_PASS" and v["tested_head"]==TESTED and v["run_id"]=="48779996186" and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==353 and h(archive.read_bytes())==ZIP,"parent_scope")
    need(os.environ["RUNNER_NAME"]!=RUNNER and boot()!=BOOT,"independent_runner")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==353 and set(names)==set(v["files"]) and z.testzip() is None,"parent_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"parent_exact:"+n)
    need(all(v[k]==x for k,x in read(d/"r58-result.json").items()),"parent_result_receipt")
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    put(out/"r58-independent-parent-bytes.json",dict(members=353,crc=True,exact_git_bytes=True,archive_sha256=ZIP,tested_head=TESTED,authority=False,execution_permission=False))
def parent_audit(repo,root,out):
    a=audit(repo,root,repo/P,TESTED);v=read(repo/P/"receipt.json");b=read(out/"r58-independent-parent-bytes.json")
    need(a["boot"]==BOOT and a["mode_stats"]==v["mode_stats"] and b["members"]==353 and b["exact_git_bytes"] is True,"parent_reconstruction")
    put(out/"r58-independent-parent-audit.json",dict(**b,**a))
def finish(repo,root,out):
    a=audit(repo,root,out,os.environ["GITHUB_SHA"]);pa=read(out/"r58-independent-parent-audit.json")
    need(pa["exact_git_bytes"] is True and pa["members"]==353 and a["boot"]==boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    for k in ("semantic","prior_refusals","additional_fixture_refusals"):need(a[k]==pa[k],"fresh_semantics:"+k)
    for mode in MODES:
        need(a["chains"][mode]["primary_lineage"]!=pa["chains"][mode]["primary_lineage"] and a["chains"][mode]["receipt_tip"]!=pa["chains"][mode]["receipt_tip"] and a["mode_stats"][mode]["scope"]["boot_id"]!=pa["mode_stats"][mode]["scope"]["boot_id"],"no_historical_qualification_reuse")
    v=read(out/"r58-result.json")
    v.update(status="R58_R2_BOUNDED_NATIVE_RESEARCH_CONTRACT_INDEPENDENT_PASS",independent_runner_certified=True,independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],
        parent_sandbox_members=353,parent_sandbox_exact_git_bytes=True,independent_contract_receipts=20,independent_issues=2,independent_renewals=2,independent_revocations=2,independent_expiry_observations=2,independent_positive_contract_observations=18,prior_refusal_records_revalidated=18,additional_fixture_refusals=20,independent_audit=a)
    put(out/"r58-independent-result.json",v)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent-bytes":parent_bytes(*map(Path,sys.argv[2:]))
    elif op=="parent-audit":parent_audit(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
