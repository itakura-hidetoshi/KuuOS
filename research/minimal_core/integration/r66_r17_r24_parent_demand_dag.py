"""R24 R1: bounded parent demand graph, historical archive diagnostic only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No live qualification, current reads, signature checks or Native authority changed.
"""
import collections,copy,gc,hashlib,importlib.util,json,os,shutil,statistics,subprocess,sys,tempfile,time,tracemalloc,zipfile
from pathlib import Path

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="ee7672b3ec741cbfed929dfbfb66846ff8a87333"
REL="research/minimal_core/evidence/integration/central-core-native-r66-r17-r23-exact-key-workspace-49079150517-1"
Z23="c586749e884d8f958647e9ea788076d730732ddc2c10fb43bcb201c63c2cdf27"
Z20="2190186054baf5c40285e700fb2d8bf87994b1e685ca5b536f2837c4899e29e4"
ORIG="ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05"
R23="r66_r17_r23_reusable_exact_key_workspace.py"
R23_BLOB="31bc993157e88b3895ab08c9290a4178a1d6e009"
BA="research/minimal_core/r33_r3/bound_archive.py"
CO="research/minimal_core/r23/memory_image.py"
BP="d7d6f9d57e137c7df95295cef59a5a909a850bc2"
CP="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
MODES=("normal","optimized")
ORDERS=("observed","reversed")
ROUNDS=6
NODE_LIMIT=64
PAYLOAD_CAP=2*1024*1024
TRACE_HEAP_CAP=8*1024*1024
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    native_cycle_executed=False,full_original_native_oracle_completed=False,active_now=False,
    future_only=True,current_reads_skipped=False,qualification_results_cached=False,
    native_cycle_adoption=False,whole_native_chronology_available=False)
def need(ok,reason):
    if not ok:raise ValueError("R24:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*args):return subprocess.check_output(["git","-C",str(p),*args])
def load(p,pin,name):
    b=p.read_bytes();need(blob(b)==pin,"source:"+p.name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s)
    sys.modules[name]=m;exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m))
    return m
def old():return load(HERE.with_name(R23),R23_BLOB,"r24_prior_r23")
def zipcheck(p,pin,count):
    b=p.read_bytes();need(sha(b)==pin,"ZIP:"+p.name)
    z=zipfile.ZipFile(p);names=z.namelist()
    need(len(names)==len(set(names))==count and z.testzip() is None,"CRC_domain")
    return z

def audit(repo,z23,z20,out):
    p=repo/REL;rb=(p/"receipt.json").read_bytes();r=json.loads(rb)
    need(blob(rb)=="2747431387703dde427393355e0dce9cc0a8de34" and r["status"]=="R23_DIAGNOSTIC_COMPLETE"
        and r["tested_head"]=="467788e1c008c31499220251710b5f09ed50534a"
        and all(v=="success" for v in r["steps"].values()),"R23_receipt")
    with zipcheck(z23,Z23,9) as z:
        need(set(z.namelist())==set(r["files"])|{"receipt.json"},"R23_inventory")
        for n in z.namelist():
            b=z.read(n);need(Path(n).name==n and b==(p/n).read_bytes()
                and b==git(repo,"show",PARENT+":"+REL+"/"+n)
                and (n=="receipt.json" or sha(b)==r["files"][n]),"R23_exact:"+n)
    with tempfile.TemporaryDirectory(prefix="r24_rederive_") as t:
        t=Path(t).resolve()
        for n in ("prior-audit.json","frozen.json","train-normal.json","train-optimized.json"):
            shutil.copyfile(p/n,t/n)
        result=old().finish(t)
        need((t/"result.json").read_bytes()==(p/"result.json").read_bytes()
            and result==r["result"] and result["next_trial_candidate"]=="NO_CHANGE"
            and result["heldout"] is None and result["training"]["selected"] is None
            and all(not v["pass_margin"] and not v["total_nonworsening"] for v in result["training"]["stats"].values()),"R23_rederived")
    prefixes={}
    with zipcheck(z20,Z20,1654) as z:
        for n in z.namelist():
            if not(n.startswith("reexecution/replay/") and "parent-cost-" in n and n.endswith(".jsonl")):continue
            data=z.read(n);need(data.endswith(b"\n"),"prefix_lines")
            rows=[json.loads(l) for l in data.splitlines()];d=rows[-1];c=d["context"]
            need(c["root_head"]==ROOT and c["root_tree"]==TREE and c["trial"]=="candidate"
                and d["prefix_only"] is True and d["complete_lifetime_claimed"] is False,"prefix_context")
            w=d["wrapper_cost"];a=d["wrapper_aux_cost"];s=w["original_shared_stats"]
            k=c["mode"]+"-"+c["kind"];need(k not in prefixes,"prefix_unique")
            prefixes[k]=dict(path=n,sha256=sha(data),rows=len(rows),process_cpu_ns=d["process_cpu_ns"],
                sites=w["sites"],shared=s,restore=a["original_restore_scalars"],parse=a["original_parse_scalars"],
                pressure_counters_not_chronology=True)
    need(set(prefixes)=={m+"-"+k for m in MODES for k in ("old","fresh")},"prefix_domain")
    v=prefixes["normal-old"]
    need(v["sites"][BA]["calls"]==566818 and v["shared"]["evictions"]==68932
        and v["restore"]["calls"]==660 and v["restore"]["hits"]==654,"R20_fixed_observation")
    put(out/"prior-audit.json",dict(status="R23_NO_CHANGE_REDERIVED",archive_members=9,
        R23_result_sha256=sha((p/"result.json").read_bytes()),R20_ZIP_sha256=Z20,R20_members=1654,
        R20_candidate_parent_prefixes=prefixes,R20_exact_key_chronology="NO_DATA",
        R21_R22_R23_NO_CHANGE_preserved=True,**FLAGS))

