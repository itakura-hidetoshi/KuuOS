"""Same-root two-period diagnostic replay. No authority to retire or activate."""
from pathlib import Path
import tempfile, sys, zipfile, hashlib, json, subprocess, re

HEAD = 'b80259418c72c5a935d4ee4f9729e5a03aa4077c'
MAIN = '2c6f71ac460beacfa7afa4cdb5939726f471be5b'
ARCHIVES = [(17077158975, 'AB-cycle-sandbox-2', 152, '120492b71f56492eea8e0daf93ea465f02dd76f8ea57d21da830fe56ab9e0f9b'), (17077646918, 'AB-cycle-sandbox-1', 152, '9161970e4d9ced167cb0fb6bfa0a3b0dcfd308dae567180420ad3cf3392ed2d0'), (17078131259, 'AC-cycle-independent-1', 720278, '5919cf1656a2c947fd9830a0148407ee15df4a0117702eac8d10759754399cdc'), (17078595622, 'AB-cycle-independent-1', 759891, 'ade98b8a324746800770a273b8ad950bf20594643909e06e654ccfeb04b21fa6'), (17078672877, 'AC-cycle-sandbox-3', 1806074, '492568d20e828d7a2a6e6e42f652e93275d445e9d20f968379e960aae04683d3'), (17079061743, 'AB-cycle-sandbox-3', 875453, '53fb1a70e70c4843cc6513b4b27eaeb604b6c45d5f36c821a0d563004e6c9cfd')]
BASE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1])
ARMS = ('AB','AC')
ROLES = ('sandbox','independent')
TESTS = 'Parts History Provenance Measure Origin Join Residual Life Profile Gates Cost Bind Children Collector Descriptors'.split()
def need(ok, why):
    if not ok:
        raise ValueError(why)
def digest(data):
    return hashlib.sha256(data).hexdigest()
def save(name, data):
    (OUT/(name+'.json')).write_text(json.dumps(data,sort_keys=True)+'\n')

def bind(index):
    used=set()
    seen=set()
    rows={}
    refused=[]
    for uid,name,size,sha in index:
        need(uid not in used and name not in seen, 'duplicate')
        used.add(uid)
        seen.add(name)
        match=re.fullmatch(r'(AB|AC)-cycle-(sandbox|independent)-([1-9][0-9]*)',name)
        need(match,'name')
        arm,role,attempt=match.groups()
        first=ARMS[ROLES.index(role)]==arm
        path=Path(str(uid)+'.zip')
        need(path.stat().st_size==size and digest(path.read_bytes())==sha,'archive')
        with zipfile.ZipFile(path) as z:
            names=z.namelist()
            need(z.testzip() is None and len(names)==len(set(names)) and
                 all(re.fullmatch('[a-zA-Z0-9][a-zA-Z0-9._-]*',n) for n in names),'members')
            if names==['preflight']:
                need(first and z.read('preflight')==b'preflight-refused\n','preflight')
                refused.append((role,int(attempt),uid))
                continue
            need((arm,role) not in rows,'repeat service')
            read=lambda n:json.loads(z.read(n))
            field=lambda n:z.read('control-'+n).decode().strip()
            r=read('resident.json')
            need(r['main']==MAIN and r['head']==HEAD and r['production'] is False,'identity')
            need(field('arm')==arm and field('period')==('first' if first else 'second'),'sequence')
            bins=[line.split() for line in field('binaries').splitlines()]
            need([b[1] for b in bins]==['driver.py','R51Drain.so','py-source/lib/python3.12/lib-dynload/_kuu_r51n.so'],'paths')
            driver=BASE/('R51ADBaseline.py' if arm=='AB' else 'R51ACDriver.py')
            need(digest(driver.read_bytes())==bins[0][0] and bins[2][0]==field('native'),'binary')
            modes=[x['mode'] for x in r['cycles']]
            need(modes in (['normal'],['normal','optimized']),'mode')
            if r['stopped']:
                need(len(modes)==2 and 'current.json' in names,'completion')
            else:
                c=read('r65-cycle-'+modes[-1]+'.json')
                need(c['refusal']=='CPU_BUDGET' and c['drained'] and c['kill_issued'] and c['total_cpu_usec']>180000000,'termination')
            intervals=[]
            for x in r['cycles']:
                if not x['u_end']:continue
                diag,=x['u_end']
                cycle=read('r65-cycle-'+x['mode']+'.json')
                last=cycle['samples'][-1]
                begin,end=diag[-2:]
                need(cycle['start_ns']<=begin<=end<=cycle['end_ns'],'monotonic bracket')
                proc=read('r51i-roles-'+x['mode']+'.json')['processes'].get(str(diag[3]))
                intervals.append(dict(mode=x['mode'],last_saved_cpu_us=last['total_cpu_usec'],
                    last_saved_sample_to_lookup_ns=begin-last['sample_ns'],
                    lookup_end_to_cycle_end_ns=cycle['end_ns']-end,lookup_ns=end-begin,
                    tid=diag[3],start_ticks=[diag[4],diag[6]],namespace_inode=diag[5] or 'NO_DATA',
                    numeric_tid_terminal=[v[1] for v in proc['terminal']] if proc else 'NO_DATA',
                    actor_at_event='HOLD',kill_order='NO_DATA'))
            rows[arm,role]=dict(intervals=intervals,file=path.name,attempt=int(attempt),boot=r['boot'],profile=r['diagnostic_profile'],
                complete=r['stopped'],bins=[b[0] for b in bins],begin=read('control-work-before')['start'],
                end=read('control-work-after-O')['end'])
    for role,i,uid in refused:
        need(i<rows['AB',role]['attempt'],'refusal order')
    for role,(a,b) in zip(ROLES,[ARMS,ARMS[::-1]],strict=True):
        x,y=rows[a,role],rows[b,role]
        need(x['attempt']==y['attempt'] and x['boot']==y['boot'] and x['end']<y['begin'],'pair')
    need(len({x['boot'] for x in rows.values()})==2,'boots')
    for a in ARMS:
        need(rows[a,'sandbox']['bins']==rows[a,'independent']['bins'],'build')
    return rows,sorted(refused)

