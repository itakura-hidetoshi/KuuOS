"""R11: transport prior native dissent into a fresh deliberation.
Identity-only applicability within a fixed Learn/candidate/constraint context.
An unmatched claim remains a recorded obstruction; no automatic retargeting.
"""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r10'))
import generation as r10
import generation_v11 as r11
from generation_v11 import seal,unpack,digest,require,Missing,Conflict,PASS,BLOCKED,NO_DATA,unique,attempt,outcome

def candidate_map(candidates):
    require(type(candidates) is list,'candidate_field_type')
    d={x['candidate_id']:x['candidate_digest'] for x in candidates}
    require(len(d)==len(candidates) and all(type(x) is str and x and type(y) is str and y for x,y in d.items()),'candidate_identity')
    return d

def transport(prior,target_candidates):
    p=prior['plural']['snapshot'];old=candidate_map(prior['constrained']['candidates'])
    target=candidate_map(target_candidates)
    rows=[];vetoes=[];appeals=[]
    for kind,records,key in [('veto',p['veto_records'],'option_id'),('appeal',p['appeal_history'],'target_option_id')]:
        for record in records:
            oid=record[key];source_digest=old.get(oid)
            resolved=source_digest is not None and target.get(oid)==source_digest
            row=dict(kind=kind,source_plural_state_digest=p['plural_state_digest'],source_record=deepcopy(record),
                source_record_sha256=digest(seal(record)),source_candidate_id=oid,source_candidate_digest=source_digest,
                target_candidate_id=oid if resolved else None,target_candidate_digest=source_digest if resolved else None,
                applicability='EXACT_IDENTITY_REVALIDATION_REQUIRED' if resolved else 'UNRESOLVED',
                authority_transferred=False)
            rows.append(row)
            if resolved and kind=='veto':
                vetoes.append(dict(stakeholder_id=record['stakeholder_id'],claim={k:record[k] for k in
                    ('option_id','constraint_digest','evidence_digest','reason_digest')}))
            if resolved and kind=='appeal':
                appeals.append({k:deepcopy(record[k]) for k in ('appeal_id','stakeholder_id','target_option_id','reason_digest',
                    'evidence_digests','protected_boundary_claimed','source_inconsistency_claimed','materiality')})
    dissent=deepcopy(prior['receipt']['dissent_evidence_digests'])
    minority=deepcopy(prior['receipt']['minority_stakeholder_digests'])
    return dict(version='r11_identity_dissent_transport_v1',source_witness_sha256=digest(seal(prior)),
        source_candidate_field_digest=prior['constrained']['candidate_field_digest'],source_constraint_field_digest=prior['constrained']['constraint_field_digest'],
        source_plural_state_digest=p['plural_state_digest'],source_rows=rows,
        historical_veto_records=deepcopy(p['veto_records']),historical_appeal_history=deepcopy(p['appeal_history']),
        historical_minority_utility_records=[deepcopy(x) for x in p['utility_records'] if x['stance']!='support'],
        historical_dissent_digests=dissent,historical_minority_digests=minority,
        target_candidates=deepcopy(target_candidates),vetoes=vetoes,appeals=appeals,
        unresolved_count=sum(x['applicability']=='UNRESOLVED' for x in rows),
        scope='same_learn_prefix_exact_candidate_identity_only',past_records_unchanged=True,authority_transferred=False)

def construct_successor(loop,prior_spec,prior_raw,assessment,root=None):
    checked=r10.audit_generation(loop,prior_spec,prior_raw)
    if checked['status']==NO_DATA:raise Missing('prior_generation_unobserved:'+repr(checked['missing']))
    require(checked['status']==PASS,'prior_generation_invalid:'+repr(checked['errors']))
    prior=unpack(prior_raw,'prior_generation')
    require(type(assessment) is dict and set(assessment)=={'scores','weak_dialogue_ids','minimum_override','wa_zero_profile'},'successor_assessment_schema')
    t=transport(prior,prior['constrained']['candidates'])
    if t['unresolved_count']:raise Missing('dissent_applicability_unresolved:'+repr(t))
    spec=deepcopy(assessment)
    spec.update(vetoes=t['vetoes'],appeals=t['appeals'],generation_parent=digest(seal(t)),
        historical_dissent_digests=t['historical_dissent_digests'],historical_minority_digests=t['historical_minority_digests'])
    target=r11.construct(loop,spec,root)
    require(seal(target['constrained'])==seal(prior['constrained']),'transport_constraint_context_changed')
    p=target['plural']['snapshot'];r=target['receipt']
    require(p['plural_state_digest']!=t['source_plural_state_digest'],'new_generation_identity')
    require(seal(p['veto_records'])==seal(t['historical_veto_records']),'veto_revalidation_changed')
    require(seal(p['appeal_history'])==seal(t['historical_appeal_history']),'appeal_revalidation_changed')
    require(set(t['historical_dissent_digests'])<=set(r['dissent_evidence_digests']) and
        set(t['historical_minority_digests'])<=set(r['minority_stakeholder_digests']),'historical_dissent_or_minority_erased')
    require(r['generation_parent_sha256']==digest(seal(t)) and r['open_debts']==prior['receipt']['open_debts'] and
        r['source_counterevidence_digests']==prior['receipt']['source_counterevidence_digests'],'generation_parent_or_debt_binding')
    return dict(transport=t,target_spec=spec,generation=target,
        scope='two_replayed_deliberation_generations_same_unconsumed_learn_prefix',
        execution_permission=False,authority_granted=False)

def audit_successor(loop,prior_spec,prior_raw,assessment,raw):
    errors=[];missing=[]
    def check():
        if raw is None:raise Missing('successor_witness_missing')
        supplied=unpack(raw,'successor_witness')
        expected=construct_successor(loop,prior_spec,prior_raw,assessment)
        require(seal(supplied)==seal(expected),'successor_exact_native_image')
        return expected
    x=attempt(check,errors,missing,'successor')
    return dict(status=outcome(errors,missing),errors=errors,missing=missing,witness=x,
        authority_granted=False,execution_permission=False,admission_status=NO_DATA)
