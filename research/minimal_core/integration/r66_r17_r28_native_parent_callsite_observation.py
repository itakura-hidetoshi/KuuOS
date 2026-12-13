"""R28: source-bound parent call-site observation on the original R36 worker.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Standalone diagnostic of a real retained Native parent subpath; not a full
R65/R20 cycle, an optimization adoption, or a current qualification.
"""
import collections, gc, hashlib, importlib, importlib.util, io, json, os, statistics, subprocess, sys, tarfile, time, threading, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
PARENT="609c65b10df6c23318c4e94e05546fe4b949ffc4"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
OLD_MAIN="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
HISTORY="17e9f3d0cadb0de91bf51b6eae3eac7694b34ae9"
HISTORY_TREE="bf336f0714dd747d2c0cfbbb184d1320e67882a3"
R27_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r27-segmented-replay-key-r2-49083797801-1"
R27_ZIP="64e21dae15efad1b31211c7b8d42ff25754b37f9f40e0fa8d9259939f8a893fb"
R20_ZIP="2190186054baf5c40285e700fb2d8bf87994b1e685ca5b536f2837c4899e29e4"
R27_RECEIPT="26ac5441a3f722b5d4a88f6c5d498d4fe2ffc076"
BA="research/minimal_core/r33_r3/bound_archive.py"
SITES={BA:"d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    "research/minimal_core/r23/memory_image.py":"558ea0c5707d87ec90b36b8e6944f6f909f1cfce"}
# The adapter pin is read from the pinned R23 helper rather than a remembered
# abbreviation. BA and codec pins must agree with that helper.
FIXTURES={
 D+"probe_certified_native_segment_store_v9_r21_r35.py":"04767f4265bb09fb8f58a240e6124351f500c860",
 D+"probe_live_archival_connection_v9_r21_r28.py":"cf5d5d76fc57230d09286f956fec89b354c9fd7b",
 D+"probe_native_integration_v9_r21_r36.py":"d11cfcd02ca36e1f3d3ec6f350e0c0e71b1e8353",
 D+"reconcile_derived_cycle_v9_r21_r10_independent_r2.py":"7b965c5b37a0ffc937154d23d98a0add20e7d0d2",
 D+"reconcile_native_integration_v9_r21_r36_independent.py":"2d5739f27ea9eef4de7a1a995b22974f190480f5",
 D+"reconcile_native_migration_store_v9_r21_r33_independent.py":"704226bb86ef5b6f0793168161afabd0536d8abd",
 "research/minimal_core/r18/recovery.py":"4cce98401537c66d48d67e5cdcb2bd527a9f1dc3",
 "research/minimal_core/r18_r2/lifecycle_r2.py":"831493cdcf1340bbadab4d596f66437d70a848d7"}
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,active_now=False,
    future_only=True,native_whole_cycle_executed=False,full_original_native_oracle_completed=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    qualification_results_cached=False,current_reads_skipped=False)
MODES=("normal","optimized")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
def need(ok,reason):
    if not ok:raise ValueError("R28:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def raw(v):return (json.dumps(v,**KW)+"\n").encode()
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,x):return git(p,"rev-parse",x).decode().strip()
def load(p,pin,name):
    b=p.read_bytes();need(blob(b)==pin,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def zipcheck(p,pin,count):
    need(sha(p.read_bytes())==pin,"ZIP:"+p.name)
    z=zipfile.ZipFile(p);need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"CRC_domain");return z
