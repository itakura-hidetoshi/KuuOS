"""Reuse the exact V12 antichain. Optimize additions by exhaustive branching."""
from compress_v12 import codes, Q,bits
import json
from pathlib import Path
old,new=json.loads(Path('compress12.json').read_text())
mask=lambda ids:sum(1<<j for j in ids)
a=mask(old['chosen'])
forced=mask([j for j,_ in new['required']])|(1<<Q.index(''))
es=[codes[i]^codes[j] for i,j in new['constraints']]
assert forced.bit_count()==new['forced']
m=mask(new['chosen'])
assert m.bit_count()==new['opt'] and all(m&e for e in es)
def opt(limit):
    best=m
    nodes=0
    def visit(rest,c):
        nonlocal nodes,best
        nodes+=1
        if (c&~a).bit_count()>=(best&~a).bit_count() or c.bit_count()>limit:return
        if not rest:
            best=c
            return
        pack=seen=extra=0
        for r in rest:
            if not r:return
            if not r&seen:
                seen|=r
                pack+=1
                extra+=int(not r&a)
        if pack+c.bit_count()>limit or extra+(c&~a).bit_count()>=(best&~a).bit_count():return
        e=min(rest,key=lambda x:(bool(x&a),x.bit_count()))
        b=max(bits(e),key=lambda t:(bool(t&a),sum(bool(t&r) for r in rest)))
        visit([r for r in rest if not r&b],c|b)
        visit([r&~b for r in rest],c)
    order=json.loads(Path('hints12.json').read_text())[str(len(codes))][1]
    visit([es[i] for i in order]+[e for i,e in enumerate(es) if i not in order],forced)
    assert len({v&best for v in codes})==len(set(codes))
    return dict(nodes=nodes,limit=limit,added=(best&~a).bit_count(),lost=(a&~best).bit_count(),
                chosen=[b.bit_length()-1 for b in bits(best)])
if __name__=='__main__':
    for lim in (290,428):
        r=opt(lim)
        print(lim,r['nodes'],r['added'],r['lost'],flush=True)
        Path('update'+str(lim)+'.json').write_text(json.dumps(r,sort_keys=True)+'\n')
