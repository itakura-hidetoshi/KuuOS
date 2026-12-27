"""Generate tests from the certified R85DE pair. Shortest depth requires separate side certificates."""
from pathlib import Path
import sys
exec(Path(__file__).with_name('r85cx_37.py').read_text().split('left=')[0])
a,b,w=Path(__file__).with_name("r85de_seed.txt").read_text().split()
assert len(w)==43
def separate(u,v,p):
    x,y=reach(u),reach(v)
    for bit in p:
        g=slow(x)
        assert g==slow(y)
        x,y=move(x,bit,g),move(y,bit,g)
    assert slow(x)!=slow(y)
def generate(u,v,p):
    while u and v:
        x,y=reach(u[:-1]),reach(v[:-1])
        g=slow(x)
        if g!=slow(y):return
        if g and u[-1]!=v[-1]:return
        bit=u[-1] if g else '0'
        assert (move(x,bit,g),move(y,bit,g))==(reach(u),reach(v))
        u,v,p=u[:-1],v[:-1],bit+p
        separate(u,v,p)
        yield u,v,p,('1' if bit=='0' else '0') if g else '-'
L=list(generate(a,b,w))
u,v,p,_=L[0]
assert len(p)==44 and p=='0'+w
rows=['depth,left,right,word']
for i in range(45):
    x,y,q=u+p[:i],v+p[:i],p[i:]
    separate(x,y,q)
    rows.append(f'{len(q)},{x},{y},{q}')
Path("seeds.csv").write_text('\n'.join(rows)+'\n')
Path("proposals.csv").write_text('left,right,test,side_to_check\n'+''.join(','.join(row)+'\n' for row in L))
print(json.dumps(dict(proposals=len(L),longest_test=len(L)+43,verified_path_count=len(rows)-1),sort_keys=True))