def audit(repo,z27,z20,out):
    with zipcheck(z27,R27_ZIP,7) as z:
        r=json.loads(z.read("receipt.json"));q=json.loads(z.read("result.json"))
        need(blob(z.read("receipt.json"))==R27_RECEIPT and r["status"]=="R27_DIAGNOSTIC_COMPLETE"
             and r["tested_head"]=="fdba5983318adf601acaf44a7e9ff7c5f3c3cf75"
             and r["observed_main"]==OLD_MAIN and q==r["result"] and q["next_trial_candidate"]=="NO_CHANGE"
             and all(v=="success" for v in r["steps"].values()),"R27_receipt")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==git(repo,"show",PARENT+":"+R27_E+"/"+n)
                 and (n=="receipt.json" or sha(b)==r["files"][n]),"R27_bytes:"+n)
        for mode in MODES:
            a=json.loads(z.read("measure-"+mode+".json"))
            for order in ("observed","reversed"):
                rs=[x["reports"] for x in a["rows"] if x["order"]==order];s=q["stats"][mode+"-"+order]
                need(len(rs)==3,"R27_pairs")
                for k in ("total_cpu_ns","cold_cpu_ns","warm_cpu_ns","read_cpu_ns"):
                    c=statistics.median(x["control"][k] for x in rs);d=statistics.median(x["candidate"][k] for x in rs)
                    need(s[k]==dict(control=c,candidate=d,gain=1-d/c),"R27_ratio")
                need(s["pass_margin"] is False and s["total_cpu_ns"]["gain"]<0
                    and all(x["candidate"]["segmented_audit_boundaries"][0]["split_delta"]==6 for x in rs),"R27_nonadoption")
    prefixes={}
    with zipcheck(z20,R20_ZIP,1654) as z:
        for n in z.namelist():
            if "parent-cost-" not in n or not n.endswith(".jsonl"):continue
            rows=[json.loads(x) for x in z.read(n).splitlines()]
            r=rows[-1];c=r["context"];w=r["wrapper_cost"];sites=w["sites"]
            k="-".join(c[x] for x in ("trial","mode","kind"))
            need(k not in prefixes and c["root_head"]==ROOT and c["root_tree"]==TREE
                and r["prefix_only"] is True and r["complete_lifetime_claimed"] is False,"prefix_scope")
            need(all(x["context"]==c and x["sequence"]==i for i,x in enumerate(rows)),"prefix_order")
            prefixes[k]=dict(rows=len(rows),path=n,sha256=sha(z.read(n)),process_cpu_ns=r["process_cpu_ns"],
                bound_archive=sites[BA],shared_calls=sum(v["calls"] for v in sites.values()),
                evictions=w["original_shared_stats"]["evictions"],caller_attribution="NO_DATA")
            if c["kind"]=="old":
                hp=n.rsplit("/",1)[0]+"/r65-r6-history-"+c["mode"]+".json"
                h=json.loads(z.read(hp));need(h["pid"]==c["pid"] and h["mode"]==c["mode"] and h["audit_passed"] is True,"history_binding")
                m=h["records"][0];need(m["archive"]["actual_r22_inputs_calls"]==663 and m["actual"]["calls"]==4641,"old_parent_history_counts")
                prefixes[k]["R6_history"]=dict(constructors=663,replay_calls=4641,sha256=sha(z.read(hp)),
                    input_cpu_ns=m["archive"]["r22_inputs_cpu_ns"],key_cpu_ns=m["actual"]["key_cpu_ns"])
                need(sites[BA]["calls"]==566818 and prefixes[k]["shared_calls"]==671626
                    and prefixes[k]["evictions"]==68932,"old_parent_counts")
    need(len(prefixes)==8 and sum(x["rows"] for x in prefixes.values())==235,"prefix_domain")
    need(rev(repo,MAIN+"^{tree}")=="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
        and git(repo,"diff","--name-status","--no-renames",OLD_MAIN,MAIN).decode().splitlines()==
        ["A\tformal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityClassificationV6_79.lean"],"main_delta")
    subtrees={n:rev(repo,MAIN+":"+n) for n in ("research","runtime","docs",".github")}
    need(all(v==rev(repo,OLD_MAIN+":"+n) for n,v in subtrees.items()),"main_native_compatibility")
    put(out/"prior-audit.json",dict(status="R27_NO_CHANGE_REDERIVED_R20_PREFIXES_BOUND",
        R27_members=7,R27_NO_CHANGE_preserved=True,R20_members=1654,R20_parent_prefixes=prefixes,
        current_main=MAIN,old_main=OLD_MAIN,compatible_subtrees=subtrees,
        main_delta_scope="one formal source addition",**FLAGS))
