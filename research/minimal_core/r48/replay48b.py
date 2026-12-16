"""Bounded tmpfs namespace replay, Hidetoshi Itakura / 板倉英俊.
Use only after validating runner artifacts and original cycle checks.
Paths are hashed. No claims about intervening byte versions.
"""
import collections,hashlib,json,re,sys,zipfile
def verify(ok,why):
    if not ok:raise ValueError(why)
def replay(data,row):
    domain,events,end=data['domain'],data['events'],data['terminal']
    tr=row['trace']
    verify(sorted(set(domain))==domain and all(re.fullmatch('[0-9a-f]{64}',s) for s in domain),'domain')
    state={}
    versions=collections.Counter()
    dirs=set()
    last_pid={}
    last_time={}
    last_op={}
    creators=collections.defaultdict(set)
    seen=set()
    used=set()
    stats=collections.Counter()
    last=0
    for event in events:
        t,pid,action,key,*dest=event
        verify(type(t) is int and t>=last> -1,'time')
        last=t
        verify(type(pid) is int and str(pid) in tr['by_process'],'pid')
        verify(action in {'mkdir','open','exclusive','create','move','remove'},'action')
        verify(len(dest)==int(action=='move') and all(type(k) is int and 0<=k<len(domain) for k in [key]+dest),'index')
        used.update([key]+dest)
        stats[action]+=1
        if key in last_time and t==last_time[key] and pid!=last_pid[key]:
            verify(action=='open' and key in state and last_op[key]=='open','ambiguous timestamp')
        last_op[key]=action
        last_pid[key]=pid
        last_time[key]=t
        if action=='mkdir':dirs.add(key)
        if action in ('create','exclusive') and key not in state:versions[key]+=1
        if action in ('mkdir','exclusive'):verify(key not in state,'collision')
        if action in ('open','move','remove'):verify(key in state,'missing')
        if action in ('create','exclusive','open'):seen.add(domain[key])
        if action in ('create','exclusive'):
            verify(state.get(key,'file')=='file','kind')
            creators[domain[key]].add(str(pid))
            state[key]='file'
        if action=='mkdir':state[key]='dir'
        if action=='remove':del state[key]
        if action=='move':
            verify(state[key]=='file' and key!=dest[0] and state.get(dest[0],'file')=='file','move')
            state[dest[0]]=state.pop(key)
    verify(len(domain)==len(used),'unused')
    verify(seen==set(tr['extras']['temporary']) and len(seen)==304,'paths')
    verify(sum(stats[k] for k in ('open','exclusive','create'))==tr['counts']['temporary'],'count')
    verify({k:sorted(v) for k,v in creators.items()}==row['creators'],'creators')
    verify({domain[k]:v for k,v in state.items()}=={k:v[0] for k,v in end.items()},'terminal')
    verify(not (dirs & versions.keys()) and len(versions)==231 and len(dirs)==73,'disjoint')
    verify(sum(versions.values())==250 and sum(stats.values())==102322 and not stats['move'],'profile')
    verify(collections.Counter(state.values())=={'file':12,'dir':2},'tail')
    verify(len(row['fresh']['files'])==len({f[2] for f in row['fresh']['files']})==7,'fresh cardinality')
    verify(all(type(v[1]) is int and v[1]>=0 and (len(v)==2 if v[0]=='dir' else len(v)==3 and re.fullmatch('[0-9a-f]{64}',v[2])) for v in end.values()),'terminal form')
    verify(all(end[key]==['file',size,h] for kind,name,key,size,h in row['fresh']['files']),'fresh size')
    return dict(file_lifetimes=sum(versions.values()),recreated_paths=sum(v>1 for v in versions.values()),domain=len(domain),opened=len(seen),terminal=len(end),operations=dict(stats),events=len(events))
def test(data,row):
    a=data['events']
    e=a[0]
    def first(*args):return [list(args)]+a[1:]
    for expected,bad in [('time',first(-1,*e[1:])),('pid',first(e[0],-1,*e[2:])),('action',first(*e[:2],'other',e[3])),('index',first(*e[:3],-1)),('missing',first(*e[:2],'open',e[3])),('collision',[[1,e[1],'mkdir',0],[2,e[1],'exclusive',0]]+a)]:
        try:replay(dict(data,events=bad),row)
        except ValueError as err:verify(str(err)==expected,'unexpected '+str(err))
        else:raise ValueError('accepted '+expected)
    try:replay(dict(data,terminal={'unexpected':['file',0]}),row)
    except ValueError as err:verify(str(err)=='terminal','unexpected terminal error')
    else:raise ValueError('accepted terminal')
    for _,_,key,size,h in row['fresh']['files']:
        end=dict(data['terminal'])
        end[key]=['file',size,('0' if h[0]!='0' else '1')+h[1:]]
        try:replay(dict(data,terminal=end),row)
        except ValueError as err:verify(str(err)=='fresh size','unexpected digest error')
        else:raise ValueError('accepted fresh content drift')
    return 14
if __name__=='__main__':
    for p in sys.argv[1:]:
        with zipfile.ZipFile(p) as z:
            verify(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
            a=json.loads(z.read('resident.json'))
            verify(a['main']=='822a15228b8fb6923aa01009ea72b4b68e381abb' and a['head']=='0042ba619a2c3d371b8dd835d3aed098b3ff40d0' and a['production'] is False,'scope')
            verify([x['mode'] for x in a['cycles']]==['normal','optimized'],'coverage')
            for row in a['cycles']:
                raw=z.read('lineage-'+row['mode']+'.json')
                verify(hashlib.sha256(raw).hexdigest()==row['lineage_sha256'],'binding')
                data=json.loads(raw)
                print(p,row['mode'],replay(data,row),test(data,row),'rejected')

