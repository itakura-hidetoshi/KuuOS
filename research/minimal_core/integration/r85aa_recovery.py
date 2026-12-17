"""Post-hoc only. Valid when V exactly reproduces the direct trace."""
import sys,json
from collections import Counter
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aa_routes import world,channel,Matcher
report=json.load(open(sys.argv[1]))
for e in ('stable','rewire','release'):
    counts=Counter()
    blocks=[0]*4
    for n in range(128):
        rows=world(e,n)
        for i in range(4):
            state=[Matcher(),Matcher()]
            times=[]
            for t,(_,nodes) in enumerate(rows,1):
                ps=channel(rows,e,n,i,t)
                for j,own in enumerate(nodes[i][0]):
                    k=state[j].choose()
                    direct=None
                    if own:
                        if t>16 and t%4 and k>=0 and ps[k] and ps[k][:2]==own[:2]:
                            if ps[k]!=own:raise ValueError('wrong payload')
                            times.append(t)
                            blocks[(t-17)//8]+=1
                        else:direct=own[2]
                    state[j].update(direct,[p[2] if p and p[0]==t else None for p in ps])
            before=any(t<25 for t in times)
            after=[t for t in times if t>=25]
            counts['before']+=before
            counts['both']+=before and bool(after)
            counts['post_'+str(min(after,default=0))]+=1
    if blocks!=[r[4] for r in report[e]['V'][0]]:raise ValueError('unmatched totals')
    print(e,json.dumps(counts,sort_keys=True))
