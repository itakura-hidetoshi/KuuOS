"""R17: exact-source scoped compilation reuse for R14 report validation.

The original R14 validation function is executed for every report, including
every source re-read and retained R8 validation. Only immutable compiled code
for the exact R8 module is reused within one batch, with fresh module namespaces.
No validation results, modules, current qualification or workload inputs are
cached. This is a post-cycle diagnostic candidate, not a Native adoption.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import importlib.util
import json
import marshal
import os
from pathlib import Path
import statistics
import sys
import threading
import time

HERE=Path(__file__).resolve()
R14=HERE.parent/"r66_r17_r14_native_cost_observer.py"
R14_PIN="ef6edc70f2fcd93abbe4be69d73b65902ef7b283"
R8=HERE.parent/"r66_r17_r8_native_cost_observer.py"
R8_PIN="cb5e1c96714b44ead615cd34a3f14cdc9de6a8e0"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
REL15="research/minimal_core/evidence/integration/central-core-native-r66-r17-r15-active-experiment-49060928676-1"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    full_original_native_oracle_completed=False,new_native_cycles_executed=False,
    future_only=True,active_now=False)

def need(ok,why):
    if not ok: raise ValueError("r66r17r17:"+why)

def raw(x):
    return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()

def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()

def source(p,pin):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"source_path")
    b=p.read_bytes()
    need(blob(b)==pin,"source_pin:"+p.name)
    return b

def load14(name):
    data=source(R14,R14_PIN)
    spec=importlib.util.spec_from_file_location(name,R14)
    need(spec is not None and spec.loader is not None,"R14_spec")
    module=importlib.util.module_from_spec(spec)
    exec(compile(data,str(R14),"exec",optimize=sys.flags.optimize),vars(module))
    return module

class ScopedCompiler:
    """One exact R8 module code object; no retained namespace/result."""
    def __init__(self,original):
        self.original=original
        self.owner=(os.getpid(),threading.get_ident(),sys.flags.optimize)
        self.entry=None
        self.closed=False
        self.reads=self.compiles=self.executions=self.hits=0
        self.encoded_bytes=0
    def fresh_module(self,filename,expected,name):
        need(not self.closed and self.owner==(os.getpid(),threading.get_ident(),sys.flags.optimize),"scope_owner")
        need(filename==R8.name and expected==R8_PIN,"finite_R8_domain")
        # Retain the exact original R14 source reader, including fresh file,
        # symlink/path and Git blob checks, even for a code reuse.
        b=self.original._source(R8,expected)
        self.reads+=1
        if self.entry is None:
            code=compile(b,str(R8),"exec",optimize=sys.flags.optimize)
            size=len(b)+len(marshal.dumps(code))
            need(size<=1024*1024,"serialized_source_code_bound")
            self.encoded_bytes=size
            self.entry=(b,code)
            self.compiles+=1
        else:
            need(b==self.entry[0],"exact_bytes_not_digest_only")
            code=self.entry[1]
            self.hits+=1
        spec=importlib.util.spec_from_file_location(name,R8)
        need(spec is not None and spec.loader is not None,"R8_spec")
        module=importlib.util.module_from_spec(spec)
        exec(code,vars(module))
        self.executions+=1
        need(Path(module.__file__)==R8,"loaded_source_path")
        return module,b
    def close(self):
        self.entry=None
        self.closed=True
        return dict(source_reads=self.reads,compiles=self.compiles,fresh_module_executions=self.executions,
            code_hits=self.hits,peak_serialized_source_code_bytes=self.encoded_bytes,
            code_entries_after_close=0,persistent_result_cache_entries=0,
            serialized_size_is_resident_memory_upper_bound=False)

def baseline_batch(mod,reports,identity):
    values=[];previous=None
    for r in reports:
        values.append(mod.validate_report(r,identity,previous=previous))
        previous=r
    return values

def candidate_batch(mod,reports,identity):
    scope=ScopedCompiler(mod)
    original=mod._fresh_module
    need(mod.validate_report.__globals__ is vars(mod),"validator_globals")
    mod._fresh_module=scope.fresh_module
    try:
        values=baseline_batch(mod,reports,identity)
    finally:
        mod._fresh_module=original
        counts=scope.close()
    need(counts["source_reads"]==counts["fresh_module_executions"]==len(reports)
         and counts["compiles"]==1 and counts["code_hits"]==len(reports)-1,"exact_reuse_counts")
    return values,counts

def reject(f):
    try:f()
    except (ValueError,KeyError,TypeError):return
    raise ValueError("r66r17r17:accepted_invalid_input")

def selftest():
    a=load14("r17_original");b=load14("r17_candidate")
    need(a.validate_report.__code__==b.validate_report.__code__,"original_validator_body")
    s=ScopedCompiler(b)
    x,xb=s.fresh_module(R8.name,R8_PIN,"r17_test_R8")
    y,yb=s.fresh_module(R8.name,R8_PIN,"r17_test_R8")
    need(x is not y and x.validate_report is not y.validate_report and xb==yb
         and x.validate_report.__code__==y.validate_report.__code__,"fresh_namespace")
    # Negative cases before and after code residency.
    reject(lambda:s.fresh_module(R8.name,"0"*40,"r17_test_R8"))
    reject(lambda:s.fresh_module("not_registered.py",R8_PIN,"r17_test_R8"))
    counts=s.close()
    reject(lambda:s.fresh_module(R8.name,R8_PIN,"r17_test_R8"))
    need(counts["compiles"]==1 and counts["fresh_module_executions"]==2
         and counts["code_hits"]==1 and s.entry is None,"closed_scope")
    return dict(status="PASS",mechanism_only=True,fresh_namespace=True,
        original_validator_body_unchanged=True,negative_cases=3,counts=counts,**FLAGS)

def batches(repo,mode):
    base=repo/REL15
    for phase in ("anchor","prospective"):
        p=base/("r66-r17-r15-lifecycle-"+phase+"-"+mode+".json")
        data=p.read_bytes();doc=json.loads(data)
        need(doc["mode"]==mode and doc["phase"]==phase
             and doc["fixed_source_ref"]==ROOT and doc["fixed_source_tree"]==TREE
             and doc["native_cycle_executed"] is False,"historical_R15_scope")
        ident=dict(pid=doc["pid"],thread_id=doc["thread_id"])
        for order in ("observed","reversed"):
            trials=doc["observations"][order]["COMPACT_NO_CHANGE_OBSERVER"]["trials"]
            need(len(trials)==6,"six_original_trials")
            for i,t in enumerate(trials):
                reports=t["reports"]
                need(t["round"]==i and len(reports)==len(t["report_positions"])==2
                     and t["all_prefixes_validated_with_previous"] is True,"complete_saved_batch")
                yield dict(phase=phase,order=order,round=i,input_sha256=sha(data),
                           reports_sha256=sha(raw(reports))),reports,ident

def measure(repo,mode):
    need(mode in ("normal","optimized") and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    a=load14("r17_reference_validator");b=load14("r17_compiled_reuse_validator")
    need(a.validate_report.__code__==b.validate_report.__code__,"same_validator_code")
    rows=[];last=None
    for i,(scope,reports,identity) in enumerate(batches(repo,mode)):
        order=("baseline","candidate") if i%2==0 else ("candidate","baseline")
        values={};times={};counts=None
        for arm in order:
            start=time.process_time_ns()
            if arm=="baseline":value=baseline_batch(a,reports,identity)
            else:value,counts=candidate_batch(b,reports,identity)
            end=time.process_time_ns()
            need(end>start,"positive_CPU")
            times[arm]=end-start;values[arm]=value
        need(raw(values["baseline"])==raw(values["candidate"])
             and sha(raw(reports))==scope["reports_sha256"],"exact_validation_output_and_unchanged_inputs")
        rows.append(dict(scope,arm_order=list(order),baseline_cpu_ns=times["baseline"],
            candidate_cpu_ns=times["candidate"],counts=counts,
            validation_output_sha256=sha(raw(values["baseline"])),all_original_validators_executed=True))
        last=(reports,identity)
    need(len(rows)==24,"24_historical_batches_per_mode")
    reports,identity=last
    faults=[]
    for field,value in (("owner_pid",identity["pid"]+1),("observer_blob","0"*40),
                        ("source_contract_ok",False),("serializer_status","invented")):
        bad=copy.deepcopy(reports);bad[-1][field]=value
        reject(lambda:baseline_batch(a,bad,identity))
        reject(lambda:candidate_batch(b,bad,identity))
        faults.append(field)
    before=statistics.median(x["baseline_cpu_ns"] for x in rows)
    after=statistics.median(x["candidate_cpu_ns"] for x in rows)
    return dict(schema="r66-r17-r17-code-reuse-measurement-v1",status="PASS",
        mode=mode,scope="post-cycle validation of original saved R15 journal prefix reports",
        historical_report_owner_is_not_current_runner=True,rows=rows,
        original_report_values_not_modified=True,all_validation_outputs_identical=True,
        rejection_fields=faults,validated_reports_per_arm=48,
        baseline_median_cpu_ns=before,candidate_median_cpu_ns=after,
        median_reduction_fraction=1-after/before,
        paired_improvements=sum(x["candidate_cpu_ns"]<x["baseline_cpu_ns"] for x in rows),
        total_baseline_cpu_ns=sum(x["baseline_cpu_ns"] for x in rows),
        total_candidate_cpu_ns=sum(x["candidate_cpu_ns"] for x in rows),
        five_percent_local_margin=after*100<=before*95,
        extra_Native_cache_entries=0,code_reuse_only_in_isolated_validation_batch=True,
        serialized_code_bound_bytes=1048576,resource_contract=dict(cpu_limit_usec=180000000,
        wall_limit_ns=240000000000,headroom_target_usec=135000000,cache_bytes=67108864,cache_entries=512),
        **FLAGS)

if __name__=="__main__":
    if sys.argv[1:]==["selftest"]:r=selftest()
    elif len(sys.argv)==4 and sys.argv[1]=="measure":r=measure(Path(sys.argv[2]).resolve(),sys.argv[3])
    else:raise ValueError("command")
    sys.stdout.buffer.write(raw(r))
