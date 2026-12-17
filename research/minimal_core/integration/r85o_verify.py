"""Independent forward propagation on sufficient statistics."""
from collections import defaultdict
from functools import cache
from fractions import Fraction as Q
from itertools import permutations,product
from math import comb,log2,prod
import sys,json

def H(x):
    return -sum(float(z)*log2(float(z)) for z in (x,1-x))

@cache
def info(n):
    a,b=n
    left,right=5**a*3**b,5**b*3**a
    mid=4**(a+b)
    m=Q(left-right,left+mid+right)
    neutral=Q(mid,left+mid+right)
    q=Q(1,2)+m/8
    return round(H(q)-float(neutral)-float(1-neutral)*H(Q(3,8)),12),round(1-H(2*q-Q(1,2)),12),q

@cache
def risk(n,h):
    truth=Q(4+h,8)
    return round(10**12*(truth*(1-truth)+(truth-info(n)[2])**2))

@cache
def evaluate(x,e):
    a=risk(x[0],e[0])
    return a+risk(x[1],e[1])+risk(x[2],e[2]),a,int(info(x[0])[2]<Q(1,2))

def plus(x,i,y):
    a,b=x[i]
    return x[:i]+((a+y,b+1-y),)+x[i+1:]

@cache
def pick(x,p,k):
    return max(p,key=lambda i:info(x[i])[k])

def audit(e,k,arm):
    M=6*8**15
    damage=[0,0,0]
    rec=[0]*6
    rows=[[0]*4 for _ in range(7)]
    h=5 if e[1] else 4
    for p in permutations(range(3)):
        d=defaultdict(int)
        for ns in product(range(4),repeat=3):
            w=tuple((a,3-a) for a in ns)
            m=prod(comb(3,a)*h**a*(8-h)**(3-a) for a in ns)*8**6
            x=w if arm=='B' else ((0,0),)+w[1:]
            threshold=evaluate(w,e)[0]
            initial=evaluate(x,e)[0]
            damage[0 if initial<threshold else 1 if initial==threshold else 2]+=m
            d[x,w if arm=='R' else None,threshold,0 if initial>threshold else -1]+=m
        for t in range(7):
            if sum(d.values())*6!=M:raise ValueError('time mass')
            nxt=defaultdict(int)
            for (x,g,limit,streak),m in d.items():
                loss,a,neg=evaluate(x,e)
                reads=sum(x[0])-(3 if arm=='B' else 0)
                for j,v in enumerate((loss,a,neg,reads)):
                    rows[t][j]+=m*v
                if streak>=0:
                    streak=streak+1 if loss<=limit else 0
                    if streak==2:
                        rec[t-2]+=m
                        streak=-1
                    elif t==6:rec[5]+=m
                if t==6:continue
                i=p[t%3] if arm=='C' else pick(g or x,p,k)
                for y in range(2):
                    key=(plus(x,i,y),plus(g,i,y) if g else None,limit,streak)
                    nxt[key]+=m//8*(4+(2*y-1)*e[i])
            d=nxt
    if sum(rec)!=damage[2]:raise ValueError('censor')
    return dict(rows=rows,damage=damage,recovery=rec)

data=json.load(open(sys.argv[1]))
for env,e in dict(stable=(1,1,1),flip=(-1,1,1),null=(0,0,0)).items():
    for k,name in enumerate(['law','state']):
        for arm in 'BFRC':
            key='/'.join((env,name,arm))
            if data.pop(key)!=audit(e,k,arm):raise ValueError(key)
if data:raise ValueError('unexpected')
print('24 cells, all time masses and censored recovery verified')
