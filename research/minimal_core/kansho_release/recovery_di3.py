"""観照. Offline replay only. An extra read never replaces a stored witness."""
import json
from itertools import product
from random import Random
from .language_trial import fit, stream, targets, Observer, Language
from .language import count

def recover(xs, available, high, reverse):
    """Bounded erasures. Keep no guess if two completions survive."""
    missing = [i for i, v in enumerate(xs) if v is None]
    if len(missing) > 2:
        return None
    vals = list(range(high+1))
    if reverse:
        vals.reverse()
    known = [(i, a - sum((k+1)**i * v for k,v in enumerate(xs) if v is not None))
             for i,a in enumerate(available) if a is not None]
    out = None
    for row in product(vals, repeat=len(missing)):
        if all(sum((k+1)**i * v for k,v in zip(missing,row)) == a for i,a in known):
            if out is not None:
                return None
            out = list(xs)
            for k,v in zip(missing,row):
                out[k] = v
    return out

def synth(pairs, mode):
    # Learn a binary decision table on observed counts by extending a cut.
    # Unseen counts stay unresolved.
    domain = sorted({x for pair in pairs for x in pair})
    if not domain:
        return ()
    if mode == "ordered":
        return max((tuple(x for x in domain if x>=k) for k in domain),
                   key=lambda c: sum((x in c)!=(y in c) for x,y in pairs))
    chosen = set()
    done = set()
    for x in sorted(domain,key=lambda a:-sum(a in p for p in pairs)):
        seen = [v for u,v in pairs if u==x and v in done]+[u for u,v in pairs if v==x and u in done]
        if 2*sum(a in chosen for a in seen)<len(seen):
            chosen.add(x)
        done.add(x)
    return tuple(sorted(chosen))

def counts(term, pair, rev):
    def read(side):
        if not rev:
            return count([w for w in side if len(w)==term.width],term.code[0].column,term.code[1:])
        live={tuple(w[p.column] for p in term.code) for w in side if len(w)==term.width}
        for op in reversed(term.code[1:]):
            live={k for k in {w[:-1] for w in live} if sum(w[:-1]==k for w in live)>=op.minimum}
        return len(live)
    return tuple(read(side) for side in pair)

def trial(seed, rev):
    warm=list(stream(10000+seed,"C60",16,rev))
    p,_=Observer().review(warm[:128],"exact")
    old,_=p.review(warm[128:])
    base,_=fit(Language(old),40000+seed,"C60",3,12,"di")
    rng=Random(seed)
    totals=dict(blocks=0,recovered=0,held=0,negative=0,nonmonotone=0,terms=len(base.terms))
    rows=[]
    for i,env in enumerate(targets):
        key=i*1000+seed
        train=list(stream(20000+key,env,4,rev))
        tests=list(stream(30000+key,env,16,rev))
        models=[]
        for term in base.terms:
            data=[counts(term,pair,rev) for pair in train if pair and not base.witnesses(pair)]
            data=[p for p in data if p[0]!=p[1]]
            flat=[x for p in data for x in p]
            if not flat:
                continue
            top=max(flat)
            restored=[]
            for j in range(0,len(flat),16):
                block=flat[j:j+16]
                sums=[sum((k+1)**d*x for k,x in enumerate(block)) for d in range(3)]
                damaged=block.copy()
                for k in rng.sample(range(len(block)),2):
                    damaged[k]=None
                totals["blocks"]+=1
                sums[rng.randrange(3)]=None
                recovered=recover(damaged,sums,top,rev)
                assert recovered==block
                totals["recovered"]+=1
                restored.extend(recovered)
                # Deliberately destroy all checks. Require ambiguity.
                assert recover(damaged,[None]*3,top,rev) is None
                totals["negative"]+=1
                # One surviving checksum, possibly unique at the boundary.
                slot=next(d for d,x in enumerate(sums) if x is not None)
                weak=recover(damaged,[v if d==slot else None for d,v in enumerate(sums)],top,rev)
                assert weak is None or weak==block
                totals["held"]+=weak is None
            healed=list(zip(restored[::2],restored[1::2]))
            table=synth(data,"cut")
            assert table==synth(healed,"cut")
            domain=set(flat)
            bits=[int(x in table) for x in sorted(domain)]
            totals["nonmonotone"]+=sum(a!=b for a,b in zip(bits,bits[1:]))>1
            models.append((term,domain,synth(data,"ordered"),table))
        hit=[0,0,0,0]
        for pair in tests:
            if not pair:
                continue
            oldhit=bool(base.witnesses(pair))
            got=[oldhit]*4
            for term,domain,ordered,table in models:
                x,y=counts(term,pair,rev)
                if {x,y}<=domain:
                    got[1]|=(x in ordered)!=(y in ordered)
                    got[2]|=(x in table)!=(y in table)
                    got[3]|=x!=y
            assert not any(got) or pair[0]!=pair[1]
            hit=[a+b for a,b in zip(hit,got)]
        rows.append([env,len(tests),len(models),hit])
    return seed,totals,rows

if __name__=="__main__":
    import sys
    print(json.dumps([trial(i,sys.argv[1]=="independent") for i in range(512,520)],sort_keys=True))
