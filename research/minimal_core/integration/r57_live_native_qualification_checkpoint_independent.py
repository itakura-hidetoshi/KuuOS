"""R57 independent replay of live Native qualification checkpoints.
Stored samples are historical evidence; never a live permission or lease.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r57-r1-48775216256-1"
PIN="882200d34de5c373fe87cd624fd9f246f7962d58"
TESTED="2307fadcdbf8c3a2503235a1491b02f9ee78840c"
ZIP="8141c05411d6aaba5034c110e2278fcee6c02eef0eef5d5dfebf4185604509cb"
BOOT="97a27324-0267-4f36-9326-a3430235d4a7"
RUNNER="GitHub Actions 1000448307"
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
            need(x["scope"]==scope and len(x["samples"])==(18,13,10)[i],"sample_count")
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
        need(len(all_samples)==41 and all(e["payload"]["sample"] in all_samples for e in rs) and all(e["payload"]["sample"] is None or e["payload"]["sample"] in all_samples for e in qs[1:]),"actual_sample_domain")
        cpu=meter["cpu_delta"]["usage_usec"];elapsed=sv["after"]["boot_after_ns"]-sv["anchor"]["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,contexts=3,reservation_records=7,qualification_records=8,positive_diagnostic_issues=3,terminal_states=3,refusals=18,actual_samples=41)
        semantic.append(dict(mode=mode,plans=plans,terminal_reasons=list(REASONS),historical_checkpoint_tip=hist["modes"][mode]["checkpoint_tip"],qualification="HOLD"))
    need(len(rows)==6 and len(faults)==36 and raw(rows)==(d/"r53-contexts.json").read_bytes() and pin(rows)==v["contexts_sha256"] and stats==v["mode_stats"],"independent_context_bytes")
    return dict(boot=boot,modes=stats,semantic_projection=semantic,refusals=faults)
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
def desc(b):return dict(bytes=len(b),sha256=h(b))
def verify_live_row(row,ctx,scope,service_pid,ident,event):
    need(ctx["owner_gate_retained"] is True and ctx["same_confirmed_native_worker"] is True,"HOLD:r57i_owner")
    expected=dict(source_plan_pin=ctx["source_plan_pin"],native_observation_pin=ctx["native_observation_pin"],native_scope_pin=ctx["native_scope_pin"])
    need(row["context"]==expected and all(x["context"]==expected for x in (row["commit"],row["verify"])),"HOLD:r57i_context")
    lo,hi=row["first"],row["last"];a,b=row["commit"],row["verify"]
    need(domain(lo)==domain(hi)==ctx["scope"]==scope and all(t["scope"]==scope for x in (a,b) for t in (x["first"],x["last"])),"HOLD:r57i_scope")
    need(lo in ctx["samples"] and hi in ctx["samples"] and ctx["first"]["boot_after_ns"]<=lo["boot_before_ns"]<=lo["boot_after_ns"]<=a["first"]["observed_ns"]<=a["last"]["observed_ns"]<=b["first"]["observed_ns"]<=b["last"]["observed_ns"]<=hi["boot_before_ns"]<=hi["boot_after_ns"]<=ctx["last"]["boot_before_ns"],"HOLD:r57i_interval")
    need(all(t["peer_pid"]==scope["root_identity"]["pid"] and t["peer_uid"]>0 and t["service_pid"]==service_pid for x in (a,b) for t in (x["first"],x["last"])),"HOLD:r57i_service_identity")
    need(service_pid not in (scope["root_identity"]["pid"],scope["worker_identity"]["pid"]),"HOLD:r57i_service_separation")
    need(all(x["ok"] is True and x["authority"] is False and x["execution_permission"] is False for x in (a,b)),"HOLD:r57i_authority")
    need(a["op"]=="commit" and b["op"]=="verify" and a["store_id"]==b["store_id"]==ident and a["records"]==b["records"]==event["seq"]+1 and a["checkpoint_tip"]==b["checkpoint_tip"]==event["sha256"] and a["snapshot"]==b["snapshot"]==event["payload"],"HOLD:r57i_receipt")
def live_audit(repo,d,head):
    old=mod(repo,"r57_live_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i48=mod(repo,"r48_persistent_qualification_independent")
    v=read(d/"r57-result.json")
    need(v["status"]=="R57_R1_LIVE_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS" and v["live_atomic_checkpoint_constructed"] is True and v["checkpoint_atomic_append_fsync"] is True and v["atomic_cross_file_transaction"] is False and v["live_checkpoints"]==v["live_verifications"]==20 and v["actual_service_refusals"]==v["actual_private_uid_denials"]==6 and v["publication_floor"]==FLOOR and v["current_native_execution_eligibility"]=="HOLD" and v["authority"] is False and v["execution_permission"] is False and v["native_reservation"] is False,"live_report")
    native=audit(repo,d,head);need(native["boot"]==v["fresh_boot"],"native_boot")
    pa=read(d/"r57-parent-audit.json");need(pa["members"]==7 and pa["crc"] is True and pa["exact_git_bytes"] is True and pa["archive_sha256"]==old.ZIP and pa["publication_floor"]==FLOOR and pa["previous_refusals"]==98,"parent_publication")
    modes={};all_cases=[];faults=[]
    for mode in MODES:
        root,sv,triples=inputs(d,mode);service=d/("r57-service-"+mode);bd=read(service/"binding.json");m=read(service/"meter.json")
        rb=(root/"reservation.jsonl").read_bytes();qb=(root/"qualification.jsonl").read_bytes();cp=(service/"checkpoint.jsonl").read_bytes()
        rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1");es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
        scope=domain(rs[0]["payload"]["sample"]);ident=pin(bd);contexts=[t[0] for t in triples]
        expected_bd=dict(schema="r57-live-store-v1",mode=mode,head=head,publication_floor=FLOOR,scope=scope,anchor_sha256=pin(sv["anchor"]))
        need(bd==expected_bd and raw(bd)==(service/"binding.json").read_bytes() and len(es)==10 and scope["boot_id"]==native["boot"],"live_binding")
        records=[json.loads(x) for x in (service/"service.jsonl").read_bytes().splitlines()]
        need(len(records)==23 and b"".join(raw(x) for x in records)==(service/"service.jsonl").read_bytes() and [x["seq"] for x in records]==list(range(23)),"service_domain")
        idx=0;tip=None;old_rb=None;old_qb=None;previous=None;rows=[]
        def consume(req,reply):
            nonlocal idx
            row=records[idx];need(row==dict(seq=idx,request_sha256=pin(req),peer_pid=scope["root_identity"]["pid"],peer_uid=row["peer_uid"],reply=reply) and type(row["peer_uid"]) is int and row["peer_uid"]>0,"independent_request_hash")
            if reply["ok"]:need(row["peer_uid"]==reply["first"]["peer_uid"]==reply["last"]["peer_uid"],"peer_uid")
            idx+=1
        for ix,(n,z) in enumerate(STAGES):
            row=read(root/("checkpoint-%02d.json"%ix));event=es[ix];b=prefix(rs,n);t=prefix(qs,z)
            need(row["stage"]==[n,z],"stage")
            ci=0 if ix<5 else (1 if ix<8 else 2);ctx=contexts[ci]
            snap=ind.expected_snapshot(i48,g,ident,b,t);need(snap==event["payload"] and event["seq"]==ix,"independent_snapshot")
            need(event["prev"]==("0"*64 if tip is None else tip),"checkpoint_lineage")
            if previous is not None:
                for key,data in (("reservation",b),("qualification",t)):
                    need(desc(data[:previous[key]["bytes"]])==previous[key],"prefix_bytes")
                for key,e in previous["entries"].items():
                    need(key in snap["entries"] and e["window_sha256"]==snap["entries"][key]["window_sha256"],"entry_lineage")
                    if e["status"]=="TERMINAL":need(e==snap["entries"][key],"terminal_monotone")
            verify_live_row(row,ctx,scope,m["service_pid"],ident,event)
            def req(op,expected,rb0=b,qb0=t,sc=scope):
                return dict(op=op,scope=sc,expected=expected,reservation=rb0.hex(),qualification=qb0.hex(),context=row["context"])
            consume(req("commit",tip),row["commit"])
            consume(req("verify",event["sha256"]),row["verify"])
            if ix==1:
                for name,request,reason in (
                    ("stale_checkpoint",req("verify",tip),"HOLD:r49_checkpoint_tip"),
                    ("old_pair",req("verify",event["sha256"],old_rb,old_qb),"HOLD:r49_prefix:reservation"),
                    ("foreign_boot",req("verify",event["sha256"],sc=dict(scope,boot_id="0"*36)),"HOLD:r57_scope")):
                    consume(request,dict(ok=False,reason=reason,authority=False,execution_permission=False))
                    all_cases.append(dict(mode=mode,case=name,reason=reason))
                expected=[dict(case=x["case"],reason=x["reason"]) for x in all_cases[-3:]]+[dict(case="private_uid_denial",reason="PermissionError")]*3
                need(row["refusals"]==expected,"uid_refusal_record")
                c2=prefix(es,2)
                for name,fn,reason in (
                    ("stale_checkpoint",lambda:k.audit(r,p,j,g,q,ident,c2,b,t,tip),"HOLD:r49_checkpoint_tip"),
                    ("old_pair",lambda:k.audit(r,p,j,g,q,ident,c2,old_rb,old_qb,event["sha256"]),"HOLD:r49_prefix:reservation")):
                    try:fn()
                    except ValueError as ex:need(str(ex)==reason,"wrong_prior_refusal:"+name)
                    else:raise ValueError("unexpected_prior_accept:"+name)
            else:need(row["refusals"]==[],"unexpected_refusals")
            previous=snap;tip=event["sha256"];old_rb=b;old_qb=t;rows.append(row)
        need(idx==len(records) and len(previous["entries"])==3 and {e["reason"] for e in previous["entries"].values()}==set(REASONS),"terminal_domain")
        cpu=read(d/("cgroup-"+mode+".json"));total=sum(m[n] for n in ("native_cpu_usec","service_cpu_usec","supervisor_cpu_usec"))
        need(m["native_cpu_usec"]==native["modes"][mode]["cpu_usec"]==cpu["cpu_delta"]["usage_usec"] and m["service_outside_native_cgroup"] is True and m["service_exit"]==0 and all(type(m[n]) is int and m[n]>0 for n in ("service_cpu_usec","supervisor_cpu_usec")) and 0<total==m["total_cpu_usec"]<=180000000 and cpu["elapsed_ns"]<=m["elapsed_ns"]<=240000000000,"total_budget")
        modes[mode]=dict(checkpoints=10,live_verifications=10,service_refusals=3,private_uid_denials=3,cpu_usec=total,elapsed_ns=m["elapsed_ns"],store_id=ident,tip=tip,checkpoint_sha256=h(cp),native_scope=scope)
        def refuse(name,fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_extra_refusal:"+name+":"+str(ex));faults.append(dict(mode=mode,case=name,reason=reason))
            else:raise ValueError("unexpected_extra_accept:"+name)
        def rowtest(x,ctx=contexts[0],event=es[0]):return verify_live_row(x,ctx,scope,m["service_pid"],ident,event)
        other="optimized" if mode=="normal" else "normal"
        refuse("actual_foreign_invocation_row",lambda:rowtest(read(d/("r53-"+other)/"checkpoint-00.json")),"HOLD:r57i_context" if read(d/("r53-"+other)/"checkpoint-00.json")["context"]!=rows[0]["context"] else "HOLD:r57i_scope")
        refuse("different_plan",lambda:rowtest(rows[5]),"HOLD:r57i_context")
        x=copy.deepcopy(rows[0]);x["verify"]["first"]["observed_ns"]=x["last"]["boot_after_ns"]+1
        refuse("out_of_live_interval",lambda:rowtest(x),"HOLD:r57i_interval")
        x=copy.deepcopy(rows[0]);x["verify"]["first"]["service_pid"]+=1
        refuse("service_substitution",lambda:rowtest(x),"HOLD:r57i_service_identity")
        x=copy.deepcopy(rows[0]);x["verify"]["execution_permission"]=True
        refuse("authority_promotion",lambda:rowtest(x),"HOLD:r57i_authority")
        x=copy.deepcopy(rows[0]);x["verify"]["checkpoint_tip"]="0"*64
        refuse("receipt_substitution",lambda:rowtest(x),"HOLD:r57i_receipt")
        x=copy.deepcopy(contexts[0]);x["owner_gate_retained"]=False
        refuse("owner_gate_lost",lambda:rowtest(rows[0],ctx=x),"HOLD:r57i_owner")
        refuse("retained_old_checkpoint",lambda:k.audit(r,p,j,g,q,ident,prefix(es,9),rb,qb,tip),"HOLD:r49_checkpoint_tip")
        refuse("foreign_checkpoint",lambda:k.audit(r,p,j,g,q,ident,(d/("r57-service-"+other)/"checkpoint.jsonl").read_bytes(),rb,qb,tip),"HOLD:r49_checkpoint_payload")
        refuse("torn_checkpoint",lambda:k.audit(r,p,j,g,q,ident,cp[:-1],rb,qb,tip),"HOLD:r49_checkpoint_torn_or_domain")
    need(modes==v["mode_stats"] and len(all_cases)==6 and len(faults)==20,"independent_live_domain")
    return dict(boot=native["boot"],mode_stats=modes,semantic_projection=native["semantic_projection"],native_refusals=native["refusals"],live_refusal_records=all_cases,additional_refusals=faults)
def parent(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="bf7b74ed97019b3e35584a7fbf6d0c6b5510385b","parent_receipt_pin")
    need(v["status"]=="R57_R1_LIVE_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS" and v["tested_head"]==TESTED and v["run_id"]=="48775216256" and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==324 and h(archive.read_bytes())==ZIP,"parent_scope")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==324 and set(names)==set(v["files"]) and z.testzip() is None,"parent_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=live_audit(repo,d,TESTED);need(a["boot"]==BOOT and a["mode_stats"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r57-independent-parent-audit.json",dict(members=324,crc=True,archive_sha256=ZIP,exact_git_bytes=True,**a))
def finish(repo,out):
    a=live_audit(repo,out,os.environ["GITHUB_SHA"]);pa=read(out/"r57-independent-parent-audit.json")
    old=mod(repo,"r57_live_native_qualification_checkpoint")
    need(pa["exact_git_bytes"] is True and pa["members"]==324 and a["boot"]==old.boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and a["semantic_projection"]==pa["semantic_projection"] and a["native_refusals"]==pa["native_refusals"] and a["live_refusal_records"]==pa["live_refusal_records"] and a["additional_refusals"]==pa["additional_refusals"],"fresh_independent_semantics")
    for mode in MODES:
        need(a["mode_stats"][mode]["store_id"]!=pa["mode_stats"][mode]["store_id"] and a["mode_stats"][mode]["native_scope"]["boot_id"]!=pa["mode_stats"][mode]["native_scope"]["boot_id"],"no_historical_worker_reuse")
    v=read(out/"r57-result.json");v.update(status="R57_R1_LIVE_NATIVE_QUALIFICATION_CHECKPOINT_INDEPENDENT_PASS",independent_runner_certified=True,independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=324,parent_sandbox_exact_git_bytes=True,independent_checkpoints=20,independent_live_verifications=20,independent_native_contexts=6,independent_request_hashes=46,prior_native_refusals_rederived=36,prior_live_refusal_records=6,additional_fixture_refusals=20,independent_audit=a)
    put(out/"r57-independent-result.json",v)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
