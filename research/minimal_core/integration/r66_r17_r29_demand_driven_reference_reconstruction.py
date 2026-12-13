"""R66 R17 R29 R1: demand-driven exact byte reference reconstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research only; no new execution authority, no production installation.
"""
import collections, copy, hashlib, json, os, statistics, subprocess, sys, threading, time, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
PARENT="97d0a946ff5234e47693e96c6386b6f7fac57125"
PTREE="3a106b3ab0886ad91869316a3187519ecbb6d361"
TESTED="b6e2cecf8230359a2609f7fb34b521382f53283a"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r28-native-parent-callsite-49087069440-1"
R28="r66_r17_r28_native_parent_callsite_observation.py"
R28_BLOB="1141f96a84f4b91e913ef8eadec285b4ea719cc8"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
ZIP="21a48b8ae13c320ee57c1b4a75a36247fa5b46f6fb129664db62f7aa44fb8f27"
RECEIPT="8a0cfc047681a6a83807393f09870ed15ee9cf65"
CAP=4*1024*1024
ENTRIES=32
MODES=("normal","optimized")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
 current_main_certified=False,independent_runner_certified=False,
 native_whole_cycle_executed=False,performance_certified=False,
 current_reads_skipped=False,qualification_results_cached=False,active_now=False,future_only=True)
def need(ok,reason):
    if not ok:raise ValueError("R29:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,x):return git(p,"rev-parse",x).decode().strip()
def read(p):return json.loads(p.read_bytes())
def put(p,v):
    with p.open("xb") as f:
        f.write((json.dumps(v,**KW)+"\n").encode());f.flush();os.fsync(f.fileno())
def r28_at():
    import importlib.util
    p=HERE.with_name(R28);need(blob(p.read_bytes())==R28_BLOB,"R28_source")
    s=importlib.util.spec_from_file_location("r29_pinned_r28",p);m=importlib.util.module_from_spec(s)
    sys.modules[s.name]=m;s.loader.exec_module(m);return m
def tree_id(files):
    dirs={};items=[]
    for name,(mode,data) in files.items():
        first,sep,rest=name.partition("/")
        if sep:dirs.setdefault(first,{})[rest]=(mode,data)
        else:items.append((first.encode(),mode.encode(),blob(data)))
    for n,children in dirs.items():items.append((n.encode(),b"40000",tree_id(children)))
    items.sort(key=lambda a:a[0]+(b"/" if a[1]==b"40000" else b""))
    b=b"".join(m+b" "+n+b"\0"+bytes.fromhex(h) for n,m,h in items)
    return hashlib.sha1(b"tree "+str(len(b)).encode()+b"\0"+b).hexdigest()
def audit(repo,archive,out):
    need(rev(repo,PARENT+"^{tree}")==PTREE and rev(repo,PARENT+"^")==TESTED,"parent")
    need(sha(archive.read_bytes())==ZIP,"R28_ZIP")
    original={}
    for row in git(repo,"ls-tree","-r","-z",PARENT,"--",E).split(b"\0"):
        if not row:continue
        m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split()
        name=n.decode();need(kind=="blob" and mode in ("100644","100755") and name.startswith(E+"/"),"git_domain")
        name=name[len(E)+1:];data=git(repo,"cat-file","blob",oid)
        need(blob(data)==oid and name not in original,"git_blob");original[name]=(mode,data)
    need(len(original)==230,"git_member_count")
    receipt=original["receipt.json"][1];q=json.loads(receipt)
    need(blob(receipt)==RECEIPT and q["status"]=="R28_DIAGNOSTIC_COMPLETE" and q["tested_head"]==TESTED
         and q["observed_main"]==MAIN and q["fixed_execution_root"]==ROOT and q["fixed_execution_tree"]==TREE
         and all(v=="success" for v in q["steps"].values()) and q["result"]==json.loads(original["result.json"][1])
         and set(q["files"])==set(original)-{"receipt.json"},"receipt")
    need(blob(original["result.json"][1])=="f9a5db51378a38056c6e62a20fd6fbd8475d2918","result_blob")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==212 and z.testzip() is None,"R28_zip_domain")
        need(set(names)<=set(original),"extra_zip")
        for name in names:need(z.read(name)==original[name][1],"zip_bytes:"+name)
        absent=set(original)-set(names)
        need(len(absent)==18 and all(Path(n).name in (".native-v022.lock",".native-segment-v022-r35.lock")
             and original[n][1]==b"" for n in absent),"hidden_empty_locks")
    need(all(sha(original[n][1])==pin for n,pin in q["files"].items()),"receipt_all_bytes")
    trees={}
    for mode,expected in (("normal","9511b471996b025582621e06f4c0fe1dd7f63cde"),
                          ("optimized","1f1f72dda89e86461af3f6389b916b98c7b75a7e")):
        fs={n[len(mode)+1:]:v for n,v in original.items() if n.startswith(mode+"/")}
        trees[mode]=tree_id(fs)
        need(trees[mode]==expected==rev(repo,PARENT+":"+E+"/"+mode),"mode_tree")
        report=json.loads(fs["worker-report.json"][1])
        rows=[v for v in report["caller_observation"]["rows"] if v["caller"]==CODEC and v["function"].endswith(".decode")]
        need(len(rows)==1 and rows[0]["calls"]==89069 and rows[0]["misses"]==65171
             and report["shared"]["misses"]==69418 and report["caller_observation"]["calls"]==682991,"R28_counts")
    with (out/"prior-audit.json").open("xb") as f:f.write(original["prior-audit.json"][1])
    put(out/"r28-audit.json",dict(status="PASS",zip_members=212,git_members=230,hidden_empty_locks=sorted(absent),
         zip_sha256=ZIP,receipt_blob=RECEIPT,mode_trees=trees,all_bytes_exact=True,**FLAGS))
