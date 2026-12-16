"""R51E2 private tmpfs generation join. Only on authenticated evidence.
Order within one creator is compared to the syscall projection. No ordering
of concurrent creators, no guarantee of exact read bytes or all versions.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from collections import defaultdict,Counter
from copy import deepcopy
import hashlib,json,re,sys,zipfile
ROOT='b999f5ac604b0d6789c19e047d57604cbcb88818'
HEAD='eb7bf886d217032db8697efa9901e0aa2705a48b'

def need(ok,reason):
    if not ok:raise ValueError(reason)
def sha(raw):
    return hashlib.sha256(raw).hexdigest()
def valid(x):
    return type(x)==str and re.fullmatch('[a-f0-9]{64}',x)
def join(d,a):
    paths=d['domain']
    need(len(paths)==len(set(paths)) and all(valid(h) for h in paths),'domain')
    born=defaultdict(list);owners=defaultdict(set);live=set();times={}
    for t,p,op,k in d['events']:
        need(type(k)==int and 0<=k<len(paths) and op in ('open','create','exclusive','remove','mkdir'),'op')
        h=paths[k]
        need(t>=times.get(p,0),'time');times[p]=t
        if op=='remove':
            need(h in live,'remove');live.remove(h)
        elif op=='open':need(h in live,'open')
        elif op in ('exclusive','create','mkdir'):
            need(h not in live or op=='create','collision')
            if op!='mkdir' and h not in live:
                born[p].append(h);owners[h].add(p)
            live.add(h)
    need(all(len(v)==1 for v in owners.values()),'concurrent')
    ids=a['objects']
    need(len(ids)==sum(map(len,born.values()))==len(a['journal']),'count')
    need(all(str(int(i))==i and int(i)>0 and valid(v) for i,v in ids.items()),'handle')
    reverse={v:int(i) for i,v in ids.items()}
    need(len(reverse)==len(ids),'alias')
    names={};observed=set();linked=set()
    for s,l in zip(a['samples'],a['linked'],strict=True):
        h,i,p,m,n,v=s
        need(type(i)==int and str(i) in ids and h in owners and names.setdefault(i,h)==h,'source')
        need(type(l)==int and l in (0,1) and m in (1,8,9) and type(n)==int and 0<=n<=16777216,'format')
        if v=='-':
            need(not l,'missing')
            continue
        need(valid(v) and (n or v==sha(b'')),'digest')
        observed.add(i)
        if l:linked.add(i)
    need(len(names)==len(ids),'observations')
    seq=defaultdict(list);mapping=defaultdict(list);used=set();locations={}
    for mask,p,target,parent,name in a['journal']:
        need(mask==256 and p in born and valid(parent) and valid(name),'birth')
        need(target in reverse and target not in used,'bijection')
        used.add(target);ino=reverse[target];h=names[ino]
        need(locations.setdefault((parent,name),h)==h,'location')
        seq[p].append(h);mapping[h].append(ino)
    need(dict(seq)==dict(born),'creator projection')
    repeated={h:v for h,v in mapping.items() if len(v)>1}
    return dict(paths=len(paths),file_names=len(mapping),bound=len(used),stable=len(observed),
        linked=len(linked),reused=len(repeated),generations=sum(map(len,repeated.values())),
        reused_stable=sum(i in observed for v in repeated.values() for i in v),order=repeated)

def negative(d,a):
    tests=[]
    def change(key,idx,val):
        b=list(a[key]);b[0]=list(b[0]);b[0][idx]=val
        return {**a,key:b}
    for i,v in enumerate([512,-1,'missing','bad','bad']):
        tests.append(change('journal',i,v))
    tests+=[{**a,'journal':a['journal'][1:]},change('journal',2,a['journal'][1][2]),
            change('samples',0,'not-a-path'),change('samples',1,-1)]
    ids=a['objects'].copy();u,v=list(ids)[:2];ids[u]=ids[v]
    tests.append({**a,'objects':ids})
    for x in tests:
        try:join(d,x)
        except ValueError:continue
        raise ValueError('mutation accepted')
    return len(tests)

def archive(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'crc')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']=={'17050525487.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b', '17050097291.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b'}[f] and r['main']==ROOT and r['production'] is False,'pin')
        result=dict(stopped=r['stopped'],cycles=[],full_closure='HOLD')
        for row in r['cycles']:
            m=row['mode'];raw=z.read('lineage-'+m+'.json')
            need(sha(raw)==row['lineage_sha256'] and not row['lineage_issues'],'lineage')
            d=json.loads(raw);c=read('r65-cycle-'+m)
            if 'r50-access-'+m+'.json' not in z.namelist():
                need(not r['stopped'] and row['collector_cost'][0][0]<0 and
                    (row['collector_refusal'],c['refusal'],c['total_cpu_usec'],c['kill_issued'],'r65-inner-terminal-'+m+'.json' in z.namelist())==
                    {('17050525487.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], 'CPU_BUDGET', 180047163, True, False), ('17050097291.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], None, 168854316, False, True)}.get((f,m)) and 'r50' not in row and row['private_mount']!=row['parent_mount'],'unexpected missing evidence')
                result['cycles'].append(dict(mode=m,refusal=c['refusal'],lineage_events=len(d['events']),binding='NO_DATA',collector='FAILURE'))
                continue
            a=read('r50-access-'+m)
            need(a['namespace']==row['private_mount']!=row['parent_mount'],'mount')
            if 'r50' in row:need(a==row['r50']['access'],'binding')
            c=read('r65-cycle-'+m)
            need(c['total_cpu_usec']==c['cgroup_cpu']['usage_usec']+c['monitor_cpu_usec'],'cpu')
            out=dict(mode=m,exit=a['exit'],cycle_us=c['total_cpu_usec'],refusal=c['refusal'],collector_ns=a['collector_cpu_ns'],
                journal_ns=a['journal_ns'],emit_ns=a['emit_cpu_ns'],counts=a['counts'],deleted=sum(e[3] for e in a['events']),
                unstable=sum(s[-1]=='-' for s in a['samples']),trace_events=len(d['events']))
            if 'r65-inner-terminal-'+m+'.json' in z.namelist():
                sup=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']+c['monitor_cpu_usec']
                out.update(supervisor_us=sup,extended_ns=sup*1000+a['collector_cpu_ns'])
            out.update(join(d,a));out['rejected']=negative(d,a)
            result['cycles'].append(out)
        return result
if __name__=='__main__':
    print(json.dumps({f:archive(f) for f in sys.argv[1:]},sort_keys=True))
