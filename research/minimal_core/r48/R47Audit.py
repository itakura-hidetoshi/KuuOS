"""Run beside R46Audit.py and R42 archives 16963919011.zip and 16964597380.zip.
Linux, Python 3.10+. Only the order and counts of external opens are replayed.
All byte values, read decisions and read lengths are synthetic. No ptrace required.
"""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib, json, os, runpy, tempfile, zipfile
from fractions import Fraction
from functools import lru_cache
here=Path(__file__).resolve().parent
base=here/'R46Audit.py'
def require(x,why):
    if not x:raise ValueError(why)
def sha(b):return hashlib.sha256(b).hexdigest()
require(sha(base.read_bytes())=='70a1cbc8c4cd72d50804b63ade62266709725b56b5baf74f68640e8594c900d1','R46')
r46=runpy.run_path(str(base))

def derive(row):
    with zipfile.ZipFile(row['artifact']+'.zip') as z:
        r=next(x for x in json.loads(z.read('resident.json'))['cycles'] if x['mode']==row['mode'])
        raw=z.read('lineage-'+row['mode']+'.json')
        require(sha(raw)==r['lineage_sha256'],'binding')
        a=json.loads(raw)
    wanted={i for i,n in row['missing_local_ids'] if n==1}
    require(len(wanted)==13 and row['missing_reused']==0,'generation')
    streams=defaultdict(list)
    for idx,(_,pid,op,k) in enumerate(a['events']):
        if k in wanted:streams[k].append((idx,pid,op))
    roles=defaultdict(list)
    schedule=[]
    for key,events in streams.items():
        _,owner,first=events[0]
        require(first in ('create','exclusive') and events[-1][1:]==(owner,'remove'),'endpoints')
        other=set()
        positions=[]
        for n,(idx,pid,op) in enumerate(events[1:-1],1):
            require(op=='open','operation')
            if pid!=owner:
                other.add(pid)
                positions.append(n)
                schedule.append((idx,key))
        require(len(other)==1,'pair')
        roles[owner,other.pop()].append((first,len(events)-2,tuple(positions)))
    groups=sorted(sorted(v) for v in roles.values())
    groups.sort(key=len)
    counts=[(len(g),sum(len(p) for _,_,p in g)) for g in groups]
    require(counts==[(6,21),(7,34)],'profile')
    dup=[p for g in groups for (_,_,p),n in Counter(g).items() if n>1]
    require(sorted(dup)==[(8,3399),(8,3399,4488)],'obstruction')
    return dict(artifact=row['artifact'],mode=row['mode'],pid_pair_counts=counts,
                duplicate_positions=dup,profile=groups,observed_bytes='HOLD',
                local_slots=sorted(wanted),schedule=sorted(schedule))

def fixture(schedule,change):
    # A different process reopens the same synthetic files. Record the actual
    # return value, including a deliberately skipped read, before restoring bytes.
    with tempfile.TemporaryDirectory() as root:
        paths={k:Path(root)/str(k) for _,k in schedule}
        for path in paths.values():path.write_bytes(b'AAAA')
        rd,wr=os.pipe()
        pid=os.fork()
        if pid==0:
            try:
                os.close(rd)
                for n,(_,k) in enumerate(schedule):
                    path=paths[k]
                    if n==1:path.write_bytes(b'BAAA' if change else b'AAAA')
                    fd=os.open(path,os.O_RDONLY)
                    data=None if n%5==0 else os.read(fd,3)
                    os.close(fd)
                    if n==1:path.write_bytes(b'AAAA')
                    os.write(wr,b'-' if data is None else data[:1])
                os._exit(0)
            except BaseException:os._exit(2)
        os.close(wr)
        with os.fdopen(rd,'rb') as f:obs=f.read()
        require(os.waitpid(pid,0)[1]==0 and len(obs)==len(schedule),'child')
        return obs,tuple(paths[k].read_bytes() for k in sorted(paths))

def policy():
    # Independent toy design. Worlds (route, first bit, last bit), uniform.
    # A retained handle permits a targeted original-prefix probe for cost 3.
    # The replacement marker distinguishes the two routes in this model only.
    worlds=[(r,a,b) for r in (0,1) for a in (0,1) for b in (0,1)]
    costs={'delivered':1,'tail':1,'original_prefix':3}
    def value(action,w):
        r,a,b=w
        return {'delivered':a if r else 2,'tail':b,'original_prefix':a}[action]
    @lru_cache(None)
    def solve(ids,actions):
        if len({worlds[i][1:] for i in ids})==1:return Fraction(0),'stop'
        options=[]
        for action in actions:
            parts=defaultdict(list)
            for i in ids:parts[value(action,worlds[i])].append(i)
            if len(parts)<2:continue
            left=tuple(a for a in actions if a!=action)
            sub=[(len(g),solve(tuple(g),left)[0]) for g in parts.values()]
            if all(v is not None for _,v in sub):
                options.append((costs[action]+sum(Fraction(n,len(ids))*v for n,v in sub),action))
        return min(options) if options else (None,'HOLD')
    all_ids=tuple(range(8))
    v,action=solve(all_ids,tuple(costs))
    fixed=min(sum(costs[a] for a in acts) for mask in range(8)
              for acts in [tuple(a for j,a in enumerate(costs) if mask>>j&1)]
              if solve(all_ids,acts)[0] is not None)
    require(v==Fraction(7,2) and fixed==4 and solve(all_ids,('delivered','tail'))[0] is None,'policy')
    return dict(costs=costs,prior='uniform over 8 toy worlds',adaptive=str(v),fixed=fixed,
                first=action,without_original_prefix='HOLD',units='assumed; not CPU')

if __name__=='__main__':
    results=[derive(x) for x in r46['archives']()]
    require(len(results)==4 and all(x['profile']==results[0]['profile'] for x in results),'agreement')
    for x in results:
        a,e=fixture(x['schedule'],False)
        b,f=fixture(x['schedule'],True)
        require(e==f and a.count(b'-')==11 and [i for i in range(len(a)) if a[i]!=b[i]]==[1],'fixture')
    print(json.dumps(dict(stage='R47 offline',full_closure='HOLD',runs=results,
        fixture_per_arm=dict(open=55,skipped=11,reads=44,changed_first_byte=1,terminal_equal=True),
        policy=policy()),indent=2))
