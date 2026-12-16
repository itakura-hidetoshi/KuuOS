"""Diagnostic separation of observer work; no promotion across profiles.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import json,zipfile,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51K2Join import need,HEAD,ROOT
A={"/etc/gitconfig":"3a75c2f2a2c532ce0f66c163c48cdca7a1c426c052286b40039b880aedfb50a3","/etc/ld.so.cache":"e70987876889374de327e050a0fa554e5db6110271af39d19c84c1d4ce5e1f0b","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"b29cfe4dddfdef49437036a1c1d0bf7fd20c5f8f5d1c4dff15db0056b99f6eff","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}
B={"/etc/gitconfig":"b1c52e2f4bd7cfa785b770e18ab28ab95c917c9fd4ec9f38ffb78c6647a275e3","/etc/ld.so.cache":"b6068d0301c8b1c9b1cde616fe33aff858dd3fe4bd72ebf0d196a4b7be9312d3","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"86951686373f0dfee9ac38c739c52d30c863d70ac5b31145aa24f066149dbbce","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}
def controls(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and json.loads(z.read('profile.json'))==B,'fixture profile')
        for name in ['Probe','Orphan']:
            need(z.read(name+'.json')==z.read(name+'-O.json'),'mode mismatch')
        need(json.loads(z.read('Probe.json'))==[0,1,17],'calibration')
        d=json.loads(z.read('Orphan.json'))
        for k,n in [('old',3),('fresh',0)]:
            need(d[k]['adopted']==d[k]['adopted_by_init']==n and d[k]['events']==[17]*3,'fixture')
        return d
def inspect(f):
    with zipfile.ZipFile(f) as z:
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident');profile=r['diagnostic_profile']
        need(r['head']==HEAD and r['main']==ROOT and r['production'] is False,'pin')
        pins={'A':A,'B':B}[profile]
        rows=[]
        for x in r['cycles']:
            m=x['mode']
            need(all(x['before'][k]==h for k,h in pins.items()),'before')
            c=read('r65-cycle-'+m)
            if c['refusal']=='CPU_BUDGET':
                rows.append(dict(mode=m,refusal=c['refusal']));continue
            need(all(x['after'][k]==h for k,h in pins.items()),'after')
            ticks=read('r37-fresh-'+m)
            sup=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']
            counts=ticks['cpu_ticks']['thread_cpu']
            n,ns=counts['sample']
            need(n>0 and 0<ns<=1000*sup,'sample CPU')
            waits=read('r51i-roles-'+m)['processes'][str(ticks['pid'])]['waits']
            rows.append(dict(mode=m,inner_us=sup,monitor_us=c['monitor_cpu_usec'],
                sample_calls=n,sample_ns=ns,python_poll=counts['poll'],traced_wait_count=len(waits),
                empty=sum(w[4]=='empty' for w in waits),all_wait_cpu='NO_DATA'))
        return dict(profile=profile,boot=r['boot'],rows=rows,closure='HOLD')
fixtures={f:controls(f) for f in sys.argv[1:3]}
live={f:inspect(f) for f in sys.argv[3:]}
need(len({x['boot'] for x in live.values()})==len(live),'boot')
print(json.dumps(dict(fixtures=fixtures,live=live),sort_keys=True))
