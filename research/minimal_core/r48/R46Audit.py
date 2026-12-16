"""R46 offline experiment. Linux, Python 3.10+. Run in the directory containing
GitHub R42 artifacts 16963919011.zip and 16964597380.zip, or use --fixture-only.
No production side effects. The toy policy uses a uniform prior and unit costs.
"""
import hashlib, itertools, json, os, sys, tempfile, zipfile
from collections import Counter
from pathlib import Path

PINS = {
    '16963919011': '5cbfd3323cb60f75a364b5d237bdcf6d0bfca224125d18660d648db7b2156956',
    '16964597380': '20b5ecaf325fc0c885dc0f7881d21b55c342c61e41559b35b091d665397212d5',
}
def require(ok, msg):
    if not ok:
        raise ValueError(msg)

def sha(b):
    return hashlib.sha256(b).hexdigest()

def replay(archive, row):
    raw = archive.read('lineage-' + row['mode'] + '.json')
    require(sha(raw) == row['lineage_sha256'] and not row['lineage_issues'], 'lineage')
    a = json.loads(raw)
    domain = a['domain']
    require(len(domain) == len(set(domain)) == 304, 'domain')
    live, generations, serial = {}, [], Counter()
    for _, pid, op, k in a['events']:
        if op == 'mkdir':
            require(k not in live, 'mkdir')
            live[k] = None
        elif op == 'remove':
            del live[k]
        elif op in ('exclusive', 'create') and k not in live:
            serial[k] += 1
            f = dict(k=k, generation=serial[k], creator=pid, foreign=0, reopens=0)
            live[k] = f
            generations.append(f)
        elif op == 'create':
            require(live[k]['creator'] == pid, 'foreign O_CREAT')
            live[k]['reopens'] += 1
        else:
            require(op == 'open' and k in live, 'unknown event')
            if live[k] is not None and pid != live[k]['creator']:
                live[k]['foreign'] += 1
    snapshots = {key for g in ('origin','fresh') for _,_,key,_,_ in row[g]['files']}
    snapshots.update(k for k,v in a['terminal'].items() if v[0] == 'file')
    require(all(serial[domain.index(key)] == 1 for key in snapshots), 'ambiguous generation')
    for f in generations:
        f['snapshot'] = domain[f['k']] in snapshots
    missing = [f for f in generations if f['foreign'] and not f['snapshot']]
    require(len(serial) == 231 and len(generations) == 250 and len(snapshots) == 22, 'profile')
    return dict(mode=row['mode'], generations=len(generations), snapshots=len(snapshots),
                other_pid_open=sum(bool(f['foreign']) for f in generations),
                missing_generations=len(missing), missing_open_events=sum(f['foreign'] for f in missing),
                missing_reused=sum(serial[f['k']] > 1 for f in missing),
                missing_reopens=sum(f['reopens'] for f in missing),
                missing_local_ids=sorted((f['k'],f['generation']) for f in missing),
                read_content='HOLD', inherited_fds='HOLD')

def archives():
    for name,pin in PINS.items():
        path = Path(name+'.zip')
        require(sha(path.read_bytes()) == pin, 'archive digest')
        with zipfile.ZipFile(path) as z:
            require(z.testzip() is None and len(z.namelist()) == len(set(z.namelist())), 'CRC')
            r = json.loads(z.read('resident.json'))
            require(r['head'] == 'efceaaec7b98d9bed4eed0de6c55321fc8e136a0' and
                    r['main'] == '15fea398d33b4b654af44b6c9d445c80adb52f64' and
                    r['production'] is False and [x['mode'] for x in r['cycles']] == ['normal','optimized'], 'scope')
            for row in r['cycles']:
                yield dict(artifact=name, **replay(z,row))

