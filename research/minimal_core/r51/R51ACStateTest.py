"""Controlled sampler replay. Stubbed inputs, no claim about procfs timing."""
from pathlib import Path
import json,time,statistics
def need(v,msg):
    if not v:raise ValueError(msg)
def fixture(letter):
    s=Path(__file__).with_name('R51'+letter+'Driver.py').read_text()
    env=dict(time=time,need=need)
    if letter in ('AB','AC'):
        exec(s[s.index('zrows='):s.index('def cpu_rows'):],env)
    exec("""def create(bad):
    procs_paths,cpu_paths,guards={},{},{}
    costs={'sample':[37,0]}
    checks=0
    take=False
    log=[]
    def read_active(path):
        log.append(path.name)
        return b'47 48'
    def direct(pid):
        log.append(pid)
        return dict(start_ticks=42+int(bad==1),cgroup='0::/other' if bad==2 else '0::/g')
    prior=descendant=direct
"""+s[s.index('    def sample(group,identities,rootpid):'):s.index('    original_populated=')]+"""
    return sample,costs,log
""",env)
    return env['create']
fs=list(map(fixture,('AB','AC')))
times=[[],[]]
for i in range(12):
    result=[]
    for k in (i%2,1-i%2):
        sample,costs,log=fs[k](0)
        group=Path('/g')
        ids={(47,42):{}}
        a=time.thread_time_ns()
        for j in range(512):
            sample(group,ids,47)
            costs['sample'][0]+=1
        times[k].append(time.thread_time_ns()-a)
        result.append((ids,log))
    need(result[0]==result[1] and len(log)==1540,'trace')
for bad,msg in enumerate(['direct worker changed','r37_membership_mismatch'],1):
    for fn in fs:
        for phase in (37,38):
            sample,costs,log=fn(bad)
            costs['sample'][0]=phase
            try:sample(group,{(47,42):{}},47)
            except ValueError as e:need(str(e)==msg,'wrong refusal')
            else:raise ValueError('accepted')
print(json.dumps(dict(rejected=8,equal=6144,median_ns=list(map(statistics.median,times)),blocks_ns=times)))