def stage(root,out):
    need(rev(root,"HEAD")==ROOT and rev(root,"HEAD^{tree}")==TREE
         and rev(root,HISTORY+"^{tree}")==HISTORY_TREE,"fixed_root")
    # Retained R37 preparation contract: eight test-only/historical source
    # images plus the historical evidence and memory data; never overwrite a
    # tracked execution file or alter the fixed tree.
    paths=(*FIXTURES,"research/minimal_core/evidence","research/minimal_core/memoryos/data")
    manifest={}
    for row in git(root,"ls-tree","-r","-z",HISTORY,"--",*paths).split(b"\0"):
        if not row:continue
        m,p=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=p.decode()
        need(kind=="blob" and mode in ("100644","100755") and n not in manifest,"historical_member_domain")
        manifest[n]=(mode,oid)
    need(all(manifest[n][1]==v for n,v in FIXTURES.items()),"fixture_pins")
    seen=set()
    proc=subprocess.Popen(["git","-C",str(root),"archive",HISTORY,"--",*paths],stdout=subprocess.PIPE)
    try:
        with tarfile.open(fileobj=proc.stdout,mode="r|*") as ar:
            for e in ar:
                if e.isdir():continue
                n=e.name;p=root/n
                need(e.isfile() and n in manifest and n not in seen and p.resolve().is_relative_to(root),"safe_exact_member")
                v=ar.extractfile(e).read();mode,oid=manifest[n]
                need(blob(v)==oid,"historical_bytes:"+n)
                p.parent.mkdir(parents=True,exist_ok=True)
                if p.exists():
                    need(not p.is_symlink() and p.read_bytes()==v,"no_overwrite:"+n)
                else:
                    with p.open("xb") as f:f.write(v)
                    p.chmod(0o755 if mode=="100755" else 0o644)
                seen.add(n)
    finally:
        proc.stdout.close()
        need(proc.wait()==0,"historical_archive_exit")
    need(seen==set(manifest) and not git(root,"diff","--name-only","HEAD"),"staged_exact_domain")
    put(out/"fixture-stage.json",dict(status="PASS",root=ROOT,tree=TREE,historical_commit=HISTORY,historical_tree=HISTORY_TREE,
        members=len(manifest),fixture_blobs=FIXTURES,manifest_sha256=sha(raw(manifest)),tracked_execution_tree_unchanged=True,**FLAGS))
class JsonView:
    def __init__(self,m,dumps):self.m=m;self.dumps=dumps
    def __getattr__(self,n):return getattr(self.m,n)
class Observer:
    """Bounded metadata, no values, keys, inputs, outputs or current authority."""
    def __init__(self,root,original,stream,mode):
        self.root=str(root)+"/";self.dumps=original;self.stream=stream;self.mode=mode
        self.pid=os.getpid();self.thread=threading.get_ident()
        self.rows={};self.codes={};self.calls=0;self.observer_ns=0;self.sequence=0
    def row(self,site,caller):
        code=caller.f_code;key=(site,code)
        label=self.codes.get(key)
        if label is None:
            f=code.co_filename
            loc=f[len(self.root):] if f.startswith(self.root) else "external:"+Path(f).name
            label=(site,loc,code.co_qualname,code.co_firstlineno)
            if len(self.codes)<256:self.codes[key]=label
        if label not in self.rows:
            if len(self.rows)>=256:label=("OVERFLOW","NO_DATA","NO_DATA",0)
            if label not in self.rows:self.rows[label]=[0,0,0,0,0,0]
        return self.rows[label]
    def dispatch(self,site,caller,memo,value):
        t=time.process_time_ns();row=self.row(site,caller)
        h,m,b=memo.hits,memo.misses,memo.bypasses
        self.calls+=1;row[0]+=1;start=time.process_time_ns()
        self.observer_ns+=start-t
        try:return memo.encode(site,value)
        except BaseException:
            row[5]+=1;raise
        finally:
            t=time.process_time_ns();row[1]+=t-start;row[2]+=memo.hits-h;row[3]+=memo.misses-m;row[4]+=memo.bypasses-b
            if self.calls%8192==0:self.checkpoint("interval")
            self.observer_ns+=time.process_time_ns()-t
    def report(self):
        return dict(pid=self.pid,thread=self.thread,calls=self.calls,
          rows=[dict(site=k[0],caller=k[1],function=k[2],firstline=k[3],
            calls=v[0],shared_cpu_ns=v[1],hits=v[2],misses=v[3],bypasses=v[4],errors=v[5])
            for k,v in sorted(self.rows.items())],
          observer_cpu_ns=self.observer_ns,observer_overhead_is_partial=True,
          cpu_ns_inclusive_shared_call_only=True,values_retained=False,full_native_chronology=False)
    def checkpoint(self,event):
        self.sequence+=1
        row=dict(event=event,sequence=self.sequence,mode=self.mode,monotonic_ns=time.monotonic_ns(),
                 process_cpu_ns=time.process_time_ns(),root=ROOT,tree=TREE,report=self.report(),**FLAGS)
        self.stream.write((self.dumps(row,**KW)+"\n").encode());self.stream.flush();os.fsync(self.stream.fileno())
