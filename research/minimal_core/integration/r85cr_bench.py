from pathlib import Path
source=Path(__file__).with_name('r85cr_r1_candidate.py').read_text()
exec(source[:source.index("from itertools import combinations\nQ=")])
from statistics import median
# Simulated reboot uses a durable epoch at the receiver, not in the 67 bits.
def receive(epoch,ack,sent,msg):
    if msg[0]!=epoch:return ack,True
    new=tuple(map(max,ack,msg[1]))
    return new,not all(x>=y for x,y in zip(new,sent))
a=(0,0,0)
s=(2,2,2)
check(receive(8,a,s,(7,s))==(a,True))
check(receive(8,a,s,(8,(1,1,1)))[1])
check(not receive(8,a,s,(8,s))[1])
# Without epoch isolation an old message cancels a different generation.
check(not receive(7,a,s,(7,s))[1])
for t in range(150):
    for o in range(t+1):
        for active in (True,False):
            n=save(a,s,active,t+12,12,o,t)
            ack,sent,busy,due,delay,since=restore(n,t)
            check(ack==list(a) and busy==active)
            if active:check(sent==s and due==t+12 and delay==12)
            for restart in (t,t+1,t+12,t+15,t+150):
                check((restart-o>=15)==(restart-since>=15))
# Time includes verification and codec checks. Reversing order mitigates warmup.
loop('ideal')
times={'base':[],'joint':[]}
for i in range(6):
    for arm in (list(times) if i%2==0 else list(reversed(times))):
        tic=time.process_time_ns()
        r=loop('auto',arm)
        times[arm].append(time.process_time_ns()-tic)
        check(r['trace']=='530bf53f8702077bc6ceb3c6e4719c13bea8562bc83f14ffaf8f3206754debde')
print(json.dumps(dict(samples_ns=times,median_ns={k:median(v) for k,v in times.items()},python=sys.version)))
