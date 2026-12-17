"""Independent finite replay via law moments and direct conditional observation tables."""
from itertools import product
from functools import lru_cache
import hashlib,sys,json,math
from pathlib import Path

def need(ok):
    if not ok:raise ValueError('independent verification')
def close(x,y):
    need(abs(x-y)<1e-11)

def prior(seq,model,i):
    # unnormalised E[1], E[M], E[M^2]
    s,d,b=3,0,2
    for t,z in enumerate(seq):
        if model=='axis' and t%3!=i:continue
        if model=='renewal':s,d,b=96*s,93*d,93*b+2*s
        s,d,b=4*s+z*d,4*d+z*b,4*b+z*d
    if model=='renewal':s,d,b=96*s,93*d,93*b+2*s
    need((b+d)%2==0)
    return ((b+d)//2,s-b,(b-d)//2)

@lru_cache(None)
def channel(weights):
    # Integrate the two hidden signs for a given law. Rows (m,h,x,y).
    joint={(m,h,x,y):w*(2+m*h*x)*(2+h*y) for m,w in zip((1,0,-1),weights)
           for h,x,y in product((-1,1),repeat=3)}
    total=sum(joint.values())
    need(total==32*sum(weights))
    def info(cols):
        mass={}
        for key,v in joint.items():
            group=tuple(key[i] for i in cols)
            mass[group]=mass.get(group,0)+v
        return math.fsum(v/total*math.log2(v*total/(sum(n for g,n in mass.items() if g[:-1]==k[:-1])*sum(n for g,n in mass.items() if g[-1]==k[-1]))) for k,v in mass.items())
    out=(info((0,2,3))-info((2,3)),info((1,2)),info((3,2)),info((0,1,2)))
    close(info((0,2)),0)
    for x in (1,-1):
        cond=sum(v for (_,_,a,y),v in joint.items() if a==x and y==1)
        close(cond*2/total,.5+x*(weights[0]-weights[2])/(8*sum(weights)))
    return out

def improvement(r,p,q):
    return r*((1-p)**2-(1-q)**2)+(1-r)*(p*p-q*q)

@lru_cache(None)
def gains(w,truth,renewal,own,other):
    a,b,c=w
    mass=sum(w)
    d=(a-c)/mass
    now=loggain=0.
    delayed=[0.,0.,0.]
    # Marginalise the latent sign. Account for both X orientations and both labels.
    for x in [-1,1]:
        true_p=.5+x*truth/8
        now+=improvement(true_p,.5,.5+x*d/8)/2
        for y in [-1,1]:
            z=x*y
            prob=sum((2+truth*h*x)*(2+h*y) for h in [-1,1])/32
            denom=4*mass+z*(a-c)
            new_d=(4*(a-c)+z*(a+c))/denom
            loggain+=prob*math.log2((4+truth*z)*mass/denom)
            for j,n in enumerate([1,8,32]):
                scale=pow(31/32,n) if renewal else 1.
                for sign in (-1,1):
                    delayed[j]+=prob*improvement(.5+sign*other/8,.5+sign*scale*d/8,.5+sign*scale*new_d/8)/(6 if own else 2)
    return (loggain,now,now/3,*delayed)

def reference():
    totals={}
    digest=hashlib.sha256()
    laws={'plus':(1,1,1),'minus':(-1,-1,-1),'mixed':(1,0,-1),'null':(0,0,0),'switch':(1,1,1)}
    prob={e:0 for e in laws}
    for index in range(512):
        seq=[1-2*((index>>k)&1) for k in reversed(range(9))]
        numer={}
        for e,ms in laws.items():
            num=1
            for i,m in enumerate(ms):
                a=seq[i::3].count(1)
                num*=(4+m)**a*(4-m)**(3-a)
            numer[e]=num
            prob[e]+=num
        for k,model in enumerate(['shared','axis','renewal']):
            w=[prior(seq,model,i) for i in range(3)]
            inf=[channel(x) for x in w]
            choices=[]
            for j in (0,1):
                highest=max(round(x[j],12) for x in inf)
                choices.append([i for i in range(3) if round(inf[i][j],12)==highest])
            choices.append([0,1,2])
            digest.update(json.dumps([seq,k,w,choices],separators=(',',':')).encode())
            for e,ms in laws.items():
                for policy,axes in zip(['law','state','uniform'],choices):
                    dest=totals.setdefault(e+'/'+model+'/'+policy,[0.]*10)
                    for i in axes:
                        own=model=='axis'
                        target=-1 if e=='switch' else ms[i] if own else sum(ms)/3
                        # Expected score difference is affine in the environmental target probability.
                        vec=inf[i]+gains(w[i],ms[i],model=='renewal',own,target)
                        for j,v in enumerate(vec):dest[j]+=v*(numer[e]/8**9)/len(axes)
    for k in list(totals):
        if k.startswith('plus/'):
            rest=k[4:]
            totals['matched'+rest]=[sum(totals[e+rest][j] for e in ('plus','minus','null'))/3 for j in range(10)]
    need(all(n==134217728 for n in prob.values()))
    return totals,prob,digest.hexdigest()

def check(r,ref):
    totals,prob,digest=ref
    need(r['history_sha256']==digest and prob==r['masses'] and set(r['rows'])==set(totals))
    need(r['adoption']=='NO_CHANGE' and r['organization']==r['grave']=='HOLD' and r['authority'] is False)
    names='law_info state_info label_info joint_info true_law_log_gain now_selected now lag1 lag8 lag32'.split()
    classify=lambda x:'tie' if abs(x)<=1e-12 else 'gain' if x>0 else 'harm'
    for k,row in r['rows'].items():
        need(set(row['metrics'])==set(names))
        for j,name in enumerate(names):close(row['metrics'][name],totals[k][j])
        baseline=totals[k.rsplit('/',1)[0]+'/uniform']
        ds=[totals[k][j]-baseline[j] for j in range(6,10)]
        need(len(row['vs_uniform'])==4)
        for x,y in zip(ds,row['vs_uniform']):close(x,y)
        need(row['contrast']==list(map(classify,ds)) and row['effect']==list(map(classify,totals[k][-4:])))
    need(len(totals)==54)

if __name__=='__main__':
    raw=Path(sys.argv[1]).read_bytes()
    ref=reference()
    check(json.loads(raw),ref)
    def sample(r):return r['rows']['mixed/axis/law']
    for mutate in (lambda r:r.update(authority=True),lambda r:r.update(grave='GREEN'),
        lambda r:r.update(history_sha256=''),lambda r:r['rows'].pop('null/axis/state'),
        lambda r:sample(r)['metrics'].update(lag1=1),lambda r:sample(r)['metrics'].update(law_info=0),
        lambda r:sample(r).update(contrast=[]),lambda r:sample(r).update(vs_uniform=[0]*4)):
        trial=json.loads(raw)
        mutate(trial)
        try:check(trial,ref)
        except ValueError:continue
        raise ValueError('mutation accepted')
    print('512 histories, 54 cells, 540 metrics, 216 time contrasts, 8 mutations rejected')
