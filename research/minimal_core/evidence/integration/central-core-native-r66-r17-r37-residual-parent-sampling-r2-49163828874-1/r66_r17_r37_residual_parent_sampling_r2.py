"""R37 R2: lower-cost exact supervisor reads; retain all original checks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Fixed research candidate only. Not a production supervisor or policy change.
"""
import hashlib,importlib.util,json,os,subprocess,sys,tempfile,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
R1="r66_r17_r37_residual_parent_sampling.py"
R1_BLOB="7e592d92b4bb364fd096a7080a8d53ceb09bd08d"
METER="research/minimal_core/integration/r37_whole_worker_observation.py"
METER_BLOB="7fcfc2cc20f27376f0feb7fff7b12341ff511351"
R1_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r37-residual-parent-sampling-49138754960-1"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
LIMITS=dict(cpu_usec=175000000,wall_ns=240000000000)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,active_now=False,future_only=True,current_reads_skipped=False,
 qualification_results_cached=False,optimization_selected=None)
def need(ok,why):
    if not ok:raise ValueError("R37R2:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    path=Path(path)
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes())==pin,"source:"+path.name)
    spec=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    return m
def prior():return load(HERE.with_name(R1),R1_BLOB,"r37r2_original")
def monitor(root):
    q=prior()
    need(q.rev(root,"HEAD")==ROOT and q.rev(root,"HEAD^{tree}")==TREE,"root")
    return load(root/METER,METER_BLOB,"r37r2_monitor")
