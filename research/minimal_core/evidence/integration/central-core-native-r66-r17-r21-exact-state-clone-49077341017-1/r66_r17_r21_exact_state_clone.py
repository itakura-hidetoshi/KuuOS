"""R21: exact fresh state copy at the original R22 step boundary.

Finite diagnostic with actual signed history. Only the z=json.loads(seal(s))
expression is replaced in the derived candidate. All remaining step AST,
replay, HMAC, journal chain, accepted-at and external checkpoint checks run.
Original R20 type-walk contract is installed identically in both arms.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast
from contextlib import contextmanager
import hashlib
import importlib.util
import json
import math
import os
from pathlib import Path
import pickle
import statistics
import struct
import subprocess
import sys
import threading
import time
import types
import zipfile

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
CORE_PATH="research/minimal_core/r22/lifecycle_common.py"
CORE_BLOB="2724d61bf605936d6fed48715a5c9215791dc265"
R19="r66_r17_r19_exact_json_type_walk.py"
R19_BLOB="a82684544ed941fa36be7f65fd89916432a89f24"
WALK_FILE="r66_r17_r20_type_walk_contract.py"
WALK_BLOB="d052421392bfa53ed9f4f014d249bab2a2fae0b5"
MODEL_FILE="r66_r17_r15_active_experiment_model.py"
MODEL_BLOB="180d848f60aa26ac81f1ffda6cd7d06e597a856f"
MODES=("normal","optimized")
ORDERS=("observed","reversed")
ARMS=("control","candidate")
ROUNDS=6
REPEATS=32
DEPTH=24
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    full_original_native_oracle_completed=False,native_cycle_executed=False,native_cycle_adoption=False,
    headroom_135_certified=False,active_now=False,future_only=True,current_reads_skipped=False,
    qualification_results_cached=False,extra_result_cache_entries=0)
def need(v,why):
    if not v:raise ValueError("r21_clone:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def file(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"file:"+p.name);return p.read_bytes()
def read(p):return json.loads(file(p))
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(name,pin):
    p=HERE.with_name(name);b=file(p);need(blob(b)==pin,"pin:"+name)
    spec=importlib.util.spec_from_file_location("r21_"+name[:-3],p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
class Outside(Exception):pass
NONE=type(None)
def text_value(v):
    # UTF-8 validity is part of the original ensure_ascii=False seal.
    if not v.isascii():v.encode("utf-8","strict")
    return v
def clone(v,depth=DEPTH):
    """Fresh mutable tree, original canonical sorted key order, exact types.
    No memo, no result cache. Out-of-domain input restarts original operation.
    """
    t=type(v)
    if t is str:return text_value(v)
    if t is bool or t is NONE:return v
    if t is int:
        if v.bit_length()>1024:raise Outside
        return v
    if t is float:
        if not math.isfinite(v):raise Outside
        return v
    if t is list:
        if depth==0:raise Outside
        return [clone(x,depth-1) for x in v]
    if t is dict:
        if depth==0:raise Outside
        for k in v:
            if type(k) is not str:raise Outside
            text_value(k)
        return {k:clone(v[k],depth-1) for k in sorted(v)}
    raise Outside

def equal(a,b):
    if type(a) is not type(b):return False
    t=type(a)
    if t is dict:
        return list(a)==list(b) and all(equal(k,l) and equal(a[k],b[l]) for k,l in zip(a,b))
    if t is list or t is tuple:return len(a)==len(b) and all(equal(x,y) for x,y in zip(a,b))
    if t is float:return struct.pack("!d",a)==struct.pack("!d",b)
    return a==b
def mutable_ids(v):
    if type(v) is dict:return {id(v)}.union(*(mutable_ids(x) for x in v.values()))
    if type(v) is list:return {id(v)}.union(*(mutable_ids(x) for x in v))
    return set()
def outcome(fn,*args):
    try:return ("return",fn(*args))
    except Exception as e:return ("raise",type(e).__name__,e.args)
def same_outcome(a,b):return a[0]==b[0] and (equal(a[1],b[1]) if a[0]=="return" else a==b)

class Bound:
    def __init__(self,root,core,typed):
        self.root=root;self.core=core;self.typed=typed
        self.path=root/CORE_PATH;self.source=file(self.path);need(blob(self.source)==CORE_BLOB,"core_blob")
        self.original=core.step;self.replay=core.replay_rows
        self.seal=core.seal;self.auth=core.authenticate;self.tag=core.tag
        self.loads=json.loads;self.dumps=json.dumps
        self.owner=(os.getpid(),threading.get_ident())
        self.walk=load(WALK_FILE,WALK_BLOB).TypeWalk(root,typed)
        codes={c.co_name:c for c in compile(self.source,str(self.path),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts if type(c) is types.CodeType}
        for n,f in (("step",self.original),("replay_rows",self.replay),("authenticate",self.auth),("tag",self.tag)):
            need(type(f) is types.FunctionType and f.__globals__ is vars(core) and f.__code__==codes[n],"exact_original:"+n)
        self.original_code=self.original.__code__
        self.stamps={n:(getattr(core,n),getattr(core,n).__code__) for n in ("replay_rows","authenticate","tag")}
        tree=ast.parse(self.source);steps=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=="step"]
        need(len(steps)==1,"single_step")
        step=steps[0]
        original_ast=ast.dump(step,include_attributes=False)
        assignments=[n for n in ast.walk(step) if isinstance(n,ast.Assign) and len(n.targets)==1 and isinstance(n.targets[0],ast.Name) and n.targets[0].id=="z"]
        need(len(assignments)==1,"one_state_copy")
        target=assignments[0]
        expected=ast.parse("json.loads(seal(s))",mode="eval").body
        need(ast.dump(target.value,include_attributes=False)==ast.dump(expected,include_attributes=False),"exact_copy_expression")
        old_value=target.value
        replacement=ast.copy_location(ast.Call(func=ast.Name(id="_r21_fresh_copy",ctx=ast.Load()),args=[ast.Name(id="s",ctx=ast.Load())],keywords=[]),old_value)
        target.value=replacement
        unit=ast.fix_missing_locations(ast.Module(body=[step],type_ignores=[]))
        generated=compile(unit,str(self.path),"exec",dont_inherit=True,optimize=sys.flags.optimize)
        code=[c for c in generated.co_consts if type(c) is types.CodeType and c.co_name=="step"][0]
        target.value=old_value
        need(ast.dump(step,include_attributes=False)==original_ast,"all_other_step_AST_unchanged")
        self.candidate=types.FunctionType(code,vars(core),self.original.__name__,self.original.__defaults__)
        self.candidate.__kwdefaults__=self.original.__kwdefaults__
        self.candidate_code=self.candidate.__code__;self.calls=0;self.fallbacks=0
        self.active=False;self.clone_code=clone.__code__;self.text_code=text_value.__code__
        self.globals={"clone":clone,"text_value":text_value,"Outside":Outside,"math":math}
        def fresh(v):
            need(self.active and (os.getpid(),threading.get_ident())==self.owner
                 and core.step is self.candidate and core.seal is self.seal
                 and core.json is json and json.loads is self.loads and json.dumps is self.dumps
                 and clone.__code__ is self.clone_code and text_value.__code__ is self.text_code,
                 "live_clone_contract")
            self.calls+=1
            try:return clone(v)
            except (Outside,UnicodeError,RecursionError):
                self.fallbacks+=1
                return self.loads(self.seal(v))
        self.fresh=fresh;self.fresh_code=fresh.__code__
    def guard(self,arm):
        c=self.core
        need((os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1
             and file(self.path)==self.source and self.original.__code__ is self.original_code
             and self.candidate.__code__ is self.candidate_code and self.fresh.__code__ is self.fresh_code
             and c.step is (self.candidate if arm=="candidate" else self.original)
             and c.seal is self.seal and self.typed.seal is self.seal
             and c.json is json and json.loads is self.loads and json.dumps is self.dumps
             and all(getattr(c,n) is f and f.__code__ is code for n,(f,code) in self.stamps.items())
             and all(globals().get(k) is v for k,v in self.globals.items())
             and clone.__code__ is self.clone_code and text_value.__code__ is self.text_code
             and (c.__dict__.get("_r21_fresh_copy") is self.fresh if arm=="candidate" else "_r21_fresh_copy" not in c.__dict__),
             "source_and_transition_binding")
    @contextmanager
    def arm(self,arm):
        need(arm in ARMS and not self.active,"arm");self.guard("control")
        self.calls=self.fallbacks=0
        # Each experiment arm constructs a new owner-bound type-walk contract.
        w=load(WALK_FILE,WALK_BLOB).TypeWalk(self.root,self.typed)
        w.install()
        try:
            if arm=="candidate":
                self.core._r21_fresh_copy=self.fresh;self.core.step=self.candidate;self.active=True
            self.guard(arm);yield
            self.guard(arm);need(w.audit(),"R20_type_walk_retained")
        finally:
            try:
                if arm=="candidate":
                    need(self.core.step is self.candidate and self.core._r21_fresh_copy is self.fresh,"restore_owned_slots")
                    self.core.step=self.original;del self.core._r21_fresh_copy;self.active=False
            finally:need(w.close(),"R20_type_walk_restored")
        self.guard("control")

def finite_tests(b,seq):
    class S(str):pass
    class I(int):pass
    class D(dict):pass
    child=[1,True,{"z":"空","a":-0.0}]
    cases=[{},[],[child,child],{"z":2,"a":[None,False,"日本語",1.0,-0.0]},
           {"🟢":"e\u0301","\u0000":"\t"},0,True,-0.0,1.25,2**1023,
           {1:"bad"},{S("x"):1},D(a=1),I(1),float("nan"),float("inf"),"\ud800",
           {"x":(1,)},{"x":b"bad"},2**2048]
    deep=0
    for _ in range(40):deep=[deep]
    cases.append(deep)
    cycle=[];cycle.append(cycle)
    for i,v in enumerate(cases):
        with b.arm("control"):a=outcome(lambda x:b.loads(b.seal(x)),v)
        with b.arm("candidate"):c=outcome(b.fresh,v)
        need(same_outcome(a,c),"exact_copy_or_refusal:"+str(i))
        if c[0]=="return":need(not mutable_ids(v)&mutable_ids(c[1]),"no_mutable_alias")
    with b.arm("candidate"):
        z=b.fresh([child,child]);need(z[0] is not z[1] and z[0][2] is not z[1][2],"independent_alias_expansion")
        z[0][2]["a"]=1;need(child[2]["a"]==-0.0 and struct.pack("!d",z[1][2]["a"])==struct.pack("!d",-0.0),"mutation_isolation")
    with b.arm("control"):a=outcome(lambda x:b.loads(b.seal(x)),cycle)
    with b.arm("candidate"):c=outcome(b.fresh,cycle)
    need(a[0]==c[0]=="raise" and a[1]==c[1]=="RecursionError","cyclic_refusal_class")
    refusals=0
    for item in seq:
        for index in (3,5,"tip"):
            args=list(item["args"])
            if index=="tip":args[5]="0"*64
            else:
                rows=list(args[4]);r=list(rows[0]);r[index]="0"*len(r[index]);rows[0]=tuple(r);args[4]=rows
            with b.arm("control"):a=outcome(b.replay,*args)
            with b.arm("candidate"):c=outcome(b.replay,*args)
            need(a==c and a[0]=="raise","signed_refusal");refusals+=1
    return dict(copy_outcome_cases=len(cases),cyclic_refusal_class=True,mutable_alias_isolation=True,
                signed_refusals=refusals,original_step_other_AST_retained=True,universal_exception_equivalence_claimed=False)

def materialize_historical(root,archive,s):
    # Exact original R23 pack, older three roots were not R19/R20 cohorts.
    core,typed,run,codec=s._modules(root)
    b=file(archive);need(sha(b)==s.R23_ZIP_SHA256,"R23_archive_sha")
    with zipfile.ZipFile(archive) as a:
        need(a.testzip() is None and len(a.namelist())==12,"R23_inventory")
        inputs={n:a.read(n) for n in s.INPUTS}
    need(all(sha(inputs[n])==pin for n,pin in s.INPUTS.items()),"R23_member_pins")
    image=json.loads(inputs["memory-image.json"]);inventory=json.loads(inputs["root-inventory.json"])
    seq=[];pins={}
    for label,mode,prefix,nrows in (("r18-initial","r18","r18 fixture ",14),("r18-independent","r18","r18 fixture ",14),("r21","r21","r21 fixture ",16)):
        values={}
        for kind in ("basis","journal","memorial"):
            key=label+"/"+kind;v=codec.unpack(image,key,inventory[key]["sha256"])
            need(type(v) is bytes and sha(v)==inventory[key]["sha256"],"historical_root_bytes:"+key)
            values[kind]=v;pins[key]=sha(v)
        basis=json.loads(values["basis"]);items=[json.loads(x) for x in values["journal"].splitlines()]
        need(len(items)==nrows,"historical_row_count")
        keys=run.keys(prefix);core.checked_keys(keys);policy=items[0]["body"]["policy"];tip=items[-1]["ref"]
        expected_archive=core.replay_archive(basis,mode,policy,keys,values["journal"],
            expected_basis=core.h(core.seal(basis)),expected_tip=tip,expected_archive_sha256=sha(values["journal"]))
        need(expected_archive["state"]["memorial"]==json.loads(values["memorial"])
             and expected_archive["admission_allowed"] is False and expected_archive["rows"]==nrows,"historical_original_archive")
        rows=[(r["seq"],r["ref"],core.seal(r["body"]),r["tag"],r["accepted_at"],r["acceptance_tag"]) for r in items]
        args=(basis,core.profile_for(basis,mode),policy,keys,rows,tip);expected=core.replay_rows(*args)
        need(expected[0]==expected_archive["state"] and expected[1]==tip and len(expected[3])==nrows,"historical_original_replay")
        seq.append(dict(label=label,args=args,expected=expected,journal_sha256=sha(values["journal"])))
    return core,typed,seq,dict(journal_sha256={v["label"]:v["journal_sha256"] for v in seq},unpacked_roots=pins,
        full_journal_rows=44,older_R23_roots=True,policy_and_tip_from_fixed_archive_bytes=True,
        additional_independent_policy_certificate_claimed=False)

def measure(root,archive,out,mode,phase):
    need(mode in MODES and phase in ("train","heldout","historical") and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    need(git(root,"rev-parse","HEAD").decode().strip()==ROOT and git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"fixed_root")
    prior=read(out/"prior-audit.json");need(prior["status"]=="R20_SAVED_EVIDENCE_REAUDITED","prior")
    old=load(R19,R19_BLOB);s=old.selector()
    plan=None
    if phase!="train":
        plan=read(out/"frozen.json");need(plan==derive(out) and plan["selected"]=="STATE_CLONE","frozen_admission")
    if phase=="historical":core,typed,seq,inputs=materialize_historical(root,archive,s)
    else:
        core,typed,seq,_,inputs=s._materialize(root,archive,phase,() if plan is None else plan["training_acceptance_sha256"])
    if plan:need(not set(inputs["journal_sha256"].values())&set(plan["training_journal_sha256"].values()),"whole_journal_disjoint")
    b=Bound(root,core,typed);faults=finite_tests(b,seq);rows=[]
    for order in ORDERS:
        items=seq if order=="observed" else list(reversed(seq))
        expected=[v["expected"] for _ in range(REPEATS) for v in items]
        before=pickle.dumps([v["args"] for v in items],protocol=5)
        expected_steps=REPEATS*sum(len(v["args"][4]) for v in items)
        for i in range(ROUNDS):
            arms=ARMS if i%2==0 else ARMS[::-1];times={};clone_counts=None
            for arm in arms:
                start=time.process_time_ns()
                with b.arm(arm):
                    t=time.process_time_ns()
                    values=[core.replay_rows(*v["args"]) for _ in range(REPEATS) for v in items]
                    replay=time.process_time_ns()-t
                total=time.process_time_ns()-start
                need(len(values)==len(expected) and all(equal(v,x) for v,x in zip(values,expected))
                     and all(v is not x for v,x in zip(values,expected))
                     and pickle.dumps([v["args"] for v in items],protocol=5)==before
                     and 0<replay<=total,"exact_signed_replay_and_unchanged_input")
                if arm=="candidate":
                    need(b.calls==expected_steps and 0<=b.fallbacks<=b.calls,"actual_step_copy_count")
                    clone_counts=dict(calls=b.calls,fallbacks=b.fallbacks)
                else:need(b.calls==b.fallbacks==0,"original_copy_retained")
                times[arm]=dict(replay_cpu_ns=replay,total_cpu_ns=total)
            rows.append(dict(order=order,round=i,arm_order=list(arms),times=times,
                replays=len(expected),expected_steps=expected_steps,candidate_clones=clone_counts,
                exact_typed_ordered_outputs=True))
    r=dict(status="PASS",phase=phase,mode=mode,boot=boot(),runner=os.environ["RUNNER_NAME"],
        source_blob=blob(file(HERE)),fixed_root=ROOT,fixed_tree=TREE,prior_sha256=sha(file(out/"prior-audit.json")),
        inputs=inputs,frozen_sha256=None if plan is None else sha(file(out/"frozen.json")),
        rows=rows,faults=faults,R20_type_walk_both_arms=True,observer_wrappers_installed=False,
        all_authentication_and_original_replay_executed=True,one_copy_expression_only=True,
        no_cached_state_results=True,**FLAGS)
    put(out/(phase+"-"+mode+".json"),r);return r
def summaries(out,phase):
    reports={};stats={}
    for mode in MODES:
        p=out/(phase+"-"+mode+".json");r=read(p);reports[mode]=r
        need(r["status"]=="PASS" and r["mode"]==mode and r["phase"]==phase
             and r["source_blob"]==blob(file(HERE)) and r["prior_sha256"]==sha(file(out/"prior-audit.json"))
             and r["fixed_root"]==ROOT and r["fixed_tree"]==TREE and all(r[k]==v for k,v in FLAGS.items()),"report")
        for order in ORDERS:
            rows=[x for x in r["rows"] if x["order"]==order]
            need(len(rows)==ROUNDS and all(x["round"]==i and x["arm_order"]==list(ARMS if i%2==0 else ARMS[::-1])
                and x["candidate_clones"]["calls"]==x["expected_steps"] and x["exact_typed_ordered_outputs"]
                and x["replays"]==REPEATS*(3 if phase=="historical" else 2) for i,x in enumerate(rows)),"paired_counts")
            med={a:{k:statistics.median(x["times"][a][k] for x in rows) for k in ("replay_cpu_ns","total_cpu_ns")} for a in ARMS}
            need(all(x>0 for v in med.values() for x in v.values()),"positive_cpu")
            stats[mode+"-"+order]=dict(medians=med,
                replay_gain=1-med["candidate"]["replay_cpu_ns"]/med["control"]["replay_cpu_ns"],
                pass_margin=med["candidate"]["replay_cpu_ns"]*100<=med["control"]["replay_cpu_ns"]*95,
                total_nonworsening=med["candidate"]["total_cpu_ns"]<=med["control"]["total_cpu_ns"],
                paired_replay_improvements=sum(x["times"]["candidate"]["replay_cpu_ns"]<x["times"]["control"]["replay_cpu_ns"] for x in rows),
                clone_calls=sum(x["candidate_clones"]["calls"] for x in rows),fallbacks=sum(x["candidate_clones"]["fallbacks"] for x in rows))
    a,b=(reports[m] for m in MODES)
    need(a["inputs"]==b["inputs"] and a["boot"]==b["boot"] and a["runner"]==b["runner"],"same_input_runner")
    return reports,stats
def derive(out):
    reports,stats=summaries(out,"train")
    ok=all(v["pass_margin"] and v["total_nonworsening"] for v in stats.values())
    # Use the retained finite active-inference information calculation for
    # future experiment selection. Likelihoods are explicit hypotheses, not
    # estimates from correlated timing rows. One conjunctive observation only.
    model=load(MODEL_FILE,MODEL_BLOB)
    prior=[.5,.5];likelihood=[[.2,.8],[.8,.2]]
    posterior,mass=model.bayes_update(prior,[v[1 if ok else 0] for v in likelihood])
    metrics=model.information_metrics(posterior,likelihood,[.5,.5])
    # An independent empirical gate remains mandatory. Model is advisory,
    # never a permission or proof. No posterior is activated in this cycle.
    return dict(status="PROVISIONAL" if ok else "NO_CHANGE",selected="STATE_CLONE" if ok else None,
        training_acceptance_sha256=reports["normal"]["inputs"]["measured_acceptance_sha256"],
        training_journal_sha256=reports["normal"]["inputs"]["journal_sha256"],
        training_sha256={m:sha(file(out/("train-"+m+".json"))) for m in MODES},stats=stats,
        active_experiment=dict(prior=prior,declared_likelihood=likelihood,posterior=list(posterior),
            predictive_mass=mass,information=metrics,model_blob=MODEL_BLOB,
            observation="one conjunction of four training coordinates",correlated_rows_multiplied=False,
            likelihood_empirically_calibrated=False,decision_gate_is_empirical=True,active_now=False,future_only=True),**FLAGS)
def finish(out):
    f=read(out/"frozen.json");need(f==derive(out),"frozen_rederive")
    comparisons={};admit=False
    if f["selected"]:
        journals=set(f["training_journal_sha256"].values())
        for phase in ("heldout","historical"):
            reports,stats=summaries(out,phase)
            need(all(r["frozen_sha256"]==sha(file(out/"frozen.json")) for r in reports.values()),"frozen_binding")
            keys=set(reports["normal"]["inputs"]["journal_sha256"].values())
            need(not journals&keys,"disjoint_phase_journals");journals|=keys;comparisons[phase]=stats
        admit=all(v["pass_margin"] and v["total_nonworsening"] for x in comparisons.values() for v in x.values())
    else:need(not any((out/(p+"-"+m+".json")).exists() for p in ("heldout","historical") for m in MODES),"NO_CHANGE_no_retry")
    result=dict(status="R21_SCOPED_FRESH_STATE_COPY_DIAGNOSTIC_COMPLETE",training=f,heldout=comparisons,
        next_trial_candidate="REVIEW_GUARDED_NATIVE_STATE_COPY" if admit else "NO_CHANGE",
        old_R20_censors_retained=True,whole_native_performance_certified=False,
        local_R20_walk_same_both_arms=True,additional_historical_roots_not_R19_R20_trial_cohorts=True,
        independent_data_claimed=False,**FLAGS)
    put(out/"result.json",result);return result
if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd in ("train","heldout","historical"):
        need(len(sys.argv)==6,"measure_args");r=measure(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],cmd)
    elif cmd=="freeze":
        out=Path(sys.argv[2]).resolve();r=derive(out);put(out/"frozen.json",r)
    elif cmd=="finish":r=finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
    print(json.dumps({"status":r["status"]},sort_keys=True))
