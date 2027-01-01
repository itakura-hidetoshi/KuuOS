"""Find a witnessed difference in the two final observation sets."""
from ladder_v10 import words,reach,obs
from pathlib import Path
import json
z=json.loads(Path('edge11.json').read_text())
base=words+[row[2] for row in json.loads(Path('frontier10.json').read_text())['rows']]
plans=[[r for t in ts for r in t['added']] for ts in (z['inc'],[z['fixed']])]
for i in range(2):
    target=base+[w for a,b,w in plans[1-i]]
    for a,b,w in reversed(plans[i]):
        if w in target:continue
        x,y=reach(a),reach(b)
        if all(obs(x,q)==obs(y,q) for q in target):
            assert obs(x,w)!=obs(y,w)
            print('WITNESS',i,a,b,w,len(target),flush=True)
            break
    else:print('HOLD',i)
