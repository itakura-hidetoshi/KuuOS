"""K8 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

def reach(g,r,ref):
    if ref:
        seen={r}
        for _ in range(len(g)):
            ns=seen.union(*(g[v] for v in seen))
            if ns==seen:return seen
            seen=ns
        return seen
    todo=[r];seen={r}
    while todo:
        for y in g[todo.pop()]-seen:todo.append(y);seen.add(y)
    return seen

def run(ref):
    g=k['graph'](ref);digest=hashlib.sha256();stats=defaultdict(Counter)
    for seed in range(32):
        for r in range(32):
            live=[{b for b in g[a] if mix(seed,a*32+b,787+r)%100>=42} for a in range(32)]
            exact=reach(live,r,ref)
            for mode in ('delay','cut'):
                z=stats[mode];z['runs']+=1
                low=[set() for a in g];high=[set(x) for x in g];todo={r}
                known={r};first=False;halt=False;last=32
                for t in range(32):
                    for x in sorted(todo):
                        z['queries']+=1
                        if (mode=='cut' and (x+r+seed)%9==0) or mix(seed,x+32*r,t)%100<47:continue
                        low[x]=high[x]=live[x];todo.remove(x)
                    lower=reach(low,r,ref);upper=reach(high,r,ref)
                    require(lower<=exact<=upper and len(upper-lower)<=last)
                    last=len(upper-lower)
                    todo.update(lower-known)
                    if lower==known and not first:
                        z['quiet']+=1;z['falseQuiet']+=lower!=exact;first=True
                    known=lower
                    if t==4:z['uncertainAt5']+=last
                    if not todo:require(known==exact)
                    if lower==upper:
                        z['certified']+=1;z['rounds']+=t+1
                        z['early']+=bool(todo);halt=True;break
                z['hold']+=not halt;z['remainingPossible']+=last
                z['holdEvenIfComplete']+=not halt and known==exact
                if halt:require(known==exact)
                digest.update(repr((seed,r,mode,t,sorted(known),sorted(upper),halt)).encode())
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
