"""R22: private path-copy versioning inside original R22 signed replay.

Exact fixed step AST, copy only mutable write paths, normalize newly introduced
subtrees using original JSON roundtrip. Final transition runs the original step.
No live database, persistent cache, skipped authentication, or universal proof.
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
    if not v:raise ValueError("r22_path_copy:"+why)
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
    spec=importlib.util.spec_from_file_location("r22_"+name[:-3],p)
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

# The original step's only writes below z's first level, identified from its
# fixed AST. GRAVE is deliberately outside the private sharing domain.
DETACH={"HARVEST":("components",),"FADE":(),"LEASE":("leases","used_leases"),
        "RELEASE":("leases",),"REVIEW":(),"APPROVE":(),"CLOSE":(),"OBSERVE":("observations",)}
DIRTY={"HARVEST":("components",),"FADE":("phase",),"LEASE":("leases","used_leases"),
       "RELEASE":("leases",),"REVIEW":("review","approval"),"APPROVE":("approval",),
       "CLOSE":("phase","closed_at","successor_selected"),"OBSERVE":("observations","phase","successor_selected")}
STATE_FIELDS=("approval","closed_at","components","leases","memorial","new_identity",
              "observations","old_identity","phase","review","successor_selected","used_leases")
def zpath(node):
    out=[]
    while isinstance(node,ast.Subscript):
        k=node.slice;out.append(k.value if isinstance(k,ast.Constant) and type(k.value) is str else "*")
        node=node.value
    return tuple(reversed(out)) if isinstance(node,ast.Name) and node.id=="z" else None

def write_sets(step):
    # Check the entire pinned branch chain, not an inferred runtime trace.
    branches=[n for n in step.body if isinstance(n,ast.If)]
    need(len(branches)==1,"one_operation_chain")
    branch=branches[0];seen={}
    while True:
        t=branch.test
        need(isinstance(t,ast.Compare) and isinstance(t.left,ast.Name) and t.left.id=="op"
             and len(t.ops)==1 and isinstance(t.ops[0],ast.Eq)
             and len(t.comparators)==1 and isinstance(t.comparators[0],ast.Constant)
             and type(t.comparators[0].value) is str,"operation_branch")
        op=t.comparators[0].value;writes=set()
        need(op not in seen,"unique_operation_branch")
        for statement in branch.body:
            for n in ast.walk(statement):
                if isinstance(n,(ast.Assign,ast.AnnAssign,ast.AugAssign,ast.Delete)):
                    targets=n.targets if isinstance(n,(ast.Assign,ast.Delete)) else [n.target]
                    for target in targets:
                        path=zpath(target)
                        if path is not None:
                            need(len(path)>0,"no_rebind_z")
                            writes.add(path[0])
                if isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute):
                    path=zpath(n.func.value)
                    if path is not None:
                        need(n.func.attr in ("append","update"),"known_z_mutator")
                        if path:writes.add(path[0])
                        else:
                            need(n.func.attr=="update" and not n.args
                                 and all(k.arg is not None for k in n.keywords),"named_top_level_update")
                            writes.update(k.arg for k in n.keywords)
        seen[op]=tuple(sorted(writes))
        if len(branch.orelse)==1 and isinstance(branch.orelse[0],ast.If):branch=branch.orelse[0]
        else:break
    expected={k:tuple(sorted(v)) for k,v in DIRTY.items()}
    expected["GRAVE"]=("memorial","phase")
    need(seen==expected,"exact_original_write_sets")
    return seen

def aliases(value):
    # Mutable aliases only. Strings and other immutable object identities are
    # not part of this finite observable boundary.
    seen={}
    def visit(v,path):
        if type(v) not in (dict,list):return
        seen.setdefault(id(v),[]).append(path)
        if type(v) is dict:
            for k,x in v.items():visit(x,path+(("key",k),))
        else:
            for i,x in enumerate(v):visit(x,path+(("index",i),))
    visit(value,())
    return sorted((paths for paths in seen.values() if len(paths)>1),key=repr)

class Bound:
    """Fixture-confined replay. No persistent result cache, no live DB access."""
    def __init__(self,root,core,typed,sequence):
        self.root=root;self.core=core;self.typed=typed
        self.path=root/CORE_PATH;self.source=file(self.path);need(blob(self.source)==CORE_BLOB,"core_blob")
        self.original=core.step;self.replay=core.replay_rows
        self.seal=core.seal;self.auth=core.authenticate;self.tag=core.tag
        self.loads=json.loads;self.dumps=json.dumps
        self.owner=(os.getpid(),threading.get_ident())
        self.fixtures=[tuple(item["args"][:4]) for item in sequence]
        self.fixture_bytes=pickle.dumps(self.fixtures,protocol=5)
        codes={c.co_name:c for c in compile(self.source,str(self.path),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts if type(c) is types.CodeType}
        self.stamps={}
        for n in ("step","replay_rows","authenticate","tag","initial","require","h"):
            f=getattr(core,n)
            need(type(f) is types.FunctionType and f.__globals__ is vars(core) and f.__code__==codes[n],"exact_original:"+n)
            self.stamps[n]=(f,f.__code__)
        self.original_code=self.original.__code__;self.replay_code=self.replay.__code__
        tree=ast.parse(self.source);steps=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=="step"]
        need(len(steps)==1,"single_step")
        step=steps[0];self.write_sets=write_sets(step);original_ast=ast.dump(step,include_attributes=False)
        assignments=[n for n in ast.walk(step) if isinstance(n,ast.Assign) and len(n.targets)==1 and isinstance(n.targets[0],ast.Name) and n.targets[0].id=="z"]
        need(len(assignments)==1,"one_state_copy")
        target=assignments[0]
        expected=ast.parse("json.loads(seal(s))",mode="eval").body
        need(ast.dump(target.value,include_attributes=False)==ast.dump(expected,include_attributes=False),"exact_copy_expression")
        old_value=target.value
        target.value=ast.copy_location(ast.Call(func=ast.Name(id="_r22_private_copy",ctx=ast.Load()),args=[ast.Name(id="s",ctx=ast.Load()),ast.Name(id="p",ctx=ast.Load())],keywords=[]),old_value)
        unit=ast.fix_missing_locations(ast.Module(body=[step],type_ignores=[]))
        generated=compile(unit,str(self.path),"exec",dont_inherit=True,optimize=sys.flags.optimize)
        code=[c for c in generated.co_consts if type(c) is types.CodeType and c.co_name=="step"][0]
        target.value=old_value
        need(ast.dump(step,include_attributes=False)==original_ast,"all_other_step_AST_unchanged")
        self.candidate=types.FunctionType(code,vars(core),self.original.__name__,self.original.__defaults__)
        self.candidate.__kwdefaults__=self.original.__kwdefaults__
        self.candidate_code=self.candidate.__code__
        self.active=self.in_run=self.disabled=False;self.last=None;self.remaining=0
        self.shadow=False;self.shadow_checks=0;self.shadow_shared_edges=0
        self.shadow_detached_checks=0;self.replay_invocations=0
        self.reset()
        self.copy_hook=self.copy_state
        self.dispatch_hook=self.dispatch
        self.method_codes={n:getattr(type(self),n).__code__ for n in ("run","dispatch","copy_state","normalize","canon")}
        self.contract_bytes=file(HERE)
    def reset(self):
        self.calls=self.fallbacks=self.initial_copies=self.shared_steps=self.final_original=0
        self.shared_edges=self.detached_fields=self.dirty_normalizations=self.replay_invocations=0
    def canon(self,v):return self.loads(self.seal(v))
    def copy_state(self,s,p):
        need(self.in_run and self.active and not self.disabled and self.remaining>0
             and (self.last is None or s is self.last),"private_state_identity")
        if self.last is None:
            self.initial_copies+=1
            return self.canon(s)
        need(type(s) is dict and tuple(s)==STATE_FIELDS,"canonical_private_state")
        op=p["op"];z=s.copy()
        for field in DETACH[op]:
            value=s[field];need(type(value) in (dict,list),"mutable_write_domain:"+field)
            z[field]=value.copy()
        self.shared_steps+=1;self.shared_edges+=len(s)-len(DETACH[op])
        self.detached_fields+=len(DETACH[op])
        return z
    def normalize(self,z,p):
        """Canonicalize only newly introduced data and mutated container keys.
        Existing descendants are private canonical values from the prior step.
        The original JSON roundtrip is used for new subtrees, not R21's declined
        fresh-tree-clone candidate. Do not retain p or any cached validation.
        """
        op=p["op"]
        if op=="HARVEST":
            z["components"][-1]=self.canon(z["components"][-1]);self.dirty_normalizations+=1
        elif op=="LEASE":
            key=p["data"]["lease"]
            z["leases"][key]=self.canon(z["leases"][key])
            z["leases"]={k:z["leases"][k] for k in sorted(z["leases"])}
            self.dirty_normalizations+=1
        elif op=="REVIEW":
            z["review"]=self.canon(z["review"]);self.dirty_normalizations+=1
        elif op=="APPROVE":
            z["approval"]=self.canon(z["approval"]);self.dirty_normalizations+=1
        elif op=="OBSERVE":
            z["observations"][-1]=self.canon(z["observations"][-1]);self.dirty_normalizations+=1
        need(tuple(z)==STATE_FIELDS,"private_state_field_domain")
        return z
    def dispatch(self,s,p,b,accepted_at=None,*,profile):
        if not self.in_run:
            return self.original(s,p,b,accepted_at,profile=profile)
        need(self.active and (os.getpid(),threading.get_ident())==self.owner
             and self.core.step is self.dispatch_hook and self.remaining>0,"private_dispatch_owner")
        f=sys._getframe(1)
        try:need(f.f_code is self.replay_code and f.f_globals is vars(self.core),"original_replay_caller")
        finally:del f
        self.calls+=1;self.remaining-=1
        if self.remaining==0:
            self.final_original+=1
            # Restore original external mutability, aliasing and key ordering.
            result=self.original(s,p,b,accepted_at,profile=profile)
            self.last=None
            return result
        if self.disabled or p["op"] not in DETACH:
            self.disabled=True;self.last=None;self.fallbacks+=1
            return self.original(s,p,b,accepted_at,profile=profile)
        previous=self.last
        if self.shadow:
            before=pickle.dumps(s,protocol=5)
            reference=self.original(s,p,b,accepted_at,profile=profile)
            reference=self.canon(reference)
        # copy_state requires a non-final remaining row.
        result=self.candidate(s,p,b,accepted_at,profile=profile)
        if self.shadow and previous is not None:
            for field in STATE_FIELDS:
                if field not in DIRTY[p["op"]] and type(s[field]) in (dict,list):
                    need(result[field] is s[field],"actual_unchanged_branch_shared")
                    self.shadow_shared_edges+=1
                if field in DETACH[p["op"]]:
                    need(result[field] is not s[field],"actual_mutable_path_detached")
                    self.shadow_detached_checks+=1
        result=self.normalize(result,p)
        if self.shadow:
            need(pickle.dumps(s,protocol=5)==before and equal(result,reference),"private_version_from_scratch")
            self.shadow_checks+=1
        self.last=result
        return result
    def run(self,b,profile,policy,keys,rows,expected_tip=None):
        if not self.active:return self.replay(b,profile,policy,keys,rows,expected_tip)
        need(not self.in_run and self.last is None,"no_cross_invocation_state")
        # Exact R23 fixture arguments and built-in row containers only. The
        # identity gate confines the experiment; it is not authorization and
        # never suppresses any signed row check. Unknown contexts use originals.
        allowed=any(all(a is x for a,x in zip((b,profile,policy,keys),v)) for v in self.fixtures)
        if (not allowed or type(rows) not in (list,tuple) or len(rows)>128
                or any(type(r) is not tuple or len(r)!=6 or
                    tuple(type(x) for x in r)!=(int,str,bytes,str,int,str) for r in rows)):
            return self.replay(b,profile,policy,keys,rows,expected_tip)
        self.in_run=True;self.disabled=False;self.remaining=len(rows);self.replay_invocations+=1
        try:
            result=self.replay(b,profile,policy,keys,rows,expected_tip)
            need(self.remaining==0 and self.last is None,"private_state_released_before_return")
            return result
        finally:
            self.last=None;self.remaining=0;self.disabled=False;self.in_run=False
    def guard(self,arm):
        c=self.core
        need((os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1
             and not self.in_run and self.last is None and self.remaining==0
             and file(self.path)==self.source and file(HERE)==self.contract_bytes
             and self.original.__code__ is self.original_code and self.candidate.__code__ is self.candidate_code
             and c.step is (self.dispatch_hook if arm=="candidate" else self.original)
             and c.seal is self.seal and self.typed.seal is self.seal
             and c.json is json and json.loads is self.loads and json.dumps is self.dumps
             and all((getattr(c,n) is fn and fn.__code__ is code) for n,(fn,code) in self.stamps.items() if n!="step")
             and all(getattr(type(self),n).__code__ is code for n,code in self.method_codes.items())
             and pickle.dumps(self.fixtures,protocol=5)==self.fixture_bytes
             and (c.__dict__.get("_r22_private_copy") is self.copy_hook if arm=="candidate" else "_r22_private_copy" not in c.__dict__),
             "source_owner_fixture_and_transition_binding")
    @contextmanager
    def arm(self,arm):
        need(arm in ARMS and not self.active,"arm");self.guard("control");self.reset()
        w=load(WALK_FILE,WALK_BLOB).TypeWalk(self.root,self.typed);w.install()
        try:
            if arm=="candidate":
                self.core._r22_private_copy=self.copy_hook;self.core.step=self.dispatch_hook;self.active=True
            self.guard(arm);yield
            self.guard(arm);need(w.audit(),"R20_type_walk_retained")
        finally:
            try:
                if arm=="candidate":
                    need(self.core.step is self.dispatch_hook and self.core._r22_private_copy is self.copy_hook,"restore_owned_slots")
                    self.core.step=self.original;del self.core._r22_private_copy;self.active=False
            finally:need(w.close(),"R20_type_walk_restored")
        self.guard("control")

def finite_tests(b,seq):
    prefix_checks=alias_checks=0;refusals=0;unknown_checks=0
    # Full reference comparison for every prefix, including an empty journal.
    # The shadow also checks every private predecessor remains unchanged.
    for item in seq:
        args=list(item["args"]);rows=args[4]
        for length in range(len(rows)+1):
            a=list(args);a[4]=rows[:length];a[5]=None if length==0 else rows[length-1][1]
            with b.arm("control"):old=b.run(*a)
            with b.arm("candidate"):
                b.shadow=True
                try:new=b.run(*a)
                finally:b.shadow=False
            need(equal(old,new),"every_prefix_from_scratch")
            need(aliases([old[0],a[0],a[1]])==aliases([new[0],a[0],a[1]]),"observable_mutable_alias_graph")
            prefix_checks+=1;alias_checks+=1
        for index in (0,3,4,5,"tip","truncation"):
            a=list(args)
            if index=="tip":a[5]="0"*64
            elif index=="truncation":a[4]=rows[:-1]
            else:
                r=list(rows[0])
                r[index]=r[index]+1000000 if index in (0,4) else "0"*len(r[index])
                a[4]=[tuple(r)]+rows[1:]
            with b.arm("control"):old=outcome(b.run,*a)
            with b.arm("candidate"):new=outcome(b.run,*a)
            need(old==new and old[0]=="raise","signed_or_tip_refusal");refusals+=1
        # Valid signatures over a deliberately invalid first transition.
        # Only fixture keys are used, never production credentials.
        a=list(args);r=list(rows[0]);doc=json.loads(r[2]);doc["data"]={}
        if doc["op"]=="FADE":doc["data"]={"invalid":True}
        r[2]=b.seal(doc);r[1]=b.core.h(r[2]);r[3]=b.core.tag(a[3][doc["role"]],r[2])
        r[5]=b.core.tag(a[3]["executor"],b.seal([a[2],r[0],r[1],r[4]]))
        a[4]=[tuple(r)];a[5]=r[1]
        with b.arm("control"):old=outcome(b.run,*a)
        with b.arm("candidate"):new=outcome(b.run,*a)
        need(old==new and old[0]=="raise","authenticated_invalid_transition_refused");refusals+=1
        # A context outside the confined fixture has no path-copy admission.
        a=list(args);a[1]=b.canon(a[1])
        with b.arm("control"):old=b.run(*a)
        with b.arm("candidate"):
            new=b.run(*a);need(b.calls==b.shared_steps==0,"unknown_context_original")
        need(equal(old,new),"unknown_context_same_result");unknown_checks+=1
        with b.arm("candidate"):
            x=b.run(*args);x[0]["leases"]["diagnostic_only"]=True
            y=b.run(*args);need("diagnostic_only" not in y[0]["leases"] and equal(y,item["expected"]),"cross_invocation_mutation_isolated")
    need(b.shadow_checks>0 and b.shadow_shared_edges>0 and b.shadow_detached_checks>0,"actual_private_versions_tested")
    return dict(every_prefix_from_scratch=prefix_checks,observable_alias_graphs=alias_checks,
                intermediate_version_comparisons=b.shadow_checks,
                observed_shared_mutable_branches=b.shadow_shared_edges,
                detached_mutable_path_checks=b.shadow_detached_checks,
                signed_and_transition_refusals=refusals,unknown_context_original_replays=unknown_checks,
                cross_invocation_mutation_isolated=True,original_write_sets=b.write_sets,
                final_original_step=True,universal_refinement_claimed=False)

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
    prior=read(out/"prior-audit.json");need(prior["status"]=="R21_NO_CHANGE_AND_R20_REAUDITED","prior")
    old=load(R19,R19_BLOB);s=old.selector()
    plan=None
    if phase!="train":
        plan=read(out/"frozen.json");need(plan==derive(out) and plan["selected"]=="PRIVATE_PATH_COPY","frozen_admission")
    if phase=="historical":core,typed,seq,inputs=materialize_historical(root,archive,s)
    else:
        core,typed,seq,_,inputs=s._materialize(root,archive,phase,() if plan is None else plan["training_acceptance_sha256"])
    if plan:need(not set(inputs["journal_sha256"].values())&set(plan["training_journal_sha256"].values()),"whole_journal_disjoint")
    b=Bound(root,core,typed,seq);faults=finite_tests(b,seq);rows=[]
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
                    values=[b.run(*v["args"]) for _ in range(REPEATS) for v in items]
                    replay=time.process_time_ns()-t
                total=time.process_time_ns()-start
                need(len(values)==len(expected) and all(equal(v,x) for v,x in zip(values,expected))
                     and all(v is not x for v,x in zip(values,expected))
                     and pickle.dumps([v["args"] for v in items],protocol=5)==before
                     and 0<replay<=total,"exact_signed_replay_and_unchanged_input")
                if arm=="candidate":
                    need(b.calls==expected_steps and b.final_original==len(expected)
                         and b.calls==b.initial_copies+b.shared_steps+b.final_original+b.fallbacks
                         and b.shared_steps>0 and b.shared_edges>0 and b.replay_invocations==len(expected)
                         and b.last is None,"actual_path_copy_count")
                    clone_counts=dict(calls=b.calls,fallbacks=b.fallbacks,initial_copies=b.initial_copies,
                        shared_steps=b.shared_steps,final_original=b.final_original,
                        shared_edges=b.shared_edges,detached_fields=b.detached_fields,
                        dirty_normalizations=b.dirty_normalizations)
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
        no_cached_state_results=True,private_versions_not_exposed=True,
        R21_NO_CHANGE_preserved=True,final_original_step=True,**FLAGS)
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
                clone_calls=sum(x["candidate_clones"]["calls"] for x in rows),fallbacks=sum(x["candidate_clones"]["fallbacks"] for x in rows),
                shared_steps=sum(x["candidate_clones"]["shared_steps"] for x in rows),
                shared_edges=sum(x["candidate_clones"]["shared_edges"] for x in rows),
                final_original_steps=sum(x["candidate_clones"]["final_original"] for x in rows))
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
    return dict(status="PROVISIONAL" if ok else "NO_CHANGE",selected="PRIVATE_PATH_COPY" if ok else None,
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
    result=dict(status="R22_SCOPED_PRIVATE_PATH_COPY_DIAGNOSTIC_COMPLETE",training=f,heldout=comparisons,
        next_trial_candidate="REVIEW_GUARDED_PRIVATE_REPLAY_PATH_COPY" if admit else "NO_CHANGE",
        old_R20_censors_retained=True,R21_NO_CHANGE_preserved=True,whole_native_performance_certified=False,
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
