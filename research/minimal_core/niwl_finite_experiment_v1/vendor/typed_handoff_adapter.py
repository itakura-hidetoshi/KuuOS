"""R3 read-only INITIAL-state reconstruction; not a production receipt issuer.
No host dispatch, source mutation, R2 signing, or global truth/authority.
The caller must independently bind the request, source, mission and issuer.
"""
from __future__ import annotations
from dataclasses import dataclass
from typing import Callable, Mapping
from hashlib import sha256
import json
from importlib import import_module

PASS = 'RUNTIME_CHECK_PASSED'
BLOCKED = 'BLOCKED'
NO_DATA = 'NO_DATA'
PIN = '20bff292bf132a629ebcb754409552e14dbb9aa6'
TREE = '5a2ece3fc3c556c5e0387e015ef69db4539d5d07'

@dataclass(frozen=True)
class Edge:
    source_arg: str
    target_id: str
    initial_phase: str
    extra_args: tuple[str, ...] = ()

EDGES = {
    ('DecisionOS','PluralDecisionOS'): Edge('source_decision_state','plural_id','bind_v01',('lineage_id','thresholds')),
    ('PluralDecisionOS','WaOS'): Edge('source_plural_state','wa_id','bind',('weights','thresholds')),
    ('WaOS','PlanOS'): Edge('source_wa_state','plan_id','bind',('plan_budget','maximum_step_risk')),
    ('ActOS','ObserveOS'): Edge('act_state','observe_id','bind'),
    ('ObserveOS','VerifyOS'): Edge('observe_state','verify_id','bind'),
    ('VerifyOS','LearnOS'): Edge('verify_state','learn_id','bind'),
}
BRIDGED = frozenset({('ActOS','ObserveOS'),('ObserveOS','VerifyOS'),('VerifyOS','LearnOS')})

class Missing(Exception): pass
class Conflict(Exception): pass

def _json_type(x):
    if type(x) is dict:
        if any(type(k) is not str for k in x): raise Conflict('non_string_json_key')
        for v in x.values(): _json_type(v)
    elif type(x) is list:
        for v in x: _json_type(v)
    elif type(x) not in (str,int,float,bool,type(None)):
        raise Conflict('non_json_value')

def seal(x):
    _json_type(x)
    return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode('utf-8')

def unpack(x,name):
    if x is None: raise Missing(name+'_missing')
    if type(x) is not bytes: raise Conflict(name+'_not_immutable_bytes')
    try:
        y=json.loads(x)
        if type(y) is not dict or seal(y)!=x: raise Conflict(name+'_not_canonical_object')
    except (ValueError,TypeError,UnicodeError,RecursionError) as e:
        raise Conflict(name+'_invalid_json') from e
    return y

def need(b,k):
    if k not in b or b[k] is None: raise Missing(k+'_missing')
    return b[k]

def nat(b,k):
    n=need(b,k)
    if type(n) is not int or n<0: raise Conflict(k+'_not_natural')
    return n

def nonempty(b,k):
    s=need(b,k)
    if type(s) is not str or not s.strip(): raise Conflict(k+'_not_text')
    return s

@dataclass(frozen=True)
class InitRequest:
    source_os: str
    target_os: str
    source: bytes | None
    target: bytes | None
    arguments: bytes | None  # independently supplied request, NOT extracted from target
    activation: bytes | None = None

@dataclass(frozen=True)
class Backend:
    validators: Mapping[str,Callable]
    builders: Mapping[str,Callable]
    mode: str
    wa_activation: Callable | None = None
    handoff: Callable | None = None

@dataclass(frozen=True)
class Audit:
    status: str
    issues: tuple[str,...]
    checked: tuple[str,...]
    mode: str
    request_sha256: str | None
    source_sha256: str | None
    target_sha256: str | None
    formal_reference: str = PIN
    admission_status: str = NO_DATA
    authority_granted: bool = False
    # Always outstanding; structural validity is NOT authenticity or authorization.
    obligations: tuple[str,...] = ('trusted_request_and_issuer_binding','authentic_source_and_external_evidence','refinement_not_proved')


