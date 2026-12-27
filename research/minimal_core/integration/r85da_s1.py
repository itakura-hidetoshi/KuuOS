from itertools import permutations,product
import json,sys
def step(x,word):
    for b in word:x=((1,0,2) if b=='A' else (0,2,1))[x]
    return x
def read(a,b,x,z):
    if sys.argv[1]=='sandbox':
        return z==b if x==a else (z!=a if x==b else z==a)
    # Complete the orientation cycle using the unused symbol
    c=({0,1,2}-{a,b}).pop()
    return {a:b,b:c,c:a}[x]==z
frames=list(permutations(range(3)))
good=stale=recovered=n=0
for f,g,p,x,w in product(frames,frames,range(3),range(3),('ABAB','BABA')):
    a,b=f[p],f[step(p,'ABAB')]
    z=step(x,w)
    good+=read(a,b,f[x],f[z])==(w=='ABAB')
    stale+=read(a,b,g[x],g[z])==(w=='ABAB')
    recovered+=read(g[p],g[step(p,'ABAB')],g[x],g[z])==(w=='ABAB')
    n+=1
assert good==recovered==n==648 and stale==324
print(json.dumps(dict(stable=good,stale=stale,relearned=recovered,n=n)))
