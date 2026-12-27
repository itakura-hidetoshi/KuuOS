"""Kansho K2. Research-only. No executor. Run from the integration directory."""

from itertools import product
from math import log2,gcd
from collections import Counter,deque
import json,sys
# R85CQ r2 candidate: unchanged prediction, update, preference, deterministic mixer
def check(v):
    if not v:raise ValueError('R85CD invariant')

def mix(seed,i,t):
    n=(seed*100003+i*1009+t+17)&0xffffffff
    n=((n^(n>>16))*0x7feb352d)&0xffffffff
    n=((n^(n>>15))*0x846ca68b)&0xffffffff
    return n^(n>>16)

def H(p):return -p*log2(p)-(1-p)*log2(1-p)

def predict(w):
    m=sum(w)
    p=(w[0]+2*w[1]+3*w[2])/(4*m)
    return p,H(p)-((w[0]+w[2])/m*H(.25)+w[1]/m)

def update(w,y):
    a=[v*(1 if y is None else j if y else 4-j) for j,v in enumerate(w,1)]
    return tuple(21*x+sum(a) for x in a)

def decide(arm,w,skips):
    if arm=='always' or skips==3:return True
    if arm=='joint' and skips:return False
    p,ig=predict(w)
    return p+(0 if arm=='cost' else ig)>=.6


