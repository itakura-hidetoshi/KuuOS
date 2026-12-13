"""R26: scoped exact-byte JSON parse demand partition in the historical parent input path.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Disposable fixtures only. No live Native cycle, no new authority.
"""
import collections, contextlib, copy, gc, hashlib, importlib, json, os, pickle, statistics, subprocess, sys, tempfile, threading, time, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
PARENT="8c4edb36585246f6a0eae14bc7a8ff1e79dd5457"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
R2_PARENT="0c738c5d9e7c8a66dca353b17a81efd16c53c515"
R1_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r25-warm-parent-demand-49081079376-1"
R1_ZIP="6ccec0c87a8b4ff931dfd307514c79810317bce24259c796d7cff43f8b20bb08"
R25_HEAD="0532ff71884ecf46df420a0bdb242355b7e86c1f"
R25_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r25-warm-parent-demand-r2-49081275252-1"
R25_ZIP="77bcc0c76817099b6b37d55db863e9241a6e4be7c7c8e9255826e89302d4c42e"
R22_SITE="research/minimal_core/r22/run_common.py"
EXTRA_BYTES=8*1024*1024
EXTRA_ENTRIES=16
RETAINED={
 "research/minimal_core/evidence/r21/independent-ci-47577910529-job-145855411775.json":"c2e9f1509c81f4b830ce0b8492982c3d5aff268c",
 "research/minimal_core/evidence/r23/independent-ci-47580801634-job-145864556067.json":"603453a8fd2e7c673a9815a95665d4c85b7499a9",
 "research/minimal_core/r18_r2/lifecycle_r2.py":"831493cdcf1340bbadab4d596f66437d70a848d7",
 "research/minimal_core/r18/recovery.py":"4cce98401537c66d48d67e5cdcb2bd527a9f1dc3"}
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r24-parent-demand-dag-49080077190-1"
R24="r66_r17_r24_parent_demand_dag.py"
R24_BLOB="6eb5dbc8198cb91e0b440e686835a4384c65bef0"
Z24="17f0098d47e8b52ddcc6474b021abe0812cfd8b4249040d13368cc7c8ff7f36a"
Z21="e1a17623850df153e4bbbb8a4a1c0eb722fa5fd784149e7b4420a679baf20a37"
Z20="2190186054baf5c40285e700fb2d8bf87994b1e685ca5b536f2837c4899e29e4"
R40="research/minimal_core/integration/r40_exact_historical_decode_reuse.py"
R40_BLOB="465786849f520def39f9f8054ac9c9ef6428f13b"
R15="r66_r15_parse_slot_rebalance.py"
R15_BLOB="5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
TR="research/minimal_core/r34/terminal_read.py"
TR_BLOB="a98d3a45974c503e73422b000c701b77ae1f207c"
MODES=("normal","optimized")
ORDERS=("observed","reversed")
ROUNDS=3
CONSTRUCTORS=80
SHARED_BYTES=44*1024*1024
SHARED_ENTRIES=448
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False,full_original_native_oracle_completed=False,native_cycle_executed=False,
    performance_certified=False,active_now=False,future_only=True,current_reads_skipped=False,qualification_results_cached=False)
def need(ok,msg):
    if not ok:raise ValueError("R26:"+msg)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def read(p):return json.loads(p.read_bytes())
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def load(p,pin,name):
    import importlib.util
    b=p.read_bytes();need(blob(b)==pin,"source:"+str(p))
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s)
    sys.modules[name]=m;exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
def zipcheck(p,pin):
    need(sha(p.read_bytes())==pin,"zip_pin:"+p.name)
    z=zipfile.ZipFile(p);ns=z.namelist()
    need(len(ns)==len(set(ns)) and z.testzip() is None,"zip_crc:"+p.name)
    return z
