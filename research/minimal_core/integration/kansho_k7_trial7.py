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
    g=k['graph'](ref);z=Counter();digest=hashlib.sha256()
    for r in range(32):
        paths=k['k']['circuits'](g,r)
        for seed in range(8):
            old=frozenset();past=frozenset();history=[];cost=0;plain=0
            for j in range(12):
                groups=k['batch'](paths,r,9900+seed,j,j>=6,ref)
                for pair in k['pairs'](groups,seed,j):
                    if not pair:continue
                    q=k['new_test'](*pair,ref)
                    if not q:continue
                    past,v=online(q,history,past,'past',ref);plain+=v
                    new,fee=online(q,history,old,'past',ref)
                    if cost+fee+len(new)>4*(len(history)+1)+7:
                        z['veto']+=1
                        new=frozenset()
                        fee=dict(transitions(old,q,ref))[new]
                    cost+=fee;history.append(q);old=new
                    require(cost+len(old)<=4*len(history)+7)
                    digest.update(repr((cost,sorted(old))).encode())
            opt=optimum(history,ref);rent=4*len(history)
            require(opt<=min(plain,cost,rent))
            z['oracle']+=opt;z['past']+=plain;z['rent']+=rent;z['guarded']+=cost
            z['better']+=cost<rent;z['tied']+=cost==rent
            z['worstOver']=max(z['worstOver'],cost-rent)
            z['plainWorst']=max(z['plainWorst'],plain-rent)
    return dict(stats=z,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