def normalize(w):
    g=gcd(*w)
    return tuple(x//g for x in w)


def physical():
    # Pentagon 0,1,U_i,L_i; hexagon T_i,B_i,A_i,D_i
    U,L,T,B,A,D=[lambda i,k=k:k+i%5 for k in (2,7,12,17,22,27)]
    edges=[]
    for i in range(5):
        edges.extend([(T(i),T(i-1)),(B(i),B(i-1)),(T(i),A(i)),(B(i),D(i)),
                      (A(i),D(i-1)),(A(i),D(i))])
        edges.extend([(0,T(i)),(1,B(i))])
        edges.extend((U(i),h) for h in (T(i),A(i),D(i-1),A(i-1),T(i-1)))
        edges.extend((L(i),h) for h in (B(i),D(i),A(i),D(i-1),B(i-1)))
    return edges

def triangles():
    # Independent construction from the triples of original vertices
    u=lambda i:2+i%5
    l=lambda i:7+i%5
    f=[{0,u(i),u(i+1)} for i in range(5)]+[{1,l(i),l(i+1)} for i in range(5)]
    f+=[{u(i),u(i+1),l(i)} for i in range(5)]+[{l(i),l(i+1),u(i+1)} for i in range(5)]
    return [(j,i+12) for i,t in enumerate(f) for j in t]+[(i+12,j+12) for i,t in enumerate(f) for j,r in enumerate(f[:i]) if len(r&t)==2]

def graph(ref):
    canon=lambda es:sorted(tuple(sorted(e)) for e in es)
    edges=canon(triangles() if ref else physical())
    check(edges==canon(physical())==canon(triangles()) and len(set(edges))==len(edges)==90)
    adj=[[] for _ in range(32)]
    for i,(a,b) in enumerate(edges):
        adj[a].append((b,i));adj[b].append((a,i))
    check([len(x) for x in adj]==[5]*12+[6]*20)
    g=[mix(71,i,3)%5 for i in range(32)]
    for fault in range(-1,90):
        for root in range(32):
            q=deque([root]); seen={root:(3+g[root])%5};bad=set()
            while q:
                a=q.popleft()
                for b,i in adj[a]:
                    v=(seen[a]+g[b]-g[a]+(i==fault)*(1 if a<b else -1))%5
                    if b not in seen:
                        seen[b]=v;q.append(b)
                    elif seen[b]!=v:bad.add(i)
            check(len(seen)==32 and bool(bad)==(fault>=0))
            if fault<0:check(all((seen[i]-g[i])%5==3 for i in seen))
    return adj

def compress(xs):
    if not xs:return []
    return xs[:1]+next(([x] for x in xs if x[1]!=xs[0][1]),[])

def reflect(r,x,n):
    for i in range(n):
        y=r[x]
        if y==x:return ('fixed',x)
        x=y
    return ('budget',x)

def tests():
    losses=[]
    for r in product(range(2),repeat=2):
        loss=2-len(set(r));changes=sum(x!=r[x] for x in range(2))
        check(loss==(changes==1))
        for x in range(2):
            for n in range(33):
                status,b=reflect(r,x,n)
                check((status=='fixed')==(n>0 and (r[x]==x or n>=2 and changes!=2)))
                if status=='fixed':check(r[b]==b)
        losses.append([r,changes,loss])
    for n in range(13):
        for bits in product(range(2),repeat=n):
            xs=list(enumerate(bits)); c=[]
            for x in xs:c=compress(c+[x])
            check(c==compress(xs) and len(c)<=2 and set(v for _,v in c)==set(bits))
            check(all(xs[i]==(i,b) for i,b in c))
            packed=[('subject',t) for t in c]
            check([p[1] for p in packed]==c)
    for w,g,v,i,l in product(range(2),repeat=5):
        check(gate(w,g,v,i,l)==bool(w and g and not v and i==l))
    return losses

def gate(w,g,v,i,l):
    return all((w,g,not v,i==l))

def trial(seed,on,adj,ref):
    # Local adaptive beliefs, local outcome witnesses. Shared exogenous randomness.
    w=[(1,1,1)]*32; skips=[0]*32; mem=[[] for _ in w]
    pos=seed%32; stats=[Counter(),Counter()]
    for t in range(4096):
        phase=t//2048
        pos=adj[pos][mix(seed,11,t)%len(adj[pos])][0]
        y=mix(seed,12,t)%100 < (80 if ((pos%2)^phase) else 20)
        grant=mix(seed,13,t)%10!=0
        veto=mix(seed,14,t)%16==0
        live=t//32; issued=live-(mix(seed,15,t)%16==0)
        permitProbe=mix(seed,16,t)%4!=0
        s=stats[phase]; wt=w[pos]
        if ref:
            a,b,c=wt; m=a+b+c
            p=(b/2+a/4+3*c/4)/m
            gain=H(p)-(1-(a+c)/m*(1-H(.25)))
            want=skips[pos]==3 or p+gain>=.6
            valid=grant and not veto and issued==live
            conflict=len({z for _,z in mem[pos]})==2
        else:
            p,_=predict(wt);want=decide('active',wt,skips[pos])
            valid=gate(True,grant,veto,issued,live)
            conflict=len(mem[pos])==2
        probe=(on==2 or (on and conflict)) and valid and want and permitProbe
        # A noisy fresh observation, never the true label before action.
        signal=(y != (mix(seed,17,t)%10==0)) if probe else None
        act=bool(want and valid and signal is not False)
        check(not act or (issued==live and grant and not veto))
        check(not probe or permitProbe and valid)
        s.update(dict(n=1,actions=int(act),wrong=int(act and not y),right=int(act and y),
                      held=int(not act),miss=int(not act and y),probes=int(probe),
                      conflicts=int(conflict),brierMicro=round(1000000*(p-y)**2)))
        obs=y if act else signal
        if act:
            history=mem[pos]+[(t,y)]
            mem[pos]=history if ref else compress(history)
        if ref:
            raw=[j*(4-i if obs is False else i if obs is True else 1) for i,j in enumerate(wt,1)]
            w[pos]=normalize([sum(raw)+21*v for v in raw])
        else:w[pos]=normalize(update(wt,obs))
        skips[pos]=0 if want else skips[pos]+1
    return [dict(s) for s in stats]

def main(ref):
    adj=graph(ref)
    trials=[[trial(seed,on,adj,ref) for on in (0,1,2)] for seed in range(16)]
    aggregate=[[{k:sum(r[arm][phase][k] for r in trials) for k in trials[0][arm][phase]} for phase in range(2)] for arm in range(3)]
    return dict(boolean=tests(),graph=[32,90,2880],histories=8191,aggregate=aggregate,trials=trials)

if __name__=='__main__':
    print(json.dumps(main(sys.argv[1]=='reference'),sort_keys=True,separators=(',',':')))
