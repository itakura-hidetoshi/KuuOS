"""Same trial, pair, and bit budgets. Learn edits before accessing layer 14."""
from ladder_v10 import reach,move,exact
from functools import lru_cache
from collections import Counter, defaultdict
from itertools import product
from pathlib import Path
from hashlib import sha256
import json

def get(n):return json.loads(Path(n+'.json').read_text())
def union(xs):
    u=0
    for x in xs:u|=x
    return u

@lru_cache(160000)
def gate(x):return exact(x)
def read(x,w):
    for b in w:x=move(x,b,gate(x))
    return gate(x)
def split(pairs,w):
    return sum(1<<j for j,(x,y) in enumerate(pairs) if read(x,w)!=read(y,w))
def unique(words,exclude):
    seen=set(exclude)
    for w in words:
        if w not in seen:
            seen.add(w)
            yield w

def freeze():
    z,m,s=get('bank12'),get('matrix14'),get('short13')
    old=set(z['Q'])|set(m['q'])
    tr=[int(t,16) for t in m['train']]
    pos={w:x for w,x in zip(m['q'],tr) if x and len(w)<16}
    failed=sorted({c+w for w in pos for c in '01'}-old)
    bank=list(map(reach,z['names']))
    train=[(bank[i],bank[j]) for k,(i,j,*_) in enumerate(s['train']) if not union(tr)>>k&1]
    assert len(failed)==48 and len(train)==273
    assert all(not split(train,w) for w in failed)
    # Infer a reusable rewrite from two past productive programs.
    # The insert position and string are both learned. Count only new hits.
    evidence=defaultdict(list)
    for u,x in pos.items():
        for v,y in pos.items():
            d=len(v)-len(u)
            if 1<=d<=3 and y&~x:
                for i in range(len(u)+1):
                    if v[:i]+v[i+d:]==u:
                        evidence[i,v[i:i+d]].append([u,v,(y&~x).bit_count()])
    rules=sorted(evidence,key=lambda k:(-sum(r[2] for r in evidence[k]),-len(evidence[k]),k))
    def edits():
        for i,p in rules:
            for w in failed:
                if i<=len(w):yield w[:i]+p+w[i:]
    def prefix():
        for d in [1,2,3]:
            for p in product('01',repeat=d):
                for w in failed:yield ''.join(p)+w
    from itertools import islice
    fixed=list(islice(unique(prefix(),old|set(failed)),192))
    lengths=list(map(len,fixed))
    target=sum(lengths)
    # Match every length on discard. On retention, spend the same remaining
    # move budget on restarts after the 48 paid retries.
    def restart(schedule):
        seen=old.copy()
        for d in schedule:
            for i in range(1<<d):
                w=format(i,'0'+str(d)+'b')
                if w not in seen and not any(w.endswith(v) for v in failed):
                    seen.add(w)
                    yield w
                    break
            else:raise ValueError('no unused word')
    n=192-len(failed)
    d,r=divmod(target-sum(map(len,failed)),n)
    retained=failed+list(restart([d+1]*r+[d]*(n-r)))
    # Preserve empirical rule order subject to the exact per-length quotas.
    quotas=Counter(lengths)
    learned=[]
    for w in unique(edits(),old|set(failed)):
        if quotas[len(w)]:
            learned.append(w)
            quotas[len(w)]-=1
    assert not +quotas,quotas
    arms={'discard':list(restart(lengths)),'retain':retained,'fixed':fixed,'learned':learned}
    results={}
    for name,words in arms.items():
        assert len(set(words))==192 and max(map(len,words))<=17
        assert sum(map(len,words))==target
        scores={w:split(train,w) for w in words}
        hits=union(scores.values())
        rem=hits
        picked=[]
        while rem:
            w=min(scores,key=lambda u:(-(scores[u]&rem).bit_count(),len(u),u))
            rem&=~scores[w]
            picked.append(w)
        results[name]=dict(trials=len(words),symbols=sum(map(len,words)),train=hits.bit_count(),
            trialsDigest=sha256(json.dumps(words).encode()).hexdigest(),picked=picked,
            productive=sum(bool(v) for v in scores.values()))
        print('LOCK',name,results[name],flush=True)
    r=dict(inputs=len(failed),training=len(train),primitive_added=0,
           rules=[[i,p,evidence[i,p]] for i,p in rules],arms=results)
    Path('grammar15.json').write_text(json.dumps(r,sort_keys=True)+'\n')

def score():
    r=get('grammar15')
    test=get('horizon15')['held']
    z=get('extended14')
    opt=get('protect15')
    words=z['q']
    raw=[int(row[2],16) for row in test]
    def hits(ids):
        mask=sum(1<<i for i in ids)
        return {k for k,v in enumerate(raw) if v&mask}
    ref=hits(range(111))
    counts={}
    for key,ids in [('initial',opt['seed']),('batch',opt['batch']['choices']),
                    ('shared',get('reduce14')['posthoc'][-1]['indices']),('full',range(111))]:
        a=hits(ids)
        counts[key]=dict(hit=len(a),lost=sorted(ref-a))
    base=hits(range(88))
    todo=[i for i in range(len(test)) if i not in base]
    pairs=[(reach(test[i][0]),reach(test[i][1])) for i in todo]
    for arm,row in r['arms'].items():
        bits=union(split(pairs,w) for w in row['picked'])
        counts[arm]=dict(extra=bits.bit_count(),total=len(base)+bits.bit_count(),
                         new=[i for j,i in enumerate(todo) if bits>>j&1])
    out=dict(held=len(test),baseline=len(base),scores=counts,
             frozen=sha256(Path('grammar15.json').read_bytes()).hexdigest())
    print('HELD',len(test),len(base),{k:v.get('total',v.get('hit')) for k,v in counts.items()})
    Path('transfer15.json').write_text(json.dumps(out,sort_keys=True)+'\n')

if __name__=='__main__':
    import sys
    if len(sys.argv)>4 and sys.argv[4]=='score':score()
    else:freeze()