def audit(repo,z30,z36,zr1,runfile,logfile,out):
    q=prior();q.audit(repo,z30,z36,out)
    old=out/"r37-r1-zip-audit.json"
    q.final(repo,zr1,"85c37b000d2bd6c0e058775a82a6f5631636482a",R1_E,
         "519b85d369c1a4c5fb1fa5537b97f809bb3972b8","816f3170ab2a0153f1e8583db629b05a917638c26d805da2c719dc23a05a0523",old)
    need(read(old)["exact_member_count"]==126,"old_member_count")
    d=repo/(R1_E+"-final-audit");raw=(d/"receipt.json").read_bytes();f=json.loads(raw)
    need(blob(raw)=="29154562a64912d39300282daf74a9c0240236ae" and f["status"]=="R37_SAMPLE_EVIDENCE_REPAIR_FAILURE"
         and f["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success")
         and f["residual_parent_observation_certified"] is False
         and set(f["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in f["files"].items()),"old_final_receipt")
    run=read(runfile);log=logfile.read_bytes()
    need(run["id"]==49138754960 and run["head_sha"]=="f19e47c2f0a4753fafb7a8290b982a5ea224cf7b"
         and run["status"]=="completed" and run["conclusion"]=="failure"
         and b"ValueError: R37:resource_or_worker" in log,"original_failure")
    with zipfile.ZipFile(zr1) as z:
        rb=z.read("receipt.json");r=json.loads(rb)
        need(blob(rb)=="db6c150b65aed3ec8b47ce772ada9f5af5a1ded5" and r["steps"]==dict(AUDIT="skipped",BIND="success",RETRY="failure",STAGE="success"),"old_steps")
        need("result.json" not in z.namelist(),"no_old_sampling_result")
        b=z.read("original/normal/meter.json");m=json.loads(b)
        need(blob(b)=="69e36e68c484add99740dc276270d4c589ee8b15" and m["limits"]==LIMITS
             and m["cpu_delta"]["usage_usec"]==104888365 and m["monitor_cpu_usec"]==5392411
             and m["total_observed_cpu_usec"]==110280776==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"]
             and m["elapsed_ns"]==103691950763 and m["refusal"] is None and m["drained"] is True
             and m["result"]=="OBSERVED_RESEARCH_ONLY" and m["exit_code"]==0
             and m["monitor_cpu_usec"]>5000000 and m["total_observed_cpu_usec"]<=180000000
             and m["elapsed_ns"]<=240000000000,"old_monitor_only_obstruction")
        q0=json.loads(z.read("original/normal/sampling.json"));w=json.loads(z.read("original/normal/r30-worker.json"))
        need(q0["status"]=="PASS" and q0["profile"] is None and w["original_R36_oracle"] is True
             and w["aliases"][0]["stats"]["root_hits"]==2238,"old_worker_scope")
        ref=read(out/"r37-prior.json")["R30_reference"]["normal-1"]
        pre="original/normal/live-normal/"
        sem={n[len(pre):]:sha(z.read(n)) for n in z.namelist()
             if n.startswith(pre) and Path(n).name!="resource-measurements.json"}
        need(len(sem)==ref["semantic_members"]==106
             and sha(json.dumps(sem,**q.KW).encode())==ref["semantic_sha256"],"old_semantics_exact")
    put(out/"r37-r1-obstruction.json",dict(status="R37_R1_MONITOR_CPU_OBSTRUCTION_REAUDITED",
        original_conclusion="failure",members=126,semantic_members=106,source_log_sha256=sha(log),
        monitor_cpu_usec=m["monitor_cpu_usec"],monitor_limit_usec=5000000,
        worker_cpu_usec=m["cpu_delta"]["usage_usec"],total_cpu_usec=m["total_observed_cpu_usec"],
        original_sampler_runs=0,**FLAGS))
def bytes_all(path):
    fd=os.open(path,os.O_RDONLY|os.O_CLOEXEC)
    try:
        parts=[]
        while True:
            b=os.read(fd,65536)
            if not b:break
            parts.append(b)
        return b"".join(parts)
    finally:os.close(fd)
def install_fast(m):
    original=(m.table,m.identity,m.sample)
    def table(path):
        rows={}
        for line in bytes_all(path).decode("utf-8").splitlines():
            k,v=line.split()
            m.need(k not in rows and v.isdecimal(),"r37_counter_domain")
            rows[k]=int(v)
        return rows
    def identity(pid):
        p="/proc/"+str(pid)
        stat=bytes_all(p+"/stat").decode("utf-8").rsplit(")",1)[1].split()
        return dict(pid=pid,start_ticks=int(stat[19]),ppid=int(stat[1]),
                    cgroup=bytes_all(p+"/cgroup").decode("utf-8").strip(),
                    argv_sha256=m.h(bytes_all(p+"/cmdline")))
    def sample(group,identities,rootpid):
        expected="0::/"+group.name
        for pid in (int(x) for x in bytes_all(str(group)+"/cgroup.procs").decode("utf-8").split()):
            try:row=identity(pid)
            except (FileNotFoundError,ProcessLookupError):continue
            m.need(row["cgroup"]==expected,"r37_membership_mismatch")
            key=(pid,row["start_ticks"])
            if key not in identities or pid!=rootpid:identities[key]=row
    m.table,m.identity,m.sample=table,identity,sample
    return original
def restore_fast(m,original):
    m.table,m.identity,m.sample=original
def mechanism(root,out,uid,gid,home,py):
    need(os.geteuid()==0 and uid>0 and gid>0,"mechanism_privilege")
    m=monitor(root);obs=m.observation
    refs=(m.table,m.identity,m.sample)
    orig_identity=m.identity
    original=orig_identity(os.getpid())
    with tempfile.TemporaryDirectory(prefix="r37r2-table-") as tmp:
        p=Path(tmp)/"table";p.write_text("usage_usec 123\nuser_usec 100\nsystem_usec 23\n")
        table0=m.table(p)
        saved=install_fast(m)
        try:
            need(saved==refs and m.identity(os.getpid())==original and m.table(p)==table0,"exact_read_helpers")
            for bad in ("a 1\na 2\n","a -1\n","a not_decimal\n"):
                p.write_text(bad)
                for fn in (refs[0],m.table):
                    try:fn(p)
                    except m.Hold:pass
                    else:need(False,"counter_rejection")
            # Test actual process identities without storing raw command lines.
            n=300
            timings={}
            for label,fn in (("original",orig_identity),("direct",m.identity)):
                t=time.process_time_ns()
                for _ in range(n):need(fn(os.getpid())==original,"repeated_identity")
                timings[label]=time.process_time_ns()-t
        finally:restore_fast(m,saved)
    fixtures={
        "success":("import subprocess,sys;subprocess.run([sys.executable,'-I','-B','-c','import time;time.sleep(0.25)'],check=True)",dict(cpu_usec=5000000,wall_ns=5000000000),None),
        "cpu":("import time\nend=time.process_time()+2\nwhile time.process_time()<end:pass",dict(cpu_usec=20000,wall_ns=5000000000),"CPU_BUDGET"),
        "wall":("import time;time.sleep(10)",dict(cpu_usec=5000000,wall_ns=500000000),"WALL_BUDGET"),
        "nonzero":("raise SystemExit(9)",dict(cpu_usec=5000000,wall_ns=5000000000),"WORKER_NONZERO"),
    }
    cases={}
    for arm in ("original","direct"):
        if arm=="direct":saved=install_fast(m)
        try:
            need(m.observation is obs,"original_observation_unchanged")
            for name,(code,limits,reason) in fixtures.items():
                t=time.process_time_ns()
                a=m.observation(uid,gid,[py,"-I","-B","-c",code],str(root),home,limits)
                monitor_cpu=(time.process_time_ns()-t+999)//1000
                need(a["refusal"]==reason and a["drained"] is True and a["limits"]==limits
                     and a["usage_is_kernel_cumulative"] is True,"real_fixture_"+arm+"_"+name)
                if name=="success":need(a["exit_code"]==0 and a["descendants_observed"]>0,"descendant_witness")
                if name=="cpu":need(a["cpu_delta"]["usage_usec"]>limits["cpu_usec"],"actual_CPU_refusal")
                if name=="wall":need(a["elapsed_ns"]>limits["wall_ns"],"actual_wall_refusal")
                if name=="nonzero":need(a["exit_code"]==9,"actual_exit_refusal")
                cases[arm+"-"+name]=dict(refusal=a["refusal"],drained=a["drained"],exit_code=a["exit_code"],
                    cpu_usec=a["cpu_delta"]["usage_usec"],elapsed_ns=a["elapsed_ns"],
                    descendants_observed=a["descendants_observed"],monitor_cpu_usec=monitor_cpu)
        finally:
            if arm=="direct":restore_fast(m,saved)
    need((m.table,m.identity,m.sample)==refs and m.observation is obs,"monitor_helpers_restored")
    put(out,dict(status="R37_R2_MONITOR_MECHANISM_PASS",actual_cgroup_cases=cases,
         repeated_identity_comparisons=n,identity_cpu_ns=timings,exact_counter_refusals=True,
         original_observation_unchanged=True,poll_seconds=0.02,all_members_reobserved_each_poll=True,
         full_command_line_sha256_recomputed=True,monitor_helpers_restored=True,**FLAGS))
    os.chown(out,uid,gid)
def meter(root,out,mode,arm,uid,gid,home,py):
    q=prior();m=monitor(root)
    need(os.geteuid()==0 and mode in q.MODES and arm in q.ARMS,"meter_scope")
    # Same worker, same args, same observation function and timing limits.
    # Only the three read helpers change. No cached process identities.
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE.with_name(R1)),"worker",str(root),str(out),mode,arm]
    original=install_fast(m)
    try:
        start=time.process_time_ns()
        v=m.observation(uid,gid,argv,str(root),home,LIMITS)
        monitor_cpu=(time.process_time_ns()-start+999)//1000
    finally:restore_fast(m,original)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor_cpu,
             total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor_cpu,
             supervisor_read_helpers="direct_full_reads",poll_seconds=0.02,all_members_reobserved_each_poll=True)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY"
         and monitor_cpu<=5000000 and v["total_observed_cpu_usec"]<=180000000
         and v["elapsed_ns"]<=240000000000,"resource_or_worker")
