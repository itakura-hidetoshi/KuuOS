"""Reconcile held pidfds and observed terminal waits in scoped archives.
POLLHUP cannot identify a reaper. Time counters are cumulative per supervisor.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import sys,zipfile,json,select
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51ACJoin import need,audit
def check(snap,workers):
    values=snap['cpu_ticks']
    indexes={(r[0],r[1]):r[2] for r in values['rows']}
    seen={}
    for pid,start,parents,mask in values['lifetime']:
        need((pid,start) in indexes and parents and parents[0]==indexes[pid,start],'identity')
        need(pid not in seen and mask in (0,1,17),'events')
        seen[pid]=dict(mask=mask,parents=parents)
    need(set(workers)<=set(seen),'coverage')
    return [seen[p]['mask'] for p in workers]
def inspect(f):
    windows=audit(f)['windows']
    result=[]
    with zipfile.ZipFile(f) as z:
        for suffix in ['','-O']:
            need(json.loads(z.read('control-pidfd'+suffix))==[0,1,17],'probe')
        for w in windows:
            m=w['mode'];kind=w['kind']
            if 'roles' not in w:
                result.append(w);continue
            d=json.loads(z.read('r51i-roles-'+m+'.json'))['processes']
            parent=w['roles']['spawn_main']['pid']
            kids=sorted(i for t,i,op in d[str(parent)]['birth'])
            need(len(set(kids))==3,'subtree')
            waits={i:[] for i in kids}
            for p,r in d.items():
                for t,op,i,code,state,h in r['waits']:
                    if i in waits and state=='consumed':waits[i].append([int(p),code])
            for i in kids:
                row=d[str(i)]
                need(len(row['exec'])==1 and row['exec'][0][1]=='spawn_main','descendant')
                need(len(row['terminal'])==1 and row['terminal'][0][1]==(-9 if kind=='old' else 0),'terminal')
                need(waits[i]==([] if kind=='old' else [[parent,0]]),'wait change')
            snap=json.loads(z.read(('r36-origin-' if kind=='old' else 'r37-fresh-')+m+'.json'))
            masks=check(snap,kids)
            vals=snap['cpu_ticks']
            need(all(type(n)==int and n>=0 for row in vals['thread_cpu'].values() for n in row),'clocks')
            for ix,bad in [(1,-1),(2,[]),(3,32)]:
                row=next(x for x in vals['lifetime'] if x[0]==kids[0])
                save=row[ix];row[ix]=bad
                try:check(snap,kids)
                except ValueError:pass
                else:raise ValueError('mutation')
                row[ix]=save
            result.append(dict(mode=m,kind=kind,kids=kids,waits=waits,events=masks,observed_parents=[r[2] for r in vals['lifetime'] if r[0] in kids],released=masks.count(17),
                reaper='NO_DATA' if kind=='old' else parent,supervisor=snap['pid'],cumulative=vals['thread_cpu'],rejected=3))
    return result
print(json.dumps({f:inspect(f) for f in sys.argv[1:]},sort_keys=True))
