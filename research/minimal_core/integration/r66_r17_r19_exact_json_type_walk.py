"""R19 finite exact JSON type-walk candidate on complete original signed replays.
Candidate changes a type-validation implementation only in isolated diagnostics.
The original seal, JSON encoder, HMAC, chain/transition, and replay functions run.
No cached values, qualification, native adoption, or generic recursion equivalence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import builtins
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import pickle
import statistics
import subprocess
import sys
import threading
import time
import types
from contextlib import contextmanager

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
SELECTOR="r66_r17_r11_serializer_selection.py"
SELECTOR_BLOB="3640ea8a551f888c4424d648c6cf9145dce1355f"
MODES=("normal","optimized")
ORDERS=("observed","reversed")
ROUNDS=6
REPEATS=64
DEPTH=24
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    native_cycle_executed=False,native_cycle_adoption=False,full_original_native_oracle_completed=False,
    headroom_135_certified=False,active_now=False,future_only=True,extra_result_cache_entries=0,
    current_reads_skipped=False,qualification_results_cached=False)
def need(ok,why):
    if not ok:raise ValueError("r19_type_walk:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def put(p,v):
    with p.open("xb") as f:f.write(raw(v));f.flush();os.fsync(f.fileno())
def read(p):return json.loads(p.read_bytes())
def source(p,pin):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"source_path")
    b=p.read_bytes();need(blob(b)==pin,"source_blob:"+p.name)
    return b
def selector():
    p=HERE.parent/SELECTOR;b=source(p,SELECTOR_BLOB)
    spec=importlib.util.spec_from_file_location("r19_original_selector",p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m))
    return m
class OutsideCandidateDomain(Exception):pass

_NONE=type(None)
def walk(value,depth):
    """Check every key before children, every child in original insertion order."""
    t=type(value)
    if t is dict:
        if depth==0:raise OutsideCandidateDomain
        for key in value:
            if type(key) is not str:raise OutsideCandidateDomain
        for child in value.values():walk(child,depth-1)
    elif t is list:
        if depth==0:raise OutsideCandidateDomain
        for child in value:walk(child,depth-1)
    elif t is str or t is int or t is float or t is bool or t is _NONE:
        return
    else:raise OutsideCandidateDomain

def codes(data,path):
    return {c.co_name:c for c in compile(data,str(path),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts if type(c) is types.CodeType}

class Bound:
    def __init__(self,root,core,typed):
        self.root=root;self.core=core;self.typed=typed
        self.tp=root/"research/minimal_core/r3/typed_handoff_adapter.py"
        self.cp=root/"research/minimal_core/r22/lifecycle_common.py"
        self.tb=source(self.tp,"2bb836f8c4970adc56c27d18b465452046af6093")
        self.cb=source(self.cp,"2724d61bf605936d6fed48715a5c9215791dc265")
        self.original=typed._json_type;self.seal=typed.seal;self.replay=core.replay_rows
        ct=codes(self.tb,self.tp);cc=codes(self.cb,self.cp)
        need(self.original.__code__==ct["_json_type"] and self.seal.__code__==ct["seal"]
             and self.replay.__code__==cc["replay_rows"]
             and self.original.__globals__ is vars(typed) and self.seal.__globals__ is vars(typed)
             and self.replay.__globals__ is vars(core),"exact_original_functions")
        self.original_code=self.original.__code__;self.seal_code=self.seal.__code__;self.replay_code=self.replay.__code__
        self.conflict=typed.Conflict;self.owner=(os.getpid(),threading.get_ident())
        self.dumps=json.dumps
        # Fresh namespace with the exact original recursive function self-bound.
        # Used only on out-of-domain inputs, never to reuse validation results.
        ns=dict(vars(typed))
        self.fallback=types.FunctionType(self.original_code,ns,self.original.__name__)
        ns["_json_type"]=self.fallback
        def candidate(value):
            try:walk(value,DEPTH)
            except (OutsideCandidateDomain,RecursionError):
                return self.fallback(value)
        self.candidate=candidate
        self.candidate_code=candidate.__code__
    def guard(self,expected):
        need((os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1
             and self.typed._json_type is expected and self.typed.seal is self.seal
             and self.core.seal is self.seal and self.core.replay_rows is self.replay
             and self.original.__code__ is self.original_code and self.seal.__code__ is self.seal_code
             and self.replay.__code__ is self.replay_code and self.candidate.__code__ is self.candidate_code
             and self.typed.Conflict is self.conflict and self.typed.json is json and json.dumps is self.dumps
             and self.original.__builtins__ is vars(builtins) and self.fallback.__globals__["_json_type"] is self.fallback
             and source(self.tp,"2bb836f8c4970adc56c27d18b465452046af6093")==self.tb
             and source(self.cp,"2724d61bf605936d6fed48715a5c9215791dc265")==self.cb,"same_source_and_owner")
    @contextmanager
    def arm(self,name):
        need(name in ("original","candidate"),"arm")
        self.guard(self.original)
        expected=self.candidate if name=="candidate" else self.original
        self.typed._json_type=expected
        try:yield
        finally:
            try:self.guard(expected)
            finally:self.typed._json_type=self.original
        self.guard(self.original)

def outcome(fn,*args):
    try:return ("return",fn(*args))
    except Exception as e:return ("raise",type(e),e.args)
def refusals(b,sequence):
    # Exact finite exceptions, typed subclasses and mutable inputs. Deep/cyclic
    # cases exercise original-code fallback; compare refusal class only there.
    class StrChild(str):pass
    class IntChild(int):pass
    class DictChild(dict):pass
    cases=[None,True,1,1.0,-0.0,"空",{"z":[1,False,None],"a":"日本語"},
           {1:"bad"},{"x":object()},{"x":(1,)},StrChild("x"),IntChild(1),
           DictChild({"a":1}),float("nan"),float("inf"),"\ud800",{"x":b"bytes"},
           {"x":[{"z":{1:"bad"}},object()]}]
    checked=[]
    for i,v in enumerate(cases):
        with b.arm("original"):old=outcome(b.seal,v)
        with b.arm("candidate"):new=outcome(b.seal,v)
        need(old==new,"exact_type_or_encoding_outcome:"+str(i));checked.append(old[0])
    deep=0
    for _ in range(40):deep=[deep]
    cyclic=[];cyclic.append(cyclic)
    for v in (deep,cyclic):
        with b.arm("original"):old=outcome(b.seal,v)
        with b.arm("candidate"):new=outcome(b.seal,v)
        need(old[:2]==new[:2] and (old[0]=="raise" or old==new),"depth_fallback")
    bad=[]
    for item in sequence:
        args=list(item["args"])
        for index in (3,5):
            changed=list(args);rows=list(changed[4]);first=list(rows[0]);first[index]="0"*len(first[index]);rows[0]=tuple(first);changed[4]=rows
            with b.arm("original"):old=outcome(b.replay,*changed)
            with b.arm("candidate"):new=outcome(b.replay,*changed)
            need(old==new and old[0]=="raise","signed_refusal");bad.append(str(index))
        changed=list(args);changed[5]="0"*64
        with b.arm("original"):old=outcome(b.replay,*changed)
        with b.arm("candidate"):new=outcome(b.replay,*changed)
        need(old==new and old[0]=="raise","tip_refusal");bad.append("tip")
    return dict(finite_outcome_cases=len(checked),finite_refusals=checked.count("raise"),
                depth_or_cycle_fallback_cases=2,signed_journal_refusals=len(bad),
                universal_exception_equivalence_claimed=False)

def measure(root,archive,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"mode_phase")
    need(subprocess.check_output(["git","-C",str(root),"rev-parse","HEAD"]).decode().strip()==ROOT
         and subprocess.check_output(["git","-C",str(root),"rev-parse","HEAD^{tree}"]).decode().strip()==TREE,"root")
    s=selector();prior=();frozen=None
    if phase=="heldout":
        frozen=read(out/"frozen.json")
        need(frozen==derive(out) and frozen["selected"]=="EXACT_TYPE_WALK","frozen_training_gate")
        prior=frozen["training_acceptance_sha256"]
    else:need(not (out/"frozen.json").exists(),"training_before_freeze")
    core,typed,sequence,_,inputs=s._materialize(root,archive,phase,prior)
    if frozen:need(not set(inputs["journal_sha256"].values())&set(frozen["training_journal_sha256"].values()),"disjoint_whole_journals")
    b=Bound(root,core,typed);faults=refusals(b,sequence)
    batches=[]
    for order in ORDERS:
        seq=sequence if order=="observed" else list(reversed(sequence))
        expected=[item["expected"] for _ in range(REPEATS) for item in seq]
        arg_before=pickle.dumps([item["args"] for item in seq],protocol=5)
        for i in range(ROUNDS):
            arms=("original","candidate") if i%2==0 else ("candidate","original")
            times={};digests={}
            for arm in arms:
                begin=time.process_time_ns()
                with b.arm(arm):
                    start=time.process_time_ns()
                    values=[core.replay_rows(*item["args"]) for _ in range(REPEATS) for item in seq]
                    replay=time.process_time_ns()-start
                total=time.process_time_ns()-begin
                need(0<replay<=total and values==expected and all(v is not x for v,x in zip(values,expected))
                     and pickle.dumps([item["args"] for item in seq],protocol=5)==arg_before,"original_replay_and_inputs")
                digests[arm]=sha(pickle.dumps(values,protocol=5))
                times[arm]=dict(replay_cpu_ns=replay,total_cpu_ns=total)
            need(digests["original"]==digests["candidate"],"exact_serialized_replay_outputs")
            batches.append(dict(order=order,round=i,arm_order=list(arms),times=times,
                                result_sha256=digests["original"],exact_replays=len(expected)))
    b.guard(b.original)
    r=dict(status="PASS",mode=mode,phase=phase,boot=s.boot(),runner=s.runner(),fixed_root=ROOT,fixed_tree=TREE,
           source_blob=blob(HERE.read_bytes()),selector_blob=SELECTOR_BLOB,inputs=inputs,
           frozen_sha256=sha((out/"frozen.json").read_bytes()) if frozen else None,
           rows=batches,faults=faults,all_original_replay_functions_executed=True,
           original_json_encoder_unchanged=True,candidate_type_check_installed_only_in_diagnostic=True,
           same_original_source_bytes=True,full_journal_inputs_disjoint_from_training=phase=="heldout",
           individual_acceptance_inputs_may_overlap=True,**FLAGS)
    put(out/(phase+"-"+mode+".json"),r)
    return r
def summaries(out,phase):
    results={};reports={}
    for mode in MODES:
        p=out/(phase+"-"+mode+".json");r=read(p);reports[mode]=r
        need(r["status"]=="PASS" and r["phase"]==phase and r["mode"]==mode and r["fixed_root"]==ROOT
             and r["source_blob"]==blob(HERE.read_bytes()) and all(r[k]==v for k,v in FLAGS.items()),"measurement_binding")
        for order in ORDERS:
            rows=[x for x in r["rows"] if x["order"]==order]
            need(len(rows)==ROUNDS and all(x["round"]==i and x["exact_replays"]==2*REPEATS
                and x["arm_order"]==(["original","candidate"] if i%2==0 else ["candidate","original"]) for i,x in enumerate(rows)),"exact_pairs")
            med={arm:{k:statistics.median(x["times"][arm][k] for x in rows) for k in ("replay_cpu_ns","total_cpu_ns")} for arm in ("original","candidate")}
            results[mode+"-"+order]=dict(medians=med,replay_margin=med["candidate"]["replay_cpu_ns"]*100<=med["original"]["replay_cpu_ns"]*95,
                total_nonworsening=med["candidate"]["total_cpu_ns"]<=med["original"]["total_cpu_ns"],
                replay_reduction_fraction=1-med["candidate"]["replay_cpu_ns"]/med["original"]["replay_cpu_ns"],
                paired_replay_improvements=sum(x["times"]["candidate"]["replay_cpu_ns"]<x["times"]["original"]["replay_cpu_ns"] for x in rows))
    a,b=(reports[m] for m in MODES)
    need(a["inputs"]==b["inputs"] and a["boot"]==b["boot"] and a["runner"]==b["runner"],"two_modes")
    return reports,results
def derive(out):
    reports,stats=summaries(out,"train")
    ok=all(v["replay_margin"] and v["total_nonworsening"] for v in stats.values())
    return dict(status="PROVISIONAL" if ok else "NO_CHANGE",selected="EXACT_TYPE_WALK" if ok else None,
        training_acceptance_sha256=reports["normal"]["inputs"]["measured_acceptance_sha256"],
        training_journal_sha256=reports["normal"]["inputs"]["journal_sha256"],
        training_sha256={m:sha((out/("train-"+m+".json")).read_bytes()) for m in MODES},stats=stats,**FLAGS)
def finish(out):
    f=read(out/"frozen.json");need(f==derive(out),"rederive_freeze")
    heldout=None;ok=False
    if f["selected"]:
        reports,heldout=summaries(out,"heldout")
        need(all(r["frozen_sha256"]==sha((out/"frozen.json").read_bytes()) for r in reports.values()),"heldout_frozen")
        ok=all(v["replay_margin"] and v["total_nonworsening"] for v in heldout.values())
    else:need(not any((out/("heldout-"+m+".json")).exists() for m in MODES),"NO_CHANGE_no_retry")
    r=dict(status="R19_SCOPED_SIGNED_REPLAY_DIAGNOSTIC_COMPLETE",training=f,heldout=heldout,
           next_trial_candidate="REVIEW_NATIVE_TYPED_VALIDATOR_INTEGRATION" if ok else "NO_CHANGE",
           no_change_preserved=not ok,whole_native_improvement_certified=False,
           historical_R18_censors_preserved=True,**FLAGS)
    put(out/"result.json",r);return r
if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd in ("train","heldout"):
        need(len(sys.argv)==6,"measure_arguments")
        r=measure(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],cmd)
    elif cmd=="freeze":
        out=Path(sys.argv[2]).resolve();r=derive(out);put(out/"frozen.json",r)
    elif cmd=="finish":r=finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
    print(json.dumps({"status":r["status"]},sort_keys=True))
