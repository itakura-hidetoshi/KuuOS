"""R85D controlled offline trial. Hidetoshi Itakura / 板倉英俊. Apache-2.0."""
import hashlib, importlib.util, itertools, json, os, resource, statistics, subprocess, sys, time
from fractions import Fraction as F
from pathlib import Path
here=Path(__file__).resolve()
root=here.parents[3]
paths={"original":root/"runtime/kuuos_native_active_self_organization_marginal_computation_v0_45.py",
       "candidate":here.with_name("r85d_candidate.py")}
def need(x):
    if not x: raise ValueError("R85D invariant")
def worker(arm):
    spec=importlib.util.spec_from_file_location("trial", paths[arm])
    m=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    def ident(x):return int(x[0]+3*x[1]+9*x[2])
    def probe(s,t):
        k=(13*ident(s)+17*ident(t)+salt)%19
        return ("BOTH_PRESERVED" if k==0 else ("NO_DATA","PRIMARY_LOST","SECONDARY_LOST")[k%3],k)
    def acquire(t,s):
        if s is not None:need(probe(s,t)[0]=="BOTH_PRESERVED")
        return F(ident(t)%3)
    pts=list(itertools.product(map(F,range(3)),repeat=3))
    dig=hashlib.sha256()
    cpu=wall=events=histories=rounds=0
    for salt,length in [(5,11),(7,17),(11,23)]:
        order=[pts[(salt*i+4)%27] for i in range(length)]
        for a,lam,mode in itertools.product((3,7,13), (F(1,333), F(1,37), F(1,9)),m.MODES):
            t=time.process_time_ns()
            w=time.perf_counter_ns()
            result=m.run(order,a,mode,lam,probe,acquire)
            wall+=time.perf_counter_ns()-w
            cpu+=time.process_time_ns()-t
            need(len(result["journal"])==length and all(e["execution_permission"] is False for e in result["journal"]))
            events+=length
            histories+=1
            rounds+=result["counts"]["ranking_rounds"]
            dig.update(json.dumps([salt,length,a,str(lam),mode,result],sort_keys=True,separators=(",",":"),allow_nan=False).encode()+b"\n")
            del result
    need((events,histories)==(918,54) and rounds>0)
    return dict(arm=arm,cpu=cpu,wall=wall,rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
                exact=dict(events=events,histories=histories,rounds=rounds,sha256=dig.hexdigest(),
                    caches=[f.cache_info()._asdict() for f in (m.bounds,m.gain_interval)]))

def suite(out,role):
    trials=[]
    for block in range(6):
        order=list(paths)
        if (block+int(role=="independent"))%2:order.reverse()
        row={}
        for arm in order:
            v=json.loads(subprocess.check_output([sys.executable,"-I","-B",str(here),arm]))
            need(v["arm"]==arm)
            row[arm]=v
            with (out/(role+".jsonl")).open("a") as f:print(json.dumps(v),file=f)
        trials.append(row)
    first=trials[0]["original"]["exact"]
    need(all(v["exact"]==first for r in trials for v in r.values()))
    ratios=[F(r["candidate"]["cpu"],r["original"]["cpu"]) for r in trials]
    rss={a:max(r[a]["rss"] for r in trials) for a in paths}
    met=statistics.median(ratios)<=F(95,100) and sum(q<1 for q in ratios)>=5 and rss["candidate"]*10<=rss["original"]*11
    summary=dict(role=role,ratios=list(map(float,ratios)),median_ratio=float(statistics.median(ratios)),
                 peak_rss_kib=rss,criterion_met=met,adoption=False,authority=False)
    print(json.dumps(summary))
    (out/(role+".metrics.json")).write_text(json.dumps(summary,sort_keys=True)+"\n")
    (out/(role+".json")).write_text(json.dumps(first,sort_keys=True)+"\n")
if __name__=="__main__":
    if sys.argv[1] in paths:print(json.dumps(worker(sys.argv[1])))
    else:suite(Path(sys.argv[1]),sys.argv[2])
