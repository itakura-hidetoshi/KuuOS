"""R85I-E2. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0."""
import hashlib,json,math,resource,statistics,sys
from collections import Counter
from pathlib import Path
from time import process_time_ns as cpu
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85id_mixture as D
from fractions import Fraction as F
from functools import lru_cache
from math import gcd
C=F(182796,7345760)
def update(p,z):
    r=tuple(x*y for x,y in zip(p,(5,4,3) if z else (3,4,5)))
    return tuple(x//gcd(*r) for x in r)

def gain(p):
    return F(19*abs(p[0]-p[2]),256*sum(p))

@lru_cache(None)
def value(p,t,k,c):
    stop=t*max(F(0),gain(p)-c)
    if not t or not k:
        return stop,False
    r=F(5*p[0]+4*p[1]+3*p[2],8*sum(p))
    take=-c+r*value(update(p,True),t-1,k-1,c)[0]+(1-r)*value(update(p,False),t-1,k-1,c)[0]
    return max(stop,take),take>stop

PARENT="0e0b91c4576d558063495aca666f42a05e47d6ed"
SEED=hashlib.sha256(("R85IE2/v1/"+PARENT).encode()).hexdigest()
ONE=(1,1,1)
ARMS="none one forced locked online sentinel reset matched".split()
STRATA="plus minus null switch mixed cheap costly short before after".split()
BLOCKS=128
need=D.need


def table(t,k,c):
    # Integer value in units of 1/(8^k * 3 * 256 * price denominator).
    take={}
    nxt={}
    for n in range(k,-1,-1):
        here={}
        for a in range(n+1):
            x,y,z=5**a*3**(n-a),4**n,3**a*5**(n-a)
            debit=256*c.numerator*(x+y+z)
            scale=8**(k-n)
            stop=(t-n)*max(0,19*abs(x-z)*c.denominator-debit)*scale
            buy=nxt[a]+nxt[a+1]-scale*debit if n<k else -1
            take[n,a]=buy>stop
            here[a]=max(stop,buy)
        nxt=here
    return take,F(nxt[0],8**k*3*256*c.denominator)


def theory():
    q=D.factors()
    count=0
    for n in range(17):
        for a in range(n+1):
            p=(5**a*3**(n-a),4**n,3**a*5**(n-a))
            _,base,gains=D.plan(D.initial(p),[0]*3,q)
            need(F(base)==F(51,32) and all(F(g)==gain(p) for _,g in gains),"continuation")
            count+=1
    first={}
    checks=0
    for c in (C/2,C,2*C):
        first[str(c)]={}
        for k in (1,2,3,4,6,8,12,16):
            crossing=None
            for t in range(1,257):
                take,v=table(t,min(t,k),c)
                need((v,take[0,0])==value(ONE,t,k,c),"backup")
                checks+=1
                if crossing is None and take[0,0]:
                    crossing=t
                value.cache_clear()
            first[str(c)][str(k)]=crossing
    need([first[str(C)][str(k)] for k in (3,6,8)]==[29,27,26],"threshold")
    return dict(counts=count,checks=checks,first=first,
                nominal={str(t):str(table(t,6,C)[1]) for t in (16,26,27,64)})


def world(s,b,t,T):
    r=hashlib.sha256(f"{SEED}/{s}/{b}/{t}".encode()).digest()
    m={"null":0,"minus":-1,"switch":1 if t<T//2 else -1}.get(s,1)
    laws=(1,0,-1) if s=="mixed" else (m,m,m)
    def sign(i,c=2):
        return 1 if r[i]%4<c else -1
    h=[sign(i) for i in range(3)]
    x=[h[i]*sign(i+3,2+laws[i]) for i in range(3)]
    y={o:h[i]*sign(6+j,3) for j,(o,i) in enumerate(D.ORD)}
    u=sign(12)
    return x,y,(u*sign(13,2+laws[0]),u*sign(14,3)),m


def decide(arm,j,c,p,k,a,active,tab,scheduled,rot,q,cal,probe,label):
    before=active
    if active:
        active=(k<3 if arm=="forced" else tab[k,a])
    renew=arm=="reset" and not before and j>0
    if renew:
        p=tuple(93*x+sum(p) for x in p)
    axis=None
    data=[]
    if active:
        x,y=cal()
        data=[x,y]
        p=update(p,x==y)
        a+=int(x==y)
        k+=1
    elif arm=="matched":
        if scheduled:
            axis=rot%3
    elif arm!="none" and (gain(p)>c or (arm in ("reset","sentinel") and (j+1)%4==0)):
        axis=0
    w=D.initial(p)
    if axis is not None:
        x=probe(axis)
        data=[axis,x]
        w=D.branch(w,q["X",axis],x)
    edges=D.ORD
    choices=[]
    for _ in range(3):
        o,i=D.pick(w,edges,q)
        prob=D.predict(w,q["Y",i])
        y=label(o)
        choices.append((o,str(prob),y))
        w=D.branch(w,q["Y",i],y)
        edges=tuple(e for e in edges if e[0]!=o)
    post=D.models(w)
    alert=False
    if renew:
        # posterior P(reset | episode) from posterior/prior mass ratios
        rho=sum(F(v*sum(p),96*u*sum(post)) for u,v in zip(p,post))
        need(0<=rho<=1,"renewal")
        alert=rho>=F(1,20)
    if not active and arm in ("online","sentinel","reset","matched"):
        p=post
    return p,k,a,active,axis,data,choices,alert


def block(arm,worlds,c,s,matched):
    T=len(worlds)
    sums=Counter(dict(hits=0,units=0,pairs=0,probes=0,brier=0.,loss=0.,wrong=0,
                      flips=0,alerts=0,prealerts=0,latehits=0,lateunits=0,detected=0,delay=0))
    times=[]
    trace=[]
    schedule=[]
    start=cpu()
    q=D.factors()
    tab=table(T,1 if arm=="one" else 6,c)[0] if arm in ("one","locked","online","sentinel","reset") else {}
    p=ONE
    k=a=rot=last=0
    active=arm not in ("none","matched")
    for j,(x,y,pair,m) in enumerate(worlds):
        if j:
            start=cpu()
        labels=[]
        purchased=[]
        def read(v):
            need(not labels and not purchased,"slot")
            purchased.append(1)
            return v
        def score(o):
            need(o not in labels,"repeat")
            labels.append(o)
            return y[o]
        p,k,a,active,axis,data,choices,alert=decide(arm,j,c,p,k,a,active,tab,
            matched[j] if arm=="matched" else None,rot,q,lambda:read(pair),lambda i:read(x[i]),score)
        rot+=int(axis is not None)
        times.append(cpu()-start)
        need(len(labels)==3 and len(purchased)==int(active)+int(axis is not None),"causal")
        hits=sum(v>0 for _,_,v in choices)
        schedule.append(len(purchased))
        err=[float(F(pr)) if v<0 else 1-float(F(pr)) for _,pr,v in choices]
        direction=(p[0]>p[2])-(p[0]<p[2])
        wrong=s!="mixed" and any(10*w>9*sum(p) and law!=m for law,w in zip((1,0,-1),p))
        sums.update(hits=hits,units=len(purchased),pairs=int(active),probes=int(axis is not None),
                    brier=sum(e*e for e in err),loss=-sum(math.log1p(-e) for e in err),
                    wrong=int(wrong),flips=int(last*direction<0),alerts=int(alert),
                    prealerts=int(alert and j<T//2))
        if direction:
            last=direction
        if j>=T//2:
            sums.update(latehits=hits,lateunits=len(purchased))
            if alert and not sums["detected"]:
                sums.update(detected=1,delay=j-T//2)
        trace.append((p,active,data,choices,alert))
    sums["net"]=float(sums["hits"]-c*sums["units"])
    sums["digest"]=D.digest(trace)
    return sums,dict(ns=sum(times),first=times[0],peak=max(times),over=sum(v>D.CAP for v in times)),schedule


def run(role,out):
    report=theory()
    logical={}
    for s in STRATA:
        T={"short":16,"before":26,"after":27}.get(s,64)
        c={"cheap":C/2,"costly":2*C}.get(s,C)
        results=[]
        timing=[]
        for b in range(BLOCKS):
            worlds=[world(s,b,j,T) for j in range(T)]
            r,u={},{}
            matched=None
            for arm in ARMS:
                r[arm],u[arm],schedule=block(arm,worlds,c,s,matched)
                if arm=="locked":
                    matched=schedule
                if arm=="matched":
                    need(schedule==matched,"matched spend")
            need(r["one"]["units"]==0 and r["one"]["hits"]==r["none"]["hits"],"one-step")
            need(bool(r["locked"]["pairs"])==table(T,6,c)[0][0,0],"initiation")
            results.append(r)
            timing.append(u)
        D.write(out/f"{role}-{s}.json",results)
        D.write(out/f"{role}-{s}.cpu.json",timing)
        logical[s]=[T,D.digest(results)]
        print(s,T,"completed",flush=True)
    D.write(out/(role+".json"),dict(theory=report,logical=logical,seed=SEED))
    D.write(out/(role+".rss.json"),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)

def bound(v):
    need(len(v)==BLOCKS,"coverage")
    return [statistics.mean(v),statistics.mean(v)-3*statistics.stdev(v)/math.sqrt(BLOCKS)]


def audit(out):
    def get(name):
        return json.loads((out/(name+".json")).read_bytes())
    report=get("sandbox")
    need(report==get("independent") and report["seed"]==SEED,"root")
    results={}
    passed=True
    for s in STRATA:
        r=get("sandbox-"+s)
        T,digest=report["logical"][s]
        need(r==get("independent-"+s) and D.digest(r)==digest,"replay")
        totals={a:{k:sum(z[a][k] for z in r) for k in r[0][a] if k!="digest"} for a in ARMS}
        for v in totals.values():
            v["brier"]/=3*BLOCKS*T
            v["loss"]/=3*BLOCKS*T
        lo=bound([(z["locked"]["net"]-z["none"]["net"])/T for z in r])
        l,n=totals["locked"],totals["none"]
        ok=lo[1]>0 and l["hits"]>=n["hits"] and l["brier"]<=n["brier"] and l["loss"]<=n["loss"]
        timings={}
        for role in ("sandbox","independent"):
            tm=get(role+"-"+s+".cpu")
            need(len(tm)==BLOCKS,"measurements")
            measured={}
            for a in ARMS:
                total=sum(z[a]["ns"] for z in tm)
                measured[a]=dict(net=totals[a]["hits"]-total/(4*D.CAP),ns=total,
                    peak=max(z[a]["peak"] for z in tm),first=sum(z[a]["first"] for z in tm)/BLOCKS,
                    over=sum(z[a]["over"] for z in tm))
            cpu_bound=bound([(z["locked"]["hits"]-z["none"]["hits"]-
                  (u["locked"]["ns"]-u["none"]["ns"])/(4*D.CAP))/T for z,u in zip(r,tm)])
            ok=ok and cpu_bound[1]>0 and measured["locked"]["over"]==0
            timings[role]=dict(measured=measured,delta=cpu_bound)
        results[s]=dict(periods=T,totals=totals,price=lo,timings=timings,passes=ok)
        passed=passed and ok
        print(s,"locked",lo,ok)
    D.write(out/"qualification.json",dict(decision="HOLD" if passed else "NO_CHANGE",
        results=results,seed=SEED,theory=report["theory"],blocks=BLOCKS,
        performance_certified=False,production_activation=False,authority=False))


if __name__=="__main__":
    role,folder=sys.argv[1:]
    if role=="audit":
        audit(Path(folder))
    else:
        run(role,Path(folder))
