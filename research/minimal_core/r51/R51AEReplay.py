"""Same-root termination diagnostic replay. No authority to retire or activate."""
from pathlib import Path
import tempfile, sys, zipfile, hashlib, json, subprocess, re

HEAD = '99c46ac1e815b44f0a86d53d5ecbf5146add1767'
MAIN = 'ed929d5b89d71dd15e4ee844ca95b9d300fedf63'
ARCHIVES = [(17080184409, 'cycle-sandbox-1', 152, 'db04bfee64bb0ad512e01003c1c9125ec0c908ec9c2dd34f9faecc4fedfd7235'), (17080851885, 'cycle-sandbox-2', 152, '9c3f31d6b48d8054425545192696572dac743dcf8212ce9f52d6ea6d236e46d5'), (17081069851, 'cycle-sandbox-3', 1969710, 'ff289296528d2c3d14e0771e9f3107368798e56d3a9036c4492cade663f92664'), (17081620097, 'cycle-independent-1', 895491, 'a321b057354f02c61255b28d54bd6ebbbae472c36b7868ffd18d5a718bb26a4c')]
BASE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1])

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
    seen=set()
    rows={}
    refused=[]
    for uid,name,size,sha in index:
        need(name not in seen,'duplicate')
        seen.add(name)
        m=re.fullmatch('cycle-(sandbox|independent)-([1-9][0-9]*)',name)
        need(m,'role')
        role,attempt=m.groups()
        path=Path(str(uid)+'.zip')
        need(path.stat().st_size==size and digest(path.read_bytes())==sha,'bytes')
        with zipfile.ZipFile(path) as z:
            names=z.namelist()
            need(len(names)==len(set(names)) and z.testzip() is None and
                 all(re.fullmatch('[a-zA-Z0-9][a-zA-Z0-9._-]*',n) for n in names),'zip')
            if names==['preflight']:
                need(z.read('preflight')==b'preflight-refused\n','preflight')
                refused.append((role,int(attempt),uid))
                continue
            need(('AE',role) not in rows,'duplicate service')
            r=json.loads(z.read('resident.json'))
            need(r['head']==HEAD and r['main']==MAIN and not r['production'],'source')
            modes=[x['mode'] for x in r['cycles']]
            need(modes in (['normal'],['normal','optimized']),'mode')
            if r['stopped']:
                need(len(modes)==2 and 'current.json' in names,'complete')
            else:
                c=json.loads(z.read('r65-cycle-'+modes[-1]+'.json'))
                need(c['refusal']=='CPU_BUDGET' and c['total_cpu_usec']>180000000 and c['drained'] and c['kill_issued'],'refusal')
            rows['AE',role]=dict(file=path.name,attempt=int(attempt),boot=r['boot'],profile=r['diagnostic_profile'],complete=r['stopped'])
    need(len(rows)==2 and len({x['boot'] for x in rows.values()})==2,'boots')
    for role,i,uid in refused:
        need(i<rows['AE',role]['attempt'],'attempt')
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
        src=src.replace('{}.get((',repr({})+'.get((')
        src=src.replace('17077805312.zip',files[0]).replace('17077261127.zip',files[1])
        src=src.replace('69c9e3cc6530d3967c0898e995df4157dcae2cfa','716945a7c07c188a8ed99492ffdc04a232566376')
        src=src.replace('2c6f71ac460beacfa7afa4cdb5939726f471be5b','ed929d5b89d71dd15e4ee844ca95b9d300fedf63').replace('3d54a3a2f7db942c264d0e2193a66576410f1a2b','7429e8e81b2845802f92ca0f95b0c7eb8bd85235').replace('current_v711','current_v712')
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

with tempfile.TemporaryDirectory() as d:
    data,status=replay('AE',rows,Path(d))
files=[rows['AE',role]['file'] for role in ROLES]
twins=[]
for mode,opts in [('normal',[]),('optimized',['-O'])]:
    raw=subprocess.check_output([sys.executable,'-I','-B',*opts,str(BASE/'R51AEBoundary.py'),*files])
    (OUT/('AE-'+mode+'-Boundary.json')).write_bytes(raw)
    twins.append(raw)
need(twins[0]==twins[1],'boundary')
save('summary',dict(profile_match=len({x['profile'] for x in rows.values()})==1,
     roles={k:rows['AE',k] for k in ROLES},preflight=refused,status=status,closure='HOLD'))
# Preserve unsuccessful prior-root attempts separately from both current observations.
prior=[(17080089038, 'cycle-sandbox-2', 9453, 'b9af654a602d13d04d2d3a69a7c0e259a370ef8039d41c8d3a688b8e0ee1823e'), (17080300970, 'cycle-sandbox-1', 152, '134878526de449ebad60a7e9ddd588149b4a87cb485687a5b2f42d9114d9e043'), (17080796477, 'cycle-independent-1', 784643, '0e64c46cad30177d26a474850e92f45f608883f847514f6592ee73fc2ddc70fa'), (17080991595, 'cycle-sandbox-3', 9411, '7907dc347f73c089f233e9946850b7af42127023c6d20d0c195edbade5101b88')]
for uid,name,size,sha in prior:
    f=Path(str(uid)+'.zip')
    need(f.stat().st_size==size and digest(f.read_bytes())==sha,'prior archive')
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'prior zip')
        if name.startswith('cycle-sandbox-'):
            need(z.read('preflight')==b'preflight-refused\n' and 'resident.json' not in z.namelist(),'prior setup')
            continue
        need(uid==17080796477,'prior id')
        r=json.loads(z.read('resident.json'))
        need(r['main']=='2c6f71ac460beacfa7afa4cdb5939726f471be5b' and
             r['head']=='759826787fcf8635e02fa556d7a663b5ea309def' and not r['stopped'],'prior root')
        row,=r['cycles']
        c=json.loads(z.read('r65-cycle-normal.json'))
        need(c['refusal']=='CPU_BUDGET' and c['total_cpu_usec']==180037593 and
             c['total_cpu_usec']==c['cgroup_cpu']['usage_usec']+c['monitor_cpu_usec'],'prior budget')
        need(row['collector_refusal']==['R51P_PATH 1 112 0 1 1 1 0 112 0 1 8'] and
             'r50-access-normal.json' not in z.namelist(),'prior path')
        sent,recv=[sorted((size,h) for pid,size,h in row['wire'][k]) for k in ['sendto','recvfrom']]
        need(len(sent)==101 and sent==recv,'prior IPC')
for mode,opts in [('normal',[]),('optimized',['-O'])]:
    for tag,script,arg in [('clock','R51AEClockCheck.py','aeclockinput'),('prior','R51AEBoundary.py','17080796477.zip')]:
        data=subprocess.check_output([sys.executable,'-I','-B',*opts,str(BASE/script),arg])
        (OUT/f'{tag}-{mode}.json').write_bytes(data)
        if mode=='optimized':need(data==(OUT/f'{tag}-normal.json').read_bytes(),'control')
