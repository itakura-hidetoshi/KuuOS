"""R85B1: frozen R83/R84 offline replay, baseline timing and separate profiling.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No optimization candidate; no external observation or whole native execution.
"""
import cProfile, hashlib, importlib.util, itertools, json, os, platform, pstats, random
import resource, statistics, subprocess, sys, time
from collections import Counter
from fractions import Fraction as F
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
E=ROOT/"research/minimal_core/evidence/integration"
D="central-core-native-r66-r17-"
A_DIR=E/(D+"r85a-frozen-metareasoning-baseline-49512457099-1")
SOURCES={
 "R83":("runtime/kuuos_native_active_self_organization_expected_net_computation_v0_44.py","7091103e5cb95830f8b63680c5f578bfdbdfecac",("saving","options")),
 "R84":("runtime/kuuos_native_active_self_organization_marginal_computation_v0_45.py","f404dda85411cc00616f878340194419f15ddf4a",("bounds","gain_interval")),
 "classifier":("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","9b45f63c4e9cd6f1471adc942c721f31fe9daf09",()),
}
REPORTS={
 "R75":("r75-global-optimal-face-49468272830-1","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","R75_SANDBOX_PASS"),
 "R75I":("r75-global-optimal-face-independent-49468813352-1","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","R75_INDEPENDENT_PASS"),
 "R76":("r76-adaptive-optimal-face-49469823742-1","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","R76_SANDBOX_PASS"),
 "R76I":("r76-adaptive-optimal-face-independent-49470533665-1","r76-independent-normal.json","1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c","0624a8ef5f2b85b6eda07beeadd7174f0ed85f99","e218a190d98de40318c79d7d8a5ed0d435713fa8","R76_INDEPENDENT_PASS"),
 "R83":("r83-expected-net-computation-49492633342-1","r83-normal.json","d099f86dbb34680176ce0aecce24b421b95bbd4edfd91702ba053180157999ca","f8283dd80a3e8441580c868fa946b0f10969dd8f","2ea24410be9d6a56ed38975bb5fdd96de6ff5b4a","R83_SANDBOX_PASS"),
 "R83I":("r83-expected-net-computation-independent-49503835842-1","r83-independent-normal.json","d70ee7e6908ffaa0b5a88f606e750d380956effa9f894a06f0ba17d825ddda2f","6725b96fc266269f4f7f5fd2fcdc2b461bce0fed","f8f1c9cd1c76251ae1620d4c3b2f1f7969ca2cc1","R83_INDEPENDENT_PASS"),
 "R84":("r84-adaptive-marginal-computation-49505932789-1","r84-normal.json","9b20adc051c50a0a05e2ac73f4320ab5cc3192afc048ae0ef8552a7a296e04c4","e7dc61004d1e6648e75532122e1356800410aed6","56dc51575066345d079de9d4ee80bf47b731668d","R84_SANDBOX_PASS"),
 "R84I":("r84-adaptive-marginal-computation-independent-49509135290-1","r84-independent-normal.json","0c91a78b5d38f2b8fcfe4674d642f2c0c4f5174be04b7a56a60222e01de5007f","b8cf4d12f17838ddaee44153cc6ee411755758b8","4137698ff02ae0b33997f388110e377fdc35bc40","R84_INDEPENDENT_PASS"),
}
RATIOS=(1,2,4,8,16,32)
LAMS=(F(0),F(1,1000),F(1,400),F(1,10))
SPECS=tuple((ax,rev) for ax in itertools.permutations(range(3)) for rev in (False,True))
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"

def need(ok,why):
    if not ok:raise ValueError("R85B1:"+str(why))
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False).encode()
def put(path,x):
    with path.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def read_pinned(path,pin):
    b=path.read_bytes();need(blob(b)==pin,"blob pin "+str(path));return b
