"""R66 R17 R30 R2: exact input-bound root demand memo and caller attribution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research only. No persistent result, current authority, or original source edit.
"""
import collections, copy, hashlib, json, os, pickle, sys, threading, time, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
PARENT="3b6662d1ae7f005582734e4b141d59ec49e90f67"
PTREE="4c7f8b6213aa312c7f92d7706ff0b6688eda1964"
TESTED="04f952cc269883b47ec856761e2a8b865c22c689"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r29-reference-reconstruction-49103126948-1"
R29="r66_r17_r29_demand_driven_reference_reconstruction.py"
R29_BLOB="6d8787f063b66dd88d66a24a06e62ad0ad1ed07f"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
R6=D+"r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
ZIP="f7e68094e1dc7629546fa378b3771258c9219c6c46a144f1098684577d00c24c"
RECEIPT="9fba1cb2a5e7ecfc972fdb4624f5eca0dfa87ebb"
CAP=8*1024*1024
ENTRIES=64
MODES=("normal","optimized")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_main_certified=False,
 independent_runner_certified=False,native_whole_cycle_executed=False,performance_certified=False,
 current_reads_skipped=False,qualification_results_cached=False,active_now=False,future_only=True)
def need(ok,reason):
    if not ok:raise ValueError("R30:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def prior():
    import importlib.util
    p=HERE.with_name(R29);need(blob(p.read_bytes())==R29_BLOB,"R29_source")
    s=importlib.util.spec_from_file_location("r30_pinned_r29",p);m=importlib.util.module_from_spec(s)
    sys.modules[s.name]=m;s.loader.exec_module(m);return m
def audit(repo,archive,out):
    p=prior();need(p.rev(repo,PARENT+"^{tree}")==PTREE and p.rev(repo,PARENT+"^")==TESTED,"parent")
    need(sha(archive.read_bytes())==ZIP,"zip")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==1031 and z.testzip() is None,"zip_domain")
        r=z.read("receipt.json");q=json.loads(r);result=json.loads(z.read("result.json"))
        need(blob(r)==RECEIPT and blob(z.read("result.json"))=="7f8175e2b861253f3d1022a1591bd839bc99c123"
             and q["status"]=="R29_DIAGNOSTIC_COMPLETE" and q["tested_head"]==TESTED and q["observed_main"]==MAIN
             and q["fixed_execution_root"]==ROOT and q["fixed_execution_tree"]==TREE and q["result"]==result
             and set(q["files"])==set(names)-{"receipt.json"} and all(v=="success" for v in q["steps"].values()),"receipt")
        need(result["next_trial_candidate"]=="NO_CHANGE" and result["adoption"] is False
             and result["all_paired_semantic_bytes_equal"] is True,"R29_nonadoption")
        for mode in MODES:
            for row in result["pairs"][mode]:
                a,b=row["control"],row["candidate"]
                need(row["gain"]==1-b["cpu_usec"]/a["cpu_usec"] and row["pass_margin"] is False
                     and a["semantic_sha256"]==b["semantic_sha256"],"R29_pair")
        need(result["trace"]["stats"]["valid"]==88440 and result["trace"]["stats"]["different_unpack"]==780
             and result["trace"]["transitive_input_equality"]=="NO_DATA","R29_trace_scope")
        fs={}
        for row in p.git(repo,"ls-tree","-r","-z",PARENT,"--",E).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(n.startswith(E+"/") and kind=="blob","git_domain")
            name=n[len(E)+1:];need(name not in fs and name in names,"git_names")
            b=z.read(name);need(blob(b)==oid and p.git(repo,"cat-file","blob",oid)==b
                                  and (name=="receipt.json" or sha(b)==q["files"][name]),"exact:"+name)
            fs[name]=(mode,b)
        need(set(fs)==set(names),"full_git_domain")
        need(sum(any(x.startswith(".") for x in n.split("/")) for n in names)==81,"hidden_domain")
        t=p.tree_id(fs);need(t==p.rev(repo,PARENT+":"+E),"git_subtree")
        (out/"prior-audit.json").write_bytes(z.read("prior-audit.json"))
    p.put(out/"r29-audit.json",dict(status="PASS",members=1031,hidden=81,subtree=t,receipt_blob=RECEIPT,zip_sha256=ZIP,
       R29_NO_CHANGE_preserved=True,all_git_zip_bytes_equal=True,**FLAGS))
