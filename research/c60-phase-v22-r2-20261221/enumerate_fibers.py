"""Independent finite check for C60 Phase v22. Run with Python 3."""
import itertools, json, collections
F=range(5)
pairs=list(itertools.product(F,repeat=2))
tables=[]
for f in itertools.product(F,repeat=5):
    if not all(f[f[x]*y%5]==f[x]*f[y]%5 for x,y in pairs):
        continue
    add=all(f[(x+y)%5]==(f[x]+f[y])%5 for x,y in pairs)
    tables.append(dict(values=f,both=add))
def mul(f,x,y):
    return f[x]*y%5
for t in tables:
    f=t['values']
    for x,y,z in itertools.product(F,repeat=3):
        assert mul(f,mul(f,x,y),z)==mul(f,x,mul(f,y,z))
        assert mul(f,x,(y+z)%5)==(mul(f,x,y)+mul(f,x,z))%5
    assert t['both']==all(f[x]==f[1]*x%5 for x in F)
assert len(tables)==29 and sum(t['both'] for t in tables)==5
print(json.dumps(tables,indent=2))
