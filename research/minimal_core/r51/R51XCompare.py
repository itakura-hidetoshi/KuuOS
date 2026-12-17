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
            require(role not in chosen and r['head']==c['harness']==head and r['main']==c['main']=='7307602f9e2adee60407073807814bd4dac6bda6')
            require(c['boot_hash']==hashlib.sha256(r['boot'].encode()).hexdigest() and r['production'] is False and r['stopped'] is True)
            require([x['mode'] for x in r['cycles']]==['normal','optimized'] and all(x['drained'] is True and x['errors']==[] for x in r['cycles']))
            chosen[role]=(i,{k:z.read(k) for k in keys if k.endswith('.json')})
    require(set(chosen)=={'sandbox','independent'})
    return chosen

index={'artifacts': [{'id': 17066740672, 'digest': 'sha256:d1c7834a33783017a2a4c49fac22611e6688e12cfdf4488804b7a397ff98281f', 'size_in_bytes': 1773178, 'expired': False, 'name': 'cycle-independent-2', 'workflow_run': {'id': 49941765036, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '1bae02b83d3050b93d683acfd760473d55d6ee6f'}}, {'id': 17066055230, 'digest': 'sha256:69bba74751a9b038ffea25e4eec0023c4fe57ffd61c5e57c5b397c8345746424', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-independent-1', 'workflow_run': {'id': 49941765036, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '1bae02b83d3050b93d683acfd760473d55d6ee6f'}}, {'id': 17065912587, 'digest': 'sha256:2b7727dcad377abfdd811cfa5bf704f178db2df307b27855988f3a009300954a', 'size_in_bytes': 810918, 'expired': False, 'name': 'cycle-sandbox-1', 'workflow_run': {'id': 49941765036, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '1bae02b83d3050b93d683acfd760473d55d6ee6f'}}], 'total_count': 3}
head='1bae02b83d3050b93d683acfd760473d55d6ee6f'
def fetch(key):
    return Path(key.split('/')[1]+'.zip').read_bytes()
def verify():
    outcomes={}
    require(len(set(sys.argv[1:]))==2)
    for a in index['artifacts']:
        i=a['id'];raw=Path(str(i)+'.zip').read_bytes()
        require(a['workflow_run']['id']==49941765036 and a['workflow_run']['head_sha']==head)
        require('sha256:'+hashlib.sha256(raw).hexdigest()==a['digest'] and len(raw)==a['size_in_bytes'])
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            require(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
            if z.namelist()==['preflight']:
                require(z.read('preflight')==b'preflight-refused\n')
                outcomes[i]='preflight refusal'
                continue
            require(str(i)+'.zip' in sys.argv[1:])
            r=json.loads(z.read('resident.json'))
            require(r['head']==head and r['main']=='7307602f9e2adee60407073807814bd4dac6bda6' and not r['production'])
            if r['stopped']:
                require('current.json' in z.namelist())
                outcomes[i]='completed'
            else:
                require('current.json' not in z.namelist())
                c=json.loads(z.read('r65-cycle-'+r['cycles'][-1]['mode']+'.json'))
                require(c['refusal']=='CPU_BUDGET' and c['kill_issued'] and c['total_cpu_usec']>180000000)
                outcomes[i]='CPU_BUDGET'
    require('CPU_BUDGET' in outcomes.values())
    for order in (index['artifacts'],index['artifacts'][::-1]):
        try:choose(dict(index,artifacts=order),fetch,49941765036,2,head)
        except KeyError as e:require("current.json" in str(e))
        else:raise ValueError('incomplete input accepted')
    print(json.dumps(dict(archives=outcomes,selector_refusals=2,projection='NO_DATA',comparison='SKIPPED',closure='HOLD'),sort_keys=True))
verify()
