"""Synthetic pure transitions only. No real issuer, ledger, approval or retirement."""
import sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
for sub in ('r3','r22'):sys.path.insert(0,str(root/sub))
from lifecycle_common import step,initial,h,seal

def exercise(component_id):
    c=dict(component_id=component_id,activation_granted=False,old_authority_transferred=False)
    b=dict(old_head='fixture-v1',successor_head='fixture-v2',components=[c],old_targets=['fixture-v1'],
           successor_entries=['fixture-v2'],historical_evidence='synthetic',prefix_cases=[],coverage='fixture',
           old_schema_equivalence=False)
    profile=dict(provisional_selection=False,expected_cases=6,diagnostic_sha256=component_id,memorial_extra={})
    s=initial(b)
    events=[]
    def call(op,why=None,**data):
        nonlocal s
        t=len(events)+1
        p=dict(op=op,data=data,at=t,expires=100)
        try:z=step(s,p,b,profile=profile)
        except ValueError as err:
            if not why or str(err)!=why:raise
            events.append([op,why])
        else:
            if why:raise ValueError('unexpected admission')
            s=z
            events.append([op,s['phase']])
    basis=h(seal(b))
    call('LEASE',lease='a',module='fixture-v1')
    call('FADE')
    call('REVIEW','dependency_or_quiescence_unresolved',basis=basis)
    call('RELEASE',lease='a')
    call('REVIEW','autophagy_not_complete',basis=basis)
    call('CLOSE','authorization_or_quiescence_missing',approval='invalid')
    for flag in ('old_authority_transferred','activation_granted'):
        bad=dict(c,**{flag:True})
        try:step(s,dict(op='HARVEST',at=7,data=dict(component=bad)),dict(b,components=[bad]),profile=profile)
        except ValueError as err:
            if str(err)!='authority_capture':raise
            events.append(['HARVEST','authority_capture'])
        else:raise ValueError('capture')
    call('HARVEST',component=c)
    call('HARVEST','component_already_harvested',component=c)
    call('REVIEW',basis=basis)
    call('APPROVE',review=s['review']['receipt'])
    call('CLOSE',approval=s['approval']['receipt'])
    call('GRAVE','stable_observation_required',observation='none')
    for failures in (1,0):
        obs=dict(basis=basis,old_ingress_closed=True,successor_entry='fixture-v2',
            successor_checks=dict(expected_cases=6,passed_cases=6,summary_status='RUNTIME_CHECK_PASSED',
                                  artifact_sha256=component_id),
            source_bytes_retained=True,old_module_imports=failures,old_search_paths=0,
            forbidden_import_attempts=0,post_close_at=len(events)+1)
        call('OBSERVE',observation=obs)
        if failures:
            if s['successor_selected']:raise ValueError('alert')
            call('GRAVE','stable_observation_required',observation=s['observations'][-1]['receipt'])
    call('GRAVE',observation=s['observations'][-1]['receipt'])
    call('LEASE','old_ingress_closed',lease='b',module='fixture-v1')
    return dict(synthetic=True,component=component_id,events=events,memorial=s['memorial'])
