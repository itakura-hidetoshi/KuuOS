"""Replay failures explicitly. No positive certification.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51G2AccessAudit import verify
from R51G2SampleAudit import audit,need
from R51JJoin import HEAD
from R51JGates import gates
sandbox,independent=sys.argv[1:]
s=gates(sandbox);i=gates(independent)
need(not s['stopped'] and len(s['rows'])==1 and s['rows'][0]['refusal']=='CPU_BUDGET','sandbox')
need(i['stopped'] and [x['mode'] for x in i['rows']]==['normal','optimized'] and all(x['supervisor_excess_ns']>0 for x in i['rows']),'independent')
out=[]
for fn,path,reason in [(verify,sandbox,'identity'),(audit,independent,'budget')]:
    try:fn(path,HEAD)
    except ValueError as err:need(str(err)==reason,'unexpected');out.append([path,fn.__name__,reason])
    else:raise ValueError('accepted')
print(json.dumps(dict(refusals=out,closure='HOLD'),sort_keys=True))