class GroupMemo:
    """A group is keyed by complete typed image bytes, not object identity or
    an image/root digest. Each result is indexed by exact root key and pin.
    A process-local diagnostic; no permission or mutable object is cached."""
    def __init__(self,codec,r6,trial,root):
        self.codec=codec;self.original=codec.unpack;self.r6=r6;self.trial=trial;self.root=str(root)+"/"
        self.owner=(os.getpid(),threading.get_ident());self.marker=codec.MARK;self.dispatch=None
        self.guards=tuple((n,getattr(codec,n)) for n in ("need","h","seal","render","Missing","Conflict"))
        self.groups=collections.OrderedDict();self.used=0;self.entries=0
        self.stats=collections.Counter();self.origins={}
    def active(self):
        c=self.codec
        state=(json.loads,json.dumps,json.JSONEncoder,json.encoder.c_make_encoder)
        if self.dispatch is None:self.dispatch=state
        return ((os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1 and state==self.dispatch
                and c.MARK==self.marker and all(getattr(c,n) is v for n,v in self.guards))
    def forget(self):
        _,g=self.groups.popitem(last=False);self.used-=g[0];self.entries-=1+len(g[1]);self.stats["group_evictions"]+=1
    def measure_original(self,p,k,h):
        t=time.process_time_ns()
        try:return self.original(p,k,h)
        finally:self.stats["original_cpu_ns"]+=time.process_time_ns()-t
    def exact_key(self,p):
        t=time.process_time_ns()
        try:return self.r6.fast_key(p)
        finally:self.stats["key_cpu_ns"]+=time.process_time_ns()-t
    def run(self,p,k,h):
        if self.trial=="control":return self.measure_original(p,k,h)
        if not self.active() or type(p) is not dict or type(k) is not str or type(h) is not str:
            self.stats["bypasses"]+=1;return self.measure_original(p,k,h)
        try:key=self.exact_key(p)
        except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
            self.stats["unsupported"]+=1;return self.measure_original(p,k,h)
        self.stats["key_bytes"]+=len(key)
        gcost=sys.getsizeof(key)+512
        if gcost>=CAP:
            self.stats["oversize"]+=1;return self.measure_original(p,k,h)
        query=(k,h);group=self.groups.get(key)
        if group is not None:
            self.stats["image_hits"]+=1
            self.groups.move_to_end(key)
            if query in group[1]:
                b=group[1][query]
                need(self.codec.h(b)==h,"hit_root_digest")
                self.stats["root_hits"]+=1
                if self.stats["root_hits"]==1 or self.stats["root_hits"]%128==0:
                    need(self.measure_original(p,k,h)==b,"periodic_original")
                    self.stats["original_rechecks"]+=1
                return b
        self.stats["root_misses"]+=1
        b=self.measure_original(p,k,h)
        need(type(b) is bytes and self.codec.h(b)==h and self.exact_key(p)==key,"exact_miss")
        rcost=sys.getsizeof(b)+sys.getsizeof(k)+sys.getsizeof(h)+384
        if gcost+rcost>CAP:
            self.stats["oversize_result"]+=1;return b
        while self.groups:
            group=self.groups.get(key);add=rcost+(gcost if group is None else 0)
            inc=1+(group is None)
            if self.used+add<=CAP and self.entries+inc<=ENTRIES:break
            self.forget()
        group=self.groups.get(key)
        if group is None:
            group=[gcost,{}];self.groups[key]=group;self.entries+=1;self.used+=gcost
        need(query not in group[1],"duplicate_root")
        group[1][query]=b;group[0]+=rcost;self.used+=rcost;self.entries+=1;self.groups.move_to_end(key)
        need(self.used<=CAP and self.entries<=ENTRIES,"budget")
        self.stats["peak_bytes"]=max(self.stats["peak_bytes"],self.used)
        self.stats["peak_entries"]=max(self.stats["peak_entries"],self.entries)
        return b
    def __call__(self,p,k,h):
        f=sys._getframe(1);c=f.f_code
        site=c.co_filename;site=site[len(self.root):] if site.startswith(self.root) else "external:"+Path(site).name
        label=(site,c.co_qualname,c.co_firstlineno)
        if label not in self.origins and len(self.origins)>=128:label=("OVERFLOW","NO_DATA",0)
        row=self.origins.setdefault(label,[0,0,0,0,0]);row[0]+=1
        self.stats["calls"]+=1
        a=self.stats["root_hits"];start=time.process_time_ns()
        try:
            b=self.run(p,k,h);row[3]+=len(b);return b
        except BaseException:
            row[4]+=1;raise
        finally:
            row[1]+=time.process_time_ns()-start;row[2]+=self.stats["root_hits"]-a
    def report(self):
        return dict(module=self.codec.__name__,stats=dict(self.stats),origins=[
           dict(path=k[0],function=k[1],line=k[2],calls=v[0],inclusive_cpu_ns=v[1],root_hits=v[2],output_bytes=v[3],errors=v[4])
           for k,v in sorted(self.origins.items())],exact_full_typed_image_key=True,full_key_recomputed_each_eligible_call=True,
           retained_mutable_values=False,retained_cache_across_processes=False)
def selftest(root,out):
    p=prior();r28=p.r28_at();m=r28.load(root/CODEC,CODEC_BLOB,"r30_test_codec");r6=r28.load(root/R6,R6_BLOB,"r30_test_r6")
    memo=GroupMemo(m,r6,"candidate",root)
    v={"v":"a"*1024,"typed":[1,True,1.0,-0.0]};raw=m.render({"x":v},"json");pin=m.h(raw);ref=m.h(m.seal(v))
    im=dict(version="r23_exact_memory_image_v1",roots={"a":dict(kind="json",sha256=pin,template={"x":{m.MARK:ref}}),
           "b":dict(kind="json",sha256=pin,template={"x":{m.MARK:ref}})},objects={ref:v})
    def outcome(fn,args):
        try:return ("ok",fn(*args))
        except Exception as e:return(type(e).__name__,str(e))
    def same(x,k,h):need(outcome(m.unpack,(x,k,h))==outcome(memo,(x,k,h)),"differential")
    same(im,"a",pin);same(copy.deepcopy(im),"a",pin);same(im,"b",pin);same(im,"b",pin)
    need(memo.stats["root_hits"]==2 and memo.stats["image_hits"]==3,"group_reuse")
    for name in ("mutation","missing","cycle","version","schema","typed"):
        q=copy.deepcopy(im)
        if name=="mutation":q["objects"][ref]["v"]="changed"
        elif name=="missing":del q["objects"][ref]
        elif name=="cycle":q["objects"][ref]={m.MARK:ref}
        elif name=="version":q["version"]="bad"
        elif name=="schema":q["roots"]["a"]["template"]={m.MARK:ref,"extra":True}
        else:q["objects"][ref]["typed"][0]=True
        before=memo.stats["root_hits"];same(q,"a",pin);need(before==memo.stats["root_hits"],"fault_hit")
    same(im,"a","0"*64);same(im,"missing",pin);same(im,"a",pin)
    need(memo.stats["root_hits"]==3 and memo.entries==3,"post_fault")
    p.put(out,dict(valid=5,refusals=8,stats=memo.report(),**FLAGS))
def worker(root,out,mode,trial):
    p=prior();r28=p.r28_at();loader=r28.load;state={};memos=[];reserve={}
    def load(path,pin,name):
        m=loader(path,pin,name)
        if name=="r28_r23":
            original_nested_load=m.load
            def nested_load(path0,pin0,name0):
                result=original_nested_load(path0,pin0,name0)
                if name0=="r28_r6":
                    need(Path(path0).resolve()==(root/R6).resolve() and pin0==R6_BLOB
                         and blob(Path(result.__file__).read_bytes())==R6_BLOB,"actual_nested_R6_source")
                    need("r6" not in state,"duplicate_R6_load")
                    state["r6"]=result
                return result
            m.load=nested_load
        if name=="r28_r23" and trial=="candidate":
            old=m.helper
            def helper(n,b):
                x=old(n,b)
                if n==m.R8_FILE:
                    fn=x.Shared
                    def shared(*a,**kw):
                        need((x.CAP,x.ENTRIES)==(44*1024*1024,448),"R28_reserve")
                        x.CAP-=CAP;x.ENTRIES-=ENTRIES
                        need(x.CAP+CAP+20*1024*1024==64*1024*1024 and x.ENTRIES+ENTRIES+64==512,"total")
                        reserve.update(bytes=x.CAP,entries=x.ENTRIES)
                        return fn(*a,**kw)
                    x.Shared=shared
                return x
            m.helper=helper
        if name=="r28_r10":
            orig=m.memory_at
            def memory_at(rt):
                mem=orig(rt)
                import terminal_read as tr
                # R40 captures the actual codec identity after this boundary.
                # Distinct import aliases have separate caches and guards.
                for c in (mem.mi,tr.codec):
                    if any(c is mm.codec for mm in memos):continue
                    need(Path(c.__file__).resolve()==root/CODEC and blob(Path(c.__file__).read_bytes())==CODEC_BLOB,"codec_pin")
                    # First alias owns the candidate budget; second is observed only.
                    need("r6" in state,"nested_R6_load_not_observed")
                    mm=GroupMemo(c,state["r6"],trial if not memos else "control",root);memos.append(mm);c.unpack=mm
                return mem
            m.memory_at=memory_at
        return m
    allocation=(CAP,ENTRIES)
    r28.load=load
    try:r28.worker(root,out,mode)
    finally:
        for mm in memos:mm.codec.unpack=mm.original
    need("r6" in state and memos and all(m.r6 is state["r6"] for m in memos)
         and sum(m.stats["calls"] for m in memos)>0,"actual_codec_and_nested_R6")
    if trial=="candidate":
        need(reserve==dict(bytes=36*1024*1024,entries=384),"reserve")
        need(memos[0].stats["calls"]>0,"candidate_alias_unobserved")
        need(sum(m.stats["peak_bytes"] for m in memos)<=allocation[0] and sum(m.stats["peak_entries"] for m in memos)<=allocation[1],"actual_budget")
    reports=[m.report() for m in memos]
    for m in memos:m.groups.clear()
    p.put(out/"r30-worker.json",dict(mode=mode,trial=trial,aliases=reports,shared_reservation=reserve,
        candidate_alias_only="memory.mi",second_alias_observation_only=True,actual_nested_R6_source_bound=True,
        original_R36_oracle=True,**FLAGS))
def meter(root,out,mode,trial,uid,gid,home,py):
    p=prior();r28=p.r28_at();m=r28.load(root/D/"r37_whole_worker_observation.py","7fcfc2cc20f27376f0feb7fff7b12341ff511351","r30_meter")
    need(os.geteuid()==0 and mode in MODES and trial in ("control","candidate"),"meter_scope")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,trial]
    start=time.process_time_ns();v=m.observation(uid,gid,argv,str(root),home,dict(cpu_usec=175000000,wall_ns=240000000000))
    monitor=(time.process_time_ns()-start+999)//1000
    v.update(mode=mode,trial=trial,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    p.put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY"
         and monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000,"resource_or_worker")
