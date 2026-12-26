"""K9 finite checks of the research models. No external actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
mix,require=k['mix'],k['require']
ref=sys.argv[1]=='reference'
g=k['graph'](ref)
stats=Counter()
digest=hashlib.sha256()
def record(v):
    digest.update(repr(v).encode())

# Distinct constructor trees with the same flattened plan remain distinct.
trees=[('exchange',),('sym',('sym',('exchange',)))]
def plan(t):
    if t[0]=='exchange':return [True]
    if t[0]=='sym':return [not b for b in plan(t[1])[::-1]]
    return plan(t[1])+plan(t[2])
for r in range(32):
    walks=sorted((r,a,b) for a in g[r] for b in g[a] if r in g[b])
    for a in walks:
        for b in walks:
            for s in (False,True):
                for t in (False,True):
                    tagged=[]
                    for tree in trees:
                        leaf=('sym',tree) if not s else tree
                        right=('sym',tree) if not t else tree
                        whole=('trans',leaf,right)
                        bits=plan(whole)
                        path=[(x,y,z) if d else (x,z,y) for (x,y,z),d in zip([a,b],bits)]
                        side=[a[1]<a[2],b[1]<b[2]]
                        if ref:decoded=[p==w for p,w in zip(path,[a,b])]
                        else:decoded=[(y<z)==v for (_,y,z),v in zip(path,side)]
                        require(decoded==bits)
                        tagged.append((whole,path))
                    require(tagged[0]!=tagged[1] and tagged[0][1]==tagged[1][1])
                    stats['separated']+=1
                    record((path,decoded))
# Reachability by replies alone. No population size or list is passed to search.
def explore(root,query):
    found={root};sealed=set()
    for _ in range(48):
        for x in sorted(found-sealed):
            ans=query(x)
            if ans is None:continue
            sealed.add(x);found.update(ans)
        if found==sealed:break
    return found,found==sealed
for seed in range(160):
    size=40+seed%37
    # Fresh vertices are learned via locally issued identifiers.
    adj={i:{j for j in (i+1,2*i+2) if j<size} for i in range(size)}
    for cut in (False,True):
        attempts=Counter()
        def query(i):
            attempts[i]+=1
            if cut and i==0 or mix(seed,i,attempts[i])%4==0:return None
            return adj[i]
        got,halt=explore(0,query)
        require(got==({0} if cut else set(adj)) and halt!=cut)
        stats['hold' if cut else 'complete']+=1
        record(sorted(got))
# Actual K8 countdown histories. Compute first failures of single-valued prediction.
for n in range(1,65):
    outcomes={x:x>=n for x in range(65)}
    if ref:trigger=any(outcomes[i]!=outcomes[j] for i in outcomes for j in outcomes)
    else:trigger=not any(all(v==c for v in outcomes.values()) for c in (False,True))
    pop={(i,j) for i in outcomes for j in outcomes if outcomes[i] and not outcomes[j] and j>=n-1}
    require(trigger and (n,n-1) in pop and all(y==n-1 for x,y in pop))
    record(sorted(pop));stats['cohorts']+=1
# Pair-coordinate descent on live charts, with incompatible local data as negative controls.
for seed in range(64):
    out={x:{y for y in g[x] if mix(seed,x,y)%5} for x in range(32)}
    label={x:len(out[x]) for x in out}
    lang={x:{label[y] for y in out[x]} for x in out}
    need={(x,y) for x in out for y in out if x==y or (label[x]==label[y] and lang[x]!=lang[y])}
    fields={q:mix(seed,*q)%2 for q in need}
    charts=[{x for x in out if label[x]==d or x==0} for d in sorted(set(label.values()))]
    data=[{q:f for q,f in fields.items() if set(q)<=c} for c in charts]
    def glue():
        if ref:
            for a in data:
                for b in data:
                    if any(a[q]!=b[q] for q in a.keys()&b.keys()):return None
            return {q:v for a in data for q,v in a.items()}
        z={}
        for a in data:
            for q,v in a.items():
                if z.setdefault(q,v)!=v:return None
        return z
    require(glue()==fields)
    data[0][0,0]^=1
    require(glue() is None)
    stats['glued']+=1;stats['conflict']+=1
# Infinite game. Requests known now, next zone and link outage chosen afterwards.
def game(cap):
    states=[(z,b) for z in range(4) for b in range(8) if b.bit_count()<=cap]
    offers=((0,),(0,1),(2,),(0,2))
    actions={}
    for z,b in states:
        for q in offers[z]:
            row={}
            for a in range(8):
                if a.bit_count()>cap or a&~(b|1<<q):continue
                row[a]=[]
                for fail in (0,1):
                    bill=(1,(a&b).bit_count(),(b&~a).bit_count(),3*int(bool(a&~b)),
                          0 if b>>q&1 else 1+fail if a>>q&1 else 4+2*fail,1)
                    row[a].append((sum(bill),((z+1+fail)%4,a)))
            actions[(z,b),q]=row
    def bell(v,d,s):
        return max(min(max(d*c+v[t] for c,t in a) for a in actions[s,q].values()) for q in offers[s[0]])
    v=dict.fromkeys(states,0.)
    for _ in range(180):
        nxt={s:(v[s]+bell(v,1,s))/2 for s in states}
        floor=min(nxt.values())
        v={s:x-floor for s,x in nxt.items()}
    for d in range(1,81):
        h={s:round(x*d) for s,x in v.items()}
        rates={bell(h,d,s)-h[s] for s in states}
        if len(rates)==1:break
    require(len(rates)==1)
    rate=rates.pop()
    for s in states:
        tight=False
        for q in offers[s[0]]:
            choices=actions[s,q]
            def ok(a):return all(d*c+h[t]<=rate+h[s] for c,t in choices[a])
            require(any(ok(a) for a in choices))
            tight|=all(any(d*c+h[t]>=rate+h[s] for c,t in a) for a in choices.values())
        require(tight)
    # Independent finite prefix comparison against threshold feasibility.
    value=dict.fromkeys(states,0)
    for n in range(1,129):
        if ref:
            def threshold(s):
                lo=-1;hi=12*n
                while hi-lo>1:
                    m=(lo+hi)//2
                    if all(any(all(c+value[t]<=m for c,t in a) for a in actions[s,q].values()) for q in offers[s[0]]):hi=m
                    else:lo=m
                return hi
            value={s:threshold(s) for s in states}
        else:value={s:bell(value,1,s) for s in states}
        for s in states:require(n*rate+h[s]-max(h.values())<=d*value[s]<=n*rate+h[s])
        record(list(value.values()))
    return [rate,d,max(h.values()),value[0,0],list(h.values())]
print(json.dumps(dict(stats=stats,certificates=[game(c) for c in range(4)],digest=digest.hexdigest()),sort_keys=True))
