"""R85AY finite retrospective access. No live cache or runtime authority."""
import sys,hashlib,json,statistics
from pathlib import Path
from time import process_time_ns as clock
from functools import cache
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aw_candidate import route,check

worlds=tuple(range(1,256,2))
def digest(obj):
    return hashlib.sha256(json.dumps(obj,separators=(',',':')).encode()).hexdigest()

def record(b,mode,layout,target):
    t,m,_=route(b,mode)
    y=b>>1&1
    s=int(route(b,'S')[0]==0)
    return (t,m if layout in ('full','noY') else None,
            y if layout in ('full','noMask') and 0<t<=4 else None),{'Y':y,'S':s,'both':2*y+s}[target]

def solve(log,truth,access,c):
    cells={}
    roots={}
    for b in worlds:
        roots.setdefault(log[b],[]).append(b)
        cells.setdefault((log[b],b&access),[]).append(b)
    oracle={}
    twins=[]
    for group in cells.values():
        a=group[0]
        z=next((x for x in group if truth[x]!=truth[a]),None)
        if z is not None:twins.append([a,z])
        for x in group:oracle[x]=truth[a] if z is None else -1

    def enough(mask):
        labels={}
        for b in worlds:
            if labels.setdefault((log[b],b&mask),oracle[b])!=oracle[b]:return False
        return True
    keys=[k for k in range(2,256,2) if k&access==k]
    def price(k):return sum(c[j] for j in range(1,8) if k>>j&1)
    fixed=min([k for k in [0]+keys if enough(k)],key=lambda k:(price(k),k))
    @cache
    def dp(group):
        if len({oracle[b] for b in group})==1:return 0,oracle[group[0]]
        best=None
        for j in range(1,8):
            if not access>>j&1:continue
            a=tuple(b for b in group if not b>>j&1)
            if not a or len(a)==len(group):continue
            b=tuple(x for x in group if x>>j&1)
            u,l=dp(a)
            v,r=dp(b)
            total=len(group)*c[j]+u+v
            if best is None or total<best[0]:best=total,(j,l,r)
        check(best is not None)
        return best
    forest={k:dp(tuple(g)) for k,g in roots.items()}
    dp.cache_clear()
    return oracle,sorted(twins),fixed,forest

def execute(node,b,c,budget):
    path=[]
    spent=0
    while isinstance(node,tuple):
        j,l,r=node
        if spent+c[j]>budget:return -2,spent,path
        path.append(j+1)
        spent+=c[j]
        node=r if b&(1<<j) else l
    return node,spent,path

def panel(mode,layout,target,access,c):
    log,truth={},{}
    for b in worlds:log[b],truth[b]=record(b,mode,layout,target)
    oracle,twins,fixed,forest=solve(log,truth,access,c)
    for x,y in twins:check(log[x]==log[y] and x&access==y&access and truth[x]!=truth[y])
    def call(b,k):
        a,s,path=execute(forest[log[b]][1],b,c,k)
        check(s<=k and (a==-2 or a==oracle[b]) and (a<0 or a==truth[b]))
        check(len(path)==len(set(path)) and all(access&(1<<(j-1)) for j in path))
        return a,s,path
    def totals(rows):
        return dict(cost=sum(v[1] for v in rows),worst=max(v[1] for v in rows),
                    reads=sum(len(v[2]) for v in rows),exact=sum(v[0]>=0 for v in rows),
                    hold=sum(v[0]==-1 for v in rows),budget=sum(v[0]==-2 for v in rows))
    adaptive=[call(b,28) for b in worlds]
    limited=[call(b,3) for b in worlds]
    pooled=limited.copy()
    for i in range(64):
        partner=127-i
        pooled[partner]=call(256-worlds[i],6-limited[i][1])
        check(pooled[partner][1]+limited[i][1]<=6)
        if limited[partner][0]!=-2:check(limited[partner]==pooled[partner])
    def scan(k):
        decoder={}
        for b in worlds:check(decoder.setdefault((log[b],b&k),oracle[b])==oracle[b])
        return [128*sum(c[j] for j in range(1,8) if k>>j&1),128*k.bit_count()]
    u=totals(adaptive)
    check(u['budget']==0 and u['cost']==sum(v[0] for v in forest.values()))
    check(u['cost']<=scan(fixed)[0]<=scan(access)[0])
    return dict(scan=scan(access),fixed=scan(fixed),mask=fixed>>1,tree=u,
                limited=totals(limited),pooled=totals(pooled),twins=twins,
                trace=digest([adaptive,limited,pooled])),[(forest[log[b]][1],b) for b in worlds]

def bench(batch,c):
    def run(reuse):
        memo={}
        out=[]
        reads=0
        for snapshot,(node,b) in enumerate(batch):
            for _ in range(8):
                if reuse and snapshot in memo:
                    answer=memo[snapshot]
                else:
                    answer,_,path=execute(node,b,c,28)
                    reads+=len(path)
                    if reuse:memo[snapshot]=answer
                out.append(answer)
        return out,reads
    a,x=run(False)
    b,y=run(True)
    check(a==b and x==8*y)
    stale=next(([i,j] for i in range(128) for j in range(i+1,128) if a[8*i]!=a[8*j]),None)
    if stale:
        i,j=stale
        alias={i:execute(*batch[i],c,28)[0]}
        check(alias[i]!=execute(*batch[j],c,28)[0])
    times=[[],[]]
    for trial in range(-1,7):
        for k in [trial%2,1-trial%2]:
            start=clock()
            for _ in range(32):run(k)
            dt=clock()-start
            if trial>=0:times[k].append(dt)
    return [x,y,stale,digest(a)],times

if __name__=='__main__':
    start=clock()
    data={}
    unit=[1]*8
    for mode in 'PSI':
        for layout in ['full','noMask','tick','noY']:
            for target in ['Y','S','both']:
                for name,k in [('all',254),('no2',252),('no6',222),('none',0)]:
                    for price,c in [('unit',unit),('rising',list(range(8)))]:
                        key='/'.join((mode,layout,target,name,price))
                        data[key],paths=panel(mode,layout,target,k,c)
                        if key=='I/full/both/all/unit':batch=paths
    elapsed=clock()-start
    result,times=bench(batch,unit)
    print(json.dumps(dict(panels=data,monitor=result),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(panel_ns=elapsed,rounds=times,median=list(map(statistics.median,times)))))
