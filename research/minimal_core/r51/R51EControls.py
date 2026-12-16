"""Recompute control observations from pinned raw archives. Hidetoshi Itakura."""
import sys,json,zipfile,statistics
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51EBind import need,join,negative,sha
from R51EBurst import verify
import tempfile

def controls():
    with zipfile.ZipFile('16979418461.zip') as z:
        need(z.testzip() is None and set(z.namelist())=={'child','fixture.json','normal','optimized'} and len(z.namelist())==4,'fixture archive')
        b=json.loads(z.read('child'));a=json.loads(z.read('fixture.json'))
        paths=sorted({h for h,*_ in b})
        d=dict(domain=paths,events=[[2*j+n,p,op,paths.index(h)] for j,(h,g,i,v,p) in enumerate(b) for n,op in enumerate(['exclusive','remove'])])
        y=join(d,a)
        need(len(b)==y['bound']==y['generations']==29 and y['reused']==10 and a['exit']==0,'coverage')
        wrong=0
        for h,g,i,v,p in b:
            k=next(k for k in range(10) if h==sha(('/tmp/order'+str(k)).encode()))
            need(y['order'][h][g]==i and v==sha(bytes([k,g])),'direct identity')
            seq=[s for s in a['samples'] if s[0]==h]
            need(seq[-1-g]==[h,i,p,8,2,v],'reverse close')
            wrong+=int(seq[g][1]!=i)
        need(wrong==28 and z.read('normal')==z.read('optimized'),'control')
        mutations=negative(d,a)
    all_cases=[]
    for f in ['16980556327.zip','16979103453.zip']:
        with zipfile.ZipFile(f) as z,tempfile.TemporaryDirectory() as tmp:
            keys=[str(us)+i for us in (0,500) for i in 'abc']
            need(z.testzip() is None and len(z.namelist())==14 and z.read('normal')==z.read('optimized'),'burst')
            stored=json.loads(z.read('normal'))
            need(sorted(x['case'] for x in stored)==sorted(keys),'cases')
            for key in keys:
                base=Path(tmp)/key
                for ext in ('.json','.child'):
                    Path(str(base)+ext).write_bytes(z.read(key+ext))
                r=verify(str(base));r['case']=key
                need(r in stored,'replay')
                all_cases.append(r)
    summary={}
    for prefix in ('0','500'):
        a=[r for r in all_cases if r['case'].startswith(prefix)]
        summary[prefix]=dict(trials=len(a),median_ns=statistics.median(r['collector_ns'] for r in a),
            deleted_groups=sum(r['deleted_groups'] for r in a),linked=sum(r['linked_inodes'] for r in a),
            trials_deleted=sum(r['deleted_groups']>0 for r in a))
    return dict(birth_binding=29,wrong_by_close_order=wrong,rejected=mutations,burst=summary)
if __name__=='__main__':print(json.dumps(controls(),sort_keys=True))
