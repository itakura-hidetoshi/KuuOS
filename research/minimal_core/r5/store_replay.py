"""R5 read-only audit of original Observe/Verify/Learn store-commit traces.
A structural PASS is not an authentic receipt, external effect or proof.
Only these three non-actuating application kernels are in scope.
"""
from __future__ import annotations
from dataclasses import dataclass
from hashlib import sha256
from importlib import import_module
from pathlib import Path
from types import SimpleNamespace
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'r3'))
from typed_handoff_adapter import (InitRequest, audit_initial, original_backend,
    seal, unpack, need, nat, nonempty, Missing, Conflict, PASS, BLOCKED, NO_DATA, PIN)

STEMS = {('ActOS','ObserveOS'): 'observe', ('ObserveOS','VerifyOS'): 'verify',
         ('VerifyOS','LearnOS'): 'learn'}
OBLIGATIONS = ('authentic_issuer_and_request', 'authentic_external_evidence',
               'trusted_store_tip_and_capture', 'semantic_refinement_unproved')

@dataclass(frozen=True)
class StoreTrace:
    initial: InitRequest
    commits: tuple[bytes | None, ...] | None
    snapshot: bytes | None

@dataclass(frozen=True)
class StoreAudit:
    status: str
    errors: tuple[str, ...]
    missing: tuple[str, ...]
    checked_steps: int
    expected_steps: int | None
    request_sha256: str | None
    reconstructed_sha256: str | None
    open_debts: tuple[str, ...]
    mode: str
    reference: str = PIN
    obligations: tuple[str, ...] = OBLIGATIONS
    admission_status: str = NO_DATA
    authority_granted: bool = False


def original_api(stem):
    """Call only in an independently prepared, exact-source sandbox."""
    if stem not in STEMS.values():
        raise Missing('unsupported_non_effect_kernel')
    k = import_module('runtime.kuuos_' + stem + '_os_kernel_v0_1')
    t = import_module('runtime.kuuos_' + stem + '_os_types_v0_1')
    return SimpleNamespace(phases=t.PHASES, version=t.STORE_COMMIT_VERSION,
        state_version=t.STATE_VERSION, event_version=t.EVENT_VERSION, result_version=t.APPLY_RESULT_VERSION,
        build=getattr(k, 'build_' + stem + '_event'),
        apply=getattr(k, 'apply_' + stem + '_event'),
        validate=getattr(k, 'validate_' + stem + '_state'),
        state_digest=t.state_digest, event_digest=t.event_digest,
        result_digest=t.apply_result_digest, commit_digest=t.store_commit_digest)


def digest(raw):
    return sha256(raw).hexdigest() if type(raw) is bytes else None


def fixed_fields(state, stem):
    return {k: v for k, v in state.items() if k.startswith('source_') or k in {
        stem+'_id', 'version','lineage_id','mission_contract_digest','non_authority','boundary',
        'host_receipt_digest','host_invocation_digest','selected_step_id','selected_step_digest',
        'operation_id','expected_observation_digest','verification_criterion_digest',
        *({'evidence_packet_digest','quality_report_digest','comparison_receipt_digest'} if stem=='verify' else ()),
        *({'criterion_packet_digest','corroboration_report_digest','adjudication_receipt_digest'} if stem=='learn' else ())}}


def debts(state, stem):
    if state is None:
        return ('unobserved',)
    d = []
    if stem == 'observe' and state.get('observation_debt_discharged') is not True:
        d.append('observation')
    for flag, name in [('verification_required','verification'),('learning_required','learning'),
                       ('reobservation_required','reobservation'),('corrective_action_required','correction'),
                       ('replan_required','replan')]:
        if state.get(flag) is True:
            d.append(name)
    if stem == 'learn':
        if state.get('learning_debt_discharged') is not True:
            d.append('learning')
        # A HOLD route can clear a *candidate* corrective flag, not the source debt.
        for flag, name in [('source_corrective_action_required','correction'),
                           ('source_reobservation_required','reobservation')]:
            if state.get(flag) is True:
                d.append(name)
    return tuple(dict.fromkeys(d))


