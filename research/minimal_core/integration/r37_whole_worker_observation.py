"""R37 candidate: Linux cgroup-v2 accounting of an isolated research worker.
Trusted CI supervisor only, not a privileged general-purpose runtime API.
The worker runs unprivileged in a separate network namespace and dedicated
root-owned cgroup. Historical evidence never grants current execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ctypes, hashlib, json, os, select, signal, sys, time, uuid
from pathlib import Path

FLAGS = dict(authority=False, execution_permission=False, host_invoked=False,
             native_mission_event=False, production_activation=False,
             current_compute_admission=False, active_now=False,
             current_native_execution_eligibility="HOLD", native_promotion="HOLD",
             production_resource_policy="HOLD", production_clock_validated=False,
             hard_preemption=False)
KEYS = ("usage_usec", "user_usec", "system_usec")
class Hold(RuntimeError): pass
def need(ok, why):
    if not ok: raise Hold(why)
def raw(x):
    return (json.dumps(x, sort_keys=True, separators=(",", ":"), allow_nan=False)+"\n").encode()
def h(b):
    return hashlib.sha256(b).hexdigest()
def table(path):
    rows = {}
    for line in path.read_text().splitlines():
        k, v = line.split()
        need(k not in rows and v.isdecimal(), "r37_counter_domain")
        rows[k] = int(v)
    return rows
def counters(group):
    rows = table(group/"cpu.stat")
    need(all(k in rows for k in KEYS), "r37_missing_cpu_counter")
    return {k: rows[k] for k in KEYS}
def delta(before, after):
    need(set(before)==set(after)==set(KEYS), "r37_counter_keys")
    need(all(type(before[k]) is int and type(after[k]) is int and
             0 <= before[k] <= after[k] for k in KEYS), "r37_counter_regression")
    return {k: after[k]-before[k] for k in KEYS}
def identity(pid):
    p = Path("/proc")/str(pid)
    stat = (p/"stat").read_text().rsplit(")", 1)[1].split()
    return dict(pid=pid, start_ticks=int(stat[19]), ppid=int(stat[1]),
                cgroup=(p/"cgroup").read_text().strip(),
                argv_sha256=h((p/"cmdline").read_bytes()))
def populated(group):
    n=table(group/"cgroup.events").get("populated")
    need(n in (0,1), "r37_population")
    return n
def sample(group, identities, rootpid):
    for pid in (int(x) for x in (group/"cgroup.procs").read_text().split()):
        try: row=identity(pid)
        except (FileNotFoundError, ProcessLookupError): continue
        need(row["cgroup"]=="0::/"+group.name, "r37_membership_mismatch")
        key=(pid,row["start_ticks"])
        if key not in identities: identities[key]=row
        elif pid!=rootpid: identities[key]=row
def observation(uid, gid, argv, cwd, home, limits):
    need(os.geteuid()==0 and uid>0 and gid>0, "r37_supervisor_privilege")
    need(type(limits["cpu_usec"]) is int and 0<limits["cpu_usec"]<=240_000_000 and
         type(limits["wall_ns"]) is int and 0<limits["wall_ns"]<=240_000_000_000,
         "r37_budget_domain")
    mount=Path("/sys/fs/cgroup")
    need((mount/"cgroup.controllers").is_file(), "r37_cgroup_v2_required")
    group=mount/("kuuos-r37-"+uuid.uuid4().hex)
    group.mkdir(mode=0o755)
    pid=None; status=None; reason=None; identities={}; before=None; after=None
    start=time.monotonic_ns(); wall0=time.time_ns()
    try:
        need((group/"cgroup.kill").is_file(), "r37_cgroup_kill_missing")
        need(group.stat().st_uid==0 and not group.stat().st_mode&0o022 and
             (group/"cgroup.procs").stat().st_uid==0 and
             not (group/"cgroup.procs").stat().st_mode&0o022, "r37_not_supervisor_owned")
        need(populated(group)==0, "r37_initial_population")
        before=counters(group)
        ready_r,ready_w=os.pipe(); go_r,go_w=os.pipe()
        pid=os.fork()
        if pid==0:
            try:
                os.close(ready_r); os.close(go_w)
                (group/"cgroup.procs").write_text(str(os.getpid()))
                os.setgroups([]); os.setgid(gid); os.setuid(uid)
                libc=ctypes.CDLL(None,use_errno=True)
                if libc.prctl(38,1,0,0,0)!=0: raise OSError(ctypes.get_errno(),"no_new_privs")
                if os.getuid()!=uid or os.geteuid()!=uid or os.getegid()!=gid: raise Hold("drop_uid")
                # No GH token, credential helper, inherited Python path or sudo authorization.
                env={"HOME":home,"PATH":"/usr/local/bin:/usr/bin:/bin","LANG":"C.UTF-8",
                     "PYTHONDONTWRITEBYTECODE":"1"}
                os.chdir(cwd)
                os.write(ready_w,b"R"); os.close(ready_w)
                if os.read(go_r,1)!=b"G": raise Hold("no_start")
                os.close(go_r)
                os.execve(argv[0],argv,env)
            except BaseException as exc:
                print("R37 worker startup refusal:",repr(exc),file=sys.stderr,flush=True)
                os._exit(127)
        os.close(ready_w); os.close(go_r)
        try:
            need(select.select([ready_r],[],[],10)[0] and os.read(ready_r,1)==b"R", "r37_worker_start")
            root=identity(pid)
            need(root["cgroup"]=="0::/"+group.name and populated(group)==1, "r37_worker_membership")
            status_text=(Path("/proc")/str(pid)/"status").read_text().splitlines()
            need("NoNewPrivs:\t1" in status_text, "r37_no_new_privs")
            identities[(pid,root["start_ticks"])]=root
            os.write(go_w,b"G")
        finally:
            os.close(ready_r); os.close(go_w)
        while True:
            sample(group,identities,pid)
            if status is None:
                w,s=os.waitpid(pid,os.WNOHANG)
                if w: status=os.waitstatus_to_exitcode(s)
            now=time.monotonic_ns()
            used=delta(before,counters(group))
            if status is not None and status!=0: reason="WORKER_NONZERO"; break
            if used["usage_usec"]>limits["cpu_usec"]: reason="CPU_BUDGET"; break
            if now-start>limits["wall_ns"]: reason="WALL_BUDGET"; break
            if status is not None and populated(group)==0: break
            time.sleep(.02)
        if reason: (group/"cgroup.kill").write_text("1")
        drain=time.monotonic_ns()+10_000_000_000
        while populated(group)!=0 and time.monotonic_ns()<drain: time.sleep(.02)
        need(populated(group)==0,"r37_group_not_drained")
        if status is None:
            _,s=os.waitpid(pid,0);status=os.waitstatus_to_exitcode(s)
        after=counters(group); elapsed=time.monotonic_ns()-start; wall1=time.time_ns()
        used=delta(before,after)
        if reason is None and used["usage_usec"]>limits["cpu_usec"]: reason="CPU_BUDGET"
        if reason is None and elapsed>limits["wall_ns"]: reason="WALL_BUDGET"
        if reason is None and wall1<wall0: reason="WALL_CLOCK_REGRESSION"
        if reason is None and status!=0: reason="WORKER_NONZERO"
        need(used["usage_usec"]>0,"r37_zero_cpu")
        rows=sorted(identities.values(),key=lambda x:(x["pid"],x["start_ticks"]))
        if reason is None and not any(x["pid"]!=pid for x in rows): reason="NO_DESCENDANT_WITNESS"
        return dict(schema="kuuos-r37-cgroup-observation-v1",
                    result="OBSERVED_RESEARCH_ONLY" if reason is None else "HOLD",
                    refusal=reason, scope="dedicated_cgroup_v2_invocation_including_descendants",
                    boot_id=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
                    kernel=os.uname().release, cgroup=group.name, inode=group.stat().st_ino,
                    root_identity=root, members_sampled=rows, descendants_observed=sum(x["pid"]!=pid for x in rows),
                    start_cpu=before,end_cpu=after,cpu_delta=used,elapsed_ns=elapsed,
                    start_wall_ns=wall0,end_wall_ns=wall1,limits=limits,
                    drained=True,exit_code=status,usage_is_kernel_cumulative=True,
                    membership_samples_are_not_exhaustive=True,**FLAGS)
    finally:
        if pid is not None and status is None:
            try:
                if populated(group): (group/"cgroup.kill").write_text("1")
                # Covers startup failure before the child joined the cgroup.
                try: os.kill(pid,signal.SIGKILL)
                except ProcessLookupError: pass
                os.waitpid(pid,0)
            except ChildProcessError: pass
        if populated(group): (group/"cgroup.kill").write_text("1")
        until=time.monotonic_ns()+10_000_000_000
        while populated(group) and time.monotonic_ns()<until: time.sleep(.02)
        need(populated(group)==0,"r37_cleanup_population")
        group.rmdir()

# This CLI is restricted to the fixed R36 research replay or local non-effect
# fault fixtures. It does not expose a command execution endpoint.
def main():
    uid,gid=int(sys.argv[1]),int(sys.argv[2])
    root=Path(sys.argv[3]).resolve(); out=Path(sys.argv[4]).resolve()
    mode=sys.argv[5]; home=sys.argv[6]; py=sys.argv[7]
    need(mode in ("normal","optimized","cpu","wall","nonzero"),"r37_mode")
    need(Path(py).is_absolute() and Path(py).is_file(),"r37_python")
    args=[py,"-I","-B"]
    if mode=="optimized": args+=["-O"]
    limits=dict(cpu_usec=180_000_000,wall_ns=240_000_000_000)
    if mode in ("normal","optimized"):
        probe=root/"research/minimal_core/integration/reconcile_native_integration_v9_r21_r36_independent.py"
        args+=["-c",'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',str(root),str(probe),str(root),str(out/("live-"+mode))]
    else:
        fixture={
            "cpu":"import time\nend=time.process_time()+2\nwhile time.process_time()<end: pass",
            "wall":"import time; time.sleep(10)",
            "nonzero":"raise SystemExit(9)"
        }[mode]
        # Real child process (and actual cgroup counters), not a mock.
        args+=["-c",fixture]
        if mode=="cpu": limits["cpu_usec"]=20_000
        if mode=="wall": limits["wall_ns"]=500_000_000
    report=observation(uid,gid,args,str(root),home,limits)
    report["mode"]=mode
    report["invocation_sha256"]=h(raw(args))
    report["source_main"]="dae017a705a8edb3587db5dca916a91a24714855"
    if mode in ("normal","optimized") and report["result"]=="OBSERVED_RESEARCH_ONLY":
        d=out/("live-"+mode)
        report["r36_result_sha256"]=h((d/"independent-result.json").read_bytes())
        report["r36_observation_sha256"]=h((d/"fresh/integration-observations.json").read_bytes())
    dst=out/("cgroup-"+mode+".json")
    with dst.open("xb") as f: f.write(raw(report))
    os.chown(dst,uid,gid)
    print("R37",mode,report["result"],report["refusal"],report["cpu_delta"],flush=True)
    expected={"normal":None,"optimized":None,"cpu":"CPU_BUDGET","wall":"WALL_BUDGET","nonzero":"WORKER_NONZERO"}
    need(report["refusal"]==expected[mode],"r37_unexpected_terminal")
if __name__=="__main__": main()
