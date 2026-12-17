"""R85AY finite retrospective access. No live cache or runtime authority."""
import sys,hashlib,json,statistics
from pathlib import Path
from time import process_time_ns as clock
from functools import cache
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aw_reference import route,check

worlds=tuple(range(1,256,2))
def digest(obj):
    return hashlib.sha256(json.dumps(obj,separators=(',',':')).encode()).hexdigest()

def record(b,mode,layout,target):
    t,m,_=route(b,mode)
    y=(b%4)//2
    s=int(not route(b,'S')[0])
    key=[t,m,y if t in (1,2,3,4) else None]
    if layout in ['tick','noMask']:key[1]=None
    if layout in ['tick','noY']:key[2]=None
    return tuple(key),y if target=='Y' else s if target=='S' else y*2+s

def members(bits):
    while bits:
        v=bits&-bits
        yield 2*v.bit_length()-1
        bits-=v

def solve(log,truth,access,c):
    roots={k:sum(1<<(b//2) for b in worlds if log[b]==k) for k in set(log.values())}
    cols={j:sum(1<<(b//2) for b in worlds if (b>>j)%2)
          for j in range(1,8) if access&(1<<j)}
    oracle={}
    twins=[]
    diffs=set()
    for root in roots.values():
        group=list(members(root))
        for a in group:
            same=[b for b in group if (a^b)&access==0]
            mismatch=[b for b in same if truth[b]!=truth[a]]
            if mismatch and a==min(same):twins.append([a,min(mismatch)])
            oracle[a]=-1 if mismatch else truth[a]
        diffs.update((a^b)&access for a in group for b in group if oracle[a]!=oracle[b])
    options=[(0,0)]
    for j in cols:options+=[(cost+c[j],k+(1<<j)) for cost,k in options]
    fixed=min(pair for pair in options if all(pair[1]&x for x in diffs))[1]
    partitions=set(roots.values())
    for col in cols.values():
        partitions.update({piece for mask in list(partitions) for piece in (mask&col,mask&~col) if piece})
    table={}
    for mask in sorted(partitions,key=int.bit_count):
        labels=set(oracle[b] for b in members(mask))
        if len(labels)==1:
            table[mask]=0,labels.pop()
            continue
        choices=[]
        for j,col in cols.items():
            left,right=mask&~col,mask&col
            if left and right:
                cost=table[left][0]+table[right][0]+c[j]*mask.bit_count()
                choices.append((cost,j,left,right))
        cost,j,left,right=min(choices)
        table[mask]=cost,(j,table[left][1],table[right][1])
    return oracle,sorted(twins),fixed,{k:table[v] for k,v in roots.items()}

def execute(node,b,c,budget):
    if isinstance(node,int):return node,0,[]
    j=node[0]
    if budget<c[j]:return -2,0,[]
    label,cost,tail=execute(node[1+((b>>j)%2)],b,c,budget-c[j])
    return label,cost+c[j],[1+j]+tail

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