def audit(repo,z24,z20,out):
    with zipcheck(out.parent/"r25-r2-completed.zip",R25_ZIP) as z:
        receipt=json.loads(z.read("receipt.json"));r=json.loads(z.read("result.json"))
        need(len(z.namelist())==7 and set(z.namelist())==set(receipt["files"])|{"receipt.json"}
          and blob(z.read("receipt.json"))=="2e726490b22a289f937af5c2b9cd5f0a25d7b597"
          and receipt["status"]=="R25_DIAGNOSTIC_COMPLETE"
          and receipt["tested_head"]=="fc7a0a00d2bd2f0160b1e2423bdc8d0a2cfd86ec"
          and r==receipt["result"] and r["next_trial_candidate"]=="NO_CHANGE","R25_receipt")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==git(repo,"show",R25_HEAD+":"+R25_E+"/"+n)
                and (n=="receipt.json" or sha(b)==receipt["files"][n]),"R25_bytes:"+n)
        for mode in MODES:
            v=json.loads(z.read("measure-"+mode+".json"))
            for order in ORDERS:
                rows=[x["reports"] for x in v["rows"] if x["order"]==order];q=r["stats"][mode+"-"+order]
                need(len(rows)==3,"R25_pairs")
                for k in ("total_cpu_ns","cold_cpu_ns","warm_cpu_ns","read_cpu_ns"):
                    c=statistics.median(x["control"][k] for x in rows);d=statistics.median(x["candidate"][k] for x in rows)
                    need(q[k]==dict(control=c,candidate=d,gain=1-d/c),"R25_ratio")
                need(q["pass_margin"] is False and (q["total_cpu_ns"]["gain"]<.05 or q["warm_cpu_ns"]["gain"]<0),"R25_no_change")
            need(v["profile"]["restore"]["calls"]==2340 and v["profile"]["restore"]["hits"]==2315,"R25_warm")
    with zipcheck(out.parent/"r25-r1-failure.zip",R1_ZIP) as f:
        fr=json.loads(f.read("receipt.json"))
        need(len(f.namelist())==4 and set(f.namelist())==set(fr["files"])|{"receipt.json"}
             and blob(f.read("receipt.json"))=="a4d41a1847ff6a2b6ecb7395a50c8db6aea5f774"
             and fr["status"]=="R25_DIAGNOSTIC_FAILURE" and fr["result"] is None
             and fr["steps"]==dict(BINDING="success",AUDIT="success",MEASURE="failure",FINISH="skipped")
             and fr["tested_head"]=="f834f2c221a4baf0d26c6013086093b8c9dcc97f","R1_failure_receipt")
        for n in f.namelist():
            b=f.read(n);need(Path(n).name==n and b==git(repo,"show",R2_PARENT+":"+R1_E+"/"+n)
                and (n=="receipt.json" or sha(b)==fr["files"][n]),"R1_failure_bytes:"+n)
    p=repo/E
    with zipcheck(z24,Z24) as z:
        receipt=json.loads(z.read("receipt.json"));files=receipt["files"]
        need(len(z.namelist())==10 and set(z.namelist())==set(files)|{"receipt.json"},"R24_domain")
        need(blob(z.read("receipt.json"))=="0144f39660d05d469351e322c2990385085b6aa0"
             and receipt["status"]=="R24_DIAGNOSTIC_COMPLETE" and all(v=="success" for v in receipt["steps"].values())
             and receipt["tested_head"]=="6bb26ae7e4837ca6d6f5e9a60660707e44a93b94","R24_receipt")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==(p/n).read_bytes() and b==git(repo,"show",PARENT+":"+E+"/"+n)
              and (n=="receipt.json" or sha(b)==files[n]),"R24_exact:"+n)
        r=json.loads(z.read("result.json"));need(r==receipt["result"] and r["next_trial_candidate"]=="REVIEW_COLD_ARCHIVE_DEMAND_DAG_ONLY"
             and r["native_cycle_executed"] is False and r["R21_R22_R23_NO_CHANGE_preserved"] is True,"R24_scope")
        for phase in ("train","heldout"):
            stats=r["training"]["stats"] if phase=="train" else r["heldout"]
            for mode in MODES:
                a=json.loads(z.read(phase+"-"+mode+".json"))
                for order in ORDERS:
                    q=[v["reports"] for v in a["rows"] if v["order"]==order]
                    c=statistics.median(v["control"]["cpu_ns"] for v in q)
                    d=statistics.median(v["candidate"]["cpu_ns"] for v in q)
                    s=stats[mode+"-"+order]
                    need(len(q)==6 and c==s["control_cpu_ns"] and d==s["candidate_cpu_ns"] and 1-d/c==s["gain"] and d*100<=95*c,"R24_rederive")
    with zipcheck(z20,Z20) as z:
        plan=z.read("r66-r15-live-plan.json");cp=json.loads(z.read("r66-r17-child-live-plan.json"))
        need(sha(plan)=="253286ad77e7b9f26e407c613fdf54e33a260306e8f4bf7bfc0ddd8cd3f85795","parse_plan")
        pp=json.loads(plan)
        need(pp["selected"]=="capacity16_min4096" and pp["selected_config"]=={"max_entries":16,"min_input_bytes":4096},"parse_config")
        need(cp["budget"]["shared_bytes"]==SHARED_BYTES and cp["budget"]["shared_entries"]==SHARED_ENTRIES and cp["budget"]["child_entries"]==32,"shared_config")
        selected=pp["accepted_sites"];need(len(selected)==3,"parse_sites")
    put(out/"prior-audit.json",dict(status="R25_NO_CHANGE_AND_R24_EXACT_REAUDITED",members=10,comparisons=8,R25_members=7,R25_ZIP=R25_ZIP,R25_NO_CHANGE_rederived=True,
      R24_receipt_blob="0144f39660d05d469351e322c2990385085b6aa0",R24_ZIP=Z24,R20_ZIP=Z20,
      parse_plan_sha256=sha(plan),parse_sites=selected,shared_bytes=SHARED_BYTES,shared_entries=SHARED_ENTRIES,
      R1_failure_reaudited=True,R1_failure_members=4,R1_failure_reason="missing fixed-root R21 historical receipt before measurement",
      R21_R22_R23_NO_CHANGE_preserved=True,**FLAGS))
