"""Central Core Native R85I-D. Copyright Hidetoshi Itakura. Apache-2.0."""
from fractions import Fraction as F
from itertools import product
from math import gcd, log2
from pathlib import Path
from time import process_time_ns as cpu
import hashlib, json, os, resource, statistics, subprocess, sys

CAP, RESERVE = 1836440, 182796
COST = F(RESERVE, 4*CAP)
ORD = ((0,2),(1,2),(2,1),(3,1),(6,0),(7,0))
ROOT = "cf219458333c2cebbf3056eddadcda223facd54a"
SIGNS = (1,-1)


def need(ok, msg):
    if not ok:
        raise ValueError(msg)


def digest(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True,separators=(",",":")).encode()).hexdigest()


def initial(prior=(1,1,1)):
    need(len(prior)==3 and all(type(v) is int and v>0 for v in prior),"prior")
    return tuple(w for w in prior for _ in range(8))


def models(w):
    t = tuple(sum(w[i:i+8]) for i in (0,8,16))
    return tuple(x//gcd(*t) for x in t)


def factors():
    return {(k,i):tuple(2+h[i]*(m if k=="X" else 1)
            for m in (1,0,-1) for h in product(SIGNS,repeat=3))
            for k in ("X","Y") for i in range(3)}


def branch(w,q,x):
    if x is None:
        return w
    if x==1:
        return tuple(a*b for a,b in zip(w,q))
    return tuple(a*(4-b) for a,b in zip(w,q))


def predict(w,q):
    return F(sum(a*b for a,b in zip(w,q)),4*sum(w))


def pick(w,edges,q):
    # R85H information preference for scored targets, deterministic order tie.
    scores = {}
    for _,i in edges:
        if i not in scores:
            p = float(predict(w,q["Y",i]))
            scores[i] = round(log2(3)-p+p*log2(p)+(1-p)*log2(1-p)
                              -0.25*log2(0.25)-0.75*log2(0.75),12)
    return min(edges,key=lambda e:(scores[e[1]],e[0]))


def slow_hits(w,edges,n,q):
    # Expected greedy hits times sum(w)*4**n; latent state remains shared.
    o,i = pick(w,edges,q)
    yes = branch(w,q["Y",i],1)
    if n==1:
        return sum(yes)
    rest = tuple(e for e in edges if e[0]!=o)
    return (sum(yes)*4**(n-1)+slow_hits(yes,rest,n-1,q)
            +slow_hits(branch(w,q["Y",i],-1),rest,n-1,q))


def scored(v,edges,n):
    # Y depends only on latent signs. Sum out M after each prospective probe.
    a,b,c,d,e,f,g,h = v
    t = sum(v)
    scores = []
    for hi in (a+b+c+d,a+b+e+f,a+c+e+g):
        p = (t+2*hi)/(4*t)
        scores.append(round(log2(3)-p+p*log2(p)+(1-p)*log2(1-p)
                            -0.25*log2(0.25)-0.75*log2(0.75),12))
    o,i = min(edges,key=lambda e:(scores[e[1]],e[0]))
    yes = ((3*a,3*b,3*c,3*d,e,f,g,h),(3*a,3*b,c,d,3*e,3*f,g,h),
           (3*a,b,3*c,d,3*e,f,3*g,h))[i]
    if n==1:
        return sum(yes)
    no = tuple(4*x-y for x,y in zip(v,yes))
    rest = tuple(e for e in edges if e[0]!=o)
    return sum(yes)*4**(n-1)+scored(yes,rest,n-1)+scored(no,rest,n-1)


def hits(w,edges,n,q):
    return scored(tuple(a+b+c for a,b,c in zip(w[:8],w[8:16],w[16:])),edges,n)


def plan(w,used,q,price=COST):
    base = F(hits(w,ORD,3,q),sum(w)*64)
    best, action = base,None
    values = []
    for i in range(3):
        if used[i]>=3:
            continue
        gross = F(sum(hits(branch(w,q["X",i],x),ORD,3,q) for x in SIGNS),sum(w)*256)
        values.append((i,str(gross-base)))
        if gross-price>best:
            best,action = gross-price,i
    return action,str(base),values


class Book:
    """Immutable event prefix plus externally anchored replay. ID is a physical source key."""
    def __init__(self,q,prior=(1,1,1)):
        self.q,self.prior = q,tuple(prior)
        self.w = initial(prior)
        self.events,self.snap,self.seen = [],[],set()
        self.tip = digest([ROOT,self.prior])
        self.snap.append((self.tip,self.w))

    def record(self,key,available,now,k,i,x):
        need(type(key) is str and key.strip()==key and key and key not in self.seen,"duplicate")
        need(type(now) is int and type(available) is int and 0<=available<=now
             and (not self.events or now>self.events[-1][2]),"clock")
        need(type(i) is int and (k,i) in self.q and
             (x is None or (type(x) is int and x in SIGNS)),"observation")
        q = self.q[k,i]
        p = str(predict(self.w,q))
        w = branch(self.w,q,x)
        row = [key,available,now,k,i,x,p,list(models(w)),self.tip]
        self.seen.add(key)
        self.commit(row,w)

    def commit(self,row,w):
        self.tip,self.w = digest(row),w
        self.events.append(row)
        self.snap.append((self.tip,w))

    def rollback(self,j,now):
        need(type(j) is int and 0<=j<len(self.events) and type(now) is int
             and now>self.events[-1][2],"rollback")
        anchor,w = self.snap[j]
        self.commit([None,j,now,"rollback",anchor,self.tip],w)

    @classmethod
    def restore(cls,q,prior,rows,tip):
        b = cls(q,prior)
        for row in rows:
            if row[0] is None:
                b.rollback(row[1],row[2])
            else:
                b.record(*row[:6])
            need(row==b.events[-1],"event mismatch")
        need(b.tip==tip,"tip mismatch")
        return b


def allowed(spent,cap,reserve):
    return 0<=spent and 0<reserve<=cap-spent


def cycle(prior,ask,score,limit=5,cap=CAP,reserve=RESERVE,price=COST,meter=cpu):
    start = meter()
    q = factors()
    b = Book(q,prior)
    setup = meter()-start
    used = [0]*3
    trace = []
    planning = probing = 0
    reason = "cap"
    last_plan = 0
    for t in range(limit):
        if not allowed(meter()-start,cap,reserve+last_plan):
            reason = "reserve"
            break
        before = meter()
        a,base,gains = plan(b.w,used,q,price)
        last_plan = meter()-before
        planning += last_plan
        trace.append([a,base,gains])
        if not allowed(meter()-start,cap,reserve):
            reason = "reserve"
            break
        if a is None:
            reason = "value"
            break
        before = meter()
        key = f"X/{a}/{used[a]}"
        x = ask(a,used[a])
        b.record(key,t,t,"X",a,x)
        used[a] += 1
        probing += meter()-before
    spent = meter()-start
    if spent>cap:
        reason = "overrun"
    # Obligatory scoring continues even when discretionary spending stops.
    edges = ORD
    choices = []
    for t in range(3):
        o,i = pick(b.w,edges,q)
        p = predict(b.w,q["Y",i])
        y = score(o)
        b.record(f"Y/{o}",limit+t,limit+t,"Y",i,y)
        choices.append([o,str(p),y])
        edges = tuple(e for e in edges if e[0]!=o)
    result = dict(reason=reason,used=used,trace=trace,choices=choices,posterior=models(b.w),
                  tip=b.tip,events=b.events,authority=False,decision="HOLD")
    return result,dict(setup=setup,planning=planning,probe=probing,extra=spent,
                       total=meter()-start,overrun=spent>cap)


def reject(fn,expected):
    try:
        fn()
    except ValueError as err:
        need(str(err)==expected,"unexpected rejection")
    else:
        raise ValueError("accepted "+expected)


def checks(out,role):
    q = factors()
    b = Book(q)
    b.record("a",0,0,"X",0,1)
    b.record("b",1,1,"X",1,1)
    need(models(b.w)==(1,1,1) and predict(b.w,q["Y",1])==F(1,2),"symmetry")
    b.record("c",2,2,"Y",0,1)
    need(models(b.w)==(5,4,3) and predict(b.w,q["Y",1])==F(25,48),"transfer")
    saved = b.w
    b.record("d",3,3,"X",1,None)
    need(b.w==saved,"missing")
    b.record("e",4,4,"Y",1,-1)
    need(models(b.w)==(15,16,15),"cancellation")
    b.rollback(3,5)
    need(b.w==saved,"rollback")
    reject(lambda:b.record("e",6,6,"X",2,1),"duplicate")
    reject(lambda:b.record("f",7,6,"Y",1,1),"clock")
    reject(lambda:b.record("g",3,4,"Y",1,1),"clock")
    reject(lambda:Book.restore(q,b.prior,b.events[:-1],b.tip),"tip mismatch")
    bad = json.loads(json.dumps(b.events))
    bad[2][5] = -1
    reject(lambda:Book.restore(q,b.prior,bad,b.tip),"event mismatch")
    reject(lambda:Book.restore(q,(2,1,1),b.events,b.tip),"event mismatch")
    path = out/(role+".memory.json")
    path.write_text(json.dumps(b.events))
    replay = subprocess.check_output([sys.executable,"-I","-B",*(["-O"] if sys.flags.optimize else []),
                __file__,"restore",str(path),b.tip],text=True).strip()
    need(replay==digest(saved),"separate process")
    # R85I-B exact, separately implemented normalized joint filter.
    rows = 0
    for n,k in product(range(6),range(3)):
        for bits in product(SIGNS,repeat=n+k):
            events = [(j,j,0,"x" if j<n else "y",s) for j,s in enumerate(bits)]
            w = initial()
            for _,_,i,kind,x in events:
                w = branch(w,q[kind.upper(),i],x)
            ref = B.replay(events,7)
            need(tuple(F(a,sum(w)) for a in w)==tuple(ref.values()),"joint")
            rows += 1
    need(rows==441,"enumeration")
    need(allowed(CAP-RESERVE,CAP,RESERVE) and not allowed(CAP-RESERVE+1,CAP,RESERVE),"reserve")
    need(plan(initial(),[0]*3,q)[0] is None,"symmetric stop")
    prior = (1,1,1)
    chain = []
    for j in range(3):
        book = Book(q,prior)
        book.record(f"{j}/x",0,0,"X",0,1)
        book.record(f"{j}/y",1,1,"Y",0,1)
        prior = models(book.w)
        chain.append([prior,book.tip,plan(initial(prior),[0]*3,q)])
    need(prior==(125,64,27) and [v[2][0] for v in chain]==[None,None,0],"calibration")
    need(plan(initial(prior),[0]*3,q,F(931,27648))[0] is None,"tie")
    compared = 0
    traces = []
    for prior in [(1,1,1),(5,4,3),(25,16,9),(125,64,27),(27,64,125),(1,50,1)]:
        for sign in SIGNS:
            for axes in product(range(3),repeat=2):
                w = branch(initial(prior),q["X",axes[0]],sign)
                w = branch(w,q["X",axes[1]],1)
                need(hits(w,ORD,3,q)==slow_hits(w,ORD,3,q),"marginalization")
                compared += 1
            result,_ = cycle(prior,lambda i,u:sign,lambda o:1 if o%2 else -1,meter=lambda:0)
            restored = Book.restore(q,prior,result["events"],result["tip"])
            need(models(restored.w)==result["posterior"],"cycle replay")
            traces.append(result)
    need(any(sum(t["used"]) for t in traces),"probe path")
    # Artificial clock only for boundary tests.
    ticks = iter([0,0,0,0,1,CAP,CAP+1,CAP+2])
    fail,_ = cycle((125,64,27),lambda *_:sys.exit(9),lambda _:1,meter=lambda:next(ticks))
    need(fail["reason"]=="overrun" and not sum(fail["used"]),"budget gate")
    return dict(rows=rows,compared=compared,chain=chain,transfer="25/48",tip=b.tip,traces=traces,decision="HOLD",production_activation=False)

def benchmark():
    rows = []
    for repeat in range(8):
        for prior in [(1,1,1),(5,4,3),(25,16,9),(125,64,27),(27,64,125),(1,50,1)]:
            result,times = cycle(prior,lambda i,u:SIGNS[(repeat+i+u)%2],lambda o:SIGNS[(o+repeat)%2])
            rows.append(dict(times,prior=prior,reason=result["reason"],probes=sum(result["used"]),
                             trace=result))
    return dict(raw=rows,rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
                overruns=sum(x["overrun"] for x in rows),probes=sum(x["probes"] for x in rows),
                medians={key:statistics.median(x[key] for x in rows)
                         for key in ("setup","planning","probe","extra","total")},
                max_extra=max(x["extra"] for x in rows))


def write(path,x):
    with path.open("x") as stream:
        print(json.dumps(x,sort_keys=True),file=stream)


if __name__=="__main__":
    role,folder = sys.argv[1:3]
    out = Path(folder)
    if role=="restore":
        print(digest(Book.restore(factors(),(1,1,1),json.loads(out.read_bytes()),sys.argv[3]).w))
    elif role=="audit":
        a,b = [json.loads((out/(r+".json")).read_bytes()) for r in ("sandbox","independent")]
        need(a==b and a["rows"]==441 and a["compared"]==108,"arms")
        summary = {}
        for r in ("sandbox","independent"):
            m = json.loads((out/(r+".metrics.json")).read_bytes())
            need(len(m["raw"])==48,"sample")
            for x in m["raw"]:
                t = x["trace"]
                need(x["overrun"]==(x["extra"]>CAP) and x["total"]>=x["extra"],"meter")
                Book.restore(factors(),x["prior"],t["events"],t["tip"])
            need(m["overruns"]==sum(x["extra"]>CAP for x in m["raw"]),"overruns")
            summary[r] = {k:v for k,v in m.items() if k!="raw"}
        write(out/"qualification.json",dict(decision="HOLD",production_activation=False,
              measurements=summary,performance_certified=False))
    else:
        sys.path.insert(0,str(Path(__file__).resolve().parent))
        import r85i_b_identification as B
        measured = benchmark()
        write(out/(role+".metrics.json"),measured)
        results = checks(out,role)
        write(out/(role+".json"),results)
        print(results["chain"],measured["medians"],measured["overruns"])
