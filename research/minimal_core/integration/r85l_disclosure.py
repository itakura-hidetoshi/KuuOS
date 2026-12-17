"""R85L. Exact history masses, floating point log scores. No optimization of rewards."""
import hashlib,itertools,json,math,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85k_model import Filters

def require(ok):
    if not ok:raise ValueError('R85L invariant')

def entropy(p):
    return -p*math.log2(p)-(1-p)*math.log2(1-p)

def signal(w):
    a,b,c=w
    d=(a-c)/sum(w)
    u=(a+c)/sum(w)
    hy=entropy(.5+d/8)
    return (hy-(u*entropy(.625)+1-u),1-entropy(.5+d/4),1-hy,u*(1-entropy(.75)))

def decision(infos,field):
    if field is None:return [0,1,2]
    values=[round(x[field],12) for x in infos]
    return [i for i,v in enumerate(values) if v==max(values)]

def prefix(seq):
    f=Filters()
    for t,z in enumerate(seq):
        f.forecast(t%3,1)
        f.observe(z)
    f.forecast(0,1)  # apply renewal once, prior to exposure, X carries no marginal law information
    return [[f.shared]*3,f.axes,[f.renewal]*3]

def mean(w):return (w[0]-w[2])/sum(w)

def evaluate(weights,k,i,info,laws,future):
    w=weights[i]
    law=laws[i]
    base=mean(w)
    now=(law/8)**2-((law-base)/8)**2
    change=0.
    lag=[0.]*3
    for z in (1,-1):
        prob=(4+law*z)/8
        after=tuple(a*(4+z*m) for a,m in zip(w,(1,0,-1)))
        j=1-law
        change+=prob*math.log2((after[j]*sum(w))/(w[j]*sum(after)))
        for axis in range(3):
            if k==1 and axis!=i:continue
            for n,t in enumerate((1,8,32)):
                decay=(31/32)**t if k==2 else 1.
                old=base*decay
                new=mean(after)*decay
                lag[n]+=prob*((future[axis]-old)**2-(future[axis]-new)**2)/192
    return [*info,change,now,now/3,*lag]

MODELS=('shared','axis','renewal')
POLICIES=('law','state','uniform')
ENVS={'plus':(1,1,1),'minus':(-1,-1,-1),'null':(0,0,0),'mixed':(1,0,-1),'switch':(1,1,1)}
FIELDS=('law_info','state_info','label_info','joint_info','true_law_log_gain','now_selected','now','lag1','lag8','lag32')
def run():
    total={}
    mass={s:0 for s in ENVS}
    trace=hashlib.sha256()
    for seq in itertools.product((1,-1),repeat=9):
        priors=prefix(seq)
        likelihood={s:math.prod(4+z*law[t%3] for t,z in enumerate(seq)) for s,law in ENVS.items()}
        for s,v in likelihood.items():mass[s]+=v
        for k,w in enumerate(priors):
            info=[signal(a) for a in w]
            picks=[decision(info,j) for j in (0,1,None)]
            trace.update(json.dumps([seq,k,w,picks],separators=(',',':')).encode())
            for s,laws in ENVS.items():
                effects=[evaluate(w,k,i,info[i],laws,(-1,)*3 if s=='switch' else laws) for i in range(3)]
                for policy,axes in zip(POLICIES,picks):
                    key=(s,MODELS[k],policy)
                    dest=total.setdefault(key,[0.]*len(FIELDS))
                    for i in axes:
                        for j,x in enumerate(effects[i]):dest[j]+=likelihood[s]*x/len(axes)
    require(set(mass.values())=={8**9})
    data={}
    for model,policy in itertools.product(MODELS,POLICIES):
        for s in ENVS:
            data[s,model,policy]=[v/8**9 for v in total[s,model,policy]]
        data['matched',model,policy]=[math.fsum(row)/3 for row in zip(*(data[s,model,policy] for s in ('plus','minus','null')))]
    return data,mass,trace.hexdigest()

def verdict(x):
    return 'gain' if x>1e-12 else 'harm' if x< -1e-12 else 'tie'

if __name__=='__main__':
    data,mass,digest=run()
    rows={}
    for (s,m,p),values in sorted(data.items()):
        v=dict(zip(FIELDS,values,strict=True))
        if s=='matched' and m=='shared':require(abs(v['law_info']-v['true_law_log_gain'])<1e-12)
        if s=='switch':require(values[:7]==data['plus',m,p][:7])
        delta=[x-y for x,y in zip(values[-4:],data[s,m,'uniform'][-4:])]
        rows['/'.join((s,m,p))]=dict(metrics={k:round(x,14) for k,x in v.items()},
            vs_uniform=[round(x,14) for x in delta],effect=list(map(verdict,values[-4:])),
            contrast=list(map(verdict,delta)))
    print(json.dumps(dict(rows=rows,masses=mass,history_sha256=digest,scope='synthetic 9 periods, one disclosure, no subsequent feedback',adoption='NO_CHANGE',organization='HOLD',grave='HOLD',authority=False),allow_nan=False,sort_keys=True))
