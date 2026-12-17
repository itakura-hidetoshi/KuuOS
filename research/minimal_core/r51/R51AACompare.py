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

index={'artifacts': [{'id': 17073346245, 'digest': 'sha256:995e8cc9dcb9a3e8d71df69d7622bfae7d9426297910ab0976f071e6902c04c8', 'size_in_bytes': 1831442, 'expired': False, 'name': 'cycle-independent-3', 'workflow_run': {'id': 49956596693, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '6143dbc8d05da39aa69c27c87043487a60ccd26f'}}, {'id': 17072786437, 'digest': 'sha256:37d28ab02538c017c5073653cba519a0391f7f1bb71f2502e3cee15e825abcb3', 'size_in_bytes': 1846215, 'expired': False, 'name': 'cycle-sandbox-1', 'workflow_run': {'id': 49956596693, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '6143dbc8d05da39aa69c27c87043487a60ccd26f'}}, {'id': 17072701968, 'digest': 'sha256:67b7d914256785482ceaa38e75184dc03ff855c5971c8c3fcbae640804b9e2d0', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-independent-2', 'workflow_run': {'id': 49956596693, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '6143dbc8d05da39aa69c27c87043487a60ccd26f'}}, {'id': 17071213861, 'digest': 'sha256:cb8c9861576e28fb38ffa8a3f736dfe05d415846237b6570fd284b56a9984cc4', 'size_in_bytes': 152, 'expired': False, 'name': 'cycle-independent-1', 'workflow_run': {'id': 49956596693, 'repository_id': 1235298309, 'head_repository_id': 1235298309, 'head_branch': 'research/native-boot-14dd0771-20261215-r1', 'head_sha': '6143dbc8d05da39aa69c27c87043487a60ccd26f'}}], 'total_count': 4}
head='6143dbc8d05da39aa69c27c87043487a60ccd26f'
def fetch(key):
    return Path(key.split('/')[1]+'.zip').read_bytes()
def verify():
    outcomes={}
    require(len(set(sys.argv[1:]))==2)
    for a in index['artifacts']:
        i=a['id'];raw=Path(str(i)+'.zip').read_bytes()
        require(a['workflow_run']['id']==49956596693 and a['workflow_run']['head_sha']==head)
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
    require(len([v for v in outcomes.values() if v=='completed'])==2)
    for order in (index['artifacts'],index['artifacts'][::-1]):
        require(len(choose(dict(index,artifacts=order),fetch,49956596693,3,head))==2)
verify()
from pathlib import Path
import sys,hashlib,zipfile,json,tempfile,os
def need(ok,msg):
    if not ok:raise ValueError(msg)
def audit_zip():
    for role,f in zip(['sandbox','independent'],sys.argv[1:3],strict=True):
        root=Path('cycle-'+role);root.mkdir()
        with zipfile.ZipFile(f) as z:
            need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'archive')
            for k in z.namelist():
                need(Path(k).name==k and not k.startswith('.'),'entry')
                if k.endswith('.json'):(root/k).write_bytes(z.read(k))
head='6143dbc8d05da39aa69c27c87043487a60ccd26f'
main='5ca12d623310b21438e72fe207b6c13e60f161b6'
tree='1a0614efb6dcdb22e574a427e2facd27385fa90e'
with tempfile.TemporaryDirectory() as td:
    start=os.getcwd()
    sys.argv[1:]=[str(Path(p).resolve()) for p in sys.argv[1:]]
    os.chdir(td)
    audit_zip()
    a,b=[json.loads(Path('cycle-'+k+'/current.json').read_bytes()) for k in ['sandbox','independent']]
    need(a.pop('boot_hash')!=b.pop('boot_hash'),'boot')
    for x in [a,b]:
        x.pop('raw_result_sha256')
        need(x['harness']==head and x['main']==main,'source')
    need(a==b,'projection')
    sys.argv=[sys.argv[0],main,tree,head]
    import contextlib,io
    raw=(
        '"""Independent arithmetic checks of scoped KuuOS service evidence on a third runner."""\n'
        'from pathlib import Path\n'
        'import hashlib,json,sys\n'
        'def sha(b):return hashlib.sha256(b).hexdigest()\n'
        'def check(v,why):\n'
        '    if not v: raise ValueError(why)\n'
        'def audit(root,main,tree,head,detail):\n'
        "    def read(n):return json.loads((root/(n+'.json')).read_bytes())\n"
        "    def pin(n):return sha((root/(n+'.json')).read_bytes())\n"
        "    c=read('current')\n"
        "    r=read('r65-r6-result')\n"
        "    check(c['main']==main==r['fixed_execution_main'] and c['tree']==tree==r['fixed_execution_tree'] and c['harness']==head,'source')\n"
        "    check(c['raw_result_sha256']==pin('r65-r6-result') and r['R2_oracle_result_sha256']==pin('result') and r['archive_preflight_sha256']==pin('r65-r6-archive-preflight'),'receipt')\n"
        "    check(c['fixtures']==17416 and c['historical_artifacts']==16 and r['whole_cycle_budget_certified'] is True,'scope')\n"
        '    p=dict(actual_stale_request_refusals=2,actual_new_completed_operations=2,old_completion_receipts=0,actual_nested_fault_refusals=3,actual_whole_cycle_budget_passes=2,normal_optimized_semantics_exact=True)\n'
        "    check(c['projection']==p and all(r[k]==v and type(r[k]) is type(v) for k,v in p.items()),'projection')\n"
        '    results={}\n'
        "    for mode,reason in [('cpu','CPU_BUDGET'),('wall','WALL_BUDGET'),('nonzero','WORKER_NONZERO'),('normal',None),('optimized',None)]:\n"
        "        z=read('r65-cycle-'+mode)\n"
        "        i=read('r65-inner-'+mode)\n"
        "        check(i['pid']==z['inner_pid'] and z['mode']==mode and z['boot']==i['boot'] and sha(z['boot'].encode())==c['boot_hash'],'boot')\n"
        "        check(z['drained'] is True and z['refusal']==reason,'termination')\n"
        '        for item in (r,z,i):\n'
        "            check(all(item[k] is False for k in ('authority','production_activation','execution_permission')),'authority')\n"
        "        elapsed=z['end_ns']-z['start_ns']\n"
        "        use=z['cpu_after']['usage_usec']-z['cpu_before']['usage_usec']\n"
        "        cpu=use+z['monitor_cpu_usec']\n"
        "        check(use==z['cgroup_cpu']['usage_usec'] and cpu==z['total_cpu_usec'] and elapsed==z['elapsed_ns'],'arithmetic')\n"
        '        if reason:\n'
        "            check(z['exit_code']!=0 and z['kill_issued'] is (mode!='nonzero'),'fault')\n"
        "            if mode=='cpu':check(cpu>400000,'cpu fault')\n"
        "            if mode=='wall':check(elapsed>1000000000,'wall fault')\n"
        '            continue\n'
        "        s=r['mode_stats'][mode]\n"
        "        t=read('r65-inner-terminal-'+mode)\n"
        "        check(t['pid']==i['pid'] and t['boot']==i['boot'] and z['start_ns']<=i['started_ns']<=t['finished_ns']<=z['end_ns'],'interval')\n"
        "        check(z['exit_code']==0 and z['kill_issued'] is False and not z['remaining_child_groups'],'exit')\n"
        "        check(cpu==s['cycle_cpu_usec']<=180000000 and elapsed==s['cycle_elapsed_ns']<=240000000000,'resource')\n"
        "        check(0<t['supervisor_cpu_usec']+z['monitor_cpu_usec']==s['combined_supervisor_cpu_usec']<=5000000,'supervisor')\n"
        "        samples=z['samples']\n"
        "        check(len(samples)==s['sample_count']>2,'samples')\n"
        "        check(all(x['cgroup_cpu']['usage_usec']+x['monitor_cpu_usec']==x['total_cpu_usec']<=cpu for x in samples),'sample sum')\n"
        "        check(all(a['sample_ns']<b['sample_ns'] and a['total_cpu_usec']<=b['total_cpu_usec'] for a,b in zip(samples,samples[1:])),'monotone')\n"
        '        if detail:\n'
        "            old,new=read('old-'+mode),read('fresh-'+mode)\n"
        "            check(old['old_service_cpu_usec']+old['new_service_cpu_usec']+new['service_cpu_usec']==s['combined_service_cpu_usec']<=10000000,'service')\n"
        "            check(old['total_cpu_usec']+new['total_cpu_usec']==s['individual_cpu_sum_usec']<=use,'subtotal')\n"
        "        results[mode]=[cpu,elapsed,len(samples),s['combined_service_cpu_usec'],s['combined_supervisor_cpu_usec']]\n"
        "    return dict(boot=c['boot_hash'],metrics=results,projection=p)\n"
        "if __name__=='__main__':\n"
        '    main,tree,head=sys.argv[1:]\n'
        "    reports=[audit(Path('cycle-'+role),main,tree,head,True) for role in ('independent','sandbox')]\n"
        "    check(reports[0]['boot']!=reports[1]['boot'],'boot collision')\n"
        '    platforms={}\n'
        '    static={}\n'
        '    openings={}\n'
        "    check(len({json.loads(Path('cycle-'+r+'/resident.json').read_bytes())['diagnostic_profile'] for r in ('sandbox','independent')})==1,'mixed profiles')\n"
        "    for role in ('sandbox','independent'):\n"
        "        base=Path('cycle-'+role)\n"
        "        rec=json.loads((base/'resident.json').read_bytes())\n"
        "        check(rec['stopped'] is True and rec['head']==head and rec['main']==main and rec['production'] is False,'supervisor')\n"
        "        check([x['mode'] for x in rec['cycles']]==['normal','optimized'],'cycles')\n"
        '        last=-1\n'
        "        for row in rec['cycles']:\n"
        "            b=(base/('r65-cycle-'+row['mode']+'.json')).read_bytes()\n"
        "            check(sha(b)==row['sha256'] and json.loads(b)['boot']==rec['boot'] and row['drained'] is True,'binding')\n"
        "            check(row['watch_count']>0 and row['errors']==[] and row['opened'],'coverage')\n"
        "            check(row['opened']==openings.setdefault(row['mode'],row['opened']),'dependency delta')\n"
        "            tr=row['trace']\n"
        "            check(row['private_mount']!=row['parent_mount'] and row['private_mount'].startswith('mnt:['),'namespace')\n"
        '            pins={"$REPO/.git/config": "6a4c301e8cdf3886c0aa010e3b032ae47f48982dce1184f0180b62354dd6a773", "$REPO/.git/worktrees/r65-r2-fixed/HEAD": "eda262462e12a0baae205af07446b3756ee4bb7ae904cd4c6958d975ab938b5f", "$REPO/.git/worktrees/r65-r2-fixed/commondir": "340ddcb67a6204f742cd1e28e5b462622dde7daaa8ee36001897196aacdc6d47", "$TEMP/current-root/.git": "751fd5fb823bed2ffddd9a78cbb9d9b6e85b566d81c02a721de782075f528c70", "/etc/gitconfig": "b1c52e2f4bd7cfa785b770e18ab28ab95c917c9fd4ec9f38ffb78c6647a275e3", "/etc/ld.so.cache": "b6068d0301c8b1c9b1cde616fe33aff858dd3fe4bd72ebf0d196a4b7be9312d3", "/etc/locale.alias": "c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b", "/etc/nsswitch.conf": "b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57", "/etc/passwd": "86951686373f0dfee9ac38c739c52d30c863d70ac5b31145aa24f066149dbbce", "/etc/ssl/openssl.cnf": "529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}\n'
        '            pins.update({\'A\':{"/etc/gitconfig":"3a75c2f2a2c532ce0f66c163c48cdca7a1c426c052286b40039b880aedfb50a3","/etc/ld.so.cache":"e70987876889374de327e050a0fa554e5db6110271af39d19c84c1d4ce5e1f0b","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"b29cfe4dddfdef49437036a1c1d0bf7fd20c5f8f5d1c4dff15db0056b99f6eff","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"},\'B\':{"/etc/gitconfig":"b1c52e2f4bd7cfa785b770e18ab28ab95c917c9fd4ec9f38ffb78c6647a275e3","/etc/ld.so.cache":"b6068d0301c8b1c9b1cde616fe33aff858dd3fe4bd72ebf0d196a4b7be9312d3","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"86951686373f0dfee9ac38c739c52d30c863d70ac5b31145aa24f066149dbbce","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}}[rec[\'diagnostic_profile\']])\n'
        "            check(set(row['metadata'])==set(pins)-{'$TEMP/current-root/.git'},'metadata')\n"
        "            check(all(row['before'][k]==row['after'][k]==v for k,v in pins.items()),'profile')\n"
        "            check(row['ipc']=={k+':AF_UNIX':n for k,n in [('accept4',65),('bind',3),('connect',65),('socket',73),('socketpair',16)]},'unix')\n"
        "            check(row['virtual'] and tr['counts']['temporary'] and row['metadata'],'dynamic')\n"
        "            for k in row['metadata']:\n"
        "                v=row['before'][k]\n"
        "                check(v==row['after'][k] and len(v)==64,'mutation')\n"
        "                if k.startswith('/etc/'):check(static.setdefault(k,v)==v,'config difference '+k)\n"
        "            check(all(k.endswith((':AF_UNIX',':AF_NETLINK',':fd')) for k in row['ipc']),'IPC')\n"
        '            import collections\n'
        "            x,y=[collections.Counter((n,h) for pid,n,h in row['wire'][k] if pid in tr['by_process']) for k in ('sendto','recvfrom')]\n"
        "            check(x==y and sum(x.values())==129,'payload bijection')\n"
        "            check(len(row['journal_pairs'])==10 and all(len(pair)==2 for pair in row['journal_pairs']),'journal shape')\n"
        "            for pair in row['journal_pairs']:\n"
        '                for key in pair:\n'
        "                    check(x[tuple(key)]>0,'wire journal')\n"
        '                    x[tuple(key)]-=1\n'
        "            origin=row['origin']\n"
        "            check(origin==json.loads((base/('r36-origin-'+row['mode']+'.json')).read_bytes()) and origin['boot']==rec['boot'],'origin')\n"
        "            check({f[0] for f in origin['files']}=={'old','new'} and all(f[2] in tr['extras']['temporary'] for f in origin['files']),'private path')\n"
        "            fresh=row['fresh']\n"
        "            check(fresh==json.loads((base/('r37-fresh-'+row['mode']+'.json')).read_bytes()) and len(fresh['files'])==7 and fresh['boot']==rec['boot'],'fresh')\n"
        "            for kind,name,key,size,h in origin['files']+fresh['files']:\n"
        "                check(row['creators'][key]==[row['services'][kind]] and key in tr['extras']['temporary'],'creator')\n"
        "            raw=(base/('lineage-'+row['mode']+'.json')).read_bytes()\n"
        "            check(sha(raw)==row['lineage_sha256'] and not row['lineage_issues'],'lineage')\n"
        '            data=json.loads(raw)\n'
        "            names=data['domain']\n"
        '            live=set()\n'
        '            opens=[]\n'
        "            for t,pid,op,k,*tail in data['events']:\n"
        "                check(str(pid) in tr['by_process'],'pid')\n"
        "                if op in ('create','open','exclusive'):opens.append(names[k])\n"
        "                if op in ('remove','move'):live.remove(names[k])\n"
        "                if op=='move':live.add(names[tail[0]])\n"
        "                if op in ('mkdir','exclusive'):check(names[k] not in live,'duplicate')\n"
        "                if op in ('mkdir','exclusive','create'):live.add(names[k])\n"
        "                if op=='open':check(names[k] in live,'unbound')\n"
        "            check(live==set(data['terminal']) and sorted(set(opens))==tr['extras']['temporary'] and len(opens)==tr['counts']['temporary'],'terminal')\n"
        "            platform=tr['host_and_fixed']\n"
        "            check(tr['unparsed']==0 and tr['unknown']==[] and tr['pinned_open_count']==len(row['opened']),'process trace')\n"
        "            check(not any(k.endswith('.pyc') for k in platform),'precompiled input')\n"
        "            check(any(k.startswith('$TEMP/py-source/') and k.endswith('/json/decoder.py') for k in platform),'private stdlib')\n"
        "            check(platform==platforms.setdefault(row['mode'],platform),'host or fixed byte delta')\n"
        "            access=row['r50']['access']\n"
        "            check(access==json.loads((base/('r50-access-'+row['mode']+'.json')).read_bytes()),'access binding')\n"
        "            check(len(row['r50']['targets'])==len(row['r50']['witnesses'])==13 and 0<access['collector_cpu_ns'],'access coverage')\n"
        "            cpu,_,_,_,sup=reports[int(role=='sandbox')]['metrics'][row['mode']]\n"
        "            ns=access['collector_cpu_ns']\n"
        "            check(cpu*1000+ns<=180000000000 and sup*1000+ns<=5000000000,'collector-inclusive CPU')\n"
        "            samples=access['samples']\n"
        "            check(samples and all(len(e)==6 and e[4]>=0 for e in samples),'snapshot format')\n"
        "            check(all(e[0] in names for e in samples),'source domain')\n"
        "            check(0<access['emit_cpu_ns']<=ns and access['batches']>0,'emission cost')\n"
        "            check(len(samples)==len(access['linked']) and all(type(f)==int and f in (0,1) for f in access['linked']),'snapshot link state')\n"
        "            check(not any(e[3] for e in access['events']),'deleted access')\n"
        "            check(len(access['journal'])==len(access['objects'])==250,'birth cardinality')\n"
        "            check(len(set(access['objects'].values()))==250 and {x[2] for x in access['journal']}==set(access['objects'].values()),'birth handles')\n"
        "            print('R51E2',role,row['mode'],ns,sup*1000+ns,len(samples),sum(e[-1]=='-' for e in samples))\n"
        "            print('OPEN_CHECK',role,row['mode'],len(row['opened']))\n"
        "            for beat in row['beats']:\n"
        "                check(beat[1:3]==rec['identity'] and last<beat[0]<rec['duration_ns'],'heartbeat')\n"
        '                last=beat[0]\n'
        "        print('RESIDENT_VERIFIED',role,rec['duration_ns'])\n"
        "    print('RESOURCE_AUDIT',json.dumps(reports,sort_keys=True))"
    )
    def run(code):
        with contextlib.redirect_stdout(io.StringIO()):
            exec(compile(code,'live-compare','exec'),{'__name__':'__main__','reject':reject})
    def reject(ok,reason,role,mode):
        checks.append([role,mode,reason,bool(ok)])
    checks=[]
    original="PASS"
    try:run(raw)
    except ValueError as e:
        need(str(e)=='collector-inclusive CPU','unexpected '+str(e))
        original='REJECT'
    gate="check(cpu*1000+ns<=180000000000 and sup*1000+ns<=5000000000,'collector-inclusive CPU')"
    need(raw.count(gate)==1,'gate binding')
    run(raw.replace(gate,'reject('+gate[6:-1]+',role,row["mode"])'))
    need(len(checks)==4 and all(v[-1] for v in checks)==(original=='PASS'),'decisions')
    os.chdir(start)
    print(json.dumps(dict(projection=True,original=original,decisions=checks,source=hashlib.sha256(raw.encode()).hexdigest(),closure='HOLD'),sort_keys=True))