class Unsupported(ValueError):pass
class Fragment:
    __slots__=("raw",)
    def __init__(self,raw):self.raw=raw
class Direct:
    """One invocation: current dependency objects read, exact canonical bytes
    assembled, every original first-reference digest and root digest checked.
    No cross-invocation verified-object cache. Unsupported domain -> original."""
    def __init__(self,mi):
        self.mi=mi;self.original=mi.unpack;self.encoder=json.JSONEncoder(**KW)
        self.encoder_type=json.JSONEncoder;self.c_encoder=json.encoder.c_make_encoder
        self.owner=(os.getpid(),threading.get_ident());self.marker=mi.MARK
        self.guards=tuple((k,getattr(mi,k)) for k in ("need","h","render","seal","Missing","Conflict"))
        self.stats=collections.Counter()
    def active(self):
        return ((os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1
            and self.mi.MARK==self.marker and json.JSONEncoder is self.encoder_type
            and json.encoder.c_make_encoder is self.c_encoder
            and all(getattr(self.mi,k) is v for k,v in self.guards))
    def reconstruct(self,p,key,expected):
        mi=self.mi;mark=self.marker
        if type(p) is not dict or type(key) is not str or type(expected) is not str:raise Unsupported()
        roots=p["roots"];objects=p["objects"]
        if type(roots) is not dict or type(objects) is not dict or p["version"]!="r23_exact_memory_image_v1":raise Unsupported()
        root=roots[key]
        if type(root) is not dict or root["sha256"]!=expected:raise Unsupported()
        kind=root["kind"];template=root["template"]
        if type(kind) is not str or kind not in ("json","jsonl"):raise Unsupported()
        cache={};stack=set();accounted=0
        def as_bytes(x):
            return x.raw if type(x) is Fragment else self.encoder.encode(x).encode()
        def visit(x):
            nonlocal accounted
            t=type(x)
            if t is dict:
                if mark in x:
                    if len(x)!=1 or type(x[mark]) is not str:raise Unsupported()
                    ref=x[mark]
                    if ref in cache:
                        self.stats["local_hits"]+=1
                        return cache[ref]
                    if ref in stack or ref not in objects:raise Unsupported()
                    stack.add(ref)
                    b=as_bytes(visit(objects[ref]))
                    stack.remove(ref)
                    if mi.h(b)!=ref:raise Unsupported()
                    self.stats["verified_refs"]+=1
                    cost=sys.getsizeof(b)+sys.getsizeof(ref)+256
                    if len(cache)>=ENTRIES or accounted+cost>CAP:raise Unsupported()
                    accounted+=cost
                    self.stats["peak_local_bytes"]=max(self.stats["peak_local_bytes"],accounted)
                    self.stats["peak_local_entries"]=max(self.stats["peak_local_entries"],len(cache)+1)
                    f=Fragment(b);cache[ref]=f;return f
                parts=[]
                for k,v in x.items():
                    if type(k) is not str:raise Unsupported()
                    parts.append((k,visit(v)))
                if not any(type(v) is Fragment for _,v in parts):return x
                return Fragment(b"{"+b",".join(self.encoder.encode(k).encode()+b":"+as_bytes(v)
                                                for k,v in sorted(parts,key=lambda z:z[0]))+b"}")
            if t is list:
                parts=[visit(v) for v in x]
                if not any(type(v) is Fragment for v in parts):return x
                return Fragment(b"["+b",".join(as_bytes(v) for v in parts)+b"]")
            if t in (str,int,float,bool,type(None)):return x
            raise Unsupported()
        if kind=="json":b=as_bytes(visit(template))+b"\n"
        else:
            if type(template) is not list:raise Unsupported()
            b=b"".join(as_bytes(visit(v))+b"\n" for v in template)
        if mi.h(b)!=expected:raise Unsupported()
        return b
    def __call__(self,p,key,expected):
        self.stats["calls"]+=1
        if not self.active():
            self.stats["guard_fallbacks"]+=1;return self.original(p,key,expected)
        try:b=self.reconstruct(p,key,expected)
        except (ValueError,KeyError,TypeError,IndexError,OverflowError,RecursionError,UnicodeError):
            self.stats["domain_fallbacks"]+=1
            return self.original(p,key,expected)
        self.stats["direct"]+=1
        if self.stats["direct"]==1 or self.stats["direct"]%256==0:
            need(self.original(p,key,expected)==b,"direct_original_mismatch")
            self.stats["original_rechecks"]+=1
        return b
class Trace:
    """Bounded exact *immediate template + expanded output* opportunities.
    Not full transitive input equality, never used for authority or cache reuse.
    Trace is excluded from speed comparisons. No key bytes in saved report."""
    def __init__(self):
        self.keys=collections.OrderedDict();self.bytes=0;self.n=0;self.invocations=0
        self.active_id=None;self.stats=collections.Counter();self.dist=collections.Counter()
    def wrap(self,fn):
        def run(*a,**kw):
            old=self.active_id;self.invocations+=1;self.active_id=self.invocations
            try:return fn(*a,**kw)
            finally:self.active_id=old
        return run
    def observe(self,caller,memo,result):
        self.n+=1
        loc=caller.f_locals;ref=loc.get("ref");p=loc.get("p")
        if self.active_id is None or type(ref) is not str or type(p) is not dict:
            self.stats["unbound"]+=1;return
        expanded=result.encode()
        if sha(expanded)!=ref:self.stats["invalid"]+=1;return
        try:k0=memo.r6.fast_key(p["objects"][ref])
        except (KeyError,TypeError,ValueError,OverflowError,RecursionError):
            self.stats["unsupported"]+=1;return
        k=(ref,k0,expanded);cost=sum(sys.getsizeof(x) for x in k)+256
        self.stats["valid"]+=1
        self.stats["template_bytes"]+=len(k0);self.stats["expanded_bytes"]+=len(expanded)
        if cost>CAP:self.stats["too_large"]+=1;return
        old=self.keys.pop(k,None)
        if old is not None:
            idx,inv,n=old;self.bytes-=n;delta=self.n-idx
            self.stats["same_unpack" if inv==self.active_id else "different_unpack"]+=1
            self.dist["1-8" if delta<=8 else "9-32" if delta<=32 else "33-128" if delta<=128 else "129+"]+=1
        while self.keys and (len(self.keys)>=ENTRIES or self.bytes+cost>CAP):
            _,(_,_,n)=self.keys.popitem(last=False);self.bytes-=n;self.stats["evicted"]+=1
        self.keys[k]=(self.n,self.active_id,cost);self.bytes+=cost
        self.stats["peak_bytes"]=max(self.stats["peak_bytes"],self.bytes)
        self.stats["peak_entries"]=max(self.stats["peak_entries"],len(self.keys))
    def report(self):
        return dict(invocations=self.invocations,reference_events=self.n,stats=dict(self.stats),
                    event_gap=dict(self.dist),full_image_identity="NO_DATA",transitive_input_equality="NO_DATA",
                    exact_immediate_template_and_expanded_bytes=True,retained_key_bytes_in_evidence=False)
def selftest(root,out):
    r28=r28_at();mi=r28.load(root/CODEC,CODEC_BLOB,"r29_test_codec");c=Direct(mi)
    v={"unicode":"空🌿","typed":[True,1,1.0,-0.0,None],"text":"a"*1024}
    ref=mi.h(mi.seal(v));mark=mi.MARK;inner={"nested":{mark:ref},"a":1};inner_ref=mi.h(mi.seal({"nested":v,"a":1}))
    template={"z":{mark:inner_ref},"a":[{mark:ref},{mark:ref}]}
    data={"z":{"nested":v,"a":1},"a":[v,v]};raw=mi.render(data,"json");pin=mi.h(raw)
    p=dict(version="r23_exact_memory_image_v1",roots={"root":dict(kind="json",sha256=pin,template=template)},
           objects={ref:v,inner_ref:inner})
    def outcome(fn,args):
        try:return ("ok",fn(*args))
        except Exception as e:return (type(e).__name__,str(e))
    ok=0;faults=0
    def compare(x,k,h):
        nonlocal ok,faults
        a=outcome(mi.unpack,(x,k,h));b=outcome(c,(x,k,h));need(a==b,"differential")
        if a[0]=="ok":ok+=1
        else:faults+=1
    compare(p,"root",pin)
    for i in range(3):compare(copy.deepcopy(p),"root",pin)
    q=copy.deepcopy(p);q["objects"][ref]["text"]="changed";compare(q,"root",pin)
    q=copy.deepcopy(p);del q["objects"][ref];compare(q,"root",pin)
    q=copy.deepcopy(p);q["objects"][ref]={mark:ref};compare(q,"root",pin)
    q=copy.deepcopy(p);q["roots"]["root"]["template"]={mark:ref,"extra":0};compare(q,"root",pin)
    compare(p,"missing",pin);compare(p,"root","0"*64)
    q=copy.deepcopy(p);q["version"]="wrong";compare(q,"root",pin)
    q=copy.deepcopy(p);q["objects"][ref]["typed"][1]=False;compare(q,"root",pin)
    q=copy.deepcopy(p);q["roots"]["root"]["template"]=[{mark:ref},{mark:inner_ref}]
    rb=mi.render([v,{"nested":v,"a":1}],"jsonl");hp=mi.h(rb)
    q["roots"]["root"].update(kind="jsonl",sha256=hp);compare(q,"root",hp)
    compare(p,"root",pin)
    need(ok==6 and faults==8 and c.stats["direct"]>=6 and c.stats["local_hits"]>0
         and c.stats["peak_local_bytes"]<=CAP and c.stats["peak_local_entries"]<=ENTRIES,"tests")
    put(out,dict(valid=ok,faults=faults,mutation_isolated=True,stats=dict(c.stats),**FLAGS))
def worker(root,out,mode,trial):
    r28=r28_at();original_load=r28.load;trace=Trace() if trial=="trace" else None
    state={};reserved={}
    def loader(p,pin,name):
        m=original_load(p,pin,name)
        if name=="r28_r23" and trial!="control":
            old=m.helper
            def helper(n,b):
                x=old(n,b)
                if n==m.R8_FILE:
                    old_shared=x.Shared
                    def shared(*a,**kw):
                        need((x.CAP,x.ENTRIES)==(44*1024*1024,448),"shared_original_reserve")
                        x.CAP-=CAP;x.ENTRIES-=ENTRIES
                        need(x.CAP+CAP+8*1024*1024+8*1024*1024+4*1024*1024==64*1024*1024
                             and x.ENTRIES+ENTRIES+16+16+32==512,"combined_reserve")
                        reserved.update(bytes=x.CAP,entries=x.ENTRIES)
                        return old_shared(*a,**kw)
                    x.Shared=shared
                return x
            m.helper=helper
        if name=="r28_r10":
            orig=m.memory_at
            def memory_at(rt):
                memory=orig(rt);mi=memory.mi
                need(Path(mi.__file__).resolve()==root/CODEC and blob(Path(mi.__file__).read_bytes())==CODEC_BLOB,"codec_binding")
                state["mi"]=mi;state["original"]=mi.unpack
                if trial=="candidate":
                    state["direct"]=Direct(mi);mi.unpack=state["direct"]
                elif trace is not None:mi.unpack=trace.wrap(mi.unpack)
                return memory
            m.memory_at=memory_at
        return m
    r28.load=loader
    if trace is not None:
        orig=r28.Observer.dispatch
        def dispatch(self,site,caller,memo,v):
            result=orig(self,site,caller,memo,v)
            if site==CODEC and caller.f_code.co_name=="decode":trace.observe(caller,memo,result)
            return result
        r28.Observer.dispatch=dispatch
    try:r28.worker(root,out,mode)
    finally:
        if "mi" in state:state["mi"].unpack=state["original"]
    need("mi" in state,"actual_codec")
    if trial=="candidate":
        st=dict(state["direct"].stats)
        need(st.get("direct",0)>0 and st.get("original_rechecks",0)>0 and st.get("verified_refs",0)>0
             and st["peak_local_bytes"]<=CAP and st["peak_local_entries"]<=ENTRIES,"candidate_not_exercised")
    elif trace is not None:
        st=trace.report();need(st["invocations"]>0 and st["stats"].get("valid",0)>0,"trace_not_exercised")
        trace.keys.clear()
    else:st={}
    report=read(out/"worker-report.json")["shared"]
    need(report["peak_accounted_cache_bytes"]<=reserved.get("bytes",44*1024*1024)
         and report["entries"]<=reserved.get("entries",448),"shared_reserve")
    if trial!="control":need(reserved==dict(bytes=40*1024*1024,entries=416),"actual_reserve")
    put(out/"r29-worker.json",dict(trial=trial,mode=mode,stats=st,shared_reservation=reserved,
         original_R36_oracle=True,trace_excluded_from_comparison=trial=="trace",**FLAGS))
def meter(root,out,mode,trial,uid,gid,home,py):
    r28=r28_at();m=r28.load(root/D/"r37_whole_worker_observation.py","7fcfc2cc20f27376f0feb7fff7b12341ff511351","r29_meter")
    need(os.geteuid()==0 and mode in MODES and trial in ("trace","control","candidate"),"meter_scope")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,trial]
    start=time.process_time_ns();v=m.observation(uid,gid,argv,str(root),home,dict(cpu_usec=175000000,wall_ns=240000000000))
    monitor=(time.process_time_ns()-start+999)//1000
    v.update(mode=mode,trial=trial,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY"
         and monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000,"resource_or_worker")
