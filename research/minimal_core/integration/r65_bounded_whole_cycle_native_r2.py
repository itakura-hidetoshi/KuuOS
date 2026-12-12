"""R65 R2: bounded whole-cycle Native recovery and execution.
R1 startup failure retained; remount the inherited cgroupfs only inside the
verified private mount namespace before running the unchanged cycle.
The unchanged R64 live run executes in a dedicated outer cgroup v2. A private
mount/cgroup namespace makes the existing R37 child cgroups descendants of
that outer group without changing canonical observers or resource policies.
An external monitor charges its own CPU in addition to the inclusive kernel
counter. CPU/wall excess triggers group kill; final measured overshoot is
never accepted. This is sampled enforcement, not zero-overshoot hard RT.
Verification staging and publication are outside the measured cycle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,signal,stat,subprocess,sys,time,uuid
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="88c78612e09cc0ee59ee4c3cd967231e4b484275"
PARENT_TREE="f4879734a740198f4fc7e4a2c834d2030ff55cea"
MAIN="546d6cc832838db839c3ef01889830eed5ae16c3"
TREE="068eb0b68c210a78edd7519141cbf81f4ccbbdb1"
FIXED_MAIN="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
FIXED_TREE="eb12826b3ea259e30d17fd4135be8b514cb11166"
ADDED="formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean"
R64="r64_live_stale_request_rejection.py"
R64_BLOB="5b0f3a3d7725a45ea3b67743595f1f2ca6c5edcc"
R64I="r64_live_stale_request_rejection_independent.py"
R64I_BLOB="fed17406b94d10b8f67648fc94f10431caa1e92d"
R64_TESTED="b0853bd367fc6470fc3efcd86a62c12a23473302"
R64I_TESTED="e32e91eb6b03c0a30ab531c69b0a83aa66ba6a80"
R64I_E=E+"central-core-native-r21-r64-r1-independent-48909665469-1/"
R64I_RECEIPT="9a52f6dc628d1488e94216ceeb3964cb4222121f"
R64I_RECEIPT_SHA="1204c151a9d4bc302805e38b0d9a21d6bf2c333d04cd4eacad0171d317c48421"
R64I_ZIP="735095b5f63a324c9bab633baab9fa001e81d5498fbdd5453e98dac07cd6ddc4"
R64I_BOOT="127a7a12-2052-4b48-8059-efc6469171fb"
R64I_RUNNER="GitHub Actions 1000448839"
R1_HEAD="4bb1cb590aa71e01f0b7a6f279cc17b1c09e34a3"
R1_TREE="dff6d5094c402eca5c655b42530770b95a63f936"
R1_TESTED="915c154bf7658c5ab9ab8f2e50c7b9d29cc08557"
R1_TESTED_TREE="7419c8aa7f4c269e8598798d886b53f36c304c24"
R1_SOURCE="r65_bounded_whole_cycle_native.py"
R1_BLOB="8634a9358594b67a0ada3282d3cb93190cf57bbc"
R1_E=E+"central-core-native-r21-r65-r1-48911751469-1/"
R1_RECEIPT="2ef8b75d1d960907bca5eeee7c5a2d2544431be3"
R1_RECEIPT_SHA="25e8ea51b8221e026285d71ded718f50b51f10022b41ac5ebf3c2386b6fbdce5"
R1_ZIP="befed3c4fd9154286b2a59b04d0855f36e40ca1db5660922001a6adab7f94038"
R1_BOOT="3bf1569d-eed3-4c69-8329-562deaa6622c"
R1_RUNNER="GitHub Actions 1000448861"
R62="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
METER="r37_whole_worker_observation.py"
METER_BLOB="7fcfc2cc20f27376f0feb7fff7b12341ff511351"
CPU=180000000
WALL=240000000000
SUP=5000000
SERVICE=10000000
POLL=.02
MODES=("normal","optimized")
FIXTURES={"cpu":(400000,5000000000,"CPU_BUDGET"),"wall":(180000000,1000000000,"WALL_BUDGET"),"nonzero":(180000000,5000000000,"WORKER_NONZERO")}
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KEYS=("usage_usec","user_usec","system_usec")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,x):
    with (out/n).open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
    fd=os.open(out,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)
def cpu():return (time.process_time_ns()+999)//1000
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def canonical_relation(repo,root,fixed):
    need(rev(repo,MAIN+"^{tree}")==TREE and rev(root,"HEAD")==FIXED_MAIN and rev(root,"HEAD^{tree}")==FIXED_TREE and rev(fixed,"HEAD")==R64_TESTED,"fixed_context")
    need(git(repo,"diff","--no-renames","--name-status",FIXED_MAIN,MAIN).decode().splitlines()==["A\t"+ADDED],"current_main_delta")
    for n in ("runtime","research",".github"):need(rev(repo,FIXED_MAIN+":"+n)==rev(repo,MAIN+":"+n),"native_subtree_drift:"+n)
    load(fixed/D/R64,R64_BLOB,"r64_boundary").canonical_check(root)
    return dict(execution_main=FIXED_MAIN,execution_tree=FIXED_TREE,observed_main=MAIN,observed_tree=TREE,only_added_path=ADDED,native_subtrees_unchanged=True,execution_on_observed_main_certified=False)
def stage(repo,fixed,root,out,archive,r1_archive):
    need(rev(repo,"HEAD^")==R1_HEAD and rev(repo,R1_HEAD+"^{tree}")==R1_TREE and rev(repo,R1_HEAD+"^")==R1_TESTED and rev(repo,R1_TESTED+"^{tree}")==R1_TESTED_TREE and rev(repo,R1_TESTED+"^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,"HEAD:"+D+R64I)==R64I_BLOB,"parent")
    need(rev(repo,"HEAD:"+D+R1_SOURCE)==R1_BLOB and blob((repo/D/R1_SOURCE).read_bytes())==R1_BLOB,"R1_source_preserved")
    relation=canonical_relation(repo,root,fixed)
    need(boot()!=R64I_BOOT and os.environ["RUNNER_NAME"]!=R64I_RUNNER,"distinct_runner")
    arc=load(root/D/R62,R62_BLOB,"archive_oracle")
    failed=arc.archive(repo,r1_archive,R1_E,R1_HEAD,R1_RECEIPT,R1_ZIP,15)
    d=repo/R1_E
    need(h((d/"receipt.json").read_bytes())==R1_RECEIPT_SHA and failed["tested_head"]==R1_TESTED and failed["run_id"]=="48911751469" and failed["status"]=="R65_R1_HOLD" and failed["runner"]==R1_RUNNER and failed["authority"] is failed["execution_permission"] is failed["production_activation"] is False,"R1_failure_binding")
    v=read(d/"r65-cycle-normal.json");log=(d/"reexecution/replay/normal.log").read_text()
    need(v["boot"]==R1_BOOT and boot()!=R1_BOOT and os.environ["RUNNER_NAME"]!=R1_RUNNER,"R2_fresh_runner")
    need(v["total_cpu_usec"]==116235 and v["elapsed_ns"]==224662357 and v["exit_code"]==1 and v["refusal"]=="WORKER_NONZERO" and v["kill_issued"] is False and v["drained"] is True and v["remaining_child_groups"]=={} and v["limits"]==dict(cpu_usec=CPU,wall_ns=WALL),"R1_startup_not_resource_failure")
    need("none already mounted on /sys/fs/pstore" in log and "returned non-zero exit status 32" in log and log.rstrip().endswith("ValueError: whole_cycle_result:WORKER_NONZERO"),"R1_mount_diagnostic")
    need(not (d/"r65-inner-normal.json").exists() and not (d/"r65-cycle-optimized.json").exists() and not (d/"result.json").exists() and not (d/"reexecution/replay/crash/r62-normal.json").exists(),"R1_native_not_reached")
    put(out,"r65-r1-failure-audit.json",dict(archive_members=15,archive_sha256=R1_ZIP,receipt_blob=R1_RECEIPT,receipt_sha256=R1_RECEIPT_SHA,exact_git_bytes=True,prior_boot=R1_BOOT,prior_runner=R1_RUNNER,prior_total_cpu_usec=v["total_cpu_usec"],prior_elapsed_ns=v["elapsed_ns"],prior_mount_exit=32,prior_native_not_reached=True,resource_policy_unchanged=True,**FLAGS))
    r=arc.archive(repo,archive,R64I_E,PARENT,R64I_RECEIPT,R64I_ZIP,652)
    need(h((repo/R64I_E/"receipt.json").read_bytes())==R64I_RECEIPT_SHA and r["status"]=="R64_R1_LIVE_STALE_REQUEST_REJECTION_INDEPENDENT_PASS" and r["independent_runner_certified"] is True and r["independent_boot"]==R64I_BOOT and r["runner"]==R64I_RUNNER and r["actual_stale_requests_at_qualified_new_service_refused"]==r["actual_new_completed_operations"]==2 and r["old_completion_receipts"]==0 and r["global_cycle_budget_certified"] is False,"prior_scope")
    oracle=load(repo/D/R64I,R64I_BLOB,"r64_prior_raw_oracle")
    prior=oracle.audit(repo/R64I_E/"reexecution",R64I_TESTED,R64I_BOOT)
    need(prior==read(repo/R64I_E/"r64-independent-raw-wire-audit.json"),"prior_oracle")
    put(out,"r65-parent-audit.json",dict(archive_members=652,archive_sha256=R64I_ZIP,receipt_blob=R64I_RECEIPT,exact_git_bytes=True,prior_boot=R64I_BOOT,prior_runner=R64I_RUNNER,prior_projection=prior["projection"],main_relation=relation,**FLAGS))
def table(p):
    d={}
    for l in p.read_text().splitlines():
        k,v=l.split();need(k not in d and v.isdecimal(),"counter_domain");d[k]=int(v)
    return d
def counters(g):
    d=table(g/"cpu.stat");return {k:d[k] for k in KEYS}
def delta(a,b):
    need(all(b[k]>=a[k]>=0 for k in KEYS),"counter_regression")
    return {k:b[k]-a[k] for k in KEYS}
def populated(g):
    v=table(g/"cgroup.events")["populated"];need(v in (0,1),"population");return v
def owned(g):
    return g.stat().st_uid==0 and not g.stat().st_mode&0o022 and (g/"cgroup.procs").stat().st_uid==0 and not (g/"cgroup.procs").stat().st_mode&0o022
def mount_entry():
    rows=[]
    for line in Path("/proc/self/mountinfo").read_text().splitlines():
        pre,post=line.split(" - ",1);a=pre.split();z=post.split()
        if a[4]=="/sys/fs/cgroup":
            need(len(a)>=6 and len(z)>=3 and z[0]=="cgroup2","cgroup_mount_type")
            rows.append(dict(mount_id=a[0],parent_id=a[1],device=a[2],root=a[3],mountpoint=a[4],options=a[5],optional=a[6:],fs_type=z[0],source=z[1],super_options=z[2]))
    need(len(rows)==1,"unique_cgroup_mount")
    return rows[0]
def namespace_mount(out,mode,inode):
    g=Path("/sys/fs/cgroup")
    self_ns={n:os.readlink("/proc/self/ns/"+n) for n in ("mnt","cgroup","net")}
    parent_ns={n:os.readlink("/proc/"+str(os.getppid())+"/ns/"+n) for n in self_ns}
    need(all(self_ns[n]!=parent_ns[n] for n in self_ns) and Path("/proc/self/cgroup").read_text().strip()=="0::/","private_namespaces_before_remount")
    before=mount_entry()
    need(not any(x.startswith(("shared:","master:","propagate_from:")) for x in before["optional"]),"no_mount_propagation")
    put(out,"r65-mount-before-"+mode+".json",dict(boot=boot(),pid=os.getpid(),ppid=os.getppid(),self_namespaces=self_ns,parent_namespaces=parent_ns,inherited_mount=before,inherited_inode=g.stat().st_ino,expected_outer_inode=inode,**FLAGS))
    # The inherited mount is still rooted in the original cgroup namespace.
    # Unmount only the confirmed private view; no force or lazy detach.
    subprocess.run(["/usr/bin/umount","--","/sys/fs/cgroup"],check=True)
    subprocess.run(["/usr/bin/mount","-t","cgroup2","cgroup2","/sys/fs/cgroup"],check=True)
    after=mount_entry()
    need(after["root"]=="/" and not any(x.startswith(("shared:","master:","propagate_from:")) for x in after["optional"]) and g.stat().st_ino==inode and Path("/proc/self/cgroup").read_text().strip()=="0::/" and owned(g),"remounted_cgroup_scope")
    need(all(os.readlink("/proc/self/ns/"+n)==v for n,v in self_ns.items()) and (g/"cgroup.kill").is_file(),"remount_namespace_unchanged")
    put(out,"r65-mount-after-"+mode+".json",dict(boot=boot(),pid=os.getpid(),ppid=os.getppid(),self_namespaces=self_ns,parent_namespaces=parent_ns,remounted=after,root_inode=g.stat().st_ino,expected_outer_inode=inode,old_mount_detached=True,new_cgroup2_mount=True,**FLAGS))
    return g
def inner(fixed,root,out,mode,uid,gid,home,head,inode):
    need(os.geteuid()==0 and mode in (*MODES,*FIXTURES),"inner_mode")
    # Remount the inherited view inside the verified private namespace.
    g=namespace_mount(out,mode,inode)
    need(g.stat().st_ino==inode and (Path("/proc/self/cgroup").read_text().strip()=="0::/") and owned(g),"namespace_root_identity")
    put(out,"r65-inner-"+mode+".json",dict(mode=mode,boot=boot(),pid=os.getpid(),ppid=os.getppid(),root_inode=inode,cgroup=Path("/proc/self/cgroup").read_text().strip(),namespace=os.readlink("/proc/self/ns/cgroup"),mount_namespace=os.readlink("/proc/self/ns/mnt"),cpu=counters(g),started_ns=now(),**FLAGS))
    if mode in FIXTURES:
        if mode=="nonzero":raise SystemExit(9)
        nested=g/"r65-fault-descendant";nested.mkdir(mode=0o755)
        child=os.fork()
        if child==0:
            (nested/"cgroup.procs").write_text(str(os.getpid()))
            os.setgroups([]);os.setgid(gid);os.setuid(uid)
            if mode=="cpu":
                until=time.process_time_ns()+3000000000
                while time.process_time_ns()<until:pass
            else:time.sleep(8)
            os._exit(0)
        os.waitpid(child,0);raise ValueError("fault_not_preempted")
    need(bool(sys.flags.optimize)==(mode=="optimized"),"inner_optimization")
    begin=cpu();start=now()
    r=load(fixed/D/R64,R64_BLOB,"exact_r64_cycle")
    original=r.measure_fresh
    def guarded(fresh,repo,new,u,gid0,m,home0,py):
        observed=counters(g);remaining=CPU-observed["usage_usec"]
        elapsed=now()-start
        # A minimum operation demand plus existing fixed overhead reserves is
        # required, not a promise that the entire new invocation will fit.
        need(remaining>=SUP+SERVICE+100000 and elapsed+100000000<WALL,"R65_no_fresh_headroom")
        put(out,"r65-fresh-admission-"+mode+".json",dict(observed_cpu=observed,remaining_cpu_usec=remaining,elapsed_ns=elapsed,minimum_reserved_cpu_usec=SUP+SERVICE+100000,minimum_operation_elapsed_ns=100000000,not_a_future_capacity_guarantee=True,**FLAGS))
        original(fresh,repo,new,u,gid0,m,home0,py)
    r.measure_fresh=guarded
    r.run(root,out/"reexecution",mode,uid,gid,home,head)
    finish=now();used=cpu()
    put(out,"r65-inner-terminal-"+mode+".json",dict(mode=mode,boot=boot(),pid=os.getpid(),root_inode=inode,supervisor_cpu_usec=used,supervisor_cpu_since_exec=True,elapsed_ns=finish-start,cpu=counters(g),finished_ns=finish,**FLAGS))
def child_samples(g):
    result={}
    for p in sorted(g.iterdir()):
        try:
            if p.is_dir():result[p.name]=dict(inode=p.stat().st_ino,cpu=counters(p),populated=populated(p))
        except FileNotFoundError:continue
    return result
def outer(fixed,root,out,mode,uid,gid,home,head):
    need(os.geteuid()==0 and uid>0 and gid>0 and mode in (*MODES,*FIXTURES),"outer_scope")
    limits=(CPU,WALL,None) if mode in MODES else FIXTURES[mode]
    limit,wall,expected=limits;mount=Path("/sys/fs/cgroup");g=mount/("kuuos-r65-"+uuid.uuid4().hex)
    need((mount/"cgroup.controllers").is_file(),"cgroup_v2")
    g.mkdir(mode=0o755);pid=None;status=None;reason=None;kill=False;rows=[];start=now();own=cpu();before=counters(g);inode=g.stat().st_ino
    need(owned(g) and populated(g)==0 and (g/"cgroup.kill").is_file(),"outer_group")
    namespace=os.readlink("/proc/self/ns/cgroup");mnt=os.readlink("/proc/self/ns/mnt")
    try:
        pid=os.fork()
        if pid==0:
            try:
                (g/"cgroup.procs").write_text(str(os.getpid()))
                argv=["/usr/bin/unshare","--mount","--cgroup","--net","--propagation","private","--",sys.executable,"-I","-B"]
                if mode=="optimized":argv+=["-O"]
                argv += [str(Path(__file__).resolve()),"inner",str(fixed),str(root),str(out),mode,str(uid),str(gid),home,head,str(inode)]
                os.execve(argv[0],argv,{"PATH":"/usr/bin:/bin","LANG":"C.UTF-8"})
            except BaseException as exc:
                print("R65 inner startup:",repr(exc),file=sys.stderr,flush=True);os._exit(127)
        while True:
            t=now();v=delta(before,counters(g));monitor=cpu()-own
            if not rows or t-rows[-1]["sample_ns"]>=250000000:
                rows.append(dict(sample_ns=t,cgroup_cpu=v,monitor_cpu_usec=monitor,total_cpu_usec=v["usage_usec"]+monitor,populated=populated(g),descendant_groups=child_samples(g)))
            if status is None:
                w,st=os.waitpid(pid,os.WNOHANG)
                if w:status=os.waitstatus_to_exitcode(st)
            if v["usage_usec"]+monitor>limit:reason="CPU_BUDGET"
            elif t-start>wall:reason="WALL_BUDGET"
            elif status is not None and status!=0:reason="WORKER_NONZERO"
            if reason is not None:
                if populated(g):(g/"cgroup.kill").write_text("1");kill=True
                break
            if status is not None and populated(g)==0:break
            time.sleep(POLL)
        until=now()+10000000000
        while populated(g) and now()<until:time.sleep(POLL)
        need(populated(g)==0,"outer_drain")
        if status is None:
            _,st=os.waitpid(pid,0);status=os.waitstatus_to_exitcode(st)
        children={}
        for child in sorted(g.iterdir()):
            if child.is_dir():children[child.name]=dict(cpu=counters(child),populated=populated(child),inode=child.stat().st_ino)
        after=counters(g);elapsed=now()-start;monitor=cpu()-own;used=delta(before,after);total=used["usage_usec"]+monitor
        if reason is None and total>limit:reason="CPU_BUDGET"
        if reason is None and elapsed>wall:reason="WALL_BUDGET"
        if reason is None and status!=0:reason="WORKER_NONZERO"
        report=dict(mode=mode,boot=boot(),outer_cgroup=g.name,outer_inode=inode,observer_pid=os.getpid(),inner_pid=pid,observer_cgroup_namespace=namespace,observer_mount_namespace=mnt,start_ns=start,end_ns=start+elapsed,elapsed_ns=elapsed,cpu_before=before,cpu_after=after,cgroup_cpu=used,monitor_cpu_usec=monitor,total_cpu_usec=total,limits=dict(cpu_usec=limit,wall_ns=wall),poll_interval_ms=20,samples=rows,exit_code=status,refusal=reason,kill_issued=kill,drained=True,remaining_child_groups=children,scope="inclusive_cycle_cgroup_plus_external_monitor",hard_zero_overshoot_guarantee=False,**FLAGS)
        put(out,"r65-cycle-"+mode+".json",report)
        need(reason==expected,"whole_cycle_result:"+str(reason))
        if mode in ("cpu","wall"):
            need(kill and status!=0 and "r65-fault-descendant" in children and children["r65-fault-descendant"]["cpu"]["usage_usec"]>0 and children["r65-fault-descendant"]["populated"]==0,"fault_descendant_killed")
    finally:
        if populated(g):(g/"cgroup.kill").write_text("1")
        until=now()+10000000000
        while populated(g) and now()<until:time.sleep(POLL)
        if pid is not None and status is None:
            try:os.kill(pid,signal.SIGKILL)
            except ProcessLookupError:pass
            try:os.waitpid(pid,0)
            except ChildProcessError:pass
        need(populated(g)==0,"cleanup_not_drained")
        for child in sorted((p for p in g.rglob("*") if p.is_dir()),key=lambda p:len(p.parts),reverse=True):child.rmdir()
        g.rmdir()
def finish(repo,fixed,root,out):
    f=read(out/"r65-r1-failure-audit.json")
    need(f["archive_members"]==15 and f["exact_git_bytes"] is True and f["receipt_blob"]==R1_RECEIPT and f["prior_boot"]!=boot() and f["prior_runner"]!=os.environ["RUNNER_NAME"] and f["resource_policy_unchanged"] is True,"R1_revalidated")
    relation=canonical_relation(repo,root,fixed);prior=read(out/"r65-parent-audit.json")
    need(prior["archive_members"]==652 and prior["exact_git_bytes"] is True and prior["main_relation"]==relation and boot()!=R64I_BOOT and os.environ["RUNNER_NAME"]!=R64I_RUNNER,"parent")
    old=load(repo/D/R64I,R64I_BLOB,"raw_wire_independent")
    replay=out/"reexecution";audit=old.audit(replay,os.environ["GITHUB_SHA"],boot())
    need(audit["projection"]==prior["prior_projection"],"same_R64_semantics")
    for mode in (*MODES,*FIXTURES):
        before=read(out/("r65-mount-before-"+mode+".json"));after=read(out/("r65-mount-after-"+mode+".json"));cycle=read(out/("r65-cycle-"+mode+".json"));inner=read(out/("r65-inner-"+mode+".json"))
        need(before["boot"]==after["boot"]==cycle["boot"]==inner["boot"]==boot() and before["pid"]==after["pid"]==cycle["inner_pid"]==inner["pid"] and before["ppid"]==after["ppid"]==cycle["observer_pid"]==inner["ppid"] and before["self_namespaces"]==after["self_namespaces"] and before["parent_namespaces"]==after["parent_namespaces"] and all(before["self_namespaces"][n]!=before["parent_namespaces"][n] for n in before["self_namespaces"]) and after["root_inode"]==after["expected_outer_inode"]==before["expected_outer_inode"]==cycle["outer_inode"]==inner["root_inode"] and after["remounted"]["root"]=="/" and after["remounted"]["fs_type"]=="cgroup2" and after["old_mount_detached"] is after["new_cgroup2_mount"] is True,"mount_evidence:"+mode)
        need(before["self_namespaces"]["mnt"]==inner["mount_namespace"] and before["self_namespaces"]["cgroup"]==inner["namespace"] and before["parent_namespaces"]["mnt"]==cycle["observer_mount_namespace"] and before["parent_namespaces"]["cgroup"]==cycle["observer_cgroup_namespace"],"mount_namespace_binding:"+mode)
    stats={}
    for mode in MODES:
        v=read(out/("r65-cycle-"+mode+".json"));i=read(out/("r65-inner-"+mode+".json"));t=read(out/("r65-inner-terminal-"+mode+".json"));a=read(out/("r65-fresh-admission-"+mode+".json"))
        crash=replay/"replay/crash";fresh=replay/"replay/fresh";d=read(crash/("r62-"+mode+".json"));meter=read(fresh/("r57-service-"+mode)/"meter.json");cg=read(fresh/("cgroup-"+mode+".json"));link=read(replay/"replay"/("r63-continuity-"+mode+".json"));seal=read(replay/"replay"/("r63-sealed-old-"+mode+".json"))
        need(v["refusal"] is None and v["exit_code"]==0 and v["drained"] is True and v["kill_issued"] is False and v["remaining_child_groups"]=={} and v["limits"]==dict(cpu_usec=CPU,wall_ns=WALL) and v["total_cpu_usec"]==v["cgroup_cpu"]["usage_usec"]+v["monitor_cpu_usec"] and 0<v["total_cpu_usec"]<=CPU and 0<v["elapsed_ns"]<=WALL,"whole_cycle_limits")
        need(v["boot"]==i["boot"]==t["boot"]==d["boot"]==boot() and v["inner_pid"]==i["pid"]==t["pid"]==d["supervisor_pid"]==seal["supervisor_pid"]==link["supervisor_pid"]==cg["root_identity"]["ppid"] and v["observer_pid"]==i["ppid"] and v["outer_inode"]==i["root_inode"]==t["root_inode"] and i["cgroup"]=="0::/" and i["namespace"]!=v["observer_cgroup_namespace"] and i["mount_namespace"]!=v["observer_mount_namespace"],"cycle_root_identity")
        need(v["start_ns"]<=i["started_ns"]<=seal["supervisor_started_ns"]<=seal["sealed_ns"]<=link["after_ns"]<=t["finished_ns"]<=v["end_ns"],"cycle_interval")
        # Both canonical worker groups must have been witnessed as actual
        # children of the enclosing kernel group, not just summed receipts.
        for child in (d["cgroup"],cg):
            witnesses=[x["descendant_groups"][child["cgroup"]] for x in v["samples"] if child["cgroup"] in x["descendant_groups"]]
            need(bool(witnesses) and all(x["inode"]==child["inode"] for x in witnesses) and any(x["cpu"]["usage_usec"]>0 for x in witnesses),"nested_worker_cgroup_witness")
        subtotal=d["total_cpu_usec"]+meter["total_cpu_usec"]
        service=d["old_service_cpu_usec"]+d["new_service_cpu_usec"]+meter["service_cpu_usec"]
        supervisor=t["supervisor_cpu_usec"]+v["monitor_cpu_usec"]
        need(subtotal==link["two_metered_invocation_cpu_sum_usec"] and 0<subtotal<=v["cgroup_cpu"]["usage_usec"] and 0<service<=SERVICE and d["supervisor_cpu_usec"]+meter["supervisor_cpu_usec"]<=t["supervisor_cpu_usec"] and 0<supervisor<=SUP and t["supervisor_cpu_since_exec"] is True,"cycle_resource_accounting")
        need(a["remaining_cpu_usec"]==CPU-a["observed_cpu"]["usage_usec"]>=a["minimum_reserved_cpu_usec"]==SUP+SERVICE+100000 and a["elapsed_ns"]+100000000<WALL,"fresh_headroom")
        samples=v["samples"];need(len(samples)>2 and all(x["total_cpu_usec"]==x["cgroup_cpu"]["usage_usec"]+x["monitor_cpu_usec"]<=v["total_cpu_usec"] for x in samples) and all(x["sample_ns"]<y["sample_ns"] and x["total_cpu_usec"]<=y["total_cpu_usec"] for x,y in zip(samples,samples[1:])),"monotone_cycle_observation")
        stats[mode]=dict(cycle_cpu_usec=v["total_cpu_usec"],cycle_elapsed_ns=v["elapsed_ns"],inclusive_cgroup_cpu_usec=v["cgroup_cpu"]["usage_usec"],outer_monitor_cpu_usec=v["monitor_cpu_usec"],combined_supervisor_cpu_usec=supervisor,combined_service_cpu_usec=service,individual_cpu_sum_usec=subtotal,additional_cycle_cpu_usec=v["total_cpu_usec"]-subtotal,remaining_before_fresh_cpu_usec=a["remaining_cpu_usec"],sample_count=len(samples),raw_wire_audit=audit["mode_stats"][mode],**FLAGS)
    faults={}
    for mode,(limit,wall,reason) in FIXTURES.items():
        v=read(out/("r65-cycle-"+mode+".json"));i=read(out/("r65-inner-"+mode+".json"))
        need(v["refusal"]==reason and v["exit_code"]!=0 and v["drained"] is True and v["limits"]==dict(cpu_usec=limit,wall_ns=wall) and v["inner_pid"]==i["pid"] and v["outer_inode"]==i["root_inode"],"fault:"+mode)
        if mode in ("cpu","wall"):need(v["kill_issued"] is True and v["remaining_child_groups"]["r65-fault-descendant"]["cpu"]["usage_usec"]>0 and v["remaining_child_groups"]["r65-fault-descendant"]["populated"]==0,"nested_fault:"+mode)
        if mode=="cpu":need(v["total_cpu_usec"]>limit,"cpu_actual_excess")
        if mode=="wall":need(v["elapsed_ns"]>wall,"wall_actual_excess")
        faults[mode]=dict(reason=reason,actual_group_kill=v["kill_issued"],drained=True,total_cpu_usec=v["total_cpu_usec"],elapsed_ns=v["elapsed_ns"])
    put(out,"result.json",dict(status="R65_R2_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS",prior_R1_failure_members=15,verified_private_cgroup2_remounts=5,fixed_execution_main=FIXED_MAIN,fixed_execution_tree=FIXED_TREE,main_relation=relation,actual_whole_cycle_budget_passes=2,actual_nested_fault_refusals=3,whole_cycle_cpu_limit_usec=CPU,whole_cycle_wall_limit_ns=WALL,whole_cycle_supervisor_limit_usec=SUP,whole_cycle_service_limit_usec=SERVICE,whole_cycle_scope="live recovery and new invocation including nested worker cgroups, services and monitor; excluding verification staging and publication",whole_cycle_budget_certified=True,hard_zero_overshoot_guarantee=False,independent_runner_certified=False,canonical_observer_unchanged=True,per_invocation_policy_unchanged=True,old_completion_receipts=0,actual_stale_request_refusals=2,actual_new_completed_operations=2,normal_optimized_semantics_exact=True,mode_stats=stats,faults=faults,**FLAGS))
    print(raw(read(out/"result.json")).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="outer":outer(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="inner":inner(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),sys.argv[8],sys.argv[9],int(sys.argv[10]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