def extract(z,pin,expected,d):
    d.mkdir()
    with zipcheck(z,pin) as a:
        need(set(a.namelist())==set(expected),"artifact_domain")
        for n in a.namelist():
            b=a.read(n);need(Path(n).name==n and sha(b)==expected[n],"artifact_member:"+n);(d/n).write_bytes(b)
class JsonView:
    def __init__(self,m,dumps):self.m=m;self.dumps=dumps
    def __getattr__(self,n):return getattr(self.m,n)
def setup(root,out,z21,z23,work):
    r24=load(HERE.with_name(R24),R24_BLOB,"r25_r24");r23=r24.old()
    r6=r23.load(root/r23.R6_PATH,r23.R6_BLOB,"r25_r6")
    p=load(HERE.with_name(R15),R15_BLOB,"r25_parse")
    need(git(root,"rev-parse","HEAD").decode().strip()==ROOT and git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"execution_root")
    need(blob((root/TR).read_bytes())==TR_BLOB,"terminal_read")
    sys.path.insert(0,str((root/TR).parent))
    tr=importlib.import_module("terminal_read")
    ba=importlib.import_module("bound_archive");co=tr.codec
    need(Path(tr.__file__).resolve()==root/TR and blob(Path(ba.__file__).read_bytes())==r24.BP
      and blob(Path(co.__file__).read_bytes())==r24.CP,"actual_modules")
    evidence_repo=work/"retained-evidence-repository"
    for name,oid in RETAINED.items():
        data=git(root,"show",R2_PARENT+":"+name)
        need(blob(data)==oid,"retained_dependency:"+name)
        target=evidence_repo/name
        target.parent.mkdir(parents=True,exist_ok=True)
        with target.open("xb") as f:f.write(data)
    need(not git(root,"status","--porcelain","--untracked-files=all"),"fixed_worktree_unchanged")
    old21=(evidence_repo/tr.r22.OLD).read_bytes()
    need(blob(old21)==tr.r22.OLD_BLOB,"r21_evidence")
    a21=work/"r21";a23=work/"r23"
    extract(z21,Z21,json.loads(old21)["artifact"]["member_sha256"],a21)
    extract(z23,r24.ORIG,ba.MEMBERS,a23)
    a=tr.AuthenticatedArchive(evidence_repo,a21,a23)
    paths={}
    for label in tr.NEW_LABELS:
        path=work/(label+".sqlite");tr.provision_research_copy(path,a.records[label]);paths[label]=path
    keys=sorted(a.archive.inventory())
    expected={k:a.archive.restore(k) for k in keys}
    need(len(keys)==25 and sum(r["rows"] for r in a.records.values())==92,"historical_domain")
    return r24,r23,r6,p,tr,ba,co,a21,a23,paths,keys,expected,a,evidence_repo