def semantic(d):
    return {p.relative_to(d).as_posix():sha(p.read_bytes()) for p in d.rglob("*")
            if p.is_file() and p.name!="resource-measurements.json"}
def finish(out):
    tests={m:read(out/("selftest-"+m+".json")) for m in MODES}
    trace=read(out/"trace/normal/r29-worker.json")
    need(trace["trial"]=="trace" and trace["stats"]["reference_events"]>0,"trace")
    pairs={}
    for mode in MODES:
        rows=[]
        for k in ("pair1","pair2"):
            record={}
            for trial in ("control","candidate"):
                d=out/(k+"-"+trial)/mode
                r=read(d/"r29-worker.json");m=read(d/"meter.json");w=read(d/"worker-report.json")
                need(r["mode"]==mode and r["trial"]==trial and r["original_R36_oracle"] is True and w["status"]=="PASS"
                     and m["refusal"] is None and m["drained"] is True,"trial")
                record[trial]=dict(cpu_usec=m["total_observed_cpu_usec"],stats=r["stats"],shared=w["shared"],
                    semantics=semantic(d/("live-"+mode)))
            a,b=record["control"],record["candidate"]
            need(a["semantics"]==b["semantics"] and "independent-result.json" in a["semantics"],"semantic_difference:"+mode+":"+k)
            a["semantic_sha256"]=b["semantic_sha256"]=sha(json.dumps(a.pop("semantics"),**KW).encode());b.pop("semantics")
            rows.append(dict(**record,gain=1-b["cpu_usec"]/a["cpu_usec"],
                             pass_margin=b["cpu_usec"]*100<=a["cpu_usec"]*95))
        pairs[mode]=rows
    ok=all(r["pass_margin"] for rs in pairs.values() for r in rs)
    put(out/"result.json",dict(status="R29_DIAGNOSTIC_COMPLETE",tests=tests,trace=trace["stats"],pairs=pairs,
        next_trial_candidate="direct_fragment" if ok else "NO_CHANGE",all_paired_semantic_bytes_equal=True,
        retained_original_oracle=True,prior_nonadoptions_preserved=True,
        cross_unpack_verified_result_reuse=False,adoption=False,**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="stage":r28_at().stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="selftest":selftest(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="worker":worker(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),*sys.argv[4:])
    elif op=="meter":meter(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],sys.argv[5],
                            int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