def replay(arm,rows,folder):
    files=[rows[arm,role]['file'] for role in ROLES]
    completed=all(rows[arm,role]['complete'] for role in ROLES)
    cases=TESTS+(['Compare'] if completed else [])
    for name in ['R51JRoles','R51K2SampleAudit']+['R51AC'+test for test in cases]:
        src=(BASE/('R51ADDescriptors.py' if name=='R51ACDescriptors' else name+'.py')).read_text()
        if name=='R51ACCompare':
            src=src[src.index('from pathlib import Path\nimport sys,hashlib,zipfile,json,tempfile,os'):]
        src=src.replace('3891981dd4e8dc800ac42f6d7e5e95d2e48a26ba',HEAD)
        src=src.replace('{}.get((',repr({('17078131259.zip', 'normal'): (['R51P_PATH 1 112 0 1 1 1 0 112 0 1 8'], 'CPU_BUDGET', 180034754, True, False)})+'.get((')
        src=src.replace('17077805312.zip',files[0]).replace('17077261127.zip',files[1])
        if arm=='AB':
            src=src.replace('69c9e3cc6530d3967c0898e995df4157dcae2cfa','c328954f02a63688f639aa47fbf11aa991a4cdfb')
            src=src.replace("'stat_read_parse'","'stat_read'")
        (folder/(name+'.py')).write_text(src)
    results={}
    for test in cases:
        path=folder/('R51AC'+test+'.py')
        args=(['16988651326.zip','16987667493.zip'] if test=='Profile' else [])+files
        twins=[]
        for mode,opts in [('normal',[]),('optimized',['-O'])]:
            data=subprocess.check_output([sys.executable,'-I','-B',*opts,str(path),*args])
            (OUT/f'{arm}-{mode}-{test}.json').write_bytes(data)
            twins.append(data)
        need(twins[0]==twins[1],test)
        results[test]=json.loads(twins[0])
    gates=results['Gates']['cycles']
    passed=completed and all(row['budget_pass'] for v in gates.values() for row in v['rows'])
    if completed:
        need((results['Compare']['original']=='PASS')==passed,'compare')
    return results['Residual']['runners'],('PASS' if passed else 'REJECT' if completed else 'INCOMPLETE')

rows,refused=bind(ARCHIVES)
need((rows,refused)==bind(ARCHIVES[::-1]),'index order')
for mutation in [ARCHIVES+ARCHIVES[:1],ARCHIVES[1:]+[(*ARCHIVES[0][:3],'0'*64)]]:
    try:bind(mutation)
    except ValueError:pass
    else:raise ValueError('mutation accepted')
data={}
status={}
for arm in ARMS:
    with tempfile.TemporaryDirectory() as d:
        data[arm],status[arm]=replay(arm,rows,Path(d))
matched=len({x['profile'] for x in rows.values()})==1
pairs=[]
if matched:
    for role in ROLES:
        a,b=[data[k][rows[k,role]['file']]['rows'] for k in ARMS]
        for x,y in zip(a,b):
            need(x['mode']==y['mode'],'mode order')
            if x['refusal'] or y['refusal']:continue
            pairs.append(dict(role=role,mode=x['mode'],ac_minus_ab_ns={k:y[k]-x[k] for k in
                ('cycle_ns','supervisor_ns','collector_ns','wall_ns')},
                parts={k:y['parts_ns'][k]-v for k,v in x['parts_ns'].items()}))
save('cross',dict(rows={a:{r:rows[a,r] for r in ROLES} for a in ARMS},preflight=refused,
    profile_match=matched,arm_budget=status,paired_completed=pairs,grave='HOLD',closure='HOLD'))

# Separate positive regression on complete prior same-root archives, never filled into AD.
prior=['17077805312.zip','17077261127.zip']
for path in prior:
    with zipfile.ZipFile(path) as z:
        r=json.loads(z.read('resident.json'))
        need(r['head']=='3891981dd4e8dc800ac42f6d7e5e95d2e48a26ba' and r['main']==MAIN and r['stopped'],'prior')
        need(r['boot'] not in {v['boot'] for v in rows.values()},'prior boot')
reference=None
for name,opts in [('normal',[]),('optimized',['-O'])]:
    data=subprocess.check_output([sys.executable,'-I','-B',*opts,str(BASE/'R51ADDescriptors.py'),*prior])
    (OUT/('prior-AC-'+name+'-Descriptors.json')).write_bytes(data)
    if reference is not None:need(data==reference,'prior replay')
    reference=data
