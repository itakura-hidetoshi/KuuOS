"""R27: segmented exact replay keys without additional cache or skipped verification.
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
R26_HEAD="68f9f03265d53218150bfabccc08922bc5d28e0f"
R26_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r26-scoped-input-parse-49082578204-1"
R26_ZIP="e34b91a5de4fd359ff4d8ef2b43f1050569f4dea5296ff20bb916e188a9b6a7c"
R27_R1_HEAD="56a6404ca5ffb8af58a7b257a50798b69913de6e"
R27_R1_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r27-segmented-replay-key-49083301882-1"
R27_R1_ZIP="4ae58c788d08184160f0a70b0b77e2a276183989a4668b43c963104e433dfd0a"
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
    if not ok:raise ValueError("R27:"+msg)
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
    with zipcheck(out.parent/"r27-r1-failure.zip",R27_R1_ZIP) as z:
        receipt=json.loads(z.read("receipt.json"))
        need(len(z.namelist())==4 and set(z.namelist())==set(receipt["files"])|{"receipt.json"}
             and blob(z.read("receipt.json"))=="eecf638118f201af92e9f353d4e2b770fe0e3fed"
             and receipt["status"]=="R27_DIAGNOSTIC_FAILURE" and receipt["result"] is None
             and receipt["steps"]==dict(BINDING="success",AUDIT="success",MEASURE="failure",FINISH="skipped")
             and receipt["tested_head"]=="336888873089496b7fb5a1fd00e7d1299498e518","R27_R1_receipt")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==git(repo,"show",R27_R1_HEAD+":"+R27_R1_E+"/"+n)
                and (n=="receipt.json" or sha(b)==receipt["files"][n]),"R27_R1_bytes:"+n)
    with zipcheck(out.parent/"r26-completed.zip",R26_ZIP) as z:
        receipt=json.loads(z.read("receipt.json"));r=json.loads(z.read("result.json"))
        need(len(z.namelist())==7 and set(z.namelist())==set(receipt["files"])|{"receipt.json"}
             and blob(z.read("receipt.json"))=="df18b2f13ee6613582f005ecb60deaff5348d710"
             and receipt["status"]=="R26_DIAGNOSTIC_COMPLETE" and all(v=="success" for v in receipt["steps"].values())
             and receipt["tested_head"]=="27ca127dbbdf4fea5eab394d5bb65c9343b95b90"
             and r==receipt["result"] and r["next_trial_candidate"]=="NO_CHANGE","R26_receipt")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==git(repo,"show",R26_HEAD+":"+R26_E+"/"+n)
                and (n=="receipt.json" or sha(b)==receipt["files"][n]),"R26_bytes:"+n)
        for mode in MODES:
            v=json.loads(z.read("measure-"+mode+".json"))
            for order in ORDERS:
                rows=[x["reports"] for x in v["rows"] if x["order"]==order];q=r["stats"][mode+"-"+order]
                need(len(rows)==3,"R26_pairs")
                for k in ("total_cpu_ns","cold_cpu_ns","warm_cpu_ns","read_cpu_ns"):
                    c=statistics.median(x["control"][k] for x in rows);d=statistics.median(x["candidate"][k] for x in rows)
                    need(q[k]==dict(control=c,candidate=d,gain=1-d/c),"R26_ratio")
                need(q["pass_margin"] is False and q["total_cpu_ns"]["gain"]<0
                    and q["R22_parse_demands"]==[880]*3 and q["dedicated_parse_hits"]==[870]*3,"R26_no_change")
            need(v["profile"]["control"]["fault_results"]==v["profile"]["candidate"]["fault_results"]
                and len(v["profile"]["control"]["fault_results"])==3,"R26_faults")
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
    put(out/"prior-audit.json",dict(status="R27_R1_FAILURE_AND_R26_R25_NO_CHANGE_AND_R24_EXACT_REAUDITED",R27_R1_failure_members=4,R27_R1_ZIP=R27_R1_ZIP,R27_R1_failure_reaudited=True,members=10,comparisons=8,R26_members=7,R26_ZIP=R26_ZIP,R26_NO_CHANGE_rederived=True,R25_members=7,R25_ZIP=R25_ZIP,R25_NO_CHANGE_rederived=True,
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
class Segmented:
    """Exact typed key representation; only builtin top-level raw bytes split.
    The key order and all remaining fields retain the pinned structural encoder.
    Unsupported shapes follow the unchanged original encoder. No new memo.
    """
    def __init__(self,r6):
        self.original=r6.fast_key;self.verify_original=r6.verify_encoding
        self.split_calls=0;self.full_calls=0;self.raw_bytes=0;self.structural_bytes=0;self.verified=0
    def encode(self,rec):
        if type(rec) is dict and all(type(k) is str for k in rec) and type(rec.get("raw")) is bytes:
            keys=tuple(rec)
            tail=self.original({k:v for k,v in rec.items() if k!="raw"})
            journal=rec["raw"]
            self.split_calls+=1;self.raw_bytes+=len(journal);self.structural_bytes+=len(tail)
            return (1,keys,journal,tail)
        self.full_calls+=1
        return (0,self.original(rec))
    def verify(self,key):
        need(type(key) is tuple and len(key) in (2,4),"key_schema")
        if key[0]==1:
            _,fields,journal,tail=key
            need(type(fields) is tuple and all(type(k) is str for k in fields)
                and len(fields)==len(set(fields)) and "raw" in fields
                and type(journal) is bytes and type(tail) is bytes,"segmented_domain")
            self.verify_original(tail)
        else:
            need(key[0]==0 and len(key)==2 and type(key[1]) is bytes,"original_domain")
            self.verify_original(key[1])
        self.verified+=1
    def report(self):
        return dict(split_calls=self.split_calls,full_calls=self.full_calls,
            raw_bytes_not_reencoded=self.raw_bytes,structural_bytes=self.structural_bytes,
            verified_misses=self.verified,additional_cache_entries=0)
def key_tests(r6,r40,records):
    # Compare the actual original freeze equivalence with both encodings,
    # including fresh equal copies, typed distinctions, order, and changed journal.
    enc=Segmented(r6)
    examples=[copy.deepcopy(v) for v in records.values()]
    for r in list(examples):
        examples.extend((copy.deepcopy(r),dict(reversed(list(r.items()))),
            dict(r,raw=r["raw"]+b" "),dict(r,raw=bytearray(r["raw"])),
            dict(r,raw=r["raw"].decode("utf-8")),dict(r,rows=bool(r["rows"])),
            dict(r,rows=float(r["rows"]))))
        for v in (True,1,1.0,-0.0,0.0,[1],(1,),b"x","x",None):
            examples.append(dict(r,r27_test=v))
    class Bad:
        def __reduce__(self):raise RuntimeError("custom reducer must not be invoked")
    examples.extend((dict(raw=b"x",bad=Bad()),dict(raw=Bad()),dict(raw=memoryview(b"x"))))
    rows=[];unsupported=0
    for x in examples:
        try:f=r40.freeze(x)
        except (TypeError,ValueError,RecursionError):
            unsupported+=1
            # Original and new keys may encode some objects outside freeze,
            # but the existing miss domain check still rejects their use.
            for fn in (r6.fast_key,enc.encode):
                try:fn(x)
                except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):pass
            continue
        a=r6.fast_key(x);b=enc.encode(x);r6.verify_encoding(a);enc.verify(b)
        rows.append((f,a,b))
    comparisons=0
    for i,(f,a,b) in enumerate(rows):
        for g,c,d in rows[i:]:
            need((f==g)==(a==c)==(b==d),"typed_equivalence")
            comparisons+=1
    need(unsupported>0 and len(rows)>70 and comparisons>1000,"key_test_domain")
    return dict(admitted=len(rows),unsupported=unsupported,pair_comparisons=comparisons,
        full_typed_equivalence=True,no_hash_only_key=True,original_key_selftest=r6.key_selftest())
def trial(root,ctx,arm,order,profile=False):
    r24,r23,r6,p,tr,ba,co,a21,a23,paths,keys,expected,baseline,evidence_repo,parse_sites=ctx
    seq=keys if order=="observed" else keys[::-1]
    expected_projection=project(r6,baseline)
    r40=load(root/R40,R40_BLOB,"r25_r40")
    r8=r23.helper(r23.R8_FILE,r23.R8_BLOB)
    r8.CAP=SHARED_BYTES;r8.ENTRIES=SHARED_ENTRIES
    need(r8.CAP+8*1024*1024+8*1024*1024+4*1024*1024==64*1024*1024 and r8.ENTRIES+16+16+32==512,"partition_reservation")
    original_load,original_dump=json.loads,json.dumps
    r8.json=JsonView(json,original_dump)
    sites={str(root/s):s for s in r23.SITES}
    selected={f:s for f,s in p.parse_sites(root).items() if s in parse_sites}
    need(set(selected.values())==set(parse_sites),"selected_parse_sites")
    counters=collections.Counter();records=[];fault_results={}
    tests=key_tests(r6,r40,baseline.records) if profile else None
    segmented=Segmented(r6) if arm=="candidate" else None
    audit_observations=[]
    if segmented is not None:
        original_audit=r40.Memo.audit
        def observed_audit(m):
            if m.label!="terminal_read.replay_record":return original_audit(m)
            before=segmented.report()
            try:return original_audit(m)
            finally:
                after=segmented.report()
                observation=dict(before=before,after=after,
                    split_delta=after["split_calls"]-before["split_calls"],
                    full_delta=after["full_calls"]-before["full_calls"])
                audit_observations.append(observation)
                print("R27_R2_audit_counter_boundaries "+json.dumps(observation,sort_keys=True),flush=True)
        r40.Memo.audit=observed_audit
    owner=(os.getpid(),threading.get_ident())
    def observe(f,event,arg):
        if event=="call" and f.f_code.co_name=="seal" and f.f_code.co_filename in sites:
            c=f.f_back;counters[(sites[f.f_code.co_filename],Path(c.f_code.co_filename).name,c.f_code.co_name)]+=1
    gc.collect();t=time.process_time_ns()
    shared=r8.Shared(r6,128)
    parser=p.PureJsonParseMemo(original_load,sites=parse_sites,cap_bytes=8*1024*1024,max_entries=16,min_input_bytes=4096)
    def loads(v,*a,**kw):
        if not a and not kw:
            site=selected.get(sys._getframe(1).f_code.co_filename)
            if site is not None:return parser.parse(site,v)
        return original_load(v,*a,**kw)
    def dumps(v,*a,**kw):
        if not a and kw==r8.KW:
            f=sys._getframe(1);site=sites.get(f.f_code.co_filename) if f.f_code.co_name=="seal" else None
            if site is not None:return shared.encode(site,v)
        return original_dump(v,*a,**kw)
    parser.bind_dispatch(loads)
    if segmented is None:
        r6.adapt_cache(r40,root,records)
    else:
        import types
        # Only the original R6 replay-key closure sees the alternate encoder.
        # All existing miss domain checks, periodic full checks, audits and
        # historical reconstruction use unchanged original function code.
        fn=r6.adapt_cache
        g=dict(fn.__globals__,fast_key=segmented.encode,verify_encoding=segmented.verify)
        types.FunctionType(fn.__code__,g,fn.__name__,fn.__defaults__,fn.__closure__)(r40,root,records)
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
                        else:raise RuntimeError("R27:changed_dependency_accepted:"+name)
                    finally:path.write_bytes(original)
                a=tr.AuthenticatedArchive(evidence_repo,a21,a23)
                need(project(r6,a)==expected_projection,"restored_dependency_exact")
            restore_audit=ma.audit()
        need(len(records)==1 and records[0]["audit_passed"] is True,"original_R6_audit")
        report=shared.report();parse_report=parser.report()
        need(report["entries"]<=r8.ENTRIES and report["peak_accounted_cache_bytes"]<=r8.CAP
             and parse_report["entries"]<=16 and parse_report["peak_accounted_cache_bytes"]<=8*1024*1024,"partition")
        k_report=segmented.report() if segmented is not None else None
        if k_report is not None:
            need(len(audit_observations)==1,"one_replay_audit_boundary")
            observed=audit_observations[0];before=observed["before"];after=observed["after"]
            print("R27_R2_counter_join "+json.dumps(dict(original_pre_audit=records[0]["key_stats"],candidate_pre_audit=before,candidate_post_audit=after),sort_keys=True),flush=True)
            need(before["split_calls"]>500 and before["full_calls"]==0
                 and before["raw_bytes_not_reencoded"]>0 and before["verified_misses"]>0
                 and before["split_calls"]==records[0]["key_stats"]["encoded"]
                 and records[0]["key_stats"]["periodic_full_rechecks"]>0,"same_pre_audit_observation")
            # The pinned R40 audit performs two hits, one mutation-isolation
            # hit, two direct bad/good key calls, and one rejected bad call.
            # All six calls must remain observed, not dropped from totals.
            need(after==k_report and observed["split_delta"]==6 and observed["full_delta"]==0
                 and after["raw_bytes_not_reencoded"]>before["raw_bytes_not_reencoded"]
                 and after["verified_misses"]>before["verified_misses"],"complete_post_audit_observation")
    finally:
        if profile:sys.setprofile(None)
        json.loads=original_load;json.dumps=original_dump
        parser.clear();shared.cache.clear()
    total=time.process_time_ns()-t
    return dict(total_cpu_ns=total,cold_cpu_ns=cold,warm_cpu_ns=warm,read_cpu_ns=read_cpu,
       constructors=CONSTRUCTORS,checks=checks,restore=restore_stats,restore_audit=restore_audit,
       r6_records=records,shared=report,parse=parse_report,segmented=k_report,segmented_audit_boundaries=audit_observations,key_tests=tests,fault_results=fault_results,
       call_edges=[list(k)+[v] for k,v in counters.most_common(24)],profile_separate=profile,
       candidate_extra_slots_reserved=0,original_R10_distill_memo_not_exercised=True)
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
            result["segmented_calls"]=[x["candidate"]["segmented"]["split_calls"] for x in rows]
            result["raw_bytes_not_reencoded"]=[x["candidate"]["segmented"]["raw_bytes_not_reencoded"] for x in rows]
            a=statistics.median(x["control"]["r6_records"][0]["actual"]["key_cpu_ns"] for x in rows)
            b=statistics.median(x["candidate"]["r6_records"][0]["actual"]["key_cpu_ns"] for x in rows)
            result["replay_key_cpu_ns"]=dict(control=a,candidate=b,gain=1-b/a)
            result["original_restore_hits"]=[x["control"]["restore"]["hits"] for x in rows]
            stats[mode+"-"+order]=result
    ok=all(x["pass_margin"] for x in stats.values())
    put(out/"result.json",dict(status="R27_SEGMENTED_REPLAY_KEY_COMPARISON_COMPLETE",stats=stats,reports=reports,
        next_trial_candidate="REVIEW_SEGMENTED_REPLAY_KEY_ONLY" if ok else "NO_CHANGE",
        R27_R1_failure_preserved=True,R27_R2_counter_scope_repaired=True,R24_limited_cold_result_preserved=True,R26_NO_CHANGE_preserved=True,R25_NO_CHANGE_preserved=True,R21_R22_R23_NO_CHANGE_preserved=True,
        actual_native_reuse_distance="NO_DATA",combined_native_resident_memory_certified=False,**FLAGS))
if __name__=="__main__":
    c=sys.argv[1]
    if c=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif c=="measure":measure(*(Path(x).resolve() for x in sys.argv[2:6]),sys.argv[6])
    elif c=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
