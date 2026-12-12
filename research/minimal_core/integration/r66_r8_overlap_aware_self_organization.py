"""R66 R8: overlap-aware self-organization of pure canonical serialization.
R7 local improvements did not descend to aggregate improvement. Test the
observed loss of cross-site reuse, without identifying provenance or
qualification. Only the immutable JSON string of the exact same typed
input and pinned serializer contract is shared, within one process.
R1-R7 evidence remains unchanged. No native dispatch or active learning.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,pickle,statistics,sys,threading,time
from collections import Counter,OrderedDict
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="e3de2a10210de22606ab5e555b0fc13bc0f7bfc8"
PARENT_TREE="43e3fc674c75580b8295c095afa0bfdcec6e4705"
R7_TESTED="e1571064397e9a0fac3d1528e256180f70dbdd9c"
R7="r66_r7_contextual_self_organization.py"
R7_BLOB="a170328516b0bc3be8376716bc1a69ed1a45bc93"
R7_E=E+"central-core-native-r66-r7-contextual-self-organization-48957129040-1/"
R7_RECEIPT="cbf398de7b99c006e872aac35e37106185dc89f0"
R7_RESULT="7bc494fa74365019d20b1fa16acf22c59bc96666"
R7_ZIP="a8bc0a03519d5987ef4b9f0c448923ba601d73029f08598da0404695a54bddf6"
R7_BOOT="7b17a6ed-55dd-44bd-ab87-3a4b80b35ae8"
R7_RUNNER="GitHub Actions 1000449170"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
MODES=("normal","optimized")
ORDERS=("observed","reversed")
BASELINES=("original","r5_lru","r7_local")
CANDIDATES=("shared_128","shared_256","shared_1024")
TRIALS=5
CAP=64*1024*1024
ENTRIES=512
KEY_MAX=1024*1024
def need(ok,why):
    if not ok:raise ValueError("r66r8:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def setup(repo,root,out):
    p=repo/D/R7;need(not p.is_symlink() and blob(p.read_bytes())==R7_BLOB,"R7_source")
    spec=importlib.util.spec_from_file_location("r66r8_fixed_R7",p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    return (m,*m.setup(repo,root,out))
def audit_parent(repo,root,out,archive):
    r7,a,r5,r6,cycle,t=setup(repo,root,out)
    need(r5.rev(repo,"HEAD^")==PARENT and r5.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r5.rev(repo,PARENT+"^")==R7_TESTED and r5.rev(repo,R7_TESTED+":"+D+R7)==R7_BLOB,"parent")
    need(boot()!=R7_BOOT and os.environ["RUNNER_NAME"]!=R7_RUNNER,"distinct_R7_runner")
    arc=r5.load(root/D/r5.R62,r5.R62_BLOB,"r66r8_archive")
    r=arc.archive(repo,archive,R7_E,PARENT,R7_RECEIPT,R7_ZIP,35)
    p=repo/R7_E;res=read(p/"r66-result.json")
    need(blob((p/"r66-result.json").read_bytes())==R7_RESULT and all(r[k]==v for k,v in res.items()),"R7_result")
    need(r["status"]=="R66_R7_CONTEXTUAL_SELF_ORGANIZATION_SHADOW_OBSERVED" and r["tested_head"]==R7_TESTED and r["run_id"]=="48957129040" and r["runner"]==R7_RUNNER and r["current_base_matches"] is True and r["observed_main_at_publication"]==MAIN and r["rollback_performed"] is True and r["next_cycle_candidate"] is r["next_cycle_plan"] is None and r["active_now"] is False and r["future_only"] is True and r["all_observed_serializations_exact"] is True and r["full_live_workload_observed"] is r["canonical_scoped_live_reexecution_certified"] is r["independent_runner_certified"] is False and all(r[k]==v for k,v in FLAGS.items()),"R7_scope")
    plan=p/"r66-r7-frozen-plan.json";v=read(plan)
    need(h(plan.read_bytes())==r["frozen_plan_sha256"] and v["site_policy"]==r["provisional_site_policy"] and set(v["site_policy"].values())=={"compact"},"R7_plan")
    audit={}
    for m in MODES:
        train=p/("r66-r7-train-"+m+".json");f=p/("r66-r7-heldout-"+m+".json");x=read(f)
        need(h(train.read_bytes())==v["training_receipts"][m] and h(f.read_bytes())==r["heldout_receipts"][m] and x["mode"]==m and x["boot"]==R7_BOOT and x["runner"]==R7_RUNNER and x["frozen_plan_sha256"]==h(plan.read_bytes()),"R7_heldout")
        derived={}
        for site,o in x["observations"].items():
            ms=o["measurements"]
            for q in ms.values():need(len(q["trials"])==5 and q["median_cpu_ns"]==int(statistics.median(z["cpu_ns"] for z in q["trials"])) and all(z["exact_serializations"]==o["events"] for z in q["trials"]),"R7_median")
            b=ms["original"]["median_cpu_ns"];old=ms["r5_lru"]["median_cpu_ns"];new=ms["contextual"]["median_cpu_ns"]
            derived[site]=dict(original_cpu_ns=b,R5_cpu_ns=old,candidate_cpu_ns=new,nonworsening=new<=old and new<=b)
        need(derived==r["reobservation"][m] and not derived["aggregate"]["nonworsening"] and all(z["nonworsening"] for k,z in derived.items() if k!="aggregate"),"R7_rollback_rederived")
        ms=x["observations"]["aggregate"]["measurements"]
        need(x["observations"]["aggregate"]["events"]==1206 and all(z["legacy"]["hits"]==803 and z["legacy"]["misses"]==258 for z in ms["r5_lru"]["trials"]) and all(z["compact"]["hits"]==734 and z["compact"]["misses"]==327 for z in ms["contextual"]["trials"]),"R7_reuse_loss")
        audit[m]=dict(reobservation=derived,legacy_hits=803,local_hits=734,hit_difference=69)
    need(read(out/"r66-r7-parent-audit.json")["rollback_rederived"] is True,"R6_parent_retained")
    put(out/"r66-r8-parent-audit.json",dict(archive_members=35,exact_git_bytes=True,receipt_blob=R7_RECEIPT,archive_sha256=R7_ZIP,prior_runner=R7_RUNNER,prior_boot=R7_BOOT,rollback_rederived=True,local_improvement_not_global=True,prior_candidate_not_activated=True,observations=audit,**FLAGS))

class Shared:
    """A single process-local cache, full typed byte key, one JSON contract.
    The source site remains separate evidence; only pure output is shared.
    """
    def __init__(self,r6,minimum):
        self.r6=r6;self.minimum=minimum;self.owner=(os.getpid(),threading.get_ident())
        self.encoder=json.JSONEncoder(**KW);self.original=json.dumps
        self.cache=OrderedDict();self.bytes=0;self.peak=0
        self.hits=0;self.misses=0;self.bypasses=0;self.evictions=0;self.rechecks=0
        self.cross_hits=0;self.pairs=Counter();self.checked_pairs=set()
        self.encoder_type=json.JSONEncoder;self.c_encoder=json.encoder.c_make_encoder
    def encode(self,site,v):
        if (os.getpid(),threading.get_ident())!=self.owner or json.dumps is not self.original or json.JSONEncoder is not self.encoder_type or json.encoder.c_make_encoder is not self.c_encoder:
            self.bypasses+=1;return json.dumps(v,**KW)
        if type(v) in (str,int,float,bool,type(None)) and (type(v) is not str or len(v)<self.minimum):
            self.bypasses+=1;return self.encoder.encode(v)
        try:key=self.r6.fast_key(v)
        except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
            self.bypasses+=1;return self.original(v,**KW)
        if len(key)<self.minimum or len(key)>KEY_MAX:
            self.bypasses+=1;return self.encoder.encode(v)
        entry=self.cache.get(key)
        if entry is not None:
            self.hits+=1;self.cache.move_to_end(key);value,cost,origin=entry
            cross=origin!=site;pair=(origin,site)
            if cross:
                self.cross_hits+=1;self.pairs[pair]+=1
            if self.hits==1 or self.hits%256==0 or (cross and pair not in self.checked_pairs):
                need(self.original(v,**KW)==value,"shared_original_recheck")
                self.rechecks+=1
                if cross:self.checked_pairs.add(pair)
            return value
        self.misses+=1
        value=self.encoder.encode(v)
        need(self.r6.fast_key(v)==key,"input_mutation")
        cost=len(key)+sys.getsizeof(value)+sys.getsizeof(site)+192
        if cost<=CAP:
            while self.cache and (len(self.cache)>=ENTRIES or self.bytes+cost>CAP):
                _,(_,n,_)=self.cache.popitem(last=False);self.bytes-=n;self.evictions+=1
            self.cache[key]=(value,cost,site);self.bytes+=cost;self.peak=max(self.peak,self.bytes)
        return value
    def report(self):
        return dict(hits=self.hits,misses=self.misses,bypasses=self.bypasses,evictions=self.evictions,periodic_and_overlap_rechecks=self.rechecks,cross_site_hits=self.cross_hits,overlap_pairs=[[a,b,n] for (a,b),n in sorted(self.pairs.items())],checked_overlap_pairs=[list(k) for k in sorted(self.checked_pairs)],entries=len(self.cache),accounted_cache_bytes=self.bytes,peak_accounted_cache_bytes=self.peak)

def selftest(r6):
    c=Shared(r6,256);v={"z":"日本語"*200,"a":[True,1,1.0,-0.0]};first=c.encode("A",v)
    need(first==json.dumps(v,**KW)==c.encode("B",v) and c.cross_hits==1 and len(c.cache)==1,"cross_site_exact")
    v["a"]=[1,1,1.0,0.0];need(c.encode("B",v)==json.dumps(v,**KW)!=first,"typed_mutation")
    v["a"]=[True,1,1.0,-0.0];need(c.encode("A",v)==first,"restore_exact")
    invalid={"x":"a"*1024,"bad":float("nan")};n=len(c.cache)
    try:json.dumps(invalid,**KW)
    except ValueError as e:expected=str(e)
    else:raise ValueError("invalid_fixture")
    try:c.encode("B",invalid)
    except ValueError as e:need(str(e)==expected and len(c.cache)==n,"invalid_refusal")
    else:raise ValueError("invalid_accepted")
    return dict(cross_site_exact=True,typed_mutation_recomputed=True,invalid_refusal_unchanged=True,full_key_selftest=r6.key_selftest())

def measure(r7,r5,r6,events,values,policies):
    sites={k[0] for k in events};res={p:[] for p in policies}
    for trial in range(TRIALS):
        order=policies[trial%len(policies):]+policies[:trial%len(policies)]
        if trial%2:order=tuple(reversed(order))
        for p in order:
            if p in BASELINES:
                method={"original":"original","r5_lru":"r5_lru","r7_local":"compact"}[p]
                z=r7.run_policy(events,values,{s:method for s in sites},r5,r6)
            else:
                need(p in CANDIDATES,"policy_domain")
                memo=Shared(r6,int(p.split("_")[1]));start=time.process_time_ns()
                xs=[memo.encode(k[0],values[k][0]) for k in events];elapsed=time.process_time_ns()-start
                need(xs==[values[k][1] for k in events] and all(r6.fast_key(values[k][0])==k[1] for k in set(events)),"exact_shared_results")
                st=memo.report()
                need(st["entries"]<=ENTRIES and st["peak_accounted_cache_bytes"]<=CAP and st["cross_site_hits"]==sum(row[2] for row in st["overlap_pairs"]) and st["checked_overlap_pairs"]==[row[:2] for row in st["overlap_pairs"]],"shared_budget_and_overlap")
                z=dict(cpu_ns=elapsed,exact_serializations=len(xs),shared=st)
            need(z["cpu_ns"]>0 and z["exact_serializations"]==len(events),"measurement")
            res[p].append(z)
    return {p:dict(trials=rs,median_cpu_ns=int(statistics.median(x["cpu_ns"] for x in rs))) for p,rs in res.items()}

def overlap(events,values,minimum):
    seen={};site_seen=set();cross=0;local=0;eligible=0
    for site,key in events:
        if len(key)<minimum or len(key)>KEY_MAX:continue
        eligible+=1;k=(site,key)
        if key in seen:
            need(seen[key][1]==values[k][1],"incompatible_overlap")
            if k not in site_seen:cross+=1
        else:seen[key]=(site,values[k][1])
        if k in site_seen:local+=1
        site_seen.add(k)
    return dict(eligible_events=eligible,unique_exact_keys=len(seen),unique_site_keys=len(site_seen),cross_site_first_reuses=cross,local_reuses=local,exact_output_compatibility=True)

def shadow(repo,root,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"mode")
    r7,a,r5,r6,cycle,t=setup(repo,root,out);tests=selftest(r6)
    events,values,trace=a.capture(root,r5,r6)
    tr,ho,counts=r7.split(events);pin=r7.trace_pin(tr)
    plan=None
    if phase=="train":
        ev=tr;policies=BASELINES+CANDIDATES
    else:
        plan=read(out/"r66-r8-frozen-plan.json");trp=out/("r66-r8-train-"+mode+".json");prior=read(trp)
        need(plan["training_receipts"][mode]==h(trp.read_bytes()) and prior["training_pin"]==pin and prior["site_counts"]==dict(counts) and prior["heldout_event_count"]==len(ho) and plan["active_now"] is False,"heldout_frozen_binding")
        ev=ho;chosen=plan["provisional_candidate"]
        policies=BASELINES+((chosen,) if chosen is not None else ())
    obs={}
    for order in ORDERS:
        ordered=ev if order=="observed" else list(reversed(ev))
        obs[order]=dict(events=len(ordered),measurements=measure(r7,r5,r6,ordered,values,policies),overlap=overlap(ordered,values,256))
    res=dict(mode=mode,phase=phase,boot=boot(),runner=os.environ["RUNNER_NAME"],canonical_root=MAIN,canonical_tree=TREE,trace=trace,site_counts=dict(counts),training_pin=pin,heldout_event_count=len(ho),observations=obs,selftest=tests,frozen_plan_sha256=h((out/"r66-r8-frozen-plan.json").read_bytes()) if plan is not None else None,heldout_recaptured_same_fixture=phase=="heldout",**FLAGS)
    put(out/("r66-r8-"+phase+"-"+mode+".json"),res)

def verify(r,mode,phase,policies):
    need(r["mode"]==mode and r["phase"]==phase and r["boot"]==boot() and r["runner"]==os.environ["RUNNER_NAME"] and r["canonical_root"]==MAIN and r["canonical_tree"]==TREE and r["trace"]["actual_constructor_observation"] is True and r["trace"]["full_live_workload_observed"] is False and all(r[k]==v for k,v in FLAGS.items()),"report_binding")
    need(set(r["observations"])==set(ORDERS),"order_domain")
    for o in r["observations"].values():
        need(set(o["measurements"])==set(policies) and o["overlap"]["exact_output_compatibility"] is True and o["overlap"]["cross_site_first_reuses"]>0,"overlap_observation")
        for p,q in o["measurements"].items():
            need(len(q["trials"])==TRIALS and q["median_cpu_ns"]==int(statistics.median(z["cpu_ns"] for z in q["trials"])) and all(z["cpu_ns"]>0 and z["exact_serializations"]==o["events"] for z in q["trials"]),"report_median")
            if p in CANDIDATES:
                need(all(z["shared"]["cross_site_hits"]>0 and z["shared"]["peak_accounted_cache_bytes"]<=CAP and z["shared"]["entries"]<=ENTRIES for z in q["trials"]),"shared_observed")
def freeze(repo,root,out):
    r7,a,r5,r6,cycle,t=setup(repo,root,out)
    reports={m:read(out/("r66-r8-train-"+m+".json")) for m in MODES}
    for m,r in reports.items():verify(r,m,"train",BASELINES+CANDIDATES)
    need(reports["normal"]["training_pin"]==reports["optimized"]["training_pin"] and reports["normal"]["site_counts"]==reports["optimized"]["site_counts"],"two_mode_trace")
    coords=tuple(m+"-"+o for m in MODES for o in ORDERS)
    protected=("checks_preserved","cpu_limit","wall_limit","service_limit","supervisor_limit","shared_memory_cap")
    all_names=coords+protected
    state=t.StructureState(0,tuple(sorted((k,1.0) for k in all_names)),tuple(sorted(protected)))
    contexts=tuple(t.ObservationContext(k,tuple(sorted((n,0.0 if n in coords else 1.0) for n in all_names)),tuple(sorted((n,1.0 if n==k or n in protected else 0.0) for n in all_names))) for k in coords)
    policy=t.SelfOrganizationPolicy(max_candidates=len(CANDIDATES),max_changed_coordinates=len(coords),require_shadow_nonworsening=True,require_strict_shadow_improvement=True,require_reobservation_nonworsening=True)
    diag=cycle.diagnose_structure(state,cycle.observe_structure(state,contexts[0]),contexts[0]);cs=[];reasons={}
    for p in CANDIDATES:
        ratios={};ok=True
        for m,r in reports.items():
            for order,o in r["observations"].items():
                ms=o["measurements"];baseline=min(ms[q]["median_cpu_ns"] for q in BASELINES);new=ms[p]["median_cpu_ns"]
                ratios[m+"-"+order]=new/baseline
                if new*100>baseline*95:ok=False
        if not ok:reasons[p]="NO_COMMON_AGGREGATE_MARGIN";continue
        cs.append(t.FiniteStructureCandidate(p,state.digest,tuple(sorted((k,v-1.0) for k,v in ratios.items())),diag.digest))
    evaluated=cycle.evaluate_finite_candidates(state,tuple(cs),contexts,policy);c=cycle.select_internal_candidate(evaluated)
    chosen=c[1].candidate_id if c else None
    put(out/"r66-r8-frozen-plan.json",dict(training_receipts={m:h((out/("r66-r8-train-"+m+".json")).read_bytes()) for m in MODES},provisional_candidate=chosen,reasons=reasons,evaluated=[dict(candidate=x.to_dict(),assessment=y.to_dict(),state=z.to_dict()) for z,x,y in evaluated],policy=policy.to_dict(),state=state.to_dict(),active_now=False,future_only=True,**FLAGS))
def finish(repo,root,out):
    r7,a,r5,r6,cycle,t=setup(repo,root,out)
    p=out/"r66-r8-frozen-plan.json";plan=read(p);chosen=plan["provisional_candidate"]
    prior=read(out/"r66-r8-parent-audit.json");need(prior["rollback_rederived"] is prior["exact_git_bytes"] is True and plan["active_now"] is False and plan["future_only"] is True,"parent_plan")
    ok=chosen is not None;rows={}
    for m in MODES:
        f=out/("r66-r8-heldout-"+m+".json");r=read(f);verify(r,m,"heldout",BASELINES+((chosen,) if chosen else ()))
        need(r["frozen_plan_sha256"]==h(p.read_bytes()) and r["heldout_recaptured_same_fixture"] is True,"heldout_plan")
        rows[m]={}
        for order,o in r["observations"].items():
            ms=o["measurements"];times={k:z["median_cpu_ns"] for k,z in ms.items()}
            retain=chosen is not None and times[chosen]*100<=min(times[k] for k in BASELINES)*95
            ok=ok and retain
            rows[m][order]=dict(cpu_ns=times,retained_with_margin=retain,overlap=o["overlap"])
    result=dict(status="R66_R8_OVERLAP_AWARE_SELF_ORGANIZATION_SHADOW_OBSERVED",canonical_root=MAIN,canonical_tree=TREE,prior_R7_archive_members=35,prior_R7_rollback_revalidated=True,frozen_plan_sha256=h(p.read_bytes()),heldout_receipts={m:h((out/("r66-r8-heldout-"+m+".json")).read_bytes()) for m in MODES},provisional_candidate=chosen,reobservation=rows,rollback_performed=chosen is not None and not ok,next_cycle_candidate=chosen if ok else None,next_cycle_plan=dict(kind=chosen,minimum_key_bytes=int(chosen.split("_")[1])) if ok else None,active_now=False,future_only=True,all_observed_serializations_exact=True,full_live_workload_observed=False,canonical_scoped_live_reexecution_certified=False,optimization_speedup_certified=False,independent_runner_certified=False,resource_contract_changed=False,**FLAGS)
    put(out/"r66-result.json",result);print("R66 R8",result["next_cycle_candidate"],"(future shadow candidate only)",flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":audit_parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("train","heldout"):shadow(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],op)
    elif op=="freeze":freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
