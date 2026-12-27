"""Finite checks for K12. Reference uses tables and policy graph cycles."""
from itertools import product
from pathlib import Path
import hashlib, json, runpy, sys

def trials(ref):
    out={}
    bit=range(2)
    games=[]
    for a,b,p in product(range(7),repeat=3):
        z=sum([1,2,1,3,2,1])
        def fee(s,r,y):
            if ref:return z+((0,a),(b,0))[s][y]+abs(y-r)*p
            return z+(s!=y)*(b if s else a)+(y!=r)*p
        if ref:
            # Every simple cycle in a graph on two vertices is a loop or a 2-cycle.
            rates=[]
            for act in product(bit,repeat=4):
                edges=[(s,y,fee(s,r,y)) for s,r in product(bit,repeat=2) for y in [act[2*s+r]]]
                rates.append(max(c+d for x,y,c in edges for u,v,d in edges if x==v and y==u))
            rate=min(rates)
        else:rate=2*z+min(a+b,2*p)
        h0=min(a,rate-2*z)
        bias=[h0,rate-2*z-h0]
        value=[0,0]
        trace=[]
        for n in range(1,65):
            if ref:
                value=[max(min(fee(s,r,y)+value[y] for y in bit) for r in bit) for s in bit]
            else:
                value=[z+max(min(value[s]+p,value[1-s]+(b if s else a)),min(value[s],value[1-s]+(b if s else a)+p)) for s in bit]
            for s in bit:assert abs(2*value[s]-n*rate)<=max(bias)
            trace.append(value)
        games.append((rate,trace))
    out['games']=len(games)
    out['game_rows']=len(games)*128
    out['values']=hashlib.sha256(json.dumps(games).encode()).hexdigest()
    # Compare acceptance without sender age against replay over actual send indices.
    for mode in ['wrap','fresh','barrier']:
        false=hit=hold=0
        for t in range(512):
            valid=[]
            for i in range(t+1):
                if i==t and t%7==0:continue
                if mode=='barrier' and i+8<=t:continue
                if ref:ok=i==t or (mode=='wrap' and (t-i)%8==0)
                else:
                    tag=lambda j:j if mode=='fresh' else j%8
                    ok=tag(i)==tag(t)
                if ok:
                    false+=i!=t
                    hit+=i==t
                    valid.append(i)
            hold+=not valid
        out[mode]=[false,hit,hold]
    # All nonempty sets of 3-bit possible observations.
    active=strict=quiet=0
    for mask in range(1,256):
        pool=[x for x in range(8) if mask>>x&1]
        for x in pool:
            for q in range(3):
                residual=[y for y in pool if not (x^y)>>q&1]
                if ref:need={u for u in range(3) if len({y>>u&1 for y in residual})>1}
                else:need={u for y in residual for u in range(3) if (y^x)>>u&1}
                assert (not need)==(residual==[x])
                quiet+=not need
                for u in need:
                    nxt=[y for y in residual if not (x^y)>>u&1]
                    active+=1
                    strict+=x in nxt and len(nxt)<len(residual) and q!=u
    assert strict==active
    out['criteria']=[active,quiet]
    def reached(edges):
        seen={0}
        while True:
            more={v for u,v in edges if u in seen}-seen
            if not more:return seen
            seen.update(more)
    retired=set()
    for n in range(4096):
        lo={(0,n+1)}
        hi=lo|{(0,n+2)}
        need=reached(hi)-reached(lo) if not ref else {n+2}
        assert need=={n+2} and not retired&need and need<=reached({(0,n+2)})
        retired.update(need)
    out['retired']=len(retired)
    # Finite analogue only. Nonconstant sections on the C60 face adjacency graph.
    g=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))['graph'](ref)
    keys={(i,j) for i,S in enumerate(g) for j in S|{i}}
    cover=[{i}|S for i,S in enumerate(g)]
    joint=list(product(range(3),range(4)))
    codes={w:i for i,w in enumerate(joint)}
    pieces=[]
    for B in cover:
        pieces.append({(i,j):joint[(i+3*j)%12] for i,j in keys if i in B and j in B})
    glued={}
    for piece in pieces:
        for k,w in piece.items():assert glued.setdefault(k,w)==w
    assert keys==glued.keys()
    for w in joint:
        f=dict.fromkeys([None]+joint,codes[w])
        assert joint[f[None]]==w and f[None]==f[w]
    out['pair_keys']=len(glued)
    rejected=0
    for k in keys:
        overlaps=[P[k] for P in pieces if k in P]
        overlaps[0]=joint[(codes[overlaps[0]]+1)%12]
        rejected+=len(set(overlaps))>1 if ref else any(w!=overlaps[0] for w in overlaps)
    out['contradictions_rejected']=rejected
    out['section']=hashlib.sha256(str(sorted(glued.items())).encode()).hexdigest()
    # One swap, 4 tests. Difference mask represents separation of a past pair.
    lost=0
    checks=bytearray()
    for bank,w,q,d in product(range(16),range(4),range(4),range(16)):
        if ref:fail=(bank&d)==1<<w and not d>>q&1
        else:fail=bool(bank&d) and not (((bank&~(1<<w))|(1<<q))&d)
        lost+=fail
        checks.append(fail)
    out['losses_of_4096']=lost
    out['swap_digest']=hashlib.sha256(checks).hexdigest()
    return out

if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    print(json.dumps(trials(sys.argv[1]=='reference'),sort_keys=True))
