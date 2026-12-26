"""Passive controller on a live host. Feedback is delayed until after a prediction."""
import sys,os,time,resource,json
from pathlib import Path
root=Path(__file__).parent
exec((root/'r85cu_trial.py').read_text().split('a=pair()')[0])
def clocks():
    line=Path('/proc/self/stat').read_text().split(') ')[1].split()
    return int(line[11])+int(line[12])
check(os.sysconf("SC_CLK_TCK")==100)
margin=20000000
limit=1200000000
program={}
for epoch in range(32):
    stress=bool((epoch//2)%2)
    fn=newLoop if epoch%2 else adaptive
    before=clocks()
    start=time.process_time_ns()
    row=fn('auto','learn')
    v=(clocks()-before)*10000000
    seen=v in program
    if not seen:
        # The rule tests the whole interval before deciding on a narrow sensor.
        program[v]='high' if limit+margin<v else 'low' if v+margin<=limit else 'measure'
    action=program[v]
    if action=='measure':
        sample=time.process_time_ns()-start
        decision=sample>limit
    else:
        decision=action=='high'
        sample=time.process_time_ns()-start
    # Monitor separately. On a bad envelope drop all rules generated under it.
    ok=abs(v-sample)<=margin
    if not ok:
        program.clear()
        decision=None
    else:check(decision==(sample>limit))
    print(json.dumps(dict(n=epoch,v=v,sample=sample,seen=seen,action=action,decision=decision,
        boundOK=ok,done=row['done'],trace=row['trace'],rules=len(program))),flush=True)
