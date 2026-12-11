"""R52: compose retained publication, fresh Native observation and fresh diagnostic state.
The latter two are distinct workers, not a transfer of reservation or authority.
All output is non-effect historical observation; no production qualification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r51-r1-independent-48758026436-1"
PIN="ef72e4c4e81982b13d26add2d11ca87162a0fead"
TESTED="491a61ad8754b8ab28882eaae14429f46a4fa7c9"
ZIP="6938e6e9cc6e5e1b82f58c7ae5ee41dcc7fdb848cc41aa6d36c0087558215cc6"
BOOT="218cc4aa-3ee3-45a6-8ed3-cfcf59914536"
RUNNER="GitHub Actions 1000448256"
MAIN="c10037b780eb4634279669291c4de035ea8efe37"
NATIVE="dae017a705a8edb3587db5dca916a91a24714855"
FLOOR="96420e44f21e6515de47bdb73a3dcb20fb8b1079bd09bf0058e11fd2fca895f2"
MODES=("normal","optimized")
LABELS=("before_begin","before_end","after_begin","after_end")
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
def modules(repo):
    pub=mod(repo,"r51_qualification_checkpoint_publication");cust,ind,r,p,j,g,q,k=pub.modules(repo)
    return pub,cust,ind,r,p,j,g,q,k
def flags(pub,cust,g,q,k):
    return dict(**pub.flags(cust,g,q,k),continuous_remote_stability_proved=False,
        native_worker_observation_is_not_permission=True,diagnostic_reservation_not_native_reservation=True,
        distinct_diagnostic_worker_required=True,terminal_observation_not_current_permission=True)
def require_flags(pub,cust,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(pub,cust,g,q,k).items()),"HOLD:r52_non_authority")
def parent(repo,archive,r50archive,out):
    pub,cust,ind,r,p,j,g,q,k=modules(repo);i=mod(repo,"r51_qualification_checkpoint_publication_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);pub.require_flags(cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="f084dfeb5d1648f852cf395565f8a7a46e7c5bd5","r51_receipt_pin")
    need(v["status"]=="R51_R1_QUALIFICATION_PUBLICATION_INDEPENDENT_PASS" and v["run_id"]=="48758026436" and v["tested_head"]==TESTED and
        v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and
        v["publication_floor"]==FLOOR and v["independent_publications_reconstructed"]==2 and v["prior_refusals_rederived"]==12 and v["additional_refusals"]==11 and len(v["files"])==6,"r51_scope")
    need(h(archive.read_bytes())==ZIP,"r51_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==6 and set(ns)==set(v["files"]) and z.testzip() is None,"r51_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"r51_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"r51_exact:"+n)
    need((d/"remote-observations.txt").read_bytes()==(TESTED+"\n").encode()*3,"r51_remote_observation")
    expected=i.binding(repo);now=i.namespace(repo,PIN,expected)
    need(i.observe(TESTED,TESTED,TESTED,FLOOR,FLOOR,now,expected)==v["verification"],"r51_historical_observation")
    with tempfile.TemporaryDirectory(dir=out) as td:
        t=Path(td);m,b=pub.parent_audit(repo,r50archive,t)
        need((t/"r51-parent-audit.json").read_bytes()==(d/"r51-parent-audit.json").read_bytes(),"r50_parent_reaudit_exact")
    a,c=[json.loads(expected[n]) for n in i.NAMES]
    e1=pub.publication(repo,m,b,1,"0"*64,a["context"]);e2=pub.publication(repo,m,b,2,e1["sha256"],a["context"])
    need(pub.validate_records(a,c,e1,e2,b)==c and c["sha256"]==FLOOR,"r51_publication_reconstruction")
    need(cust.boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_r52_runner")
    put(out/"r52-parent-audit.json",dict(members=6,crc=True,exact_git_bytes=True,archive_sha256=ZIP,publications_reconstructed=2,
        r50_parent_reaudit_exact=True,retained_r51_refusal_records=23,r51_refusals_reexecuted=False,**flags(pub,cust,g,q,k)))
def historic(repo,head):
    pub,cust,ind,r,p,j,g,q,k=modules(repo);i=mod(repo,"r51_qualification_checkpoint_publication_independent")
    expected=i.binding(repo);now=i.namespace(repo,head,expected)
    need(subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",PIN,head],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode==0,"HOLD:r52_parent_not_ancestor")
    a,b=[json.loads(now[n]) for n in i.NAMES]
    archive=repo/pub.P/"custody.zip";m,blobs=cust.read_custody(repo,archive,b["custody"]["archive_sha256"])
    ci=mod(repo,"r50_qualification_checkpoint_custody_independent");ci.historical_manifest(cust,g,q,k,m,blobs,ci.MANIFEST)
    e1=pub.publication(repo,m,blobs,1,"0"*64,a["context"]);e2=pub.publication(repo,m,blobs,2,e1["sha256"],a["context"])
    need(pub.validate_records(a,b,e1,e2,blobs)==b and b["sha256"]==FLOOR,"HOLD:r52_history_publication")
    scopes={}
    for mode in MODES:
        genesis=json.loads(blobs[mode+"/reservation.jsonl"].splitlines()[0])
        scopes[mode]=r.domain(genesis["payload"]["sample"])
    return dict(ref=head,publication_sha256=FLOOR,generation=2,modes=b["modes"],historical_scopes=scopes,
        publication_commit=i.G2,independent_receipt_commit=PIN,custody_sha256=ci.CUSTODY,scope="HISTORICAL_RESEARCH_FIXTURE_ONLY")
def diagnostic(repo,d,mode):
    pub,cust,ind,r,p,j,g,q,k=modules(repo)
    x=d/("r48-"+mode);v=read(x/"result.json");meter=read(d/("r48-cgroup-"+mode+".json"));samples=read(x/"samples.json")
    rb=(x/"reservation.jsonl").read_bytes();qb=(x/"qualification.jsonl").read_bytes()
    src=q.source(r,p,j,rb,v["reservation_tip"]);terminal=q.replay(r,p,j,g,src,qb,v["qualification_tip"])
    need(raw(terminal)==raw(v["terminal_state"]) and h(rb)==v["reservation_sha256"] and h(qb)==v["qualification_sha256"],"r52_diagnostic_replay")
    events=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
    e=events[1]["payload"];i=e["op"]["id"];s=e["sample"];result=e["result"]
    need(e["op"]["kind"]=="issue" and s in samples and result==v["results"][0] and result["persistent_status"]=="OPEN_DIAGNOSTIC" and result["condition_result"]["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT","r52_diagnostic_positive")
    need(terminal["state"]["entries"][i]["reason"]=="EXPIRED" and len(terminal["state"]["entries"])==4 and all(y["status"]=="TERMINAL" for y in terminal["state"]["entries"].values()),"r52_diagnostic_terminal")
    need(meter["boot_id"]==v["scope"]["boot_id"] and meter["result"]=="OBSERVED_RESEARCH_ONLY" and meter["drained"] is True and meter["exit_code"]==0,"r52_diagnostic_meter")
    return dict(mode=mode,scope=v["scope"],anchor=v["anchor"],after=meter["after"],cpu_usec=meter["cpu_delta"]["usage_usec"],
        first_sample=samples[0],last_sample=samples[-1],issue_sample=s,issue_result=result,issue_reservation_id=i,
        terminal_entries={key:dict(status=y["status"],reason=y["reason"],window_sha256=y["window"]["sha256"]) for key,y in terminal["state"]["entries"].items()},
        reservation_tip=v["reservation_tip"],qualification_tip=v["qualification_tip"],reservation_sha256=h(rb),qualification_sha256=h(qb),
        cgroup_meter_sha256=h(raw(meter)),qualification="HOLD",authority=False,execution_permission=False)
def compose(repo,history,expected_history,mode,brackets,sv,pair,joint,native,expected_native,diag,expected_diag):
    pub,cust,ind,r,p,j,g,q,k=modules(repo)
    need(history==expected_history and history["publication_sha256"]==FLOOR and history["generation"]==2,"HOLD:r52_history_binding")
    need(mode in MODES and all(x["status"]=="TERMINAL" for x in history["modes"][mode]["entries"].values()),"HOLD:r52_history_terminal")
    need(len(brackets)==4 and [x["label"] for x in brackets]==list(LABELS) and all(x["mode"]==mode for x in brackets),"HOLD:r52_bracket_domain")
    need(all(x["ref"]==history["ref"] for x in brackets),"HOLD:r52_remote_changed")
    need(native["qualification"]=="HOLD" and native["authority"] is False and native["execution_permission"] is False and native["obstruction_reasons"]==OBSTRUCTIONS and joint["local_native_contract_time_condition"] is False,"HOLD:r52_native_nonpromotion")
    need(native==expected_native and native["fresh_pair_sha256"]==pin(pair) and native["fresh_joint_sha256"]==pin(joint) and native["fresh_anchor_sha256"]==pin(sv["anchor"]) and native["remote_brackets_sha256"]==pin(brackets),"HOLD:r52_native_binding")
    need(diag["qualification"]=="HOLD" and diag["authority"] is False and diag["execution_permission"] is False and diag["issue_result"]["qualification"]=="HOLD" and diag["issue_result"]["authority"] is False and diag["issue_result"]["execution_permission"] is False,"HOLD:r52_diagnostic_nonpromotion")
    ns=r.domain(pair["first"]);ds=diag["scope"];hs=history["historical_scopes"][mode]
    need(ns==r.domain(pair["last"]) and ns["boot_id"]==ds["boot_id"]==native["fresh_boot"] and ns["boot_id"]!=hs["boot_id"],"HOLD:r52_fresh_boot")
    need(ns["cgroup"]!=ds["cgroup"] and ns["inode"]!=ds["inode"] and ns["worker_identity"]!=ds["worker_identity"],"HOLD:r52_worker_separation")
    need(all(r.domain(diag[n])==ds for n in ("first_sample","last_sample","issue_sample")),"HOLD:r52_diagnostic_scope")
    need(diag["mode"]==mode and len(diag["terminal_entries"])==4 and all(y["status"]=="TERMINAL" for y in diag["terminal_entries"].values()) and diag["terminal_entries"].get(diag["issue_reservation_id"],{}).get("reason")=="EXPIRED","HOLD:r52_diagnostic_terminal")
    need(not set(diag["terminal_entries"])&set(history["modes"][mode]["entries"]),"HOLD:r52_reservation_identity_transfer")
    a,b,c,d=[x["stamp"] for x in brackets];na=sv["anchor"]["start"];nz=sv["after"];da=diag["anchor"]["start"];dz=diag["after"]
    for t in (a,b,c,d,na,nz,da,dz):p.check_stamp(t)
    need(all(t["boot_id"]==ns["boot_id"] for t in (a,b,c,d,na,nz,da,dz)),"HOLD:r52_clock_boot")
    need(a["boot_after_ns"]<=b["boot_before_ns"]<=b["boot_after_ns"]<=na["boot_before_ns"]<=na["boot_after_ns"]<=
        pair["first"]["boot_before_ns"]<=pair["last"]["boot_after_ns"]<=nz["boot_before_ns"]<=nz["boot_after_ns"]<=
        da["boot_before_ns"]<=da["boot_after_ns"]<=diag["first_sample"]["boot_before_ns"]<=diag["issue_sample"]["boot_before_ns"]<=
        diag["issue_sample"]["boot_after_ns"]<=diag["last_sample"]["boot_after_ns"]<=dz["boot_before_ns"]<=dz["boot_after_ns"]<=
        c["boot_before_ns"]<=c["boot_after_ns"]<=d["boot_before_ns"]<=d["boot_after_ns"],"HOLD:r52_temporal_bracket")
    need(0<d["boot_after_ns"]-a["boot_before_ns"]<=240000000000,"HOLD:r52_observation_window")
    need(diag==expected_diag,"HOLD:r52_diagnostic_binding")
    return dict(status="HISTORICAL_AND_FRESH_NATIVE_DIAGNOSTIC_CONTEXT_MATCHED_HOLD",mode=mode,publication_sha256=FLOOR,
        historical_checkpoint_tip=history["modes"][mode]["checkpoint_tip"],historical_scope_sha256=pin(hs),remote_ref=history["ref"],
        brackets_sha256=pin(brackets),native_context_sha256=pin(native),native_scope_sha256=pin(ns),native_plan_pin=pair["source_plan_pin"],
        diagnostic_context_sha256=pin(diag),diagnostic_scope_sha256=pin(ds),diagnostic_reservation_tip=diag["reservation_tip"],diagnostic_qualification_tip=diag["qualification_tip"],
        diagnostic_issue_reservation_id=diag["issue_reservation_id"],diagnostic_terminal_entries=diag["terminal_entries"],fresh_boot=ns["boot_id"],
        historical_and_current_scopes_distinct=True,native_and_diagnostic_workers_distinct=True,qualification="HOLD",obstruction_reasons=OBSTRUCTIONS,**flags(pub,cust,g,q,k))
def finish(repo,out):
    pub,cust,ind,r,p,j,g,q,k=modules(repo);r46=mod(repo,"r46_historical_current_context_sandbox")
    r46i=mod(repo,"r46_historical_current_context_independent");r48i=mod(repo,"r48_persistent_qualification_independent")
    head=os.environ["GITHUB_SHA"];history=historic(repo,head);prior=read(out/"r52-parent-audit.json")
    need(prior["members"]==6 and prior["exact_git_bytes"] is True and read(out/"r47-parent-audit.json")["members"]==282,"r52_parent_audit")
    d0=out/"r52-diagnostic";native_audit=r46i.audit(repo,out,head);diag_audit=r48i.audit(repo,d0)
    need(native_audit["boot"]==diag_audit["boot"]==cust.boot() and cust.boot()!=BOOT,"r52_fresh_observation")
    oldhistory=r46.historic(repo,head);oldrows=read(out/"r46-contexts.json");rows=[];cases=[];stats={}
    for mode in MODES:
        brackets=[read(out/("r46-"+mode+"-"+label+".json")) for label in LABELS]
        sv=read(out/("supervisor-anchor-"+mode+".json"));diag=diagnostic(repo,d0,mode)
        live=read(out/("live-headroom-"+mode+".json"));joint={x["source_plan_pin"]:x for x in read(out/("joint-conditions-"+mode+".json"))}
        native_rows=[]
        for pair in live:
            jj=joint[pair["source_plan_pin"]]
            native=r46.compose(p,j,oldhistory,mode,brackets,sv["anchor"],pair,jj,head,oldhistory)
            need(native in oldrows,"r52_native_context_retained")
            x=compose(repo,history,history,mode,brackets,sv,pair,jj,native,native,diag,diag);require_flags(pub,cust,g,q,k,x)
            rows.append(x);native_rows.append((pair,jj,native))
        pair,jj,native=native_rows[0]
        def reject(name,reason,hh=history,bb=brackets,ss=sv,pp=pair,tt=jj,nn=native,dd=diag):
            try:compose(repo,hh,history,mode,bb,ss,pp,tt,nn,native,dd,diag)
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        hh=copy.deepcopy(history);hh["publication_sha256"]="0"*64
        reject("foreign_publication","HOLD:r52_history_binding",hh=hh)
        bb=copy.deepcopy(brackets);bb[-1]["ref"]="0"*40
        reject("remote_changed","HOLD:r52_remote_changed",bb=bb)
        nn=copy.deepcopy(native);nn["execution_permission"]=True
        reject("native_authority_promotion","HOLD:r52_native_nonpromotion",nn=nn)
        reject("other_native_plan","HOLD:r52_native_binding",nn=native_rows[1][2])
        dd=copy.deepcopy(diag);dd["authority"]=True
        reject("diagnostic_authority_promotion","HOLD:r52_diagnostic_nonpromotion",dd=dd)
        dd=copy.deepcopy(diag);dd["scope"]["boot_id"]=history["historical_scopes"][mode]["boot_id"]
        reject("historical_scope_as_current","HOLD:r52_fresh_boot",dd=dd)
        dd=copy.deepcopy(diag);dd["scope"]=r.domain(pair["first"])
        reject("native_worker_as_diagnostic","HOLD:r52_worker_separation",dd=dd)
        dd=copy.deepcopy(diag);dd["issue_sample"]=pair["first"]
        reject("native_sample_as_diagnostic","HOLD:r52_diagnostic_scope",dd=dd)
        dd=copy.deepcopy(diag);dd["terminal_entries"][dd["issue_reservation_id"]]["status"]="OPEN_DIAGNOSTIC"
        reject("terminal_reopened","HOLD:r52_diagnostic_terminal",dd=dd)
        dd=copy.deepcopy(diag);key=next(x for x in dd["terminal_entries"] if x!=dd["issue_reservation_id"])
        dd["terminal_entries"][next(iter(history["modes"][mode]["entries"]))]=dd["terminal_entries"].pop(key)
        reject("historical_reservation_transferred","HOLD:r52_reservation_identity_transfer",dd=dd)
        dd=copy.deepcopy(diag);dd["anchor"]["start"]=sv["anchor"]["start"]
        reject("overlapping_invocation_anchor","HOLD:r52_temporal_bracket",dd=dd)
        dd=copy.deepcopy(diag);dd["qualification_tip"]="0"*64
        reject("changed_diagnostic_tip","HOLD:r52_diagnostic_binding",dd=dd)
        native_cpu=read(out/("cgroup-"+mode+".json"))["cpu_delta"]["usage_usec"];total=native_cpu+diag["cpu_usec"]
        need(0<total<=180000000,"r52_combined_observed_cgroup_budget")
        stats[mode]=dict(native_cpu_usec=native_cpu,diagnostic_cpu_usec=diag["cpu_usec"],combined_observed_cgroup_cpu_usec=total,
            bracket_elapsed_ns=brackets[-1]["stamp"]["boot_after_ns"]-brackets[0]["stamp"]["boot_before_ns"],native_contexts=3,refusals=12,diagnostic_terminal_entries=4)
        put(out/("r52-diagnostic-context-"+mode+".json"),diag)
    need(len(rows)==6 and len(cases)==24,"r52_context_domain")
    need(sorted(x["native_plan_pin"] for x in rows if x["mode"]=="normal")==sorted(x["native_plan_pin"] for x in rows if x["mode"]=="optimized"),"r52_mode_scope")
    put(out/"r52-history.json",history);put(out/"r52-contexts.json",rows);put(out/"r52-refusals.json",cases)
    put(out/"r52-result.json",dict(status="R52_R1_HISTORICAL_NATIVE_DIAGNOSTIC_COMPOSITION_SANDBOX_PASS",independent_runner_certified=False,
        parent_r51_members=6,parent_r46_members=282,publications_reconstructed=2,fresh_native_contexts=6,fresh_native_resource_evaluations=48,
        fresh_diagnostic_workers=2,diagnostic_terminal_entries=8,refusal_count=24,fresh_boot=cust.boot(),observed_remote_ref=head,publication_floor=FLOOR,
        contexts_sha256=pin(rows),refusals_sha256=pin(cases),mode_stats=stats,source_main=NATIVE,canonical_main_compatibility_observed=MAIN,
        observed_combined_budget_is_sum_of_cgroup_cpu_not_full_ci=True,actual_remote_read_brackets=True,**flags(pub,cust,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