class Demand:
    """One private parsed input snapshot. No cross-snapshot reuse or returned mutable node."""
    def __init__(self,ba,co,image,inventory):
        need(type(image) is bytes and type(inventory) is bytes and len(image)+len(inventory)<=1024*1024,"input_bound")
        self.ba=ba;self.co=co;self.image=image;self.inv=json.loads(inventory);self.pack=None
        self.memo={};self.stack=set();self.edges=set();self.charge=0;self.hashes=0;self.hits=0;self.roots=0
    def edge(self,parent,ref):
        self.edges.add((parent,ref));need(len(self.edges)<=8192,"edge_bound")
    def decode(self,x,parent):
        co=self.co
        if isinstance(x,dict):
            if co.MARK in x:
                co.need(set(x)=={co.MARK} and type(x[co.MARK]) is str,"reference_schema")
                ref=x[co.MARK];self.edge(parent,ref)
                if ref in self.memo:self.hits+=1;return self.memo[ref]
                if ref not in self.pack["objects"]:raise co.Missing("object_missing:"+ref)
                co.need(ref not in self.stack,"reference_cycle")
                self.stack.add(ref)
                try:z=self.decode(self.pack["objects"][ref],"ref:"+ref)
                finally:self.stack.remove(ref)
                b=co.seal(z);self.hashes+=1
                co.need(co.h(b)==ref,"object_hash_mismatch:"+ref)
                n=len(b)+len(ref)+128
                if len(self.memo)<NODE_LIMIT and self.charge+n<=PAYLOAD_CAP:
                    self.memo[ref]=z;self.charge+=n
                return z
            return {k:self.decode(v,parent) for k,v in x.items()}
        if isinstance(x,list):return [self.decode(v,parent) for v in x]
        return x
    def restore(self,key):
        co=self.co
        if key not in self.inv:raise self.ba.Missing("NO_DATA:unbound_object")
        expected=self.inv[key]["sha256"]
        if self.pack is None:self.pack=json.loads(self.image)
        p=self.pack;co.need(p["version"]=="r23_exact_memory_image_v1","pack_version")
        if key not in p["roots"]:raise co.Missing("root_missing:"+key)
        root=p["roots"][key];co.need(root["sha256"]==expected,"trusted_root_mismatch:"+key)
        b=co.render(self.decode(root["template"],"root:"+key),root["kind"])
        co.need(co.h(b)==expected,"reconstructed_root_mismatch:"+key)
        self.roots+=1;return b
    def report(self):
        return dict(roots=self.roots,object_hash_checks=self.hashes,local_node_reuses=self.hits,
            dependency_edges=len(self.edges),dependency_sha256=sha(raw(sorted(self.edges))),
            node_entries=len(self.memo),accounted_node_payload_bytes=self.charge,
            digest_only_cross_snapshot_reuse=False,root_hash_checked_each_demand=True,
            mutable_nodes_exposed=False,root_results_cached=False)

def candidate(ba,co,a,keys):
    d=Demand(ba,co,a._image_bytes,a._inventory_bytes)
    xs={k:d.restore(k) for k in keys};r=d.report();del d
    return xs,r
