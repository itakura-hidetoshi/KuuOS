"""Finite-horizon offline oracle over features induced by the same-root history pairs."""
from pathlib import Path
from collections import Counter
from functools import lru_cache
import json,runpy,sys,hashlib
k6=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
lib=k6['lib'];mix=lib['mix'];require=lib['require']

def tasks(g,r,seed,ref):
    paths=lib['k']['circuits'](g,r)
    contrasts=[]
    for j in range(32):
        groups=k6['batch'](paths,r,seed,j,True,ref)
        for pair in k6['pairs'](groups,seed,j):
            if pair and pair[0]!=pair[1]:
                contrasts.append(pair)
                break
        if len(contrasts)==6:break
    require(len(contrasts)==6)
    probes=list(dict.fromkeys(k6['new_test'](x,y,ref) for x,y in contrasts))
    steps=[]
    for t in range(12):
        x,y=contrasts[t%6]
        hit=valid=pull=0
        for i,q in enumerate(probes):
            flag=1<<i
            if k6['observe']([q],x,y,ref):hit|=flag
            if mix(seed,r+i*32,3*t)%100>=12:valid|=flag
            if mix(seed,r+i*32,3*t+1)%100>=17:pull|=flag
        steps.append((hit,valid,pull))
    return steps,1<<len(probes)

def solve(steps,size,ref,limit,price):
    masks=[m for m in range(1,size) if m.bit_count()<=limit]
    def options(t,old):
        hit,valid,pull=steps[t]
        for m in masks:
            if not m&hit or m&~(pull|(valid&old)):continue
            retained=(m&valid&old).bit_count()
            dropped=(old&~m).bit_count()
            acquired=m.bit_count()-retained
            yield m,m.bit_count()+retained+dropped+price*acquired
    if ref:
        @lru_cache(None)
        def suffix(t,old):
            if t==len(steps):return 0,()
            paths=[]
            for m,c in options(t,old):
                result=suffix(t+1,m)
                if result is not None:paths.append((c+result[0],(m,)+result[1]))
            return min(paths,default=None)
        return suffix(0,0)
    here={0:(0,())}
    for t in range(len(steps)):
        nxt={}
        for old,(v,path) in here.items():
            for m,c in options(t,old):
                val=(v+c,path+(m,))
                if m not in nxt or val<nxt[m]:nxt[m]=val
        here=nxt
    return min(here.values(),default=None)

def run(ref):
    g=k6['graph'](ref)
    stats=Counter();digest=hashlib.sha256()
    for seed in range(1800,1808):
        for r in range(32):
            steps,size=tasks(g,r,seed,ref)
            stock=0;good=True
            for need,valid,get in steps:
                stock=(stock&valid)|get
                good=good and bool(need&stock)
            unbounded=solve(steps,size,ref,6,5)
            require(good==(unbounded is not None))
            stats['impossibleUnlimited']+=int(not good)
            for price in (1,5,20):
                code='p'+str(price)+'_'
                result=solve(steps,size,ref,2,price)
                if result is None:
                    stats[code+'infeasible']+=1
                    continue
                total,path=result
                stats[code+'feasible']+=1
                stats[code+'cost']+=total
                old=0;seen=0;check=0
                for m,(hit,valid,pull) in zip(path,steps):
                    require(m.bit_count()<=2 and m&hit)
                    for i in range(size.bit_length()-1):
                        bit=1<<i
                        if m&bit:
                            check+=1
                            if old&bit and valid&bit:
                                stats[code+'retained']+=1;check+=1
                            else:
                                require(pull&bit)
                                stats[code+'acquired']+=1;check+=price
                                stats[code+'again']+=int(bool(seen&bit))
                        elif old&bit:
                            stats[code+'dropped']+=1;check+=1
                    old=m;seen|=m
                require(total==check)
                digest.update(repr((seed,r,price,total,path)).encode())
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
