"""Finite factor, information boundary and corruption controls for R85K."""
import sys,hashlib,json,copy
from fractions import Fraction as F
from pathlib import Path
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here))
from r85k_run import world,Filters,S,need
import r85id_mixture as D
from r85k_independent import check_block

q=D.factors()
checks=0
for n in range(17):
    for yes in range(n+1):
        weights=(5**yes*3**(n-yes),4**n,3**yes*5**(n-yes))
        for i in range(3):
            for x in [-1,1]:
                f=Filters()
                f.shared=weights
                p=f.forecast(i,x)[1]
                w=D.branch(D.initial(weights),q['X',i],x)
                for j in range(3):
                    need(D.predict(w,q['Y',j])==(F(*p) if i==j else F(1,2)))
                    checks+=1
                for y in (-1,1):
                    z=copy.deepcopy(f)
                    z.observe(y)
                    post=D.models(D.branch(w,q['Y',i],y))
                    need(all(a*sum(post)==b*sum(z.shared) for a,b in zip(z.shared,post)))
                    checks+=1
need(checks==4590)
def reject(fn):
    try:fn()
    except ValueError:return
    raise ValueError('accepted')
reject(lambda:Filters().observe(1))
f=Filters()
f.forecast(2,-1)
reject(lambda:f.forecast(0,1))
raws=[hashlib.sha256(f'R85K/v1/{S}/0/{t}'.encode()).digest() for t in range(60)]
a,b=Filters(),Filters()
for t,raw in enumerate(raws):
    i,x,labels=world(raw,(1,0,-1),t)
    alt=bytearray(raw)
    for j in range(6):
        if j!=2*i:alt[6+j]=3 if labels[j]==int((raw[j//2]&3)<2) else 0
    ii,xx,other=world(alt,(1,0,-1),t)
    need((i,x,labels[2*i])==(ii,xx,other[2*i]) and sum(u!=v for u,v in zip(labels,other))==5)
    need(a.forecast(i,x)==b.forecast(ii,xx))
    a.observe(2*labels[2*i]-1)
    b.observe(2*other[2*i]-1)
    need(vars(a)==vars(b))
with (Path(sys.argv[1])/'blocks.jsonl').open() as file:
    record=json.loads(file.readline())[0]
check_block(0,0,raws,record)
for j in range(4):
    for k in range(5):
        bad=copy.deepcopy(record)
        bad[1][j][k]+=.001
        reject(lambda:check_block(0,0,raws,bad))
reject(lambda:check_block(0,0,raws,['0'*64,record[1]]))
reject(lambda:check_block(0,0,raws[::-1],record))
print('factor checks 4590, hidden label flips 300, order violations 2, evidence mutations 22')
