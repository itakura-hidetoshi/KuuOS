"""R85H. Bounded active observation. Hidetoshi Itakura / 板倉英俊, Apache-2.0."""
import hashlib,importlib.util,sys,math,time,subprocess,resource,tempfile,json,itertools
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
from collections import Counter

HERE=Path(__file__).resolve()
ROOT=HERE.parents[3]
def need(x,msg):
    if not x: raise ValueError("R85H "+msg)
def pin(path,sha):
    b=(ROOT/path).read_bytes()
    need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==sha,path)
    return b
src="research/minimal_core/integration/r85g_resource_feedback.py"
pin(src,"1602431aeb77027a952a61744630f5d9c6afd168")
spec=importlib.util.spec_from_file_location("rg",ROOT/src)
G=importlib.util.module_from_spec(spec);spec.loader.exec_module(G)
read,put,raw=G.read,G.put,G.raw
prior=json.loads(pin("research/minimal_core/evidence/integration/central-core-native-r66-r17-r85g-resource-feedback-49525397963-1-final-audit/receipt.json","1de7a1f31a8e57808ce08728769681e2e9d51c36"))
q=json.loads(pin("research/minimal_core/evidence/integration/central-core-native-r66-r17-r85g-resource-feedback-49525397963-1/qualification.json","4bd847b70d93c84a7614708d690bf701619abb0a"))
need(prior["independent_runner_certified"] and q["changed_scenarios"]==0,"prior")
CAP=q["calibration"]["budget_ns"]
COST=F(q["calibration"]["price_ns"],4*CAP)
AX=(1,2,4)
ORD=((0,4),(1,4),(2,2),(3,2),(6,1),(7,1))
ZERO=(0,0,0)
MODES=("fixed","balanced","info","info_stop","value_stop")
SPECS=[("none",0)]+[(a,k) for k in range(1,6) for a in MODES]
def tag(a,k):return a+"-"+str(k)
def bump(t,i,x):
    return t[:i]+(t[i]+x,)+t[i+1:]
@lru_cache(None)
def prob(n):return G.predict(F(3)**n)
@lru_cache(None)
def pick(t,remaining):
    mem=G.initial()
    mem["odds"]={str(g):str(F(3)**t[i]) for i,g in enumerate(AX)}
    return G.plan(mem,remaining)["order"]
@lru_cache(None)
def reward(t,remaining=ORD,n=3):
    if not n:return F(0)
    o=pick(t,remaining);i=AX.index(dict(remaining)[o]);p=prob(t[i])
    rest=tuple(z for z in remaining if z[0]!=o)
    return p*(1+reward(bump(t,i,1),rest,n-1))+(1-p)*reward(bump(t,i,-1),rest,n-1)
@lru_cache(None)
def choose(a,k,t,used,price):
    # STOP on equality. Subsequent choices condition on observed successes/failures.
    base=reward(t)
    if not k:return base,-1
    allowed=[i for i in range(3) if used[i]<3]
    if a=="fixed":return F(0),allowed[0]
    if a=="balanced":return F(0),min(allowed,key=lambda i:(used[i],i))
    if a.startswith("info"):
        g=min(allowed,key=lambda i:(-round(G.entropy(float(prob(t[i])))-G.entropy(.25),12),i))
        if a=="info":return F(0),g
        allowed=[g]
    need(a in ("info_stop","value_stop"),"rule")
    best=base;action=-1
    for i in allowed:
        nxt=bump(used,i,1);p=prob(t[i])
        v=p*choose(a,k-1,bump(t,i,1),nxt,price)[0]+(1-p)*choose(a,k-1,bump(t,i,-1),nxt,price)[0]-price
        if v>best:best,action=v,i
    return best,action
def collect(a,k,ask):
    t=used=ZERO;history=[]
    for left in range(k,0,-1):
        _,i=choose(a,left,t,used,COST)
        if i<0:break
        u=used[i];x=ask(i,u)
        need(x in (-1,0,1),"outcome")
        history.append((i,u,x))
        t=bump(t,i,x);used=bump(used,i,1)
    return t,history
