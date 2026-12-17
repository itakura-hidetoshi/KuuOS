"""Offline recomputation with unabridged port comparisons and product likelihoods."""
from fractions import Fraction as F
from functools import cache
from math import prod
from hashlib import sha256,shake_256
import sys,json

@cache
def bayes(events):
    weights=[prod(k if match else 4-k for match in events) for k in (1,2,3)]
    return F(sum(i*w for i,w in enumerate(weights,1)),4*sum(weights))

@cache
def loss(p,y):
    return round(10**12*(p-y)**2)

def inputs(env,i):
    raw=shake_256(b'R85W-v1-%d'%i).digest(384)
    table=[]
    for t in range(48):
        common=env in ['common','mixed','shock','anti'] or (env=='release' and t in range(16,32))
        x=[raw[8*t+(0 if common else j)]%2 for j in range(4)]
        row=[]
        for j in range(4):
            a,b=x[(j+3)%4],x[(j+1)%4]
            truth=a
            if env=='null':truth=x[j]
            if env=='split' and j in (0,2) and t>=24:truth=b
            if env=='release' and t>=32:truth=b
            if env=='anti' or env=='mixed' and j in (1,3) or env=='shock' and 24<=t<32:
                truth=1-truth
            y=1-truth if not raw[8*t+4+j]%4 else truth
            row.append((a,b,y,int(a==y),int(b==y)))
        table.append(row)
    return table

def audit(env,rows,seed):
    data=inputs(env,seed)
    hist=sha256()
    last=[0]*4
    end=[]
    for t,cells in enumerate(data):
        win=data[max(0,t-8):t]
        if t==40:end.append(win)
        pooled=tuple(u for row in win for a,b,y,u,v in row if u==v)
        r=rows[t//8]
        for j,(a,b,y,_,_) in enumerate(cells):
            past=[row[j] for row in win]
            left=sum(c[3] for c in past)
            right=sum(c[4] for c in past)
            g=-1 if left>right else 1 if left<right else 0
            if last[j]*g<0:r[8]+=1
            if last[j]==0 and g:r[6]+=1
            if last[j] and not g:r[7]+=1
            last[j]=g
            p=F(1+2*(a if g==-1 else b),4) if g else F(1,2)
            ps=[p]*4
            if a==b:r[9]+=2
            if not g:
                if a!=b:r[5]+=1
                else:
                    r[4]+=1
                    local=tuple(u for _,_,_,u,v in past if u==v)
                    ps[1:]=[s if a else 1-s for s in (F(3,4),bayes(local),bayes(pooled))]
            line=[g]
            for k,prob in enumerate(ps):
                r[k]+=loss(prob,y)
                line.extend([prob.numerator,prob.denominator])
            hist.update(str(line).encode())
            if t>=40:end.append(line)
    return hist.digest(),end

observed=json.load(open(sys.argv[1]))
for e in ['common','shock','anti','mixed','stable','split','null','release']:
    rows=[[0]*10 for _ in range(6)]
    h=sha256()
    if e=='common':refs=[]
    for i in range(256):
        digest,end=audit(e,rows,i)
        h.update(digest)
        if e=='common':refs.append(end)
        if e=='shock' and end!=refs[i]:raise ValueError('recovery')
    if observed.pop(e)!=[rows,h.hexdigest()]:raise ValueError(e)
    print(e,h.hexdigest())
if observed:raise ValueError('unexpected')
