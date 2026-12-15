"""R85I-E frozen paired holdout. Copyright Hidetoshi Itakura. Apache-2.0."""
import hashlib, json, math, resource, statistics, sys
from fractions import Fraction as F
from pathlib import Path
from time import process_time_ns as clock
from collections import Counter
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85id_mixture as D
import r85h_partial_observation as H

PARENT = "25eebff0a49ef2773f347a058e2b233214c1c7a1"
SEED = hashlib.sha256(("R85IE/v1/"+PARENT).encode()).hexdigest()
STRATA = "plus null minus switch mixed sparse cheap costly".split()
ARMS = "none balanced H bma cold paid external future matched reference".split()
ONE = (1,1,1)
need = D.need
ZERO = lambda:0


def world(s,b,t):
    salt = f"{SEED}/{s}/{b}/{t}".encode()
    r = hashlib.sha256(salt).digest()
    m = {"null":0,"minus":-1,"switch":1 if t<8 else -1}.get(s,1)
    laws = (1,0,-1) if s=="mixed" else (m,m,m)
    def sign(j,cut=2):
        return 1 if r[j]%4 < cut else -1
    h = [sign(i) for i in range(3)]
    y = {o:h[i]*sign(3+j,3) for j,(o,i) in enumerate(D.ORD)}
    x = [[h[i]*sign(9+3*i+u,2+laws[i]) for u in range(3)] for i in range(3)]
    latent = sign(18)
    pair = (latent*sign(19,2+laws[0]),latent*sign(20,3))
    return x,y,pair,m


