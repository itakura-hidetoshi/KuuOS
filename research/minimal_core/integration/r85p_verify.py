"""Peak drawdown and forward propagation of stopped paths."""
from collections import defaultdict
from functools import cache
from fractions import Fraction as Q
import json,sys

@cache
def likelihood(u,v):
    return 5**u*3**v,4**(u+v),3**u*5**v

@cache
def scores(a,b,u,v,p):
    old=likelihood(a,b)
    fresh=likelihood(u,v)
    q=Q(p,8)
    ans=[]
    for base in [old,[x+Q(sum(old),3) for x in old],(1,1,1)]:
        r,s,t=[i*j for i,j in zip(base,fresh)]
        forecast=Q(5*r+4*s+3*t,8*(r+s+t))
        value=q*(1-q)+(q-forecast)**2
        ans.append((round(value*10**12),forecast<Q(1,2) and value<Q(1,4)))
    return ans

def propagate(c,h,calibrate=False):
    ongoing={(0,0):1}
    done={}
    hist=[0]*41
    for j in range(1,41):
        p=4 if c==-1 else 3 if 0<c<=j else 5
        live=defaultdict(int)
        closed=defaultdict(int)
        for sign,weight in [(1,p),(-1,8-p)]:
            if not calibrate:
                for (a,b,u),m in done.items():
                    closed[a,b,u+int(sign>0)]+=weight*m
            for (pos,peak),m in ongoing.items():
                cur=pos+sign
                if peak-cur<h:
                    live[cur,max(cur,peak)]+=m*weight
                else:
                    hist[j]+=m*weight*8**(40-j)
                    closed[(j+cur)//2,(j-cur)//2,0]+=m*weight
        ongoing,done=live,closed
        if not calibrate and sum(live.values())+sum(closed.values())!=8**j:raise ValueError('mass')
    hist[0]=sum(ongoing.values())
    if calibrate:return sum(hist[1:])
    for (pos,_),m in ongoing.items():done[0,0,(40+pos)//2]+=m
    rows={}
    for (a,b,u),m in done.items():
        label='none' if a+b==0 else 'detected' if 0<c<=a+b else 'early'
        r=rows.setdefault(label,[0]*7)
        r[0]+=m
        for i,(loss,ok) in enumerate(scores(a,b,u,40-a-b-u,p)):
            r[i+1]+=loss*m
            r[i+4]+=m*int(c>0 and ok)
    w=None
    if c>0:
        late=hist[c:]
        w=[hist[0]+sum(late),sum(late),sum(late[:8]),sum(sum(late[j:]) for j in range(len(late))),sum(hist[0]+sum(late[j:]) for j in range(len(late)))]
    return dict(times=hist,groups=rows,waits=w)

budget=[]
while not budget or budget[-1]*20>8**40:
    budget.append(propagate(0,len(budget)+1,True))
cells={('null' if c==-1 else str(c)):propagate(c,len(budget)) for c in (-1,0,9,21,33)}
if json.load(open(sys.argv[1]))!=dict(cells=cells,budget=budget):raise ValueError('alarm audit')
print('threshold, first alarms, restricted waits and three memory arms verified')
