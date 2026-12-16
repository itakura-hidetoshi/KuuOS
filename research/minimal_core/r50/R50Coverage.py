"""List gaps in per-generation content evidence. Never infer a read from open alone."""
import json,hashlib,zipfile,sys
from collections import Counter
from pathlib import Path
def check(b):
    if not b:raise ValueError('scope or identity')
def coverage(row,d):
    idx={p:i for i,p in enumerate(d['domain'])}
    counts=Counter()
    active=set()
    for t,p,op,k in d['events']:
        if op in ('create','exclusive') and k not in active:
            counts[k]+=1;active.add(k)
        if op=='remove':active.discard(k)
    check(sum(counts.values())==250 and len(counts)==231)
    access={idx[e[0]] for e in row['r50']['access']['events']}
    snaps={idx[f[2]] for role in ('origin','fresh') for f in row[role]['files']}
    snaps.update(idx[k] for k,v in d['terminal'].items() if v[0]=='file')
    check(access|snaps<=counts.keys() and all(counts[k]==1 for k in snaps))
    out=Counter()
    for k,n in counts.items():
        status='snapshot' if k in snaps else 'no_snapshot'
        tag='no_notification' if k not in access else 'single_generation_access' if n==1 else 'ambiguous_path_reuse'
        out[tag+'_'+status]+=n
    return dict(groups=dict(out),reused_access_paths=sum(counts[k]>1 for k in access),reused_paths=sum(n>1 for n in counts.values()),content_history='HOLD')
if __name__=='__main__':
    for f in sys.argv[1:]:
        with zipfile.ZipFile(f) as z:
            check(z.testzip() is None)
            a=json.loads(z.read('resident.json'))
            check(a['head']=='890fdacbd6cd8df281a230a8833c671e250ebf6a' and a['stopped'])
            for row in a['cycles']:
                b=z.read('lineage-'+row['mode']+'.json')
                check(hashlib.sha256(b).hexdigest()==row['lineage_sha256'])
                print(json.dumps(coverage(row,json.loads(b)),sort_keys=True))