def probe_adapter(a):
    def explore(m,C,orders,probe,limit):
        mem=G.initial()
        if not limit:return mem,[]
        pts=sorted(C);center=pts[13]
        blocked={tuple(v[:2]) for _,v,_ in orders}
        pool=[]
        for g in AX:
            u,v=[t for t in pts if m.group(center,t)==g]
            pool.append(((u,center),(v,center),(u,v)))
        edges={e for group in pool for e in group}
        need(len(edges)==9 and not edges.intersection(blocked) and all(s!=center for s,_ in edges),"disjoint")
        obs=[]
        def ask(i,u):
            s,t=pool[i][u];g=AX[i]
            need(m.group(s,t)==g,"axis")
            y=probe(s,t)[0];G.evidence(mem,g,y);obs.append([g,3*i+u,y])
            return 0 if y=="NO_DATA" else 1 if y=="BOTH_PRESERVED" else -1
        t,_=collect(a,limit,ask)
        need(all(F(mem["odds"][str(g)])==F(3)**t[i] for i,g in enumerate(AX)),"odds")
        return mem,obs
    return explore

def synthetic():
    # Common random numbers within each indexed world. Only queried labels reach collect.
    def byte(i,stream):
        return hashlib.sha256(("R85H-20261215-v1/%d/%d"%(i,stream)).encode()).digest()[0]
    results={}
    for law in ("matched","null","reversed"):
        scores={tag(*s):Counter() for s in SPECS}
        for w in range(512):
            high=[byte(w,i)<128 for i in range(3)]
            threshold=[192 if h else 64 for h in high]
            target={o:byte(w,3+j)<threshold[AX.index(g)] for j,(o,g) in enumerate(ORD)}
            def ask(i,u):
                cut=threshold[i] if law=="matched" else 128 if law=="null" else 256-threshold[i]
                return 1 if byte(w,9+3*i+u)<cut else -1
            base=None
            for a,k in SPECS:
                t,history=collect(a,k,ask)
                rest=ORD;selected=[];hits=0
                for _ in range(3):
                    o=pick(t,rest);selected.append(o);hits+=int(target[o])
                    t=bump(t,AX.index(dict(rest)[o]),1 if target[o] else -1)
                    rest=tuple(z for z in rest if z[0]!=o)
                if base is None:base=(selected,hits)
                scores[tag(a,k)].update(dict(hits=hits,queries=len(history),changed=int(selected!=base[0]),
                    improve=int(hits>base[1]),worse=int(hits<base[1]),stopped=int(len(history)<k)))
        results[law]={k:dict(v,net=str(F(v["hits"])-COST*v["queries"])) for k,v in scores.items()}
    return results

def execute(a,k,d):
    need((a,k) in SPECS,"scope")
    start=time.process_time_ns()
    choice=choose(a,k,ZERO,ZERO,COST)
    setup=time.process_time_ns()-start
    G.explore=probe_adapter(a)
    put(d/"allocation.json",dict(limit=k))
    G.worker("explore",d)
    put(d/"setup.json",dict(cpu_ns=setup,first=choice[1]))

def evaluate(rows,base,k):
    need(len(rows)==48,"history size")
    for i,(x,y) in enumerate(zip(rows,base,strict=True)):
        need(x["scenario"]==y["scenario"] and x["step"]==y["step"]==i%6 and
             tuple(map(tuple,x["edges"]))==ORD and len(x["extra"])<=k,"order domain")
    def outcomes(seq):return {(x["scenario"],x["choice"]["order"]):x["observation"] for x in seq}
    need(len(outcomes(rows))==48 and outcomes(rows)==outcomes(base),"same targets")
    stats=G.evaluate(rows)
    stats["changed"]=sum(x["choice"]["order"]!=y["choice"]["order"] for x,y in zip(rows,base))
    stats["changed_scenarios"]=sum(x!=y for x,y in zip(stats["orders"],G.evaluate(base)["orders"]))
    stats["receipt_changes"]=sum(x["receipt"]["receipt_digest"]!=y["receipt"]["receipt_digest"] for x,y in zip(rows,base))
    stats["stopped"]=sum(len(x["extra"])<k for x in rows[::6])
    stats["net"]=str(stats["early_hits"]-COST*stats["extra"])
    stats["uses"]=[len(x["extra"]) for x in rows[::6]]
    stats["actions"]=[[p[1] for p in x["extra"]] for x in rows[::6]]
    return stats