def finish(out):
    need(read(out/"r37-r1-obstruction.json")["status"]=="R37_R1_MONITOR_CPU_OBSTRUCTION_REAUDITED","failure_audit")
    for mode in ("normal","optimized"):
        a=read(out/("monitor-selftest-"+mode+".json"))
        need(a["status"]=="R37_R2_MONITOR_MECHANISM_PASS" and len(a["actual_cgroup_cases"])==8,"mechanism")
    q=prior()
    # Keep the original R37 result and all its gates.
    q.finish(out)
    r=read(out/"result.json")
    monitors={}
    for mode in q.MODES:
        for arm in q.ARMS:
            m=read(out/arm/mode/"meter.json")
            need(m["supervisor_read_helpers"]=="direct_full_reads" and m["poll_seconds"]==0.02
                 and m["all_members_reobserved_each_poll"] is True and m["monitor_cpu_usec"]<=5000000,"new_monitor")
            monitors[mode+"-"+arm]=m["monitor_cpu_usec"]
    put(out/"r37-r2-result.json",dict(status="R37_R2_RESIDUAL_PARENT_OBSERVATION_COMPLETE",
        prior_result_sha256=sha((out/"result.json").read_bytes()),original_R37_result=r["status"],
        monitor_cpu_usec=monitors,original_poll_and_checks_retained=True,
        prior_R1_failure_retained=True,**FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="mechanism":mechanism(Path(a[0]).resolve(),Path(a[1]).resolve(),int(a[2]),int(a[3]),*a[4:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(Path(a[0]).resolve())
    elif op=="final":prior().final(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:6],Path(a[6]).resolve())
    else:raise ValueError("command")
