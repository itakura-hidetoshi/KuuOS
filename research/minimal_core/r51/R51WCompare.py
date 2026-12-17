import zipfile,json,hashlib,io,re,sys
from pathlib import Path
def require(ok):
    if not ok:raise ValueError('artifact binding')
def choose(index,fetch,run,attempt,head):
    require(index['total_count']==len(index['artifacts'])<=100)
    chosen={}
    seen=set()
    ids=set()
    for a in index['artifacts']:
        name=a['name']
        m=re.fullmatch(r'cycle-(sandbox|independent)-([1-9][0-9]*)',name)
        require(m and int(m[2])<=attempt and name not in seen and not a['expired'])
        seen.add(name)
        role=m[1]
        i=a['id']
        require(type(i)==int and i>0 and i not in ids)
        ids.add(i)
        meta=a.get('workflow_run')
        if meta is not None:require(meta['id']==run and meta['head_sha']==head)
        data=fetch('artifacts/%d/zip'%i)
        require(len(data)==a['size_in_bytes'] and 'sha256:'+hashlib.sha256(data).hexdigest()==a['digest'])
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            keys=z.namelist()
            require(len(keys)==len(set(keys)) and all(re.fullmatch('[a-zA-Z0-9][a-zA-Z0-9._-]*',k) for k in keys) and z.testzip() is None)
            if keys==['preflight'] and z.read('preflight')==b'preflight-refused\n':
                pass
                continue
            r=json.loads(z.read('resident.json'))
            c=json.loads(z.read('current.json'))
            require(role not in chosen and r['head']==c['harness']==head and r['main']==c['main']=='e6a5b589ae42eacca3c22edf954642d5bc7d3405')
            require(c['boot_hash']==hashlib.sha256(r['boot'].encode()).hexdigest() and r['production'] is False and r['stopped'] is True)
            require([x['mode'] for x in r['cycles']]==['normal','optimized'] and all(x['drained'] is True and x['errors']==[] for x in r['cycles']))
            chosen[role]=(i,{k:z.read(k) for k in keys if k.endswith('.json')})
    require(set(chosen)=={'sandbox','independent'})
    return chosen

index={'artifacts': [{'id': 17064006082, 'digest': 'sha256:ffab17c9f043ed0fad4d2a08cb3cf19a4bd6e013e3072a270059c5010117df64', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-sandbox-1', 'workflow_run': {'id': 49936720990, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'a0d02a77d5f5142088ffe55f7564518b8368d049'}}, {'id': 17063990971, 'digest': 'sha256:4acf0beace8ff0e3037eb2d8e20eec1cb6600eae820c35a8579afb68c7e57e05', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-sandbox-2', 'workflow_run': {'id': 49936720990, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'a0d02a77d5f5142088ffe55f7564518b8368d049'}}, {'id': 17063935815, 'digest': 'sha256:24b5ec156726f0f437062a5cc29e17518e5d028b3966eeabb3dab1d3f1d713c7', 'size_in_bytes': 815140, 'expired': False, 'name': 'cycle-independent-1', 'workflow_run': {'id': 49936720990, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'a0d02a77d5f5142088ffe55f7564518b8368d049'}}, {'id': 17063308321, 'digest': 'sha256:298ed6dfb102178bfd57b1c91d4862eccc4319c3f7572a2e68f6320b733024c3', 'size_in_bytes': 765771, 'expired': False, 'name': 'cycle-sandbox-3', 'workflow_run': {'id': 49936720990, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'a0d02a77d5f5142088ffe55f7564518b8368d049'}}], 'total_count': 4}
head='a0d02a77d5f5142088ffe55f7564518b8368d049'
def fetch(key):
    return Path(key.split('/')[1]+'.zip').read_bytes()
def verify():
    outcomes={}
    require(len(set(sys.argv[1:]))==2)
    for a in index['artifacts']:
        i=a['id'];raw=Path(str(i)+'.zip').read_bytes()
        require(a['workflow_run']['id']==49936720990 and a['workflow_run']['head_sha']==head)
        require('sha256:'+hashlib.sha256(raw).hexdigest()==a['digest'] and len(raw)==a['size_in_bytes'])
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            require(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
            if z.namelist()==['preflight']:
                require(z.read('preflight')==b'preflight-refused\n')
                outcomes[i]='preflight refusal'
                continue
            require(str(i)+'.zip' in sys.argv[1:])
            r=json.loads(z.read('resident.json'))
            require(r['head']==head and r['main']=='e6a5b589ae42eacca3c22edf954642d5bc7d3405' and not r['production'])
            if r['stopped']:
                require('current.json' in z.namelist())
                outcomes[i]='completed'
            else:
                require('current.json' not in z.namelist())
                c=json.loads(z.read('r65-cycle-'+r['cycles'][-1]['mode']+'.json'))
                require(c['refusal']=='CPU_BUDGET' and c['kill_issued'] and c['total_cpu_usec']>180000000)
                outcomes[i]='CPU_BUDGET'
    require(outcomes[17063935815]=='CPU_BUDGET')
    for order in (index['artifacts'],index['artifacts'][::-1]):
        try:choose(dict(index,artifacts=order),fetch,49936720990,3,head)
        except KeyError as e:require("current.json" in str(e))
        else:raise ValueError('incomplete input accepted')
    print(json.dumps(dict(archives=outcomes,selector_refusals=2,projection='NO_DATA',comparison='SKIPPED',closure='HOLD'),sort_keys=True))
verify()
