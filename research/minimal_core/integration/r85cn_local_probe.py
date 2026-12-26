"""Local diagnostics: original joint rule, no feedback; then finite observation regimes."""
from math import log2,gcd
import json
def H(p):return -p*log2(p)-(1-p)*log2(1-p)
def decision(s):
    a,b,c,k=s
    if k:return k==3
    n=a+b+c
    p=(a+2*b+3*c)/(4*n)
    v=p+H(p)-((a+c)/n*H(.25)+b/n)
    if abs(v-.6)<1e-12:raise ValueError('near threshold')
    return v>=.6
def step(s,y,units=None):
    w=s[:3];k=s[-1]
    on=decision(s) or y>=2
    u=[x*(j if y%2 else 4-j) if on and y<4 else x for j,x in enumerate(w,1)]
    n=sum(u)
    v=[21*x+n for x in u]
    if units:
        d=sum(v)
        z=[1+(units-3)*x//d for x in v]
        for i in sorted(range(3),key=lambda i:-((units-3)*v[i]%d))[:units-sum(z)]:z[i]+=1
        v=z
    else:
        g=gcd(*v)
        v=[i//g for i in v]
    return (*v,0 if on else k+1)
def probe(n):
    states=[(1,1,1,0)]
    ids={states[0]:0}
    levels=[1]
    trans=[]
    for d in range(n):
        for i in range(len(trans),levels[-1]):
            row=[]
            for y in (0,1):
                t=step(states[i],y)
                if t not in ids:
                    ids[t]=len(states)
                    states.append(t)
                row.append(ids[t])
            trans.append(row)
        levels.append(len(states))
    acts=[decision(s) for s in states]
    labels=acts
    rows=[]
    for d in range(n+1):
        limit=levels[min(14,n-d)]
        rows.append((d,limit,len(set(labels[:limit]))))
        table={}
        if d<n:labels=[table.setdefault((acts[i],labels[a],labels[b]),len(table)) for i,(a,b) in enumerate(trans[:levels[n-d-1]])]
    return rows
def adapt(units):
    states=[(units//3,)*3+(0,)]
    edges=[]
    for s in states:
        row=[]
        for y in range(5):
            u=step(s,y,units)
            if u not in states:states.append(u)
            row.append(states.index(u))
        edges.append(row)
    # Compute the coarsest stable partition for each declared input alphabet.
    def minimize(k):
        labels=list(map(decision,states))
        while True:
            table={}
            new=[table.setdefault((labels[i],tuple(labels[a] for a in row[:k])),len(table)) for i,row in enumerate(edges)]
            if len(table)==len(set(labels)):break
            labels=new
        for i,j in enumerate(new):
            h=new.index(j)
            assert decision(states[i])==decision(states[h])
            assert all(new[a]==new[b] for a,b in zip(edges[i][:k],edges[h][:k]))
        return new
    small,full=minimize(2),minimize(5)
    # Retain a refinement tag only on fibers which split after enabling extra inputs.
    back=[sorted({f for s,f in zip(small,full) if s==i}) for i in set(small)]
    for s,f in zip(small,full):
        assert back[s][back[s].index(f)]==f
    # Reconfigure across alternating alphabets, with a tag only on split fibers.
    st=0
    switches=tags=unsafe=events=0
    for t in range(2048):
        wide=(t//16)%2==1
        if t%16==0:switches+=1
        if not wide:
            code=small[st]
            group=back[code]
            tag=group.index(full[st]) if len(group)>1 else 0
            tags+=len(group)>1
            unsafe+=group[0]!=full[st]
            rebuilt=group[tag]
        else:rebuilt=full[st]
        y=((t*101+(t*t//7)+3)%(5 if wide else 2))
        rep=full.index(rebuilt)
        if decision(states[st])!=decision(states[rep]) or full[edges[rep][y]]!=full[edges[st][y]]:raise ValueError('recode')
        st=edges[st][y]
        events+=1
    return dict(tags=tags,wrongDefaultClass=unsafe,events=events,switches=switches,states=len(states),plain=len(back),expanded=len(set(full)),ambiguous=sum(len(a)>1 for a in back),maxFiber=max(map(len,back)))
print(json.dumps(dict(finite={u:adapt(u) for u in (12,24,48,96)},original=probe(25))))
