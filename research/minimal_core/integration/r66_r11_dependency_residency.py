"""R66 R11: evidence-bound dependency residency reorganization.
R10 exact restoration and R9 exact typed serialization remain the oracles.
Separate recurring dependencies from one-use churn, with no cache expansion.
Observe original constructor inputs, admit only a future candidate selected by
the canonical self-organization evaluator, then reobserve and run the same
bounded real Native cycle. R10 independent failure is not superseded.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,statistics,sys,time
from collections import Counter,OrderedDict
from pathlib import Path

HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="f97462a796605d3750e6d038f4b2e679d93ecddb"
PARENT_TREE="563b3d9da19c1fe292fe7751a79e1c52e41daef3"
R10I="3a5f4bcaa62737ac9c9fe9f7c21b7c6bc9336b6f"
R10_SOURCE="r66_r10_exact_memory_restoration.py"
R10_BLOB="70f8937d069d157c716ca61b987e2ba46099f273"
I_SOURCE="r66_r10_exact_memory_restoration_independent.py"
I_BLOB="8817bcef0e29eaa54227319ee943b61d009f30d9"
FAIL_E=E+"central-core-native-r66-r10-exact-memory-restoration-independent-48962893394-1/"
FAIL_RECEIPT="bb96f72d81f7d2a0aca978793b2ef6dffc5b5d6b"
FAIL_ZIP="e234f915c817baf72f1e70a29328ef7cb79f7adedcd96bbe6cf9704768a33504"
FAIL_BOOT="242c59bd-43ed-4dab-b2c6-057dba0a0f1c"
FAIL_RUNNER="GitHub Actions 1000449175"
MODES=("normal","optimized")
ORDERS=("observed","reversed")
POLICIES=("lru","segment_50","segment_75")
TRIALS=5
META=4096
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)

def need(ok,why):
    if not ok:raise ValueError("r66r11:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def fixed(name,oid):
    p=HERE.parent/name;need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==oid,"source:"+name)
    spec=importlib.util.spec_from_file_location("r66r11_fixed_"+name[:-3],p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def r10_at():
    return fixed(R10_SOURCE,R10_BLOB)

def parent(repo,root,out,archive):
    m=r10_at();r=m.r9_at()
    need(r.rev(repo,"HEAD^")==PARENT and r.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r.rev(repo,PARENT+"^")==R10I,"lineage")
    need(r.rev(repo,"HEAD:"+D+R10_SOURCE)==R10_BLOB and r.rev(repo,"HEAD:"+D+I_SOURCE)==I_BLOB,"retained_sources")
    need(boot()!=FAIL_BOOT and os.environ["RUNNER_NAME"]!=FAIL_RUNNER,"distinct_failure_runner")
    r.candidate_check(root);r.fixture_check(root,out/"reexecution")
    arc=r.load(root/D/r.R62,r.R62_BLOB,"r66r11_R10_failure_archive")
    receipt=arc.archive(repo,archive,FAIL_E,PARENT,FAIL_RECEIPT,FAIL_ZIP,329)
    p=repo/FAIL_E
    need(receipt["status"]=="R66_R10_INDEPENDENT_HOLD" and receipt["tested_head"]==R10I and receipt["run_id"]=="48962893394" and receipt["runner"]==FAIL_RUNNER and receipt["current_base_matches"] is True and receipt["observed_main_at_publication"]==MAIN and receipt["independent_runner_certified"] is receipt["canonical_scoped_live_reexecution_certified"] is False,"prior_failure")
    c=read(p/"r65-cycle-normal.json");old=read(p/"reexecution/replay/crash/r62-normal.json")
    need(c["boot"]==old["boot"]==FAIL_BOOT and c["total_cpu_usec"]==180044471==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["refusal"]=="CPU_BUDGET" and c["kill_issued"] is c["drained"] is True and c["exit_code"]==-9 and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c["poll_interval_ms"]==20 and old["total_cpu_usec"]==122149176,"prior_budget")
    q=p/"reexecution/replay/crash/r66-r9-shared-normal.json";s=read(q);st=s["stats"]
    w=p/"reexecution/replay/crash/r66-r10-restore-normal.json";z=read(w);ms=z["stats"]
    need(s["boot"]==z["boot"]==FAIL_BOOT and s["pid"]==z["pid"] and s["audit_error"] is z["audit_error"] is None and z["worker_cpu_ns"]==71281145377 and (ms["calls"],ms["hits"],ms["misses"])==(660,654,6),"prior_restore")
    need((st["hits"],st["misses"],st["evictions"],st["bypasses"])==(598491,68327,67831,4808) and sum(s["calls"].values())==671626 and s["calls"]["research/minimal_core/r33_r3/bound_archive.py"]==566818,"prior_churn")
    fresh=p/"reexecution/replay/fresh/r53-normal"
    need((fresh/"r59-use-04.json").is_file() and not (fresh/"r59-use-05.json").exists() and not (p/"r65-cycle-optimized.json").exists() and not (p/"r66-r10-independent-result.json").exists(),"prior_incomplete")
    prior=read(out/"r66-r10-independent-prior-audit.json")
    need(prior["archive_members"]==733 and prior["exact_git_bytes"] is prior["independent_raw_reconstruction"] is True,"prior_sandbox_raw_audit")
    put(out/"r66-r11-parent-audit.json",dict(failure_members=329,failure_zip=FAIL_ZIP,failure_receipt=FAIL_RECEIPT,exact_git_bytes=True,prior_independent_failure_retained=True,prior_cpu_usec=c["total_cpu_usec"],prior_old_worker_cpu_ns=z["worker_cpu_ns"],prior_old_cycle_cpu_usec=old["total_cpu_usec"],prior_calls=s["calls"],prior_shared_stats=st,prior_restore_stats=ms,prior_sandbox_raw_audit_sha256=h((out/"r66-r10-independent-prior-audit.json").read_bytes()),**FLAGS))

class Segments:
    """Each complete typed key occupies exactly one resident slot.
    First observations are probationary; repeated observations become hot.
    The original serializer and every original recheck still run.
    No key digest substitutes for equality and no extra history of evicted
    keys is retained. Resident dependency status is process-local, non-authority.
    """
    def __init__(self,limit):
        self.limit=limit;self.hot=OrderedDict();self.cold=OrderedDict()
        self.promotions=0;self.demotions=0;self.cold_evictions=0;self.hot_evictions=0
    def __len__(self):return len(self.hot)+len(self.cold)
    def get(self,key,default=None):
        x=self.hot.get(key)
        return self.cold.get(key,default) if x is None else x
    def __setitem__(self,key,value):
        need(key not in self.hot and key not in self.cold,"duplicate_resident")
        self.cold[key]=value
    def move_to_end(self,key):
        if key in self.hot:self.hot.move_to_end(key);return
        self.hot[key]=self.cold.pop(key);self.promotions+=1
        if len(self.hot)>self.limit:
            k,v=self.hot.popitem(last=False);self.cold[k]=v;self.demotions+=1
    def popitem(self,last=False):
        need(last is False,"eviction_direction")
        if self.cold:self.cold_evictions+=1;return self.cold.popitem(last=False)
        self.hot_evictions+=1;return self.hot.popitem(last=False)
    def clear(self):self.hot.clear();self.cold.clear()
    def metrics(self):
        return dict(promotions=self.promotions,demotions=self.demotions,cold_evictions=self.cold_evictions,hot_evictions=self.hot_evictions,hot_entries=len(self.hot),cold_entries=len(self.cold),hot_limit=self.limit)

def configured(r8,policy):
    need(policy in POLICIES,"policy")
    if policy=="lru":return r8.Shared
    base=r8.Shared
    need(r8.CAP>META,"metadata_budget")
    r8.CAP-=META
    fraction=int(policy.split("_")[1])
    class DependencyShared(base):
        def __init__(self,r6,minimum):
            super().__init__(r6,minimum)
            self.cache=Segments(max(1,r8.ENTRIES*fraction//100))
        def report(self):
            d=super().report();s=self.cache.metrics()
            need(d["entries"]==s["hot_entries"]+s["cold_entries"] and d["evictions"]==s["hot_evictions"]+s["cold_evictions"] and s["hot_entries"]<=s["hot_limit"],"residency_partition")
            d["accounted_cache_bytes"]+=META;d["peak_accounted_cache_bytes"]+=META
            d["dependency_residency"]=dict(policy=policy,metadata_reserved_bytes=META,**s)
            return d
    return DependencyShared

def residency_selftest():
    c=Segments(2)
    for k in (b"a",b"b",b"c"):c[k]=k
    c.move_to_end(b"a");c.move_to_end(b"b")
    need(c.popitem()==(b"c",b"c") and c.get(b"a")==b"a","probation_first")
    c[b"d"]=b"d";c.move_to_end(b"d")
    need(c.popitem()==(b"a",b"a") and len(c)==2 and c.metrics()["promotions"]==3 and c.metrics()["demotions"]==1,"bounded_reorganization")
    c.clear();need(len(c)==0,"retire")
    return True

def trace_diagnosis(a,root,events,values,r5):
    dep,_,_=a.checked_modules(root)
    # Dependency identity is complete typed input, independent of source site.
    # Only the bounded finite training projection enters this diagnostic.
    counts=Counter(k for _,k in events if 128<=len(k)<=r5.KEY_MAX)
    last={};distance=Counter()
    for i,(_,k) in enumerate(events):
        if k in last:
            d=i-last[k];distance["1_128" if d<=128 else "129_496" if d<=496 else "over_496"]+=1
        last[k]=i
    unique={}
    for k in events:
        if k[1] in counts:unique[k[1]]=values[k][2]
    elig=sorted((k for k,n in counts.items() if n>1),key=lambda k:(-counts[k],unique[k],k))[:32]
    ids={k:("pure_dependency",i) for i,k in enumerate(elig)}
    seq=[ids[k] for _,k in events if k in ids]
    sizes={ids[k]:(unique[k]+4095)//4096 for k in elig}
    selected,used,benefit=dep.optimal(seq,sizes,1024)
    sim=dep.simulate(seq,sizes,"static",1024,selected)
    need(sim["template_hits"]==benefit and sim["peak_resident_bytes"]==used,"canonical_dependency_reconciliation")
    return dict(reuse_event_distance=dict(distance),eligible_unique=len(counts),diagnostic_items=len(ids),diagnostic_events=len(seq),canonical_dependency_saved_decodes=benefit,canonical_dependency_used_units=used,static_diagnostic_not_live_plan=True)

def measure(m,r8,r6,events,values,policies):
    rows={p:[] for p in policies}
    original=r8.Shared
    for trial in range(TRIALS):
        order=policies[trial%len(policies):]+policies[:trial%len(policies)]
        if trial%2:order=tuple(reversed(order))
        for p in order:
            r8.CAP=m.SHARED_CAP;r8.ENTRIES=m.SHARED_ENTRIES;r8.Shared=original
            cls=configured(r8,p);memo=cls(r6,128)
            t=time.process_time_ns();xs=[memo.encode(k[0],values[k][0]) for k in events];elapsed=time.process_time_ns()-t
            need(xs==[values[k][1] for k in events] and all(r6.fast_key(values[k][0])==k[1] for k in set(events)),"exact_trace")
            st=memo.report();need(st["entries"]<=m.SHARED_ENTRIES and st["peak_accounted_cache_bytes"]<=m.SHARED_CAP and st["hits"]+st["misses"]+st["bypasses"]==len(events),"bounded_trace")
            need(st["cross_site_hits"]==sum(x[2] for x in st["overlap_pairs"]) and st["checked_overlap_pairs"]==[x[:2] for x in st["overlap_pairs"]],"overlap_trace")
            rows[p].append(dict(cpu_ns=elapsed,exact_serializations=len(xs),stats=st))
            memo.cache.clear()
    r8.CAP=m.SHARED_CAP;r8.ENTRIES=m.SHARED_ENTRIES;r8.Shared=original
    return {p:dict(trials=x,median_cpu_ns=int(statistics.median(a["cpu_ns"] for a in x))) for p,x in rows.items()}

def observe(repo,root,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"mode")
    m=r10_at();r=m.r9_at();r8=r.r8_at();r7,a,r5,r6,cycle,t=r8.setup(repo,root,out)
    r.seal_sources(root);r8.selftest(r6);need(residency_selftest(),"segments")
    events,values,trace=a.capture(root,r5,r6)
    # The R7 split preserves source sites; no heldout event participates in selection.
    tr,ho,counts=r7.split(events);pin=r7.trace_pin(tr)
    need(len(tr)>0 and len(ho)>0,"trace_domain")
    plan=None
    if phase=="train":ev=tr;policies=POLICIES
    else:
        f=out/"r66-r11-frozen.json";plan=read(f);q=out/("r66-r11-train-"+mode+".json");prior=read(q)
        need(plan["training_receipts"][mode]==h(q.read_bytes()) and prior["training_pin"]==pin and prior["heldout_events"]==len(ho) and prior["site_counts"]==dict(counts),"heldout_binding")
        ev=ho;policies=("lru",plan["selected"]) if plan["selected"] else ("lru",)
    obs={}
    for order in ORDERS:
        seq=ev if order=="observed" else list(reversed(ev))
        obs[order]=measure(m,r8,r6,seq,values,policies)
    # Diagnostic on training only; do not learn from heldout.
    diagnosis=trace_diagnosis(a,root,tr,values,r5) if phase=="train" else None
    put(out/("r66-r11-"+phase+"-"+mode+".json"),dict(mode=mode,phase=phase,boot=boot(),runner=os.environ["RUNNER_NAME"],root=MAIN,tree=TREE,training_pin=pin,heldout_events=len(ho),site_counts=dict(counts),trace=trace,observed_events=len(ev),observations=obs,diagnosis=diagnosis,frozen_plan_sha256=h(f.read_bytes()) if plan is not None else None,**FLAGS))

def reports(out,phase,policies):
    result={}
    for mode in MODES:
        q=out/("r66-r11-"+phase+"-"+mode+".json");r=read(q)
        need(r["mode"]==mode and r["phase"]==phase and r["boot"]==boot() and r["runner"]==os.environ["RUNNER_NAME"] and r["root"]==MAIN and r["tree"]==TREE and set(r["observations"])==set(ORDERS) and r["trace"]["actual_constructor_observation"] is True and all(r[k]==v for k,v in FLAGS.items()),"report")
        for z in r["observations"].values():
            need(set(z)==set(policies),"candidate_domain")
            for x in z.values():
                need(len(x["trials"])==TRIALS and x["median_cpu_ns"]==int(statistics.median(a["cpu_ns"] for a in x["trials"])) and all(a["cpu_ns"]>0 and a["exact_serializations"]==r["observed_events"] for a in x["trials"]),"median")
        result[mode]=r
    return result

def freeze(repo,root,out):
    m=r10_at();r8=m.r9_at().r8_at();_,_,_,_,cycle,t=r8.setup(repo,root,out)
    rs=reports(out,"train",POLICIES)
    need(rs["normal"]["training_pin"]==rs["optimized"]["training_pin"],"two_mode_training")
    coords=tuple(mode+"-"+o for mode in MODES for o in ORDERS)
    protected=("cpu_limit","wall_limit","exact_checks","cache_bytes","cache_entries","current_observation")
    names=coords+protected
    state=t.StructureState(0,tuple(sorted((k,1.0) for k in names)),tuple(sorted(protected)))
    contexts=tuple(t.ObservationContext(k,tuple(sorted((n,0.0 if n in coords else 1.0) for n in names)),tuple(sorted((n,1.0 if n==k or n in protected else 0.0) for n in names))) for k in coords)
    pol=t.SelfOrganizationPolicy(max_candidates=2,max_changed_coordinates=len(coords),require_shadow_nonworsening=True,require_strict_shadow_improvement=True,require_reobservation_nonworsening=True)
    diag=cycle.diagnose_structure(state,cycle.observe_structure(state,contexts[0]),contexts[0])
    cs=[];ratios={}
    for p in POLICIES[1:]:
        v={mode+"-"+o:r["observations"][o][p]["median_cpu_ns"]/r["observations"][o]["lru"]["median_cpu_ns"] for mode,r in rs.items() for o in ORDERS}
        ratios[p]=v
        if all(x<=.95 for x in v.values()):
            cs.append(t.FiniteStructureCandidate(p,state.digest,tuple(sorted((k,x-1.0) for k,x in v.items())),diag.digest))
    es=cycle.evaluate_finite_candidates(state,tuple(cs),contexts,pol);chosen=cycle.select_internal_candidate(es)
    put(out/"r66-r11-frozen.json",dict(selected=chosen[1].candidate_id if chosen else None,training_receipts={mode:h((out/("r66-r11-train-"+mode+".json")).read_bytes()) for mode in MODES},ratios=ratios,evaluated=[dict(candidate=c.to_dict(),assessment=a.to_dict(),state=s.to_dict()) for s,c,a in es],active_now=False,future_only=True,**FLAGS))

def qualify(out):
    f=out/"r66-r11-frozen.json";p=read(f);chosen=p["selected"]
    need(chosen is None or chosen in POLICIES[1:],"selection")
    rs=reports(out,"heldout",("lru",chosen) if chosen else ("lru",))
    rows={};ok=chosen is not None
    for mode,r in rs.items():
        need(r["frozen_plan_sha256"]==h(f.read_bytes()),"heldout_plan")
        for o,z in r["observations"].items():
            old=z["lru"]["median_cpu_ns"];new=z[chosen]["median_cpu_ns"] if chosen else None
            good=new is not None and new*100<=old*95
            ok=ok and good
            rows[mode+"-"+o]=dict(baseline_cpu_ns=old,candidate_cpu_ns=new,retained=good)
    put(out/"r66-r11-live-plan.json",dict(selected=chosen if ok else None,provisional=chosen,rollback_performed=not ok,comparisons=rows,frozen_sha256=h(f.read_bytes()),heldout_receipts={mode:h((out/("r66-r11-heldout-"+mode+".json")).read_bytes()) for mode in MODES},active_now=False,future_only=True,**FLAGS))
    need(ok,"no_common_heldout_margin")

def live(out):
    f=out/"r66-r11-live-plan.json";p=read(f)
    need(p["selected"] in POLICIES[1:] and p["selected"]==p["provisional"] and p["future_only"] is True and p["active_now"] is p["rollback_performed"] is False and all(x["retained"] is True for x in p["comparisons"].values()) and p["frozen_sha256"]==h((out/"r66-r11-frozen.json").read_bytes()),"live_admission")
    return p["selected"],h(f.read_bytes())

def worker(kind,repo,root,out,mode,*args):
    plan,plan_sha=live(out.parents[2]);m=r10_at();m.HERE=HERE
    orig=m.r9_at
    def wrapped_r9():
        r=orig();old_worker=r.seal_worker
        def wrapped_worker(*args0):
            prior=r.r8_at
            def replacement():
                a=prior()
                need((a.CAP,a.ENTRIES)==(m.SHARED_CAP,m.SHARED_ENTRIES),"retained_R10_partition")
                a.Shared=configured(a,plan)
                return a
            r.r8_at=replacement
            try:return old_worker(*args0)
            finally:r.r8_at=prior
        r.seal_worker=wrapped_worker
        return r
    m.r9_at=wrapped_r9
    try:m.worker(kind,repo,root,out,mode,*args)
    finally:
        q=out/("r66-r9-shared-"+mode+".json")
        if q.is_file():
            x=read(q);st=x["stats"];v=st["dependency_residency"]
            need(v["policy"]==plan and v["metadata_reserved_bytes"]==META and st["peak_accounted_cache_bytes"]<=m.SHARED_CAP and st["entries"]<=m.SHARED_ENTRIES and x["audit_error"] is None,"actual_residency")
            put(out/("r66-r11-residency-"+mode+".json"),dict(kind=kind,mode=mode,boot=boot(),pid=x["pid"],plan_sha256=plan_sha,shared_report_sha256=h(q.read_bytes()),stats=st,**FLAGS))

def finish(repo,ref,hist,root,out):
    plan,plan_sha=live(out)
    m=r10_at();m.finish(repo,ref,hist,root,out)
    i=fixed(I_SOURCE,I_BLOB);r=m.r9_at()
    new=i.audit(m,r,root,out,boot(),os.environ["RUNNER_NAME"])
    old=read(out/"r66-r10-independent-prior-audit.json")["prior"]
    need(new["oracle"]["raw"]["projection"]==old["oracle"]["raw"]["projection"] and new["oracle"]["history"]==old["oracle"]["history"],"R10_semantic_projection")
    need(new["restored"]==old["restored"],"R10_restore_counts")
    fields=("old_request_sha256","fresh_request_sha256","old_intent_sha256","new_intent_sha256","new_completion_sha256","old_read_sha256","new_read_sha256","raw_wire_sha256")
    for mode in MODES:need(all(new["fresh_raw"][mode][k]!=old["fresh_raw"][mode][k] for k in fields),"fresh_wire:"+mode)
    rows={};cpus={}
    for mode in MODES:
        c=read(out/("r65-cycle-"+mode+".json"));cpus[mode]=c["total_cpu_usec"]
        need(c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c["poll_interval_ms"]==20 and 0<cpus[mode]<=180000000,"whole_cycle_contract")
        for kind,sub in (("old","crash"),("fresh","fresh")):
            d=out/"reexecution/replay"/sub
            q=d/("r66-r11-residency-"+mode+".json");x=read(q)
            sh=d/("r66-r9-shared-"+mode+".json");s=read(sh)
            z=read(d/("r66-r10-restore-"+mode+".json"))
            st=x["stats"];v=st["dependency_residency"];ms=z["stats"]
            need(x["kind"]==kind and x["mode"]==mode and x["boot"]==s["boot"]==z["boot"]==boot() and x["pid"]==s["pid"]==z["pid"] and x["plan_sha256"]==plan_sha and x["shared_report_sha256"]==h(sh.read_bytes()) and st==s["stats"] and v["policy"]==plan and v["promotions"]>0,"live_dependency_evidence")
            need(st["peak_accounted_cache_bytes"]+ms["peak_accounted_cache_bytes"]<=m.TOTAL and st["entries"]+ms["entries"]<=512,"combined_budget")
            rows[kind+"-"+mode]=dict(report_sha256=h(q.read_bytes()),residency=v,misses=st["misses"],evictions=st["evictions"],hits=st["hits"])
    # Additional research target, not a replacement or relaxation of R65.
    # A completed cycle without this margin is preserved as an obstruction.
    margin=all(x<=135000000 for x in cpus.values())
    prior=read(out/"r66-r11-parent-audit.json");need(prior["prior_independent_failure_retained"] is prior["exact_git_bytes"] is True,"prior_obstruction")
    put(out/"r66-r11-cycle-audit.json",dict(cpus_usec=cpus,headroom_target_usec=135000000,headroom_observed=margin,dependency_reports=rows,exact_R10_semantic_projection=True,exact_R10_restore_counts=True,raw_oracle=new,**FLAGS))
    need(margin,"insufficient_cycle_headroom")
    res=read(out/"r66-r10-result.json")
    res.update(status="R66_R11_DEPENDENCY_RESIDENCY_CANONICAL_SCOPED_LIVE_PASS",selected_dependency_residency=plan,dependency_plan_sha256=plan_sha,prior_R10_independent_failure_retained=True,prior_failure_members=329,cycle_headroom_target_usec=135000000,cycle_headroom_observed=True,cycle_audit_sha256=h((out/"r66-r11-cycle-audit.json").read_bytes()),independent_runner_certified=False,universal_speedup_certified=False,**FLAGS)
    put(out/"r66-r11-result.json",res)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("train","heldout"):observe(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],op)
    elif op=="freeze":freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="qualify":qualify(Path(sys.argv[2]).resolve())
    elif op in ("outer","inner"):
        out=Path(sys.argv[4]).resolve();live(out);m=r10_at();m.live_plan(out);m.HERE=HERE
        m.r9_at().cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="seal-worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
