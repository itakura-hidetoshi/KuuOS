"""Reconstruct from disclosed logs, without the candidate's observer or R22 imports."""
import sys,json
from hashlib import sha256,shake_256
from fractions import Fraction as Q
from functools import cache
from math import prod

@cache
def score(bits,g,left,right,y,m,probe):
    if g:
        f=Q(3 if (left if g<0 else right) else 1,4)
    elif m and left==right:
        w=[prod(i if hit else 4-i for hit in bits) for i in (1,2,3)]
        f=sum(Q(i*v,4*sum(w)) for i,v in enumerate(w,1))
        if not left:f=1-f
    else:f=Q(1,2)
    return round(10**12*(y-f)**2),('%d,%d,%d,%d,%d;'%(g,m,f.numerator,f.denominator,probe)).encode()

def verify(e,a,h):
    bins=[[0]*9 for _ in range(6)]
    no=[0,0]
    chain=sha256()
    for i in range(256):
        raw=shake_256(b'R85X-v1-%d'%i).digest(384)
        xs=[[raw[j*8+(0 if e=='common' or e=='release' and 16<=j<24 else k)]%2
             for k in range(4)] for j in range(48)]
        tape=sha256()
        for site in range(4):
            log=[]
            locked=0
            masks=[]
            gates=[]
            for t,x in enumerate(xs):
                past=[v for v in log[max(24 if a=='N' and t>=24 else 0,t-8):] if v]
                if t==24 and a=='U':
                    records=[[j,[u-v,(2*u-1) if u==v else 0]] for j,u,v in past]
                    h.update(json.dumps([e,i,site,records],separators=(',',':')).encode())
                diff=sum(u-v for _,u,v in past)
                g=locked or ((diff<0)-(diff>0))
                m=3
                probe=0
                if a=='C' and t>=24:g=m=0
                elif a!='Full' and (abs(diff)>1 or locked):
                    if a=='F':locked=g
                    if a not in ('D','F') and t%4==3:probe=1
                    else:m=2 if g==1 else 1
                l=x[(site+3)%4] if m in (1,3) else None
                r=x[(site+1)%4] if m>=2 else None
                change=(e in ('switch','release') or e=='pulse' and t<32 or e=='split' and site in (0,2))
                y=x[(site+(1 if change and t>=24 else 3))%4]
                if raw[8*t+4+site]&3==0:y=1-y
                hits=tuple(u for _,u,v in past if u==v) if m==3 and not g and l==r else ()
                val,line=score(hits,g,l,r,y,m,probe)
                tape.update(line)
                log.append((t+1,int(l==y),int(r==y)) if m==3 else None)
                b=bins[t//8]
                b[0]+=val
                b[1]+=int(l!=None)+int(r!=None)
                b[2]+=int(m in (1,2))
                b[3]+=probe
                b[4]+=int(bool(masks) and masks[-1] in (1,2) and m==3)
                b[{0:8}.get(m,6+g)]+=1
                masks.append(m)
                gates.append(g)
            no[0]+=max(masks[24:32])<2
            no[1]+=1 not in gates[24:32]
        chain.update(tape.digest())
    return [bins,no,chain.hexdigest()]

obj=json.load(open(sys.argv[1]))
h=sha256()
for e in ('stable','switch','split','pulse','common','release'):
    arms=obj['results'].pop(e)
    if arms['U']!=arms['P']:raise ValueError('equivalence')
    for a in ('Full','D','P','F','C','N','U'):
        if verify(e,a,h)!=arms.pop(a):raise ValueError((e,a))
    if arms:raise ValueError('arm')
    print(e,'7 verified')
if obj['results']:raise ValueError('extra')
life=obj['life']
events="""LEASE ACTIVE
FADE FADE
REVIEW dependency_or_quiescence_unresolved
RELEASE FADE
REVIEW autophagy_not_complete
CLOSE authorization_or_quiescence_missing
HARVEST authority_capture
HARVEST authority_capture
HARVEST FADE
HARVEST component_already_harvested
REVIEW FADE
APPROVE FADE
CLOSE QUARANTINE
GRAVE stable_observation_required
OBSERVE ALERT
GRAVE stable_observation_required
OBSERVE OBSERVED
GRAVE GRAVE
LEASE old_ingress_closed"""
mem=life['memorial']
if life['events']!=[r.split() for r in events.splitlines()] or life['synthetic'] is not True:raise ValueError('trace')
if not (mem['non_resurrection'] and mem['read_only'] and not mem['old_authority_transferred']
        and not mem['repository_deleted'] and mem['retired']==['fixture-v1']):raise ValueError('memorial')
if [r['stable'] for r in mem['observations']]!=[False,True]:raise ValueError('observation')
if h.hexdigest()!=life['component'] or mem['recovered']!=[dict(component_id=h.hexdigest(),
       old_authority_transferred=False,activation_granted=False)]:raise ValueError('component')
print('synthetic trace and evidence',h.hexdigest())
