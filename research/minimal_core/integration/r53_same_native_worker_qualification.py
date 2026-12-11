"""R53: same Native worker, same owner gate, research-only durable qualification.
R40/R39/R38/R36 original observations and refusal paths are retained.
The expired Native contract is not renewed; no production authority is granted.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r52-r1-independent-48760633007-1"
PIN="a670e98aae0d1c9c9ebfc60aac62c9c1f559f67d"
TESTED="006f84c6a8fbfd0372c6ed325207f3278d621398"
ZIP="e15577ec1109394e7bfec71243b1c49d375cedec32b98143f7c0cdd8e22b5d25"
BOOT="fc679162-7098-4fe5-91c1-fb8646ca67ba"
RUNNER="GitHub Actions 1000448259"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
CANONICAL="c10037b780eb4634279669291c4de035ea8efe37"
MODES=("normal","optimized")
REASONS=("EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED")
QCOUNTS=(4,6,8)
RCOUNTS=(3,5,7)
OBSTRUCTIONS=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"]
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def module(path,name):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def mod(repo,name):return module(repo/(DIR+name+".py"),name)
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def modules(repo):
    old=mod(repo,"r52_qualification_context_composition");return old,*old.modules(repo)
def flags(pub,cust,g,q,k):
    return dict(**pub.flags(cust,g,q,k),same_native_worker_research_diagnostic=True,
        diagnostic_reservation_not_native_reservation=True,diagnostic_is_not_execution_authority=True,
        current_native_contract_renewed=False,continuous_remote_stability_proved=False,
        local_diagnostic_journal_not_external_checkpoint=True)
def require_flags(pub,cust,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(pub,cust,g,q,k).items()),"HOLD:r53_non_authority")
def parent(repo,archive,out):
    old,pub,cust,ind,r,p,j,g,q,k=modules(repo);i=mod(repo,"r52_qualification_context_composition_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="c6b5b28e1e238ac3d3a67fcd4fcbfdf1b1009307","parent_receipt_pin")
    need(v["status"]=="R52_R1_HISTORICAL_NATIVE_DIAGNOSTIC_COMPOSITION_INDEPENDENT_PASS" and v["run_id"]=="48760633007" and
        v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and
        v["independent_context_reconstructions"]==6 and v["independent_native_resource_evaluations"]==48 and
        v["independent_diagnostic_transition_reconstructions"]==18 and v["prior_refusals_rederived"]==24 and v["additional_refusals"]==24 and len(v["files"])==310,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==310 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=i.audit(repo,d,TESTED);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    extra=i.extra(repo,d);need(raw(extra)==(d/"r52-independent-extra.json").read_bytes() and pin(extra)==v["extra_sha256"],"parent_extra")
    need(cust.boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    put(out/"r53-parent-audit.json",dict(members=310,crc=True,exact_git_bytes=True,archive_sha256=ZIP,
        parent_context_reconstructions=6,parent_refusals_rederived=24,parent_additional_refusals_rederived=24,
        parent_separate_worker_domain_preserved=True,authority=False,execution_permission=False))
class Session:
    def __init__(self,repo,out,mode,anchor,alive):
        self.repo=repo;self.out=out/("r53-"+mode);self.out.mkdir();self.mode=mode;self.anchor=anchor;self.alive=alive
        self.r=mod(repo,"r41_scoped_reservation_journal");self.p=mod(repo,"r40_scoped_resource_policy")
        self.j=mod(repo,"r39_native_condition_join");self.g=mod(repo,"r47_scoped_condition_gate");self.q=mod(repo,"r48_persistent_qualification")
        self.owner=None;self.worker=None;self.scope=None;self.samples=[];self.count=0;self.rt=None;self.qt=None
        self.res=self.r.Journal(self.out/"reservation.jsonl",self.p,self.j,self.sample)
        self.qual=self.q.Journal(self.out/"qualification.jsonl",self.r,self.res,self.g)
    def sample(self):
        w=self.worker;need(self.owner.worker is w and self.alive(w),"HOLD:r53_inactive_native_worker")
        s=self.j.sample(w.process.pid);self.j.check_sample(s)
        need(self.owner.worker is w and self.alive(w) and w.process.pid==s["worker_identity"]["pid"],"HOLD:r53_native_worker_changed")
        if self.scope is None:self.scope=self.r.domain(s)
        need(self.r.domain(s)==self.scope,"HOLD:r53_native_scope_changed")
        if self.samples:
            old=self.samples[-1];need(old["boot_after_ns"]<=s["boot_before_ns"] and all(old["cpu"][n]<=s["cpu"][n] for n in old["cpu"]),"HOLD:r53_sample_regression")
        self.samples.append(s);return s
    def observe(self,owner,w,obs,meas):
        idx=self.count;need(idx<3 and self.alive(w) and owner.worker is w,"HOLD:r53_live_scope")
        if self.owner is None:self.owner=owner;self.worker=w
        need(owner is self.owner and w is self.worker,"HOLD:r53_owner_changed")
        self.samples=[];start=self.sample();r=self.r;q=self.q
        if idx==0:
            self.rt=self.res.create(self.anchor);self.qt=self.qual.create(self.rt)
        rb0=self.rt;qb0=self.qt;checks=[]
        demand=dict(cpu_usec=1000000,elapsed_ns=2000000000)
        self.rt,rr=self.res.apply(self.rt,dict(kind="reserve",demand=demand));i=rr["id"]
        reserve_tip=self.rt
        self.qt,issue=self.qual.apply(self.rt,self.qt,dict(kind="issue",id=i,window_ns=500000000 if idx==1 else 2000000000))
        need(issue["persistent_status"]=="OPEN_DIAGNOSTIC" and issue["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and issue["condition_result"]["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and issue["qualification"]=="HOLD" and issue["authority"] is False and issue["execution_permission"] is False,"HOLD:r53_issue_not_matched")
        def refuse(name,fn,reason):
            b=self.res.path.read_bytes();z=self.qual.path.read_bytes()
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));checks.append(dict(case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
            need(self.res.path.read_bytes()==b and self.qual.path.read_bytes()==z,"HOLD:r53_refused_write")
        refuse("stale_qualification_tip",lambda:self.qual.recover(self.rt,qb0),"HOLD:r48_tip_mismatch")
        refuse("exclusive_reservation",lambda:self.res.apply(self.rt,dict(kind="reserve",demand=demand)),"HOLD:exclusive_busy")
        refuse("duplicate_issue",lambda:self.qual.apply(self.rt,self.qt,dict(kind="issue",id=i,window_ns=500000000)),"HOLD:r48_already_registered")
        if idx==0:
            self.qt,a=self.qual.apply(self.rt,self.qt,dict(kind="assess",id=i))
            need(a["persistent_status"]=="OPEN_DIAGNOSTIC" and a["qualification"]=="HOLD","HOLD:r53_assessment")
            self.qt,t=self.qual.apply(self.rt,self.qt,dict(kind="revoke",id=i))
            self.rt,close=self.res.apply(self.rt,dict(kind="cancel",id=i))
        elif idx==1:
            active=self.res.recover(self.rt)["state"]["active"];deadline=active["start"]["boot_before_ns"]+500000000
            left=deadline-time.clock_gettime_ns(time.CLOCK_BOOTTIME)
            if left>0:time.sleep((left+1000000)/1000000000)
            self.qt,t=self.qual.apply(self.rt,self.qt,dict(kind="assess",id=i))
            self.rt,close=self.res.apply(self.rt,dict(kind="cancel",id=i))
        else:
            self.rt,close=self.res.apply(self.rt,dict(kind="cancel",id=i))
            self.qt,t=self.qual.apply(self.rt,self.qt,dict(kind="assess",id=i))
        need(t["persistent_status"]=="TERMINAL" and t["reason"]==REASONS[idx] and t["qualification"]=="HOLD" and t["authority"] is False and t["execution_permission"] is False and close["research_reservation_open"] is False and close["overrun_latched"] is False,"HOLD:r53_terminal")
        refuse("terminal_reissue",lambda:self.qual.apply(self.rt,self.qt,dict(kind="issue",id=i,window_ns=500000000)),"HOLD:r48_already_registered")
        refuse("terminal_reassessment",lambda:self.qual.apply(self.rt,self.qt,dict(kind="assess",id=i)),"HOLD:r48_terminal")
        refuse("stale_reservation_tip",lambda:self.qual.recover(rb0,self.qt),"HOLD:tip_mismatch")
        recovered=q.Journal(self.qual.path,r,self.res,self.g).recover(self.rt,self.qt)
        need(recovered["state"]["entries"][i]["reason"]==REASONS[idx] and self.res.recover(self.rt)["state"]["active"] is None,"HOLD:r53_recovery")
        stop=self.sample();row=dict(mode=self.mode,index=idx,source_plan_pin=obs["source_plan_pin"],native_scope_pin=obs["scope_pin"],
            native_observation_pin=pin(obs),measurement_sha256=pin(meas),anchor_sha256=pin(self.anchor),scope=self.scope,
            first=start,last=stop,samples=self.samples,owner_gate_retained=True,same_confirmed_native_worker=True,
            reservation_start_tip=rb0,qualification_start_tip=qb0,reserve_tip=reserve_tip,reservation_tip=self.rt,qualification_tip=self.qt,
            reservation_id=i,issue=issue,terminal=t,recovered_state_sha256=pin(recovered),refusals=checks,qualification="HOLD",**q.flags(self.g))
        put(self.out/("context-%d.json"%idx),row);self.count+=1
    def finish(self):
        need(self.count==3,"HOLD:r53_context_count")
def worker(repo,root,out,mode,anchor_json):
    old=mod(repo,"r40_native_resource_policy_sandbox_r4");bootstrap=mod(repo,"r38_native_clock_sandbox");bootstrap.setup(root)
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"r53_anchor_bytes")
    session=Session(repo,out,mode,a,old.confirmed_alive);original=m.inspect
    # The fixed R40 wrapper calls this adapter inside its existing RLock.
    # Inactive-worker refusal propagates before any diagnostic sample or journal operation.
    def wrapped(*args,**kwargs):
        owner=args[9].owner
        with owner._gate:
            w=owner.worker
            obs,meas=original(*args,**kwargs)
            need(owner.worker is w and old.confirmed_alive(w),"HOLD:r53_worker_after_original")
            session.observe(owner,w,obs,meas)
            return obs,meas
    m.inspect=wrapped
    try:old.worker(repo,root,out,mode,anchor_json)
    finally:m.inspect=original
    session.finish()
def measure(repo,root,out,uid,gid,mode,home,py):
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40_supervisor_policy")
    m=module(repo/(DIR+"r37_whole_worker_observation.py"),"r40_fixed_meter")
    a=p.anchor();anchor_json=raw(a).decode()
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(root),str(out),mode,anchor_json]
    d=m.observation(uid,gid,args,str(root),home,dict(cpu_usec=p.CPU,wall_ns=p.WALL))
    z=p.stamp()
    supervisor=dict(schema="r40-supervisor-invocation-anchor-v1",anchor=a,after=z,invocation_sha256=h(raw(args)),
        anchor_precedes_meter_start=True,policy_sha256=h(p.policy_bytes()),authority=False,execution_permission=False)
    sp=out/("supervisor-anchor-"+mode+".json")
    with sp.open("xb") as f:f.write(raw(supervisor))
    os.chown(sp,uid,gid)
    d["mode"]=mode;d["invocation_sha256"]=supervisor["invocation_sha256"];d["source_main"]=MAIN
    d["supervisor_anchor_sha256"]=h(sp.read_bytes())
    if d["result"]=="OBSERVED_RESEARCH_ONLY":
        q=out/("live-"+mode)
        d["r36_result_sha256"]=h((q/"independent-result.json").read_bytes())
        d["r36_observation_sha256"]=h((q/"fresh/integration-observations.json").read_bytes())
        for name in ("cache","clock-native","clock-fixture","live-resource-prefix","joint-conditions","join-refusals","live-headroom","policy-faults","inactive-worker-refusals","historical-reuse"):
            key="immutable_cache_report_sha256" if name=="cache" else name.replace("-","_")+"_sha256"
            d[key]=h((out/(name+"-"+mode+".json")).read_bytes())
    path=out/("cgroup-"+mode+".json")
    with path.open("xb") as f:f.write(raw(d))
    os.chown(path,uid,gid)
    print("R40",mode,d["result"],d["refusal"],d["cpu_delta"],flush=True)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["refusal"] is None,"r40_worker_hold")

def finish(repo,out):
    old,pub,cust,ind,r,p,j,g,q,k=modules(repo);native=mod(repo,"r46_historical_current_context_independent")
    head=os.environ["GITHUB_SHA"];ha=old.historic(repo,head);a=native.audit(repo,out,head);need(a["boot"]!=BOOT and a["boot"]==cust.boot(),"fresh_native_boot")
    need(read(out/"r53-parent-audit.json")["members"]==310 and read(out/"r53-parent-audit.json")["exact_git_bytes"] is True,"parent_audit")
    prior=repo/P;history=read(prior/"r52-history.json")
    need(ha["publication_sha256"]==history["publication_sha256"] and ha["historical_scopes"]==history["historical_scopes"],"publication_floor_retained")
    rows=[];stats={};semantic=[]
    for mode in MODES:
        d=out/("r53-"+mode);rb=(d/"reservation.jsonl").read_bytes();qb=(d/"qualification.jsonl").read_bytes()
        rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
        need(len(rs)==7 and len(qs)==8,"journal_domain")
        sv=read(out/("supervisor-anchor-"+mode+".json"));meter=read(out/("cgroup-"+mode+".json"));pairs=read(out/("live-headroom-"+mode+".json"))
        joint={x["source_plan_pin"]:x for x in read(out/("joint-conditions-"+mode+".json"))};need(len(pairs)==3 and meter["drained"] is True and meter["exit_code"]==0 and meter["boot_id"]==a["boot"],"native_meter")
        need(rs[0]["payload"]["anchor"]==sv["anchor"],"same_invocation_anchor")
        prior_rt=rs[0]["sha256"];prior_qt=qs[0]["sha256"];all_samples=[];reasons=[];faults=[]
        for idx,pair in enumerate(pairs):
            x=read(d/("context-%d.json"%idx));jj=joint[pair["source_plan_pin"]];scope=r.domain(pair["first"])
            need(x["index"]==idx and x["mode"]==mode and x["scope"]==scope==r.domain(pair["last"]) and scope["boot_id"]==a["boot"] and scope["boot_id"]!=ha["historical_scopes"][mode]["boot_id"],"same_worker_scope")
            need(x["source_plan_pin"]==pair["source_plan_pin"] and x["native_scope_pin"]==pair["scope_pin"] and x["native_observation_pin"]==pair["native_observation_pin"] and x["measurement_sha256"]==pair["measurement_sha256"] and x["anchor_sha256"]==pair["anchor_sha256"]==pin(sv["anchor"]),"native_context_binding")
            need(x["owner_gate_retained"] is True and x["same_confirmed_native_worker"] is True and pair["owner_gate_retained"] is True and pair["worker_multiprocessing_alive_both"] is True,"owner_gate")
            need(jj["qualification"]=="HOLD" and jj["authority"] is False and jj["execution_permission"] is False and jj["local_native_contract_time_condition"] is False and jj["obstruction_reasons"]==OBSTRUCTIONS,"native_contract_obstruction")
            samples=x["samples"];need(samples[0]==x["first"] and samples[-1]==x["last"] and len(samples)>=5,"sample_domain")
            need(pair["first"]["boot_after_ns"]<=samples[0]["boot_before_ns"] and samples[-1]["boot_after_ns"]<=pair["last"]["boot_before_ns"],"sample_inside_native_gate")
            for i,s in enumerate(samples):
                j.check_sample(s);need(r.domain(s)==scope and all(pair["first"]["cpu"][n]<=s["cpu"][n]<=pair["last"]["cpu"][n]<=meter["end_cpu"][n] for n in s["cpu"]),"sample_scope_counter")
                if i:need(samples[i-1]["boot_after_ns"]<=s["boot_before_ns"] and all(samples[i-1]["cpu"][n]<=s["cpu"][n] for n in s["cpu"]),"sample_order")
            all_samples.extend(samples)
            b=b"".join(raw(e) for e in rs[:RCOUNTS[idx]]);z=b"".join(raw(e) for e in qs[:QCOUNTS[idx]])
            rt=rs[RCOUNTS[idx]-1]["sha256"];qt=qs[QCOUNTS[idx]-1]["sha256"]
            need(x["reservation_start_tip"]==prior_rt and x["qualification_start_tip"]==prior_qt and x["reservation_tip"]==rt and x["qualification_tip"]==qt and x["reserve_tip"]==rs[1+2*idx]["sha256"],"plan_tip_chain")
            state=r.replay(p,j,b,rt);src=q.source(r,p,j,b,rt);v=q.replay(r,p,j,g,src,z,qt);i=x["reservation_id"]
            need(state["state"]["active"] is None and state["state"]["blocked"] is False and state["state"]["closed"]==idx+1 and
                pin(v)==x["recovered_state_sha256"] and v["state"]["entries"][i]["reason"]==REASONS[idx] and len(v["state"]["entries"])==idx+1 and
                all(e["status"]=="TERMINAL" for e in v["state"]["entries"].values()),"terminal_state_replay")
            qstart=1 if idx==0 else QCOUNTS[idx-1]
            need(qs[qstart]["payload"]["result"]==x["issue"] and qs[QCOUNTS[idx]-1]["payload"]["result"]==x["terminal"] and
                x["issue"]["persistent_status"]=="OPEN_DIAGNOSTIC" and x["issue"]["condition_result"]["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and x["terminal"]["reason"]==REASONS[idx],"qualification_event_binding")
            need(i not in ha["modes"][mode]["entries"] and i not in read(prior/("r52-diagnostic-context-"+mode+".json"))["terminal_entries"],"historical_reservation_not_reused")
            for v0 in (x,x["issue"],x["terminal"],v):need(v0["qualification"]=="HOLD" and v0["authority"] is False and v0["execution_permission"] is False,"nonpromotion")
            expected=[("stale_qualification_tip","HOLD:r48_tip_mismatch"),("exclusive_reservation","HOLD:exclusive_busy"),("duplicate_issue","HOLD:r48_already_registered"),("terminal_reissue","HOLD:r48_already_registered"),("terminal_reassessment","HOLD:r48_terminal"),("stale_reservation_tip","HOLD:tip_mismatch")]
            need(x["refusals"]==[dict(case=n,refusal=y) for n,y in expected],"refusal_domain")
            faults.extend(x["refusals"]);reasons.append(x["terminal"]["reason"]);prior_rt=rt;prior_qt=qt
            row=dict(mode=mode,source_plan_pin=x["source_plan_pin"],native_observation_pin=x["native_observation_pin"],native_scope_sha256=pin(scope),
                publication_sha256=ha["publication_sha256"],historical_checkpoint_tip=ha["modes"][mode]["checkpoint_tip"],
                reservation_id=i,reservation_tip=rt,qualification_tip=qt,terminal_reason=REASONS[idx],context_sha256=pin(x),
                qualification="HOLD",obstruction_reasons=OBSTRUCTIONS,**flags(pub,cust,g,q,k))
            require_flags(pub,cust,g,q,k,row);rows.append(row)
        need(all(e["payload"]["sample"] in all_samples for e in rs) and all(e["payload"]["sample"] is None or e["payload"]["sample"] in all_samples for e in qs[1:]),"actual_event_samples")
        need(len(faults)==18 and reasons==list(REASONS),"mode_domain")
        cpu=meter["cpu_delta"]["usage_usec"];elapsed=sv["after"]["boot_after_ns"]-sv["anchor"]["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"unchanged_observed_budget")
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,contexts=3,reservation_records=7,qualification_records=8,
            positive_diagnostic_issues=3,terminal_states=3,refusals=18,actual_samples=len(all_samples))
        semantic.append(dict(reasons=reasons,refusals=faults,plans=[x["source_plan_pin"] for x in pairs]))
    need(len(rows)==6 and semantic[0]==semantic[1],"mode_semantics")
    put(out/"r53-contexts.json",rows)
    put(out/"r53-result.json",dict(status="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_SANDBOX_PASS",independent_runner_certified=False,
        parent_members_rehashed=310,actual_same_native_worker_contexts=6,positive_diagnostic_issues=6,terminal_states=6,
        refusal_count=36,actual_native_resource_evaluations=48,mode_stats=stats,fresh_boot=a["boot"],source_main=MAIN,
        canonical_main_compatibility_observed=CANONICAL,observed_remote_ref=head,publication_floor=ha["publication_sha256"],
        contexts_sha256=pin(rows),actual_same_owner_gate=True,existing_native_obstruction_preserved=True,
        no_separate_diagnostic_worker=True,actual_native_worker_qualification=False,**flags(pub,cust,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