def worker(root,out,mode):
    need(os.geteuid()>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"worker_scope")
    need(rev(root,"HEAD")==ROOT and rev(root,"HEAD^{tree}")==TREE,"root")
    pr=read(out.parent/"prior-audit.json")
    need(pr["status"]=="R27_NO_CHANGE_REDERIVED_R20_PREFIXES_BOUND","prior")
    r23=load(HERE.with_name("r66_r17_r23_reusable_exact_key_workspace.py"),"31bc993157e88b3895ab08c9290a4178a1d6e009","r28_r23")
    r6=r23.load(root/r23.R6_PATH,r23.R6_BLOB,"r28_r6")
    r8=r23.helper(r23.R8_FILE,r23.R8_BLOB)
    p=load(HERE.with_name("r66_r15_parse_slot_rebalance.py"),"5fcbecba09bdc4c777ce155e0117c4acd2a4559a","r28_parse")
    r10=load(HERE.with_name("r66_r10_exact_memory_restoration.py"),"70f8937d069d157c716ca61b987e2ba46099f273","r28_r10")
    r40=load(root/D/"r40_exact_historical_decode_reuse.py","465786849f520def39f9f8054ac9c9ef6428f13b","r28_r40")
    r4=load(root/D/"r37_r4_immutable_validation.py","bb4902d1b721ed20be3cc2af606eb0cfe4243e82","r28_r4")
    need(r23.SITES[BA]==SITES[BA] and r23.SITES["research/minimal_core/r23/memory_image.py"]==SITES["research/minimal_core/r23/memory_image.py"],"site_pins")
    sites={str(root/n):n for n,v in r23.SITES.items() if blob((root/n).read_bytes())==v}
    need(len(sites)==len(r23.SITES)==3,"all_source_pins")
    sys.path.insert(0,str(root));sys.path.insert(0,str(root/D))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    need(blob(Path(p35.__file__).read_bytes())==FIXTURES[D+"probe_certified_native_segment_store_v9_r21_r35.py"],"probe_pin")
    p35.setup(root)
    r8.CAP=44*1024*1024;r8.ENTRIES=448
    need(r8.CAP+8*1024*1024+8*1024*1024+4*1024*1024==64*1024*1024 and r8.ENTRIES+16+16+32==512,"reservation")
    original_loads,original_dumps=json.loads,json.dumps
    r8.json=JsonView(json,original_dumps)
    shared=r8.Shared(r6,128)
    ps=("research/minimal_core/r22/run_common.py",BA,"research/minimal_core/r34/terminal_read.py")
    selected={f:s for f,s in p.parse_sites(root).items() if s in ps}
    need(set(selected.values())==set(ps),"parse_sites")
    parser=p.PureJsonParseMemo(original_loads,sites=ps,cap_bytes=8*1024*1024,max_entries=16,min_input_bytes=4096)
    records=[];r6.adapt_cache(r40,root,records)
    memory=r10.memory_at(root)
    original_memory=memory.restore
    with (out/"calls.jsonl").open("xb") as stream:
        obs=Observer(root,original_dumps,stream,mode)
        owner=(os.getpid(),threading.get_ident())
        def loads(v,*a,**kw):
            if not a and not kw:
                site=selected.get(sys._getframe(1).f_code.co_filename)
                if site is not None:return parser.parse(site,v)
            return original_loads(v,*a,**kw)
        def dumps(v,*a,**kw):
            if not a and kw==r8.KW and (os.getpid(),threading.get_ident())==owner:
                f=sys._getframe(1);site=sites.get(f.f_code.co_filename) if f.f_code.co_name=="seal" else None
                if site is not None and f.f_back is not None:return obs.dispatch(site,f.f_back,shared,v)
            return original_dumps(v,*a,**kw)
        parser.bind_dispatch(loads);json.loads=loads;json.dumps=dumps
        restore=r10.RestoreMemo(memory);memory.restore=restore
        failed=True
        try:
            obs.checkpoint("installed")
            with r40.install(root):r4.worker(root,out,mode)
            failed=False
        finally:
            obs.checkpoint("worker_exception" if failed else "complete")
            memory.restore=original_memory;json.loads=original_loads;json.dumps=original_dumps
            report=obs.report();s=shared.report();pa=parser.report();re=restore.report()
            need(report["calls"]==sum(v["calls"] for v in report["rows"])
                and report["calls"]==s["hits"]+s["misses"]+s["bypasses"],"call_reconciliation")
            put(out/"worker-report.json",dict(mode=mode,status="FAILURE" if failed else "PASS",
                caller_observation=report,shared=s,parse=pa,restore=re,R6_records=records,
                original_R4_worker_executed=not failed,original_native_full_cycle=False,**FLAGS))
            shared.cache.clear();parser.clear();restore.cache.clear()
    need(not failed and report["calls"]>0 and any(v["site"]==BA for v in report["rows"])
        and (out/("live-"+mode)/"independent-result.json").is_file(),"original_R36_observation")
