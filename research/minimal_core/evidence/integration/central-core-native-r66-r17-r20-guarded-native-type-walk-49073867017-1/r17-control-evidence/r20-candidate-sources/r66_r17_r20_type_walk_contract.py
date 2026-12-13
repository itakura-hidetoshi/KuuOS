"""R20 owner-bound exact R19 typed JSON walk. Original seal stays in use.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import builtins
import hashlib
import importlib.util
import os
from pathlib import Path
import sys
import threading
import types

HERE=Path(__file__).resolve()
R19="r66_r17_r19_exact_json_type_walk.py"
R19_BLOB="a82684544ed941fa36be7f65fd89916432a89f24"
TYPED="research/minimal_core/r3/typed_handoff_adapter.py"
TYPED_BLOB="2bb836f8c4970adc56c27d18b465452046af6093"
MAX=(1<<63)-1
SCHEMA="r66-r17-r20-type-walk-contract-v1"
def need(ok,why):
    if not ok:raise ValueError("r20_type_walk:"+why)
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def source(p,pin):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"source_path")
    data=p.read_bytes();need(blob(data)==pin,"source_blob:"+p.name);return data
def load_r19():
    p=HERE.with_name(R19);b=source(p,R19_BLOB)
    spec=importlib.util.spec_from_file_location("r20_exact_R19_walk",p)
    m=importlib.util.module_from_spec(spec)
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m))
    return m,b
class TypeWalk:
    def __init__(self,root,typed):
        self.root=Path(root).resolve();self.typed=typed
        self.pid,self.thread=os.getpid(),threading.get_ident()
        self.path=self.root/TYPED;self.original_source=source(self.path,TYPED_BLOB)
        self.own=HERE.read_bytes();self.own_blob=blob(self.own)
        self.module,self.r19_source=load_r19()
        self.walk=self.module.walk;self.walk_code=self.walk.__code__
        self.outside=self.module.OutsideCandidateDomain
        self.original=typed._json_type;self.original_code=self.original.__code__
        expected=[c for c in compile(self.original_source,str(self.path),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts if type(c) is types.CodeType and c.co_name=="_json_type"]
        need(len(expected)==1 and self.original_code==expected[0]
             and self.original.__globals__ is vars(typed) and self.original.__builtins__ is vars(builtins)
             and self.original.__defaults__ is self.original.__kwdefaults__ is self.original.__closure__ is None
             and self.original.__module__==typed.__name__ and sys.modules.get(typed.__name__) is typed
             and self.module.DEPTH==24,"original_and_candidate_code")
        self.names=("type","dict","list","str","int","float","bool","any","Conflict")
        self.semantic={name:vars(typed).get(name,vars(builtins).get(name)) for name in self.names}
        self.walk_names=("type","dict","list","str","int","float","bool","_NONE","OutsideCandidateDomain","walk")
        self.walk_semantic={name:vars(self.module).get(name,vars(builtins).get(name)) for name in self.walk_names}
        ns=dict(vars(typed));self.fallback=types.FunctionType(self.original_code,ns,self.original.__name__)
        ns["_json_type"]=self.fallback
        self.active=False;self.installed_once=False;self.obstructions=set()
        self.calls=self.fallback_calls=0
        walk,outside,fallback=self.walk,self.outside,self.fallback
        def candidate(value):
            if not self.active or os.getpid()!=self.pid or threading.get_ident()!=self.thread:
                return fallback(value)
            if self.calls==MAX:
                self.obstructions.add("counter_saturated")
                raise ValueError("r20_type_walk:counter_saturated")
            self.calls+=1
            if (self.typed._json_type is not candidate or self.original.__code__ is not self.original_code
                    or walk.__code__ is not self.walk_code or self.module.walk is not walk
                    or self.module.OutsideCandidateDomain is not outside
                    or self.fallback is not fallback or fallback.__code__ is not self.original_code
                    or self.typed.Conflict is not self.semantic["Conflict"]):
                self.obstructions.add("live_callable_drift")
                raise ValueError("r20_type_walk:live_callable_drift")
            try:
                walk(value,24)
            except (outside,RecursionError):
                self.fallback_calls+=1
                return fallback(value)
        self.candidate=candidate;self.candidate_code=candidate.__code__
    def owner(self):
        return os.getpid()==self.pid and threading.get_ident()==self.thread
    def intact(self):
        try:
            return (sys.modules.get(self.typed.__name__) is self.typed
                and self.typed._json_type is (self.candidate if self.active else self.original)
                and self.original.__code__ is self.original_code
                and self.original.__globals__ is vars(self.typed)
                and self.original.__defaults__ is self.original.__kwdefaults__ is None
                and self.candidate.__code__ is self.candidate_code
                and self.walk.__code__ is self.walk_code and self.module.walk is self.walk
                and self.module.OutsideCandidateDomain is self.outside
                and self.fallback.__code__ is self.original_code
                and self.fallback.__globals__["_json_type"] is self.fallback
                and self.typed.Conflict is self.semantic["Conflict"])
        except (AttributeError,TypeError,KeyError):
            return False
    def audit(self):
        if not self.owner():return False
        try:
            good=(self.intact() and source(self.path,TYPED_BLOB)==self.original_source
                  and source(HERE.with_name(R19),R19_BLOB)==self.r19_source
                  and HERE.read_bytes()==self.own and not HERE.is_symlink()
                  and self.original.__builtins__ is self.fallback.__builtins__ is vars(builtins)
                  and self.walk.__builtins__ is vars(builtins)
                  and threading.active_count()==1
                  and all(vars(self.typed).get(k,vars(builtins).get(k)) is v for k,v in self.semantic.items())
                  and all(self.fallback.__globals__.get(k,vars(builtins).get(k)) is v for k,v in self.semantic.items())
                  and all(vars(self.module).get(k,vars(builtins).get(k)) is v for k,v in self.walk_semantic.items()))
        except (OSError,ValueError,AttributeError,TypeError,KeyError):
            good=False
        if not good:self.obstructions.add("source_or_semantic_drift")
        return good and not self.obstructions
    def install(self):
        need(self.owner() and not self.installed_once and not self.active and self.audit(),"installation")
        self.typed._json_type=self.candidate;self.active=self.installed_once=True
        if not self.audit():
            self.close()
            raise ValueError("r20_type_walk:installed_contract")
        return self
    def close(self):
        if not self.owner():return False
        before=self.audit()
        if self.typed._json_type is self.candidate:
            self.typed._json_type=self.original
        elif self.typed._json_type is not self.original:
            self.obstructions.add("foreign_replacement_not_overwritten")
            before=False
        self.active=False
        return self.audit() and before
    def report(self):
        need(self.owner(),"foreign_report")
        ok=self.audit()
        return dict(schema=SCHEMA,source_blob=self.own_blob,R19_walk_blob=R19_BLOB,
            original_typed_blob=TYPED_BLOB,owner_pid=self.pid,owner_thread=self.thread,
            installed=self.active,installed_once=self.installed_once,source_contract_ok=ok,
            obstructions=sorted(self.obstructions),calls=self.calls,fallback_calls=self.fallback_calls,
            max_depth=24,original_type_code_retained=True,original_seal_called_by_observer=True,
            fallback_executes_original_code=True,per_call_source_IO=False,inputs_or_results_retained=False,
            current_reads_skipped=False,qualification_results_cached=False,authority=False,
            generic_exception_equivalence_claimed=False)
def validate_report(row,identity,installed,previous=None):
    need(type(row) is dict and row["schema"]==SCHEMA
         and row["source_blob"]==blob(HERE.read_bytes()) and row["R19_walk_blob"]==R19_BLOB
         and row["original_typed_blob"]==TYPED_BLOB
         and row["owner_pid"]==identity["pid"] and row["owner_thread"]==identity["thread_id"]
         and row["installed"] is installed and row["installed_once"] is True
         and row["source_contract_ok"] is True and row["obstructions"]==[]
         and type(row["calls"]) is type(row["fallback_calls"]) is int
         and 0<=row["fallback_calls"]<=row["calls"]<MAX and row["max_depth"]==24
         and all(row[k] is True for k in ("original_type_code_retained","original_seal_called_by_observer","fallback_executes_original_code"))
         and all(row[k] is False for k in ("per_call_source_IO","inputs_or_results_retained","current_reads_skipped","qualification_results_cached","authority","generic_exception_equivalence_claimed")),"report_binding")
    if previous is not None:
        need(row["calls"]>=previous["calls"] and row["fallback_calls"]>=previous["fallback_calls"]
             and row["source_blob"]==previous["source_blob"],"prefix_monotonic")
    return True
