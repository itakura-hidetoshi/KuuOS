"""Offline preparation only. No calls or prompt delivery. No provider evidence here."""
from pathlib import Path
import json
from pair_contract import tasks,canonical,digest,compare_records
C60='../../integration/kansho_k2.py'
BUDGET=dict(input_cap=2048,output_cap=512,time_ms_cap=60000,tool_cap=0,scan_cap=32)

def check(path,records):
    if not records:return {'status':'NO_DATA'}
    for r in records:
        if any(type(r[k])!=int or r[k]!=v for k,v in BUDGET.items()):
            raise ValueError('changed cap')
        for k in ('time_ms','tool'):
            n=r[k+'_used']
            if type(n)!=int or n<0 or n>BUDGET[k+'_cap']:raise ValueError('over budget')
        if not r['isolated'] is True or not r['no_answer_access'] is True:
            raise ValueError('unisolated')
    # A metadata match is not a signed attestation.
    return compare_records(path,records)

def prepare(path):
    cases=list(tasks(path))
    assert len(cases)==40
    refs=[]
    for i in range(0,len(cases),2):
        u,v=cases[i:i+2]
        x,y=map(lambda t:json.loads(t['prompt']),(u,v))
        assert x.pop('prior')=='NONE' and y.pop('prior')!='NONE'
        assert x==y and u['task']==v['task']==digest(x)
        refs.append([u['task'],digest(u['prompt']),digest(v['prompt'])])
    assert len({r[0] for r in refs})==20
    fixtures=[dict(task=t['task'],arm=t['arm'],session='fixture-'+str(i),
        snapshot='fixture',settings_digest='fixture',input_used=420,output_used=80,
        time_ms_used=1,tool_used=0,isolated=True,no_answer_access=True,
        prompt_digest=digest(t['prompt']),raw=canonical(list(range(32))),**BUDGET)
        for i,t in enumerate(cases)]
    assert check(path,fixtures)['status']=='matched_metadata_only'
    mutations=[dict(time_ms_cap=61000),dict(time_ms_used=60001),dict(tool_used=1),
               dict(tool_cap=1),dict(isolated=False),dict(no_answer_access=False),
               dict(session=fixtures[1]['session']),dict(prompt_digest=refs[0][2]),
               dict(snapshot='another'),dict(input_cap=2049),dict(output_cap=513),
               dict(output_used=513),dict(settings_digest='drift')]
    for delta in mutations:
        try:check(path,[dict(fixtures[0],**delta)]+fixtures[1:])
        except ValueError:continue
        raise AssertionError('accepted mismatched pair')
    return dict(cases=refs,budget=BUDGET,live=check(path,[]),synthetic_rejected=len(mutations),
                model_snapshot='NO_DATA',external_attestation='NO_DATA')

if __name__=='__main__':
    import sys
    out=prepare(sys.argv[1] if len(sys.argv)>1 else C60)
    Path('paired15.json').write_text(json.dumps(out,sort_keys=True)+'\n')
    print('PAIRED',len(out['cases']),out['live'],out['synthetic_rejected'])
