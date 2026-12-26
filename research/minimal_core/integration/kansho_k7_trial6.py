"""K7 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

from functools import lru_cache
from itertools import combinations

# One request can be served by transient read (4) or acquired (9);
# keeping each item costs 1 per tick and eviction costs 1.
def transitions(old,q,ref):
    if ref:
        options=sorted(old|{q})
        for n in range(min(len(options),2)+1):
            for a in combinations(options,n):
                new=frozenset(a)
                fee=sum(1 for x in old if x not in new)+len(new)
                if q not in old:fee+=9 if q in new else 4
                yield new,fee
    else:
        a=list(old)
        for mask in range(1<<len(a)):
            left=frozenset(x for i,x in enumerate(a) if mask>>i&1)
            yield left,len(old)+(0 if q in old else 4)
            if q not in old and len(left)<2:yield left|{q},len(old)+10

def optimum(seq,ref):
    if ref:
        @lru_cache(None)
        def solve(i,old):
            if i==len(seq):return 0
            return min(fee+solve(i+1,new) for new,fee in transitions(old,seq[i],True))
        return solve(0,frozenset())
    states={frozenset():0}
    for q in seq:
        nxt={}
        for old,cost in states.items():
            for new,fee in transitions(old,q,False):nxt[new]=min(nxt.get(new,10**9),cost+fee)
        states=nxt
    return min(states.values())

def online(q,history,old,mode,ref):
    if mode=='lru':
        new=frozenset(list(dict.fromkeys([q]+history[::-1]))[:2])
    else:
        # Maximize estimated next-window savings from past observations only.
        counts=Counter(history[-7:]+[q])
        def estimate(p):
            a,cost=p
            return cost+sum(7-4*counts[x] for x in a),len(a),sorted(a)
        new=min(transitions(old,q,ref),key=estimate)[0]
    return new,dict(transitions(old,q,ref))[new]

def run(ref):
    g=k['graph'](ref);digest=hashlib.sha256();z=Counter()
    for r in range(32):
        paths=k['k']['circuits'](g,r)
        for seed in range(8):
            hist=[];bank={a:frozenset() for a in ('lru','past')};ever={a:set() for a in bank};bill=Counter()
            for j in range(12):
                groups=k['batch'](paths,r,8800+seed,j,j>=6,ref)
                for pair in k['pairs'](groups,seed,j):
                    if not pair:continue
                    q=k['new_test'](*pair,ref)
                    if not q:continue
                    for arm,old in bank.items():
                        new,fee=online(q,hist,old,arm,ref)
                        require(len(new)<=2 and new<=old|{q})
                        bill[arm]+=fee
                        z[arm+'Hit']+=q in old
                        z[arm+'Retained']+=len(new&old)
                        z[arm+'Dropped']+=len(old-new)
                        z[arm+'Acquired']+=len(new-old)
                        z[arm+'Again']+=len((new-old)&ever[arm])
                        ever[arm].update(new);bank[arm]=new
                        digest.update(repr((arm,sorted(new),fee)).encode())
                    hist.append(q)
            opt=optimum(hist,ref)
            require(opt<=min(bill['lru'],bill['past'],4*len(hist)))
            z['opt']+=opt;z['rent']+=4*len(hist);z['demand']+=len(hist)
            z.update(bill);z['beatsRent']+=bill['past']<4*len(hist)
            z['beatsLRU']+=bill['past']<bill['lru']
            z['runs']+=1
    return dict(stats=z,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
