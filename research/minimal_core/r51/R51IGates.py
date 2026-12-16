"""Replay each observed gate; a reproduced refusal never grants authority.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from pathlib import Path
import sys,hashlib,zipfile,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51G2SampleAudit import inspect,need
from R51IJoin import HEAD,ROOT
from R51IRoles import classify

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
    with zipfile.ZipFile('16983793946.zip') as z:
        need(z.testzip() is None and sorted(z.namelist())==['normal.json','optimized.json'],'control archive')
        for mode in ['normal','optimized']:
            rec=json.loads(z.read(mode+'.json'));rows=rec['processes']
            need(rec['mode']==mode and len(rows)==3,'fixture size')
            roles={x['exec'][0][1]:x for x in rows.values()}
            need(set(roles)=={'resource_tracker','spawn_main','other'} and all(len(x['terminal'])==1 and x['terminal'][0][1]==0 for x in roles.values()),'control roles')
            need(roles['spawn_main']['terminal'][0][0]<roles['other']['receipt'][0][0]<roles['resource_tracker']['terminal'][0][0],'delayed')
    return len(bad)
def gates(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'crc')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']==HEAD and r['main']==ROOT and r['production'] is False,'root')
        out=[]
        for x in r['cycles']:
            m=x['mode'];c=read('r65-cycle-'+m);a=read('r50-access-'+m)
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