def load(name):
    rel,pin,_=SOURCES[name];path=ROOT/rel;read_pinned(path,pin)
    spec=importlib.util.spec_from_file_location("r85b1_"+name,path)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def report(name):
    d,n,h,pre,final,status=REPORTS[name];p=E/(D+d)
    a=json.loads(read_pinned(p/"receipt.json",pre))
    b=json.loads(read_pinned(p.with_name(p.name+"-final-audit")/"receipt.json",final))
    need(b["status"]==status and b["observed_main"]==(HIST if name in ("R75","R75I") else MAIN),"final scope "+name)
    need(b["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"historical final steps "+name)
    v=(p/n).read_bytes()
    need(sha(v)==h==a["files"][n] and v==(p/n.replace("normal","optimized")).read_bytes(),"report bytes "+name)
    z=json.loads(v);need(z["authority"] is False and z["execution_permission"] is False,"authority "+name)
    return p,z,a
def read_case(p,a,prefix,i,expected_hash):
    name=prefix+"-normal-case-%02d.json"%i;b=(p/name).read_bytes()
    need(sha(b)==expected_hash==a["files"][name] and b==(p/name.replace("normal","optimized")).read_bytes(),"case bytes "+name)
    return json.loads(b)
def snapshot(m,name):
    return {f:getattr(m,f).cache_info()._asdict() for f in SOURCES[name][2]}
def now():return time.process_time_ns(),time.perf_counter_ns()
def elapsed(t):
    c,w=now();return dict(cpu_ns=c-t[0],wall_ns=w-t[1])
def add(a,b):
    for k in ("cpu_ns","wall_ns"):a[k]+=b[k]
def blank():return dict(cpu_ns=0,wall_ns=0)
def environment():
    model="NO_DATA"
    try:
        for s in Path("/proc/cpuinfo").read_text().splitlines():
            if s.startswith("model name"):model=s.split(":",1)[1].strip();break
    except OSError:pass
    return dict(python=sys.version,platform=platform.platform(),cpu_model=model,cpu_count=os.cpu_count())
def compare_a(new_path,out):
    old=json.loads(read_pinned(A_DIR/"baseline-results.json","1254f48870b9cf3699724acbf5cd13616a764209"))
    receipt=json.loads(read_pinned(A_DIR/"receipt.json","7fac1f177369abd1a21d0975a04f3a0bb3be2c09"))
    need(receipt["status"]=="R85A_BASELINE_MEASUREMENT_PASS" and receipt["files"]["baseline-results.json"]==sha((A_DIR/"baseline-results.json").read_bytes()),"A binding")
    new=json.loads(new_path.read_bytes())
    for v in (old,new):
        need(v["status"]=="R85A_BASELINE_MEASUREMENT_COMPLETE" and v["same_task_exact_hashes"] and v["terminal_exact_R83_R84"] and len(v["replicates"])==45,"A replication scope")
    def rows(x):return {(r["task"],r["mode"],r["block"]):r for r in x["replicates"]}
    a,b=rows(old),rows(new);need(len(a)==len(b)==45 and a.keys()==b.keys(),"A domain")
    fields=("count","output_sha256","terminal_sha256","cache_before","cache_after","cache_delta")
    for k in a:need(all(a[k][f]==b[k][f] for f in fields),"A exact replicate "+str(k))
    put(out,dict(status="R85A_REPLICATION_SEMANTIC_MATCH",matched=45,old_run_id=old["run_id"],new_run_id=new["run_id"],
        old_environment={k:old[k] for k in ("python","platform","cpu_model","cpu_count")},
        new_environment={k:new[k] for k in ("python","platform","cpu_model","cpu_count")},
        old_summary=old["summary"],new_summary=new["summary"],timing_equality_required=False,authority=False,adoption=False))

def worker(name,kind,out):
    need(name in ("R83","R84") and kind in ("full","subset","profile"),"worker domain")
    start=now();m=load(name);p=load("classifier");j=p.reader();a=j.parent_reader()
    p75,M,m75=report("R75");_,A,_=report("R75I");_,B,_=report("R76");_,I,_=report("R76I")
    q,Z,qrec=report(name);_,V,_=report(name+"I")
    need(A["case_hashes"]==[x["sha256"] for x in M["case_index"]],"R75 independent scope")
    need(I["sandbox_result_sha256"]==REPORTS["R76"][2] and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"R76 independent scope")
    need(V["sandbox_result_sha256"]==REPORTS[name][2] and V["exact_journal_events"]==373248 and V["exact_full_journal_hashes"]==13824,"runtime independent scope")
    need(all(V[k]==Z[k] for k in ("counts","action_counts","planning_work_proxy_counts","hypothetical_augmented_costs")),"independent aggregate match")
    need(all(len(t)==24 for t in (M["case_index"],A["support_certificates"],B["scenarios"],I["case_hashes"],Z["case_index"],V["scenario_proofs"])),"scenario count")
    modes=tuple(m.MODES);names=tuple((mode,A0,lam) for mode in modes for A0 in RATIOS for lam in LAMS)
    need(len(names)==48 and list(modes)==Z["modes"] and list(RATIOS)==Z["ratios"] and list(map(str,LAMS))==Z["lambdas"],"runtime domain")
    keys=[mode+":"+str(A0)+":"+str(lam) for mode,A0,lam in names]
    cnt={k:Counter() for k in keys};acts={k:Counter() for k in keys}
    work=Counter();costs={k:F(0) for k in keys};timing={k:blank() for k in keys}
    initial=elapsed(start);initial_cache=snapshot(m,name)
    need(all(v["currsize"]==0 and v["hits"]==v["misses"]==0 for v in initial_cache.values()),"cold cache")
    prof=cProfile.Profile() if kind=="profile" else None
    all_digest=hashlib.sha256();subset_digest=hashlib.sha256();records=[];histories=events=0
    for i in range(24):
        prep=now()
        im=M["case_index"][i];iz=Z["case_index"][i];iv=V["scenario_proofs"][i]
        row=read_case(p75,m75,"r75",i,im["sha256"])
        old=read_case(q,qrec,name.lower(),i,iz["sha256"])
        c=A["support_certificates"][i];b=B["scenarios"][i]
        sid=row["scenario_id"]
        need(im["index"]==iz["index"]==iv["index"]==i and len({sid,im["scenario_id"],iz["scenario_id"],iv["scenario_id"],c["scenario_id"],b["scenario_id"],old["scenario_id"]})==1,"scenario binding")
        need(iz["sha256"]==iv["case_sha256"] and [j.h(o) for o in old["orders"]]==iv["order_hashes"] and j.h(b["transitions"])==I["case_hashes"][i],"independent case bytes")
        C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(z["source"]),j.k(z["target"])):z for z in b["transitions"]}
        need(len(C)==27 and S.keys()==C.keys() and len(R)==len(b["transitions"])==702 and set(R)=={(s,t) for s in C for t in C if s!=t},"context relation")
        def probe(s,t):return p.classify(R[s,t],*C[t])
        def acquire(t,s):
            v,x,o=C[t]
            if s is None:
                need(F(S[t]["parent_value"])==v and F(S[t]["minimum_exposure"])==x and max(j.k(S[t]["candidate_risk"]))==v,"fallback certificate")
            else:need(probe(s,t)[0]=="BOTH_PRESERVED","reuse certificate")
            return o
        need(len(old["orders"])==12,"order count")
        orders=[]
        for oi,(ax,rev) in enumerate(SPECS):
            ref=old["orders"][oi]
            need(ref["axes"]==list(ax) and ref["reverse"]==rev and set(ref["runs"])==set(keys),"order domain")
            if kind=="full" or oi==i%12:orders.append((oi,sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev),ref["runs"]))
        preparation=elapsed(prep);rt=blank();verify=blank();scenarios_digest=hashlib.sha256()
        before=snapshot(m,name);count=0;scenario_events=0;scenario_work=0
        for oi,order,expected in orders:
            for mode,A0,lam in names:
                key=mode+":"+str(A0)+":"+str(lam)
                t0=now()
                if prof is not None:prof.enable()
                try:x=m.run(order,A0,mode,lam,probe,acquire)
                finally:
                    if prof is not None:prof.disable()
                tm=elapsed(t0);add(rt,tm);add(timing[key],tm)
                t1=now();h=j.h(x);ref=expected[key]
                need(h==ref["full_journal_sha256"] and x["counts"]==ref["counts"] and x["action_counts"]==ref["action_counts"] and x["planning_work_proxy"]==ref["planning_work_proxy"] and F(x["augmented_cost"])==F(ref["augmented_cost"]),f"history mismatch {name} {i} {oi} {key}")
                need(len(x["journal"])==x["counts"]["events"]==27 and all(z["execution_permission"] is False for z in x["journal"]),"event and authority")
                data=raw((i,oi,key,h))+b"\n";all_digest.update(data);scenarios_digest.update(data)
                if oi==i%12:subset_digest.update(data)
                cnt[key].update(x["counts"]);acts[key].update(x["action_counts"])
                work[key]+=x["planning_work_proxy"];costs[key]+=F(x["augmented_cost"])
                count+=1;scenario_events+=27;scenario_work+=x["planning_work_proxy"];add(verify,elapsed(t1))
        histories+=count;events+=scenario_events
        records.append(dict(index=i,scenario_id=sid,histories=count,events=scenario_events,work_proxy=scenario_work,
            history_sha256=scenarios_digest.hexdigest(),preparation=preparation,runtime=rt,comparison_hash=verify,cache_before=before,cache_after=snapshot(m,name),
            peak_rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss))
    need((histories,events)==((13824,373248) if kind=="full" else (1152,31104)),"worker coverage")
    if kind=="full":
        for k,(mode,A0,lam) in zip(keys,names,strict=True):
            need(dict(cnt[k])==V["counts"][k] and dict(acts[k])==V["action_counts"][k] and work[k]==V["planning_work_proxy_counts"][k] and costs[k]==F(V["hypothetical_augmented_costs"][str(A0)+":"+str(lam)][mode]),"aggregate "+k)
    totals={k:blank() for k in ("preparation","runtime","comparison_hash")}
    for r in records:
        for k in totals:add(totals[k],r[k])
    result=dict(status="R85B1_WORKER_PASS",runtime=name,kind=kind,environment=environment(),initialization=initial,
        histories=histories,events=events,history_sha256=all_digest.hexdigest(),subset_sha256=subset_digest.hexdigest(),
        full_aggregate_matched=kind=="full",phase_totals=totals,scenarios=records,initial_cache=initial_cache,final_cache=snapshot(m,name),
        mode_costs={k:str(costs[k]) for k in keys},mode_work_proxy=dict(work),mode_timings=timing,mode_counts={k:dict(cnt[k]) for k in keys},
        peak_rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,profiled=prof is not None,
        full_native_cycle_executed=False,external_observation=False,authority=False,adoption=False)
    if prof is not None:
        file=out.with_suffix(".prof");prof.dump_stats(str(file));ps=pstats.Stats(prof)
        result["profile_file_sha256"]=sha(file.read_bytes())
        result["profile_functions"]=[dict(file=k[0],line=k[1],function=k[2],primitive_calls=v[0],calls=v[1],self_seconds=v[2],cumulative_seconds=v[3]) for k,v in sorted(ps.stats.items(),key=lambda kv:(-kv[1][2],kv[0]))]
    put(out,result)
    print(json.dumps(dict(runtime=name,kind=kind,histories=histories,events=events,phase_totals=totals,history_sha256=result["history_sha256"]),sort_keys=True),flush=True)

