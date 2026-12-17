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
            require(role not in chosen and r['head']==c['harness']==head and r['main']==c['main']=='5ca12d623310b21438e72fe207b6c13e60f161b6')
            require(c['boot_hash']==hashlib.sha256(r['boot'].encode()).hexdigest() and r['production'] is False and r['stopped'] is True)
            require([x['mode'] for x in r['cycles']]==['normal','optimized'] and all(x['drained'] is True and x['errors']==[] for x in r['cycles']))
            chosen[role]=(i,{k:z.read(k) for k in keys if k.endswith('.json')})
    require(set(chosen)=={'sandbox','independent'})
    return chosen

index={'artifacts': [{'id': 17071390427, 'digest': 'sha256:efe2acd60e1ba88035dacd224ca5008ff8c6169a0b7ae9c57f17ac0493c1648c', 'size_in_bytes': 854773, 'expired': False, 'name': 'cycle-sandbox-1', 'workflow_run': {'id': 49952512418, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8'}}, {'id': 17070123466, 'digest': 'sha256:77bbe82a7f3cd73a1d61a7cdd32f4be324de9f705fd5d0e982c9c5d035eb8f16', 'size_in_bytes': 1848174, 'expired': False, 'name': 'cycle-independent-2', 'workflow_run': {'id': 49952512418, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8'}}, {'id': 17069218287, 'digest': 'sha256:3f75dc71bad1eddd5615ab24d38bdcbac08747ccfc6fd9ed24215c6c488346bd', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-independent-1', 'workflow_run': {'id': 49952512418, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8'}}], 'total_count': 3}
head='dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8'
def fetch(key):
    return Path(key.split('/')[1]+'.zip').read_bytes()
def verify():
    outcomes={}
    require(len(set(sys.argv[1:]))==2)
    for a in index['artifacts']:
        i=a['id'];raw=Path(str(i)+'.zip').read_bytes()
        require(a['workflow_run']['id']==49952512418 and a['workflow_run']['head_sha']==head)
        require('sha256:'+hashlib.sha256(raw).hexdigest()==a['digest'] and len(raw)==a['size_in_bytes'])
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            require(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
            if z.namelist()==['preflight']:
                require(z.read('preflight')==b'preflight-refused\n')
                outcomes[i]='preflight refusal'
                continue
            require(str(i)+'.zip' in sys.argv[1:])
            r=json.loads(z.read('resident.json'))
            require(r['head']==head and r['main']=='5ca12d623310b21438e72fe207b6c13e60f161b6' and not r['production'])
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
        try:choose(dict(index,artifacts=order),fetch,49952512418,2,head)
        except KeyError as e:require("current.json" in str(e))
        else:raise ValueError('incomplete input accepted')
    print(json.dumps(dict(archives=outcomes,selector_refusals=2,projection='NO_DATA',comparison='SKIPPED',closure='HOLD'),sort_keys=True))
verify()
