"""Paired readings from a dedicated whole-device meter. Energies are integer microjoules.
Use a JSON list of blocks with a unique id, meter ID, whole_device=true and A/B
objects. Each arm has raw_uj, idle_uj, error_uj (total absolute arm uncertainty,
including baseline error), units (completed work), and costs recorded
outside the metered interval. Costs must be upper bounds, not duplicated.
"""
import json,sys
from pathlib import Path

def evaluate(records):
    if not records:return dict(energy="NO_DATA",net=None)
    seen=set()
    total=0
    def natural(t):
        if type(t)!=int or t<0:raise ValueError
        return t
    try:
        meter=records[0]['meter']
        if not isinstance(meter,str) or not meter.strip():raise ValueError
        for r in records:
            if r['whole_device'] is not True or r['meter']!=meter:raise ValueError
            if not r['id'] or r['id'] in seen:raise ValueError
            seen.add(r['id'])
            a,b=r['A'],r['B']
            if not natural(a['units']) or natural(b['units'])!=a['units']:raise ValueError
            for t in (a,b):
                for field in ('raw_uj','idle_uj','error_uj'):natural(t[field])
            # Upper bound of A minus B, also allowing idle to exceed raw.
            total+=a['raw_uj']-a['idle_uj']+a['error_uj']+natural(r['additional_uj'])+natural(r['replay_uj'])
            total-=b['raw_uj']-b['idle_uj']-b['error_uj']
    except (ValueError,KeyError,TypeError,IndexError):
        return dict(energy="HOLD",net=None)
    return dict(energy="SAVING" if total<0 else "HOLD",net=-total,blocks=len(seen))

def controls():
    a=dict(raw_uj=100,idle_uj=15,error_uj=2,units=100)
    b=dict(raw_uj=110,idle_uj=15,error_uj=3,units=100)
    p=dict(id='ab',meter='synthetic',whole_device=True,A=a,B=b,additional_uj=2,replay_uj=1)
    assert evaluate([])['energy']=='NO_DATA'
    assert evaluate([p])['net']==2
    assert evaluate([p,dict(p,id='ba',replay_uj=4)])['net']==1
    assert evaluate([p,dict(p,id='ba',replay_uj=5)])['energy']=='HOLD'
    for bad in [dict(p,A=dict(a,units=0)),dict(p,whole_device=False),dict(p,additional_uj=None),
                dict(p,A=dict(a,raw_uj=-1)),dict(p,B=dict(b,units=50))]:
        assert evaluate([bad])['net'] is None
    assert evaluate([p,p])['net'] is None

if __name__=='__main__':
    controls()
    print(json.dumps(evaluate(json.loads(Path(sys.argv[1]).read_text()) if len(sys.argv)>1 else [])))
