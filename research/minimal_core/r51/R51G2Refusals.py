"""Diagnostic replay of explicit failures. Never grants a live certificate.
Hidetoshi Itakura / 板倉英俊.
"""
import sys,json,zipfile,hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51G2SampleAudit import inspect,need
head='27ab1beaac7190d50e072dfb291e9b867c3f571b'
root='17a5c477b5875279f765ec75b4cc42fe840cce36'
def replay(f,ended):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'zip')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']==head and r['main']==root and r['stopped'] is ended and r['production'] is False,'identity')
        need([x['mode'] for x in r['cycles']]==(['normal','optimized'] if ended else ['normal']),'modes')
        out=[]
        for x in r['cycles']:
            m=x['mode'];c=read('r65-cycle-'+m)
            need(c['boot']==r['boot'] and c['drained'] and c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000),'scope')
            if ended:
                raw=z.read('lineage-'+m+'.json')
                need(hashlib.sha256(raw).hexdigest()==x['lineage_sha256'],'lineage')
                a=read('r50-access-'+m)
                need(a==x['r50']['access'] and c['total_cpu_usec']==x['cpu'] and c['refusal'] is None,'cycle')
                sup=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']+c['monitor_cpu_usec']
                ext=sup*1000+a['collector_cpu_ns']
                need(0<sup<=5000000 and ext>5000000000 and x['cpu']*1000+a['collector_cpu_ns']<=180000000000,'supervisor')
                try:inspect(x,json.loads(raw),a,sup)
                except ValueError as e:need(str(e)=='budget','reason')
                else:raise ValueError('unexpected acceptance')
                out.append(dict(mode=m,supervisor_excess_ns=ext-5000000000))
            else:
                need(c['refusal']=='CPU_BUDGET' and c['kill_issued'] and c['total_cpu_usec']>180000000,'kill')
                out.append(dict(mode=m,cycle_excess_us=c['total_cpu_usec']-180000000))
        return out
print(json.dumps(dict(sandbox=replay('16982607627.zip',True),independent=replay('16982308604.zip',False),full_closure='HOLD'),sort_keys=True))
