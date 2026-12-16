"""Verifier for R51D control artifacts and conditional live counts. No authority.
Hidetoshi Itakura / 板倉英俊.
"""
from pathlib import Path
import hashlib,json,math,sys,zipfile
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51DConstraints import solve,check,review,tests
from R51DOrder import audit,sha

def artifact(name):
    z=zipfile.ZipFile(name)
    check(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
    return z

def controls():
    tests()
    with artifact('16978561601.zip') as z:
        d=json.loads(z.read('fixture.json'))
        h,p,i,deleted,n=one=d['events'][0]
        check(d['exit']==0 and d['events']==[one] and h==sha(b'/tmp/r50') and p==int(z.read('child')) and i>0 and not deleted and n==1,'inherited')
        seq=[s for s in d['samples'] if s[0]==sha(b'/tmp/reused')]
        check(len({s[1] for s in seq})==29 and [s[5] for s in seq]==[sha(bytes([j])) for j in range(29)],'forward')
    with artifact('16977234357.zip') as z:
        b=json.loads(z.read('child'));a=json.loads(z.read('fixture.json'))
        wrong=audit(b,a)
        check(z.read('normal')==z.read('optimized') and json.loads(z.read('normal'))==dict(bound=29,wrong_by_order=wrong,rejected=6,live_order='HOLD'),'receipt')
        orders=[]
        for h in sorted({x[0] for x in b}):
            ids=sorted(r[2] for r in b if r[0]==h)
            count,positions=solve([(s[1],flag) for s,flag in zip(a['samples'],a['linked'],strict=True) if s[0]==h],len(ids))
            check(count==math.factorial(len(ids)) and all(v==ids for v in positions),'overclaim')
            orders.append(count)
        check(math.prod(orders)==928972800,'ambiguity')
        return dict(control_assignments=math.prod(orders),wrong_by_order=wrong,forward=29,reverse=29)

def incomplete(name):
    # Failure evidence only. Never supply this prefix to the full profile validator.
    with artifact(name) as z:
        r=json.loads(z.read('resident.json'))
        check(r['head']=='8442e513c78d91a440014605cb7b1319f04ff8da' and r['main']=='37ce7a0a32d4ba4cff4b826d4202e1e32b2c9025' and r['production'] is False,'failed pin')
        x=r['cycles'][-1];m=x['mode']
        c=json.loads(z.read('r65-cycle-'+m+'.json'))
        check(c['refusal']=='CPU_BUDGET' and c['total_cpu_usec']>180000000 and c['kill_issued'] and c['drained'],'refusal')
        raw=z.read('lineage-'+m+'.json')
        check(hashlib.sha256(raw).hexdigest()==x['lineage_sha256'],'prefix digest')
        d=json.loads(raw);a=json.loads(z.read('r50-access-'+m+'.json'))
        check(a['namespace']==x['private_mount']!=x['parent_mount'] and a['exit']!=0,'failed trace')
        return dict(mode=m,refusal=c['refusal'],cycle_us=c['total_cpu_usec'],collector_ns=a['collector_cpu_ns'],
            emit_ns=a['emit_cpu_ns'],prefix_paths=len(d['domain']),prefix_events=len(d['events']),
            observed_inodes=len(set(e[1] for e in a['samples'] if e[-1]!='-')),full_cycle=False,order='NO_DATA')
def failed_finish(name):
    with artifact(name) as z:
        r=json.loads(z.read('resident.json'))
        check(r['head']=='8442e513c78d91a440014605cb7b1319f04ff8da' and r['main']=='37ce7a0a32d4ba4cff4b826d4202e1e32b2c9025' and r['production'] is False and r['stopped'] is False,'unfinished')
        check([x['mode'] for x in r['cycles']]==['normal','optimized'],'rows')
        out=[]
        for row in r['cycles']:
            m=row['mode']
            raw=z.read('lineage-'+m+'.json')
            check(hashlib.sha256(raw).hexdigest()==row['lineage_sha256'] and not row['lineage_issues'],'lineage')
            d=json.loads(raw)
            a=json.loads(z.read('r50-access-'+m+'.json'))
            check(a==row['r50']['access'] and a['namespace']==row['private_mount']!=row['parent_mount'] and not a['exit'],'binding')
            check(0<a['emit_cpu_ns']<=a['collector_cpu_ns'] and a['batches']>0,'timer')
            t=json.loads(z.read('r65-inner-terminal-'+m+'.json'))
            c=json.loads(z.read('r65-cycle-'+m+'.json'))
            sup=t['supervisor_cpu_usec']+c['monitor_cpu_usec']
            check(row['cpu']==c['total_cpu_usec']==c['cgroup_cpu']['usage_usec']+c['monitor_cpu_usec']<=180000000 and c['drained'],'cpu')
            check((sup>5000000)==(m=='optimized') and sup*1000+a['collector_cpu_ns']>5000000000,'refusal')
            check(len(d['domain'])==304 and len(d['events'])==102322,'domain')
            out.append(dict(order=review(row,d),cycle_us=row['cpu'],supervisor_us=sup,collector_ns=a['collector_cpu_ns'],
                extended_ns=sup*1000+a['collector_cpu_ns'],stable_inodes=len({s[1] for s in a['samples'] if s[-1]!='-'}),
                deleted_groups=sum(e[3] for e in a['events']),unstable=sum(s[-1]=='-' for s in a['samples']),stopped=False))
        return out
if __name__=='__main__':
    print(json.dumps(dict(controls=controls(),independent=incomplete('16978288456.zip'),
        sandbox=failed_finish('16980310086.zip'),full_closure='HOLD'),sort_keys=True))
