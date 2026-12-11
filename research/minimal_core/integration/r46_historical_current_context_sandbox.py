"""R46: retain historical publication and fresh Native observation as distinct domains.
Remote read brackets enclose live observation, but do not prove continuous remote
stability. No historical sample can authorize or fund a different invocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-checkpoint-publication-r45-independent-48724543439-1"
PIN="a5ae5a699c5de6333d2b1ec3f07750f0d4eed342"
TESTED="f80a5ee8f1481f4021cb5a08b140bb170f979fcc"
ZIP="8f71a9931def19a8ae0bcda4e34dddaaa66f143c96cd32c08b3772834fd4c051"
BOOT="c7c0a6c0-b25c-4bf5-8815-11a9927aabc8"
RUNNER="GitHub Actions 1000448164"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
CANONICAL="8767795919da8028c6bd09174c49ed12996598fa"
FLOOR="de69008ee97343ebdbfd4545a98d282d52617d9080449c0a2556b5b47d84963e"
BRANCH="research/minimal-core-v9-r17-native-cycle-20261208"
POLICY="345c3f748c85c3d698bde4de32b4a30721abe61e0a0822a47516b0bf470b8dac"
R44CUSTODY="a5b2e9f3ef9190e3173b977450413555a79ad5bfe9b6cd41db3e3275b41933de"
R44MANIFEST="a0604275badaa79dfc3115503a197d2eb2c073c0133dee4c68281657cb26ec57"
MODES=("normal","optimized")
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
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"r46_non_authority")
def parent(repo,archive,out):
    old=mod(repo,"r45_checkpoint_publication_sandbox");ind=mod(repo,"r45_checkpoint_publication_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="3613ed2b270601456c31fd1c9b528597d25009bd","parent_receipt")
    need(v["status"]=="R45_R1_CHECKPOINT_PUBLICATION_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["tested_head"]==TESTED and v["run_id"]=="48724543439" and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["publication_floor"]==FLOOR and v["prior_refusals_rederived"]==9 and v["additional_refusals"]==10,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==6 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    need((d/"remote-observations.txt").read_bytes()==(TESTED+"\n") .encode()*3,"parent_remote")
    expected=ind.binding(repo);now=ind.namespace(repo,PIN,expected)
    need(ind.observe(TESTED,TESTED,TESTED,FLOOR,FLOOR,now,expected)==v["verification"],"parent_observation")
    # Reconstruct the two public generations from the exact certified R44 custody.
    c=mod(repo,"r44_cross_runner_checkpoint_sandbox")
    cp=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1/custody.zip"
    m,b=c.read_custody(cp,R44CUSTODY);need(h(b["manifest.json"])==R44MANIFEST,"custody_manifest")
    a,z=[json.loads(expected[n]) for n in ind.NAMES]
    e1=old.publication(repo,m,b,1,"0"*64,a["context"]);e2=old.publication(repo,m,b,2,e1["sha256"],a["context"])
    need(old.validate_records(a,z,e1,e2,b)==z and z["sha256"]==FLOOR,"publication_reconstruction")
    put(out/"r46-parent-audit.json",dict(members=6,exact_git_bytes=True,crc=True,archive_sha256=ZIP,
        publication_sha256=FLOOR,publications_reconstructed=2,retained_prior_refusals=19,**FLAGS))
def stamp(repo,out,mode,label,ref):
    p=mod(repo,"r40_scoped_resource_policy")
    need(label in ("before_begin","before_end","after_begin","after_end") and mode in MODES,"stamp_domain")
    need(re.fullmatch("[0-9a-f]{40}",ref) is not None,"ref_domain")
    put(out/("r46-"+mode+"-"+label+".json"),dict(ref=ref,stamp=p.stamp(),mode=mode,label=label))
def historic(repo,head):
    ind=mod(repo,"r45_checkpoint_publication_independent")
    expected=ind.binding(repo);now=ind.namespace(repo,head,expected)
    need(subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",PIN,head]).returncode==0,"HOLD:r46_parent_not_ancestor")
    publication=json.loads(now[ind.NAMES[1]])
    # This is the old R43 fixture boot, never a current Native identity.
    c=mod(repo,"r44_cross_runner_checkpoint_sandbox")
    cp=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1/custody.zip"
    m,b=c.read_custody(cp,R44CUSTODY)
    boots={}
    for mode in MODES:
        g=json.loads(b[mode+"/genesis-journal.jsonl"].splitlines()[0])
        boots[mode]=g["payload"]["sample"]["boot_id"]
    return dict(ref=head,publication_sha256=publication["sha256"],generation=2,mode_records=publication["modes"],
        historical_resource_boots=boots,custody_sha256=R44CUSTODY,scope="HISTORICAL_RESEARCH_FIXTURE_ONLY")
def compose(p,j,history,mode,brackets,anchor,pair,joint,expected_head,expected_history):
    need(raw(history)==raw(expected_history),"HOLD:r46_history_binding")
    need(history["publication_sha256"]==FLOOR and history["generation"]==2 and history["scope"]=="HISTORICAL_RESEARCH_FIXTURE_ONLY","HOLD:r46_publication")
    need(mode in MODES,"HOLD:r46_mode")
    need(len(brackets)==4 and [x["label"] for x in brackets]==["before_begin","before_end","after_begin","after_end"] and all(x["mode"]==mode for x in brackets),"HOLD:r46_bracket_domain")
    need(all(x["ref"]==expected_head==history["ref"] for x in brackets),"HOLD:r46_remote_ref_changed")
    a,b,c,d=[x["stamp"] for x in brackets]
    start=anchor["start"];x=pair["first"];y=pair["last"]
    for t in (a,b,c,d,start):p.check_stamp(t)
    j.check_sample(x);j.check_sample(y)
    need(a["boot_id"]==b["boot_id"]==c["boot_id"]==d["boot_id"]==start["boot_id"]==x["boot_id"]==y["boot_id"]==joint["boot_id"],"HOLD:r46_boot_mismatch")
    need(x["boot_id"] not in set(history["historical_resource_boots"].values()),"HOLD:r46_historical_resource_substitution")
    need(a["boot_after_ns"]<=b["boot_before_ns"]<=b["boot_after_ns"]<=start["boot_before_ns"]<=start["boot_after_ns"]<=x["boot_before_ns"]<=x["boot_after_ns"]<=y["boot_before_ns"]<=y["boot_after_ns"]<=c["boot_before_ns"]<=c["boot_after_ns"]<=d["boot_before_ns"]<=d["boot_after_ns"],"HOLD:r46_temporal_bracket")
    need(d["boot_after_ns"]-a["boot_before_ns"]<=240000000000,"HOLD:r46_observation_window")
    need(pair["scope_pin"]==joint["scope_pin"] and pair["source_plan_pin"]==joint["source_plan_pin"] and pair["native_observation_pin"]==joint["native_observation_pin"] and pair["measurement_sha256"]==joint["r36_measurement_sha256"],"HOLD:r46_native_binding")
    need(all(x[k]==y[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")) and joint["cgroup"]==x["cgroup"] and joint["inode"]==x["inode"] and joint["native_worker"]==x["worker_identity"] and joint["root_identity"]==x["root_identity"],"HOLD:r46_worker_scope")
    need(pair["owner_gate_retained"] is True and pair["worker_multiprocessing_alive_both"] is True and pair["authority"] is False and pair["execution_permission"] is False,"HOLD:r46_owner_gate")
    need(pair["policy_sha256"]==POLICY and pair["anchor_sha256"]==pin(anchor) and h(p.policy_bytes())==POLICY,"HOLD:r46_policy")
    need(all(x["cpu"][k]<=y["cpu"][k] for k in x["cpu"]),"HOLD:r46_counter_regression")
    small=[]
    for label,s in (("first",x),("last",y)):
        ev=pair[label+"_evaluations"]
        need(set(ev)==set(p.demands()) and all(raw(ev[k])==raw(p.evaluate(p.policy_bytes(),anchor,s,req)) for k,req in p.demands().items()),"HOLD:r46_capacity_binding")
        small.append(ev["small"]["numerical_headroom_observed"])
    need(joint["qualification"]=="HOLD" and joint["local_native_contract_time_condition"] is False and joint["authority"] is False and joint["execution_permission"] is False,"HOLD:r46_native_nonpromotion")
    need(set(joint["obstruction_reasons"])=={"NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"},"HOLD:r46_native_obstructions")
    return dict(status="HISTORICAL_AND_FRESH_OBSERVATION_CONTEXT_MATCHED_HOLD",mode=mode,
        historical_publication_sha256=history["publication_sha256"],historical_checkpoint_tip=history["mode_records"][mode]["checkpoint_tip"],
        historical_resource_boot=history["historical_resource_boots"][mode],historical_resource_scope_distinct=True,
        observed_remote_ref=expected_head,remote_brackets_sha256=pin(brackets),fresh_anchor_sha256=pin(anchor),
        fresh_native_scope_pin=pair["scope_pin"],fresh_source_plan_pin=pair["source_plan_pin"],
        fresh_native_observation_pin=pair["native_observation_pin"],fresh_measurement_sha256=pair["measurement_sha256"],
        fresh_pair_sha256=pin(pair),fresh_joint_sha256=pin(joint),fresh_boot=x["boot_id"],
        small_fixture_fits_at_samples=small,qualification="HOLD",obstruction_reasons=joint["obstruction_reasons"],
        **FLAGS)
def finish(repo,out):
    p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");old=mod(repo,"r40_native_resource_policy_independent_r4_r2")
    a=old.audit(out);need(a["boot"]!=BOOT,"fresh_native_boot")
    need(read(out/"r46-parent-audit.json")["exact_git_bytes"] is True,"parent_audit")
    head=os.environ["GITHUB_SHA"];history=historic(repo,head)
    put(out/"r46-historical-context.json",history)
    rows=[];faults=[];projection=[]
    for mode in MODES:
        brackets=[read(out/("r46-"+mode+"-"+s+".json")) for s in ("before_begin","before_end","after_begin","after_end")]
        sv=read(out/("supervisor-anchor-"+mode+".json"));anchor=sv["anchor"];meter=read(out/("cgroup-"+mode+".json"))
        need(meter["boot_id"]==a["boot"] and meter["drained"] is True and sv["after"]["boot_after_ns"]<=brackets[2]["stamp"]["boot_before_ns"],"supervisor_bracket")
        live=read(out/("live-headroom-"+mode+".json"));joint={x["source_plan_pin"]:x for x in read(out/("joint-conditions-"+mode+".json"))}
        for pair in live:
            q=joint[pair["source_plan_pin"]]
            x=compose(p,j,history,mode,brackets,anchor,pair,q,head,history);flags(x);rows.append(x)
            projection.append(dict(mode=mode,scope=x["fresh_native_scope_pin"],qualification=x["qualification"]))
        pair=live[0];q=joint[pair["source_plan_pin"]]
        def reject(name,reason,hh=history,bb=brackets,aa=anchor,pp=pair,qq=q):
            try:compose(p,j,hh,mode,bb,aa,pp,qq,head,history)
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));faults.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        hh=copy.deepcopy(history);hh["publication_sha256"]="0"*64
        reject("old_or_foreign_publication","HOLD:r46_history_binding",hh=hh)
        bb=copy.deepcopy(brackets);bb[3]["ref"]="0"*40
        reject("changed_remote","HOLD:r46_remote_ref_changed",bb=bb)
        bb=copy.deepcopy(brackets);bb[1]["stamp"]["boot_id"]=history["historical_resource_boots"][mode]
        reject("foreign_clock_boot","HOLD:r46_boot_mismatch",bb=bb)
        bb=copy.deepcopy(brackets);bb[2]["stamp"]["boot_before_ns"]=pair["last"]["boot_before_ns"];bb[2]["stamp"]["boot_after_ns"]=pair["last"]["boot_before_ns"]
        reject("nonoverlap","HOLD:r46_temporal_bracket",bb=bb)
        qq=copy.deepcopy(q);qq["scope_pin"]="0"*64
        reject("foreign_native_scope","HOLD:r46_native_binding",qq=qq)
        pp=copy.deepcopy(pair);pp["last"]["worker_identity"]["start_ticks"]+=1
        reject("worker_generation","HOLD:r46_worker_scope",pp=pp)
        pp=copy.deepcopy(pair);pp["policy_sha256"]="0"*64
        reject("foreign_policy","HOLD:r46_policy",pp=pp)
        pp=copy.deepcopy(pair);pp["first_evaluations"]["small"]["cpu_remaining_usec"]+=1
        reject("changed_headroom","HOLD:r46_capacity_binding",pp=pp)
        qq=copy.deepcopy(q);qq["local_native_contract_time_condition"]=True
        reject("expired_contract_promoted","HOLD:r46_native_nonpromotion",qq=qq)
        qq=copy.deepcopy(q);qq["obstruction_reasons"]=[]
        reject("missing_obstructions","HOLD:r46_native_obstructions",qq=qq)
        # Old resource sample from R43 is real historical data, not a
        # constructed current observation. It must fail the fresh boot join.
        c=mod(repo,"r44_cross_runner_checkpoint_sandbox")
        cp=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1/custody.zip"
        _,b=c.read_custody(cp,R44CUSTODY)
        pp=copy.deepcopy(pair);pp["first"]=json.loads(b[mode+"/genesis-journal.jsonl"].splitlines()[0])["payload"]["sample"]
        reject("actual_historical_resource_sample","HOLD:r46_boot_mismatch",pp=pp)
    need(len(rows)==6 and len(faults)==22,"r46_counts")
    need(sorted((x["scope"],x["qualification"]) for x in projection if x["mode"]=="normal")==sorted((x["scope"],x["qualification"]) for x in projection if x["mode"]=="optimized"),"r46_mode_scope")
    put(out/"r46-contexts.json",rows);put(out/"r46-refusals.json",faults)
    put(out/"r46-result.json",dict(status="R46_R1_HISTORICAL_CURRENT_CONTEXT_SANDBOX_PASS",
        independent_runner_certified=False,parent_members_rehashed=6,publications_reconstructed=2,
        fresh_native_contexts=6,fresh_resource_evaluations=48,refusal_count=22,
        fresh_boot=a["boot"],mode_stats=a["modes"],observed_remote_ref=head,publication_floor=FLOOR,
        contexts_sha256=h(raw(rows)),refusals_sha256=h(raw(faults)),historical_scope_not_native_scope=True,
        actual_remote_read_brackets=True,network_isolated_native_worker=True,terminal_observation_not_current_permission=True,
        source_main=MAIN,canonical_main_compatibility_observed=CANONICAL,**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="stamp":stamp(Path(sys.argv[2]),Path(sys.argv[3]),*sys.argv[4:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