def reference(a,keys):return {k:a.restore(k) for k in keys}
def fixture(ba,co,image,inventory):
    a=ba.Archive.__new__(ba.Archive);a._image_bytes=image;a._inventory_bytes=inventory;a.codec=co
    return a
def outcome(f):
    try:return ("return",f())
    except Exception as e:return ("raise",type(e).__module__,type(e).__name__,str(e))
def faults(ba,co,a,keys):
    p=json.loads(a._image_bytes);inv=json.loads(a._inventory_bytes)
    def refs(x):
        if isinstance(x,dict):
            if co.MARK in x:yield x[co.MARK]
            else:
                for v in x.values():yield from refs(v)
        elif isinstance(x,list):
            for v in x:yield from refs(v)
    key=next(k for k in keys if list(refs(p["roots"][k]["template"])))
    ref=next(refs(p["roots"][key]["template"]));cases=[]
    q=copy.deepcopy(p);del q["objects"][ref];cases.append(("missing",q,inv,key))
    q=copy.deepcopy(p);q["objects"][ref]={co.MARK:ref};cases.append(("cycle",q,inv,key))
    q=copy.deepcopy(p);q["objects"][ref]="changed";cases.append(("changed_same_ref",q,inv,key))
    q=copy.deepcopy(p);q["roots"][key]["sha256"]="0"*64;cases.append(("wrong_root",q,inv,key))
    q=copy.deepcopy(p);del q["roots"][key];cases.append(("root_missing",q,inv,key))
    cases.append(("unbound",p,inv,"absent/root"))
    q=copy.deepcopy(p);q["version"]="unknown";cases.append(("version",q,inv,key))
    result={}
    for name,x,y,k in cases:
        b=fixture(ba,co,co.seal(x),co.seal(y))
        one=outcome(lambda:reference(b,[k]));two=outcome(lambda:candidate(ba,co,b,[k])[0])
        need(one==two and one[0]=="raise","fault:"+name);result[name]=list(one[:3])
    # No mutable value or prior root result survives a new scope.
    need(candidate(ba,co,a,keys)[0]==reference(a,keys),"valid_after_fault")
    return result

def observe_trace(pr,root,z,prior):
    r6=pr.load(root/pr.R6_PATH,pr.R6_BLOB,"r24_trace_r6");r8=pr.helper(pr.R8_FILE,pr.R8_BLOB)
    whole=[];calls=collections.Counter();pin=pr.trace_pin
    def capture_pin(events):
        if not whole:whole.extend(events)
        return pin(events)
    paths={str(root/p):p for p in pr.SITES}
    def profile(f,event,arg):
        if event!="call" or f.f_code.co_filename not in paths:return
        if f.f_code.co_name not in ("seal","digest","restore","unpack","affected","__init__","binding","terminal","check","revalidate","read"):return
        caller=f.f_back
        k=(paths[f.f_code.co_filename],f.f_code.co_name,
           Path(caller.f_code.co_filename).name if caller else "",caller.f_code.co_name if caller else "")
        calls[k]+=1
    oldprof=sys.getprofile();pr.trace_pin=capture_pin;sys.setprofile(profile)
    try:groups,values,trace=pr.capture(root,z,r6)
    finally:sys.setprofile(oldprof);pr.trace_pin=pin
    need(trace==prior["training"]["trace"] and pin(whole)==trace["trace_sha256"]
        and len(whole)==3125 and len(values)==428,"historical_exact_trace")
    # Exact key equality (never digest-only), natural captured order, no reconstructed live chronology.
    stack=[];dist=collections.Counter()
    for site,key in whole:
        v=values[key][0]
        if (type(v) in (str,int,float,bool,type(None)) and (type(v) is not str or len(v)<128)) or len(key)<128:continue
        if key not in stack:dist["cold"]+=1
        else:
            d=stack.index(key);stack.pop(d)
            dist["0-31" if d<32 else "32-127" if d<128 else "128-255" if d<256 else "256-447" if d<448 else "448+"]=dist["0-31" if d<32 else "32-127" if d<128 else "128-255" if d<256 else "256-447" if d<448 else "448+"]+1
        stack.insert(0,key)
    reports={}
    for cap in (128,256,448):
        r8.CAP=44*1024*1024;r8.ENTRIES=cap
        memo=r8.Shared(r6,128)
        for site,key in whole:
            v,expected=values[key]
            need(memo.encode(site,v)==expected,"pressure_exact_output")
        reports[str(cap)]=memo.report()
    return dict(trace_sha256=trace["trace_sha256"],events=len(whole),keys=len(values),
        call_edges=[list(k)+[n] for k,n in sorted(calls.items())],
        exact_key_stack_distance=dict(dist),pressure=reports,
        reduced_capacity_stress_is_synthetic=True,actual_native_chronology=False)