def audit_store(q: StoreTrace, backend, api) -> StoreAudit:
    """Backend/api are trusted harness inputs, never model-supplied authorities.
    Preflight all supplied records; replay only an unbroken prefix. Missing
    suffixes cannot erase detected contradictions. No store write/recover call.
    """
    errors, missing = [], []
    checked, expected, state, fp, last = 0, None, None, None, None
    stem = STEMS.get((q.initial.source_os, q.initial.target_os))
    def out():
        status = BLOCKED if errors else NO_DATA if missing else PASS
        d = debts(state, stem)
        if status != PASS:
            d = (*d, 'trace_unresolved')
        return StoreAudit(status, tuple(errors), tuple(missing), checked, expected,
                          fp, last, d, backend.mode)
    def require(condition, label):
        if not condition:
            raise Conflict(label)
    def validate(obj, label):
        before = seal(obj)
        issues = api.validate(obj)
        require(seal(obj) == before, label+'_validator_mutated')
        require(isinstance(issues,(list,tuple)) and not issues, label+'_invalid:'+repr(issues))
        require(obj['version'] == api.state_version, label+'_state_version')
        require(obj[sd] == api.state_digest(obj), label+'_state_digest')
    try:
        if stem is None:
            raise Missing('unsupported_store_edge')
        sd, ed, cd, rd = (stem+'_state_digest', stem+'_event_digest',
                          stem+'_store_commit_digest', stem+'_apply_result_digest')
        pred, dest = 'predecessor_'+sd, 'result_'+sd
        expected = len(api.phases)-1
        require(api.phases[0]=='bind' and api.phases[-1]=='commit', 'unsupported_phase_alphabet')
        if q.commits is not None:
            require(type(q.commits) is tuple,'commits_not_tuple')
        i=q.initial
        fp = digest(seal([PIN,backend.mode,api.version,i.source_os,i.target_os,digest(i.source),digest(i.target),
                          digest(i.arguments),digest(i.activation),
                          None if q.commits is None else [digest(x) for x in q.commits],digest(q.snapshot)]))
        init = audit_initial(i, backend)
        if init.status != PASS:
            (errors if init.status==BLOCKED else missing).extend(init.issues)
            return out()
        if init.issues:
            missing.extend(init.issues)
        state = unpack(i.target,'genesis'); validate(state,'genesis'); last=digest(seal(state))
        bound = fixed_fields(state,stem)
        final = None
        try:
            final = unpack(q.snapshot,'snapshot'); validate(final,'snapshot')
            require(fixed_fields(final,stem)==bound,'snapshot_source_binding')
            if need(final,'current_phase')!='commit':
                missing.append('snapshot_not_committed')
            else:
                require(nat(final,'event_index')==expected,'snapshot_event_count')
        except Missing as exc:
            missing.append(str(exc)); final=None
        except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc:
            errors.append(str(exc)); final=None
        rows = q.commits or ()
        if len(rows)>expected:
            errors.append('extra_commit_packets')
        if len(rows)<expected:
            missing.append('commit_packets_incomplete')
        records=[]
        keys={'version','commit_index','predecessor_commit_digest',pred,dest,'event',cd}
        # Even after a gap, independent record digest/index contradictions remain visible.
        for j, raw in enumerate(rows,1):
            try:
                c=unpack(raw,'commit_'+str(j))
                absent=keys-c.keys()
                if absent: raise Missing('commit_fields_missing:'+','.join(sorted(absent)))
                require(set(c)==keys,'commit_schema:'+str(j))
                require(c['version']==api.version,'commit_version:'+str(j))
                require(nat(c,'commit_index')==j,'commit_index:'+str(j))
                require(nonempty(c,cd)==api.commit_digest(c),'commit_digest:'+str(j))
                require(type(c['event']) is dict,'commit_event_not_object:'+str(j))
                event=c['event']
                ek={'version',stem+'_id','lineage_id','expected_'+sd,'source_phase','target_phase',
                    'event_index','artifact_digest','payload','created_at_ms','non_authority',ed}
                if ek-event.keys(): raise Missing('event_fields_missing:'+','.join(sorted(ek-event.keys())))
                require(set(event)==ek,'event_schema:'+str(j))
                require(event['version']==api.event_version,'event_version:'+str(j))
                require(seal(event['non_authority'])==seal(state['non_authority']),'event_authority:'+str(j))
                require(nat(event,'event_index')==j,'event_index:'+str(j))
                require(j<=expected and event['source_phase']==api.phases[j-1]
                        and event['target_phase']==api.phases[j],'event_phase:'+str(j))
                require(event['expected_'+sd]==c[pred],'event_commit_binding:'+str(j))
                require(event[stem+'_id']==state[stem+'_id'] and event['lineage_id']==state['lineage_id'],
                        'event_identity:'+str(j))
                require(type(event['payload']) is dict,'event_payload_not_object')
                require(event[ed]==api.event_digest(event),'event_digest:'+str(j))
                nat(event,'created_at_ms')
                if j==1: require(c['predecessor_commit_digest']=='','first_commit_predecessor')
                elif records[-1] is not None:
                    require(c['predecessor_commit_digest']==records[-1][cd],'commit_chain:'+str(j))
                    require(c[pred]==records[-1][dest],'state_chain:'+str(j))
                    require(event['created_at_ms']>=records[-1]['event']['created_at_ms'],'event_time_regression:'+str(j))
                records.append(c)
            except Missing as exc:
                missing.append(str(exc));records.append(None)
            except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc:
                errors.append(str(exc));records.append(None)
        for j,c in enumerate(records[:expected],1):
            if c is None: break
            try:
                event=c['event']; raw_event=seal(event); before=seal(state)
                require(c[pred]==state[sd],'commit_predecessor_state:'+str(j))
                payload=need(event,'payload'); require(type(payload) is dict,'event_payload_not_object')
                ts=nat(event,'created_at_ms'); require(ts>=nat(state,'updated_at_ms'),'event_time_regression')
                require(nat(event,'event_index')==j,'event_index:'+str(j))
                phase=nonempty(event,'target_phase'); require(phase==api.phases[j],'event_phase:'+str(j))
                rebuilt=api.build(state=state,target_phase=phase,artifact_digest=nonempty(event,'artifact_digest'),payload=payload,now_ms=ts)
                require(seal(state)==before and seal(event)==raw_event,'builder_mutated_input')
                require(seal(rebuilt)==raw_event and event[ed]==api.event_digest(event),'event_not_constructor_image:'+str(j))
                result=api.apply(state,event)
                require(seal(state)==before and seal(event)==raw_event,'apply_mutated_input')
                require(result['status']=='APPLIED' and not result['errors'],'original_transition_not_applied:'+str(j)+':'+repr(result['errors']))
                after=result['state']; validate(after,'next')
                require(result['version']==api.result_version and result[rd]==api.result_digest(result)
                        and result[ed]==event[ed] and result[pred]==state[sd] and result[dest]==after[sd]
                        and after[pred]==state[sd] and c[dest]==after[sd],'result_or_state_binding:'+str(j))
                row={k:event[k] for k in ('event_index','source_phase','target_phase','artifact_digest',ed,'created_at_ms')}
                require(after['event_history']==state['event_history']+[row]
                        and after['processed_event_digests']==state['processed_event_digests']+[event[ed]]
                        and after['current_phase']==phase and after['event_index']==j
                        and after['updated_at_ms']==ts,'history_not_append_only:'+str(j))
                require(fixed_fields(after,stem)==bound,'source_binding_changed:'+str(j))
                state=after;checked+=1;last=digest(seal(state))
                if final is not None and (final['event_history'][:checked]!=state['event_history']
                      or final['processed_event_digests'][:checked]!=state['processed_event_digests']):
                    raise Conflict('snapshot_history_prefix:'+str(j))
            except Missing as exc:
                missing.append(str(exc));break
            except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc:
                errors.append(str(exc));break
        if checked!=expected:
            missing.append('replay_incomplete')
        elif final is not None:
            if seal(state)!=q.snapshot:
                errors.append('snapshot_not_full_replay_image')
        return out()
    except Missing as exc:
        missing.append(str(exc))
    except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc:
        errors.append(str(exc))
    except (ImportError,OSError,AttributeError,RuntimeError) as exc:
        missing.append('backend_unavailable:'+str(exc))
    return out()
