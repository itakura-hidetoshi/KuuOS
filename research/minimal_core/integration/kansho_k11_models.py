"""Reproducible finite K11 tests. Only the alphabet and graph are simulated here.
No execution authority. No reconstruction of missing replies."""
import json, sys, runpy
from pathlib import Path
from itertools import product, combinations
from collections import Counter
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
mix=lib['mix']

def check(ok):
    if not ok: raise ValueError("model mismatch")

def codec(ref):
    # Distinct trees may have identical direction words. Code the complete
    # dictionary as a nonempty subset of a fixed public alphabet, plus item.
    atoms=[('leaf',i) for i in range(2)]
    trees=atoms+[('swap',a,b) for a in atoms for b in atoms]
    trees+=[('compose',a,b) for a,b in product(trees[2:4],repeat=2)]
    n=len(trees)
    pairs=[]
    for mask in range(1,1<<n):
        for i,w in enumerate(trees):
            if (mask>>i)&1:pairs.append((mask,w))
    decoded={}
    for mask,w in pairs:
        i=trees.index(w)
        # Drop the forced inclusion bit of the selected item.
        if ref:
            small=sum(((mask>>j)&1)<<k for k,j in enumerate(j for j in range(n) if j!=i))
        else:small=(mask&((1<<i)-1))|((mask>>(i+1))<<i)
        code=(i<<(n-1))|small
        check(code not in decoded)
        decoded[code]=(mask,w)
    for j in range(n*2**(n-1)):
        i,s=divmod(j,2**(n-1))
        m=(s%(2**i))+(1<<i)+((s>>i)<<(i+1))
        check(decoded[j]==(m,trees[i]))
    return dict(alphabet=n,joint=len(pairs),bits=(len(pairs)-1).bit_length(),
                separate=n+(n-1).bit_length(),dictionary_count=(1<<n)-1)

def reach(g,root,ref):
    if ref:
        s={root}
        for _ in range(len(g)):s|={j for i in s for j in g[i]}
        return s
    todo=[root];s=set(todo)
    while todo:
        for j in g[todo.pop()]:
            if j not in s:s.add(j);todo.append(j)
    return s

def descend(pieces,ref):
    # Missing keys stay absent. Disagreement has a concrete witness.
    if ref:
        out={}
        for k in set().union(*(p.keys() for p in pieces)):
            vals={p[k] for p in pieces if k in p}
            if len(vals)!=1:return None
            out[k]=vals.pop()
        return out
    out={}
    for block in pieces:
        for k,v in block.items():
            if k in out and v!=out[k]:return None
            out[k]=v
    return out

def graph_test(ref):
    base=lib['graph'](ref)
    z=Counter()
    for seed in range(32):
        root=seed
        for epoch in range(64):
            lo=[set() for _ in base];hi=[set() for _ in base]
            for u,neigh in enumerate(base):
                for v in sorted(neigh):
                    q=mix(1900+seed,u*32+v,epoch)%10
                    if q<5:hi[u].add(v)
                    if q<2:lo[u].add(v)
            low=reach(lo,root,ref); high=reach(hi,root,ref)
            check(low<=high)
            # Ask exactly where two compatible completions disagree.
            pending=high-low
            z['needed']+=len(pending);z['certain']+=len(low);z['impossible']+=len(base)-len(high)
            g=[s.copy() for s in lo]
            for u in range(len(g)):
                for v in hi[u]-lo[u]:
                    if mix(seed,u*32+v,epoch+17)%2:g[u].add(v)
            true=reach(g,root,ref)
            check(low<=true<=high)
            z['false_absence_if_silent']+=len(true-low)
            # First branch point of an uncertain route; query the cut.
            # A fixed set of vertices never replies.
            queried=set()
            while high!=low:
                front=[u for u in low if hi[u]-low and u not in queried]
                if not front:break
                u=min(front);queried.add(u)
                if u%7==0:continue
                hi[u]=g[u].copy();lo[u]=g[u].copy()
                old=high-low
                low=reach(lo,root,ref);high=reach(hi,root,ref)
                check(low<=true<=high and high-low<=old)
            z['requests']+=len(queried);z['remaining']+=len(high-low)
            z['closed']+=low==high
            # Data include origin and incoming/outgoing orientation.
            full={(u,v):(seed,epoch,u,v) for u in true for v in g[u]}
            blocks=[{k:t for k,t in full.items() if u in k} for u in sorted(true)]
            check(descend(blocks,ref)==full);z['glued']+=1
            if full:
                k=min(full)
                changed=blocks+[{k:(seed,epoch,k[1],k[0])}]
                check(descend(changed,ref) is None);z['blocked']+=1
                check(descend([{k:v for k,v in b.items() if k!=min(full)} for b in blocks],ref)!=full)
                z['holes']+=1
    return z

def delays(ref):
    z=Counter()
    for d in range(64):
        for birth in range(256):
            for age in range(d+1):
                now=birth+age
                for name,k in [('onebit',2),('growing',birth+1),('known',d+1)]:
                    accept=(age%k==0) if ref else now%k==birth%k
                    if birth>=d and name!='onebit':check(accept==(age==0))
                    z[name+'_false']+=int(accept and age>0)
                z['tests']+=1
        for i in range(256):
            age=i+1
            check((i+age)%(i+1)==i%(i+1))
            z['adversarial_alias']+=1
    return z

def fee(x,r,p,z,a,b):
    return (2+(1 if r else 10)*x*p+x*(1-p)+(3 if r else 10)*p*(1-x)+
            4*r*(1-x)+z+a*(1-x)*p+b*x*(1-p))

def certificates(ref):
    z=Counter();bits=(0,1)
    for charges in product(bits,repeat=6):
        for a,b in product((0,1,3,8),repeat=2):
            extra=sum(charges)
            c=[[[fee(x,r,p,extra,a,b) for p in bits] for r in bits] for x in bits]
            # Lower and upper potentials may be different.
            gain=6+extra
            upper=[3,b];lower=[3,0]
            for x,r in product(bits,repeat=2):
                check(c[x][r][0]+upper[0]<=gain+upper[x])
                for p in bits:check(c[x][1-x][p]+lower[p]>=gain+lower[x])
            value=[0,0]
            for t in range(1,65):
                if ref:
                    value=[min(max(c[x][r][policy[r]]+value[policy[r]] for r in bits)
                               for policy in product(bits,repeat=2)) for x in bits]
                else:
                    value=[max(min(c[x][r][p]+value[p] for p in bits) for r in bits) for x in bits]
                for x in bits:check(t*gain+lower[x]-3<=value[x]<=t*gain+upper[x])
                z['horizons']+=1
            z['certificates']+=1
    return z

if __name__=='__main__':
    check(sys.argv[1] in ('reference','candidate'))
    ref=sys.argv[1]=='reference'
    print(json.dumps({f.__name__:f(ref) for f in (codec,graph_test,delays,certificates)},sort_keys=True))
