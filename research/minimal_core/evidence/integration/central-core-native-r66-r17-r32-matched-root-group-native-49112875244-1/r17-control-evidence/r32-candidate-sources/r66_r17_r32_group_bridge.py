"""R32: attach the independently retained R30 memo to the actual R20 parent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Only pure qualified-codec root restoration is reused. No child cache is shared.
"""
import hashlib, importlib.util, json, os, sys, threading, types, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="b1882b5ed7c9157ffac04ec9d59356ea57854562"
PARENT_TREE="4c1704b0d896fa69f2b082588b1d358faf2bb297"
R31_TESTED="4d432611dc02b027281393b2b76e2fec49288ac5"
R31_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r31-parent-integration-bridge-49111775468-1"
R31_ZIP="46277182e03645308eda1ba89377c7856fa50e7715364f628c3526b890fb81a6"
R31_RECEIPT="744aa2133ed0c79272cdbdcf141252dcaa47aeef"
R31_RESULT="3665c634de60703249fc9df9b788aae1016707d8"
R31_SOURCE="r66_r17_r31_parent_integration_bridge.py"
R31_BLOB="bc42abc33fe4b130d030ce3b610c562721c647e8"
R30_SOURCE="r66_r17_r30_exact_image_group_demand_r2.py"
R30_BLOB="31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
R6_PATH="research/minimal_core/integration/r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
MIB=1024*1024
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_main_certified=False,
           qualification_results_cached=False,current_reads_skipped=False,independent_runner_certified=False)
def need(ok,why):
    if not ok:raise ValueError("R32:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(name,pin):
    path=HERE.with_name(name)
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes())==pin,"source:"+name)
    spec=importlib.util.spec_from_file_location("r32_"+path.stem,path)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    spec.loader.exec_module(m);return m
def budget(base,trial):
    need(trial in ("control","candidate"),"trial")
    d=dict(base);b,n=(8*MIB,64) if trial=="candidate" else (0,0)
    d["shared_bytes"]-=b;d["shared_entries"]-=n
    d.update(group_bytes=b,group_entries=n)
    need(d["shared_bytes"]>0 and d["shared_entries"]>0
         and sum(d[k] for k in ("child_bytes","restore_bytes","parse_bytes","shared_bytes","group_bytes"))==64*MIB
         and sum(d[k] for k in ("child_entries","restore_entries","parse_entries","shared_entries","group_entries"))==512,"joint_budget")
    return d
class ParentBridge:
    def __init__(self,root,out,mode,kind,trial,allocation):
        self.root,self.out,self.mode,self.kind,self.trial=root,out,mode,kind,trial
        self.owner=(os.getpid(),threading.get_ident());self.allocation=dict(allocation)
        self.r6=self.observer=self.group=self.codec=self.original=self.memory_module=self.original_memory_at=None
        self.bare=None;self.bare_unpack=None
    def bind_r6(self,r6,observer):
        need(self.r6 is None and (os.getpid(),threading.get_ident())==self.owner
             and Path(r6.__file__).resolve()==self.root/R6_PATH
             and blob(Path(r6.__file__).read_bytes())==R6_BLOB and observer.r6 is r6
             and r6.fast_key is observer.key_hook,"actual_R6_observer")
        self.r6,self.observer=r6,observer
    def install(self,m):
        need(self.original_memory_at is None,"one_memory_hook")
        self.memory_module=m;self.original_memory_at=m.memory_at
        original=self.original_memory_at
        def memory_at(root):
            memory=original(root);mi=memory.mi
            need(root==self.root and self.r6 is not None and self.group is None
                 and self.observer.r6 is self.r6 and self.r6.fast_key is self.observer.key_hook
                 and mi.__name__=="research.minimal_core.r23.memory_image"
                 and Path(mi.__file__).resolve()==root/CODEC
                 and blob(Path(mi.__file__).read_bytes())==CODEC_BLOB
                 and type(mi.unpack) is types.FunctionType
                 and mi.unpack.__globals__ is vars(mi),"qualified_memory_codec")
            self.bare=sys.modules.get("memory_image")
            if self.bare is not None:
                need(self.bare is not mi,"distinct_codec_alias")
                self.bare_unpack=self.bare.unpack
            c=load(R30_SOURCE,R30_BLOB)
            self.codec=mi;self.original=mi.unpack
            self.group=c.GroupMemo(mi,self.r6,self.trial,root)
            mi.unpack=self.group
            return memory
        self.hook=memory_at;m.memory_at=memory_at
    def finish(self,failed):
        report=None;error=None
        try:
            need(self.group is not None and self.codec.unpack is self.group
                 and self.memory_module.memory_at is self.hook,"actual_live_attachment")
            if self.bare is not None:
                need(sys.modules.get("memory_image") is self.bare and self.bare.unpack is self.bare_unpack,"bare_alias_unchanged")
            report=self.group.report()
            st=report["stats"]
            need(st.get("calls",0)>0
                 and st.get("peak_bytes",0)<=self.allocation["group_bytes"]
                 and st.get("peak_entries",0)<=self.allocation["group_entries"],"live_group_budget")
            if self.trial=="control":
                need(st.get("root_hits",0)==st.get("root_misses",0)==0,"control_original")
        except Exception as exc:
            error=repr(exc)
        finally:
            if self.codec is not None and self.codec.unpack is self.group:self.codec.unpack=self.original
            if self.group is not None:self.group.groups.clear()
            if self.memory_module is not None and self.memory_module.memory_at is self.hook:
                self.memory_module.memory_at=self.original_memory_at
        result=dict(schema="r66-r17-r32-parent-root-group-v1",status="PASS" if error is None else "OBSTRUCTION",
            error=error,report=report,trial=self.trial,mode=self.mode,kind=self.kind,pid=self.owner[0],
            thread=self.owner[1],boot=boot(),root=ROOT,tree=TREE,allocation=self.allocation,
            candidate_blob=R30_BLOB,codec_blob=CODEC_BLOB,bridge_blob=blob(HERE.read_bytes()),
            original_worker_exception=failed,bare_codec_not_modified_by_bridge=True,group_process_local=True,
            parent_cache_transferred=False,**FLAGS)
        return result