def meter(root,out,mode,uid,gid,home,py):
    need(os.geteuid()==0,"meter_root")
    m=load(root/D/"r37_whole_worker_observation.py","7fcfc2cc20f27376f0feb7fff7b12341ff511351","r28_meter")
    # Reserve 5 CPU seconds for the supervisor; retain the original 240 s
    # elapsed limit and check the sum. This is a tighter diagnostic envelope.
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode]
    start=time.process_time_ns();r=m.observation(uid,gid,argv,str(root),home,dict(cpu_usec=175000000,wall_ns=240000000000))
    monitor=(time.process_time_ns()-start+999)//1000
    r.update(mode=mode,monitor_cpu_usec=monitor,total_observed_cpu_usec=r["cpu_delta"]["usage_usec"]+monitor,
        native_cycle_executed=False,diagnostic_only=True)
    p=out/"meter.json";put(p,r);os.chown(p,uid,gid)
    need(r["refusal"] is None and r["drained"] is True and r["result"]=="OBSERVED_RESEARCH_ONLY"
        and monitor<=5000000 and r["total_observed_cpu_usec"]<=180000000,"diagnostic_resource_or_worker_obstruction")
def finish(out):
    reports={}
    for mode in MODES:
        d=out/mode;r=read(d/"worker-report.json");m=read(d/"meter.json")
        need(r["status"]=="PASS" and m["refusal"] is None and m["total_observed_cpu_usec"]<=180000000,"mode_complete")
        rows=r["caller_observation"]["rows"];ba=[x for x in rows if x["site"]==BA]
        need(sum(x["calls"] for x in rows)==r["caller_observation"]["calls"] and len(ba)>0,"attribution")
        reports[mode]=dict(cpu_usec=m["total_observed_cpu_usec"],bound_archive_calls=sum(x["calls"] for x in ba),
            bound_archive_top_callers=sorted(ba,key=lambda x:x["shared_cpu_ns"],reverse=True)[:12],
            all_shared_calls=r["caller_observation"]["calls"],overflow=any(x["site"]=="OVERFLOW" for x in rows),
            original_worker_report_sha256=sha((d/"worker-report.json").read_bytes()),
            original_R36_result_sha256=sha((d/("live-"+mode)/"independent-result.json").read_bytes()))
    put(out/"result.json",dict(status="R28_NATIVE_PARENT_SUBPATH_OBSERVED",reports=reports,
        prior_R27_NO_CHANGE_preserved=True,whole_R20_native_callsite_attribution="NO_DATA",
        optimization_selected=None,actual_R36_parent_subpath_only=True,**FLAGS))
if __name__=="__main__":
    c=sys.argv[1]
    if c=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif c=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif c=="worker":worker(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4])
    elif c=="meter":meter(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif c=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
