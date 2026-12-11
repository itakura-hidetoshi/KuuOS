"""R53 independent replay of same-worker non-effect research qualification.
Stored samples are historical evidence; never a live permission or lease.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r53-r1-48764859016-1"
PIN="548d0838a6ca2711498a748ef3ea7c978dff4499"
TESTED="4a7a564bc93f6b0cc7f43ee823951d1eb08edb43"
ZIP="689623086bc4c8bfdde94a9b80a1d1ca85aa0029e8330b3858486ab164f3bd38"
BOOT="d6927f10-bc73-4994-9b97-5819121cb545"
RUNNER="GitHub Actions 1000448265"
MODES=("normal","optimized")
REASONS=("EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED")
QCOUNTS=(4,6,8);RCOUNTS=(3,5,7)
OBSTRUCTIONS=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"]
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
def domain(s):return {n:s[n] for n in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def prefix(es,n):return b"".join(raw(e) for e in es[:n])
def nonauthority(x):
    need(x["qualification"]=="HOLD" and x["authority"] is False and x["execution_permission"] is False and x["current_native_execution_eligibility"]=="HOLD","non_authority")
def bind_context(x,pair,sv,joint,mode,idx):
    need(x["scope"]==domain(pair["first"])==domain(pair["last"]),"HOLD:r53i_worker_scope")
    need(x["mode"]==mode and x["index"]==idx and x["source_plan_pin"]==pair["source_plan_pin"] and x["native_scope_pin"]==pair["scope_pin"] and x["native_observation_pin"]==pair["native_observation_pin"] and x["measurement_sha256"]==pair["measurement_sha256"],"HOLD:r53i_native_binding")
    need(x["anchor_sha256"]==pair["anchor_sha256"]==pin(sv["anchor"]),"HOLD:r53i_anchor")
    need(x["owner_gate_retained"] is True and x["same_confirmed_native_worker"] is True and pair["owner_gate_retained"] is True and pair["worker_multiprocessing_alive_both"] is True,"HOLD:r53i_owner_gate")
    need(joint["source_plan_pin"]==pair["source_plan_pin"] and joint["scope_pin"]==pair["scope_pin"] and joint["native_observation_pin"]==pair["native_observation_pin"] and joint["r36_measurement_sha256"]==pair["measurement_sha256"],"HOLD:r53i_joint_binding")
    need(joint["qualification"]=="HOLD" and joint["authority"] is False and joint["execution_permission"] is False and joint["local_native_contract_time_condition"] is False and joint["obstruction_reasons"]==OBSTRUCTIONS and x["qualification"]=="HOLD" and x["authority"] is False and x["execution_permission"] is False,"HOLD:r53i_nonpromotion")
    samples=x["samples"];need(samples and samples[0]==x["first"] and samples[-1]==x["last"],"HOLD:r53i_sample_domain")
    need(all(domain(s)==x["scope"] for s in samples),"HOLD:r53i_sample_scope")
    need(pair["first"]["boot_after_ns"]<=samples[0]["boot_before_ns"] and samples[-1]["boot_after_ns"]<=pair["last"]["boot_before_ns"],"HOLD:r53i_sample_interval")
    for a,b in zip(samples,samples[1:]):
        need(a["boot_after_ns"]<=b["boot_before_ns"] and all(a["cpu"][n]<=b["cpu"][n] for n in a["cpu"]),"HOLD:r53i_sample_order")
def inputs(d,mode):
    root=d/("r53-"+mode);xs=[read(root/("context-%d.json"%i)) for i in range(3)]
    sv=read(d/("supervisor-anchor-"+mode+".json"));ps=read(d/("live-headroom-"+mode+".json"))
    js={x["source_plan_pin"]:x for x in read(d/("joint-conditions-"+mode+".json"))}
    return root,sv,[(x,p,js[p["source_plan_pin"]]) for x,p in zip(xs,ps)]
def audit(repo,d,head):
    old=mod(repo,"r53_same_native_worker_qualification");r52,pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    native=mod(repo,"r46_historical_current_context_independent");r48=mod(repo,"r48_persistent_qualification_independent");r52i=mod(repo,"r52_qualification_context_composition_independent")
    v=read(d/"r53-result.json");old.require_flags(pub,cust,g,q,k,v)
    need(v["status"]=="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_SANDBOX_PASS" and v["independent_runner_certified"] is False and v["observed_remote_ref"]==head and v["source_main"]==old.MAIN and v["canonical_main_compatibility_observed"]==old.CANONICAL and v["actual_same_native_worker_contexts"]==6 and v["positive_diagnostic_issues"]==6 and v["terminal_states"]==6 and v["refusal_count"]==36 and v["actual_native_resource_evaluations"]==48 and v["no_separate_diagnostic_worker"] is True and v["actual_native_worker_qualification"] is False,"report_scope")
    na=native.audit(repo,d,head);boot=na["boot"];need(boot==v["fresh_boot"] and boot!=old.BOOT,"fresh_boot")
    hist=r52i.history(repo,head);need(v["publication_floor"]==hist["publication_sha256"],"publication_floor")
    pa=read(d/"r53-parent-audit.json");need(pa["members"]==310 and pa["exact_git_bytes"] is True and pa["parent_additional_refusals_rederived"]==24,"parent_audit")
    rows=[];stats={};semantic=[];faults=[]
    def refuse(mode,idx,name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));faults.append(dict(mode=mode,index=idx,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        root,sv,triples=inputs(d,mode);rb=(root/"reservation.jsonl").read_bytes();qb=(root/"qualification.jsonl").read_bytes()
        rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
        need(len(rs)==7 and len(qs)==8 and len(triples)==3 and rs[0]["payload"]["anchor"]==sv["anchor"],"journal_domain")
        meter=read(d/("cgroup-"+mode+".json"));scope=domain(rs[0]["payload"]["sample"])
        need(scope["boot_id"]==meter["boot_id"]==boot and scope["cgroup"]==meter["cgroup"] and scope["inode"]==meter["inode"] and meter["drained"] is True and meter["exit_code"]==0 and scope["boot_id"]!=hist["historical_scopes"][mode]["boot_id"],"meter_scope")
        all_samples=[];before_r=rs[0]["sha256"];before_q=qs[0]["sha256"];entries={};plans=[]
        for i,(x,pair,joint) in enumerate(triples):
            bind_context(x,pair,sv,joint,mode,i);nonauthority(x)
            need(x["scope"]==scope and len(x["samples"])==(8,7,6)[i],"sample_count")
            for s in x["samples"]:
                j.check_sample(s)
                need(all(pair["first"]["cpu"][n]<=s["cpu"][n]<=pair["last"]["cpu"][n]<=meter["end_cpu"][n] for n in s["cpu"]),"sample_counter")
            all_samples.extend(x["samples"])
            rn=RCOUNTS[i];qn=QCOUNTS[i];b=prefix(rs,rn);z=prefix(qs,qn);rt=rs[rn-1]["sha256"];qt=qs[qn-1]["sha256"];ri=1+2*i;qi=1 if i==0 else QCOUNTS[i-1]
            rid=x["reservation_id"];reserve=rs[ri]["payload"];close=rs[ri+1]["payload"];issue=qs[qi]["payload"];end=qs[qn-1]["payload"]
            demand=reserve["op"]["demand"];need(reserve["op"]["kind"]=="reserve" and demand==dict(cpu_usec=1000000,elapsed_ns=2000000000),"reserve_domain")
            need(rid==pin(dict(scope=scope,anchor=sv["anchor"],seq=ri,demand=demand)) and close["op"]==dict(kind="cancel",id=rid),"reservation_identity")
            need(x["reservation_start_tip"]==before_r and x["qualification_start_tip"]==before_q and x["reserve_tip"]==rs[ri]["sha256"] and x["reservation_tip"]==rt and x["qualification_tip"]==qt,"tip_chain")
            # Independent whole-group accounting for every cancelled reservation.
            used=dict(cpu_usec=close["sample"]["cpu"]["usage_usec"]-reserve["sample"]["cpu"]["usage_usec"],elapsed_ns=close["sample"]["boot_after_ns"]-reserve["sample"]["boot_after_ns"])
            need(all(0<=used[n]<=demand[n] for n in demand),"observed_demand")
            acc=close["result"]["accounting"];unused={n:demand[n]-used[n] for n in demand}
            need(acc==dict(requested=demand,consumed_group_delta=used,unused=unused,overrun=dict(cpu_usec=0,elapsed_ns=0)) and close["result"]["released"]==unused and close["result"]["research_reservation_open"] is False and close["result"]["overrun_latched"] is False,"accounting")
            snap=ind.expected_snapshot(r48,g,"0"*64,b,z);src=q.source(r,p,j,b,rt);state=q.replay(r,p,j,g,src,z,qt);nonauthority(state)
            entries[rid]=dict(window_sha256=issue["result"]["window_sha256"],status="TERMINAL",reason=REASONS[i])
            need(snap["entries"]==entries and pin(state)==x["recovered_state_sha256"] and state["next_seq"]==qn and all(e["status"]=="TERMINAL" for e in state["state"]["entries"].values()),"terminal_replay")
            need(issue["result"]==x["issue"] and end["result"]==x["terminal"] and issue["op"]["kind"]=="issue" and issue["op"]["id"]==rid and end["op"]["id"]==rid and x["issue"]["persistent_status"]=="OPEN_DIAGNOSTIC" and x["issue"]["condition_result"]["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and x["terminal"]["reason"]==REASONS[i],"event_binding")
            nonauthority(x["issue"]);nonauthority(x["terminal"])
            start=reserve["sample"];s=issue["sample"];window=issue["op"]["window_ns"];expiry=start["boot_before_ns"]+window
            need(start["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"]<expiry and issue["result"]["condition_result"]["sample_sha256"]==pin(s),"issue_window")
            if i==0:need(end["op"]["kind"]=="revoke" and end["sample"] is None and qs[qi+1]["payload"]["result"]["persistent_status"]=="OPEN_DIAGNOSTIC","revocation")
            elif i==1:need(end["op"]["kind"]=="assess" and end["sample"]["boot_after_ns"]>=expiry and end["reservation_tip"]==rs[ri]["sha256"],"observed_expiry")
            else:need(end["op"]["kind"]=="assess" and end["sample"] is None and end["reservation_tip"]==rt,"reservation_closed")
            need(rid not in hist["modes"][mode]["entries"] and rid not in read(repo/old.P/("r52-diagnostic-context-"+mode+".json"))["terminal_entries"],"no_history_transfer")
            # Re-evaluate the six actual recorded live refusal conditions on exact historical prefixes.
            opened_b=prefix(rs,ri+1);opened_z=prefix(qs,qi+1);opened_rt=rs[ri]["sha256"];opened_qt=qs[qi]["sha256"]
            osrc=q.source(r,p,j,opened_b,opened_rt);ost=q.replay(r,p,j,g,osrc,opened_z,opened_qt);ors=r.replay(p,j,opened_b,opened_rt)
            begin=len(faults)
            refuse(mode,i,"stale_qualification_tip",lambda:q.replay(r,p,j,g,osrc,opened_z,before_q),"HOLD:r48_tip_mismatch")
            refuse(mode,i,"exclusive_reservation",lambda:r.advance(p,j,ors["state"],dict(kind="reserve",demand=demand),s,ri+1),"HOLD:exclusive_busy")
            refuse(mode,i,"duplicate_issue",lambda:q.plan(r,g,osrc,ost["state"],dict(kind="issue",id=rid,window_ns=500000000),opened_rt),"HOLD:r48_already_registered")
            refuse(mode,i,"terminal_reissue",lambda:q.plan(r,g,src,state["state"],dict(kind="issue",id=rid,window_ns=500000000),rt),"HOLD:r48_already_registered")
            refuse(mode,i,"terminal_reassessment",lambda:q.plan(r,g,src,state["state"],dict(kind="assess",id=rid),rt),"HOLD:r48_terminal")
            refuse(mode,i,"stale_reservation_tip",lambda:q.source(r,p,j,b,before_r),"HOLD:tip_mismatch")
            need(x["refusals"]==[{n:y[n] for n in ("case","refusal")} for y in faults[begin:]],"refusal_replay")
            row=dict(mode=mode,source_plan_pin=x["source_plan_pin"],native_observation_pin=x["native_observation_pin"],native_scope_sha256=pin(scope),
                publication_sha256=hist["publication_sha256"],historical_checkpoint_tip=hist["modes"][mode]["checkpoint_tip"],reservation_id=rid,reservation_tip=rt,qualification_tip=qt,terminal_reason=REASONS[i],context_sha256=pin(x),qualification="HOLD",obstruction_reasons=OBSTRUCTIONS,**old.flags(pub,cust,g,q,k))
            rows.append(row);plans.append(x["source_plan_pin"]);before_r=rt;before_q=qt
        need(len(all_samples)==21 and all(e["payload"]["sample"] in all_samples for e in rs) and all(e["payload"]["sample"] is None or e["payload"]["sample"] in all_samples for e in qs[1:]),"actual_sample_domain")
        cpu=meter["cpu_delta"]["usage_usec"];elapsed=sv["after"]["boot_after_ns"]-sv["anchor"]["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,contexts=3,reservation_records=7,qualification_records=8,positive_diagnostic_issues=3,terminal_states=3,refusals=18,actual_samples=21)
        semantic.append(dict(mode=mode,plans=plans,terminal_reasons=list(REASONS),historical_checkpoint_tip=hist["modes"][mode]["checkpoint_tip"],qualification="HOLD"))
    need(len(rows)==6 and len(faults)==36 and raw(rows)==(d/"r53-contexts.json").read_bytes() and pin(rows)==v["contexts_sha256"] and stats==v["mode_stats"],"independent_context_bytes")
    return dict(boot=boot,modes=stats,semantic_projection=semantic,refusals=faults)
def parent(repo,archive,out):
    old=mod(repo,"r53_same_native_worker_qualification");r52,pub,cust,ind,r,p,j,g,q,k=old.modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="af3d2070528d906d4ad3c36dd6ee826c22d4cf9c","receipt_pin")
    need(v["status"]=="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_SANDBOX_PASS" and v["run_id"]=="48764859016" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and len(v["files"])==294,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==294 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d,TESTED);need(a["boot"]==BOOT and a["modes"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r53-independent-parent-audit.json",dict(members=294,crc=True,exact_git_bytes=True,archive_sha256=ZIP,prior_refusals_rederived=36,**a,**old.flags(pub,cust,g,q,k)))
def extra(repo,d):
    old=mod(repo,"r53_same_native_worker_qualification");r52,pub,cust,ind,r,p,j,g,q,k=old.modules(repo);cases=[]
    for mode in MODES:
        root,sv,triples=inputs(d,mode);pr,psv,pt=inputs(repo/P,mode);x,pair,joint=triples[0];px,pp,pj=pt[0]
        def refuse(name,fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def test(xx=x,pa=pair,s=sv,jj=joint):return bind_context(xx,pa,s,jj,mode,0)
        refuse("actual_prior_context",lambda:test(xx=px),"HOLD:r53i_worker_scope")
        refuse("actual_prior_native_pair",lambda:test(pa=pp),"HOLD:r53i_worker_scope")
        refuse("actual_prior_anchor",lambda:test(s=psv),"HOLD:r53i_anchor")
        refuse("actual_prior_joint",lambda:test(jj=pj),"HOLD:r53i_joint_binding")
        refuse("other_plan_context",lambda:test(xx=triples[1][0]),"HOLD:r53i_native_binding")
        a=copy.deepcopy(x);a["owner_gate_retained"]=False
        refuse("lost_owner_gate",lambda:test(xx=a),"HOLD:r53i_owner_gate")
        a=copy.deepcopy(x);a["execution_permission"]=True
        refuse("diagnostic_as_authority",lambda:test(xx=a),"HOLD:r53i_nonpromotion")
        a=copy.deepcopy(x);a["samples"][1]=px["samples"][1]
        refuse("actual_prior_sample",lambda:test(xx=a),"HOLD:r53i_sample_scope")
        rb=(root/"reservation.jsonl").read_bytes();qb=(root/"qualification.jsonl").read_bytes()
        rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
        rt=rs[-1]["sha256"];qt=qs[-1]["sha256"];src=q.source(r,p,j,rb,rt)
        refuse("torn_reservation",lambda:q.source(r,p,j,rb[:-1],rt),"HOLD:torn_tail")
        refuse("torn_qualification",lambda:q.replay(r,p,j,g,src,qb[:-1],qt),"HOLD:r48_torn_or_size")
        refuse("actual_prior_reservation_tip",lambda:q.source(r,p,j,rb,pt[-1][0]["reservation_tip"]),"HOLD:tip_mismatch")
        refuse("actual_prior_qualification_tip",lambda:q.replay(r,p,j,g,src,qb,pt[-1][0]["qualification_tip"]),"HOLD:r48_tip_mismatch")
        # A complete old matching prefix and its old tips still replay as
        # historical state. This remains an explicit local rollback limitation.
        r0=prefix(rs,2);q0=prefix(qs,2);s0=q.source(r,p,j,r0,rs[1]["sha256"])
        prior=q.replay(r,p,j,g,s0,q0,qs[1]["sha256"])
        need(prior["qualification"]=="HOLD" and prior["authority"] is False and prior["state"]["entries"][x["reservation_id"]]["status"]=="OPEN_DIAGNOSTIC","retained_rollback_limit")
    need(len(cases)==24,"extra_case_domain")
    return dict(additional_refusals=cases,actual_prior_invocation_inputs=True,coordinated_local_rollback_with_old_tips_historical_only=True,**old.flags(pub,cust,g,q,k))
def finish(repo,d):
    old=mod(repo,"r53_same_native_worker_qualification");r52,pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    a=audit(repo,d,os.environ["GITHUB_SHA"]);pa=read(d/"r53-independent-parent-audit.json")
    need(pa["members"]==294 and pa["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==cust.boot() and os.environ["RUNNER_NAME"]!=RUNNER and a["semantic_projection"]==pa["semantic_projection"],"fresh_runner_semantic_scope")
    x=extra(repo,d);put(d/"r53-independent-extra.json",x)
    v=read(d/"r53-result.json");v.update(status="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=294,parent_sandbox_exact_git_bytes=True,
        independent_context_reconstructions=6,independent_native_resource_evaluations=48,independent_reservation_transitions=12,independent_qualification_transitions=14,
        prior_refusals_rederived=36,additional_refusals=24,actual_prior_invocation_inputs=True,independent_mode_stats=a["modes"],extra_sha256=pin(x))
    old.require_flags(pub,cust,g,q,k,v);put(d/"r53-independent-result.json",v);print(raw(v).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
