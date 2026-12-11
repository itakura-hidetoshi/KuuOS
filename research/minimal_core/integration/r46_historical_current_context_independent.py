"""R46 independent reconstruction of historical/current context records.
All samples retain their original invocation and non-authority flags.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-historical-current-context-r46-48729121966-1"
PIN="21632d495d720f9000be2301026b7845fdf0edba"
TESTED="e8be6410a0606f38a3471dd0b9bd5c035764186c"
BOOT="7d2b7866-009e-4496-ad9d-555272498042"
RUNNER="GitHub Actions 1000448167"
ZIP="d174b7279a8cd87407cdae803ea32aa6f625e398af08d2e4d8f90949f536c4a5"
FLOOR="de69008ee97343ebdbfd4545a98d282d52617d9080449c0a2556b5b47d84963e"
POLICY="345c3f748c85c3d698bde4de32b4a30721abe61e0a0822a47516b0bf470b8dac"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
MODES=("normal","optimized")
LABELS=("before_begin","before_end","after_begin","after_end")
OBSTRUCTIONS=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"]
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
 production_activation=False,current_compute_admission=False,current_native_execution_eligibility="HOLD",active_now=False,
 production_clock_validated=False,external_time_authority_verified=False,native_promotion="HOLD",production_resource_policy="HOLD",
 reservation_created=False,compute_cost_conversion=None,universal_budget_feasibility=False,research_ledger_only=True,
 native_reservation=False,kernel_reservation=False,requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
 production_checkpoint_authority_certified=False,historical_resolution_not_current_qualification=True,
 provider_admin_rollback_protection=False,independent_provider_failure_domains=False,
 current_native_qualification_constructed=False,provider_availability_required=True,provider_ref_authenticity_required=True,
 publication_floor_required=True,absolute_latest_guaranteed=False,continuous_remote_stability_proved=False,
 historical_capacity_transfer=False,live_observation_is_not_live_permission=True)
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"independent_non_authority")
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/("research/minimal_core/integration/"+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def audit(repo,d,head):
    old=mod(repo,"r40_native_resource_policy_independent_r4_r2");r46=mod(repo,"r46_historical_current_context_sandbox")
    ind=mod(repo,"r45_checkpoint_publication_independent");r44=mod(repo,"r44_cross_runner_checkpoint_sandbox")
    report=read(d/"r46-result.json");flags(report)
    need(report["status"]=="R46_R1_HISTORICAL_CURRENT_CONTEXT_SANDBOX_PASS" and report["independent_runner_certified"] is False and report["observed_remote_ref"]==head and report["source_main"]==MAIN and report["publication_floor"]==FLOOR and report["fresh_native_contexts"]==6 and report["fresh_resource_evaluations"]==48 and report["refusal_count"]==22,"report_scope")
    q=old.audit(d);need(q["boot"]==report["fresh_boot"] and q["modes"]==report["mode_stats"],"fresh_resource_audit")
    expected=ind.binding(repo);now=ind.namespace(repo,head,expected)
    need(subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",r46.PIN,head]).returncode==0,"publication_ancestry")
    pub=json.loads(now[ind.NAMES[1]])
    need(pub["sha256"]==FLOOR and pub["generation"]==2,"publication")
    path=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1/custody.zip"
    m,blobs=r44.read_custody(path,r46.R44CUSTODY)
    need(h(blobs["manifest.json"])==r46.R44MANIFEST,"historical_manifest")
    boots={mode:json.loads(blobs[mode+"/genesis-journal.jsonl"].splitlines()[0])["payload"]["sample"]["boot_id"] for mode in MODES}
    history=dict(ref=head,publication_sha256=FLOOR,generation=2,mode_records=pub["modes"],historical_resource_boots=boots,custody_sha256=r46.R44CUSTODY,scope="HISTORICAL_RESEARCH_FIXTURE_ONLY")
    need(raw(history)==(d/"r46-historical-context.json").read_bytes() and q["boot"] not in set(boots.values()),"historical_current_domains")
    rows=[];scopes=[];bracket_stats={}
    for mode in MODES:
        brackets=[read(d/("r46-"+mode+"-"+s+".json")) for s in LABELS]
        need(all(x["label"]==label and x["ref"]==head and x["mode"]==mode for x,label in zip(brackets,LABELS)),"bracket_domain")
        stamps=[x["stamp"] for x in brackets];a,b,c,z=stamps
        sv=read(d/("supervisor-anchor-"+mode+".json"));anchor=sv["anchor"];start=anchor["start"];stop=sv["after"]
        meter=read(d/("cgroup-"+mode+".json"))
        for t in stamps+[start,stop]:
            need(t["boot_id"]==q["boot"] and all(type(t[k]) is int and t[k]>=0 for k in ("boot_before_ns","boot_after_ns","wall_ns")) and 0<=t["boot_after_ns"]-t["boot_before_ns"]<=100000000,"stamp_domain")
        need(a["boot_after_ns"]<=b["boot_before_ns"]<=b["boot_after_ns"]<=start["boot_before_ns"]<=start["boot_after_ns"]<=stop["boot_before_ns"]<=stop["boot_after_ns"]<=c["boot_before_ns"]<=c["boot_after_ns"]<=z["boot_before_ns"],"supervisor_bracket")
        duration=z["boot_after_ns"]-a["boot_before_ns"];need(0<duration<=240000000000,"observation_window")
        bracket_stats[mode]=dict(observation_window_ns=duration,worker_cpu_usec=meter["cpu_delta"]["usage_usec"])
        live=read(d/("live-headroom-"+mode+".json"));joint={x["source_plan_pin"]:x for x in read(d/("joint-conditions-"+mode+".json"))}
        need(len(live)==len(joint)==3,"context_domain")
        for pair in live:
            t=joint[pair["source_plan_pin"]];x=pair["first"];y=pair["last"]
            need(start["boot_after_ns"]<=x["boot_before_ns"]<=x["boot_after_ns"]<=y["boot_before_ns"]<=y["boot_after_ns"]<=stop["boot_before_ns"],"live_interval")
            need(pair["scope_pin"]==t["scope_pin"] and pair["native_observation_pin"]==t["native_observation_pin"] and pair["measurement_sha256"]==t["r36_measurement_sha256"],"native_binding")
            need(all(x[k]==y[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")) and x["boot_id"]==t["boot_id"]==q["boot"] and x["cgroup"]==t["cgroup"] and x["inode"]==t["inode"] and x["root_identity"]==t["root_identity"] and x["worker_identity"]==t["native_worker"],"worker_identity")
            need(pair["owner_gate_retained"] is True and pair["worker_multiprocessing_alive_both"] is True and pair["authority"] is False and pair["execution_permission"] is False and pair["policy_sha256"]==POLICY and pair["anchor_sha256"]==pin(anchor),"owner_policy")
            need(t["qualification"]=="HOLD" and t["local_native_contract_time_condition"] is False and t["authority"] is False and t["execution_permission"] is False and t["obstruction_reasons"]==OBSTRUCTIONS,"native_obstruction")
            small=[]
            for label,s in (("first",x),("last",y)):
                use=s["cpu"]["usage_usec"];elapsed=s["boot_after_ns"]-start["boot_before_ns"]
                cpu=180000000-use-100000-1000000;wall=240000000000-elapsed-250000000-2000000000
                ev=pair[label+"_evaluations"]["small"];need(ev["numerical_headroom_observed"] is (cpu>=0 and wall>=0),"small_rederive");small.append(cpu>=0 and wall>=0)
            e=dict(status="HISTORICAL_AND_FRESH_OBSERVATION_CONTEXT_MATCHED_HOLD",mode=mode,
                historical_publication_sha256=FLOOR,historical_checkpoint_tip=pub["modes"][mode]["checkpoint_tip"],historical_resource_boot=boots[mode],historical_resource_scope_distinct=True,
                observed_remote_ref=head,remote_brackets_sha256=pin(brackets),fresh_anchor_sha256=pin(anchor),fresh_native_scope_pin=pair["scope_pin"],fresh_source_plan_pin=pair["source_plan_pin"],
                fresh_native_observation_pin=pair["native_observation_pin"],fresh_measurement_sha256=pair["measurement_sha256"],
                fresh_pair_sha256=pin(pair),fresh_joint_sha256=pin(t),fresh_boot=q["boot"],small_fixture_fits_at_samples=small,
                qualification="HOLD",obstruction_reasons=OBSTRUCTIONS,**FLAGS)
            rows.append(e);scopes.append(dict(mode=mode,scope=pair["scope_pin"],plan=pair["source_plan_pin"],historical_checkpoint_tip=e["historical_checkpoint_tip"],qualification="HOLD"))
    need(len(rows)==6 and raw(rows)==(d/"r46-contexts.json").read_bytes() and h(raw(rows))==report["contexts_sha256"],"independent_context_bytes")
    faults=read(d/"r46-refusals.json")
    expected_faults=[dict(mode=mode,case=name,refusal=reason) for mode in MODES for name,reason in (
        ("old_or_foreign_publication","HOLD:r46_history_binding"),("changed_remote","HOLD:r46_remote_ref_changed"),("foreign_clock_boot","HOLD:r46_boot_mismatch"),("nonoverlap","HOLD:r46_temporal_bracket"),("foreign_native_scope","HOLD:r46_native_binding"),("worker_generation","HOLD:r46_worker_scope"),("foreign_policy","HOLD:r46_policy"),("changed_headroom","HOLD:r46_capacity_binding"),("expired_contract_promoted","HOLD:r46_native_nonpromotion"),("missing_obstructions","HOLD:r46_native_obstructions"),("actual_historical_resource_sample","HOLD:r46_boot_mismatch"))]
    need(faults==expected_faults and h(raw(faults))==report["refusals_sha256"],"retained_refusal_domain")
    return dict(boot=q["boot"],modes=q["modes"],scopes=scopes,bracket_stats=bracket_stats,publication_sha256=FLOOR,historical_boots=boots)
def parent(repo,archive,out):
    d=repo/P;rp=d/"receipt.json";v=read(rp);flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="89976ec9a02548755803173c3b3fdc498e7ae142","receipt_pin")
    need(v["status"]=="R46_R1_HISTORICAL_CURRENT_CONTEXT_SANDBOX_PASS" and v["run_id"]=="48729121966" and v["runner"]==RUNNER and v["tested_head"]==TESTED and v["fresh_boot"]==BOOT and v["independent_runner_certified"] is False and len(v["files"])==279,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==279 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"archive_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d,TESTED);need(a["boot"]==BOOT,"parent_boot")
    put(out/"r46-independent-parent-audit.json",dict(members=279,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**a,**FLAGS))
def extra(repo,d,head):
    r46=mod(repo,"r46_historical_current_context_sandbox");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join")
    hist=read(d/"r46-historical-context.json");prior=repo/P;cases=[]
    for mode in MODES:
        bs=[read(d/("r46-"+mode+"-"+s+".json")) for s in LABELS]
        a=read(d/("supervisor-anchor-"+mode+".json"))["anchor"]
        live=read(d/("live-headroom-"+mode+".json"));q={x["source_plan_pin"]:x for x in read(d/("joint-conditions-"+mode+".json"))}
        pair=live[0];joint=q[pair["source_plan_pin"]]
        def reject(name,reason,hh=hist,bb=bs,aa=a,pp=pair,jj=joint):
            try:r46.compose(p,j,hh,mode,bb,aa,pp,jj,head,hist)
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        # Use actual Sandbox observation records as stale inputs on this runner.
        stale=read(prior/("live-headroom-"+mode+".json"))[0]
        reject("actual_prior_native_pair","HOLD:r46_boot_mismatch",pp=stale)
        oldbr=[read(prior/("r46-"+mode+"-"+s+".json")) for s in LABELS]
        reject("actual_prior_remote_brackets","HOLD:r46_remote_ref_changed",bb=oldbr)
        reject("actual_prior_history","HOLD:r46_history_binding",hh=read(prior/"r46-historical-context.json"))
        reject("actual_prior_supervisor_anchor","HOLD:r46_boot_mismatch",aa=read(prior/("supervisor-anchor-"+mode+".json"))["anchor"])
        reject("other_native_joint", "HOLD:r46_native_binding",jj=q[live[1]["source_plan_pin"]])
        bb=copy.deepcopy(bs);bb[1]["label"]="after_end"
        reject("wrong_bracket_label","HOLD:r46_bracket_domain",bb=bb)
        pp=copy.deepcopy(pair);pp["owner_gate_retained"]=False
        reject("owner_gate_lost","HOLD:r46_owner_gate",pp=pp)
        pp=copy.deepcopy(pair);pp["worker_multiprocessing_alive_both"]=False
        reject("worker_not_live","HOLD:r46_owner_gate",pp=pp)
        pp=copy.deepcopy(pair);pp["last"]["cpu"]["usage_usec"]=pp["first"]["cpu"]["usage_usec"]-1
        reject("counter_regression","HOLD:r46_counter_regression",pp=pp)
        jj=copy.deepcopy(joint);jj["execution_permission"]=True
        reject("authority_promotion","HOLD:r46_native_nonpromotion",jj=jj)
    need(len(cases)==20,"extra_count")
    return dict(additional_cases=cases,actual_prior_invocation_inputs=True,fixture_only=True,**FLAGS)
def finish(repo,d):
    prior=read(d/"r46-independent-parent-audit.json");head=os.environ["GITHUB_SHA"];a=audit(repo,d,head)
    need(prior["members"]==279 and prior["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    need(prior["scopes"]==a["scopes"] and prior["historical_boots"]==a["historical_boots"],"fixed_semantic_scope")
    tests=extra(repo,d,head);put(d/"r46-independent-extra.json",tests)
    report=read(d/"r46-result.json");report.update(status="R46_R1_HISTORICAL_CURRENT_CONTEXT_INDEPENDENT_PASS",independent_runner_certified=True,independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=279,parent_sandbox_exact_git_bytes=True,independent_context_reconstructions=6,independent_resource_evaluations=48,retained_refusals_checked=22,additional_refusals=20,actual_prior_invocation_inputs=True,independent_bracket_stats=a["bracket_stats"],independent_mode_stats=a["modes"],extra_sha256=h(raw(tests)))
    flags(report);put(d/"r46-independent-result.json",report);print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
