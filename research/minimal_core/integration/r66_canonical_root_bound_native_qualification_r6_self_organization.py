"""R66 R6: evidence-bound self-organizing serialization shadow.
Reuse canonical dependency_residency.optimal/simulate and the actual v0.78
shadow assessment and internal selection. Observe exact inputs in the R65
historical archive constructor; compare finite cache policies on disjoint
trace slices in normal and optimized modes. A policy is only a future
candidate. No Native dispatch, current qualification, activation or change
to any resource contract. R1-R5 failures remain evidence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import base64,copy,hashlib,importlib,importlib.util,json,os,statistics,sys,tempfile,time
from collections import Counter
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="052450c85e290fcbf26f788324c7e39930310157"
PARENT_TREE="3105b182e8e6e2c24b2f3d1338210b4ed84016c8"
R5_TESTED="3d86e63019c0fde9f5b4db87c49fb08941f367f8"
R5="r66_canonical_root_bound_native_qualification_r5.py"
R5_BLOB="4fe6bbd50bdf36361ac907532bfd63af9981b8a2"
R5_E=E+"central-core-native-r66-r5-canonical-root-bound-native-qualification-48951807719-1/"
R5_RECEIPT="e7ca34fb30d1c04a213e9df1ed1a6a39ba3e3e29"
R5_ZIP="98f57595c2601dfb743bd2f5e1003733875716e15fe09ab040de9460f4483e48"
R5_BOOT="8b8f55fe-deba-46ba-ab77-705b108e7501"
R5_RUNNER="GitHub Actions 1000449166"
PINNED={
 "research/minimal_core/memoryos/dependency_residency.py":"0e2eff6e6292e8ae0f19dc4cc8f067fdfae9c51a",
 "research/minimal_core/memoryos/adaptive_residency.py":"214e1fafd66d3aa3540badaf22586ccf160810b2",
 "research/minimal_core/memoryos/lazy_history.py":"a73a88d9d6f903c9b5265b49eaa284440d904eb0",
 "research/minimal_core/memoryos/inputs.py":"aca97f457aeccb2146d19eecbfed83e73f67b1d2",
 "runtime/kuuos_self_organization_cycle_v0_78.py":"143209ae860586c251a05681093d23886ae9a005",
 "runtime/kuuos_self_organization_types_v0_78.py":"2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678",
 "runtime/kuuos_gauge_field_self_organization_types_v0_60.py":"8d9e200ca7bd646cb994178cf3c222e7e15c02e7",
 "runtime/kuuos_minimal_core_reassembly_v9_r21_r20.py":"597e59756b0ce688615f56b1cf7abf10f4e0efce"}
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
MODES=("normal","optimized")
MAX_EVENTS=12000
TRACE_PAYLOAD=8*1024*1024
PLAN_PAYLOAD=4*1024*1024
UNIT=4096
POLICIES=("original","r5_lru","site_lru","dependency_static")
HERE=Path(__file__).resolve()

def need(ok,msg):
    if not ok:raise ValueError("r66r6:"+msg)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,v):
    with p.open("xb") as f:f.write(raw(v));f.flush();os.fsync(f.fileno())
def load(path,oid,name):
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes())==oid,"source:"+str(path))
    spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def r5_at(repo):return load(repo/D/R5,R5_BLOB,"r66r6_fixed_R5")
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def checked_modules(root):
    for p,oid in PINNED.items():need(blob((root/p).read_bytes())==oid,"canonical_module:"+p)
    sys.path.insert(0,str(root))
    mods=[]
    for name in ("research.minimal_core.memoryos.dependency_residency","runtime.kuuos_self_organization_cycle_v0_78","runtime.kuuos_self_organization_types_v0_78"):
        m=importlib.import_module(name);p=Path(m.__file__).resolve().relative_to(root).as_posix()
        need(p in PINNED and blob((root/p).read_bytes())==PINNED[p],"import_identity:"+name)
        mods.append(m)
    return mods

def parent_audit(repo,root,out,archive):
    r5=r5_at(repo)
    need(r5.rev(repo,"HEAD^")==PARENT and r5.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r5.rev(repo,PARENT+"^")==R5_TESTED and r5.rev(repo,R5_TESTED+":"+D+R5)==R5_BLOB,"parent")
    r5.candidate_check(root);r5.fixture_check(root,out/"reexecution")
    need(boot()!=R5_BOOT and os.environ["RUNNER_NAME"]!=R5_RUNNER,"distinct_R5_runner")
    arc=r5.load(root/D/r5.R62,r5.R62_BLOB,"r66r6_archive")
    r=arc.archive(repo,archive,R5_E,PARENT,R5_RECEIPT,R5_ZIP,325)
    p=repo/R5_E
    need(r["status"]=="R66_R5_HOLD" and r["tested_head"]==R5_TESTED and r["run_id"]=="48951807719" and r["runner"]==R5_RUNNER and r["current_base_matches"] is True and r["observed_main_at_publication"]==MAIN and r["canonical_scoped_live_reexecution_certified"] is r["independent_runner_certified"] is False and all(r[k]==v for k,v in FLAGS.items()),"R5_receipt")
    c=read(p/"r65-cycle-normal.json");old=read(p/"reexecution/replay/crash/r62-normal.json")
    need(c["boot"]==old["boot"]==R5_BOOT and c["total_cpu_usec"]==180041735 and c["total_cpu_usec"]==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["refusal"]=="CPU_BUDGET" and c["exit_code"]==-9 and c["kill_issued"] is c["drained"] is True and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c["poll_interval_ms"]==20 and old["total_cpu_usec"]==100767284 and old["completion_unconfirmed"] is old["old_requests_refused"] is old["actual_service_sigkill"] is True,"R5_cycle")
    sp=p/"reexecution/replay/crash/r66-r4-seal-normal.json";s=read(sp);st=s["stats"]
    summary=read(p/"r66-r4-seal-summary.json")["reports"]
    need(summary["old-normal"]==dict(report=s,sha256=h(sp.read_bytes())) and all(summary[k] is None for k in ("fresh-normal","old-optimized","fresh-optimized")) and s["boot"]==R5_BOOT and s["audit_error"] is None and s["current_read_checks_skipped"] is s["qualification_results_cached"] is False,"R5_seal")
    need((st["calls"],st["hits"],st["key_cpu_ns"],st["misses"],st["size_bypasses"],st["evictions"])==(787693,458122,6217863931,28546,301025,28034),"R5_cost")
    fresh=p/"reexecution/replay/fresh/r53-normal"
    need((fresh/"r59-use-07.json").is_file() and not (fresh/"r59-use-08.json").exists() and not (fresh/"r60-execution-use.json").exists() and not (p/"r65-cycle-optimized.json").exists() and not (p/"r66-result.json").exists(),"R5_incomplete")
    pre=read(p/"r66-r4-seal-preflight.json")
    need(pre["exact_serializations"] is True and pre["baseline_cpu_ns"]==306534 and pre["candidate_cpu_ns"]==327905,"R5_preflight")
    put(out/"r66-r6-prior-R5-audit.json",dict(archive_members=325,exact_git_bytes=True,receipt_blob=R5_RECEIPT,archive_sha256=R5_ZIP,prior_boot=R5_BOOT,prior_runner=R5_RUNNER,prior_R5_remains_failed=True,prior_cpu_usec=c["total_cpu_usec"],prior_old_cpu_usec=old["total_cpu_usec"],prior_seal_stats=st,prior_preflight=pre,**FLAGS))

def capture(root,r5,r6):
    # Observe actual calls, not fabricated repeated values. Only capture exact
    # built-in typed inputs from the six already pinned serializer sites.
    sites=r5.seal_sources(root);original=json.dumps
    values={};events=[];cost=0;skipped=Counter();observed=Counter()
    def dispatch(value,*a,**kw):
        nonlocal cost
        result=original(value,*a,**kw)
        if a or kw!=KW:return result
        f=sys._getframe(1)
        try:site=sites.get(f.f_code.co_filename) if f.f_code.co_name=="seal" else None
        finally:del f
        if site is None:return result
        observed[site]+=1
        if len(events)>=MAX_EVENTS:skipped["event_limit"]+=1;return result
        try:key=r6.fast_key(value)
        except (TypeError,ValueError,RecursionError,OverflowError):skipped["unsupported"]+=1;return result
        k=(site,key)
        if k not in values:
            n=len(key)+sys.getsizeof(result)+128
            if len(key)>r5.KEY_MAX or cost+n>TRACE_PAYLOAD:skipped["payload_limit"]+=1;return result
            r6.verify_encoding(key)
            clone=copy.deepcopy(value);need(r6.fast_key(clone)==key and original(clone,**KW)==result,"captured_typed_input")
            values[k]=(clone,result,n);cost+=n
        else:need(values[k][1]==result,"exact_key_serialization_mismatch")
        events.append(k);return result
    json.dumps=dispatch
    try:
        with tempfile.TemporaryDirectory(prefix="r66-r6-shadow-") as td:
            q=Path(td);r6.archive_preflight(root,q);pre=read(q/"r65-r6-archive-preflight.json")
    finally:json.dumps=original
    need(pre["exact_projection"] is pre["all_prefix_read_sequences_equal"] is pre["altered_file_refused"] is True,"original_archive_oracle")
    need(len(events)>=30 and len(values)>=2,"observed_trace_domain")
    trace_hash=hashlib.sha256()
    for site,key in events:
        b=site.encode();trace_hash.update(len(b).to_bytes(4,"big")+b+len(key).to_bytes(8,"big")+key)
    return events,values,dict(observed_sites=dict(observed),captured_events=len(events),unique_inputs=len(values),accounted_payload_bytes=cost,skipped=dict(skipped),trace_sha256=trace_hash.hexdigest(),archive_preflight=pre,actual_constructor_observation=True,full_live_workload_observed=False)

def make_plans(events,values,dep,r5):
    # Select from exact typed input identities, not digest aliases. Quantize
    # costs UP to 4 KiB units for bounded finite dependency optimization.
    counts=Counter(events)
    eligible=[k for k,n in counts.items() if n>1 and 256<=len(k[1])<=r5.KEY_MAX and values[k][2]<=PLAN_PAYLOAD]
    eligible=sorted(eligible,key=lambda k:(-counts[k],values[k][2],k))[:48]
    ids={k:(k[0],i) for i,k in enumerate(eligible)}
    reverse={v:k for k,v in ids.items()}
    t=[ids[k] for k in events if k in ids]
    sizes={ids[k]:(values[k][2]+UNIT-1)//UNIT for k in eligible}
    chosen,used,benefit=dep.optimal(t,sizes,PLAN_PAYLOAD//UNIT)
    chosen=tuple(chosen)
    sim=dep.simulate(t,sizes,"static",PLAN_PAYLOAD//UNIT,chosen)
    need(sim["template_hits"]==benefit and sim["peak_resident_bytes"]==used,"dependency_optimizer_reconcile")
    sel=sorted(reverse[k] for k in chosen)
    need(len(sel)<=48 and sum(values[k][2] for k in sel)<=PLAN_PAYLOAD,"selected_plan_bounds")
    sites=sorted({k[0] for k in sel})
    rows=[dict(site=site,key_base64=base64.b64encode(key).decode("ascii")) for site,key in sel]
    plans=dict(original=dict(kind="original"),r5_lru=dict(kind="r5_lru"),site_lru=dict(kind="site_lru",sites=sites),dependency_static=dict(kind="dependency_static",sites=sites,selected=rows))
    return plans,dict(eligible_items=len(eligible),training_events=len(events),dependency_events=len(t),selected_count=len(sel),reserved_units=used,unit_bytes=UNIT,observed_decode_count_benefit=benefit,simulation=sim,cache_plan_contains_no_serialized_results=True)

def execute_policy(events,values,plan,r5,r6):
    original=json.dumps;kind=plan["kind"]
    memo=r5.SealMemo(r6,original) if kind in ("r5_lru","site_lru") else None
    sites=set(plan.get("sites",[]))
    selected={(v["site"],base64.b64decode(v["key_base64"],validate=True)) for v in plan.get("selected",[])}
    cache={};cost=0;stats=Counter()
    def encode(site,v):
        nonlocal cost
        if kind=="r5_lru" or (kind=="site_lru" and site in sites):return memo.encode(site,v)
        if kind!="dependency_static" or site not in sites:return original(v,**KW)
        key=r6.fast_key(v);k=(site,key)
        if k not in selected:return original(v,**KW)
        if k in cache:
            stats["hits"]+=1
            x=cache[k]
            if stats["hits"]==1 or stats["hits"]%256==0:need(original(v,**KW)==x,"static_original_recheck")
            return x
        x=original(v,**KW);need(r6.fast_key(v)==key,"static_input_mutated")
        n=len(key)+sys.getsizeof(x)+128
        need(cost+n<=PLAN_PAYLOAD and len(cache)<48,"static_budget")
        cost+=n;cache[k]=x;stats["admissions"]+=1;return x
    t=time.process_time_ns();outputs=[encode(k[0],values[k][0]) for k in events];elapsed=time.process_time_ns()-t
    need(outputs==[values[k][1] for k in events] and all(r6.fast_key(values[k][0])==k[1] for k in set(events)),"shadow_output_or_input_mismatch")
    return dict(cpu_ns=elapsed,exact_serializations=len(outputs),stats=memo.report() if memo else dict(stats,entries=len(cache),accounted_cache_bytes=cost))

def shadow(repo,root,out,mode):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    r5=r5_at(repo);r5.candidate_check(root);r5.fixture_check(root,out/"reexecution")
    r6=r5.load(root/D/r5.R6,r5.R6_BLOB,"r66r6_original_R6")
    dep,cycle,types=checked_modules(root)
    events,values,trace=capture(root,r5,r6)
    cut=len(events)//3;segments=(events[:cut],events[cut:2*cut],events[2*cut:])
    plans,dependency=make_plans(segments[0]+segments[1],values,dep,r5)
    observations={}
    for index,ev in enumerate(segments):
        rec={p:[] for p in POLICIES}
        for trial in range(3):
            order=POLICIES[trial:]+POLICIES[:trial]
            for p in order:rec[p].append(execute_policy(ev,values,plans[p],r5,r6))
        observations[str(index)]=dict(role="training" if index<2 else "heldout_reobservation",events=len(ev),measurements={p:dict(trials=rs,median_cpu_ns=int(statistics.median(x["cpu_ns"] for x in rs))) for p,rs in rec.items()})
    put(out/("r66-r6-shadow-"+mode+".json"),dict(mode=mode,boot=boot(),runner=os.environ["RUNNER_NAME"],canonical_root=MAIN,canonical_tree=TREE,source_pins=PINNED,trace=trace,dependency=dependency,plans=plans,observations=observations,all_observed_serializations_exact=True,full_live_workload_observed=False,**FLAGS))

def select(repo,root,out):
    r5=r5_at(repo);r5.candidate_check(root);r5.fixture_check(root,out/"reexecution")
    dep,cycle,t=checked_modules(root)
    prior=read(out/"r66-r6-prior-R5-audit.json");need(prior["exact_git_bytes"] is prior["prior_R5_remains_failed"] is True,"R5_audit")
    reports={m:read(out/("r66-r6-shadow-"+m+".json")) for m in MODES}
    for m,r in reports.items():
        need(r["mode"]==m and r["boot"]==boot() and r["runner"]==os.environ["RUNNER_NAME"] and r["canonical_root"]==MAIN and r["canonical_tree"]==TREE and r["source_pins"]==PINNED and r["all_observed_serializations_exact"] is True and all(r[k]==v for k,v in FLAGS.items()),"shadow_binding")
        need(set(r["observations"])=={"0","1","2"},"shadow_context_domain")
        for i,o in r["observations"].items():
            need(o["role"]==("training" if i!="2" else "heldout_reobservation") and set(o["measurements"])==set(POLICIES),"shadow_context")
            for v in o["measurements"].values():
                need(len(v["trials"])==3 and all(x["exact_serializations"]==o["events"] and x["cpu_ns"]>0 for x in v["trials"]) and v["median_cpu_ns"]==int(statistics.median(x["cpu_ns"] for x in v["trials"])),"shadow_measurements")
    coords=tuple(sorted(m+"-"+i for m in MODES for i in ("0","1")))
    protected=("cpu_limit","wall_limit","supervisor_limit","service_limit","checks_preserved")
    state=t.StructureState(0,tuple(sorted([(k,1.0) for k in coords+protected])),tuple(sorted(protected)))
    contexts=[]
    for key in coords:
        contexts.append(t.ObservationContext(key,tuple(sorted((k,0.0 if k in coords else 1.0) for k in coords+protected)),tuple(sorted((k,1.0 if k==key or k in protected else 0.0) for k in coords+protected))))
    policy=t.SelfOrganizationPolicy(max_candidates=2,max_changed_coordinates=len(coords),tolerance=1e-9,require_shadow_nonworsening=True,require_strict_shadow_improvement=True,require_reobservation_nonworsening=True)
    diagnosis=cycle.diagnose_structure(state,cycle.observe_structure(state,contexts[0]),contexts[0])
    candidates=[];reasons={}
    for name in ("site_lru","dependency_static"):
        if raw(reports["normal"]["plans"][name])!=raw(reports["optimized"]["plans"][name]):
            reasons[name]="MODE_PLAN_MISMATCH";continue
        if not reports["normal"]["plans"][name].get("sites"):
            reasons[name]="EMPTY_OBSERVED_DEPENDENCIES";continue
        ratios={};okay=True
        for m,r in reports.items():
            for i in ("0","1"):
                ms=r["observations"][i]["measurements"];base=ms["original"]["median_cpu_ns"];old=ms["r5_lru"]["median_cpu_ns"];new=ms[name]["median_cpu_ns"]
                ratios[m+"-"+i]=new/base
                if new*100>base*95 or new>old:okay=False
        if not okay:reasons[name]="TRAINING_CPU_MARGIN_OR_R5_COMPARATOR";continue
        candidates.append(t.FiniteStructureCandidate(name,state.digest,tuple(sorted((k,v-1.0) for k,v in ratios.items())),diagnosis.digest))
    evaluated=cycle.evaluate_finite_candidates(state,tuple(candidates),tuple(contexts),policy)
    choice=cycle.select_internal_candidate(evaluated)
    selected=choice[1].candidate_id if choice else None
    accepted=selected
    reobserved={}
    if selected:
        for m,r in reports.items():
            ms=r["observations"]["2"]["measurements"];base=ms["original"]["median_cpu_ns"];old=ms["r5_lru"]["median_cpu_ns"];new=ms[selected]["median_cpu_ns"]
            ok=new*100<=base*95 and new<=old
            reobserved[m]=dict(original_cpu_ns=base,R5_cpu_ns=old,candidate_cpu_ns=new,nonworsening_with_margin=ok)
            if not ok:accepted=None
    result=dict(status="R66_R6_SELF_ORGANIZATION_SHADOW_OBSERVED",canonical_root=MAIN,canonical_tree=TREE,source_pins=PINNED,prior_R5_failure_members=325,prior_R5_failure_revalidated=True,prior_R5_remains_failed=True,shadow_receipts={m:h((out/("r66-r6-shadow-"+m+".json")).read_bytes()) for m in MODES},initial_structure=state.to_dict(),policy=policy.to_dict(),diagnosis=diagnosis.to_dict(),evaluated=[dict(candidate=c.to_dict(),assessment=a.to_dict(),state=st.to_dict()) for st,c,a in evaluated],candidate_reasons=reasons,provisional_candidate=selected,reobservation=reobserved,rollback_performed=selected is not None and accepted is None,next_cycle_candidate=accepted,next_cycle_plan=reports["normal"]["plans"][accepted] if accepted else None,active_now=False,future_only=True,canonical_scoped_live_reexecution_certified=False,full_live_workload_observed=False,optimization_speedup_certified=False,independent_runner_certified=False,resource_contract_changed=False,**FLAGS)
    put(out/"r66-result.json",result);print("R66 R6 shadow candidate:",accepted,"(not activated)",flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent_audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="shadow":shadow(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif op=="select":select(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
