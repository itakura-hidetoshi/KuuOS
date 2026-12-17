"""Independent finite enumerator. No simulator or policy imports."""
import itertools,json,math,sys
from fractions import Fraction as F
from collections import defaultdict
from pathlib import Path

def need(ok):
    if not ok:raise ValueError('independent check')

def information(rows,left,right):
    x,y,j=defaultdict(F),defaultdict(F),defaultdict(F)
    for state,p in rows:
        a=tuple(state[k] for k in left)
        b=tuple(state[k] for k in right)
        x[a]+=p
        y[b]+=p
        j[a,b]+=p
    need(sum(j.values())==1)
    return sum(float(p)*math.log2(p/(x[a]*y[b])) for (a,b),p in j.items())

def verify(r):
    rows=[]
    for law,h,u,v in itertools.product([-1,0,1],[-1,1],range(4),range(4)):
        x=h if u<2+law else -h
        y=h if v<3 else -h
        rows.append(((law,h,x,y),F(1,96)))
    for key,a,b in [('I_M_X',[0],[2]),('I_H_X',[1],[2]),('I_MH_X',[0,1],[2])]:
        need(abs(information(rows,a,b)-r['probe'][key])<=5.1e-11)
    inc=information(rows,[0],[2,3])-information(rows,[0],[2])
    need(abs(inc-r['probe']['I_M_Y_given_X'])<=5.1e-11)
    # Agree/disagree on the independent calibration sign. Full path enumeration.
    for T,expected,buy in r['probe']['stationary_starts']:
        def walk(weights,k):
            t=T-k
            mass=sum(weights)
            cost=F(182796,7345760)*mass
            stop=t*max(0,F(19,256)*abs(weights[0]-weights[2])-cost)
            if k==6:return stop
            paid=-cost+sum(walk([w*F(4+sign*m,8) for w,m in zip(weights,[1,0,-1])],k+1) for sign in (-1,1))
            return max(paid,stop)
        value=walk([F(1,3)]*3,0)
        need(str(value)==expected and buy==(value>0))
    need([x[0] for x in r['probe']['stationary_starts']]==[26,27])
    need(r['grid_decisions_including_repeated_prefixes']==1008 and r['authority'] is False)
    need(r['self_organization']=='HOLD' and r['adoption']=='NO_CHANGE')

if __name__=='__main__':
    original=Path(sys.argv[1]).read_bytes()
    verify(json.loads(original))
    for k in ('I_M_X','I_H_X','I_MH_X','I_M_Y_given_X','authority','self_organization','adoption'):
        r=json.loads(original)
        if k in r['probe']:r['probe'][k]+=0.001
        else:r[k]=True
        try:verify(r)
        except ValueError:continue
        raise ValueError('mutation')
    print('96 equiprobable atoms, 2 finite trees, 7 rejected mutations')
