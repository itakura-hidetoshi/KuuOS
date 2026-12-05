"""Exact R11 native receipt binding and old R2 projection diagnostics.
The old issuer and consumption store are not imported.
"""
from decimal import Decimal
from dissent_r16 import seal,unpack,digest,require,Missing,Conflict
import minimal_core as m

def mission_receipt(loop,w):
    from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
    g=w['generation'];r=g['receipt'];p=g['plan']['snapshot'];rp=g['replan']['snapshot'];ms=g['mission_snapshot']
    c=unpack(loop.first_cycle.contract,'mission_contract')
    re,pe=[x['event'] for x in g['mission_commits'][-2:]]
    b=r['replan_basis_digest']
    require(re['to_phase']=='replan' and pe['from_phase']=='replan' and pe['to_phase']=='plan' and
        re['artifact_digest']==re['metadata']['next_plan_basis_digest']==pe['artifact_digest']==rp['next_plan_basis_digest']==b and
        re['mission_cycle_event_digest']==r['mission_replan_event_digest'] and pe['mission_cycle_event_digest']==r['mission_plan_event_digest'] and
        pe['cycle_index']==ms['cycle_index']==rp['active_from_cycle']==rp['current_cycle_index']+1 and
        ms['current_phase']=='plan' and ms['mission_cycle_state_digest']==r['mission_plan_state_digest'],'native_mission_binding')
    rec=g['phase_receipt'];wa=g['wa_activation']
    require(rec['replan_phase_event_digest']==re['mission_cycle_event_digest'] and rec['next_plan_basis_digest']==b and
        rec['replan_phase_receipt_digest']==r['replan_phase_receipt_digest']==wa['replan_receipt_digest']==p['replan_receipt_digest'] and
        p['plan_state_digest']==r['new_plan_state_digest'] and p['next_plan_basis_digest']==b and
        p['source_wa_state_digest']==r['new_wa_state_digest'],'native_receipt_binding')
    ts=max(p['updated_at_ms'],ms['updated_at_ms'])+1
    require(c['valid_from_ms']<=ts<c['expires_at_ms'],'mission_receipt_expired')
    activation=None;obstruction=None
    try:
        activation=build_plan_phase_activation_receipt(state=p,mission_cycle_phase=ms['current_phase'],
            mission_cycle_state_digest=ms['mission_cycle_state_digest'],plan_phase_receipt_digest=pe['mission_cycle_event_digest'],now_ms=ts)
    except ValueError as exc:
        require(p['route']=='HOLD' and str(exc)=='plan_not_pending_activation','native_activation_rejected:'+str(exc))
        obstruction=str(exc)
    else:
        require(p['route']!='HOLD' and activation['plan_state_digest']==p['plan_state_digest'] and
            activation['next_plan_basis_digest']==b and activation['plan_phase_receipt_digest']==pe['mission_cycle_event_digest'] and
            activation['host_license_granted'] is False,'native_activation_image')
    require(all(not x['effectful'] and x['step_class']!='act_candidate' for x in p['steps']),'restricted_effect')
    return dict(version='r11_native_mission_receipt_binding_v1',mission_id=c['mission_id'],lineage_id=c['lineage_id'],
        contract_digest=c['mission_contract_digest'],cycle=ms['cycle_index'],learn_prefix_digest=r['mission_learn_state_digest'],
        committed_replan_basis=b,replan_receipt_digest=rec['replan_phase_receipt_digest'],
        mission_replan_event_digest=re['mission_cycle_event_digest'],mission_plan_event_digest=pe['mission_cycle_event_digest'],
        mission_plan_state_digest=ms['mission_cycle_state_digest'],compiler_receipt_sha256=g['receipt_sha256'],
        native_plan_activation=activation,activation_obstruction=obstruction,issued_at_ms=ts,expires_at_ms=c['expires_at_ms'],
        plan_event_artifact_role='committed_replan_basis_not_compiled_plan_digest',
        canonical_full_mission_semantics_proved=False,execution_permission=False,authority_granted=False)

