"""R14 finite repair-role generation, qualification and organization.
Generate candidate role assignments from retained R12/R13 evidence, not code
from untrusted inputs. Neither selection nor observation grants authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from itertools import product
from unittest.mock import patch
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,manifest_bytes
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import inputs
from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import (
    read_product as read_r13,gate,run_candidate,NEW_BLOB,OLD_BLOB,R12_WITNESS)
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r14-generated-repair-v1'
def raw(v):return seal(v)+b'\n'
def dg(v):return sha(seal(v))
def roots(d):return {k:sha(v) for k,v in d.items()}

def sources(parent,previous,oldwa):
    request=gate(parent,NEW_BLOB)
    w=json.loads(parent['witness']);wa=w['wa']['snapshot'];rp=w['replan']['snapshot']
    need(previous['plan_state_digest']==w['receipt']['previous_plan_state_digest'] and
         oldwa['wa_state_digest']==w['receipt']['previous_wa_state_digest'] and
         wa['wa_state_digest']==w['receipt']['new_wa_state_digest'] and
         oldwa['wa_state_digest']!=wa['wa_state_digest'],'r14_source_roles')
    context=dict(request=request,historical_plan=previous['plan_state_digest'],
        wa_domain=sorted([oldwa['wa_state_digest'],wa['wa_state_digest']]),
        replan_digest=rp['replan_state_digest'],replan_basis=rp['next_plan_basis_digest'])
    return context,w

def generate(context):
    """Finite product of the observed Wa domain, no supplied candidate choice."""
    ds=context['wa_domain'];need(len(ds)==2 and ds==sorted(set(ds)),'r14_finite_domain')
    result=[]
    for historical,successor in product(ds,repeat=2):
        x=dict(context_digest=dg(context),historical_wa=historical,successor_wa=successor)
        result.append(dict(**x,candidate_id=dg(x)))
    need(len({x['candidate_id'] for x in result})==4,'r14_candidate_identity')
    return result

def assess(candidate,context,w,previous,oldwa):
    """Read-only shadow checks, not a compiler retry or executable candidate."""
    from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state
    wa=w['wa']['snapshot'];rp=w['replan']['snapshot'];rec=w['phase_receipt']
    m=w['mission_snapshot'];event=w['mission_commits'][-1]['event']
    need(candidate in generate(context),'r14_candidate_domain')
    states={q['wa_state_digest']:q for q in (oldwa,wa)}
    a=states[candidate['historical_wa']];b=states[candidate['successor_wa']]
    report=dict(candidate_id=candidate['candidate_id'],eligible=False,
        native_adapter_invoked=False,native_shadow_genesis_invoked=False,
        reason='',genesis_digest='',authority=False,execution_permission=False)
    if a==b==oldwa:
        # Learning prohibits even attempting the unmodified compiler again.
        report['reason']='HOLD:unmodified_compiler_retry'
        return report
    report['native_adapter_invoked']=True
    try:
        ck.validate_adapter_sources(current_plan_state=previous,source_wa_state=a,
            replan_state=rp,replan_phase_receipt=rec)
    except ValueError as ex:
        report['reason']='ADAPTER:'+str(ex);return report
    # A return from the adapter alone never establishes compatible roles.
    if a['wa_state_digest']!=previous['source_wa_state_digest'] or b['wa_state_digest']!=wa['wa_state_digest']:
        report['reason']='HOLD:source_role_mismatch';return report
    activation=ck.build_next_plan_activation_receipt(current_plan_state=previous,
        source_wa_state=a,replan_state=rp,replan_phase_receipt=rec,
        mission_cycle_phase='plan',mission_cycle_cycle_index=m['cycle_index'],
        mission_cycle_state_digest=m['mission_cycle_state_digest'],
        mission_plan_phase_event_digest=event['mission_cycle_event_digest'],now_ms=340001)
    compat=ck.build_legacy_compat_activation_receipt(source_wa_state=b,
        replan_phase_receipt=rec,next_plan_activation_receipt=activation,now_ms=340002)
    g0=w['plan']['genesis']
    report['native_shadow_genesis_invoked']=True
    try:
        g=ck.build_next_cycle_initial_plan_state(source_wa_state=b,
            legacy_compat_activation_receipt=compat,replan_state=rp,next_plan_activation_receipt=activation,
            plan_id=g0['plan_id']+'-dual-wa-r13',plan_budget=g0['plan_budget'],
            maximum_step_risk=g0['maximum_step_risk'],now_ms=g0['updated_at_ms'])
    except ValueError as ex:
        report['reason']='GENESIS:'+str(ex);return report
    if validate_plan_state(g) or g['route']!='OBSERVATION_PLAN' or g['source_wa_state_digest']!=b['wa_state_digest'] or g['next_plan_basis_digest']!=rp['next_plan_basis_digest']:
        report['reason']='HOLD:shadow_genesis_incompatible';return report
    report.update(eligible=True,reason='SHADOW_COMPATIBILITY_OBSERVED',genesis_digest=dg(g))
    return report

def unique_eligible(assessments):
    ids=[x['candidate_id'] for x in assessments]
    need(len(ids)==len(set(ids)),'r14_duplicate_assessment')
    eligible=[x['candidate_id'] for x in assessments if x['eligible'] is True]
    if len(eligible)!=1:raise Held('HOLD:r14_no_unique_qualified_candidate')
    return eligible[0]

def organize_candidates(context,assessments):
    from runtime.kuuos_self_organization_types_v0_78 import (
        StructureState,ObservationContext,SelfOrganizationPolicy,NO_CHANGE,cycle_receipt_digest)
    from runtime.kuuos_self_organization_supervisor_v0_78 import (
        run_bounded_self_organization,bounded_supervisor_receipt_digest)
    protected={'authority_granted':0.,'archive_retained':1.,'candidate_count':float(len(assessments))}
    target=dict(protected,**{'candidate/'+q['candidate_id']:float(q['eligible']) for q in assessments})
    start=dict(protected,**{'candidate/'+q['candidate_id']:1. for q in assessments})
    state=StructureState(0,tuple(sorted(start.items())),tuple(sorted(protected)))
    label='r21-r14/repair/'+dg(context)
    ctx=ObservationContext(label,tuple(sorted(target.items())),tuple((k,1.) for k in sorted(target)))
    policy=SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,))
    final,cycles,sup=run_bounded_self_organization(label,state,ctx,(ctx,),ctx,policy,16)
    need(final.values==target and cycles[-1].status==NO_CHANGE and
         sup.receipt_digest==bounded_supervisor_receipt_digest(sup) and
         sup.initial_state_digest==state.digest and sup.final_state_digest==final.digest and
         not sup.unbounded_execution_allowed and not sup.host_state_write_performed and
         not sup.external_approval_required,'r14_candidate_organization')
    tip=state.digest
    for cy in cycles:
        need(cy.receipt_digest==cycle_receipt_digest(cy) and cy.source_state_digest==tip and
             not cy.authority_widening_performed and not cy.host_state_write_performed,'r14_candidate_cycle')
        tip=cy.final_state_digest
    need(tip==final.digest,'r14_candidate_chain')
    return dict(context=ctx.to_dict(),source=state.to_dict(),final=final.to_dict(),
        cycles=[cy.to_dict() for cy in cycles],supervisor=sup.to_dict())

def search_and_observe(parent,prior,previous,oldwa,work):
    before=raw([parent['witness'].hex(),previous,oldwa])
    context,w=sources(parent,previous,oldwa)
    candidates=generate(context)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r14_no_host')) as forbidden:
        assessments=[assess(x,context,w,previous,oldwa) for x in candidates]
        organization=organize_candidates(context,assessments)
        selected=unique_eligible(assessments)
        candidate=next(x for x in candidates if x['candidate_id']==selected)
        qualified=next(x for x in assessments if x['candidate_id']==selected)
        need(candidate['historical_wa']==oldwa['wa_state_digest'] and
             candidate['successor_wa']==w['wa']['snapshot']['wa_state_digest'],'r14_implementation_binding')
        # Only this finite structural candidate has a retained executable
        # implementation. Other generated descriptions never execute code.
        observed=run_candidate(parent,NEW_BLOB,previous,oldwa,work)
        forbidden.assert_not_called()
    doc=json.loads(observed['compiler'])
    need(observed==prior and qualified['genesis_digest']==dg(doc['result']['plan_trace']['genesis']) and
         raw([parent['witness'].hex(),previous,oldwa])==before,'r14_observed_R13_exact')
    search=dict(schema='r14-finite-role-search-v1',context=context,candidates=candidates,
        assessments=assessments,authority=False,execution_permission=False)
    decision=dict(schema='r14-qualified-generated-selection-v1',search_pin=dg(search),
        organization_pin=dg(organization),selected_candidate=selected,implementation_blob=NEW_BLOB,
        parent_roots=roots(prior),reobserved_roots=roots(observed),old_obstruction_retained=True,
        canonical_compiler_repaired=False,canonical_compiler_receipt_issued=False,
        authority=False,execution_permission=False)
    return dict(search=raw(search),organization=raw(organization),selection=raw(decision))

def build(bridges,previous,oldwa,s11,p11,s12,p12,s13,p13,expected13,store,work):
    a,b=bridges
    need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r14_shared_generation')
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={}
        for i,bridge in enumerate(bridges):
            prior=read_r13(bridge,s11,p11,s12,p12,s13,p13,expected13)
            parent=read_r12(bridge,s11,p11,s12,p12,R12_WITNESS)
            binding,_,_,_=inputs(bridge)
            data=search_and_observe(parent,prior,previous,oldwa,Path(work)/str(i))
            need(read_r13(bridge,s11,p11,s12,p12,s13,p13,expected13)==prior,'r14_parent_reobserve')
            entries[bridge.pin]=dict(binding=binding,parent_product=p13,
                parent_roots=roots(prior),ancestor_product=p12,roots=roots(data))
            docs.update({bridge.pin+'/'+k:('json',v) for k,v in data.items()})
        need(entries[a.pin]['roots']==entries[b.pin]['roots'] and
             entries[a.pin]['binding']!=entries[b.pin]['binding'],'r14_distinct_binding')
        original=raw(codec.pack(docs));pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins)
        restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,p['sha256'])==docs[k][1] for k,p in pins.items()),'r14_exact_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),creation_sha256=sha(history),
            entries=entries,archive=json.loads(compact),archive_sha256=sha(compact),
            original_image_sha256=sha(original),distillation=report,
            source_bytes=sum(len(v[1]) for v in docs.values()),authority=False,execution_permission=False)
        pin=sha(raw(record));need(persist(store,record)==pin,'r14_persist')
        return pin,record

def read_product(bridge,s11,p11,s12,p12,s13,p13,expected13,store,pin,expected_selection):
    with current(bridge.owner,bridge.port) as (history,_,__):
        parent=read_r13(bridge,s11,p11,s12,p12,s13,p13,expected13)
        binding,_,_,_=inputs(bridge)
        r=manifest_bytes(store,pin)
        need(r['schema']==SCHEMA and r['authority'] is False and r['execution_permission'] is False,'r14_schema')
        lines=history.splitlines();pos=[i for i,x in enumerate(lines) if sha(x)==r['creation_tip']]
        need(len(pos)==1 and sha(b'\n'.join(lines[:pos[0]+1])+b'\n')==r['creation_sha256'],'r14_creation_lineage')
        if bridge.pin not in r['entries']:raise Missing('NO_DATA:r14_binding')
        e=r['entries'][bridge.pin]
        need(e['binding']==binding and e['parent_product']==p13 and e['ancestor_product']==p12 and
             e['parent_roots']==roots(parent) and set(e['roots'])=={'search','organization','selection'} and
             e['roots']['selection']==expected_selection,'r14_entry_binding')
        image=distill.restore(raw(r['archive']),r['archive_sha256'],r['original_image_sha256'])
        data={k:codec.unpack(image,bridge.pin+'/'+k,q) for k,q in e['roots'].items()}
        search,org,decision=(json.loads(data[k]) for k in ('search','organization','selection'))
        need(search['candidates']==generate(search['context']) and
             [q['candidate_id'] for q in search['assessments']]==[q['candidate_id'] for q in search['candidates']] and
             decision['selected_candidate']==unique_eligible(search['assessments']) and
             decision['search_pin']==dg(search) and decision['organization_pin']==dg(org) and
             decision['parent_roots']==decision['reobserved_roots']==roots(parent) and
             decision['implementation_blob']==NEW_BLOB and decision['old_obstruction_retained'] and
             not decision['canonical_compiler_repaired'] and not decision['canonical_compiler_receipt_issued'] and
             all(not q['authority'] and not q['execution_permission'] for q in [search,decision]+search['assessments']),
             'r14_evidence_link')
        return data