def test():
    need(G.calibrate()==q["calibration"],"calibration")
    for a in ("value_stop","info_stop"):
        for k in range(1,6):
            need(choose(a,k,ZERO,ZERO,F(4))[1]==-1,"high price stop")
            need(choose(a,k,ZERO,ZERO,COST)[0]>=reward(ZERO),"stop lower bound")
    for a,k in SPECS:
        for x in (-1,0,1):
            t,h=collect(a,k,lambda i,u:x)
            need(len(h)<=k and len({(i,u) for i,u,_ in h})==len(h),"cap")
            if not x:need(t==ZERO,"missing")
    return {str(b):[dict(value=str(v),action=i) for v,i in
        (choose("value_stop",k,ZERO,ZERO,b) for k in range(1,6))]
        for b in (F(0),COST/2,COST,COST*2,COST*4)}

def run(role,out):
    checks=test();results={};metrics={}
    sequence=SPECS if role=="sandbox" else [SPECS[0]]+SPECS[:0:-1]
    for a,k in sequence:
        name=tag(a,k)
        with tempfile.TemporaryDirectory() as temp:
            d=Path(temp)
            def cpu():
                r=resource.getrusage(resource.RUSAGE_CHILDREN)
                return round((r.ru_utime+r.ru_stime)*1e9)
            t=cpu();w=time.perf_counter_ns()
            for op in (name,"restore"):
                subprocess.run([sys.executable,"-I","-B",str(HERE),op,str(d)],check=True,timeout=150)
            elapsed=cpu()-t;wall=time.perf_counter_ns()-w
            head=read(d/"head.json");cost=read(d/"cost.json")
            trace=[read(p) for p in sorted(d.glob("s*-c*.json"))]
            need([G.sha(raw(z)) for z in trace]==head["hashes"] and head["head"]==read(d/"restored.json")["head"],"checkpoint")
            if a=="none":
                base=trace
                need(G.evaluate(base)==q["baseline"],"R85G no-spend")
            info=evaluate(trace,base,k)
            if a in ("fixed","balanced","info"):need(info["extra"]==8*k,"full use")
            results[name]=dict(chain=head["head"],quality=info)
            put(out/f"{role}-{name}.json",trace)
            setup=read(d/"setup.json")["cpu_ns"]
            extra=cost["extra_cpu"]
            metrics[name]=dict(cpu_ns=elapsed,wall_ns=wall,setup_ns=setup,extra_ns=extra,
                rss_kib=cost["peak_rss_kib"],overruns=sum(v>CAP for v in extra),
                including_setup_over_budget=setup+sum(extra)>8*CAP)
            print(role,name,info["early_hits"],info["extra"],info["changed_scenarios"],metrics[name],flush=True)
    put(out/(role+".metrics.json"),metrics)
    put(out/(role+".json"),dict(archive=results,synthetic=synthetic(),price=str(COST),sensitivity=checks))

def audit(out):
    result=read(out/"sandbox.json")
    need(result==read(out/"independent.json") and test()==result["sensitivity"],"replication")
    archive=result["archive"]
    for role in G.ROLES:
        base=read(out/f"{role}-none-0.json")
        for a,k in SPECS:
            name=tag(a,k);rows=read(out/f"{role}-{name}.json")
            need(evaluate(rows,base,k)==archive[name]["quality"],"score")
            parent="0"*64
            for z in rows:
                need(z["parent"]==parent,"parent")
                parent=G.sha(raw(z))
            need(parent==archive[name]["chain"],"head")
    metric=[read(out/(r+".metrics.json")) for r in G.ROLES]
    def score(n):return F(archive[n]["quality"]["net"])
    lead="value_stop-5"
    better=all(score(lead)>score(n) for n in ("none-0","fixed-5","balanced-5","info-5"))
    safe=all(m[lead]["overruns"]==0 and not m[lead]["including_setup_over_budget"] for m in metric)
    put(out/"qualification.json",dict(decision="BOUNDED_SUPPORT" if better and safe else "NO_CHANGE",
        primary=lead,strict_net_gain=better,within_allowance=safe,price=str(COST),archive_cases=8,
        synthetic_per_law=512,common_targets=48,authority=False,adoption=False,activation=False))

if __name__=="__main__":
    op,d=sys.argv[1:];d=Path(d)
    if op=="audit":audit(d)
    elif op=="restore":G.restore(d)
    elif op in G.ROLES:run(op,d)
    else:
        a,k=op.split("-");execute(a,int(k),d)