def percent_exact(x):
    if type(x) not in (int,float):raise Missing('r2_numeric_domain')
    q=Decimal(str(x))*100
    if not q.is_finite() or q<0 or q>100 or q!=q.to_integral_value():
        raise Missing('r2_nonrepresentable_wa_percentage')
    return int(q)

def project_r2(w,b):
    """Strict exact-domain projection, no rounding or forced selected ID."""
    g=w['generation'];r=g['receipt'];dec=g['decision']['snapshot'];pl=g['plural']['snapshot'];wa=g['wa']['snapshot'];p=g['plan']['snapshot']
    sid=r['selected_candidate_id']
    if not (dec['route']=='SELECT_CANDIDATE' and pl['route']=='CONSENSUS_CANDIDATE' and
        dec['selected_option_id']==pl['selected_option_id']==wa['source_selected_option_id']==sid):
        raise Missing('r2_selected_identity_or_route_not_representable')
    options=sorted(x['option_id'] for x in dec['options'])
    if set(options)!=set(dec['admissible_option_ids']) or set(options)!=set(pl['source_option_ids']) or set(options)!=set(wa['source_option_ids']):
        raise Missing('r2_option_domain_not_representable')
    rec=next(x for x in wa['wa_records'] if x['option_id']==sid)
    false=next(x for x in wa['false_harmony_records'] if x['option_id']==sid)
    flags=wa['plurality'];stake=pl['stakeholder_registry_digest']
    va=digest(seal([pl['veto_records'],pl['appeal_history']]))
    retained=sorted(pl['retained_alternative_ids'])
    base=dict(compiler_receipt_sha256=g['receipt_sha256'],transport_sha256=digest(seal(w['transport'])),
        carried_open_debts=r['open_debts'],counterevidence=sorted(set(r['source_counterevidence_digests']+r['dissent_evidence_digests'])),
        native_mission_binding_sha256=digest(seal(b)),authority_granted=False)
    fields=[
        ('decision',dict(selected=sid,options=options,native_state_digest=dec['decision_state_digest'])),
        ('plural',dict(selected=sid,options=options,retained_options=retained,stakeholder_digest=stake,veto_appeal_digest=va,route=pl['route'],native_state_digest=pl['plural_state_digest'])),
        ('wa',dict(selected=sid,upstream_route=pl['route'],stakeholder_digest=stake,veto_appeal_digest=va,
            profiled_options=sorted(x['option_id'] for x in wa['profiles']),retained_options=retained,route=wa['route'],
            all_profiled=flags['all_source_options_profiled'],retained=flags['retained_alternatives_preserved'],identity=flags['selected_identity_preserved'],
            stakeholders=flags['stakeholder_sections_preserved'],veto_appeal=flags['veto_and_appeal_history_preserved'],silent_substitution=flags['silent_substitution_detected'],
            confirmed=false['confirmed_false_harmony'],suspected=false['suspected_false_harmony'],
            minority=rec['minority_preserved'],dissent=rec['dissent_considered'],
            wa_lower=percent_exact(rec['wa_interval']['lower']),weakest_lower=percent_exact(rec['weakest_interval']['lower']),
            wa_floor=percent_exact(wa['thresholds']['minimum_wa_floor']),weakest_floor=percent_exact(wa['thresholds']['minimum_dimension_floor']),
            native_state_digest=wa['wa_state_digest'])),
        ('replan',dict(phase='replan',future_only=True,memory_overwrite=False,host_license_granted=False,native_state_digest=g['replan']['snapshot']['replan_state_digest'])),
        ('plan',dict(route=p['route'],selected=sid,local_effect=any(x['effectful'] for x in p['steps']),native_state_digest=p['plan_state_digest']))]
    require(m.wa_gate(fields[2][1])==wa['route'],'r2_wa_projection_mismatch')
    require(not fields[-1][1]['local_effect'],'r2_no_effect_only')
    return [(k,dict(base,**x)) for k,x in fields]

