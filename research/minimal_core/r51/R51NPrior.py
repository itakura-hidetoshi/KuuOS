"""R51N1 diagnostic only. Missing collector cannot establish any pass."""
import json,zipfile,hashlib
from pathlib import Path
pins={"16997536289.zip":"438ad26f19b0bab97c750cf7ece8e32ef63a1abda036c4f9ebd52295f6164211","16996921016.zip":"f40835d4988bc4e8f5661a4405b91de0506902a662c021b3703b99b9f1e3deea","16996541028.zip":"13f3682066b4d7884683fa9b22afcfc62c2b6fc521d0a69dc1d13ec0b1e4201b","16995504863.zip":"2a13014b0f8b95b27fb901c72e86febc7b228069741c4301034ccecf4e70090c","16994684791.zip":"94ac451c31447b20cbcc36c2e2356aad812c4cdc1e6b2f1574bc5677d2748f00"}
def need(v):
    if not v:raise ValueError('prior evidence')
def sha(b):return hashlib.sha256(b).hexdigest()
pre=[]
for name,h in pins.items():
    need(sha(Path(name).read_bytes())==h)
    with zipfile.ZipFile(name) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
        if name!='16997536289.zip':
            need(z.namelist()==['preflight'] and z.read('preflight').strip()==b'preflight-refused')
            pre.append(name)
            continue
        def read(k):return json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['main']=='4bd1f907a2f52fa7e5fe64aea035eb6c45ae227b' and r['head']=='dad061651cff3c0c2f94e8bf29a9f1dcebfaca4a' and not r['production'] and not r['stopped'])
        x,=r['cycles']
        c=read('r65-cycle-normal')
        need(c['mode']==x['mode']=='normal' and c['boot']==r['boot'] and c['poll_interval_ms']==20)
        need(c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000) and c['elapsed_ns']<=240000000000)
        need(c['total_cpu_usec']==c['monitor_cpu_usec']+c['cgroup_cpu']['usage_usec']==180040016)
        need(c['refusal']=='CPU_BUDGET' and c['kill_issued'] and c['drained'])
        need(not {'r50-access-normal.json','r65-inner-terminal-normal.json','reuse-fresh-normal.json','r65-cycle-optimized.json'}.intersection(z.namelist()))
        need(x['lineage_sha256']==sha(z.read('lineage-normal.json')) and not x['lineage_issues'])
        need(x['role_digest']==sha(z.read('r51i-roles-normal.json')))
        need(r['boot']==read('reuse-old-normal')['boot']==read('r36-origin-normal')['boot'])
        native=z.read('control-native').decode().strip()
        need(x['trace']['host_and_fixed']['$TEMP/py-source/lib/python3.12/lib-dynload/_kuu_r51n.so']==native)
        for key in ['control-diff','control-diff-O']:
            a=json.loads(z.read(key))
            need((a['equal'],a['rejections'],a['group_equal'],a['identity_rejections'])==(1024,3,7,2))
        out=dict(boot=r['boot'],profile=r['diagnostic_profile'],native=native,cycle_us=c['total_cpu_usec'],
                 refusal=c['refusal'],collector_ns='NO_DATA',supervisor_ns='NO_DATA',fresh='NO_DATA',
                 optimized='NO_DATA',wire_counts={k:len(v) for k,v in x['wire'].items()},
                 old_ticks=read('r36-origin-normal')['cpu_ticks']['thread_cpu'],closure='HOLD')
need(len(pre)==4)
print(json.dumps(dict(preflight=sorted(pre),sandbox=out),sort_keys=True))
