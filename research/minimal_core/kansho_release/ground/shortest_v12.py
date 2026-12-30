"""Search by length, for this pair only. Equal raw successors use one path."""
from cross_v12 import reach,a,b,move,exact,json
layer=[(reach(a),reach(b),'')]
hits=[]
for d in range(23):
    nxt=[]
    for u,v,w in layer:
        g=exact(u)
        if g!=exact(v):
            print(json.dumps(dict(pair=[a,b],word=w,depth=d,previous=hits,outputs=[g,not g]),sort_keys=True))
            raise SystemExit
        for c in ('01' if g else '0'):
            nxt.append((move(u,c,g),move(v,c,g),w+c))
    hits.append(len(layer))
    layer=nxt
print('HOLD')
