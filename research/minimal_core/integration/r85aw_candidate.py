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

sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85av_stream import attempt

@cache
def route(bits,a):
    seen=[]
    v,_=attempt((0,1,2,3),bits,a,lambda w,c:None,seen)
    check(not v[3] and (not bits&1 or seen[0]==bits>>1&1))
    return v[0],v[9],v[6]

def world(seed,law):
    raw=draw(f'R85AV-learn-{seed}',768)
    tapes=[]
    for i in range(96):
        b=raw[8*i]&1
        tape=b
        for j in range(1,8):
            b^=int(raw[8*i+j]%4>=int(law[i//32]))
            tape+=b<<j
        tapes.append(tape)
    return tapes

def matched(seed,r,tapes):
    selected=set()
    for start in range(0,96,32):
        ids=[i for i in range(start,start+32) if tapes[i]&1]
        size=sum(0<route(tapes[i],'P')[0]<=4 for i in ids)
        ids.sort(key=lambda i:draw(f'R85AW-match-{seed}-{r}-{i}',16))
        selected.update(ids[:size])
    return selected

def advance(w,label,power):
    v=[x*(1 if label is None else (j if label else 4-j)**power)
       for j,x in enumerate(w,1)]
    mass=sum(v)
    k=sum(x>0 for x in w)
    return canonical([(7*k*x+mass) if x else 0 for x in v])

def canonical(w):
    d=math.gcd(*w)
    return tuple(x//d for x in w)

def predict(w):
    return Q(w[0]+2*w[1]+3*w[2],4*sum(w))

def score(p,y):
    return round((p-y)**2*10**9)

def sample(arm,i,pending,early,coin,ids):
    if not pending or arm=='N':return False,1
    if arm.startswith('M'):return i in ids,1
    if early or arm=='F':return True,1
    if arm=='E':return False,1
    q=int(arm[1:])
    return coin<q,16//q if arm[0]=='W' else 1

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
