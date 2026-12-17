"""Verify the 3-symbol, 4-period full-window Moore quotient without any learned controller."""
from itertools import product, combinations
from pathlib import Path
import json

def require(condition):
    if not condition:
        raise ValueError("invalid quotient certificate")

def check(c):
    require(c['alphabet']==[0,1,2] and c['window']==4)
    xs=list(product(range(3),repeat=4))
    labels=c['classes']
    k=len(c['representatives'])
    require(len(labels)==81 and set(labels)==set(range(k)))
    for i,x in enumerate(c['representatives']):
        require(labels[xs.index(tuple(x))]==i)
    for x,label in zip(xs,labels):
        require(c['observations'][label]==(2 if len(set(x))<3 else 4))
        for a in range(3):
            require(c['transitions'][label][a]==labels[xs.index(x[1:]+(a,))])
    witnesses=c['witnesses']
    require([(i,j) for i,j,_ in witnesses]==list(combinations(range(k),2)))
    for i,j,word in witnesses:
        for a in word:
            require(a in range(3))
            i,j=[c['transitions'][z][a] for z in [i,j]]
        require(c['observations'][i]!=c['observations'][j])
    return k

if __name__=='__main__':
    source=Path(__file__).resolve().parent.parent/'design'/'R85BV_QUOTIENT_20261218.json'
    print(check(json.loads(source.read_text())))
