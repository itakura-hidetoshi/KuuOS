"""Run from integration directory with the adjacent candidate Python file."""
import pathlib,time,json,statistics
s=pathlib.Path(__file__).with_name("r85co_r2_candidate.py").read_text()
ns={}
exec(s.split("out=dict(votes=witnesses()")[0],ns)
modes=['single','always','infer','greedy','retained']
cpu={m:[] for m in modes}
for i in range(5):
    for m in modes[i:]+modes[:i]:
        t=time.process_time_ns()
        z=ns['loop'](m)
        cpu[m].append(time.process_time_ns()-t)
        if z['done']!=8060:raise RuntimeError(m)
print(json.dumps({m:dict(cpu_ns=v,median_ns=statistics.median(v)) for m,v in cpu.items()}))
