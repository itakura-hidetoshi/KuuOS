"""R85AW isolated finite replay. No production interface."""
import sys,json,hashlib,math
from pathlib import Path
from fractions import Fraction as Q
from time import process_time_ns as clock
from collections import defaultdict,Counter
from functools import cache

def check(ok):
    if not ok: raise ValueError("audit mismatch")

def draw(label,n):
    return hashlib.shake_256(label.encode()).digest(n)

@cache
def route(bits,a):
    # Offline potential attempts, including those censored by success.
    slots={1,4,7,8}
    if a!='P':
        slots.update(j+1 for j in (2,5) if ((bits>>(j-1))&1)==int(a=='S'))
    trial=sorted(slots)[:4]
    t=next((j for j in trial if bits & (1<<(j-1))==0),0)
    stop=t or trial[-1]
    return t,sum(2**(j-1) for j in trial if j<=stop),int(stop>2)+int(a!='P' and stop>5)

def world(seed,law):
    raw=draw("R85AV-learn-"+str(seed),768)
    def encode(o):
        flips=[raw[o]&1]+[int(v%4>=int(law[o//256])) for v in raw[o+1:o+8]]
        return sum((sum(flips[:j+1])%2)*2**j for j in range(8))
    return list(map(encode,range(0,768,8)))

def matched(seed,r,tapes):
    picked=set()
    for block in range(3):
        keys={i:int.from_bytes(draw('R85AW-match-%d-%d-%d'%(seed,int(r),i),16),'big')
              for i,v in enumerate(tapes) if i//32==block and v%2}
        quota=sum(not (tapes[i]&8) for i in keys)
        for i in keys:
            if sum((keys[j],j)<(keys[i],i) for j in keys)<quota:picked.add(i)
    return picked

def canonical(w):
    total=sum(w)
    return tuple(v//math.gcd(total,*w) for v in w)

def advance(w,label,power):
    # Derive survivor ratios via a uniform pseudocount, no likelihood denominators.
    factors={None:(1,1,1),0:(3,2,1),1:(1,2,3)}[label]
    a,b,c=(v*f**power for v,f in zip(w,factors))
    flat=Q(a+b+c,7*(3-w.count(0)))
    return canonical([v*flat.denominator+flat.numerator if v else 0 for v in (a,b,c)])

def predict(w):
    return Q(1,2)+Q(w[-1]-w[0],sum(w)*4)

def score(p,y):
    x=p.numerator if not y else p.denominator-p.numerator
    d=p.denominator**2
    a,b=divmod(x*x*1000000000,d)
    return a+int(b*2>d or (b*2==d and a%2))

def sample(arm,i,pending,early,coin,ids):
    family=arm[0]
    if family=='M':return i in ids,1
    if not pending or family=='N':return False,1
    q={'E':0,'F':16}.get(family)
    if q is None:q=int(arm[1:])
    return bool(early or coin in range(q)),(16//q if family=='W' and not early else 1)

def fibers():
    result={}
    for a in 'PSI':
        groups=defaultdict(list)
        for b in range(1,256,2):
            t,mask,_=route(b,a)
            y=b>>1&1
            groups[t,mask,y if 0<t<=4 else None].append(b)
            if a!='P':check(bool(mask&4)==(y==int(a=='S')))
        for name,f in [('Y',lambda b:b>>1&1),('S_timeout',lambda b:route(b,'S')[0]==0)]:
            pairs=[(i,j) for group in groups.values() for i in group for j in group if f(i)!=f(j)]
            result[a+name]=[len(set(i for i,j in pairs)),min(pairs,default=None)]
    check(result['PY'][0] and result['PS_timeout'][0])
    return result

cost=Counter()
summary=defaultdict(Counter)
trace=hashlib.sha256()
forks=defaultdict(list)
def replay(seed,law,tapes,coins,policy,arm,start=0,w=(1,1,1),sleep=(),forced=None):
    before=clock()
    ids=matched(seed,arm[1:],tapes) if arm.startswith('M') else None
    cost['matching']+=clock()-before
    asleep=set(sleep)
    modes=[]
    for i in range(start,96):
        tick=clock()
        p=predict(w)
        a='P' if policy=='fixed' or p==Q(1,2) else 'S' if p<Q(1,2) else 'I'
        if forced is not None:a=forced[i-start]
        modes.append(a)
        z=clock()
        cost['predict_policy']+=z-tick
        b=tapes[i]
        t,mask,reads=route(b,a)
        pending=b&1
        early=bool(pending and 0<t<=4)
        take,power=sample(arm,i,pending,early,coins[i]%16,ids)
        label=(b>>1&1) if take else None
        tick=clock()
        cost['lookup_select']+=tick-z
        w=advance(w,label,power)
        z=clock()
        cost['update_'+arm[0]]+=z-tick
        m=sum(w)
        wake=drop=0
        for j,v in enumerate(w):
            if not v:continue
            if j not in asleep and v*16<m:
                asleep.add(j)
                drop+=1
            elif j in asleep and v*2>=m:
                asleep.remove(j)
                wake+=1
        y=(b>>1&1)*pending
        q=int(arm[1:]) if arm[0] in 'UW' else 16 if arm=='F' else 0
        ht=(label or 0)*(16//q if not early and q else 1)
        row=dict(n=1,pending=pending,pos=y,loss=score(p,y) if pending else 0,
                 miss=int(not t),early=int(early),reads=reads,trials=mask.bit_count(),
                 train=int(take),positive=label or 0,reopen=int(take and not early and arm[0] in 'UW'),
                 hidden_pos=y*int(not early),ht=ht,drop=drop,wake=wake,S=int(a=='S'),I=int(a=='I'))
        summary[f'{policy}/{law}/{i//32+1}/{arm}'].update(row)
        trace.update(str((seed,law,policy,arm,i,b,a,mask,t,p.numerator,p.denominator,label,w,sorted(asleep),row)).encode())
        cost['diagnostic_score_digest']+=clock()-z
        if policy=='adaptive' and arm=='F' and i==63 and law in ('131','313'):
            j=int(law[0])-1
            if w[j]*16<m:
                forks[law].append(seed)
                cut=canonical([v if k!=j else 0 for k,v in enumerate(w)])
                actions=replay(seed,law,tapes,coins,'cut','F',64,cut,asleep-{j})
                replay(seed,law,tapes,coins,'keep','F',64,w,asleep)
                replay(seed,law,tapes,coins,'shadow','F',64,w,asleep,actions)
    return modes

def run():
    bound=fibers()
    for q in [1,2,4,8,16]:
        v=[(r<q)*(16//q) for r in range(16)]
        check(sum(v)==16 and sum((x-1)**2 for x in v)==16*(16//q-1))
    for policy in ['fixed','adaptive']:
        for law in ['111','222','333','131','313']:
            for seed in range(64):
                tapes=world(seed,law)
                tick=clock()
                coins=draw(f'R85AW-audit-{seed}',96)
                cost['audit_rng']+=clock()-tick
                arms=['F','E','N']+[a+str(q) for a in 'UW' for q in (1,2,4,8,16)]
                if policy=='fixed':arms+=['M'+str(i) for i in range(8)]
                for arm in arms:replay(seed,law,tapes,coins,policy,arm)
    estimates={}
    for key,r in summary.items():
        prefix,arm=key.rsplit('/',1)
        if arm in ('W16','U16'):check(r['loss']==summary[prefix+'/F']['loss'] and r['miss']==summary[prefix+'/F']['miss'])
        if arm.startswith('M'):check(r['train']==r['early'])
        if key.startswith('fixed/'):
            n=r['pending']
            if arm=='E':estimates[key]=[r['positive'],r['positive']+n-r['early'],n]
            if arm.startswith('U'):
                estimates[key]=[r['ht']-r['pos'],n,(16//int(arm[1:])-1)*r['hidden_pos'],n*n]
    print(json.dumps(dict(fibers=bound,eligible=forks,rows=summary,estimates=estimates,trace=trace.hexdigest()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(cost,sort_keys=True))

if __name__=='__main__':run()
