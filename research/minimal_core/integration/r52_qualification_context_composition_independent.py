"""R52 independent reconstruction and actual prior-invocation substitution.
All histories and worker scopes remain separate. This is non-effect evidence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r52-r1-48758984061-1"
PIN="afec06f66fe3ec1ae96e3ff4a855ec83d783c32a"
TESTED="2d77536bce9a1e1facb428b90aa092cd266aa9c8"
ZIP="f7b9600c2beff52f1d284a9f553374c92502d204a438caf6a0c8152a4c87ce97"
BOOT="de78ea39-2a38-4cef-a48b-4b376962950b"
RUNNER="GitHub Actions 1000448257"
MODES=("normal","optimized")
LABELS=("before_begin","before_end","after_begin","after_end")
OBSTRUCTIONS=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"]
FLOOR="96420e44f21e6515de47bdb73a3dcb20fb8b1079bd09bf0058e11fd2fca895f2"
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
def domain(x):return {n:x[n] for n in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def flags(old,pub,cust,g,q,k,x):
    old.require_flags(pub,cust,g,q,k,x)
    need(x["authority"] is False and x["execution_permission"] is False and x["current_native_execution_eligibility"]=="HOLD" and
        x["historical_capacity_transfer"] is False and x["continuous_remote_stability_proved"] is False and x["current_native_qualification_constructed"] is False,"explicit_nonpromotion")
def history(repo,head):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    i=mod(repo,"r51_qualification_checkpoint_publication_independent");ci=mod(repo,"r50_qualification_checkpoint_custody_independent")
    r48=mod(repo,"r48_persistent_qualification_independent")
    expected=i.binding(repo);now=i.namespace(repo,head,expected)
    need(subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",old.PIN,head],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode==0,"r51_receipt_ancestry")
    a,b=[json.loads(now[n]) for n in i.NAMES]
    need(a["sha256"]==i.FIRST and b["sha256"]==FLOOR and b["previous"]==a["sha256"] and a["generation"]==1 and b["generation"]==2,"publication_chain")
    for v in (a,b):need(v["sha256"]==pin({n:x for n,x in v.items() if n!="sha256"}),"publication_hash")
    m,blobs=cust.read_custody(repo,repo/pub.P/"custody.zip",ci.CUSTODY);ci.historical_manifest(cust,g,q,k,m,blobs,ci.MANIFEST)
    scopes={}
    for mode in MODES:
        rb=blobs[mode+"/reservation.jsonl"];qb=blobs[mode+"/qualification.jsonl"];cp=blobs[mode+"/checkpoint.jsonl"]
        es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
        need(len(es)==6 and es[-1]["sha256"]==m["modes"][mode]["checkpoint_tip"],"historical_checkpoint")
        for stage,v in ((3,a),(5,b)):
            x,y=ind.pair(rb,qb,stage);snap=ind.expected_snapshot(r48,g,m["modes"][mode]["store_id"],x,y);rec=v["modes"][mode]
            need(raw(snap)==raw(es[stage]["payload"]) and rec["entries"]==snap["entries"] and
                rec["checkpoint_tip"]==es[stage]["sha256"] and rec["reservation_tip"]==snap["reservation_tip"] and rec["qualification_tip"]==snap["qualification_tip"] and
                rec["reservation"]==snap["reservation"] and rec["qualification"]==snap["qualification"],"independent_publication_snapshot")
        need(len(b["modes"][mode]["entries"])==4 and all(x["status"]=="TERMINAL" for x in b["modes"][mode]["entries"].values()),"historical_terminals")
        scopes[mode]=domain(json.loads(rb.splitlines()[0])["payload"]["sample"])
    return dict(ref=head,publication_sha256=FLOOR,generation=2,modes=b["modes"],historical_scopes=scopes,
        publication_commit=i.G2,independent_receipt_commit=old.PIN,custody_sha256=ci.CUSTODY,scope="HISTORICAL_RESEARCH_FIXTURE_ONLY")
def diagnostic(repo,d,mode):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    r48=mod(repo,"r48_persistent_qualification_independent");x=d/("r48-"+mode);v=read(x/"result.json");meter=read(d/("r48-cgroup-"+mode+".json"));samples=read(x/"samples.json")
    rb=(x/"reservation.jsonl").read_bytes();qb=(x/"qualification.jsonl").read_bytes()
    rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
    snap=ind.expected_snapshot(r48,g,"0"*64,rb,qb);e=qs[1]["payload"];i=e["op"]["id"]
    scope=domain(samples[0]);entries=snap["entries"]
    need(len(rs)==9 and len(qs)==10 and len(samples)==16 and len(entries)==4 and sorted(x["reason"] for x in entries.values())==["EXHAUSTED","EXPIRED","EXPLICIT_REVOCATION","RESERVATION_CLOSED"] and all(x["status"]=="TERMINAL" for x in entries.values()),"diagnostic_terminal_domain")
    need(e["op"]["kind"]=="issue" and e["sample"] in samples and e["result"]==v["results"][0] and e["result"]["condition_result"]["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and e["result"]["persistent_status"]=="OPEN_DIAGNOSTIC" and entries[i]["reason"]=="EXPIRED","diagnostic_positive_history")
    need(scope==v["scope"] and all(domain(s)==scope for s in samples) and meter["boot_id"]==scope["boot_id"] and meter["cgroup"]==scope["cgroup"] and meter["inode"]==scope["inode"] and meter["drained"] is True and meter["exit_code"]==0,"diagnostic_scope")
    need(rs[-1]["sha256"]==v["reservation_tip"] and qs[-1]["sha256"]==v["qualification_tip"] and h(rb)==v["reservation_sha256"] and h(qb)==v["qualification_sha256"],"diagnostic_journals")
    return dict(mode=mode,scope=scope,anchor=v["anchor"],after=meter["after"],cpu_usec=meter["cpu_delta"]["usage_usec"],
        first_sample=samples[0],last_sample=samples[-1],issue_sample=e["sample"],issue_result=e["result"],issue_reservation_id=i,terminal_entries=entries,
        reservation_tip=v["reservation_tip"],qualification_tip=v["qualification_tip"],reservation_sha256=h(rb),qualification_sha256=h(qb),
        cgroup_meter_sha256=h(raw(meter)),qualification="HOLD",authority=False,execution_permission=False)
def inputs(d,mode):
    bs=[read(d/("r46-"+mode+"-"+x+".json")) for x in LABELS]
    sv=read(d/("supervisor-anchor-"+mode+".json"));diag=read(d/("r52-diagnostic-context-"+mode+".json"))
    live=read(d/("live-headroom-"+mode+".json"));joint={x["source_plan_pin"]:x for x in read(d/("joint-conditions-"+mode+".json"))}
    native={x["fresh_source_plan_pin"]:x for x in read(d/"r46-contexts.json") if x["mode"]==mode}
    return bs,sv,diag,[(x,joint[x["source_plan_pin"]],native[x["source_plan_pin"]]) for x in live]
def audit(repo,d,head):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    ni=mod(repo,"r46_historical_current_context_independent");di=mod(repo,"r48_persistent_qualification_independent")
    v=read(d/"r52-result.json");flags(old,pub,cust,g,q,k,v)
    need(v["status"]=="R52_R1_HISTORICAL_NATIVE_DIAGNOSTIC_COMPOSITION_SANDBOX_PASS" and v["independent_runner_certified"] is False and
        v["observed_remote_ref"]==head and v["publication_floor"]==FLOOR and v["fresh_native_contexts"]==6 and v["fresh_native_resource_evaluations"]==48 and
        v["fresh_diagnostic_workers"]==2 and v["diagnostic_terminal_entries"]==8 and v["refusal_count"]==24 and v["parent_r51_members"]==6 and v["parent_r46_members"]==282 and
        v["source_main"]==old.NATIVE and v["canonical_main_compatibility_observed"]==old.MAIN,"summary_scope")
    na=ni.audit(repo,d,head);da=di.audit(repo,d/"r52-diagnostic")
    boot=na["boot"];need(boot==da["boot"]==v["fresh_boot"],"fresh_boot_binding")
    hist=history(repo,head);need(raw(hist)==(d/"r52-history.json").read_bytes(),"history_exact")
    prior=read(d/"r52-parent-audit.json");need(prior["members"]==6 and prior["exact_git_bytes"] is True and prior["r50_parent_reaudit_exact"] is True and prior["retained_r51_refusal_records"]==23 and prior["r51_refusals_reexecuted"] is False,"parent_scope")
    rows=[];stats={};projections=[]
    for mode in MODES:
        bs,sv,diag,triples=inputs(d,mode);expected=diagnostic(repo,d/"r52-diagnostic",mode)
        need(raw(diag)==raw(expected),"diagnostic_exact")
        hs=hist["historical_scopes"][mode];ds=diag["scope"];need(boot!=hs["boot_id"] and ds["boot_id"]==boot and not set(diag["terminal_entries"])&set(hist["modes"][mode]["entries"]),"history_diagnostic_separation")
        need(len(triples)==3 and [x["label"] for x in bs]==list(LABELS) and all(x["ref"]==head and x["mode"]==mode for x in bs),"bracket_domain")
        a,b,c,z=[x["stamp"] for x in bs];ns0=sv["anchor"]["start"];nz=sv["after"];ds0=diag["anchor"]["start"];dz=diag["after"]
        stamps=[a,b,ns0,nz,ds0,dz,c,z]
        for s in stamps:need(s["boot_id"]==boot and all(type(s[n]) is int and s[n]>=0 for n in ("boot_before_ns","boot_after_ns","wall_ns")) and 0<=s["boot_after_ns"]-s["boot_before_ns"]<=100000000,"stamp_domain")
        for x,y in zip(stamps,stamps[1:]):need(x["boot_after_ns"]<=y["boot_before_ns"],"sequential_worker_bracket")
        fs,iss,ls=diag["first_sample"],diag["issue_sample"],diag["last_sample"]
        need(ds0["boot_after_ns"]<=fs["boot_before_ns"]<=fs["boot_after_ns"]<=iss["boot_before_ns"]<=iss["boot_after_ns"]<=ls["boot_before_ns"]<=ls["boot_after_ns"]<=dz["boot_before_ns"],"diagnostic_interval")
        need(all(domain(s)==ds for s in (fs,iss,ls)),"diagnostic_sample_scope")
        for pair,joint,native in triples:
            ns=domain(pair["first"]);need(ns==domain(pair["last"]) and ns["boot_id"]==boot and all(ns[n]!=ds[n] for n in ("cgroup","inode","worker_identity")),"worker_separation")
            need(ns0["boot_after_ns"]<=pair["first"]["boot_before_ns"]<=pair["first"]["boot_after_ns"]<=pair["last"]["boot_before_ns"]<=pair["last"]["boot_after_ns"]<=nz["boot_before_ns"],"native_interval")
            need(native["fresh_pair_sha256"]==pin(pair) and native["fresh_joint_sha256"]==pin(joint) and native["fresh_anchor_sha256"]==pin(sv["anchor"]) and native["remote_brackets_sha256"]==pin(bs) and native["fresh_boot"]==boot and native["qualification"]=="HOLD" and native["authority"] is False and native["execution_permission"] is False and native["obstruction_reasons"]==OBSTRUCTIONS and joint["local_native_contract_time_condition"] is False,"native_binding")
            row=dict(status="HISTORICAL_AND_FRESH_NATIVE_DIAGNOSTIC_CONTEXT_MATCHED_HOLD",mode=mode,publication_sha256=FLOOR,
                historical_checkpoint_tip=hist["modes"][mode]["checkpoint_tip"],historical_scope_sha256=pin(hs),remote_ref=head,
                brackets_sha256=pin(bs),native_context_sha256=pin(native),native_scope_sha256=pin(ns),native_plan_pin=pair["source_plan_pin"],
                diagnostic_context_sha256=pin(diag),diagnostic_scope_sha256=pin(ds),diagnostic_reservation_tip=diag["reservation_tip"],diagnostic_qualification_tip=diag["qualification_tip"],
                diagnostic_issue_reservation_id=diag["issue_reservation_id"],diagnostic_terminal_entries=diag["terminal_entries"],fresh_boot=boot,
                historical_and_current_scopes_distinct=True,native_and_diagnostic_workers_distinct=True,qualification="HOLD",obstruction_reasons=OBSTRUCTIONS,**old.flags(pub,cust,g,q,k))
            flags(old,pub,cust,g,q,k,row);rows.append(row)
            projections.append(dict(mode=mode,native_plan_pin=pair["source_plan_pin"],historical_checkpoint_tip=row["historical_checkpoint_tip"],
                diagnostic_terminal_reasons=sorted(x["reason"] for x in diag["terminal_entries"].values()),qualification="HOLD"))
        nc=read(d/("cgroup-"+mode+".json"))["cpu_delta"]["usage_usec"];dc=diag["cpu_usec"];elapsed=z["boot_after_ns"]-a["boot_before_ns"]
        need(0<nc+dc<=180000000 and 0<elapsed<=240000000000 and dc==da["modes"][mode]["cpu_usec"],"observed_combined_budget")
        stats[mode]=dict(native_cpu_usec=nc,diagnostic_cpu_usec=dc,combined_observed_cgroup_cpu_usec=nc+dc,bracket_elapsed_ns=elapsed,native_contexts=3,refusals=12,diagnostic_terminal_entries=4)
    need(len(rows)==6 and raw(rows)==(d/"r52-contexts.json").read_bytes() and pin(rows)==v["contexts_sha256"] and stats==v["mode_stats"],"independent_context_exact")
    cases=prior_cases(repo,d)
    need(len(cases)==24 and raw(cases)==(d/"r52-refusals.json").read_bytes() and pin(cases)==v["refusals_sha256"],"prior_cases_exact")
    return dict(boot=boot,modes=stats,semantic_projection=projections)
def tester(repo,history0,mode,bs,sv,diag,triples,cases):
    old=mod(repo,"r52_qualification_context_composition");pair,joint,native=triples[0]
    def reject(name,reason,hh=history0,bb=bs,ss=sv,pp=pair,tt=joint,nn=native,dd=diag):
        try:old.compose(repo,hh,history0,mode,bb,ss,pp,tt,nn,native,dd,diag)
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    return reject
def prior_cases(repo,d):
    hist=read(d/"r52-history.json");cases=[]
    for mode in MODES:
        bs,sv,diag,triples=inputs(d,mode);pair,joint,native=triples[0];reject=tester(repo,hist,mode,bs,sv,diag,triples,cases)
        hh=copy.deepcopy(hist);hh["publication_sha256"]="0"*64
        reject("foreign_publication","HOLD:r52_history_binding",hh=hh)
        bb=copy.deepcopy(bs);bb[-1]["ref"]="0"*40
        reject("remote_changed","HOLD:r52_remote_changed",bb=bb)
        nn=copy.deepcopy(native);nn["execution_permission"]=True
        reject("native_authority_promotion","HOLD:r52_native_nonpromotion",nn=nn)
        reject("other_native_plan","HOLD:r52_native_binding",nn=triples[1][2])
        dd=copy.deepcopy(diag);dd["authority"]=True
        reject("diagnostic_authority_promotion","HOLD:r52_diagnostic_nonpromotion",dd=dd)
        dd=copy.deepcopy(diag);dd["scope"]["boot_id"]=hist["historical_scopes"][mode]["boot_id"]
        reject("historical_scope_as_current","HOLD:r52_fresh_boot",dd=dd)
        dd=copy.deepcopy(diag);dd["scope"]=domain(pair["first"])
        reject("native_worker_as_diagnostic","HOLD:r52_worker_separation",dd=dd)
        dd=copy.deepcopy(diag);dd["issue_sample"]=pair["first"]
        reject("native_sample_as_diagnostic","HOLD:r52_diagnostic_scope",dd=dd)
        dd=copy.deepcopy(diag);dd["terminal_entries"][dd["issue_reservation_id"]]["status"]="OPEN_DIAGNOSTIC"
        reject("terminal_reopened","HOLD:r52_diagnostic_terminal",dd=dd)
        dd=copy.deepcopy(diag);key=next(x for x in dd["terminal_entries"] if x!=dd["issue_reservation_id"])
        dd["terminal_entries"][next(iter(hist["modes"][mode]["entries"]))]=dd["terminal_entries"].pop(key)
        reject("historical_reservation_transferred","HOLD:r52_reservation_identity_transfer",dd=dd)
        dd=copy.deepcopy(diag);dd["anchor"]["start"]=sv["anchor"]["start"]
        reject("overlapping_invocation_anchor","HOLD:r52_temporal_bracket",dd=dd)
        dd=copy.deepcopy(diag);dd["qualification_tip"]="0"*64
        reject("changed_diagnostic_tip","HOLD:r52_diagnostic_binding",dd=dd)
    return cases
def parent(repo,archive,out):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    d=repo/P;rp=d/"receipt.json";v=read(rp);flags(old,pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="eb5e48d286da60b15ffdada7c170af70fff4fe01","receipt_pin")
    need(v["status"]=="R52_R1_HISTORICAL_NATIVE_DIAGNOSTIC_COMPOSITION_SANDBOX_PASS" and v["run_id"]=="48758984061" and
        v["tested_head"]==TESTED and v["runner"]==RUNNER and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==307,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==307 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d,TESTED);need(a["boot"]==BOOT and a["modes"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r52-independent-parent-audit.json",dict(members=307,crc=True,exact_git_bytes=True,archive_sha256=ZIP,prior_refusals_rederived=24,**a,**old.flags(pub,cust,g,q,k)))
def extra(repo,d):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    hist=read(d/"r52-history.json");prior=repo/P;oldhist=read(prior/"r52-history.json");cases=[]
    for mode in MODES:
        bs,sv,diag,triples=inputs(d,mode);pbs,psv,pdiag,ptriples=inputs(prior,mode)
        pair,joint,native=triples[0];pp,pj,pn=ptriples[0]
        reject=tester(repo,hist,mode,bs,sv,diag,triples,cases)
        reject("actual_prior_history","HOLD:r52_history_binding",hh=oldhist)
        reject("actual_prior_remote_brackets","HOLD:r52_remote_changed",bb=pbs)
        reject("actual_prior_native_pair","HOLD:r52_native_binding",pp=pp)
        reject("actual_prior_native_context","HOLD:r52_native_binding",nn=pn)
        reject("actual_prior_supervisor_anchor","HOLD:r52_native_binding",ss=psv)
        reject("actual_prior_diagnostic_context","HOLD:r52_fresh_boot",dd=pdiag)
        reject("actual_prior_native_joint","HOLD:r52_native_binding",tt=pj)
        bb=copy.deepcopy(bs);bb[0]["label"]="after_end"
        reject("wrong_bracket_label","HOLD:r52_bracket_domain",bb=bb)
        dd=copy.deepcopy(diag);dd["issue_result"]["execution_permission"]=True
        reject("diagnostic_result_promoted","HOLD:r52_diagnostic_nonpromotion",dd=dd)
        dd=copy.deepcopy(diag);dd["terminal_entries"].pop(dd["issue_reservation_id"])
        reject("missing_diagnostic_terminal","HOLD:r52_diagnostic_terminal",dd=dd)
        dd=copy.deepcopy(diag);dd["issue_sample"]=pdiag["issue_sample"]
        reject("actual_prior_diagnostic_sample","HOLD:r52_diagnostic_scope",dd=dd)
        dd=copy.deepcopy(diag);dd["issue_sample"]["cpu"]["usage_usec"]+=1
        reject("changed_diagnostic_counter","HOLD:r52_diagnostic_binding",dd=dd)
    need(len(cases)==24,"extra_case_domain")
    return dict(additional_refusals=cases,actual_prior_invocation_inputs=True,**old.flags(pub,cust,g,q,k))
def finish(repo,d):
    old=mod(repo,"r52_qualification_context_composition");pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    head=os.environ["GITHUB_SHA"];a=audit(repo,d,head);prev=read(d/"r52-independent-parent-audit.json")
    need(prev["members"]==307 and prev["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==cust.boot() and os.environ["RUNNER_NAME"]!=RUNNER,"independent_runner")
    need(a["semantic_projection"]==prev["semantic_projection"],"independent_semantic_projection")
    x=extra(repo,d);put(d/"r52-independent-extra.json",x)
    v=read(d/"r52-result.json");v.update(status="R52_R1_HISTORICAL_NATIVE_DIAGNOSTIC_COMPOSITION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=307,parent_sandbox_exact_git_bytes=True,
        independent_context_reconstructions=6,independent_native_resource_evaluations=48,independent_diagnostic_transition_reconstructions=18,
        prior_refusals_rederived=24,additional_refusals=24,actual_prior_invocation_inputs=True,
        independent_mode_stats=a["modes"],extra_sha256=pin(x))
    flags(old,pub,cust,g,q,k,v);put(d/"r52-independent-result.json",v);print(raw(v).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
