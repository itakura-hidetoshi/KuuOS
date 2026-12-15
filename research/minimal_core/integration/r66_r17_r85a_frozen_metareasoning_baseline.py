"""R85A diagnostic baseline of frozen R83/R84 functions; no candidate policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Only Python standard library. Each worker is a fresh process.
"""
import hashlib, importlib.util, itertools, json, os, platform, resource, statistics, subprocess, sys, time
from fractions import Fraction as F
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
PINS={
 "R83":("runtime/kuuos_native_active_self_organization_expected_net_computation_v0_44.py","7091103e5cb95830f8b63680c5f578bfdbdfecac",("saving","options")),
 "R84":("runtime/kuuos_native_active_self_organization_marginal_computation_v0_45.py","f404dda85411cc00616f878340194419f15ddf4a",("bounds","gain_interval"))}
TASKS=("R83_OPTIONS","R84_INTERVAL","R84_RANK")
MODES=("cold","warm","uncached")
RATIOS=(1,2,4,8,16,32)
LAM=(F(0),F(1,1000),F(1,400),F(1,10))
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False).encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def gitblob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def load(name,uncached=False):
    rel,pin,functions=PINS[name];path=ROOT/rel
    need(gitblob(path.read_bytes())==pin,"fixed source:"+name)
    spec=importlib.util.spec_from_file_location("r85a_"+name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    for fn in functions:
        obj=getattr(m,fn)
        need(hasattr(obj,"cache_info") and hasattr(obj,"cache_clear") and hasattr(obj,"__wrapped__"),"cache interface")
        if uncached:setattr(m,fn,obj.__wrapped__)
        else:obj.cache_clear()
    return m,functions
def grid():
    return list(itertools.product(RATIOS,range(1,5),range(1,5),(F(0),F(1,10),F(2),F(20)),range(1,5)))
def rank_inputs():
    target=(F(0),F(0),F(0))
    universe=[s for s in itertools.product((F(0),F(1),F(2)),repeat=3) if s!=target]
    histories=[{}, {g:(g%3,(g+1)%4) for g in range(1,8)}]
    return [(n,A,lam,mode,stats,universe[:size],target) for A,lam,size,n,mode,stats in itertools.product(
        RATIOS,LAM,(1,4,12,26),(1,2,4),("INTERVAL_EXACT","INTERVAL_COST_STOP"),histories)]
def task_inputs(task):
    if task=="R83_OPTIONS":return grid()
    if task=="R84_INTERVAL":return [(A,a,b,c,n,k) for A,a,b,c,n in grid() for k in range(n)]
    if task=="R84_RANK":return rank_inputs()
    raise ValueError("unknown task")
def calculate(task,m,inputs):
    if task=="R83_OPTIONS":return [m.options(n,a,b,A,c) for A,a,b,c,n in inputs]
    if task=="R84_INTERVAL":return [m.gain_interval(n,k,a,b,A,c) for A,a,b,c,n,k in inputs]
    return [m.rank(n,A,lam,mode,stats,pool,t) for n,A,lam,mode,stats,pool,t in inputs]
def normalize(task,rows,inputs):
    if task=="R83_OPTIONS":
        return [[str(v) for v in row] for row in rows],[str(q-d) for d,q,_,_ in rows]
    if task=="R84_INTERVAL":
        vals=[[str(l),str(u)] for l,u in rows]
        terminal=[]
        for row,key in zip(rows,inputs,strict=True):
            l,u=row
            need(l<=u,"interval")
            if key[-1]==key[-2]-1:
                need(l==u,"terminal")
                terminal.append(str(l))
        return vals,terminal
    # Rank trace is JSON-safe except returned source.
    return [[None if s is None else list(map(str,s)),r] for s,r in rows],None
def cache_stats(m,functions,mode):
    return None if mode=="uncached" else {f:getattr(m,f).cache_info()._asdict() for f in functions}
def timed(task,m,inputs):
    start_cpu=time.process_time_ns();start_wall=time.perf_counter_ns()
    rows=calculate(task,m,inputs)
    wall=time.perf_counter_ns()-start_wall;cpu=time.process_time_ns()-start_cpu
    return rows,dict(cpu_ns=cpu,wall_ns=wall)
def worker(task,mode):
    need(task in TASKS and mode in MODES,"worker domain")
    name="R83" if task=="R83_OPTIONS" else "R84"
    inputs=task_inputs(task);m,functions=load(name,mode=="uncached")
    warmup=None
    if mode=="warm":
        rows,warmup=timed(task,m,inputs);del rows
    before=cache_stats(m,functions,mode)
    rows,metrics=timed(task,m,inputs)
    after=cache_stats(m,functions,mode)
    vals,terminal=normalize(task,rows,inputs)
    delta=None if before is None else {f:{k:after[f][k]-before[f][k] for k in ("hits","misses")} for f in functions}
    output=dict(task=task,mode=mode,count=len(inputs),output_sha256=digest(vals),terminal_sha256=None if terminal is None else digest(terminal),
        warmup=warmup,metrics=metrics,cache_before=before,cache_after=after,cache_delta=delta,
        peak_rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)
    print(json.dumps(output,sort_keys=True),flush=True)
def summarize(reps):
    groups={}
    for task in TASKS:
        groups[task]={}
        rows=[r for r in reps if r["task"]==task]
        need(len(rows)==15 and len({r["output_sha256"] for r in rows})==1 and len({r["count"] for r in rows})==1,"exact same-task results")
        for mode in MODES:
            rs=[r for r in rows if r["mode"]==mode];need(len(rs)==5,"replicates")
            groups[task][mode]=dict(n=len(rs),cpu_median_ns=statistics.median(r["metrics"]["cpu_ns"] for r in rs),
                cpu_min_ns=min(r["metrics"]["cpu_ns"] for r in rs),cpu_max_ns=max(r["metrics"]["cpu_ns"] for r in rs),
                wall_median_ns=statistics.median(r["metrics"]["wall_ns"] for r in rs),
                peak_rss_median_kib=statistics.median(r["peak_rss_kib"] for r in rs),
                subprocess_wall_median_ns=statistics.median(r["subprocess_wall_ns"] for r in rs),
                warmup_cpu_median_ns=statistics.median(r["warmup"]["cpu_ns"] for r in rs) if mode=="warm" else None)
    r83=[r for r in reps if r["task"]=="R83_OPTIONS"];r84=[r for r in reps if r["task"]=="R84_INTERVAL"];rank=[r for r in reps if r["task"]=="R84_RANK"]
    need({r["count"] for r in r83}=={1536} and {r["count"] for r in r84}=={3840} and {r["count"] for r in rank}=={1152},"workload sizes")
    need(len({r["terminal_sha256"] for r in r83+r84})==1 and all(r["terminal_sha256"] is not None for r in r83+r84),"exact R83/R84 terminal equality")
    return groups
def cpu_model():
    try:
        for line in Path("/proc/cpuinfo").read_text().splitlines():
            if line.startswith("model name"):return line.split(":",1)[1].strip()
    except OSError:pass
    return "NO_DATA"
def suite(out):
    order=list(itertools.product(TASKS,MODES));reps=[]
    for block in range(5):
        shift=block%len(order)
        for task,mode in order[shift:]+order[:shift]:
            cmd=[sys.executable,"-I","-B",str(Path(__file__).resolve()),"worker",task,mode]
            start=time.perf_counter_ns()
            proc=subprocess.run(cmd,capture_output=True,text=True,check=False,timeout=240)
            wall=time.perf_counter_ns()-start
            need(proc.returncode==0,"worker failure "+task+" "+mode+" "+proc.stderr[-5000:])
            r=json.loads(proc.stdout);need(r["task"]==task and r["mode"]==mode,"worker identity")
            r.update(block=block,subprocess_wall_ns=wall);reps.append(r)
            print(json.dumps(r,sort_keys=True),flush=True)
    groups=summarize(reps)
    data=dict(status="R85A_BASELINE_MEASUREMENT_COMPLETE",scope="FROZEN_PURE_RECURRENCES_AND_SYNTHETIC_R84_RANK_ONLY",
        tested_head=os.environ.get("GITHUB_SHA","NO_DATA"),run_id=os.environ.get("GITHUB_RUN_ID","NO_DATA"),
        python=sys.version,platform=platform.platform(),cpu_model=cpu_model(),cpu_count=os.cpu_count(),source_pins=PINS,
        replicates=reps,summary=groups,same_task_exact_hashes=True,terminal_exact_R83_R84=True,
        actual_full_runtime_measured=False,real_cost_calibration="NO_DATA",authority=False,adoption=False,independent_runner_certified=False)
    with out.open("x") as f:json.dump(data,f,sort_keys=True,indent=2);f.write("\n")
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op=="worker":worker(*args)
    elif op=="suite":suite(Path(args[0]))
    else:raise ValueError("command")
