"""Local cross-check of R49 runner receipts. See receipt.json for pinned ZIPs."""
import json,zipfile,hashlib,statistics,subprocess,sys
from pathlib import Path
def check(b,why):
    if not b:raise ValueError(why)
def sha(x):return hashlib.sha256(x).hexdigest()
def verify(meta):
    boots=set()
    out={}
    for stage in ('strict','online'):
        refs=meta[stage]
        pair={}
        for item in refs['archives']:
            zpath=Path(str(item['id'])+'.zip')
            check(sha(zpath.read_bytes())==item['digest'][7:],'SHA256')
            with zipfile.ZipFile(zpath) as z:
                check(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'crc')
                d={k:z.read(k) for k in z.namelist()}
            check(d['main'].decode().strip()==meta['root'] and d['head'].decode().strip()==refs['head'],'root')
            boots.add(d['boot'])
            for line in d['pins'].decode().splitlines():
                h,f=line.split()
                check(sha(d[f])==h==sha(Path(f).read_bytes()),'pin')
            check(d['opt.json']==d['replay.json']==Path('test49.json').read_bytes(),'replay')
            pair[item['name']]=d
            if stage=='online':
                check(d['outcomes.json']==Path('outcomes.json').read_bytes(),'online')
                for name in ('timings','optimized'):
                    t=json.loads(d[name+'.json'])
                    xs=t['pairs']
                    check(len(xs)==80 and all(min(x.values())>0 for x in xs),'samples')
                    summary={k:statistics.median(x[k] for x in xs) for k in ('full','select')}
                    summary['paired_delta']=statistics.median(x['select']-x['full'] for x in xs)
                    check(all(t[k]==v for k,v in summary.items()),'timings')
                    out[item['name']+'_'+name]=summary
        a,b=pair['r49-sandbox'],pair['r49-independent']
        check(a['boot']!=b['boot'],'boots')
        if stage=='strict':
            for f in ('parents','locked-dependencies.json','lean-version.log','axioms.json'):
                check(a[f]==b[f],f)
            ax=json.loads(a['axioms.json'])
            check(len(ax)==12 and all(set(v)<={'propext','Quot.sound','Classical.choice'} for v in ax.values()),'axioms')
            out['axioms']=ax
            out['parents']=a['parents'].decode()
            out['lean']=a['lean-version.log'].decode()
            out['mathlib']=json.loads(a['locked-dependencies.json'])['mathlib']
    out['boot_count']=len(boots)
    return out
if __name__=='__main__':
    meta=json.load(open('receipt.json'))
    for f in ('16973701232.zip','16973266658.zip','R47StrictCandidate.lean'):
        check(Path(f).is_file(),f)
    with open('test49.json','wb') as out:
        subprocess.run([sys.executable,'-I','-B','R49Audit.py'],stdout=out,check=True)
    subprocess.run([sys.executable,'-I','-B','R49Online.py'],check=True)
    check(verify(meta)==meta['results'],'receipt')
    check(json.load(open('test49.json'))==meta['replay'] and json.load(open('outcomes.json'))==meta['fixture_outcomes'],'data')
    print('PASS scoped replay only; Native HOLD')
