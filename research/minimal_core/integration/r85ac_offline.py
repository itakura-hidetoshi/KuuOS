"""Independent bitset matching and masked-window forecast replay."""
import sys,json
from pathlib import Path
from hashlib import shake_256,sha256
sys.path.insert(0,str(Path(__file__).resolve().parent))
# Pure helpers from R85Z offline, blob 70bdcd7040a329b9a94862fb86cb02a9830ce9d9
from fractions import Fraction as Q
from functools import cache
from math import prod
import json,sys

@cache
def probability(g,l,r,hits):
    if g:
        bit=l if g<0 else r
        return Q(1,2) if bit is None else Q(1+2*bit,4)
    if l is None or r is None or l!=r:return Q(1,2)
    w=[prod(p if b else 4-p for b in hits) for p in range(1,4)]
    q=sum(j*v for j,v in enumerate(w,1))/Q(4*sum(w))
    return q if l else 1-q

@cache
def loss(p,y):return round((p-y)**2*10**12)

# Offline verification. Exhaustive lookup of all partially disclosed triples.
from itertools import product
lookup={}
for r in product((None,0,1),repeat=3):
    choices=[v for v in (0,1) if sum(z==v for z in r)>1]
    lookup[r]=choices[0] if choices else None

def faults(e,t):
    if t<24 or t>=32 and e!='persistent':return ''
    if e=='rotate':return 'ABC'[t%3]
    if e in ('persistent','missing'):return 'A'
    return e if e in ('A','B','C','AB','ABC') else ''

def verify(e,data):
    for a in 'KPHVDQM':
        totals=[[0]*15 for _ in range(6)]
        z=[0]*5
        digest=sha256()
        if a=='K':refs=[]
        for seed in range(64):
            raw=shake_256(b'R85AC-v1-%d'%seed).digest(512)
            path=[[] for _ in range(64)]
            costs=[0]*64
            for i in range(4):
                memory=[];states=[(-1,-1,0)]*2
                decisions=[]
                for t in range(64):
                    if t==32:z[3]+=sum(q[0]!=-1 for q in states)
                    v=totals[(t-16)//8] if t>=16 else [0]*15
                    prior=[r for r in memory[-8:] if None not in r]
                    delta=sum((l==y)-(r==y) for l,r,y in prior)
                    g=int(delta<0)-int(delta>0)
                    mask=3 if abs(delta)<2 or t%4==3 else 1 if g==-1 else 2
                    incoming=[None,None]
                    calls=[]
                    bad=faults(e,t)
                    audit=t%4==3
                    for j in range(2):
                        if not (mask>>j&1):continue
                        v[3]+=1
                        expected=raw[t*8+(i+2*j+3)%4]&1
                        reports=[expected^int(name in bad) for name in 'ABC']
                        if e=='missing' and t in range(24,32):reports[2]=None
                        q,prev,passed=states[j]
                        guard=a in ('Q','M')
                        if a=='K':
                            incoming[j]=expected
                            continue
                        if a=='P':request=[0]
                        elif a=='H':request=[0,1]
                        elif q>=0:request=[k for k in range(3) if audit or k!=q]
                        elif a=='V' or (guard and audit) or reports[0]!=reports[1]:request=[0,1,2]
                        else:request=[0,1]
                        calls.extend((j,k) for k in request)
                        inputs=tuple(reports[k] if k in request and k!=q else None for k in range(3))
                        accepted=reports[0] if a=='P' else lookup[inputs]
                        if e=='voter' and 24<=t<32 and a in 'VDQM' and accepted!=None:
                            if guard:
                                accepted=None
                                v[9]+=1
                            else:accepted=1-accepted
                        if guard:
                            if q<0:
                                suspect=-1
                                if len(request)==3 and None not in reports and len(set(reports))==2:
                                    suspect=next(k for k,x in enumerate(reports) if reports.count(x)==1)
                                if suspect>=0 and prev==suspect:
                                    states[j]=(suspect,-1,0)
                                    v[6]+=1
                                    v[7]+=int('ABC'[suspect] not in bad)
                                else:states[j]=(-1,suspect,0)
                            elif audit:
                                success=reports[0]==reports[1]==reports[2]
                                if success and passed:
                                    states[j]=(-1,-1,0)
                                    v[8]+=1
                                else:states[j]=(q,-1,int(success))
                        incoming[j]=accepted
                        v[4]+=accepted==None
                        v[5]+=accepted!=None and accepted!=expected
                    v[1]+=len(calls)
                    v[2]+=sum(k==2 for j,k in calls)
                    l,r=incoming
                    p=probability(g,l,r,tuple(x==y for x,b,y in prior if x==b) if not g and l==r else ())
                    y=(raw[t*8+(i+3)%4]%2+int(raw[t*8+i+4]%4==0))%2
                    memory.append((l,r,y))
                    amount=loss(p,y)
                    costs[t]+=amount
                    if t<16:continue
                    rec=(g,mask,l,r,p.numerator,p.denominator,y)
                    decisions.append(rec)
                    path[t].append(str((rec,calls,states)).encode())
                    v[0]+=amount
                    v[10]+=int((g!=1 and l==None) or (g!=-1 and r==None))
                    v[11]+=sum(u>=0 for u,_,_ in states)
                    if a!='K':
                        ref=refs[4*seed+i][t-16]
                        v[12]+=ref!=rec
                        v[13]+=ref[4:6]!=rec[4:6]
                if a=='K':refs.append(decisions)
                z[2]+=decisions==refs[4*seed+i]
                z[4]+=sum(q[0]!=-1 for q in states)
            ok=[sum(costs[k-8:k])<=8000000000000 for k in range(16,65)]
            z[0]+=ok[0];z[1]+=all(ok)
            for j,valid in enumerate(ok[1:]):totals[j//8][14]+=valid
            digest.update(sha256(b''.join(x for tick in path for x in tick)).digest())
        if data.pop(a)!=[totals,z,digest.hexdigest()]:raise ValueError((e,a))
    if data:raise ValueError('arms')
    print(e,'verified')

obj=json.load(open(sys.argv[1]))
if obj['table']!=[[y,*r,sorted(r)[1],sum(v!=y for v in r)] for y in range(2) for r in product(range(2),repeat=3)]:
    raise ValueError('truth table')
for e in ('none','A','B','C','AB','ABC','missing','voter','persistent','rotate'):
    verify(e,obj['results'].pop(e))
if obj['results']:raise ValueError('extra')
