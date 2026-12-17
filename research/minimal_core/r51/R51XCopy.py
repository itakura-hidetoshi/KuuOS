"""Paired copy-only controls on identical JSON bytes, outside the service."""
import sys, json, time, pickle, io, marshal
from pathlib import Path
import _kuu_r51n as native

def need(x):
    if not x:raise ValueError('copy test')
def functions(tag):
    src=Path(__file__).with_name('R51'+tag+'Driver.py').read_text()
    env=dict(sys=sys,native=native)
    exec(src[src.index('def plan_tree'):src.index('class Decode:')],env)
    return env['plan_tree'],env['materialize'],env['disjoint']
def typed(value):
    f=io.BytesIO()
    p=pickle.Pickler(f,protocol=4)
    p.fast=True
    p.dump(value)
    return f.getvalue()
a,b=functions('W'),functions('X')
order='ABBABAAB'
rows=[]
for width in (1,8,64):
    obj={'name':'空','items':[{'v':[i,None,True,-0.0,1.0,2**100,{},[]],'s':'測定'*64} for i in range(width)]}
    raw=json.dumps(obj,ensure_ascii=False).encode()
    plans=[f(marshal.loads(marshal.dumps(json.loads(raw),2)))[0] for f,_,_ in (a,b)]
    expected=typed(obj)
    for i in range(128):
        x=a[1](plans[0])
        y=b[1](plans[1])
        z=b[1](plans[1])
        need(typed(x)==typed(y)==typed(z)==expected and b[2](y,z) and b[2](y,plans[1][0]))
        y['items'][i%width]['v'][-1].append(i)
        y['items'][i%width]['v'][-2]['x']=1
        y['items'].clear()
        need(typed(z)==typed(b[1](plans[1]))==expected)
    ns=[]
    for k in order:
        fn,plan=(a[1],plans[0]) if k=='A' else (b[1],plans[1])
        start=time.thread_time_ns()
        for _ in range(8192//width):fn(plan)
        ns.append(time.thread_time_ns()-start)
    rows.append([width,ns])
bad=([],())
for _ in range(33):bad=([[]],((0,bad),))
for item in (None,(1,()),([],[]),({},((),)),([{}],(('0',({},())),)),bad):
    try:native.materialize(item)
    except ValueError:pass
    else:raise ValueError('bad plan')
print(json.dumps(dict(equal=384,mutated=384,rejected=6,order=order,rows=rows)))
