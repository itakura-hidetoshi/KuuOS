"""Predeclare balanced order and isolated contexts. Never infer independence from labels."""
from pair_contract import tasks,digest
from paired_v15 import BUDGET
from pathlib import Path
import json,sys

def schedule(path):
    cases=list(tasks(path))
    assert len(cases)==40
    pairs=sorted(zip(cases[::2],cases[1::2]),key=lambda p:digest(['v16-order',p[0]['task']]))
    # Within a pair, run one arm first. Separate its counterpart by 20 slots.
    first=[]
    second=[]
    for i,(x,y) in enumerate(pairs):
        assert x['task']==y['task'] and (x['arm'],y['arm'])==('before','after')
        a,b=json.loads(x['prompt']),json.loads(y['prompt'])
        assert a.pop('prior')=='NONE' and b.pop('prior')!='NONE' and a==b
        if i%2:x,y=y,x
        first.append(x)
        second.append(y)
    assert len({x['task'] for x in first})==20
    assert sum(x['arm']=='after' for x in first)==10
    slots=[dict(slot=i,task=c['task'],arm=c['arm'],prompt_digest=digest(c['prompt']))
           for i,c in enumerate(first+second)]
    assert len({x['prompt_digest'] for x in slots})==40
    return dict(schedule=slots,budget=BUDGET,statistic='sum(after-before) on 20 matched tasks',
        required=['authenticated snapshot and settings','40 isolated fresh sessions',
                  'no access to answers, shared memory, or previous outputs',
                  'slot and prompt binding, actual token, tool and time records'],
        authenticated_trials=0,live='NO_DATA')
if __name__=='__main__':
    r=schedule(sys.argv[1])
    Path('paired16.json').write_text(json.dumps(r,sort_keys=True)+'\n')
    print('PLAN',len(r['schedule']),r['live'])
