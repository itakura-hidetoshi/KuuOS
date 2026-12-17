import json,statistics,sys,time
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85q_boundaries import explicit,law
from r85q_stream import stream

def online(bits):
    _,post,moment=stream(bits)
    return tuple(post),moment

bits=[1]*32+[0]*8
if explicit(bits)!=online(bits):raise ValueError('benchmark')
cost={'explicit':[],'online':[]}
for k in range(16):
    order=[explicit,online]
    if k%2:order.reverse()
    for method in order:
        start=time.thread_time_ns()
        for _ in range(128):method(bits)
        cost[method.__name__].append(time.thread_time_ns()-start)
print(json.dumps(dict(block_ns=cost,ns_per_call={k:statistics.median(v)/128 for k,v in cost.items()},
                      warm_law_entries=law.cache_info().currsize)))
