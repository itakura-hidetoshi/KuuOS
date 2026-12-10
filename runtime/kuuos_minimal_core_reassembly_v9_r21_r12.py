"""R21 R12: read-only native compiler reobservation -> learning feedback.
Finite, authenticated R11 fixture. No new ActOS receipt, mission activation,
current VerifyOS verdict, or claim of a completed new native mission cycle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,manifest_bytes
from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import inputs,fork_native,read_product as read_r11
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from bound_archive import Held,Missing,need,seal,sha
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r12-reobservation-feedback-v1'
R11_WITNESS='4260045d09752b931f0da4b00a9392012a4864f181bdc90d8f05fccb527f7662'
OB='legacy_compiler_route_projection_mismatch'
WA_OB='current_plan_source_wa_state_digest_mismatch'
def raw(x):return seal(x)+b'\n'
def dg(x):return sha(seal(x))

def diagnose(product,base_loop,verify):
    """Execute original pure compiler constructors. No fixture verdict."""
    from next_cycle_replay import compiler_kernel
    from closed_loop_replay import audit_loop
    from run_generation import PASS
    need(audit_loop(base_loop)['status']==PASS,'r12_base_loop')
    sem,learn,w=(json.loads(product[k]) for k in ('semantic','learn','witness'))
    proposal=sem['projection']['proposal']
    l=learn['snapshot'];rp=w['replan']['snapshot'];rec=w['phase_receipt']
    p=json.loads(base_loop.upper[-1].snapshot);oldwa=json.loads(base_loop.upper[2].snapshot)
    wa=w['wa']['snapshot'];m=w['mission_snapshot'];e=w['mission_commits'][-1]['event']
    g=w['plan']['genesis']
    need(sha(product['witness'])==R11_WITNESS and proposal['observation_request']==
         'recheck_native_compiler_route_compatibility' and proposal['expected_check']==OB and
         l['learning_delta']['after_candidate_digest']==dg(proposal) and
         l['source_verify_state_digest']==verify['verify_state_digest'] and
         rp['source_learning_delta']==l['learning_delta'] and
         rec['source_learn_state_digest']==l['learn_state_digest'] and
         rp['active_from_cycle']==m['cycle_index']==2 and m['current_phase']=='plan' and
         e['to_phase']=='plan' and not w['receipt']['authority_granted'] and
         not w['receipt']['execution_permission'] and
         all(not x['effectful'] for x in w['plan']['snapshot']['steps']),'r12_bound_request')
    before=raw([p,oldwa,wa,rp,rec,m,e,g,sem,learn,w,verify])
    ck=compiler_kernel()
    observed=[]
    def invoke(name,fn):
        try:
            x=fn()
        except ValueError as ex:
            observed.append(dict(check=name,outcome='REJECTED',reason=str(ex)))
            return None
        observed.append(dict(check=name,outcome='RETURNED',result_digest=dg(x)))
        return x
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('R12_no_host')) as forbidden:
        invoke('old_wa_adapter',lambda:ck.validate_adapter_sources(
            current_plan_state=p,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec))
        invoke('new_wa_adapter',lambda:ck.validate_adapter_sources(
            current_plan_state=p,source_wa_state=wa,replan_state=rp,replan_phase_receipt=rec))
        # Ephemeral constructor objects are not published/consumed activations.
        activation=ck.build_next_plan_activation_receipt(
            current_plan_state=p,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec,
            mission_cycle_phase='plan',mission_cycle_cycle_index=m['cycle_index'],
            mission_cycle_state_digest=m['mission_cycle_state_digest'],
            mission_plan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=340001)
        legacy=ck.build_legacy_compat_activation_receipt(
            source_wa_state=oldwa,replan_phase_receipt=rec,next_plan_activation_receipt=activation,now_ms=340002)
        invoke('legacy_initial_plan',lambda:ck.build_next_cycle_initial_plan_state(
            source_wa_state=oldwa,legacy_compat_activation_receipt=legacy,replan_state=rp,
            next_plan_activation_receipt=activation,plan_id=g['plan_id'],plan_budget=g['plan_budget'],
            maximum_step_risk=g['maximum_step_risk'],now_ms=g['updated_at_ms']))
        forbidden.assert_not_called()
    need(raw([p,oldwa,wa,rp,rec,m,e,g,sem,learn,w,verify])==before,'r12_inputs_immutable')
    expected=[dict(check='old_wa_adapter',outcome='RETURNED',result_digest=dg(None)),
              dict(check='new_wa_adapter',outcome='REJECTED',reason=WA_OB),
              dict(check='legacy_initial_plan',outcome='REJECTED',reason=OB)]
    return dict(schema='r12-native-read-only-reobservation-v1',
        source_witness_sha256=sha(product['witness']),source_learn_sha256=sha(product['learn']),
        source_semantic_sha256=sha(product['semantic']),request_digest=dg(proposal),
        source_verify_digest=verify['verify_state_digest'],
        source_plan_digest=p['plan_state_digest'],old_wa_digest=oldwa['wa_state_digest'],
        new_wa_digest=wa['wa_state_digest'],source_replan_digest=rp['replan_state_digest'],
        compiler_activation_digest=activation['next_plan_activation_receipt_digest'],
        observations=observed,classification='REPRODUCED_SCOPED_OBSTRUCTION' if observed==expected else 'HOLD:changed_diagnostic',
        current_verify_verdict_unchanged=True,execution_permission=False,authority=False,
        native_mission_cycle_completed=False)

def feedback(product,observation,verify):
    """The fresh diagnostic is a research challenge, not a VerifyOS verdict."""
    if observation['classification']!='REPRODUCED_SCOPED_OBSTRUCTION':
        raise Held('HOLD:changed_diagnostic')
    need(observation['source_witness_sha256']==sha(product['witness']) and
         observation['source_learn_sha256']==sha(product['learn']) and
         observation['source_semantic_sha256']==sha(product['semantic']) and
         observation['source_verify_digest']==verify['verify_state_digest'] and
         observation['schema']=='r12-native-read-only-reobservation-v1' and
         observation['observations']==[dict(check='old_wa_adapter',outcome='RETURNED',result_digest=dg(None)),
              dict(check='new_wa_adapter',outcome='REJECTED',reason=WA_OB),
              dict(check='legacy_initial_plan',outcome='REJECTED',reason=OB)] and
         observation['current_verify_verdict_unchanged'] is True and
         all(observation[k] is False for k in ('execution_permission','authority','native_mission_cycle_completed')),
         'r12_feedback_binding')
    sem=json.loads(product['semantic']);p=deepcopy(sem['projection'])
    need(observation['request_digest']==dg(p['proposal']),'r12_observation_request_binding')
    p['schema']=SCHEMA
    p['prior_projection_sha256']=dg(sem['projection'])
    p['fresh_diagnostic']=observation
    p['fresh_diagnostic_sha256']=dg(observation)
    p['proposal']=dict(kind='reobservation',target_scope='observation_policy',
        observation_request='recheck_only_after_compiler_compatibility_change',
        expected_check=OB,observed_obstruction_persists=True,
        prerequisite='new_compatible_compiler_candidate_and_separate_validation',
        avoid_unmodified_retry=True,retain_missing_evidence=True,retain_counterevidence=True,
        active_from_cycle=2,future_only=True,active_now=False,execution_permission=False)
    return dict(old_document=sem['old_document'],projection=p)

def build(bridges,base_loop,parent_store,parent_pin,store,work):
    a,b=bridges
    need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r12_same_generation')
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={}
        for i,bridge in enumerate((a,b)):
            parent=read_r11(bridge,parent_store,parent_pin,R11_WITNESS)
            source,_,v,l=inputs(bridge)
            observed=diagnose(parent,base_loop,v)
            d=Path(work)/str(i);d.mkdir(parents=True,exist_ok=False)
            evidence=Path(store)/'observations';evidence.mkdir(exist_ok=True)
            with (evidence/(str(i)+'.json')).open('xb') as f:f.write(raw(observed))
            sem=feedback(parent,observed,v)
            prior=json.loads(parent['learn'])['snapshot']
            learned,w=fork_native(d,base_loop,v,prior,sem,parent['witness'])
            s=learned['snapshot'];delta=s['learning_delta'];p=sem['projection']
            need(delta['after_candidate_digest']==dg(p['proposal']) and
                 delta['change_rationale_digest']==dg(p) and
                 s['source_verify_state_digest']==v['verify_state_digest'] and
                 w['replan']['genesis']['source_learning_delta']==delta and
                 delta['learning_delta_digest']!=prior['learning_delta_digest'] and
                 w['receipt']['replan_basis_digest']!=json.loads(parent['witness'])['receipt']['replan_basis_digest'] and
                 not w['receipt']['execution_permission'],'r12_actual_feedback')
            need(read_r11(bridge,parent_store,parent_pin,R11_WITNESS)==parent,'r12_parent_reobservation')
            data=dict(observation=raw(observed),feedback=raw(sem),learn=raw(learned),witness=raw(w))
            entries[bridge.pin]=dict(binding=source,parent_product=parent_pin,
                parent_roots={k:sha(z) for k,z in parent.items()},roots={k:sha(z) for k,z in data.items()})
            docs.update({bridge.pin+'/'+k:('json',z) for k,z in data.items()})
        need(entries[a.pin]['roots']==entries[b.pin]['roots'] and
             entries[a.pin]['binding']!=entries[b.pin]['binding'],'r12_distinct_binding')
        image=codec.pack(docs);original=raw(image)
        pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins)
        restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,v['sha256'])==docs[k][1] for k,v in pins.items()),'r12_exact_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),creation_sha256=sha(history),
            entries=entries,archive=json.loads(compact),archive_sha256=sha(compact),
            original_image_sha256=sha(original),distillation=report,
            source_bytes=sum(len(v[1]) for v in docs.values()),authority=False,execution_permission=False)
        pin=sha(raw(record));need(persist(store,record)==pin,'r12_persist')
        return pin,record

def read_product(bridge,parent_store,parent_pin,store,pin,expected_witness):
    with current(bridge.owner,bridge.port) as (history,_,__):
        parent=read_r11(bridge,parent_store,parent_pin,R11_WITNESS)
        binding,_,verify,_=inputs(bridge)
        r=manifest_bytes(store,pin)
        need(r['schema']==SCHEMA and r['authority'] is False and r['execution_permission'] is False,'r12_schema')
        lines=history.splitlines();positions=[i for i,l in enumerate(lines) if sha(l)==r['creation_tip']]
        need(len(positions)==1 and sha(b'\n'.join(lines[:positions[0]+1])+b'\n')==r['creation_sha256'],'r12_creation_lineage')
        if bridge.pin not in r['entries']:raise Missing('NO_DATA:r12_binding')
        e=r['entries'][bridge.pin]
        need(e['binding']==binding and e['parent_product']==parent_pin and
             e['parent_roots']=={k:sha(z) for k,z in parent.items()} and
             set(e['roots'])=={'observation','feedback','learn','witness'} and
             e['roots']['witness']==expected_witness,'r12_entry_binding')
        image=distill.restore(raw(r['archive']),r['archive_sha256'],r['original_image_sha256'])
        out={k:codec.unpack(image,bridge.pin+'/'+k,p) for k,p in e['roots'].items()}
        observed=json.loads(out['observation']);sem=feedback(parent,observed,verify)
        need(out['feedback']==raw(sem),'r12_feedback_exact')
        s=json.loads(out['learn'])['snapshot'];w=json.loads(out['witness'])
        need(s['learning_delta']['after_candidate_digest']==dg(sem['projection']['proposal']) and
             s['learning_delta']['change_rationale_digest']==dg(sem['projection']) and
             w['replan']['genesis']['source_learning_delta']==s['learning_delta'] and
             not w['receipt']['authority_granted'] and not w['receipt']['execution_permission'],
             'r12_native_link')
        return out

def organization(previous,eligibility,label):
    """Actual bounded R19 supervisor; eligibility is observed, not granted."""
    from runtime.kuuos_self_organization_types_v0_78 import (
        StructureState,ObservationContext,SelfOrganizationPolicy,NO_CHANGE,cycle_receipt_digest)
    from runtime.kuuos_self_organization_supervisor_v0_78 import (
        run_bounded_self_organization,bounded_supervisor_receipt_digest)
    protected={'authority_granted':0.,'archive_retained':1.,'root_count':8.}
    names=sorted(eligibility)
    target=dict(protected,**{'binding/'+k:float(eligibility[k]) for k in names})
    if previous is None:
        start=dict(protected,**{'binding/'+k:1. for k in names})
        previous=StructureState(0,tuple(sorted(start.items())),tuple(sorted(protected)))
    ctx=ObservationContext(label,tuple(sorted(target.items())),
                           tuple((k,1.) for k in sorted(target)))
    policy=SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,))
    final,cycles,sup=run_bounded_self_organization(label,previous,ctx,(ctx,),ctx,policy,16)
    need(final.values==target and cycles[-1].status==NO_CHANGE,'r12_context_convergence')
    need(sup.receipt_digest==bounded_supervisor_receipt_digest(sup) and
         sup.initial_state_digest==previous.digest and sup.final_state_digest==final.digest and
         not sup.external_approval_required and not sup.unbounded_execution_allowed and
         not sup.host_state_write_performed,
         'r12_supervisor_scope')
    tip=previous.digest
    for c in cycles:
        need(c.receipt_digest==cycle_receipt_digest(c) and c.source_state_digest==tip and
             not c.authority_widening_performed and not c.host_state_write_performed,
             'r12_cycle_receipt')
        tip=c.final_state_digest
    need(tip==final.digest,'r12_cycle_chain')
    return final,dict(context=ctx.to_dict(),source=previous.to_dict(),final=final.to_dict(),
                      cycles=[c.to_dict() for c in cycles],supervisor=sup.to_dict())
