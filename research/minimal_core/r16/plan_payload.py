"""Common PlanOS payload constructor, extracted from R9 Plan branch only.
No R9 import and no candidate selection or execution grant.
"""
from copy import deepcopy
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r8_r2'))
from next_cycle_replay import label_digest,Conflict

ROUTES={'REPAIR_PLAN_CANDIDATE','REOBSERVATION_PLAN_CANDIDATE','HOLD'}

def plan_payload(c,stem,state,phase,prior=None,steps=None):
    if stem!='plan':raise Conflict('unknown_phase:'+stem+':'+phase)
    rp=c['rp'];selected=c['selected']['candidate_id'];ctx=c['ctx'];d=c['debt']
    if rp['route'] not in ROUTES:raise KeyError(rp['route'])
    h=lambda tag:label_digest(ctx,stem,tag)
    nonauth=deepcopy(state['non_authority'])
    if phase=='decompose':return {'steps':steps}
    if phase in ('order','resource','guard','checkpoint','verify'):
        key={'order':'dependency','resource':'resource','guard':'guard','checkpoint':'checkpoint','verify':'verification'}[phase]
        return {key+'_receipt_digest':h(key)}
    if phase=='commit':return {'future_only':True,'memory_overwrite':False,'plan_not_execution':True,'plan_not_host_license':True,
        'source_identity_preserved':True,'activation_boundary':'mission_plan_phase_only','non_authority':nonauth}
    raise Conflict('unknown_phase:'+stem+':'+phase)