def project(r6,a):
    return r6.fast_key((a.records,a.states,tuple(getattr(a.archive,k) for k in
        ("_image_bytes","_graph_bytes","_inventory_bytes","_bindings","_tips","_successors","_memorials"))))
def read_boundary(tr,a,paths,keys,expected):
    points={}
    for label,r in a.records.items():
        tip,s,m=a.archive.terminal(label)
        points[label]=tr.Point(label,tip,"GRAVE",s,m,r["basis"].get("generation",0),"all",())
    reads=collections.Counter()
    def provider(label):reads[label]+=1;return points[label]
    b=tr.TerminalReadBoundary(a,paths,provider)
    results={}
    for key in keys:
        label=key.split("/")[0];pt=points[label];ev=b.revalidate(pt,key)
        need(ev.authority is False,"read_authority")
        actual=b.read(pt,key,ev);need(actual==expected[key],"read_bytes:"+key);results[key]=sha(actual)
    # Required provider observations are still made. A stale point must fail.
    k=keys[0];label=k.split("/")[0];pt=points[label]
    stale=copy.copy(pt)
    from dataclasses import replace
    stale=replace(stale,generation=pt.generation+1)
    try:b.revalidate(stale,k)
    except ValueError as e:need("external_checkpoint_mismatch" in str(e),"stale_reason")
    else:raise ValueError("R25:stale_accepted")
    return dict(roots=results,provider_calls=dict(reads),stale_refused=True,sqlite_read_boundary_used=True)