def calibrate(p,same):
    z = tuple(a*b for a,b in zip(p,(5,4,3) if same else (3,4,5)))
    return tuple(a//math.gcd(*z) for a in z)


def buy(p,c,t):
    q = D.factors()
    def option(v):
        gains = D.plan(D.initial(v),[0]*3,q,c)[2]
        return max(F(0),max(F(g) for _,g in gains)-c)
    prob = F(sum(a*b for a,b in zip(p,(5,4,3))),8*sum(p))
    gain = prob*option(calibrate(p,True))+(1-prob)*option(calibrate(p,False))-option(p)
    return (16-t)*gain>c


def episode(arm,prior,t,cap,c,ask,score,cal,m,matched,guard=False):
    start = clock()
    pair = (arm in ("paid","external") and t<3) or (arm=="future" and buy(prior,c,t))
    if pair:
        a,b = cal()
        prior = calibrate(prior,a==b)
    fee = int(pair and arm!="external")
    left = cap-fee
    if arm in ("none","paid","external","cold","future"):
        if arm=="none":
            left = 0
        before = clock()
        result,_ = D.cycle(prior,ask,score,limit=left,price=c,meter=clock if guard else ZERO,
                           cap=max(0,D.CAP-(before-start)))
        n = sum(result["used"])
        return (result["posterior"],result["choices"],n,fee,int(pair),result["tip"],
                result["reason"],clock()-start)
    history = []
    choices = []
    if arm=="H":
        u = state = H.ZERO
        for k in range(cap,0,-1):
            _,i = H.choose("value_stop",k,state,u,c)
            if i<0:
                break
            x = ask(i,u[i])
            history.append((i,x))
            state,u = H.bump(state,i,x),H.bump(u,i,1)
        edges = H.ORD
        for _ in range(3):
            o = H.pick(state,edges)
            i = H.AX.index(dict(edges)[o])
            prob = H.prob(state[i])
            y = score(o)
            choices.append([o,str(prob),y])
            state = H.bump(state,i,y)
            edges = tuple(e for e in edges if e[0]!=o)
        post = (1,0,0)
    else:
        q = D.factors()
        if arm in ("balanced","reference"):
            law = 1 if arm=="balanced" else m
            w = tuple(int(j==law) for j in (1,0,-1) for _ in range(8))
        else:
            w = D.initial(prior)
        used = [0]*3
        for j in range(matched if arm=="matched" else cap):
            i = D.plan(w,used,q,c)[0] if arm=="reference" else j%3
            if i is None:
                break
            x = ask(i,used[i])
            history.append((i,x))
            used[i] += 1
            w = D.branch(w,q["X",i],x)
        edges = D.ORD
        for _ in range(3):
            o,i = D.pick(w,edges,q)
            prob = D.predict(w,q["Y",i])
            y = score(o)
            choices.append([o,str(prob),y])
            w = D.branch(w,q["Y",i],y)
            edges = tuple(e for e in edges if e[0]!=o)
        post = D.models(w)
    return post,choices,len(history),0,0,history,"value" if len(history)<cap else "cap",clock()-start


def run(role,out):
    need(H.COST==D.COST and H.CAP==D.CAP,"cost root")
    for s in STRATA:
        cap = 1 if s=="sparse" else 5
        c = D.COST*{"cheap":F(1,2),"costly":2}.get(s,1)
        logical,metrics = [],[]
        for b in range(64):
            priors = dict.fromkeys(ARMS+["guard"],ONE)
            sums = {a:Counter() for a in priors}
            time = {a:Counter() for a in priors}
            traces = {a:[] for a in priors}
            for t in range(16):
                x,y,pair,m = world(s,b,t)
                matched = None
                for a in priors:
                    queried,seen,reads = [],[],[]
                    def ask(i,u):
                        need((i,u) not in queried and 0<=i<3 and 0<=u<3 and not seen,"probe")
                        queried.append((i,u))
                        return x[i][u]
                    def score(o):
                        need(o not in seen and len(seen)<3,"label")
                        seen.append(o)
                        return y[o]
                    def cal():
                        need(not reads and not seen and not queried,"pair")
                        reads.append(1)
                        return pair
                    post,dec,n,fee,ncal,path,stop,ns = episode("paid" if a=="guard" else a,
                        priors[a],t,cap,c,ask,score,cal,m if a=="reference" else None,
                        matched if a=="matched" else None,a=="guard")
                    need(n==len(queried) and ncal==len(reads) and n+fee<=cap and
                         len(seen)==3 and seen==[o for o,_,_ in dec],"causality")
                    if a=="paid":
                        matched = n+fee
                    if a=="matched":
                        need(n==matched,"matched")
                    priors[a] = post
                    hits = sum(v==1 for _,_,v in dec)
                    errors = [float(F(p)) if v<0 else 1-float(F(p)) for _,p,v in dec]
                    wrong = s!="mixed" and any(10*z>9*sum(post) and j!=m for j,z in zip((1,0,-1),post))
                    sums[a].update(hits=hits,probes=n,pairs=ncal,units=n+fee,early=int(n+fee<cap),
                        brier=sum(e*e for e in errors),loss=-sum(math.log1p(-e) for e in errors),
                        wrong=int(wrong),net=hits-float(c)*(n+fee))
                    traces[a].append([post,dec,n,fee,path,stop])
                    time[a].update(ns=ns,over=int(ns>D.CAP))
                    time[a]["peak"] = max(time[a]["peak"],ns)
                    if b==t==0:
                        time[a]["first"] = ns
            for a in sums:
                sums[a]["digest"] = D.digest(traces[a])
            time["guard_scores"] = sums.pop("guard")
            logical.append(sums)
            metrics.append(time)
        D.write(out/f"{role}-{s}.json",logical)
        D.write(out/f"{role}-{s}.timing.json",metrics)
        print(s,"completed",flush=True)
    D.write(out/(role+".json"),dict(seed=SEED,blocks=64,episodes=16,
        digests={s:hashlib.sha256((out/f"{role}-{s}.json").read_bytes()).hexdigest() for s in STRATA}))
    D.write(out/(role+".rss.json"),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)

def bound(v):
    need(len(v)==64,"blocks")
    return [statistics.mean(v),statistics.mean(v)-3*statistics.stdev(v)/8]


def audit(out):
    result = {}
    passed = True
    for s in STRATA:
        raw = (out/f"sandbox-{s}.json").read_bytes()
        need(raw==(out/f"independent-{s}.json").read_bytes(),"replay")
        blocks = json.loads(raw)
        need(len(blocks)==64 and all(set(z)==set(ARMS) for z in blocks),"coverage")
        for z in blocks:
            need(z["paid"]["units"]==z["matched"]["units"] and z["paid"]["pairs"]==3
                 and z["external"]["pairs"]==3 and z["none"]["units"]==0,"design")
        totals = {a:{k:sum(z[a][k] for z in blocks) for k in
            ("hits","net","units","probes","pairs","early","wrong","brier","loss")} for a in ARMS}
        for a,v in totals.items():
            v["regret"] = totals["reference"]["net"]-v["net"] if s!="mixed" else None
            v["brier"] /= 3072
            v["loss"] /= 3072
            if s=="mixed":
                v["wrong"] = None
        net = bound([(z["paid"]["net"]-z["none"]["net"])/16 for z in blocks])
        p,b = totals["paid"],totals["none"]
        ok = net[1]>0 and p["hits"]>=b["hits"] and p["brier"]<=b["brier"] and p["loss"]<=b["loss"]
        timings = {}
        for role in ("sandbox","independent"):
            need(json.loads((out/(role+".json")).read_text())["digests"][s]==hashlib.sha256(raw).hexdigest(),"digest")
            tm = json.loads((out/f"{role}-{s}.timing.json").read_text())
            need(len(tm)==64,"time blocks")
            cpu = {}
            for a in ARMS+["guard"]:
                cost = sum(v[a]["ns"] for v in tm)
                h = totals[a]["hits"] if a!="guard" else sum(v["guard_scores"]["hits"] for v in tm)
                cpu[a] = dict(hits=h,over=sum(v[a]["over"] for v in tm),
                    peak=max(v[a]["peak"] for v in tm),first=tm[0][a]["first"],
                    subsequent_mean=(cost-tm[0][a]["first"])/1023,
                    net=[h-r*cost/(4*D.CAP) for r in (0.5,1,2)])
            delta = bound([((z["paid"]["hits"]-z["none"]["hits"])-
                          (v["paid"]["ns"]-v["none"]["ns"])/(4*D.CAP))/16 for z,v in zip(blocks,tm)])
            ok = ok and delta[1]>0 and cpu["paid"]["over"]==cpu["guard"]["over"]==0
            timings[role] = dict(cpu=cpu,delta=delta)
        result[s] = dict(totals=totals,net=net,timings=timings,passes=ok)
        passed = passed and ok
        print(s,"paid",net,"ok",ok)
    worst = {a:min((result[s]["totals"][a]["net"],s) for s in STRATA) for a in ARMS}
    D.write(out/"qualification.json",dict(decision="HOLD" if passed else "NO_CHANGE",
        results=result,worst=worst,episodes=8192,seed=SEED,performance_certified=False,
        production_activation=False,authority=False))


if __name__=="__main__":
    role,folder = sys.argv[1:]
    if role=="audit":
        audit(Path(folder))
    else:
        run(role,Path(folder))
