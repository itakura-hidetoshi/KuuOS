"""Finite controls: observer grammar and candidate equalizers. No authority."""
import itertools,sys,json
from collections import Counter
ref=sys.argv[1]=='reference'
def maps(n,m):
    return itertools.product(range(m),repeat=n)
def comp(f,g):
    return tuple(g[x] for x in f)
def split(e,k):
    if ref:
        return any(comp(p,q)==e and comp(q,p)==tuple(range(k))
            for p in maps(3,k) for q in maps(k,3))
    image=sorted(set(e))
    if len(image)!=k:return False
    p=tuple(image.index(x) for x in e)
    assert comp(p,image)==e and comp(image,p)==tuple(range(k))
    return True
stats=Counter()
for e in maps(3,3):
    if comp(e,e)!=e:continue
    stats['projectors']+=1
    ranks=[n for n in (1,2,3) if split(e,n)]
    assert ranks==[sum(x==y for x,y in enumerate(e))]
    stats['rank'+str(ranks[0])]+=1
    if ranks==[2]:stats['lost_without_two']+=1
for n in (1,2,3):
    for i in maps(n,3):
        for r in maps(3,n):
            back=comp(i,r)
            seen=all(back[x]==x for x in range(n))
            assert seen==(back==tuple(range(n)))
            stats['pairs']+=1
            stats['retracts']+=seen
            stats['false_if_single']+=not seen and back[0]==0
            if seen:assert split(comp(r,i),n)
def reduceWord(s):
    if ref:
        while True:
            p=s
            for c in 'AaBb':s=s.replace(c+c.swapcase(),'')
            if p==s:return s
    stack=[]
    for x in s:
        if stack and stack[-1]==x.swapcase():stack.pop()
        else:stack.append(x)
    return ''.join(stack)
def parse(t):
    if isinstance(t,str):return dict(atom='A',jump='B',refl='')[t]
    if t[0]=='inv':return parse(t[1])[::-1].swapcase()
    return parse(t[1])+parse(t[2])
def perm(w,x):
    for b in w:x=((1,0,2) if b.upper()=='A' else (0,2,1))[x]
    return x
# One selected 15-cell comparison pair. Higher fibers use the same constructors.
around=('mul',('mul','jump','atom'),('inv','jump'))
l,r=parse(('mul','atom',around)),parse(('mul',around,'atom'))
assert (l,r)==('ABAb','BAbA')
words=['']+[''.join(s) for m in (1,2,3) for s in itertools.product('AaBb',repeat=m)]
for p,q in itertools.product(words,repeat=2):
    a,b=p+l+q,p+r+q
    assert reduceWord(a)!=reduceWord(b)
    assert all(perm(a,x)!=perm(b,x) for x in range(3))
    assert all(a.count(t)-a.count(t.upper())==b.count(t)-b.count(t.upper()) for t in 'ab')
    assert reduceWord(a.replace('A','').replace('a',''))==reduceWord(b.replace('A','').replace('a',''))
    stats['context_pairs']+=1
assert stats['false_if_single']>0 and stats['lost_without_two']>0
print(json.dumps(dict(controls=stats),sort_keys=True))
