"""R66 R10: exact pure historical memory restoration, evidence-selected.
Retain R9 shared serializer, IPC, current checks, resource monitor and full
semantic oracle. Reuse only fixed distill_history.restore results for
identical immutable capsule bytes and both pins. Fresh private copies;
both hashes checked on each hit; internal pickle only. Split the existing
cache cap, no authority or production activation. Copyright Hidetoshi
Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib,importlib.util,json,os,pickle,statistics,sys,threading,time
from collections import OrderedDict
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="1f32bb212956fa2b794e9f7138ba3a690d960e59"
PARENT_TREE="02047248cbd55f678517c5cea0332e328d68ffb2"
R9_TESTED="34f32b1f1e52aa69d4074e0538e9c7732be0a277"
R9="r66_r9_selected_overlap_native.py"
R9_BLOB="4fdd3f143792d888e8890eb8bfdddd77e3a97079"
R9_E=E+"central-core-native-r66-r9-selected-overlap-native-48959579882-1/"
R9_RECEIPT="e809a0ecc6c831936f87bdb4a345032725e7f58a"
R9_ZIP="ac3d888885b5b8d9972b0f38371b26a1175e1c579302dcf4deedd27e0786436c"
R9_BOOT="4617199f-3c58-49a1-b337-4e64671514a8"
R9_RUNNER="GitHub Actions 1000449172"
DISTILL="research/minimal_core/memoryos/distill_history.py"
CODEC="research/minimal_core/r23/memory_image.py"
PINS={DISTILL:"92e5a0c41d56f3ebe910813ec6c2b3575ba1cb17",CODEC:"558ea0c5707d87ec90b36b8e6944f6f909f1cfce","research/minimal_core/memoryos/inputs.py":"aca97f457aeccb2146d19eecbfed83e73f67b1d2"}
TOTAL=64*1024*1024
RESTORE_CAP=8*1024*1024
RESTORE_ENTRIES=16
SHARED_CAP=TOTAL-RESTORE_CAP
SHARED_ENTRIES=512-RESTORE_ENTRIES
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FIX=E+"reassembly-v9-r21-historical-learning-r11-independent/r21-r11-independent-normal/"
FIXTURES={"batch":"2f94926978db98f92adf464aba502c8269282289c0c52156ea0e929994b06398","direct":"bebb6be7a98d01dde31863c9af53575e772868800321ff5635774a5e059b4657","seed":"eec0a8126b764af525515f05e4c6ca9e44fe46e795acfbf33030129ed03b3512","sequential":"12e161f80ed9c103ccdd7a6295d88da13e9e637a730a8a30b21cfa9add361d56"}
TRAIN=("batch","direct")
HELD=("seed","sequential")
REPEAT=8
TRIALS=3
def need(ok,why):
    if not ok:raise ValueError("r66r10:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def r9_at():
    p=HERE.parent/R9;need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==R9_BLOB,"R9_source")
    spec=importlib.util.spec_from_file_location("r66r10_fixed_R9",p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);m.HERE=HERE
    return m
def memory_at(root):
    for n,oid in PINS.items():
        p=root/n;need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==oid,"memory_source:"+n)
    sys.path.insert(0,str(root));m=importlib.import_module("research.minimal_core.memoryos.distill_history")
    need(Path(m.__file__).resolve()==root/DISTILL and Path(m.mi.__file__).resolve()==root/CODEC and m.restore.__code__.co_filename==str(root/DISTILL),"memory_import_identity")
    return m

def parent(repo,root,out,archive):
    r9=r9_at();need(r9.rev(repo,"HEAD^")==PARENT and r9.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r9.rev(repo,PARENT+"^")==R9_TESTED and r9.rev(repo,R9_TESTED+":"+D+R9)==R9_BLOB,"parent")
    r9.candidate_check(root);r9.fixture_check(root,out/"reexecution")
    ad,ad_sha=r9.admission(out);need(ad["verification_head"]==os.environ["GITHUB_SHA"],"R8_admission")
    need(boot()!=R9_BOOT and os.environ["RUNNER_NAME"]!=R9_RUNNER,"distinct_R9")
    arc=r9.load(root/D/r9.R62,r9.R62_BLOB,"r66r10_archive");r=arc.archive(repo,archive,R9_E,PARENT,R9_RECEIPT,R9_ZIP,319)
    p=repo/R9_E
    need(r["status"]=="R66_R9_HOLD" and r["tested_head"]==R9_TESTED and r["run_id"]=="48959579882" and r["runner"]==R9_RUNNER and r["current_base_matches"] is True and r["observed_main_at_publication"]==MAIN and r["canonical_scoped_live_reexecution_certified"] is r["independent_runner_certified"] is False and all(r[k]==v for k,v in FLAGS.items()),"R9_receipt")
    c=read(p/"r65-cycle-normal.json");old=read(p/"reexecution/replay/crash/r62-normal.json")
    need(c["boot"]==old["boot"]==R9_BOOT and c["total_cpu_usec"]==180028117==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["refusal"]=="CPU_BUDGET" and c["exit_code"]==-9 and c["kill_issued"] is c["drained"] is True and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and c["poll_interval_ms"]==20 and old["total_cpu_usec"]==113765359 and old["completion_unconfirmed"] is old["old_requests_refused"] is old["actual_service_sigkill"] is True,"R9_cycle")
    sp=p/"reexecution/replay/crash/r66-r9-shared-normal.json";s=read(sp);st=s["stats"]
    summary=read(p/"r66-r9-shared-summary.json")["reports"]
    need(summary["old-normal"]==dict(report=s,sha256=h(sp.read_bytes())) and all(summary[k] is None for k in ("fresh-normal","old-optimized","fresh-optimized")) and s["boot"]==R9_BOOT and s["audit_error"] is None and s["current_read_checks_skipped"] is s["qualification_results_cached"] is False and sum(s["calls"].values())==671626,"R9_shared")
    need((st["hits"],st["misses"],st["evictions"],st["cross_site_hits"],st["bypasses"])==(598641,68177,67665,7239,4808),"R9_cost")
    fresh=p/"reexecution/replay/fresh/r53-normal"
    need((fresh/"r59-use-04.json").is_file() and not (fresh/"r59-use-05.json").exists() and not (fresh/"r60-execution-use.json").exists() and not (p/"r65-cycle-optimized.json").exists() and not (p/"r66-result.json").exists(),"R9_incomplete")
    prior_ad=p/"r66-r9-admission.json";need(s["admission_sha256"]==h(prior_ad.read_bytes()) and read(prior_ad)["selection_rederived"] is True,"R9_plan")
    put(out/"r66-r10-parent-audit.json",dict(archive_members=319,exact_git_bytes=True,archive_sha256=R9_ZIP,receipt_blob=R9_RECEIPT,prior_boot=R9_BOOT,prior_runner=R9_RUNNER,prior_R9_remains_failed=True,prior_cpu_usec=c["total_cpu_usec"],prior_old_cpu_usec=old["total_cpu_usec"],prior_shared_stats=st,current_R8_admission_sha256=ad_sha,**FLAGS))

class RestoreMemo:
    def __init__(self,m):
        self.m=m;self.original=m.restore;self.owner=(os.getpid(),threading.get_ident())
        self.cache=OrderedDict();self.bytes=0;self.peak=0;self.calls=0;self.hits=0;self.misses=0;self.bypasses=0;self.evictions=0;self.rechecks=0
        self.guards=tuple((k,getattr(m,k)) for k in ("raw","walk","at","h","need","mi"))
        self.loads=json.loads;self.dumps=json.dumps;self.encoder=json.JSONEncoder;self.marker=m.mi.MARK
    def active(self):
        return (os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1 and json.loads is self.loads and json.dumps is self.dumps and json.JSONEncoder is self.encoder and self.m.mi.MARK==self.marker and all(getattr(self.m,k) is v for k,v in self.guards)
    def __call__(self,b,pin,original_pin):
        self.calls+=1
        if not self.active() or type(b) is not bytes or type(pin) is not str or type(original_pin) is not str or len(b)>RESTORE_CAP:
            self.bypasses+=1;return self.original(b,pin,original_pin)
        key=(b,pin,original_pin);entry=self.cache.get(key)
        if entry is not None:
            self.hits+=1;self.cache.move_to_end(key);payload,image,cost=entry
            self.m.need(self.m.h(b)==pin,"capsule_hash")
            self.m.need(self.m.h(image)==original_pin,"original_image_pin")
            result=pickle.loads(payload)
            need(type(result) is dict,"fresh_image")
            if self.hits==1 or self.hits%128==0:
                need(pickle.dumps(self.original(b,pin,original_pin),protocol=5)==payload,"original_restore_equivalence");self.rechecks+=1
            return result
        self.misses+=1;result=self.original(b,pin,original_pin)
        need(type(result) is dict,"restore_result")
        image=self.m.raw(result);need(self.m.h(image)==original_pin,"restore_image_pin")
        payload=pickle.dumps(result,protocol=5);cost=len(b)+len(payload)+len(image)+512
        if cost<=RESTORE_CAP:
            while self.cache and (len(self.cache)>=RESTORE_ENTRIES or self.bytes+cost>RESTORE_CAP):
                _,(_,_,n)=self.cache.popitem(last=False);self.bytes-=n;self.evictions+=1
            self.cache[key]=(payload,image,cost);self.bytes+=cost;self.peak=max(self.peak,self.bytes)
        return result
    def report(self):
        return dict(calls=self.calls,hits=self.hits,misses=self.misses,bypasses=self.bypasses,evictions=self.evictions,periodic_original_rechecks=self.rechecks,entries=len(self.cache),accounted_cache_bytes=self.bytes,peak_accounted_cache_bytes=self.peak,full_immutable_input=True,fresh_result_copy=True,pins_checked_on_every_hit=True,external_pickle_loaded=False,failed_results_cached=False)

def fixture(root,m,name):
    pin=FIXTURES[name];p=root/FIX/name/(pin+".json");b=p.read_bytes();need(h(b)==pin,"fixture_pin:"+name);r=json.loads(b)
    need(r["authority"] is r["execution_permission"] is False and r["archive"]["schema"] in ("r23_original_v1","r23_ref_index_v1","r23_ref_string_v1"),"fixture_scope")
    return m.raw(r["archive"]),r["archive_sha256"],r["original_image_sha256"]
def refusal_tests(m,args):
    memo=RestoreMemo(m);a=memo(*args);b=memo(*args)
    need(a is not b and pickle.dumps(a,protocol=5)==pickle.dumps(b,protocol=5),"fresh_copy")
    a["roots"].clear();need(pickle.dumps(b,protocol=5)==pickle.dumps(memo(*args),protocol=5),"mutation_isolation")
    count=len(memo.cache)
    for x in ((args[0]+b" ",args[1],args[2]),(args[0],"0"*64,args[2]),(args[0],args[1],"0"*64)):
        errors=[]
        for f in (m.restore,memo):
            try:f(*x)
            except (ValueError,KeyError,TypeError,IndexError) as exc:errors.append((type(exc).__name__,str(exc)))
            else:raise ValueError("restore_fault_accepted")
        need(len(errors)==2 and errors[0]==errors[1] and len(memo.cache)==count,"restore_fault_equivalence")
    return dict(fresh_copy=True,mutation_isolated=True,exact_refusals=3)
def bench(m,args):
    expected=pickle.dumps(m.restore(*args),protocol=5);rows={"original":[],"exact_restore":[]}
    for trial in range(TRIALS):
        for name in (("original","exact_restore") if trial%2==0 else ("exact_restore","original")):
            memo=RestoreMemo(m);f=m.restore if name=="original" else memo;t=time.process_time_ns();xs=[f(*args) for _ in range(REPEAT)];ns=time.process_time_ns()-t
            need(all(pickle.dumps(x,protocol=5)==expected for x in xs) and len({id(x) for x in xs})==REPEAT,"benchmark_exact")
            if name=="exact_restore":need(memo.hits==REPEAT-1 and memo.misses==1,"benchmark_real_reuse")
            rows[name].append(dict(cpu_ns=ns,exact_results=REPEAT,stats=memo.report() if name=="exact_restore" else None))
    return {k:dict(trials=rs,median_cpu_ns=int(statistics.median(z["cpu_ns"] for z in rs))) for k,rs in rows.items()}
def observe(repo,root,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"observe_mode")
    r9=r9_at();r9.candidate_check(root);r9.fixture_check(root,out/"reexecution")
    m=memory_at(root);names=TRAIN if phase=="train" else HELD;binding=None
    if phase=="heldout":
        p=out/"r66-r10-frozen-plan.json";plan=read(p);need(plan["active_now"] is False and plan["future_only"] is True and plan["provisional_candidate"]=="exact_restore","frozen");binding=h(p.read_bytes())
    tests=refusal_tests(m,fixture(root,m,names[0]));measurements={n:bench(m,fixture(root,m,n)) for n in names}
    put(out/("r66-r10-"+phase+"-"+mode+".json"),dict(mode=mode,phase=phase,boot=boot(),runner=os.environ["RUNNER_NAME"],root=MAIN,tree=TREE,source_pins=PINS,fixture_pins={n:FIXTURES[n] for n in names},measurements=measurements,tests=tests,frozen_plan_sha256=binding,**FLAGS))
def reports(out,phase):
    names=TRAIN if phase=="train" else HELD;rs={m:read(out/("r66-r10-"+phase+"-"+m+".json")) for m in MODES}
    for mode,r in rs.items():
        need(r["mode"]==mode and r["phase"]==phase and r["boot"]==boot() and r["runner"]==os.environ["RUNNER_NAME"] and r["root"]==MAIN and r["tree"]==TREE and r["source_pins"]==PINS and r["fixture_pins"]=={n:FIXTURES[n] for n in names} and set(r["measurements"])==set(names) and r["tests"]==dict(fresh_copy=True,mutation_isolated=True,exact_refusals=3) and all(r[k]==v for k,v in FLAGS.items()),"report_scope")
        for row in r["measurements"].values():
            need(set(row)=={"original","exact_restore"},"report_domain")
            for method,v in row.items():
                need(len(v["trials"])==TRIALS and v["median_cpu_ns"]==int(statistics.median(x["cpu_ns"] for x in v["trials"])) and all(x["cpu_ns"]>0 and x["exact_results"]==REPEAT for x in v["trials"]),"report_median")
                if method=="exact_restore":need(all(x["stats"]["hits"]==REPEAT-1 and x["stats"]["misses"]==1 and x["stats"]["peak_accounted_cache_bytes"]<=RESTORE_CAP for x in v["trials"]),"report_hits")
    return rs
def freeze(repo,root,out):
    r9=r9_at();r8=r9.r8_at();r7,a,r5,r6,cycle,t=r8.setup(repo,root,out)
    rs=reports(out,"train");coords=tuple(sorted(m+"-"+n for m in MODES for n in TRAIN));protected=("cpu_limit","wall_limit","checks_preserved","shared_cache_total");names=coords+protected
    state=t.StructureState(0,tuple(sorted((k,1.0) for k in names)),tuple(sorted(protected)))
    contexts=tuple(t.ObservationContext(k,tuple(sorted((n,0.0 if n in coords else 1.0) for n in names)),tuple(sorted((n,1.0 if n==k or n in protected else 0.0) for n in names))) for k in coords)
    policy=t.SelfOrganizationPolicy(max_candidates=1,max_changed_coordinates=len(coords),require_shadow_nonworsening=True,require_strict_shadow_improvement=True,require_reobservation_nonworsening=True)
    diag=cycle.diagnose_structure(state,cycle.observe_structure(state,contexts[0]),contexts[0]);ratios={};ok=True
    for mode,r in rs.items():
        for name,row in r["measurements"].items():
            base=row["original"]["median_cpu_ns"];new=row["exact_restore"]["median_cpu_ns"];ratios[mode+"-"+name]=new/base;ok=ok and new*100<=base*95
    cs=(t.FiniteStructureCandidate("exact_restore",state.digest,tuple(sorted((k,v-1.0) for k,v in ratios.items())),diag.digest),) if ok else ()
    ev=cycle.evaluate_finite_candidates(state,cs,contexts,policy);chosen=cycle.select_internal_candidate(ev)
    p=dict(provisional_candidate=chosen[1].candidate_id if chosen else None,training_receipts={m:h((out/("r66-r10-train-"+m+".json")).read_bytes()) for m in MODES},ratios=ratios,evaluated=[dict(candidate=c.to_dict(),assessment=a.to_dict(),state=s.to_dict()) for s,c,a in ev],active_now=False,future_only=True,**FLAGS)
    put(out/"r66-r10-frozen-plan.json",p);need(p["provisional_candidate"]=="exact_restore","no_training_margin")
def qualify(out):
    p=out/"r66-r10-frozen-plan.json";plan=read(p);rs=reports(out,"heldout");need(plan["provisional_candidate"]=="exact_restore" and plan["active_now"] is False and plan["future_only"] is True,"frozen")
    comparisons={};ok=True
    for mode,r in rs.items():
        need(r["frozen_plan_sha256"]==h(p.read_bytes()),"heldout_plan")
        for name,row in r["measurements"].items():
            base=row["original"]["median_cpu_ns"];new=row["exact_restore"]["median_cpu_ns"];good=new*100<=base*95;ok=ok and good;comparisons[mode+"-"+name]=dict(original_cpu_ns=base,candidate_cpu_ns=new,retained=good)
    q=dict(frozen_plan_sha256=h(p.read_bytes()),heldout_receipts={m:h((out/("r66-r10-heldout-"+m+".json")).read_bytes()) for m in MODES},comparisons=comparisons,selected="exact_restore" if ok else None,rollback_performed=not ok,active_now=False,future_only=True,source_pins=PINS,restore_bytes=RESTORE_CAP,restore_entries=RESTORE_ENTRIES,shared_bytes=SHARED_CAP,shared_entries=SHARED_ENTRIES,**FLAGS)
    put(out/"r66-r10-live-plan.json",q);need(ok,"heldout_no_margin")
def live_plan(out):
    p=out/"r66-r10-live-plan.json";v=read(p)
    need(v["selected"]=="exact_restore" and v["active_now"] is False and v["future_only"] is True and v["rollback_performed"] is False and v["source_pins"]==PINS and all(x["retained"] is True for x in v["comparisons"].values()) and (v["restore_bytes"],v["restore_entries"],v["shared_bytes"],v["shared_entries"])==(RESTORE_CAP,RESTORE_ENTRIES,SHARED_CAP,SHARED_ENTRIES),"live_plan")
    return h(p.read_bytes())
def worker(kind,repo,root,out,mode,*args):
    r9=r9_at();plan_sha=live_plan(out.parents[2]);old_r8_at=r9.r8_at;old_load=r9.load
    def limited_r8():
        r8=old_r8_at();need((r8.CAP,r8.ENTRIES)==(TOTAL,512),"original_shared_cap");r8.CAP=SHARED_CAP;r8.ENTRIES=SHARED_ENTRIES;return r8
    r9.r8_at=limited_r8
    def loader(p,sha,name):
        mod=old_load(p,sha,name)
        if name=="r66r9_live_canonical_R6":
            original=mod.worker
            def run(k,repo0,root0,out0,mode0,*a):
                need((k,repo0,root0,out0,mode0)==(kind,repo,root,out,mode),"worker_binding")
                m=memory_at(root);memo=RestoreMemo(m);m.restore=memo;failed=False;start=time.process_time_ns()
                try:original(k,repo0,root0,out0,mode0,*a)
                except BaseException:
                    failed=True;raise
                finally:
                    need(m.restore is memo,"restore_dispatch_identity");m.restore=memo.original;st=memo.report();error=None
                    try:
                        need(memo.active() and st["calls"]==st["hits"]+st["misses"]+st["bypasses"] and st["hits"]>0 and st["periodic_original_rechecks"]>0 and st["peak_accounted_cache_bytes"]<=RESTORE_CAP and st["entries"]<=RESTORE_ENTRIES,"live_restore_reuse")
                    except BaseException as exc:
                        error=repr(exc)
                        if not failed:raise
                    finally:
                        put(out/("r66-r10-restore-"+mode+".json"),dict(kind=kind,mode=mode,boot=boot(),pid=os.getpid(),root_head=MAIN,root_tree=TREE,plan_sha256=plan_sha,source_pins=PINS,worker_exception=failed,worker_cpu_ns=time.process_time_ns()-start,stats=st,audit_error=error,cache_process_local=True,current_read_checks_skipped=False,qualification_results_cached=False,**FLAGS));memo.cache.clear()
            mod.worker=run
        return mod
    r9.load=loader;r9.seal_worker(kind,repo,root,out,mode,*args)
def finish(repo,ref,hist,root,out):
    r9=r9_at();plan_sha=live_plan(out);prior=read(out/"r66-r10-parent-audit.json")
    need(prior["exact_git_bytes"] is prior["prior_R9_remains_failed"] is True and prior["prior_boot"]!=boot() and prior["prior_runner"]!=os.environ["RUNNER_NAME"],"R9_failure_preserved")
    r9.finish(repo,ref,hist,root,out)
    oracle=out/"r66-result.json";res=read(oracle);rows={}
    need(res["canonical_scoped_live_reexecution_certified"] is True and res["scoped_qualified_operations_completed"]==2,"retained_oracle")
    for mode in MODES:
        for kind,sub in (("old","crash"),("fresh","fresh")):
            path=out/"reexecution/replay"/sub/("r66-r10-restore-"+mode+".json");r=read(path);s=read(path.parent/("r66-r9-shared-"+mode+".json"))
            need(r["kind"]==kind and r["mode"]==mode and r["boot"]==s["boot"]==boot() and r["pid"]==s["pid"] and r["root_head"]==MAIN and r["root_tree"]==TREE and r["plan_sha256"]==plan_sha and r["source_pins"]==PINS and r["worker_exception"]==s["worker_exception"] and r["audit_error"] is None and r["current_read_checks_skipped"] is r["qualification_results_cached"] is False and all(r[k]==v for k,v in FLAGS.items()),"restore_binding")
            st=r["stats"];sh=s["stats"]
            need(st["hits"]>0 and st["periodic_original_rechecks"]>0 and st["full_immutable_input"] is st["fresh_result_copy"] is st["pins_checked_on_every_hit"] is True and st["external_pickle_loaded"] is st["failed_results_cached"] is False and st["peak_accounted_cache_bytes"]<=RESTORE_CAP and sh["peak_accounted_cache_bytes"]<=SHARED_CAP and st["peak_accounted_cache_bytes"]+sh["peak_accounted_cache_bytes"]<=TOTAL and st["entries"]<=RESTORE_ENTRIES and sh["entries"]<=SHARED_ENTRIES,"combined_budget")
            rows[kind+"-"+mode]=dict(sha256=h(path.read_bytes()),stats=st,shared_peak=sh["peak_accounted_cache_bytes"])
    res.update(status="R66_R10_EXACT_MEMORY_RESTORATION_CANONICAL_SCOPED_LIVE_PASS",R9_full_oracle_sha256=h(oracle.read_bytes()),prior_R9_failure_members=319,prior_R9_failure_revalidated=True,prior_R9_remains_failed=True,restoration_plan_sha256=plan_sha,actual_memory_restoration_reports=rows,combined_cache_bytes=TOTAL,combined_cache_entries=512,live_optimization_changed_from_R9=True,universal_speedup_certified=False,independent_runner_certified=False,**FLAGS)
    put(out/"r66-r10-result.json",res)
def summary(out):
    r9=r9_at();r9.seal_summary(out);rows={}
    for mode in MODES:
        for kind,sub in (("old","crash"),("fresh","fresh")):
            p=out/"reexecution/replay"/sub/("r66-r10-restore-"+mode+".json");rows[kind+"-"+mode]=dict(sha256=h(p.read_bytes()),report=read(p)) if p.is_file() else None
    put(out/"r66-r10-summary.json",dict(reports=rows,missing_reports_retained=True,**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("train","heldout"):observe(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],op)
    elif op=="freeze":freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="qualify":qualify(Path(sys.argv[2]).resolve())
    elif op=="boundary":r9_at().boundary(*(Path(x).resolve() for x in sys.argv[2:4]),sys.argv[4])
    elif op in ("outer","inner"):
        live_plan(Path(sys.argv[4]).resolve());r9_at().cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="seal-worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="seal-summary":summary(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