def suite(out):
    rng=random.Random(8515);jobs=[]
    order=["R83","R84"];rng.shuffle(order);jobs.extend((name,"full",0) for name in order)
    for block in range(5):
        order=["R83","R84"];rng.shuffle(order);jobs.extend((name,"subset",block) for name in order)
    order=["R83","R84"];rng.shuffle(order);jobs.extend((name,"profile",0) for name in order)
    seen=[]
    for name,kind,block in jobs:
        f=out/f"{name.lower()}-{kind}-{block}.json";start=now()
        proc=subprocess.run([sys.executable,"-I","-B",str(Path(__file__).resolve()),"worker",name,kind,str(f)],capture_output=True,text=True,check=False,timeout=900)
        wall=elapsed(start)["wall_ns"]
        (f.with_suffix(".log")).write_text(proc.stdout+"\n"+proc.stderr)
        print(proc.stdout,proc.stderr,flush=True)
        need(proc.returncode==0,"subprocess "+str((name,kind,block)))
        z=json.loads(f.read_bytes());need(z["status"]=="R85B1_WORKER_PASS" and z["runtime"]==name and z["kind"]==kind,"worker identity")
        seen.append(dict(runtime=name,kind=kind,block=block,file=f.name,sha256=sha(f.read_bytes()),subprocess_wall_ns=wall,
            histories=z["histories"],events=z["events"],history_sha256=z["history_sha256"],subset_sha256=z["subset_sha256"],phase_totals=z["phase_totals"],
            peak_rss_kib=z["peak_rss_kib"]))
    need(len(seen)==14,"worker count");summary={}
    for name in ("R83","R84"):
        full=[r for r in seen if r["runtime"]==name and r["kind"]=="full"]
        small=[r for r in seen if r["runtime"]==name and r["kind"]=="subset"]
        prof=[r for r in seen if r["runtime"]==name and r["kind"]=="profile"]
        need(len(full)==len(prof)==1 and len(small)==5,"scope")
        need(all(r["history_sha256"]==r["subset_sha256"]==full[0]["subset_sha256"] for r in small+prof),"subset exact replay")
        summary[name]=dict(full=full[0],subset_cpu_ns=[r["phase_totals"]["runtime"]["cpu_ns"] for r in small],
            subset_cpu_median_ns=statistics.median(r["phase_totals"]["runtime"]["cpu_ns"] for r in small),profile=prof[0])
    put(out/"replay-summary.json",dict(status="R85B1_FROZEN_OFFLINE_REPLAY_PASS",run_id=os.environ.get("GITHUB_RUN_ID","NO_DATA"),
        tested_head=os.environ.get("GITHUB_SHA","NO_DATA"),workers=seen,summary=summary,full_histories=27648,full_events=746496,
        repeated_subset_workers=10,profile_workers=2,subset_matches_full=True,all_historical_journal_hashes_matched=True,
        performance_certified=False,actual_full_runtime_measured=False,external_observation=False,real_cost_calibration="NO_DATA",authority=False,adoption=False))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op=="compare-a":compare_a(*(Path(x).resolve() for x in args))
    elif op=="worker":worker(args[0],args[1],Path(args[2]).resolve())
    elif op=="suite":suite(Path(args[0]).resolve())
    else:raise ValueError("command")