def timed(pr,root,ba,co,a,keys,arm,heap=False):
    # Cold original Shared for each arm, no installed live Native parser/restore memo.
    r6=pr.load(root/pr.R6_PATH,pr.R6_BLOB,"r24_timed_r6")
    r8=pr.helper(pr.R8_FILE,pr.R8_BLOB);r8.CAP=44*1024*1024
    r8.ENTRIES=448 if arm=="control" else 384
    original=(ba.seal,co.seal)
    gc.collect()
    if heap:tracemalloc.start()
    start=time.process_time_ns()
    memo=r8.Shared(r6,128)
    ba.seal=lambda v:memo.encode(BA,v).encode()
    co.seal=lambda v:memo.encode(CO,v).encode()
    try:
        if arm=="control":xs=reference(a,keys);report=None
        else:xs,report=candidate(ba,co,a,keys)
        shared=memo.report()
    finally:
        ba.seal,co.seal=original
        del memo
    elapsed=time.process_time_ns()-start
    peak=tracemalloc.get_traced_memory()[1] if heap else None
    if heap:tracemalloc.stop()
    need(elapsed>0,"timer")
    return xs,dict(cpu_ns=elapsed,shared=shared,dependency=report,python_traced_peak_bytes=peak)

def measure(root,z,repo,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    need(git(root,"rev-parse","HEAD").decode().strip()==ROOT and git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"root")
    need(read(out/"prior-audit.json")["status"]=="R23_NO_CHANGE_REDERIVED","prior")
    pr=old();prior=read(repo/REL/"result.json")
    trace=observe_trace(pr,root,z,prior) if phase=="train" else None
    plan=read(out/"frozen.json") if phase=="heldout" else None
    if plan is not None:need(plan==derive(out) and plan["selected"],"frozen_admission")
    ba=load(root/BA,BP,"r24_bound");co=load(root/CO,CP,"r24_codec")
    with tempfile.TemporaryDirectory(prefix="r24_actual_archive_") as t:
        directory=Path(t)
        with zipcheck(z,ORIG,12) as ar:
            need(set(ar.namelist())==set(ba.MEMBERS),"original_domain")
            for n in ar.namelist():
                b=ar.read(n);need(sha(b)==ba.MEMBERS[n],"member:"+n);(directory/n).write_bytes(b)
        a=ba.Archive(directory,co)
        inv=a.inventory();need(len(inv)==25,"root_domain")
        labels=sorted({k.split("/")[0] for k in inv});need(len(labels)==7,"label_domain")
        train=[k for k in sorted(inv) if k.split("/")[0] in labels[:3]]
        held=[k for k in sorted(inv) if k.split("/")[0] in labels[3:]]
        need(set(train).isdisjoint(held) and len(train)+len(held)==25,"cohorts")
        keys=train if phase=="train" else held
        expected=reference(a,keys);need(all(sha(v)==inv[k]["sha256"] for k,v in expected.items()),"root_bytes")
        f=faults(ba,co,a,keys);rows=[];memory=[]
        for order in ORDERS:
            seq=keys if order=="observed" else keys[::-1]
            for i in range(ROUNDS):
                arms=("control","candidate") if i%2==0 else ("candidate","control")
                reports={}
                for arm in arms:
                    xs,r=timed(pr,root,ba,co,a,seq,arm)
                    need(xs==expected,"from_scratch_bytes");reports[arm]=r
                rows.append(dict(order=order,round=i,arms=list(arms),reports=reports))
            for arm in ("control","candidate"):
                xs,r=timed(pr,root,ba,co,a,seq,arm,heap=True)
                need(xs==expected,"memory_probe_exact");memory.append(dict(order=order,arm=arm,report=r))
    put(out/(phase+"-"+mode+".json"),dict(status="PASS",mode=mode,phase=phase,keys=keys,
        train_keys=train,heldout_keys=held,trace=trace,rows=rows,memory=memory,faults=f,
        source_blob=blob(HERE.read_bytes()),root=ROOT,tree=TREE,
        frozen_sha256=sha((out/"frozen.json").read_bytes()) if plan else None,
        cold_archived_restore_batch_only=True,live_parse_restore_memos_not_installed=True,
        no_new_persistent_native_cache=True,shared_subnodes_across_cohorts_possible=True,**FLAGS))

def summarize(out,phase):
    reports={m:read(out/(phase+"-"+m+".json")) for m in MODES}
    a,b=reports.values();need(a["keys"]==b["keys"] and a["train_keys"]==b["train_keys"]
        and a["heldout_keys"]==b["heldout_keys"] and a["trace"]==b["trace"],"two_mode_scope")
    stats={}
    for mode,r in reports.items():
        need(r["source_blob"]==blob(HERE.read_bytes()) and r["phase"]==phase and r["root"]==ROOT and r["tree"]==TREE,"report_bind")
        for order in ORDERS:
            rs=[x for x in r["rows"] if x["order"]==order]
            need(len(rs)==ROUNDS and [x["round"] for x in rs]==list(range(ROUNDS)),"paired")
            ctrl=statistics.median(x["reports"]["control"]["cpu_ns"] for x in rs)
            cand=statistics.median(x["reports"]["candidate"]["cpu_ns"] for x in rs)
            dep=[x["reports"]["candidate"]["dependency"] for x in rs]
            mem=[x["report"]["python_traced_peak_bytes"] for x in r["memory"] if x["order"]==order and x["arm"]=="candidate"]
            need(len(mem)==1 and all(d["roots"]==len(r["keys"]) and d["node_entries"]<=NODE_LIMIT
                and d["accounted_node_payload_bytes"]<=PAYLOAD_CAP for d in dep),"node_bounds")
            stats[mode+"-"+order]=dict(control_cpu_ns=ctrl,candidate_cpu_ns=cand,gain=1-cand/ctrl,
                pass_margin=cand*100<=95*ctrl,python_heap_probe_bytes=mem[0],python_heap_probe_pass=mem[0]<=TRACE_HEAP_CAP,
                node_reuses=sum(d["local_node_reuses"] for d in dep),node_hash_checks=sum(d["object_hash_checks"] for d in dep))
    return reports,stats
def derive(out):
    reports,stats=summarize(out,"train")
    ok=all(v["pass_margin"] and v["python_heap_probe_pass"] and v["node_reuses"]>0 for v in stats.values())
    model=old().helper("r66_r17_r15_active_experiment_model.py","180d848f60aa26ac81f1ffda6cd7d06e597a856f")
    prior=[.5,.5];likelihood=[[.2,.8],[.8,.2]]
    post,mass=model.bayes_update(prior,[v[int(ok)] for v in likelihood])
    return dict(status="PROVISIONAL" if ok else "NO_CHANGE",selected="REVIEW_DEMAND_DAG" if ok else None,
        stats=stats,training_sha256={m:sha((out/("train-"+m+".json")).read_bytes()) for m in MODES},
        active_experiment=dict(prior=prior,declared_likelihood=likelihood,posterior=list(post),predictive_mass=mass,
            information=model.information_metrics(post,likelihood,[.5,.5]),
            one_conjunctive_observation=True,likelihood_empirically_calibrated=False,active_now=False,future_only=True),**FLAGS)
def finish(out):
    p=read(out/"frozen.json");need(p==derive(out),"frozen_exact")
    stats=None;ok=False
    if p["selected"]:
        reports,stats=summarize(out,"heldout")
        need(all(v["frozen_sha256"]==sha((out/"frozen.json").read_bytes()) for v in reports.values()),"heldout_pin")
        ok=all(v["pass_margin"] and v["python_heap_probe_pass"] and v["node_reuses"]>0 for v in stats.values())
    else:need(not any((out/("heldout-"+m+".json")).exists() for m in MODES),"no_change_no_heldout")
    put(out/"result.json",dict(status="R24_SCOPED_PARENT_DEMAND_DIAGNOSTIC_COMPLETE",
        training=p,heldout=stats,next_trial_candidate="REVIEW_COLD_ARCHIVE_DEMAND_DAG_ONLY" if ok else "NO_CHANGE",
        R21_R22_R23_NO_CHANGE_preserved=True,actual_native_reuse_distance="NO_DATA",
        actual_native_resident_resource_certified=False,full_native_performance_certified=False,**FLAGS))
if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif cmd in ("train","heldout"):measure(*(Path(x).resolve() for x in sys.argv[2:6]),sys.argv[6],cmd)
    elif cmd=="freeze":
        p=Path(sys.argv[2]).resolve();put(p/"frozen.json",derive(p))
    elif cmd=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
