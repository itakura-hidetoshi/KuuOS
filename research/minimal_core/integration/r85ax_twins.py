"""R85AX exploratory matched-prefix analysis after frozen primary outputs.
Run with python -I -B from integration script path, argument path to verified normal.json.
"""
import hashlib,json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85aw_candidate as A
import r85aw_reference as B
r=json.load(open(sys.argv[1]))['replay']
pairs=[]
for a,b in [('111','131'),('333','313')]:
    for seed in sorted(set(r[a])&set(r[b]),key=int):
        v,w=r[a][seed],r[b][seed]
        n,j=v[:2]
        if n>32:continue
        if [n,j]!=w[:2]:raise ValueError(seed)
        prefixes=[f.world(int(seed),law)[:n] for f in (A,B) for law in (a,b)]
        if len(set(map(bytes,prefixes)))!=1:raise ValueError(seed)
        states=[]
        for f in (A,B):
            weights=(1,1,1)
            for tape in prefixes[0]:
                weights=f.advance(weights,tape>>1&1 if tape&1 else None,1)
            states.append(weights)
        if states[0]!=states[1] or 16*states[0][j]>=sum(states[0]):raise ValueError(seed)
        diff=[x[3][0][1]-x[3][1][1] for x in (v,w)]
        counts=[x[3][0][0] for x in (v,w)]
        pairs.append(dict(laws=[a,b],seed=int(seed),request=n,expert=j+1,
            prefix_sha256=hashlib.sha256(bytes(prefixes[0])).hexdigest(),weights=states[0],
            pending=counts,keep_minus_cut_nano=diff,opposite=bool(min(counts) and diff[0]*diff[1]<0)))
print(json.dumps(pairs,sort_keys=True,indent=2))