def trial(root,ctx,arm,order,profile=False):
    r24,r23,r6,p,tr,ba,co,a21,a23,paths,keys,expected,baseline,evidence_repo,parse_sites=ctx
    seq=keys if order=="observed" else keys[::-1]
    expected_projection=project(r6,baseline)
    r40=load(root/R40,R40_BLOB,"r25_r40")
    r8=r23.helper(r23.R8_FILE,r23.R8_BLOB)
    r8.CAP=SHARED_BYTES-(EXTRA_BYTES if arm=="candidate" else 0)
    r8.ENTRIES=SHARED_ENTRIES-(EXTRA_ENTRIES if arm=="candidate" else 0)
    need(r8.CAP+8*1024*1024+8*1024*1024+4*1024*1024+(EXTRA_BYTES if arm=="candidate" else 0)==64*1024*1024 and r8.ENTRIES+16+16+32+(EXTRA_ENTRIES if arm=="candidate" else 0)==512,"partition_reservation")
    original_load,original_dump=json.loads,json.dumps
    r8.json=JsonView(json,original_dump)
    sites={str(root/s):s for s in r23.SITES}
    selected={f:s for f,s in p.parse_sites(root).items() if s in parse_sites}
    need(set(selected.values())==set(parse_sites),"selected_parse_sites")
    counters=collections.Counter();records=[];fault_results={};r22_demands=0
    owner=(os.getpid(),threading.get_ident())
    def observe(f,event,arg):
        if event=="call" and f.f_code.co_name=="seal" and f.f_code.co_filename in sites:
            c=f.f_back;counters[(sites[f.f_code.co_filename],Path(c.f_code.co_filename).name,c.f_code.co_name)]+=1
    gc.collect();t=time.process_time_ns()
    shared=r8.Shared(r6,128)
    parser=p.PureJsonParseMemo(original_load,sites=parse_sites,cap_bytes=8*1024*1024,max_entries=16,min_input_bytes=4096)
    dedicated=(p.PureJsonParseMemo(original_load,sites=[R22_SITE],cap_bytes=EXTRA_BYTES,max_entries=EXTRA_ENTRIES,min_input_bytes=0)
        if arm=="candidate" else None)
    def loads(v,*a,**kw):
        nonlocal r22_demands
        if not a and not kw:
            f=sys._getframe(1);code=f.f_code;site=selected.get(code.co_filename)
            if site==R22_SITE and (code.co_qualname=="inputs" or code.co_qualname.startswith("inputs.<locals>.")):
                r22_demands+=1
                if dedicated is not None:return dedicated.parse(site,v)
            if site is not None:return parser.parse(site,v)
        return original_load(v,*a,**kw)
    def dumps(v,*a,**kw):
        if not a and kw==r8.KW:
            f=sys._getframe(1);site=sites.get(f.f_code.co_filename) if f.f_code.co_name=="seal" else None
            if site is not None:return shared.encode(site,v)
        return original_dump(v,*a,**kw)
    parser.bind_dispatch(loads)
    if dedicated is not None:dedicated.bind_dispatch(loads)
    r6.adapt_cache(r40,root,records)
    json.loads=loads;json.dumps=dumps
    if profile:sys.setprofile(observe)
    try:
        with r40.install(root) as memos:
            ma=next(m for m in memos if m.label=="Archive.restore")
            before=time.process_time_ns()
            for i in range(CONSTRUCTORS):
                a=tr.AuthenticatedArchive(evidence_repo,a21,a23)
                need(project(r6,a)==expected_projection,"from_scratch_constructor")
                if i==0:cold=time.process_time_ns()-before;warm_start=time.process_time_ns()
            warm=time.process_time_ns()-warm_start
            q=time.process_time_ns()
            checks=read_boundary(tr,a,paths,seq,expected)
            read_cpu=time.process_time_ns()-q
            restore_stats=ma.metrics()
            if profile:
                for name,path in (("changed_receipt",evidence_repo/tr.r22.OLD),
                                  ("changed_member",a21/"summary.json"),
                                  ("changed_source",evidence_repo/"research/minimal_core/r18/recovery.py")):
                    original=path.read_bytes()
                    try:
                        path.write_bytes(original+b" ")
                        try:tr.AuthenticatedArchive(evidence_repo,a21,a23)
                        except ValueError as exc:fault_results[name]=[type(exc).__name__,str(exc)]
                        else:raise RuntimeError("R26:changed_dependency_accepted:"+name)
                    finally:path.write_bytes(original)
                a=tr.AuthenticatedArchive(evidence_repo,a21,a23)
                need(project(r6,a)==expected_projection,"restored_dependency_exact")
            restore_audit=ma.audit()
        need(len(records)==1 and records[0]["audit_passed"] is True,"original_R6_audit")
        report=shared.report();parse_report=parser.report()
        need(report["entries"]<=r8.ENTRIES and report["peak_accounted_cache_bytes"]<=r8.CAP
             and parse_report["entries"]<=16 and parse_report["peak_accounted_cache_bytes"]<=8*1024*1024,"partition")
        d_report=dedicated.report() if dedicated is not None else None
        need(r22_demands>0,"actual_R22_input_parse_demands")
        if d_report is not None:
            need(d_report["calls"]==r22_demands and d_report["hits"]>0 and d_report["original_rechecks"]>0
                 and d_report["entries"]<=EXTRA_ENTRIES and d_report["peak_accounted_cache_bytes"]<=EXTRA_BYTES
                 and d_report["guard_bypasses"]==0,"dedicated_parse_observation")
    finally:
        if profile:sys.setprofile(None)
        json.loads=original_load;json.dumps=original_dump
        parser.clear();shared.cache.clear()
        if dedicated is not None:dedicated.clear()
    total=time.process_time_ns()-t
    return dict(total_cpu_ns=total,cold_cpu_ns=cold,warm_cpu_ns=warm,read_cpu_ns=read_cpu,
       constructors=CONSTRUCTORS,checks=checks,restore=restore_stats,restore_audit=restore_audit,
       r6_records=records,shared=report,parse=parse_report,dedicated=d_report,r22_demands=r22_demands,fault_results=fault_results,
       call_edges=[list(k)+[v] for k,v in counters.most_common(24)],profile_separate=profile,
       candidate_extra_slots_reserved=EXTRA_ENTRIES if arm=="candidate" else 0,original_R10_distill_memo_not_exercised=True)
