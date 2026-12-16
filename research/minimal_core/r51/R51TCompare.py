import contextlib,io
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
                print('preflight',i,name)
                continue
            r=json.loads(z.read('resident.json'))
            c=json.loads(z.read('current.json'))
            require(role not in chosen and r['head']==c['harness']==head and r['main']==c['main']=='e6a5b589ae42eacca3c22edf954642d5bc7d3405')
            require(c['boot_hash']==hashlib.sha256(r['boot'].encode()).hexdigest() and r['production'] is False and r['stopped'] is True)
            require([x['mode'] for x in r['cycles']]==['normal','optimized'] and all(x['drained'] is True and x['errors']==[] for x in r['cycles']))
            chosen[role]=(i,{k:z.read(k) for k in keys if k.endswith('.json')})
    require(set(chosen)=={'sandbox','independent'})
    return chosen

index={'artifacts': [{'id': 17057223042, 'digest': 'sha256:3a84e5b8ae6e4b5a9af1d337ac618e6b386a01aa432f69a7f5b46b794880c327', 'size_in_bytes': 701226, 'expired': False, 'name': 'cycle-independent-1', 'workflow_run': {'id': 49923970805, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'f55c07277399b2e8e429f43a4d63e3f6e1071826'}}, {'id': 17056987975, 'digest': 'sha256:d5879646803f24f382b1c835f700ccc13485ee210e748e5df3049c46c1d5b7c2', 'size_in_bytes': 746987, 'expired': False, 'name': 'cycle-sandbox-2', 'workflow_run': {'id': 49923970805, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'f55c07277399b2e8e429f43a4d63e3f6e1071826'}}, {'id': 17056668902, 'digest': 'sha256:a3c3b1b55fff38eba51e126822c2f6fdc83737591d2d2e192c4e81f87ba7ef2b', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-sandbox-1', 'workflow_run': {'id': 49923970805, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': 'f55c07277399b2e8e429f43a4d63e3f6e1071826'}}], 'total_count': 3}
head='f55c07277399b2e8e429f43a4d63e3f6e1071826'
def fetch(key):
    return Path(key.split('/')[1]+'.zip').read_bytes()
def verify():
    outcomes={}
    require(len(set(sys.argv[1:]))==2)
    for a in index['artifacts']:
        i=a['id'];raw=Path(str(i)+'.zip').read_bytes()
        require(a['workflow_run']['id']==49923970805 and a['workflow_run']['head_sha']==head)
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
    require(outcomes[17057223042]=='CPU_BUDGET')
    for order in (index['artifacts'],index['artifacts'][::-1]):
        try:
            with contextlib.redirect_stdout(io.StringIO()):choose(dict(index,artifacts=order),fetch,49923970805,2,head)
        except KeyError as e:require(e.args==("There is no item named 'current.json' in the archive",))
        else:raise ValueError('incomplete input accepted')
    print(json.dumps(dict(archives=outcomes,selector_refusals=2,projection='NO_DATA',comparison='SKIPPED',closure='HOLD'),sort_keys=True))
verify()
