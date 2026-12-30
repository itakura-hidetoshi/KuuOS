"""Only layers through 14 inform the plan. Count output slots and stored suffix nodes separately."""
from reduce_v14 import a,b,q,bits,union
from pathlib import Path
from itertools import product
from hashlib import sha256
import json

def get(k):return json.loads(Path(k+'.json').read_bytes())
def save(k,y):Path(k+'.json').write_text(json.dumps(y,sort_keys=True)+'\n')
def support(cols):
    return [sum(1<<i for i,v in enumerate(cols) if v>>j&1) for j in bits(union(cols))]
def mini(rows):
    e=set(rows)-{0}
    return {x for x in e if not any(y&x==y and y!=x for y in e)}
def mask(ids):return sum(1<<i for i in ids)
def freeze():
    old=support([x|(y<<363) for x,y in zip(a,b)])
    dev=[int(v,16)&((1<<111)-1) for _,_,v in get('horizon15')['held']]
    rows=old+[x for x in dev if x]
    seed=set(get('protect15')['batch']['choices'])
    lost=[j for j,v in enumerate(dev) if v and not v&mask(seed)]
    assert lost==get('transfer15')['scores']['batch']['lost']
    edges=sorted(mini(rows))
    fresh=sorted(set(edges)-mini(old))
    guards=sorted({dev[i] for i in lost})
    assert set(guards)<=set(fresh)
    cert=[]
    for e in fresh:
        witness=mask(range(111))^e
        assert not witness&e and all(witness&t for t in old+fresh if e!=t)
        cert.append([list(bits(e)),dev.index(e),hex(witness)])
    assert len(edges)==67 and sum(x.bit_count() for x in edges)==union(edges).bit_count()
    assert all(any(x&t==x for x in edges) for t in rows)
    fixed=set(get('bank12')['Q'])
    def nodes(w):
        t=set()
        while w not in fixed:
            t.add(w)
            w=w[1:]
        return t
    use=list(map(nodes,q))
    def paid(ids):return set().union(*(use[i] for i in ids))
    pool=paid(seed)
    def size(w):return len(w),sum(map(len,w))
    def counts(ids):
        w=paid(ids)
        return (len(ids),*size(w),*size(w-pool),len(ids-seed),len(seed-ids))
    # Edges disjoint. Any feasible plan contains a transversal. Enlarging it
    # never decreases output count, node cost, or new acquisition cost.
    def frontier(locked):
        rem=[e for e in edges if not (e&mask(locked))]
        table={}
        tested=0
        for ids in product(*(bits(e) for e in rem)):
            x=set(ids)|locked
            assert all(t&mask(x) for t in edges)
            tested+=1
            # At a stored-node cap, minimize new nodes, then reacquired
            # symbols, then total symbols and finally changed output count.
            n,k,c,r,h,p,d=counts(x)
            score=(r,h,c,p,sorted(x))
            if k not in table or score<table[k]:table[k]=score
        out=[]
        best=None
        for cap,(r,h,c,p,x) in sorted(table.items()):
            if best is None or (r,h)<best:
                best=(r,h)
                assert all(v&mask(x) for v in rows)
                # Free unneeded nodes first. Install by increasing length.
                new=paid(x)-pool
                ready=pool&paid(x)
                path=[]
                for w in sorted(new,key=lambda w:(len(w),w)):
                    assert w[1:] in ready|fixed
                    ready.add(w)
                    path.append(w)
                assert ready==paid(x) and len(ready)==cap
                out.append(dict(slots=len(x),nodes=cap,symbols=c,reload=r,
                    reload_symbols=h,new_outputs=p,ids=x,acquire=path,
                    drop=sorted(seed-set(x)),last_reload=len(path)))
        return dict(tried=tested,frontier=out)
    r=dict(old=len(old),dev=sum(bool(x) for x in dev),seed=sorted(seed),origin=counts(seed),
        lost=lost,guards=[list(bits(x)) for x in guards],fresh=cert,edges=[list(bits(x)) for x in edges],
        locked=frontier(seed),replace=frontier(set()))
    save('protect16',r)
    for k in ('locked','replace'):
        print(k,r[k]['tried'],[(x['slots'],x['nodes'],x['reload']) for x in r[k]['frontier']])
def transfer():
    r=get('protect16')
    held=[int(v,16) for _,_,v in get('horizon16')['held']]
    def score(ids):
        m=mask(ids)
        return [i for i,v in enumerate(held) if v and not m&v]
    arms=dict(old=r['seed'],full=list(range(111)))
    for key in ('locked','replace'):
        for row in r[key]['frontier']:arms[key+str(row['nodes'])]=row['ids']
    hit=sum(bool(x) for x in held)
    losses={k:score(v) for k,v in arms.items()}
    scores={k:hit-len(v) for k,v in losses.items()}
    print('HOLDOUT',len(held),scores)
    save('transfer16',dict(held=len(held),scores=scores,losses=losses,
        freeze=sha256(Path('protect16.json').read_bytes()).hexdigest()))
if __name__=='__main__':
    import sys
    if sys.argv[-1]=='score':transfer()
    else:freeze()