def measure(root,out,z21,z23,mode):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    prior=read(out/"prior-audit.json")
    with tempfile.TemporaryDirectory(prefix="r25_parent_") as t:
        ctx=(*setup(root,out,z21,z23,Path(t)),prior["parse_sites"])
        rows=[]
        for order in ORDERS:
            for i in range(ROUNDS):
                arms=("control","candidate") if i%2==0 else ("candidate","control")
                if order=="reversed":arms=arms[::-1]
                reports={arm:trial(root,ctx,arm,order) for arm in arms}
                need(reports["control"]["checks"]==reports["candidate"]["checks"],"read_observable")
                rows.append(dict(order=order,round=i,arms=arms,reports=reports))
        prof={arm:trial(root,ctx,arm,"observed",profile=True) for arm in ("control","candidate")}
        need(prof["control"]["fault_results"]==prof["candidate"]["fault_results"] and len(prof["control"]["fault_results"])==3,"changed_dependency_refusals")
    put(out/("measure-"+mode+".json"),dict(status="PASS",mode=mode,root=ROOT,tree=TREE,
        source_blob=blob(HERE.read_bytes()),rows=rows,profile=prof,
        same_historical_fixture=True,retained_dependency_blobs=RETAINED,fixed_worktree_not_modified=True,disjoint_novel_native_workload=False,**FLAGS))
def finish(out):
    stats={};reports={}
    for mode in MODES:
        p=out/("measure-"+mode+".json");r=read(p)
        need(r["source_blob"]==blob(HERE.read_bytes()) and r["root"]==ROOT and r["tree"]==TREE and r["mode"]==mode,"report_scope")
        reports[mode]=sha(p.read_bytes())
        for order in ORDERS:
            rows=[x["reports"] for x in r["rows"] if x["order"]==order]
            need(len(rows)==ROUNDS,"rounds")
            result={}
            for metric in ("total_cpu_ns","cold_cpu_ns","warm_cpu_ns","read_cpu_ns"):
                a=statistics.median(x["control"][metric] for x in rows);b=statistics.median(x["candidate"][metric] for x in rows)
                result[metric]=dict(control=a,candidate=b,gain=1-b/a)
            result["pass_margin"]=result["total_cpu_ns"]["gain"]>=.05 and result["warm_cpu_ns"]["gain"]>=0
            result["R22_parse_demands"]=[x["candidate"]["r22_demands"] for x in rows]
            result["dedicated_parse_hits"]=[x["candidate"]["dedicated"]["hits"] for x in rows]
            result["original_restore_hits"]=[x["control"]["restore"]["hits"] for x in rows]
            stats[mode+"-"+order]=result
    ok=all(x["pass_margin"] for x in stats.values())
    put(out/"result.json",dict(status="R26_SCOPED_INPUT_PARSE_COMPARISON_COMPLETE",stats=stats,reports=reports,
        next_trial_candidate="REVIEW_SCOPED_INPUT_PARSE_ONLY" if ok else "NO_CHANGE",
        R24_limited_cold_result_preserved=True,R25_NO_CHANGE_preserved=True,R21_R22_R23_NO_CHANGE_preserved=True,
        actual_native_reuse_distance="NO_DATA",combined_native_resident_memory_certified=False,**FLAGS))
if __name__=="__main__":
    c=sys.argv[1]
    if c=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif c=="measure":measure(*(Path(x).resolve() for x in sys.argv[2:6]),sys.argv[6])
    elif c=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