def trial(payload, route):
    # Unlink and recreate the same pathname after fork. Synchronize with a pipe.
    with tempfile.TemporaryDirectory() as d:
        p = Path(d)/'f'
        p.write_bytes(payload)
        old = os.open(p, os.O_RDONLY)
        start, signal = os.pipe()
        rd, wr = os.pipe()
        pid = os.fork()
        if pid == 0:
            try:
                os.close(signal)
                os.close(rd)
                require(os.read(start,1) == b'1','start')
                fd = os.dup(old) if route == 'dup' else os.open(p, os.O_RDONLY)
                a,b = os.fstat(old),os.fstat(fd)
                same = (a.st_dev,a.st_ino) == (b.st_dev,b.st_ino)
                data = os.read(fd,3)
                os.write(wr,bytes([same]) + data)
                os._exit(0)
            except BaseException:
                os._exit(2)
        os.close(start)
        os.close(wr)
        p.unlink()
        p.write_bytes(b'end!')
        os.write(signal,b'1')
        os.close(signal)
        result = os.read(rd,4)
        os.close(rd)
        require(os.waitpid(pid,0)[1] == 0 and len(result)==4, 'child')
        require(result[0] == (route=='dup') and result[1:] ==
                (payload[:3] if route=='dup' else b'end'), 'read binding')
        # Test-only retained descriptor. This changes lifetime, so measure separately
        # from Native. pread leaves the shared offset untouched.
        suffix = os.pread(old,1,3)
        extra = os.pread(old,3,0) if not result[0] else b''
        os.close(old)
        require((extra or result[1:])+suffix == payload,'conditional reconstruction')
        return dict(terminal=p.read_bytes(), source=result[0], read=result[1:],
                    initial=payload, suffix=suffix, extra=extra)

def audit(rows, keys, target):
    if any(x.get(k) is None for x in rows for k in (*keys,target)) or not rows:
        return 'HOLD'
    return sum(all(a[k]==b[k] for k in keys) and a[target]!=b[target]
               for a,b in itertools.combinations(rows,2))

def experiment():
    rows = [trial(a+b,r) for a,b,r in itertools.product((b'old',b'new'),(b'0',b'1'),('dup','open'))]
    require(audit([{}],['read'],'initial') == 'HOLD', 'missing')
    require(audit([],[],'initial') == 'HOLD', 'empty')
    # Finite expected disagreement of two independent posterior draws.
    # Mean under the empirical prior of 1 - sum_y p(y|observations)^2.
    from fractions import Fraction
    def risk(keys,target):
        groups = {}
        for x in rows:
            groups.setdefault(tuple(x[k] for k in keys),Counter())[x[target]] += 1
        return 1-sum(Fraction(sum(v*v for v in c.values()),sum(c.values())*len(rows))
                     for c in groups.values())
    results = {}
    for target in ('source','read','initial'):
        keys = ['terminal']
        steps = []
        while True:
            loss = risk(keys,target)
            conflicts = audit(rows,keys,target)
            require((loss==0)==(conflicts==0),'risk')
            steps.append([keys.copy(),str(loss),conflicts])
            candidates = [k for k in ('source','read','suffix') if k not in keys]
            if not loss or not candidates:
                break
            k = min(candidates,key=lambda k:risk(keys+[k],target))
            if risk(keys+[k],target) >= loss:
                break
            keys.append(k)
        results[target] = steps
    require(results['initial'][-1][-1] > 0,'unseen bytes')
    require(audit(rows,['terminal','read'],'source')==0,'fixture')
    base = ['terminal','read','suffix','source']
    results['repair'] = [audit(rows,base,'initial'), audit(rows,base+['extra'],'initial')]
    require(results['repair']==[2,0], 'repair')
    # Corrupt the retained bytes by suppressing them. The ambiguity must return.
    masked = [dict(x,extra=b'') for x in rows]
    require(audit(masked,base+['extra'],'initial')==2, 'masked')
    require(audit([dict(rows[0],read=None)],base,'initial')=='HOLD','missing read')
    return results

if __name__ == '__main__':
    print(json.dumps(dict(finite_fixture=experiment(),R42=[] if '--fixture-only' in sys.argv else list(archives())),indent=2))
