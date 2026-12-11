"""R60 formal preparation R6: distinct-runner reproducibility under unchanged supervisor budget.
The historical R36 root is a separate reference only; live code and native root
are the main-derived candidate. Preserved upstream observations retain their
historical identifiers. No production activation or general execution authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import errno,fcntl,hashlib,json,os,platform,re,runpy,shutil,stat,subprocess,sys,tempfile,time,zipfile
from pathlib import Path,PurePosixPath
PARENT="b24cb9ccb33c958874e4bfb035dae7ca15651d35"
R4_EVIDENCE="c43179116cd45c8826e37ed57c947d37b2a421e7"
R3_EVIDENCE="f98bea2fb88f4e075a92d7d5d21869ffb2deb3e4"
R2_EVIDENCE="cbc75bba59c7b3049e7e412740065c3981497868"
PARENT_TREE="c192c2f1ccb90b3c31455488194bbb70803c2156"
BASE="08b4c5571683797f03dce1097bb90db64507bb57"
R2_BASE="f141bb38e71c0025fdd145048251cf24bd237af8"
BASE_TREE="49e5056a1262630660a8c390c2bdc53a88081dca"
R2_BASE_TREE="dd27b6ee511014a3995858259c556b5ec6c98c2a"
TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
R2_TREE="91a07568f63fac3da68339d314f790d27148b368"
FROZEN="9abb0d67dcff72b5ca783f5d3597438236bd8a7f"
HIST="dae017a705a8edb3587db5dca916a91a24714855"
HIST_TREE="00f1bd628817bf0e9cd4f7b42b67eb6f29915dc2"
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
R2=E+"central-core-native-r60-formal-preparation-r2-48804337447-1/"
R60=E+"central-core-native-r21-r60-r1-independent-48799901495-1/"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json"
R36_MANIFEST="docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json"
ENTRY=D+"r60_scoped_native_read_execution.py"
R2_ZIP="dbe5f964f09b12f211f16f284f93c7fb73d5063fb7053eeb6035d1af5c9b298e"
R60_ZIP="5f93447b996e2451fd8700f0152647099bae952ee7879a148c942e585a60fcfd"
R3=E+"central-core-native-r60-formal-preparation-r3-48806453100-1/"
R3_ZIP="397b9a3f6f9375749f9f60846daca93dbad5c54f3dac12e217d814bbc1118220"
R4=E+"central-core-native-r60-formal-preparation-r4-48869617664-1/"
R4_ZIP="06cd4abf7275e12150ac308998c7aa6860684e89acdb8b725ad1065661ba3c18"
R5=E+"central-core-native-r60-formal-preparation-r5-48870924453-1/"
R5_ZIP="2812e3247dd7111bbc260a34d3e67ea89f7d5c8ff167fa678f74e21f072830ea"
def need(ok,why):
    if not ok:raise ValueError(why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,v):
    with (out/n).open("xb") as f:f.write(raw(v))
def git(repo,*a,env=None,data=None):return subprocess.check_output(["git","-C",str(repo),*a],env=env,input=data)
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def safe(n):
    p=PurePosixPath(n)
    return n not in ("",".") and not p.is_absolute() and ".." not in p.parts and p.as_posix()==n
def entries(repo,ref,paths=()):
    ans={}
    for item in git(repo,"ls-tree","-r","-z",ref,"--",*paths).split(b"\0"):
        if item:
            a,n=item.split(b"\t",1);ans[n.decode()]=tuple(a.decode().split())
    return ans
def data_at(repo,ref,n):return git(repo,"show",ref+":"+n)
def archive_audit(repo,archive,path,ref,rblob,zdigest,count):
    b=(repo/path/"receipt.json").read_bytes()
    need(blob(b)==rblob and b==data_at(repo,ref,path+"receipt.json"),"receipt_pin:"+path)
    r=json.loads(b)
    need(sha(archive.read_bytes())==zdigest,"archive_digest:"+path)
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and set(ns)==set(r["files"]) and z.testzip() is None,"archive_domain:"+path)
        for n in ns:
            v=z.read(n)
            need(safe(n) and sha(v)==r["files"][n] and v==(repo/path/n).read_bytes(),"archive_member:"+n)
    return r
def index_tree(repo,adds):
    with tempfile.TemporaryDirectory() as t:
        env={**os.environ,"GIT_INDEX_FILE":str(Path(t)/"index")}
        git(repo,"read-tree",BASE,env=env)
        for n,m,o in sorted(adds):git(repo,"update-index","--add","--cacheinfo",m+","+o+","+n,env=env)
        return git(repo,"write-tree",env=env).decode().strip()
def exact_additions(repo,tree,names):
    a=git(repo,"diff-tree","--no-commit-id","--name-status","-r","-z",BASE,tree).split(b"\0")
    need(a[-1]==b"" and len(a[:-1])==2*len(names) and set(zip(a[0:-1:2],a[1:-1:2]))=={(b"A",n.encode()) for n in names},"candidate_delta")
def file_bytes(p):return os.fsencode(os.readlink(p)) if p.is_symlink() else p.read_bytes()
def file_mode(p):
    s=p.lstat()
    need(stat.S_ISREG(s.st_mode),"fixture_not_regular:"+str(p))
    m=stat.S_IMODE(s.st_mode)
    need(m&0o400 and not m&0o7002,"unsafe_fixture_mode:"+str(p))
    return m
def install(root,n,b,permissions):
    need(safe(n) and permissions&0o400 and not permissions&0o7002,"unsafe_fixture_path_or_mode")
    p=root/n
    need(not p.is_symlink() and (not p.exists() or p.is_file()),"fixture_type:"+n)
    if p.exists():
        need(p.read_bytes()==b and file_mode(p)==permissions,"fixture_collision:"+n)
    else:
        p.parent.mkdir(parents=True,exist_ok=True)
        with p.open("xb") as f:f.write(b)
        p.chmod(permissions)
    need(file_mode(p)==permissions,"fixture_mode:"+n)
def failure_audit(repo,archive,out):
    r=archive_audit(repo,archive,R3,R3_EVIDENCE,"9240e2348e340c9fb5e47a53a21b5b3450a82e59",R3_ZIP,245)
    need(r["status"]=="R60_FORMAL_PREPARATION_R3_HOLD" and r["tested_head"]=="334d71c6c4887675730cc934e2384c3cc8d21752" and r["authority"] is False and r["execution_permission"] is False,"R3_failure_scope")
    d=repo/R3
    need((d/"mode-exit-codes.txt").read_text().strip()=="normal=1 optimized=1 cpu=0 wall=0 nonzero=0","R3_failure_exit_codes")
    b=read(d/"r3-candidate-binding.json")
    need(b["candidate_tree"]==R2_TREE and b["base"]==R2_BASE,"R3_failure_candidate")
    boot=set()
    for mode in ("normal","optimized","cpu","wall","nonzero"):
        x=read(d/("cgroup-"+mode+".json"))
        need(x["result"]=="HOLD" and x["drained"] is True and x["authority"] is False and x["execution_permission"] is False,"R3_failure_meter:"+mode)
        want={"normal":"WORKER_NONZERO","optimized":"WORKER_NONZERO","cpu":"CPU_BUDGET","wall":"WALL_BUDGET","nonzero":"WORKER_NONZERO"}[mode]
        need(x["refusal"]==want,"R3_failure_reason:"+mode)
        boot.add(x["boot_id"])
        if mode in ("normal","optimized"):
            log=(d/(mode+".log")).read_text()
            need("PermissionError: [Errno 13] Permission denied:" in log and ".native-v022.lock" in log and "os.O_RDWR|os.O_NOFOLLOW|os.O_NONBLOCK" in log and x["exit_code"]==1,"R3_permission_diagnostic:"+mode)
    current=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(len(boot)==1 and current not in boot and r["runner"]!=os.environ["RUNNER_NAME"],"R3_distinct_failure_runner")
    put(out,"r4-prior-failure-audit.json",{"failed_receipt_blob":"9240e2348e340c9fb5e47a53a21b5b3450a82e59","archive_members":245,"archive_exact_git_bytes":True,"archive_sha256":R3_ZIP,"failed_modes":["normal","optimized"],"expected_refusal_modes":["cpu","wall","nonzero"],"observed_error":"PermissionError opening copied .native-v022.lock O_RDWR","candidate_tree":R2_TREE,"prior_boot":next(iter(boot)),"prior_runner":r["runner"],"authority":False,"execution_permission":False})
def r4_failure_audit(repo,archive,out):
    r=archive_audit(repo,archive,R4,R4_EVIDENCE,"31e23dafedb7990606c1477aa7ab3a0be194cbf0",R4_ZIP,217)
    need(r["status"]=="R60_FORMAL_PREPARATION_R4_HOLD" and r["tested_head"]=="1a06a74e4ae45116ef1324b61963c77f25cc0f47" and r["authority"] is False and r["execution_permission"] is False,"R4_failure_scope")
    d=repo/R4
    need((d/"mode-exit-codes.txt").read_text().strip()=="normal=1 optimized=1 cpu=0 wall=0 nonzero=0","R4_exit_codes")
    b=read(d/"r3-candidate-binding.json")
    need(b["candidate_tree"]==R2_TREE and b["base"]==R2_BASE,"R4_candidate")
    before=read(d/"r3-candidate-boundary-normal-before.json");after=read(d/"r3-candidate-boundary-normal-after.json")
    need(before["candidate_tree"]==after["candidate_tree"]==R2_TREE and before["candidate_commit"]==after["candidate_commit"]==b["candidate_commit"],"R4_normal_boundary")
    need(not (d/"r3-candidate-boundary-optimized-before.json").exists() and not (d/"optimized.log").exists(),"R4_optimized_not_executed")
    pre=read(d/"r4-mode-copy-preflight.json")
    need(len(pre["actual_lock_copies"])==len(pre["readonly_reproductions"])==9 and sum(len(x["fault_copy_writes"]) for x in pre["actual_lock_copies"])==12 and pre["historical_sources_unchanged"] is True,"R4_permission_preflight")
    need(all(x["lock_rw"] is True and x["historical_mode"]==x["copied_mode"] for x in pre["actual_lock_copies"]),"R4_restored_modes")
    need(all(x["errno"]==13 and x["mode"]=="0444" for x in pre["readonly_reproductions"]),"R4_permission_reproductions")
    meter=read(d/"cgroup-normal.json");total=read(d/"r57-service-normal/meter.json")
    need(meter["exit_code"]==0 and meter["refusal"] is None and meter["drained"] is True and meter["result"]=="OBSERVED_RESEARCH_ONLY" and total["service_exit"]==0 and 0<total["total_cpu_usec"]<=180000000,"R4_normal_worker")
    events=[json.loads(x) for x in (d/"r57-service-normal/r60-execution.jsonl").read_bytes().splitlines()]
    need(len(events)==2 and [x["kind"] for x in events]==["INTENT_CONSUMED","COMPLETED"] and events[1]["prev"]==events[0]["sha256"],"R4_operation_chain")
    completed=events[1]["payload"];result=completed["result"]
    cp=(d/"r57-service-normal/checkpoint.jsonl").read_bytes()
    need(result["bytes"]==10834 and sha(cp[:10834])==result["sha256"] and completed["actual_read_operation_executed"] is True and completed["checkpoint_unchanged"] is True and completed["authority"] is False and completed["execution_permission"] is False,"R4_normal_read")
    use=read(d/"r53-normal/r60-execution-use.json")
    need(use["reply"]["execution"]["sha256"]==events[1]["sha256"] and use["reply"]["execution"]["payload"]==completed,"R4_worker_receipt")
    need(os.environ["RUNNER_NAME"]!=r["runner"] and Path("/proc/sys/kernel/random/boot_id").read_text().strip()!=meter["boot_id"],"R4_distinct_runner")
    git(repo,"merge-base","--is-ancestor",R2_BASE,BASE)
    delta=git(repo,"diff","--no-renames","--name-status",R2_BASE,BASE).decode().splitlines()
    need(delta==["A\tformal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean"],"R4_base_delta")
    need(all(rev(repo,R2_BASE+":"+x)==rev(repo,BASE+":"+x) for x in ("runtime","research",".github")),"R4_base_native_drift")
    put(out,"r5-prior-r4-audit.json",{"archive_members":217,"archive_sha256":R4_ZIP,"archive_exact_git_bytes":True,"old_candidate_tree":R2_TREE,"normal_operation_result":result,"normal_execution_receipt":events[1]["sha256"],"normal_total_cpu_usec":total["total_cpu_usec"],"optimized_not_executed":True,"old_base":R2_BASE,"new_base":BASE,"base_delta":delta,"native_subtrees_unchanged":True,"historical_observation_not_new_candidate_certification":True,"authority":False,"execution_permission":False})
def r5_failure_audit(repo,archive,out):
    rb=rev(repo,PARENT+":"+R5+"receipt.json")
    need(re.fullmatch("[0-9a-f]{40}",rb) is not None,"R5_receipt_blob")
    r=archive_audit(repo,archive,R5,PARENT,rb,R5_ZIP,411)
    need(r["status"]=="R60_FORMAL_PREPARATION_R5_HOLD" and r["run_id"]=="48870924453" and r["tested_head"]=="177087d660971ab3dc205f30232472c7148c055a" and r["authority"] is False and r["execution_permission"] is False,"R5_failure_scope")
    d=repo/R5; b=read(d/"r3-candidate-binding.json")
    need(b["candidate_tree"]==TREE and b["base"]==BASE,"R5_exact_candidate")
    need((d/"mode-exit-codes.txt").read_text().strip()=="normal=0 optimized=0 cpu=0 wall=0 nonzero=0","R5_mode_exit")
    stats={};boots=set()
    for mode in ("normal","optimized"):
        for side in ("before","after"):
            m=read(d/("r5-main-"+mode+"-"+side+".json"))
            need(m["observed_main"]==BASE and m["matches_fixed_base"] is True,"R5_base_observation:"+mode+":"+side)
            c=read(d/("r3-candidate-boundary-"+mode+"-"+side+".json"))
            need(c["candidate_tree"]==TREE and c["candidate_commit"]==b["candidate_commit"],"R5_candidate_boundary")
        x=read(d/("cgroup-"+mode+".json"));meter=read(d/("r57-service-"+mode)/"meter.json")
        need(x["result"]=="OBSERVED_RESEARCH_ONLY" and x["refusal"] is None and x["exit_code"]==0 and x["drained"] is True and meter["service_exit"]==0,"R5_worker_complete")
        need(meter["native_cpu_usec"]==x["cpu_delta"]["usage_usec"] and 0<meter["service_cpu_usec"]<=10000000 and meter["supervisor_cpu_usec"]>5000000 and meter["total_cpu_usec"]==meter["native_cpu_usec"]+meter["service_cpu_usec"]+meter["supervisor_cpu_usec"] and meter["total_cpu_usec"]<=180000000 and meter["elapsed_ns"]<=240000000000,"R5_supervisor_obstruction")
        events=[json.loads(l) for l in (d/("r57-service-"+mode)/"r60-execution.jsonl").read_bytes().splitlines()]
        need(len(events)==2 and [e["kind"] for e in events]==["INTENT_CONSUMED","COMPLETED"] and events[1]["prev"]==events[0]["sha256"],"R5_execution_chain")
        v=events[1]["payload"];cp=(d/("r57-service-"+mode)/"checkpoint.jsonl").read_bytes()
        need(v["result"]["bytes"]==10834 and sha(cp[:10834])==v["result"]["sha256"] and v["actual_read_operation_executed"] is True and v["checkpoint_unchanged"] is True and v["authority"] is False and v["execution_permission"] is False,"R5_read_digest")
        u=read(d/("r53-"+mode)/"r60-execution-use.json")
        need(u["reply"]["execution"]["payload"]==v and u["reply"]["execution"]["sha256"]==events[1]["sha256"],"R5_worker_receipt")
        boots.add(x["boot_id"])
        stats[mode]={"meter":meter,"result":v["result"],"execution_receipt_sha256":events[1]["sha256"],"supervisor_excess_usec":meter["supervisor_cpu_usec"]-5000000}
    boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(len(boots)==1 and boot not in boots and os.environ["RUNNER_NAME"]!=r["runner"],"R6_distinct_R5_runner")
    put(out,"r6-prior-r5-audit.json",{"archive_members":411,"archive_sha256":R5_ZIP,"receipt_blob":rb,"archive_exact_git_bytes":True,"candidate_tree":TREE,"base":BASE,"prior_runner":r["runner"],"prior_boot":next(iter(boots)),"mode_stats":stats,"actual_reads_rederived":2,"supervisor_reserve_exceeded_both_modes":True,"supervisor_reserve_usec":5000000,"service_limit_usec":10000000,"whole_cpu_limit_usec":180000000,"elapsed_limit_ns":240000000000,"historical_observations_not_admission":True,"authority":False,"execution_permission":False})
def runner_diagnostic(candidate,out):
    # Separate diagnostic, never part of candidate execution or certification.
    # Unchanged observer functions and 20 ms monitoring interval are used in
    # the actual run. A self-PID read benchmark cannot prove future headroom.
    p=candidate/D/"r37_whole_worker_observation.py"
    need(blob(p.read_bytes())==rev(candidate,"HEAD:"+D+"r37_whole_worker_observation.py"),"observer_blob")
    m=runpy.run_path(str(p),run_name="r6_diagnostic_only")
    pid=os.getpid();pid_path=Path("/proc")/str(pid)
    group_line=next(x for x in (pid_path/"cgroup").read_text().splitlines() if x.startswith("0::/"))
    group=(Path("/sys/fs/cgroup")/group_line[4:]).resolve()
    need(group.is_relative_to(Path("/sys/fs/cgroup")),"diagnostic_group")
    n=1000; t=time.process_time_ns();wall=time.monotonic_ns()
    for _ in range(n):
        x=m["identity"](pid)
        need(x["pid"]==pid and x["cgroup"]==group_line,"diagnostic_identity")
        m["counters"](group);m["populated"](group)
    cost=time.process_time_ns()-t;elapsed=time.monotonic_ns()-wall
    model=next((v.split(":",1)[1].strip() for v in Path("/proc/cpuinfo").read_text().splitlines() if v.startswith("model name") and ":" in v),None)
    put(out,"r6-runner-diagnostic.json",{"runner":os.environ["RUNNER_NAME"],"boot_id":Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"machine":platform.machine(),"cpu_model":model,"affinity_count":len(os.sched_getaffinity(0)),"python":platform.python_version(),"observer_git_blob":blob(p.read_bytes()),"samples":n,"self_identity_plus_group_counters_cpu_ns":cost,"elapsed_ns":elapsed,"scope":"self PID diagnostic only; not a live worker benchmark or future capacity guarantee","observer_poll_interval_ms_unchanged":20,"policy_unchanged":True,"authority":False,"execution_permission":False})
def observe_main(out,label,head):
    need(re.fullmatch("[0-9a-f]{40}",head) is not None and label in ("normal-before","normal-after","optimized-before","optimized-after","finish"),"remote_main_observation")
    put(out,"r6-main-"+label+".json",{"label":label,"observed_main":head,"fixed_candidate_base":BASE,"matches_fixed_base":head==BASE,"authority":False,"execution_permission":False})
def permission_preflight(historical,candidate,out):
    need(os.geteuid()!=0,"permission_probe_nonroot")
    d=E+"reassembly-v9-r21-certified-native-segment-store-r35-independent/r21-r35-independent-normal/"
    s=candidate/d
    rows=read(s/"reference-audit.json")
    need(len(rows)==6 and len({x["plan_pin"] for x in rows})==3,"permission_probe_reference")
    targets={}
    for row in rows:
        p=row["plan_pin"];mode=row["measurement_mode"];ep=row["endpoint_id"]
        targets[d+"parents/"+p]=".native-v022.lock"
        targets[d+"stores/"+mode+"/"+ep]=".native-segment-v022-r35.lock"
    need(len(targets)==9,"permission_probe_domain")
    records=[];refusals=[]
    def lock_rw(p):
        fd=os.open(p,os.O_RDWR|os.O_NOFOLLOW|os.O_NONBLOCK)
        try:
            fcntl.flock(fd,fcntl.LOCK_EX|fcntl.LOCK_NB)
            fcntl.flock(fd,fcntl.LOCK_UN)
        finally:os.close(fd)
    with tempfile.TemporaryDirectory(prefix="r60-copy-mode-") as td:
        tmp=Path(td)
        for k,(rel,name) in enumerate(sorted(targets.items())):
            src=candidate/rel;ref=historical/rel
            mode=file_mode(src/name)
            need(mode==file_mode(ref/name) and mode&0o200,"reference_lock_owner_write:"+rel)
            before=inventory(candidate,[rel])
            good=tmp/("good-"+str(k));shutil.copytree(src,good)
            need(file_mode(good/name)==mode,"copy_mode:"+rel)
            lock_rw(good/name)
            # Reproduce R3 in a disposable clone only, not on preserved evidence.
            badsrc=tmp/("bad-source-"+str(k));shutil.copytree(src,badsrc)
            (badsrc/name).chmod(0o444)
            bad=tmp/("bad-copy-"+str(k));shutil.copytree(badsrc,bad)
            need(file_mode(bad/name)==0o444,"readonly_copy_reproduction")
            try:lock_rw(bad/name)
            except PermissionError as e:
                need(e.errno==errno.EACCES,"readonly_errno")
                refusals.append({"path":rel+"/"+name,"mode":"0444","errno":e.errno})
            else:raise ValueError("R3_permission_failure_not_reproduced:"+rel)
            # R36 fault injections mutate these files on copies, never the source.
            writes=[]
            for n in ("seal.json","resource-measurement.json"):
                q=good/n
                if q.is_file():
                    need(file_mode(q)==file_mode(ref/n) and file_mode(q)&0o200,"fault_copy_mode:"+rel+"/"+n)
                    b=q.read_bytes();need(bool(b),"fault_copy_empty")
                    q.write_bytes(bytes([b[0]^1])+b[1:])
                    need(q.read_bytes()!=b and (src/n).read_bytes()==b,"fault_copy_write:"+rel+"/"+n)
                    writes.append(n)
            need(before==inventory(candidate,[rel]),"permission_probe_source_mutation")
            records.append({"path":rel+"/"+name,"historical_mode":format(mode,"04o"),"copied_mode":format(file_mode(good/name),"04o"),"lock_rw":True,"fault_copy_writes":writes})
    need(len(records)==len(refusals)==9 and sum(len(x["fault_copy_writes"]) for x in records)==12,"permission_preflight_counts")
    put(out,"r4-mode-copy-preflight.json",{"uid":os.geteuid(),"actual_lock_copies":records,"readonly_reproductions":refusals,"historical_sources_unchanged":True,"production_policy_changed":False,"authority":False,"execution_permission":False})
    print("R4 reproduced 9 readonly lock refusals; restored 9 lock copies and 12 fault-file writes",flush=True)
def check_tree(root,m,known):
    need(rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"candidate_tracked_mutation")
    for n,v in m["source_members"].items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"candidate_source:"+n)
    r36=read(root/R36_MANIFEST)
    need(blob((root/R36_MANIFEST).read_bytes())=="b7a58912858de5defc2ea70c95abb360ed9d39d0" and len(r36["source_members"])==95,"R36_manifest")
    for n,v in r36["source_members"].items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"retained_R36_source:"+n)
    for n,v in known.items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"R2_observed_import_source:"+n)
    return {"candidate_sources":len(m["source_members"]),"retained_R36_sources":95,"R2_observed_import_sources":len(known)}
def inventory(root,paths):
    out={}
    for p in paths:
        d=root/p
        if d.is_file() or d.is_symlink():files=[d]
        else:files=[x for x in d.rglob("*") if x.is_file() or x.is_symlink()]
        for f in files:out[f.relative_to(root).as_posix()]=sha(file_bytes(f))
    return out
def prepare(repo,historical,candidate,out,r2zip,r60zip,r3zip,r4zip,r5zip):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,BASE+"^{tree}")==BASE_TREE,"R4_input_identity")
    failure_audit(repo,r3zip,out)
    r4_failure_audit(repo,r4zip,out)
    r5_failure_audit(repo,r5zip,out)
    need(rev(historical,"HEAD")==HIST and rev(historical,"HEAD^{tree}")==HIST_TREE,"historical_reference_identity")
    r2=archive_audit(repo,r2zip,R2,R2_EVIDENCE,"e53b0a5983822ed05dffe29e9f91123242dd2552",R2_ZIP,8)
    need(r2["status"]=="R60_FORMAL_PREPARATION_R2_SOURCE_CLOSURE_REVIEW_PASS" and r2["candidate_tree"]==R2_TREE and r2["base"]==R2_BASE and r2["candidate_additions"]==73 and r2["normal_import_probes"]==r2["optimized_import_probes"]==72 and r2["normal_optimized_import_projection_exact"] is True and r2["execution_permission"] is False,"R2_receipt_scope")
    prior=archive_audit(repo,r60zip,R60,FROZEN,"62aff6844162da5703b3c3b44576e410616a46cd",R60_ZIP,400)
    need(prior["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_INDEPENDENT_PASS" and prior["tested_head"]=="e05e39a7d2e8a240a4a4507f34909f0c4f401356" and prior["actual_read_operations"]==2 and prior["authority"] is False and prior["execution_permission"] is False,"R60_prior_scope")
    need(os.environ["RUNNER_NAME"]!=prior["runner"] and Path("/proc/sys/kernel/random/boot_id").read_text().strip()!=prior["independent_boot"],"R3_runner_distinct")
    mb=(repo/R2/"candidate-manifest.json").read_bytes()
    need(blob(mb)==r2["candidate_manifest_blob"]=="fc693c912d165c9b6f142afbf4dd59eea7dca331" and sha(mb)==r2["candidate_manifest_sha256"],"manifest_pin")
    m=json.loads(mb);need(len(m["source_members"])==72 and m["authority"] is False and m["execution_permission"] is False,"manifest_scope")
    f=entries(repo,FROZEN,[D]);main=entries(repo,BASE);adds=[]
    for n,v in m["source_members"].items():
        need(n not in main and f[n]==(v["mode"],"blob",v["git_blob"]) and blob((repo/n).read_bytes())==v["git_blob"] and sha((repo/n).read_bytes())==v["sha256"],"candidate_member:"+n)
        adds.append((n,v["mode"],v["git_blob"]))
    moid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()
    need(moid==blob(mb) and MANIFEST not in main,"manifest_blob")
    t=index_tree(repo,adds+[(MANIFEST,"100644",moid)])
    need(t==TREE,"R5_rebased_candidate_tree")
    exact_additions(repo,t,set(m["source_members"])|{MANIFEST})
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-11T14:38:16Z","GIT_COMMITTER_DATE":"2026-12-11T14:38:16Z"}
    c=git(repo,"commit-tree",t,"-p",BASE,"-m","R60 R5 rebased exact source-review additions for live validation",env=env).decode().strip()
    git(repo,"worktree","add","--detach",str(candidate),c)
    inp=read(out/"inputs.json")
    need(inp["main"]==HIST and inp["main_tree"]==HIST_TREE and inp["source_members"]==95,"historical_inputs")
    fixture_rows={**m["verification_fixture_sources"],**m["historical_data_images"]}
    need(set(fixture_rows)==set(inp["fixture_members"]) and len(fixture_rows)==8,"fixture_domain")
    staged_modes={}
    for n,v in fixture_rows.items():
        b=(historical/n).read_bytes()
        need(blob(b)==v["git_blob"] and sha(b)==v["sha256"]==inp["fixture_members"][n],"historical_fixture:"+n)
        need(n not in entries(repo,TREE,[n]),"fixture_tracked_collision:"+n)
        permissions=file_mode(historical/n)
        install(candidate,n,b,permissions);staged_modes[n]=permissions
    for group,key in (("research/minimal_core/evidence","staged_evidence"),("research/minimal_core/memoryos/data","staged_memory")):
        for n,digest in inp[key].items():
            rel=group+"/"+n;b=(historical/rel).read_bytes()
            need(sha(b)==digest,"historical_data:"+rel)
            permissions=file_mode(historical/rel)
            install(candidate,rel,b,permissions);staged_modes[rel]=permissions
    # Stage only exact R37--R60 retained evidence directories from frozen research.
    # These bytes are verification inputs outside the candidate Git tree.
    later={}
    for n,(mode,typ,oid) in entries(repo,FROZEN,[E.rstrip("/")]).items():
        dirname=n[len(E):].split("/",1)[0]
        if not re.search(r"(?:^|[-_])r(?:3[7-9]|[45][0-9]|60)(?:[-_]|$)",dirname):continue
        need(typ=="blob" and mode in ("100644","100755") and not (repo/n).is_symlink(),"later_evidence_type:"+n)
        b=(repo/n).read_bytes()
        need(blob(b)==oid,"later_evidence_blob:"+n)
        permissions=staged_modes.get(n,file_mode(repo/n))
        install(candidate,n,b,permissions);staged_modes[n]=permissions;later[n]=sha(b)
    need(len(later)>=3649 and R60+"receipt.json" in later,"later_evidence_domain")
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    need(len(known)==206,"R2_import_domain")
    counts=check_tree(candidate,m,known)
    paths=["research/minimal_core/evidence","research/minimal_core/memoryos/data",*fixture_rows]
    staged=inventory(candidate,paths)
    need(all(staged[n]==v for n,v in later.items()),"later_evidence_staging")
    need(set(staged_modes)==set(staged),"staged_mode_domain")
    need(all(file_mode(candidate/n)==v for n,v in staged_modes.items()),"staged_mode_exact")
    put(out,"r4-staged-file-modes.json",{"modes":staged_modes,"preserve_historical_source_modes":True,"authority":False,"execution_permission":False})
    permission_preflight(historical,candidate,out)
    runner_diagnostic(candidate,out)
    put(out,"r3-staged-verification-inputs.json",{"files":staged,"later_evidence_count":len(later),"historical_fixture_count":8,"outside_candidate_tree":True})
    put(out,"r3-candidate-binding.json",{"candidate_commit":c,"candidate_tree":t,"base":BASE,"research_verification_head":os.environ["GITHUB_SHA"],"historical_reference_commit":HIST,"historical_reference_tree":HIST_TREE,"candidate_root":str(candidate.resolve()),"historical_reference_root":str(historical.resolve()),"source_counts":counts,"entrypoint":ENTRY,"entrypoint_git_blob":m["source_members"][ENTRY]["git_blob"],"R2_archive_members":8,"R2_source_review_base":R2_BASE,"R2_source_review_tree":R2_TREE,"manifest_is_historical_source_review":True,"R60_independent_archive_members":400,"previous_independent_boot":prior["independent_boot"],"previous_independent_runner":prior["runner"],"scope":"candidate live reexecution with pinned test-only inputs","authority":False,"execution_permission":False})
    print("R3 exact candidate",c,t,"staged verification files",len(staged),flush=True)
def boundary(repo,candidate,out,label):
    bind=read(out/"r3-candidate-binding.json");m=read(candidate/MANIFEST)
    need(rev(candidate,"HEAD")==bind["candidate_commit"] and str(candidate.resolve())==bind["candidate_root"],"candidate_identity:"+label)
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    counts=check_tree(candidate,m,known)
    need(counts==bind["source_counts"],"candidate_counts:"+label)
    put(out,"r3-candidate-boundary-"+label+".json",{"label":label,"candidate_commit":rev(candidate,"HEAD"),"candidate_tree":rev(candidate,"HEAD^{tree}"),"entrypoint":str((candidate/ENTRY).resolve()),"native_root":str(candidate.resolve()),"code_repository":str(candidate.resolve()),"verification_head":os.environ["GITHUB_SHA"],"counts":counts,"authority":False,"execution_permission":False})
def finish(repo,historical,candidate,out):
    bind=read(out/"r3-candidate-binding.json");m=read(candidate/MANIFEST)
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    check_tree(candidate,m,known)
    need(rev(candidate,"HEAD")==bind["candidate_commit"] and rev(historical,"HEAD")==HIST,"root_identity")
    fixture_rows={**m["verification_fixture_sources"],**m["historical_data_images"]}
    staged=inventory(candidate,["research/minimal_core/evidence","research/minimal_core/memoryos/data",*fixture_rows])
    need(staged==read(out/"r3-staged-verification-inputs.json")["files"],"candidate_verification_input_mutation")
    mode_manifest=read(out/"r4-staged-file-modes.json")["modes"]
    need(set(mode_manifest)==set(staged) and all(file_mode(candidate/n)==v for n,v in mode_manifest.items()),"staged_modes_changed")
    preflight=read(out/"r4-mode-copy-preflight.json")
    need(len(preflight["actual_lock_copies"])==len(preflight["readonly_reproductions"])==9 and preflight["historical_sources_unchanged"] is True,"permission_preflight_retained")
    for n in ("normal-before","normal-after","optimized-before","optimized-after"):
        v=read(out/("r3-candidate-boundary-"+n+".json"))
        need(v["candidate_commit"]==bind["candidate_commit"] and v["candidate_tree"]==TREE and v["code_repository"]==v["native_root"]==bind["candidate_root"] and v["verification_head"]==os.environ["GITHUB_SHA"],"live_candidate_boundary:"+n)
    prior=read(repo/R60/"receipt.json")
    fresh=read(out/"r60-independent-result.json")
    need(fresh["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_INDEPENDENT_PASS" and fresh["independent_runner_certified"] is True and fresh["independent_boot"]!=prior["independent_boot"] and fresh["independent_runner"]!=prior["runner"],"fresh_execution")
    for k in ("semantic","prior_protocol_refusals","additional_fixture_refusals"):
        need(fresh["independent_audit"][k]==prior["independent_audit"][k],"independent_projection:"+k)
    need(fresh["actual_read_operations"]==fresh["completed_receipts"]==fresh["worker_post_reobservations"]==2 and fresh["actual_protocol_refusals"]==16 and fresh["additional_fixture_refusals"]==20,"live_counts")
    for mode in ("normal","optimized"):
        s=fresh["mode_stats"][mode];o=prior["mode_stats"][mode]
        cp=(out/("r57-service-"+mode)/"checkpoint.jsonl").read_bytes()
        need(s["result"]["bytes"]==10834 and sha(cp[:10834])==s["result"]["sha256"] and s["execution_journal_sha256"]!=o["execution_journal_sha256"] and s["scope"]["boot_id"]!=o["scope"]["boot_id"] and 0<s["total_cpu_usec"]<=180000000,"live_operation:"+mode)
    for k in ("authority","execution_permission","production_activation","global_exactly_once_proved","crash_recovery_qualification_certified"):need(fresh[k] is False,"nonpromotion:"+k)
    observations=[read(out/("r6-main-"+label+".json")) for label in ("normal-before","normal-after","optimized-before","optimized-after","finish")]
    base_stable=all(x["matches_fixed_base"] for x in observations)
    result={"status":"R60_FORMAL_PREPARATION_R6_CANDIDATE_LIVE_REEXECUTION_PASS","base":BASE,"candidate_commit":bind["candidate_commit"],"candidate_tree":TREE,"candidate_manifest_sha256":sha((candidate/MANIFEST).read_bytes()),"verification_head":os.environ["GITHUB_SHA"],"actual_candidate_source_and_native_root":True,"historical_reference_only":True,"historical_R36_identity_not_reassigned":True,"verification_inputs_not_candidate_tree_members":True,"staged_verification_inputs":len(staged),"candidate_source_counts":bind["source_counts"],"actual_read_operations":2,"completed_receipts":2,"worker_post_reobservations":2,"actual_protocol_refusals":16,"additional_fixture_refusals":20,"fresh_boot":fresh["independent_boot"],"fresh_runner":fresh["independent_runner"],"prior_independent_semantics_exact":True,"mode_stats":fresh["mode_stats"],"prior_R3_failure_members_revalidated":245,"historical_modes_preserved":True,"actual_readonly_copy_refusals_reproduced":9,"actual_writable_lock_copies_verified":9,"fault_copy_writes_verified":12,"prior_R4_failure_members_revalidated":217,"prior_R5_failure_members_revalidated":411,"supervisor_policy_unchanged":True,"runner_diagnostic_sha256":sha((out/"r6-runner-diagnostic.json").read_bytes()),"R2_source_review_base":R2_BASE,"R2_source_review_tree":R2_TREE,"main_observations":observations,"main_matches_fixed_base_at_all_observations":base_stable,"candidate_live_reexecution_certified":True,"scope_limited_to_fixed_research_read_with_pinned_inputs":True,"formal_candidate_ready_for_governance_review":base_stable,"current_base_reconciliation_required":not base_stable,"governance_certified":False,"current_native_execution_eligibility":"HOLD","authority":False,"execution_permission":False,"production_activation":False}
    put(out,"r6-result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="prepare":prepare(*(Path(x).resolve() for x in sys.argv[2:]))
    elif sys.argv[1]=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif sys.argv[1]=="observe-main":observe_main(Path(sys.argv[2]).resolve(),sys.argv[3],sys.argv[4])
    elif sys.argv[1]=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