def finish(out):
    p=prior();pairs={}
    for mode in MODES:
        rs=[]
        for k in ("pair1","pair2"):
            pair={}
            for trial in ("control","candidate"):
                d=out/(k+"-"+trial)/mode;r=p.read(d/"r30-worker.json");m=p.read(d/"meter.json");w=p.read(d/"worker-report.json")
                need(r["trial"]==trial and r["mode"]==mode and r["original_R36_oracle"] is True and w["status"]=="PASS"
                     and m["refusal"] is None and m["drained"] is True,"trial")
                pair[trial]=dict(cpu_usec=m["total_observed_cpu_usec"],aliases=r["aliases"],shared=w["shared"],
                    semantics=p.semantic(d/("live-"+mode)))
            a,b=pair["control"],pair["candidate"]
            need(a["semantics"]==b["semantics"] and "independent-result.json" in a["semantics"],"semantics")
            a["semantic_sha256"]=b["semantic_sha256"]=sha(json.dumps(a.pop("semantics"),**KW).encode());b.pop("semantics")
            hits=sum(x["stats"].get("root_hits",0) for x in b["aliases"])
            rs.append(dict(**pair,root_hits=hits,gain=1-b["cpu_usec"]/a["cpu_usec"],
                pass_margin=hits>0 and b["cpu_usec"]*100<=a["cpu_usec"]*95))
        pairs[mode]=rs
    p.put(out/"result.json",dict(status="R30_DIAGNOSTIC_COMPLETE",pairs=pairs,prior_R29_NO_CHANGE_preserved=True,
       next_trial_candidate="exact_image_group" if all(r["pass_margin"] for rs in pairs.values() for r in rs) else "NO_CHANGE",
       all_paired_semantic_bytes_equal=True,adoption=False,**FLAGS))

