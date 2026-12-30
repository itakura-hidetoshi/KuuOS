"""Exact hitting-set search. Retain the empty word. Labels index the pinned bank."""
from pathlib import Path
from collections import Counter
import json
z=json.loads(Path('bank12.json').read_text())
Q=z['Q']
codes=list(map(lambda x:int(x,16),z['codes']))
edges=z['edges']
N=len(edges)

def bits(x):
    while x:
        b=x&-x
        yield b
        x^=b

def solve(n):
    rows=codes[:n]
    forced=1<<Q.index('')
    examples={}
    for i,x in enumerate(rows):
        for j in range(i):
            w=x^rows[j]
            if w and not w&(w-1):
                forced|=w
                examples.setdefault(w.bit_length()-1,(j,i))
    pairs={}
    for i,x in enumerate(rows):
        for j in range(i):
            w=x^rows[j]
            if w and not w&forced:pairs.setdefault(w,(j,i))
    keep=[]
    for w in sorted(pairs,key=lambda x:(x.bit_count(),x)):
        if not any(r&w==r for r in keep):keep.append(w)
    print('RESIDUAL',n,forced.bit_count(),len(pairs),len(keep),flush=True)
    hint=json.loads(Path("hints12.json").read_text())[str(n)]
    best=forced|sum(1<<j for j in hint[0])
    assert all(w&best for w in pairs)
    order=hint[1]+[j for j in range(len(keep)) if j not in hint[1]]
    assert sorted(order)==list(range(len(keep)))
    count=0
    def check(es,budget):
        nonlocal count
        count+=1
        if budget<0:return
        assert es, "smaller cover"
        used=pack=0
        for s in es:
            if not s: return
            if not used&s:
                used|=s
                pack+=1
        if pack>budget:return
        freq=Counter(b for s in es for b in bits(s))
        b=max(freq,key=freq.get)
        check([s for s in es if not b&s],budget-1)
        check([s&~b for s in es],budget)
    check([keep[j] for j in order],best.bit_count()-forced.bit_count()-1)
    def size(m):return len({x&m for x in rows})
    assert size(best)==len(set(rows))
    def control(order):
        m=(1<<len(Q))-1
        for i in order:
            if Q[i] and size(m^(1<<i))==len(set(rows)):m^=1<<i
        return m.bit_count()
    def failures(m,upto):
        seen={}
        bad=[]
        for i,(l,r) in enumerate(edges[:upto]):
            a=(codes[l]&m,codes[r]&m)
            key=rows[i]&m
            if seen.setdefault(key,a)!=a:bad.append(i)
        return len(bad)
    assert failures(best,N)==0
    return dict(n=n,classes=size(best),required=sorted(examples.items()),forced=forced.bit_count(),
        constraints=[pairs[w] for w in keep],nodes=count,
        chosen=[b.bit_length()-1 for b in bits(best)],opt=best.bit_count(),
        forward=control(range(len(Q))),reverse=control(reversed(range(len(Q)))),
        transfer=len({v&best for v in codes}),full=len(set(codes)))

if __name__=='__main__':
    result=[solve(n) for n in (N,len(codes))]
    Path('compress12.json').write_text(json.dumps(result,sort_keys=True)+'\n')
    for x in result:print({k:v for k,v in x.items() if not isinstance(v,list)})
