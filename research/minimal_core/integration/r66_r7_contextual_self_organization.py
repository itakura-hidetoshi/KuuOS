"""R66 R7: contextual self-organization after the R6 rollback.
Retain exact R1-R6 historical bytes and rederive the failed R6 heldout
comparison. Train finite local serializer policies on first segments of each
actually observed call site in two modes. Freeze the common policy before
a separate capture/reobservation on unused suffixes. Reuse the existing
v0.78 shadow comparison and selection; preserve no-change and rollback.
No Native operation, authority, resource-contract change, or active learning.
The capture is a historical constructor, not the entire live workload.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,pickle,statistics,sys,threading,time
from collections import Counter,OrderedDict
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="cd402969b82bfc1e3c7cfbeacbba61729e54373d"
PARENT_TREE="e18867b9302d8626069a7cda085fe7e3959d7bf5"
R6_TESTED="8041b0d1eac14ac2d06c60504e8fbda39caf7734"
R6="r66_canonical_root_bound_native_qualification_r6_self_organization.py"
R6_BLOB="ad0fc9d32d2d33d36cc8cffec482e832e78e70a0"
R6_E=E+"central-core-native-r66-r6-self-organizing-serialization-shadow-48953930217-1/"
R6_RECEIPT="82cdd1111adbffb36567f8fb51492c4856de6e74"
R6_RESULT_BLOB="7567b83b128cb498eed66136f6a58efc9c3cc614"
R6_ZIP="ce3f0520ecaec55cc93a5000bfe4a7634689f53d9f7123e791683cff5dcb6648"
R6_RUNNER="GitHub Actions 1000449167"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
POLICIES=("original","r5_lru","encoder","compact")
MUTABLE_POLICIES=("original","encoder","compact")
TRIALS=5
MAX_CACHE_BYTES=64*1024*1024
MAX_CACHE_ENTRIES=512
KEY_MAX=1024*1024
RECHECK=256
def need(ok,why):
    if not ok:raise ValueError("r66r7:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def prior_at(repo):
    path=repo/D/R6;need(blob(path.read_bytes())==R6_BLOB and not path.is_symlink(),"R6_source")
    spec=importlib.util.spec_from_file_location("r66r7_fixed_R6",path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def setup(repo,root,out):
    a=prior_at(repo);r5=a.r5_at(repo);r5.candidate_check(root);r5.fixture_check(root,out/"reexecution")
    r6=r5.load(root/D/r5.R6,r5.R6_BLOB,"r66r7_canonical_R65_R6")
    dep,cycle,t=a.checked_modules(root)
    return a,r5,r6,cycle,t

def parent(repo,fixed,root,out,a5,a6):
    a,r5,r6,cycle,t=setup(repo,root,out)
    need(r5.rev(repo,"HEAD^")==PARENT and r5.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r5.rev(repo,PARENT+"^")==R6_TESTED and r5.rev(fixed,"HEAD")==R6_TESTED and r5.rev(repo,R6_TESTED+":"+D+R6)==R6_BLOB,"parent")
    a.parent_audit(fixed,root,out,a5)
    arc=r5.load(root/D/r5.R62,r5.R62_BLOB,"r66r7_archive")
    r=arc.archive(repo,a6,R6_E,PARENT,R6_RECEIPT,R6_ZIP,31)
    p=repo/R6_E;result=read(p/"r66-result.json")
    need(blob((p/"r66-result.json").read_bytes())==R6_RESULT_BLOB and all(r[k]==v for k,v in result.items()),"R6_receipt_result")
    need(r["status"]=="R66_R6_SELF_ORGANIZATION_SHADOW_OBSERVED" and r["tested_head"]==R6_TESTED and r["run_id"]=="48953930217" and r["runner"]==R6_RUNNER and r["current_base_matches"] is True and r["observed_main_at_publication"]==MAIN and r["provisional_candidate"]=="dependency_static" and r["rollback_performed"] is True and r["next_cycle_candidate"] is r["next_cycle_plan"] is None and r["active_now"] is False and r["future_only"] is True and r["full_live_workload_observed"] is r["canonical_scoped_live_reexecution_certified"] is r["independent_runner_certified"] is False and all(r[k]==v for k,v in FLAGS.items()),"R6_rollback_scope")
    derived={}
    for m in MODES:
        f=p/("r66-r6-shadow-"+m+".json");x=read(f)
        need(h(f.read_bytes())==r["shadow_receipts"][m] and x["mode"]==m and x["runner"]==R6_RUNNER and x["boot"]!=boot() and os.environ["RUNNER_NAME"]!=R6_RUNNER and x["all_observed_serializations_exact"] is True and x["trace"]["captured_events"]==2411 and x["trace"]["unique_inputs"]==609,"R6_shadow")
        for i,o in x["observations"].items():
            for q in o["measurements"].values():
                need(len(q["trials"])==3 and q["median_cpu_ns"]==int(statistics.median(t["cpu_ns"] for t in q["trials"])) and all(t["exact_serializations"]==o["events"] for t in q["trials"]),"R6_median")
        z=x["observations"]["2"]["measurements"];base=z["original"]["median_cpu_ns"];old=z["r5_lru"]["median_cpu_ns"];new=z["dependency_static"]["median_cpu_ns"]
        ok=new*100<=base*95 and new<=old
        derived[m]=dict(original_cpu_ns=base,R5_cpu_ns=old,candidate_cpu_ns=new,nonworsening_with_margin=ok)
        need(not ok and new>old,"R6_actual_rollback")
    need(derived==r["reobservation"],"R6_rederived")
    put(out/"r66-r7-parent-audit.json",dict(archive_members=31,exact_git_bytes=True,receipt_blob=R6_RECEIPT,archive_sha256=R6_ZIP,prior_runner=R6_RUNNER,rollback_rederived=True,prior_candidate_not_activated=True,reobservation=derived,prior_R5_remains_failed=True,**FLAGS))

class Compact:
    """Exact typed key + immutable result, fewer bookkeeping operations.
    No cached current observations, parsed values, digest comparisons, or
    validation decisions. Full input identity checked on every reuse.
    """
    def __init__(self,r6,encoder):
        self.r6=r6;self.encoder=encoder;self.owner=(os.getpid(),threading.get_ident())
        self.cache=OrderedDict();self.bytes=0;self.hits=0;self.misses=0;self.bypasses=0;self.evictions=0;self.rechecks=0
    def encode(self,site,v):
        if (os.getpid(),threading.get_ident())!=self.owner:
            return json.dumps(v,**KW)
        # Small atoms do not benefit from structural key generation.
        if type(v) in (str,int,float,bool,type(None)) and (type(v) is not str or len(v)<256):
            self.bypasses+=1;return self.encoder.encode(v)
        try:key=self.r6.fast_key(v)
        except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
            self.bypasses+=1;return json.dumps(v,**KW)
        if len(key)<256 or len(key)>KEY_MAX:
            self.bypasses+=1;return self.encoder.encode(v)
        k=(site,key);entry=self.cache.get(k)
        if entry is not None:
            self.hits+=1;self.cache.move_to_end(k);s=entry[0]
            if self.hits==1 or self.hits%RECHECK==0:
                need(json.dumps(v,**KW)==s,"compact_original_recheck");self.rechecks+=1
            return s
        self.misses+=1;s=self.encoder.encode(v)
        need(self.r6.fast_key(v)==key,"compact_input_changed")
        cost=len(key)+sys.getsizeof(s)+sys.getsizeof(site)+192
        if cost<=MAX_CACHE_BYTES:
            while self.cache and (len(self.cache)>=MAX_CACHE_ENTRIES or self.bytes+cost>MAX_CACHE_BYTES):
                _,(_,n)=self.cache.popitem(last=False);self.bytes-=n;self.evictions+=1
            self.cache[k]=(s,cost);self.bytes+=cost
        return s
    def report(self):
        return dict(hits=self.hits,misses=self.misses,bypasses=self.bypasses,evictions=self.evictions,periodic_rechecks=self.rechecks,entries=len(self.cache),accounted_cache_bytes=self.bytes)

def encoder_selftest(r6):
    enc=json.JSONEncoder(**KW);memo=Compact(r6,enc)
    vals=[None,False,0,0.0,-0.0,"日本語",{"z":"é"*300,"a":[True,1,1.0,-0.0]},[{"x":"a"*512},{"x":"b"*512}]]
    for v in vals:
        need(enc.encode(v)==json.dumps(v,**KW)==memo.encode("test",v)==memo.encode("test",v),"encoder_exact")
    bad=[float("nan"),{"x":float("inf")},{"x":object()}]
    for v in bad:
        for f in (enc.encode,lambda x:memo.encode("test",x)):
            before=len(memo.cache)
            try:json.dumps(v,**KW)
            except (ValueError,TypeError) as e:expected=(type(e),str(e))
            else:raise ValueError("bad_fixture")
            try:f(v)
            except (ValueError,TypeError) as e:need((type(e),str(e))==expected and len(memo.cache)==before,"encoder_refusal")
            else:raise ValueError("encoder_bad_accepted")
    need(enc.encode(vals[-1])==json.dumps(vals[-1],**KW),"encoder_after_refusal")
    return dict(exact_valid_cases=len(vals),exact_refusal_comparisons=2*len(bad),post_refusal_exact=True,typed_key_selftest=r6.key_selftest())

def run_policy(events,values,mapping,r5,r6):
    # Both implementations use cold, invocation-local caches, no persisted results.
    enc=json.JSONEncoder(**KW);compact=Compact(r6,enc);legacy=r5.SealMemo(r6,json.dumps)
    def encode(site,v):
        p=mapping.get(site,"r5_lru")
        if p=="original":return json.dumps(v,**KW)
        if p=="encoder":return enc.encode(v)
        if p=="compact":return compact.encode(site,v)
        need(p=="r5_lru","policy_domain")
        return legacy.encode(site,v)
    start=time.process_time_ns()
    actual=[encode(k[0],values[k][0]) for k in events]
    ns=time.process_time_ns()-start
    need(ns>0 and actual==[values[k][1] for k in events] and all(r6.fast_key(values[k][0])==k[1] for k in set(events)),"exact_shadow_output")
    cr=compact.report();lr=legacy.report()
    need(cr["entries"]<=MAX_CACHE_ENTRIES and lr["entries"]<=MAX_CACHE_ENTRIES and cr["accounted_cache_bytes"]<=MAX_CACHE_BYTES and lr["accounted_cache_bytes"]<=MAX_CACHE_BYTES,"shadow_cache_bounds")
    return dict(cpu_ns=ns,exact_serializations=len(events),compact=cr,legacy=lr)

def measure(events,values,maps,r5,r6):
    need(bool(events),"nonempty_context")
    names=tuple(maps);res={p:[] for p in names}
    for j in range(TRIALS):
        order=names[j%len(names):]+names[:j%len(names)]
        if j%2:order=tuple(reversed(order))
        for p in order:res[p].append(run_policy(events,values,maps[p],r5,r6))
    return {p:dict(trials=rs,median_cpu_ns=int(statistics.median(r["cpu_ns"] for r in rs))) for p,rs in res.items()}

def split(events):
    counts=Counter(k[0] for k in events);seen=Counter();training=[];heldout=[]
    for k in events:
        site=k[0];seen[site]+=1
        (training if seen[site]<=counts[site]//2 else heldout).append(k)
    return training,heldout,counts

def trace_pin(events):
    x=hashlib.sha256()
    for s,k in events:
        b=s.encode();x.update(len(b).to_bytes(4,"big")+b+len(k).to_bytes(8,"big")+k)
    return x.hexdigest()

def shadow(repo,root,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"mode")
    a,r5,r6,cycle,t=setup(repo,root,out)
    tests=encoder_selftest(r6)
    events,values,trace=a.capture(root,r5,r6)
    training,heldout,counts=split(events)
    sites=tuple(sorted(counts))
    if phase=="train":
        maps={p:{s:p for s in sites} for p in POLICIES}
        obs={}
        for s in sites:
            ev=[k for k in training if k[0]==s]
            obs[s]=dict(events=len(ev),measurements=measure(ev,values,maps,r5,r6))
        result=dict(phase=phase,mode=mode,boot=boot(),runner=os.environ["RUNNER_NAME"],canonical_root=MAIN,canonical_tree=TREE,trace=trace,training_pin=trace_pin(training),heldout_event_count=len(heldout),site_counts=dict(counts),observations=obs,encoder_selftest=tests,**FLAGS)
    else:
        plan=read(out/"r66-r7-frozen-plan.json")
        train=read(out/("r66-r7-train-"+mode+".json"))
        need(plan["training_receipts"][mode]==h((out/("r66-r7-train-"+mode+".json")).read_bytes()) and trace_pin(training)==train["training_pin"] and dict(counts)==train["site_counts"] and len(heldout)==train["heldout_event_count"] and plan["active_now"] is False and plan["future_only"] is True,"heldout_context_binding")
        need(set(plan["site_policy"])==set(sites),"plan_site_domain")
        # Never use the heldout suffix to fit the policy; recapture in a
        # different process. The fixture itself is intentionally the same.
        maps=dict(original={s:"original" for s in sites},r5_lru={s:"r5_lru" for s in sites},contextual=plan["site_policy"])
        obs={"aggregate":dict(events=len(heldout),measurements=measure(heldout,values,maps,r5,r6))}
        for s in sites:
            ev=[k for k in heldout if k[0]==s]
            obs[s]=dict(events=len(ev),measurements=measure(ev,values,maps,r5,r6))
        result=dict(phase=phase,mode=mode,boot=boot(),runner=os.environ["RUNNER_NAME"],canonical_root=MAIN,canonical_tree=TREE,trace=trace,heldout_pin=trace_pin(heldout),frozen_plan_sha256=h((out/"r66-r7-frozen-plan.json").read_bytes()),observations=obs,encoder_selftest=tests,independently_recaptured_same_fixture=True,**FLAGS)
    put(out/("r66-r7-"+phase+"-"+mode+".json"),result)

def verify_report(r,mode,phase,policies):
    need(r["mode"]==mode and r["phase"]==phase and r["boot"]==boot() and r["runner"]==os.environ["RUNNER_NAME"] and r["canonical_root"]==MAIN and r["canonical_tree"]==TREE and r["trace"]["actual_constructor_observation"] is True and r["trace"]["full_live_workload_observed"] is False and all(r[k]==v for k,v in FLAGS.items()),"report_binding")
    for o in r["observations"].values():
        need(set(o["measurements"])==set(policies) and o["events"]>0,"report_context")
        for q in o["measurements"].values():
            need(len(q["trials"])==TRIALS and q["median_cpu_ns"]==int(statistics.median(x["cpu_ns"] for x in q["trials"])) and all(x["exact_serializations"]==o["events"] and x["cpu_ns"]>0 for x in q["trials"]),"report_median")

def freeze(repo,root,out):
    a,r5,r6,cycle,t=setup(repo,root,out)
    reports={m:read(out/("r66-r7-train-"+m+".json")) for m in MODES}
    for m,r in reports.items():verify_report(r,m,"train",POLICIES)
    n=reports["normal"];o=reports["optimized"]
    need(n["training_pin"]==o["training_pin"] and n["site_counts"]==o["site_counts"] and set(n["observations"])==set(o["observations"])==set(n["site_counts"]),"two_mode_domain")
    sites=tuple(sorted(n["site_counts"]))
    protected=("checks_preserved","cpu_limit","wall_limit","service_limit","supervisor_limit")
    coords=MODES+protected
    state=t.StructureState(0,tuple(sorted((k,1.0) for k in coords)),tuple(sorted(protected)))
    contexts=tuple(t.ObservationContext(m,tuple(sorted((k,0.0 if k in MODES else 1.0) for k in coords)),tuple(sorted((k,1.0 if k==m or k in protected else 0.0) for k in coords))) for m in MODES)
    policy=t.SelfOrganizationPolicy(max_candidates=len(MUTABLE_POLICIES),max_changed_coordinates=2,tolerance=1e-9,require_shadow_nonworsening=True,require_strict_shadow_improvement=True,require_reobservation_nonworsening=True)
    diagnosis=cycle.diagnose_structure(state,cycle.observe_structure(state,contexts[0]),contexts[0])
    local={};mapping={}
    for site in sites:
        cs=[];refused={}
        for name in MUTABLE_POLICIES:
            ratios={};ok=True
            for m,r in reports.items():
                ms=r["observations"][site]["measurements"];base=ms["original"]["median_cpu_ns"];old=ms["r5_lru"]["median_cpu_ns"];new=ms[name]["median_cpu_ns"]
                ratios[m]=new/old
                if new*100>old*95 or new>base:ok=False
            if not ok:refused[name]="NO_COMMON_TRAINING_MARGIN";continue
            cs.append(t.FiniteStructureCandidate(name,state.digest,tuple(sorted((k,v-1.0) for k,v in ratios.items())),diagnosis.digest))
        ev=cycle.evaluate_finite_candidates(state,tuple(cs),contexts,policy);chosen=cycle.select_internal_candidate(ev)
        mapping[site]=chosen[1].candidate_id if chosen else "r5_lru"
        local[site]=dict(selected=mapping[site],refused=refused,assessments=[dict(candidate=c.to_dict(),assessment=q.to_dict(),state=s.to_dict()) for s,c,q in ev])
    # Mixed old/new cache families must not silently double the old cap.
    # Only one cache family can be provisionally selected across sites.
    if "compact" in mapping.values() and "r5_lru" in mapping.values():
        # Preserve the local alternatives, but use the old plan as a
        # non-adopted candidate instead of increasing the resource budget.
        obstruction="MIXED_CACHE_FAMILIES_REQUIRE_SHARED_BUDGET"
        mapping={s:"r5_lru" for s in sites}
    else:obstruction=None
    put(out/"r66-r7-frozen-plan.json",dict(training_receipts={m:h((out/("r66-r7-train-"+m+".json")).read_bytes()) for m in MODES},local_candidates=local,site_policy=mapping,obstruction=obstruction,structure_state=state.to_dict(),policy=policy.to_dict(),diagnosis=diagnosis.to_dict(),active_now=False,future_only=True,**FLAGS))

def finish(repo,root,out):
    a,r5,r6,cycle,t=setup(repo,root,out)
    p=read(out/"r66-r7-frozen-plan.json");audit=read(out/"r66-r7-parent-audit.json")
    need(audit["rollback_rederived"] is audit["exact_git_bytes"] is True and p["active_now"] is False and p["future_only"] is True,"parent_and_plan")
    rows={};ok=True;strict=True
    for m in MODES:
        r=read(out/("r66-r7-heldout-"+m+".json"));verify_report(r,m,"heldout",("original","r5_lru","contextual"))
        need(r["frozen_plan_sha256"]==h((out/"r66-r7-frozen-plan.json").read_bytes()) and r["independently_recaptured_same_fixture"] is True,"frozen_plan")
        need(set(r["observations"])==set(p["site_policy"])|{"aggregate"},"heldout_domain")
        rows[m]={}
        for site,o in r["observations"].items():
            ms=o["measurements"];base=ms["original"]["median_cpu_ns"];old=ms["r5_lru"]["median_cpu_ns"];new=ms["contextual"]["median_cpu_ns"]
            local_ok=new<=old and new<=base
            if site=="aggregate" and new*100>old*95:strict=False
            ok=ok and local_ok
            rows[m][site]=dict(original_cpu_ns=base,R5_cpu_ns=old,candidate_cpu_ns=new,nonworsening=local_ok)
    changed=any(v!="r5_lru" for v in p["site_policy"].values())
    retain=bool(changed and ok and strict and p["obstruction"] is None)
    result=dict(status="R66_R7_CONTEXTUAL_SELF_ORGANIZATION_SHADOW_OBSERVED",canonical_root=MAIN,canonical_tree=TREE,prior_R6_archive_members=31,prior_R6_rollback_revalidated=True,frozen_plan_sha256=h((out/"r66-r7-frozen-plan.json").read_bytes()),heldout_receipts={m:h((out/("r66-r7-heldout-"+m+".json")).read_bytes()) for m in MODES},reobservation=rows,provisional_site_policy=p["site_policy"],obstruction=p["obstruction"],rollback_performed=bool(changed and not retain),next_cycle_candidate="contextual" if retain else None,next_cycle_plan=p["site_policy"] if retain else None,active_now=False,future_only=True,all_observed_serializations_exact=True,full_live_workload_observed=False,canonical_scoped_live_reexecution_certified=False,optimization_speedup_certified=False,independent_runner_certified=False,resource_contract_changed=False,**FLAGS)
    put(out/"r66-result.json",result);print("R66 R7",result["next_cycle_candidate"],"(future candidate only)",flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("train","heldout"):shadow(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],op)
    elif op=="freeze":freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