def demand_projection(report):
    return sorted((r["path"],r["function"],r["line"],r["calls"],r["output_bytes"],r["errors"])
                  for r in report["origins"])
def audit_group(row,trial,mode,kind,pid,expected_boot,allocation):
    need(row["schema"]=="r66-r17-r32-parent-root-group-v1" and row["status"]=="PASS" and row["error"] is None
         and row["trial"]==trial and row["mode"]==mode and row["kind"]==kind and row["pid"]==pid
         and row["boot"]==expected_boot and row["root"]==ROOT and row["tree"]==TREE
         and row["candidate_blob"]==R30_BLOB and row["codec_blob"]==CODEC_BLOB
         and row["bridge_blob"]==blob(HERE.read_bytes()) and row["allocation"]==allocation
         and row["original_worker_exception"]==(kind=="old")
         and row["group_process_local"] is row["bare_codec_not_modified_by_bridge"] is True
         and row["parent_cache_transferred"] is False and all(row[k]==v for k,v in FLAGS.items()),"group_binding")
    report=row["report"];st=report["stats"];origins=report["origins"]
    need(report["module"]=="research.minimal_core.r23.memory_image"
         and report["exact_full_typed_image_key"] is report["full_key_recomputed_each_eligible_call"] is True
         and report["retained_mutable_values"] is report["retained_cache_across_processes"] is False
         and all(type(x) is int and x>=0 for x in st.values())
         and st["calls"]==sum(x["calls"] for x in origins)>0
         and st.get("root_hits",0)==sum(x["root_hits"] for x in origins)
         and st.get("peak_bytes",0)<=allocation["group_bytes"]
         and st.get("peak_entries",0)<=allocation["group_entries"],"group_observations")
    if trial=="control":
        need(st.get("root_hits",0)==st.get("root_misses",0)==st.get("peak_bytes",0)==st.get("peak_entries",0)==0,"control_no_reuse")
    else:
        hits=st.get("root_hits",0)
        need(hits>0 and st.get("original_rechecks",0)==1+hits//128
             and st["calls"]==hits+sum(st.get(k,0) for k in ("root_misses","bypasses","unsupported","oversize")),"candidate_counts")
    return dict(status="PASS",demand=demand_projection(report),stats=st,allocation=allocation)
def audit_prior(repo,archive,out):
    r31=load(R31_SOURCE,R31_BLOB);p=r31.candidate().prior()
    need(p.rev(repo,"HEAD^")==PARENT and p.rev(repo,PARENT+"^{tree}")==PARENT_TREE
         and p.rev(repo,PARENT+"^")==R31_TESTED and sha(archive.read_bytes())==R31_ZIP,"R31_parent")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==9 and z.testzip() is None,"R31_zip")
        rb=z.read("receipt.json");r=json.loads(rb);b=z.read("result.json");q=json.loads(b)
        need(blob(rb)==R31_RECEIPT and blob(b)==R31_RESULT and r["result"]==q
             and r["tested_head"]==R31_TESTED and r["status"]==q["status"]=="R31_PARENT_BRIDGE_PREFLIGHT_COMPLETE"
             and r["fixed_execution_root"]==ROOT and r["fixed_execution_tree"]==TREE
             and q["whole_cycle_performance"]=="NO_DATA" and q["native_whole_cycle_executed"] is False
             and all(v=="success" for v in r["steps"].values()) and set(r["files"])==set(names)-{"receipt.json"},"R31_receipt")
        fs={}
        for row in p.git(repo,"ls-tree","-r","-z",PARENT,"--",R31_E).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(kind=="blob" and n.startswith(R31_E+"/"),"R31_git_domain")
            n=n[len(R31_E)+1:];need(n in names and n not in fs,"R31_git_names")
            raw=z.read(n);need(blob(raw)==oid and p.git(repo,"cat-file","blob",oid)==raw
                 and (n=="receipt.json" or sha(raw)==r["files"][n]),"R31_exact:"+n)
            fs[n]=(mode,raw)
        need(set(fs)==set(names) and p.tree_id(fs)==p.rev(repo,PARENT+":"+R31_E),"R31_subtree")
        for mode in ("normal","optimized"):
            a=json.loads(z.read("preflight-"+mode+".json"))
            need(a["status"]=="R31_BRIDGE_PREFLIGHT_PASS" and len(a["configs"])==7,"R31_mode")
            for v in a["configs"].values():
                need(v["observed_group"]["stats"]["root_hits"]==26 and v["original_shared_observer"]["guard_checks_passed"] is True
                     and v["unchanged_bare_codec"] is True,"R31_config")
    p.put(out,dict(status="R32_R31_PRIOR_REAUDIT_PASS",members=9,zip_sha256=R31_ZIP,
         receipt_blob=R31_RECEIPT,all_git_zip_bytes_equal=True,prior_R31_scope_retained=True,**FLAGS))
if __name__=="__main__":
    need(len(sys.argv)==5 and sys.argv[1]=="audit-prior","command")
    audit_prior(*(Path(x).resolve() for x in sys.argv[2:]))
