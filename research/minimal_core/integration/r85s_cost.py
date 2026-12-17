"""Window only, including checkpoint/normalizer setup and final choice."""
import time,statistics,itertools,json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85s_restore import step,rebuild,infer
prefix=[1]*16+[0]*8
old=rebuild(24,16)
new=tuple(infer(prefix)[-1])
tails=list(itertools.product((0,1),repeat=8))

def window(bits,dual):
    q=new
    z=sum(q)
    if dual:
        k=old
        s=sum(k)
    else:
        snapshot=(24,16)
        count=0
    for y in bits:
        q=step(q,y)
        if dual:k=step(k,y)
        else:count+=y
    if not dual:
        t,a=snapshot
        k=rebuild(t+8,a+count)
        s=sum(rebuild(t,a))
    return q if sum(q)*s>sum(k)*z else k

if any(window(seq,True)!=window(seq,False) for seq in tails):raise ValueError('window')
samples={'dual':[],'snapshot':[]}
for j in range(16):
    for mode in ([True,False] if j%2 else [False,True]):
        start=time.thread_time_ns()
        for seq in tails:window(seq,mode)
        samples['dual' if mode else 'snapshot'].append(time.thread_time_ns()-start)
print(json.dumps(dict(block_ns=samples,ns_per_call={k:statistics.median(v)/256 for k,v in samples.items()})))
