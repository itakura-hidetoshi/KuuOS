"""Generate one insertion or compose two learned insertions. No layer 15 during fit."""
from grammar_v15 import reach,split,get,union
from collections import Counter
from pathlib import Path
from hashlib import sha256
from itertools import product
import json,sys

def write(k,r):Path(k+'.json').write_text(json.dumps(r,sort_keys=True)+'\n')
def digest(k):return sha256(Path(k+'.json').read_bytes()).hexdigest()
def residual(k):
    return [(reach(a),reach(b)) for a,b,m in get(k)['held'] if int(m,16)&((1<<111)-1)==0]
def fit():
    z,m=get('bank12'),get('matrix14')
    tr=[int(t,16) for t in m['train']]
    pos={w for w,x in zip(m['q'],tr) if x and len(w)<16}
    failed=sorted({c+w for w in pos for c in '01'}-set(z['Q'])-set(m['q']))
    exclude=set(z['Q'])|set(get('extended14')['q'])|set(failed)
    rules=[(i,w) for i,w,_ in get('grammar15')['rules']]
    assert len(failed)==48 and len(rules)==34
    data=residual('horizon15')
    assert len(data)==273
    pools,results={},{}
    for depth in (1,2):
        pool={}
        applications=attempts=made=0
        for program in product(range(len(rules)),repeat=depth):
            for w in failed:
                attempts+=1
                v=w
                mid=[]
                for r in program:
                    i,p=rules[r]
                    applications+=1
                    if i>len(v):break
                    v=v[:i]+p+v[i:]
                    made+=len(v)
                    mid.append(v)
                else:
                    if v not in exclude and v not in pools.get(1,{}):
                        pool.setdefault(v,[w,list(program),mid[:-1]])
        pools[depth]=pool
        results[depth]=dict(rule_sequences=len(rules)**depth,attempts=attempts,
            applications=applications,symbols_generated=made,unique=len(pool))
    # Disjoint supports. Allocate round-robin by length. Choose the earliest
    # surviving derivations in V15 evidence order without inspecting labels.
    capacity=Counter(map(len,pools[1]))&Counter(map(len,pools[2]))
    quotas=Counter()
    while sum(quotas.values())<192:
        assert capacity
        for d in sorted(capacity):
            if sum(quotas.values())==192:break
            quotas[d]+=1
            capacity[d]-=1
        capacity=+capacity
    for depth,pool in pools.items():
        left=quotas.copy()
        paths=[]
        for v,(w,rs,mids) in pool.items():
            if left[len(v)]:
                paths.append([v,w,rs,mids])
                left[len(v)]-=1
        assert not +left
        mids=sorted({u for *_,us in paths for u in us})
        middle=[split(data,u) for u in mids]
        scores={v:split(data,v) for v,*_ in paths}
        rem=union(scores.values())
        chosen=[]
        while rem:
            w=min(scores,key=lambda v:(-(scores[v]&rem).bit_count(),len(v),v))
            rem&=~scores[w]
            chosen.append(w)
        assert len(scores)==192 and Counter(map(len,scores))==quotas
        results[depth].update(trials=len(scores),letters=sum(map(len,scores)),
            final_moves=2*len(data)*sum(map(len,scores)),productive=sum(bool(v) for v in scores.values()),
            hits=union(scores.values()).bit_count(),picked=chosen,programs=paths,
            intermediate_words=len(mids),intermediate_moves=2*len(data)*sum(map(len,mids)),
            intermediate_hits=union(middle).bit_count())
        print('LOCK',depth,{k:v for k,v in results[depth].items() if k!='programs'},flush=True)
    write('grammar16',dict(arms=results,quotas=dict(quotas),pairs=len(data),rules=digest('grammar15')))
def score():
    frozen=get('grammar16')
    data=residual('horizon16')
    scores={}
    for label,row in frozen['arms'].items():
        t=union(split(data,w) for w in row['picked'])
        scores[label]=[i for i in range(len(data)) if t>>i&1]
    print('HELD',len(data),{k:len(v) for k,v in scores.items()})
    write('edits16',dict(frozen=digest('grammar16'),residual=len(data),hits=scores))
if __name__=='__main__':
    if sys.argv[-1]=='score':score()
    else:fit()
