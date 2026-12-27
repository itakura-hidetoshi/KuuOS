"""Conditional cover repair on the K5 live roster. No use of old tags."""
from pathlib import Path
from collections import Counter,defaultdict
from itertools import combinations_with_replacement
import json,hashlib,runpy,sys
k6=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
lib=k6['lib'];mix=lib['mix'];require=lib['require']

def available(data,r,z,mode):
    charts=defaultdict(set)
    for i,(w,c) in enumerate(data.items()):
        for f in w[:-1]:charts[(c[1]*2+c[2],f)].add(i)
    live=[]
    # Acknowledged whole-chart packets. Missing content is never filled with zeros.
    for k in sorted(charts):
        o,f=k
        lost=mix(z,32*o+f,10)%100<33
        retry=mix(z,32*o+f,11)%100<80
        if mode!='clean' and lost and (mode=='first' or not retry):continue
        live.append(k)
    for a,b in combinations_with_replacement(live,2):
        if mode=='partition' and (a[0]//2)!=(b[0]//2):continue
        if mode!='clean' and a!=b:
            link=mix(z,32*a[0]+a[1],32*b[0]+b[1])
            if link%100<(32 if mode=='first' else 10):continue
        yield charts[a]|charts[b]

def holes(sets,n,ref):
    if ref:
        visible=set();pairs=set()
        for s in sets:
            visible.update(s)
            pairs.update(combinations_with_replacement(sorted(s),2))
        return n-len(visible),n*(n+1)//2-len(pairs)
    masks=[0]*n
    for s in sets:
        a=sum(1<<i for i in s)
        for i in s:masks[i]|=a
    return masks.count(0),sum(n-i-(b>>i).bit_count() for i,b in enumerate(masks))

def run(ref):
    adj=k6['graph'](ref)
    stats=defaultdict(Counter);digest=hashlib.sha256()
    for r in range(32):
        paths=lib['k']['circuits'](adj,r)
        for j in range(128):
            data=lib['scene'](paths,r,1200+r,j,True,ref)
            first=None
            for mode in ('clean','first','retry','partition'):
                z=stats[mode]
                if not data:z['noSupport']+=1;continue
                family=list(available(data,r,mix(18,r,j),mode))
                u,v=holes(family,len(data),ref)
                if mode=='clean':require(v==0)
                if mode=='first':first=v
                if mode=='retry':
                    require(v<=first)
                    z['repaired']+=int(first>0 and v==0)
                z['active']+=1;z['pairCover']+=int(v==0);z['pointCover']+=int(u==0)
                z['falseIfPointOnly']+=int(u==0 and v>0);z['uncoveredPairs']+=v
                digest.update(repr((r,j,mode,len(family),u,v)).encode())
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
