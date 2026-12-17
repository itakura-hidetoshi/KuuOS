"""R85J finite evaluation identities and negative controls. No policy optimization."""
import hashlib, itertools, json, math, sys
from fractions import Fraction as F
from pathlib import Path

base=Path(__file__).resolve().parent
sys.path.insert(0,str(base))

def need(ok,reason):
    if not ok:raise ValueError(reason)

def bind(name,oid):
    b=(base/name).read_bytes()
    need(hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==oid,'source')

bind('r85id_mixture.py','ca2d1ce74913891787ce13bf657976b192b46884')
bind('r85ie2_holdout.py','1e005c2af595ad905f7d0cd3b1a168daaf07b78a')
import r85ie2_holdout as E
D=E.D

def H(p):
    return -sum(float(x)*math.log2(float(x)) for x in p if x)

def marginal(j,cols):
    d={}
    for key,v in j.items():
        k=tuple(key[i] for i in cols)
        d[k]=d.get(k,F(0))+v
    need(sum(d.values())==1 and min(d.values())>=0,'probability')
    return d

def entropy(j,*cols):return H(marginal(j,cols).values())

def mi(j,a,b):
    return entropy(j,*a)+entropy(j,*b)-entropy(j,*a,*b)

def near(a,b):
    need(abs(a-b)<1e-12,'numerical identity')

def bits(x):return round(x,10)

def probe():
    joint={}
    for m,h,x,y in itertools.product((1,0,-1),D.SIGNS,D.SIGNS,D.SIGNS):
        joint[m,h,x,y]=F(1,6)*F(2+x*h*m,4)*F(2+y*h,4)
    mx=marginal(joint,[0,2])
    hx=marginal(joint,[1,2])
    need(set(mx.values())=={F(1,6)} and set(hx.values())=={F(1,4)},'marginal independence')
    agree=marginal({(m,h,x,y,int(x==y)):v for (m,h,x,y),v in joint.items()},[0,4])
    need([3*agree[m,1] for m in (1,0,-1)]==[F(5,8),F(1,2),F(3,8)],'agreement')
    combined=mi(joint,[0,1],[2])
    delayed=mi(joint,[0],[2,3])-mi(joint,[0],[2])
    near(combined,2/3*(1-H([.75,.25])))
    near(delayed,2/3*(1-H([.625,.375])))
    need(combined>delayed>0 and E.gain(E.ONE)==0,'separation')
    starts=[]
    for t in (26,27):
        v,buy=E.value(E.ONE,t,6,E.C)
        tab,ref=E.table(t,6,E.C)
        need((v,buy)==(ref,tab[0,0]) and buy==(t==27),'boundary')
        starts.append([t,str(v),buy])
    return dict(I_M_X=0,I_H_X=0,I_MH_X=bits(combined),I_M_Y_given_X=bits(delayed),
                gain_at_uniform_prior=0,stationary_starts=starts)

def local():
    q=D.factors()
    count=0
    for n in range(7):
        for a in range(n+1):
            w0=D.initial((5**a*3**(n-a),4**n,3**a*5**(n-a)))
            for x in (None,-1,1):
                for ys in itertools.product(D.SIGNS,repeat=2):
                    w=D.branch(w0,q['X',0],x)
                    edges=D.ORD
                    for step in range(3):
                        def score(e):
                            p=D.predict(w,q['Y',e[1]])
                            ce=-float(p)*math.log2(2/3)-float(1-p)*math.log2(1/3)
                            info=H([p,1-p])-H([.75,.25])
                            risk=float(p)*math.log2(float(p)*1.5)+float(1-p)*math.log2(float(1-p)*3)
                            near(ce-info,risk+H([.75,.25]))
                            return round(ce-info,12),e[0]
                        pick=min(edges,key=score)
                        need(pick==D.pick(w,edges,q),'choice')
                        count+=1
                        if step<2:
                            w=D.branch(w,q['Y',pick[1]],ys[step])
                            edges=tuple(e for e in edges if e!=pick)
    return count

def counterexamples():
    # Same forecast function on two tasks. Selection alone improves its own Brier.
    easy,hard=F(3,4),F(1,2)
    risk=lambda p:p*(1-p)
    common=(risk(easy)+risk(hard))/2
    need(risk(easy)<common<risk(hard),'selection')
    # Endogenous copy and a shared external tape have the same passive joint law.
    # A=B=U, next B is A (copy) or U (tape). Intervene on A only.
    rows=list(itertools.product((0,1),repeat=2))
    def scm(u,kind,force=None):
        a=u if force is None else force
        return a,u,a if kind=='copy' else u
    need([scm(u,'copy') for u in (0,1)]==[scm(u,'tape') for u in (0,1)],'passive law')
    def response(kind,flip):
        return F(sum(scm(u,kind,u^flip)[2]!=u for u in (0,1)),2)
    copy=response('copy',1)-response('copy',0)
    tape=response('tape',1)-response('tape',0)
    need((copy,tape)==(1,0),'intervention')
    # A controller observes V, acts by guessing U, survives iff correct. U and V independent.
    viability=[]
    for arm in (0,1):
        joint={(u,v,v if arm else 0):F(1,4) for u,v in rows}
        near(mi(joint,[1],[2]),arm)
        viability.append(sum(p for (u,v,act),p in joint.items() if act==u))
    need(viability==[F(1,2)]*2,'viability')
    return dict(selected_brier=[str(risk(easy)),str(risk(hard))],common_brier=str(common),
                intervention_disagreement=[int(copy),int(tape)],viability=[str(x) for x in viability])

if __name__=='__main__':
    print(json.dumps(dict(probe=probe(),grid_decisions_including_repeated_prefixes=local(),
        controls=counterexamples(),unit='bits',self_organization='HOLD',
        adoption='NO_CHANGE',authority=False),sort_keys=True))
