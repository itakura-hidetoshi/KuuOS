"""Replay two histories against every retained word and all prefixes of the new query."""
import json
from fractions import Fraction
from pathlib import Path
from ladder_v10 import obs,reach,move,exact
z=json.loads(Path('bank12.json').read_text())
a,b,t,q=z['witness']
w=t+q
x,y=reach(a),reach(b)
assert w not in z['Q'] and q in z['Q']
assert all(obs(x,u)==obs(y,u) for u in z['Q'])
def resolution(x,y):
    if x[3]!=y[3]:return None
    l,r=sum(x[:3]),sum(y[:3])
    v=max(Fraction(max(i*r,j*l),min(i*r,j*l))-1 for i,j in zip(x[:3],y[:3]))
    return v.denominator//v.numerator if v else 'equal'
point=resolution(x,y)
first=None
for i,c in enumerate(w):
    if exact(x)!=exact(y) and first is None:first=i
    x=move(x,c,exact(x))
    y=move(y,c,exact(y))
assert exact(x)!=exact(y)
print(json.dumps(dict(histories=[a,b],query=w,agreed=len(z['Q']),first_prefix=len(w) if first is None else first,
    start=point,end=resolution(x,y),counters=[x[3],y[3]],outputs=[exact(x),exact(y)]),sort_keys=True))
