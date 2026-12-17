"""R85BC. Static local views, reliable staged commit simulation."""
from itertools import product,combinations
from collections import Counter
import hashlib,json,sys
from pathlib import Path
from time import process_time_ns
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bb_candidate as bb
from r85bb_candidate import check,people,validate

def resources(q):
    return {(j%2,x) for j,x in enumerate(q)}

def propose(e,g):
    owner={p:i for i,p in enumerate(g) if p<len(g)}
    # Wavefront queues. A client sees its own row, a provider sees its holder.
    inbox=[(i,) for i,p in enumerate(g) if p==len(g)]
    best={}
    hops=0
    while inbox:
        forward=[]
        for path in inbox:
            for p in e[path[-1]]:
                if p in path[1::2]:continue
                hops+=1
                if p not in owner:
                    token=path+(p,)
                    best.setdefault(path[0],[]).append(token)
                else:
                    hops+=1
                    forward.append(path+(p,owner[p]))
        inbox=forward
    return [min(best[i],key=lambda q:(len(q),q)) for i in sorted(best)],hops

def ballot(paths,n,turn):
    votes={}
    for q in paths:
        for node in resources(q):
            if node not in votes or (q[0]-turn)%n<(votes[node]-turn)%n:votes[node]=q[0]
    return [q for q in paths if all(votes[k]==q[0] for k in resources(q))]

def after(n,h,t,d,dead):
    own={i for i in range(n) if d>>i&1 and i not in dead and (i+t)%4<2}
    return tuple((i,) if i in own else tuple(sorted(p for p in ((i-1)%n,(i+1)%n)
          if p not in own and p not in dead and not (h and i==n-1 and p==0)))
          if d>>i&1 else () for i in range(n))

def feasible(e,mask):
    taken={}
    def visit(i,seen):
        for p in e[i]:
            if p in seen:continue
            seen.add(p)
            if p not in taken or visit(taken[p],seen):
                taken[p]=i
                return True
        return False
    return all(visit(i,set()) for i in range(len(e)) if mask>>i&1)

def publish(epoch,observed,current,staged,ready):
    return staged if ready and epoch==observed else current

def patch(g,paths):
    v=list(g)
    for q in paths:
        for i,p in zip(q[::2],q[1::2]):v[i]=p
    return tuple(v)

def conflict(paths):
    return any(resources(a)&resources(b) for a,b in combinations(paths,2))

def run(e,g,turn,z,trace):
    n=len(g)
    waves=0
    while True:
        paths,hops=propose(e,g)
        z['probe_hops']+=hops
        if not paths:return g
        waves+=1
        check(waves<=n)
        chosen=ballot(paths,n,turn)
        check(chosen and not conflict(chosen))
        direct=patch(g,paths)
        z.update(waves=1,proposals=len(paths),rejected=len(paths)-len(chosen),
            parallel=int(len(chosen)>1),overlap=int(conflict(paths)),
            blind_duplicate=int(len(set(direct)-{n})+direct.count(n)!=n))
        for q in chosen:
            for k in range(2,len(q),2):
                raw=patch(g,[q[:k]])
                check(publish(waves,waves,g,raw,False)==g)
                z['interrupt']+=1
                z['unsafe_prefix']+=int(len(set(raw)-{n})+raw.count(n)!=n)
        stage=patch(g,chosen)
        check(stage==patch(g,reversed(chosen)))
        check(publish(waves+1,waves,g,stage,True)==g)
        z['stale_rejected']+=1
        new=publish(waves,waves,g,stage,True)
        validate(e,new)
        check(not people(g)&~people(new) and new.count(n)+len(chosen)==g.count(n))
        trace.update(str((g,paths,chosen,new,hops)).encode())
        g=new

def panel(n,h):
    trace=hashlib.sha256()
    z=[Counter(),Counter()]
    fair=Counter()
    for t,d,f in product(range(4),range(1<<n),range(-1,n)):
        e=bb.graph(n,h,t,d,f)
        m=bb.optimum(e,h)
        seeds=(bb.local(e,t,d,(1,)*n)[0],tuple(i if i in e[i] else n for i in range(n)))
        for k,g in enumerate(seeds):
            r=run(e,g,0,z[k],trace)
            validate(e,r)
            check(r.count(n)==m.count(n))
            z[k].update(states=1,extra=g.count(n)-r.count(n),different=int(people(r)!=people(m)))
            trace.update(str((t,d,f,k,r)).encode())
        if t==0 and d:
            rot=[r]+[run(e,seeds[1],i,Counter(),trace) for i in range(1,n)]
            check(all(x.count(n)==m.count(n) for x in rot))
            group=[i for i in range(n) if d>>i&1]
            fixed=[n*int(r[i]!=n) for i in group]
            varied=[sum(x[i]!=n for x in rot) for i in group]
            diff=(max(varied)-min(varied))-(max(fixed)-min(fixed))
            fair.update(cases=1,demand=len(group),never_fixed=fixed.count(0),never_rot=varied.count(0),
                        better=int(diff<0),equal=int(diff==0),worse=int(diff>0))
            trace.update(str((fixed,varied)).encode())
    return dict(warm=z[0],cold=z[1],fair=fair,digest=trace.hexdigest())

def retire(n,h):
    z=Counter()
    trace=hashlib.sha256()
    samples={}
    for t,d in product(range(4),range(1<<n)):
        g=bb.optimum(bb.graph(n,h,t,d,-1),h)
        mask=people(g)
        plans={}
        for p in sorted(set(g)-{n}):
            s=bb.optimum(bb.graph(n,h,t,d,p),h,mask)
            if s is not None:plans[p]=s
        for p,q in combinations(plans,2):
            e=after(n,h,t,d,{p,q})
            union=tuple(tuple(sorted({plans[p][i],plans[q][i]}&set(e[i]))) for i in range(n))
            full=feasible(e,mask)
            partial=feasible(union,mask)
            a=None if full else bb.witness(e,mask)
            b=None if partial else bb.witness(union,mask)
            check(full or (not partial and a is not None))
            check(partial or b is not None)
            key='union_ok' if partial else 'replan' if full else 'impossible'
            case=(t,d,g,p,q,plans[p],plans[q],a,b)
            samples.setdefault(key,case)
            z[key]+=1
            trace.update(str(case).encode())
    return dict(counts=z,samples=samples,digest=trace.hexdigest())

if __name__=='__main__':
    start=process_time_ns()
    data={str(n)+tag:[panel(n,h),retire(n,h)] for n in (4,6,8) for h,tag in enumerate('UH')}
    check(sum(sum(x[1]['counts'].values()) for x in data.values())==5960)
    check(sum(x[1]['counts']['impossible'] for x in data.values())==1054)
    print(json.dumps(data,sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=process_time_ns()-start)))
