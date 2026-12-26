from pathlib import Path
from collections import Counter
import sys,json
def check(p):
    if not p:raise ValueError
a=[json.loads(s) for s in Path(__file__).with_name('r85cx_live.jsonl').read_text().splitlines()]
check(len(a)==32)
table=set()
stats=Counter()
for i,r in enumerate(a):
    v,t=r['v'],r['sample']
    check(r['n']==i and r['seen']==(v in table))
    check(r['done']==8060 and (i%2==0 or r['trace']==a[i-1]['trace']))
    if sys.argv[1]=='reference':
        votes={x>1200000000 for x in [max(0,v-20000000),v+20000000]}
        act='measure' if len(votes)>1 else 'high' if True in votes else 'low'
    else:act='high' if v>1220000000 else 'low' if v<=1180000000 else 'measure'
    check(r['action']==act)
    table.add(v)
    ok=abs(t-v)<=20000000
    check(ok==r['boundOK'])
    if ok:check(r['decision']==(t>1200000000))
    else:
        check(r['decision'] is None)
        table.clear()
    check(len(table)==r['rules'])
    stats['new' if not r['seen'] else 'reuse']+=1
    stats['hold']+=not ok
    stats[act]+=1
print(json.dumps(dict(live=stats),sort_keys=True))