def audit_r1(repo,archive,out):
    p=prior()
    parent="8ab11ec85e88d8af68cf4d43628bdbfe5d5fed39"
    tested="9b269f545b9924a478ea4b285fc0d5f14085a08d"
    tree="9194c70a12f81187fbac9ceffb3742fbb008a4a8"
    evidence="research/minimal_core/evidence/integration/central-core-native-r66-r17-r30-exact-image-group-demand-49104945168-1"
    digest="d9837b5c6620c7fced6b6f7d5a16e0c46951064f03305fd88b103834967b0255"
    need(p.rev(repo,parent+"^{tree}")==tree and p.rev(repo,parent+"^")==tested,"R1_parent")
    need(sha(archive.read_bytes())==digest,"R1_zip")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==11 and z.testzip() is None,"R1_zip_domain")
        receipt=z.read("receipt.json");r=json.loads(receipt)
        need(blob(receipt)=="fa79e14b929949bc4366c8b3bbb33b594b6bb1a9"
             and r["status"]=="R30_DIAGNOSTIC_FAILURE" and r["tested_head"]==tested
             and r["steps"]==dict(AUDIT="success",BINDING="success",FINISH="skipped",MEASURE="failure",STAGE="success")
             and set(r["files"])==set(names)-{"receipt.json"},"R1_receipt")
        files={}
        for row in p.git(repo,"ls-tree","-r","-z",parent,"--",evidence).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(n.startswith(evidence+"/") and kind=="blob","R1_git_domain")
            name=n[len(evidence)+1:];need(name not in files and name in names,"R1_git_names")
            b=z.read(name);need(blob(b)==oid and p.git(repo,"cat-file","blob",oid)==b
                 and (name=="receipt.json" or sha(b)==r["files"][name]),"R1_exact:"+name)
            files[name]=(mode,b)
        need(set(files)==set(names) and p.tree_id(files)==p.rev(repo,parent+":"+evidence),"R1_full_git_domain")
        log=z.read("pair1-control/normal.log");meter=json.loads(z.read("pair1-control/normal/meter.json"))
        need(blob(log)=="7281789d4b72eb7de130a18e75cfd1559eba51fa"
             and b"KeyError: 'r6'" in log and meter["refusal"]=="WORKER_NONZERO"
             and meter["total_observed_cpu_usec"]==427096 and meter["drained"] is True
             and meter["descendants_observed"]==0,"R1_startup_obstruction")
        need("result.json" not in names,"R1_no_performance_result")
        # Verify the original failure's source-level call path, not a renamed R1 result.
        r28=p.r28_at()
        source=Path(r28.__file__).read_text()
        need('r6=r23.load(root/r23.R6_PATH,r23.R6_BLOB,"r28_r6")' in source,"R28_nested_load")
    p.put(out/"r30-r1-audit.json",dict(status="PASS",members=11,all_git_zip_bytes_equal=True,
       R1_FAILURE_preserved=True,obstruction="KeyError: r6",refusal="WORKER_NONZERO",
       performance_result="NO_DATA",zip_sha256=digest,**FLAGS))

if __name__=="__main__":
    op=sys.argv[1]
    if op=="audit-r1":audit_r1(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="stage":prior().r28_at().stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="selftest":selftest(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="worker":worker(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),*sys.argv[4:])
    elif op=="meter":meter(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
