"""Replay each observed gate; a reproduced refusal never grants authority.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from pathlib import Path
import sys,hashlib,zipfile,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51K2SampleAudit import inspect,need
from R51QJoin import HEAD,ROOT
from R51JRoles import classify,parse_wait

def controls():
    # No substring matching, arbitrary Python code or unknown flags.
    head='execve("/x/python3", ["/x/python3", "-I", "-B", "-c", "'
    tail='"], 0x100 /* 1 var */) = 0'
    tracker='from multiprocessing.resource_tracker import main;main(4)'
    spawn='from multiprocessing.spawn import spawn_main; spawn_main(tracker_fd=4, pipe_handle=7)'
    a=head+tracker+tail;b=head+spawn+'", "--multiprocessing-fork'+tail
    need(classify(a)=='resource_tracker' and classify(b)=='spawn_main','fixture')
    bad=[a.replace('/x/python3','/x/notpython3'),a.replace('"-I"','"-x"'),a.replace('main(4)','main(-1)'),
         a.replace(tracker,'print(1);'+tracker),b.replace('--multiprocessing-fork','wrong'),head+spawn+tail,
         a.replace(' = 0',' = -1'),a.replace('execve(','execveat(')]
    need(all(classify(t)=='other' for t in bad),'role confusion')
    with zipfile.ZipFile('16986279946.zip') as z:
        need(z.testzip() is None and sorted(z.namelist())==['normal.json','optimized.json'],'control archive')
        for mode in ['normal','optimized']:
            rec=json.loads(z.read(mode+'.json'));rows=rec['processes']
            need(rec['mode']==mode and len(rows)==3,'fixture size')
            roles={x['exec'][0][1]:x for x in rows.values()}
            need(set(roles)=={'resource_tracker','spawn_main','other'} and all(len(x['terminal'])==1 and x['terminal'][0][1]==0 for x in roles.values()),'control roles')
            need(roles['spawn_main']['terminal'][0][0]<roles['other']['receipt'][0][0]<roles['resource_tracker']['terminal'][0][0],'delayed')
            reaped=[(rows[str(w[2])]['exec'][0][1],w[3]) for w in roles['other']['waits'] if w[4]=='consumed']
            need(reaped==[('spawn_main',0),('resource_tracker',0)],'control waits')
    a='wait4(-1, [{WIFEXITED(s) && WEXITSTATUS(s) == 3}], WNOHANG, NULL) = 77'
    b='waitid(P_PID, 77, {si_signo=SIGCHLD, si_code=CLD_EXITED, si_pid=77, si_uid=1, si_status=3}, WEXITED, NULL) = 0'
    for line in [a,b]:
        need(parse_wait(line)[1:]==[77,3,'consumed'],'wait parse')
    for line in [a[:-2]+'0',a.replace('WIFEXITED','WIFSTOPPED'),b.replace('WEXITED','WEXITED|WNOWAIT'),
                 b.replace('si_pid=77','si_pid=0'),b.replace('CLD_EXITED','CLD_CONTINUED')]:
        need(parse_wait(line)[-1]!='consumed','false wait')
    return len(bad)
def gates(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'crc')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']=={'17050525487.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b', '17050097291.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b'}[f] and r['main']==ROOT and r['production'] is False,'root')
        for control in ('control-diff','control-diff-O'):
            check=json.loads(z.read(control))
            need(check['equal']==1024 and check['rejections']==3 and
                 all(len(check['ns'][v])==8 and min(check['ns'][v])>0 for v in 'MQ'),'diff')
        out=[]
        for x in r['cycles']:
            m=x['mode'];c=read('r65-cycle-'+m)
            if 'r50-access-'+m+'.json' not in z.namelist():
                need(not r['stopped'] and x['collector_cost'][0][0]<0 and
                    (x['collector_refusal'],c['refusal'],c['total_cpu_usec'],c['kill_issued'],'r65-inner-terminal-'+m+'.json' in z.namelist())==
                    {('17050525487.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], 'CPU_BUDGET', 180047163, True, False), ('17050097291.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], None, 168854316, False, True)}.get((f,m)) and 'r50' not in x and x['private_mount']!=x['parent_mount'],'unexpected missing evidence')
                out.append(dict(mode=m,refusal=c['refusal'],excess_us=max(0,c['total_cpu_usec']-180000000),collector='FAILURE',budget_pass=False))
                need(c['drained'] and c['boot']==r['boot'] and c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000),'limits')
                continue
            a=read('r50-access-'+m)
            need(c['boot']==r['boot'] and c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000) and c['drained'],'scope')
            cpu=c['total_cpu_usec']
            if c['refusal']=='CPU_BUDGET':
                need(not r['stopped'] and c['kill_issued'] and cpu>180000000,'budget')
                out.append(dict(mode=m,refusal='CPU_BUDGET',excess_us=cpu-180000000));continue
            need(c['refusal'] is None and cpu==x['cpu'] and x['r50']['access']==a,'cycle')
            raw=z.read('lineage-'+m+'.json')
            need(hashlib.sha256(raw).hexdigest()==x['lineage_sha256'],'lineage')
            sup=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']+c['monitor_cpu_usec']
            ext=sup*1000+a['collector_cpu_ns'];inc=cpu*1000+a['collector_cpu_ns']
            expected=ext<=5000000000 and inc<=180000000000
            try:inspect(x,json.loads(raw),a,sup)
            except ValueError as e:need(not expected and str(e)=='budget','gate mismatch')
            else:need(expected,'unexpected acceptance')
            out.append(dict(mode=m,cycle_inclusive_ns=inc,supervisor_inclusive_ns=ext,
                supervisor_excess_ns=max(0,ext-5000000000),budget_pass=expected))
        return dict(stopped=r['stopped'],rows=out,full_closure='HOLD')
if __name__=='__main__':
    print(json.dumps(dict(role_negatives=controls(),cycles={f:gates(f) for f in sys.argv[1:]}),sort_keys=True))