def audit_initial(req: InitRequest, backend: Backend) -> Audit:
    """Audit only exact constructor image of an initial target. Advanced states
    require replay/transition evidence and cannot be promoted from field equality.
    Backend is supplied by trusted test harness, not by a model in production.
    """
    checked=[]; issues=[]; request_hash=None; status=NO_DATA
    def fingerprint(x):return sha256(x).hexdigest() if type(x) is bytes else None
    edge=(req.source_os,req.target_os)
    if edge==('DecisionOS','PlanOS'):
        return Audit(NO_DATA,('direct_decision_plan_unsupported',),(),backend.mode,None,fingerprint(req.source),fingerprint(req.target))
    spec=EDGES.get(edge)
    try:
        if spec is None: raise Missing('unsupported_edge')
        s=unpack(req.source,'source');t=unpack(req.target,'target');a=unpack(req.arguments,'arguments')
        request_hash=sha256(seal([*edge,fingerprint(req.source),fingerprint(req.target),fingerprint(req.arguments),fingerprint(req.activation)])).hexdigest()
        required={spec.target_id,'now_ms',*spec.extra_args}
        if required-set(a): raise Missing('constructor_arguments_missing:'+','.join(sorted(required-set(a))))
        if set(a)-required: raise Conflict('unexpected_constructor_argument')
        nonempty(a,spec.target_id);now=nat(a,'now_ms')
        if now<nat(s,'updated_at_ms') or nat(t,'updated_at_ms')<nat(s,'updated_at_ms'):raise Conflict('time_regression')
        if need(s,'current_phase')!='commit':raise Conflict('source_not_committed')
        if nonempty(s,'mission_contract_digest')!=nonempty(t,'mission_contract_digest'):raise Conflict('mission_mismatch')
        # Decision -> Plural explicitly takes a separate lineage_id. No fictitious equality.
        if edge!=('DecisionOS','PluralDecisionOS') and nonempty(s,'lineage_id')!=nonempty(t,'lineage_id'):raise Conflict('lineage_mismatch')
        for name,obj,raw in ((edge[0],s,req.source),(edge[1],t,req.target)):
            fn=backend.validators.get(name)
            if fn is None:raise Missing('validator_unavailable:'+name)
            errors=fn(obj)
            if seal(obj)!=raw:raise Conflict('validator_mutated_input:'+name)
            if not isinstance(errors,(list,tuple)):raise Conflict('validator_contract:'+name)
            if errors:raise Conflict(name+':'+repr(errors))
            checked.append('validator:'+name)
        if need(t,'current_phase')!=spec.initial_phase or nat(t,'event_index')!=0:
            raise Missing('advanced_target_requires_transition_replay')
        checked.append('initial_target_scope')
        if edge==('WaOS','PlanOS'):
            act=unpack(req.activation,'activation')
            if backend.wa_activation is None:raise Missing('original_wa_activation_builder_unavailable')
            ts=nat(act,'created_at_ms')
            if not nat(s,'updated_at_ms')<=ts<=now:raise Conflict('activation_time_regression')
            rebuilt=backend.wa_activation(state=s,mission_cycle_phase=need(act,'mission_cycle_phase'),
                  mission_cycle_state_digest=nonempty(act,'mission_cycle_state_digest'),
                  replan_receipt_digest=nonempty(act,'replan_receipt_digest'),
                  next_plan_basis_digest=nonempty(act,'next_plan_basis_digest'),now_ms=ts)
            if seal(s)!=req.source:raise Conflict('activation_builder_mutated_source')
            if seal(rebuilt)!=req.activation:raise Conflict('wa_activation_not_constructor_image')
            a['replan_activation_receipt']=act
            checked.append('wa_activation_full_reconstruction')
        elif req.activation is not None:raise Conflict('unexpected_activation')
        builder=backend.builders.get(edge[1])
        if builder is None:raise Missing('constructor_unavailable:'+edge[1])
        args_before=seal(a)
        expected=builder(**a,**{spec.source_arg:s})
        if seal(s)!=req.source or seal(a)!=args_before:raise Conflict('constructor_mutated_input')
        if seal(expected)!=req.target:raise Conflict('target_not_constructor_image')
        checked.append('full_initial_state_reconstruction')
        if edge in BRIDGED:
            if backend.handoff is not None:
                result=backend.handoff(*edge,s,t)
                if seal(s)!=req.source or seal(t)!=req.target:raise Conflict('handoff_mutated_input')
                if result.status==NO_DATA:raise Missing('bridge:'+repr(result.issues))
                if result.status!=PASS:raise Conflict('bridge:'+repr(result.issues))
                checked.append('original_v02_handoff')
            else:
                # Scope is explicit. A fragment probe cannot claim full original bridge PASS.
                issues.append('original_v02_handoff_not_executed')
        status=PASS
    except Missing as e:issues.append(str(e));status=NO_DATA
    except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as e:issues.append(str(e));status=BLOCKED
    except (ImportError,AttributeError) as e:issues.append('backend_unavailable:'+type(e).__name__);status=NO_DATA
    return Audit(status,tuple(issues),tuple(checked),backend.mode,request_hash,fingerprint(req.source),fingerprint(req.target),obligations=(
        'trusted_request_and_issuer_binding','authentic_source_and_external_evidence','refinement_not_proved',
        *(('actual_mission_replan_and_scope',) if edge==('WaOS','PlanOS') else ()),
        *(('original_v02_handoff_not_executed',) if edge in BRIDGED and backend.handoff is None else ())))


def original_backend() -> Backend:
    """Use only AFTER the isolated runner verifies and copies the pinned tree.
    Imports original modules, not mocks; no calls to apply or invoke here.
    """
    paths={
      'DecisionOS':('kuuos_decision_os_state_v0_1','decision'),
      'PluralDecisionOS':('kuuos_decision_os_plural_kernel_v0_2','plural'),
      'WaOS':('kuuos_decision_os_wa_state_v0_3','wa'),
      'PlanOS':('kuuos_plan_os_state_v0_1','plan'),
      'ActOS':('kuuos_act_os_kernel_v0_1','act'),
      'ObserveOS':('kuuos_observe_os_kernel_v0_1','observe'),
      'VerifyOS':('kuuos_verify_os_kernel_v0_1','verify'),
      'LearnOS':('kuuos_learn_os_kernel_v0_1','learn'),
    }
    vals={};builders={}
    for os,(module,stem) in paths.items():
        m=import_module('runtime.'+module)
        vals[os]=getattr(m,'validate_'+stem+'_state')
        if os not in ('DecisionOS','ActOS'):builders[os]=getattr(m,'build_initial_'+stem+'_state')
    wa=import_module('runtime.kuuos_decision_os_wa_kernel_v0_3').build_replan_wa_activation_receipt
    bridge=import_module('runtime.kuuos_lean_python_lineage_handoff_v0_2').audit_handoff
    return Backend(vals,builders,'original_checkout_initial_state_only',wa,bridge)
