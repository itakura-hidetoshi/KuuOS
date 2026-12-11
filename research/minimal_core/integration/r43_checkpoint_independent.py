"""R43 independent checkpoint byte-prefix reconstruction and contention.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No production authority or independent-host claim.
"""
import copy,hashlib,importlib.util,json,os,stat,subprocess,sys,tempfile,uuid,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-checkpoint-r43-48721407248-1"
PIN="4e4322d506663b682dcdac513a3b82e9d8bf038a"
TESTED="1b3bf2e9d2aae8ac307b4e63237c7a17ebf7faba"
RUNNER="GitHub Actions 1000448152"
ZIP="25ebdaee1519c32cb84246794a4ae850310ba90474ea65c90f287874693f0a28"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,native_reservation=False,
    requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
    historical_resolution_not_current_qualification=True,independent_failure_domains=False,host_wide_rollback_protection=False)
LABELS=("genesis","normal","aborted","recovered","committed_lost_response","clean")
REFUSALS=["HOLD:checkpoint_cas","HOLD:checkpoint_unresolved","HOLD:checkpoint_unresolved","HOLD:checkpoint_prefix:journal","HOLD:checkpoint_prefix:journal","HOLD:checkpoint_unresolved","HOLD:checkpoint_prefix:witness","HOLD:checkpoint_torn"]
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"independent_non_authority")
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/("research/minimal_core/integration/"+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def pair(q,label):return ((q/(label+"-journal.jsonl")).read_bytes(),(q/(label+"-witness.jsonl")).read_bytes())
def audit(repo,d):
    old=mod(repo,"r42_witnessed_reservation_independent");r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join")
    report=read(d/"r43-result.json");flags(report)
    need(report["status"]=="R43_R1_MONOTONE_CHECKPOINT_STORE_SANDBOX_PASS" and report["independent_runner_certified"] is False and report["fixture_only"] is True and report["privilege_separated_local_store"] is True and report["external_host_not_constructed"] is True and report["root_joint_rollback_counterexample"] is True and report["parent_members_rehashed"]==54,"report_scope")
    stats={};boots=set();sem=[]
    for mode in ("normal","optimized"):
        q=d/("r43-"+mode);v=read(q/"result.json");flags(v);fresh=d/("r42-"+mode)
        meter=read(d/("r42-cgroup-"+mode+".json"));rv=read(fresh/"result.json");boots.add(meter["boot_id"])
        need(meter["boot_id"]==rv["scope"]["boot_id"] and meter["drained"] is True and meter["exit_code"]==0 and meter["result"]=="OBSERVED_RESEARCH_ONLY" and meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        b=(q/"checkpoint-log.jsonl").read_bytes();need(h(b)==v["checkpoint_sha256"] and b.endswith(b"\n"),"checkpoint_bytes")
        lines=b.splitlines(keepends=True);need(len(lines)==len(v["transitions"])==6,"checkpoint_count")
        prev="0"*64;prevb=prevz=b"";prior=None
        for i,(line,label) in enumerate(zip(lines,LABELS)):
            ev=json.loads(line);payload=ev["payload"];base=dict(schema="r43-checkpoint-v1",seq=i,prev=prev,payload=payload)
            need(type(ev["seq"]) is int and ev==dict(**base,sha256=pin(base)) and raw(ev)==line,"checkpoint_chain")
            prev=ev["sha256"];x,z=pair(fresh,label)
            need(x.startswith(prevb) and z.startswith(prevz) and len(z)>len(prevz),"exact_prefix")
            cp=rv["root_checkpoint"] if prior is None else prior["witness_tip"]
            observed=old.inspect(z,x,cp,r,p,j)
            need(observed["status"]=="MATCHED" and observed["pending"] is None,"snapshot_final")
            expected=dict(store_id=v["store_id"],root=rv["root_checkpoint"],witness_tip=observed["witness_tip"],journal=dict(bytes=len(x),sha256=h(x)),witness=dict(bytes=len(z),sha256=h(z)),commits=observed["commits"],aborts=observed["aborts"])
            need(raw(payload)==raw(expected),"independent_descriptor")
            need(v["transitions"][i]==dict(tip=prev,next_seq=i+1,latest=payload),"transition")
            if i==0:need(payload["commits"]==payload["aborts"]==0 and payload["root"]==payload["witness_tip"],"genesis")
            elif i==2:need(payload["journal"]==prior["journal"] and payload["aborts"]==prior["aborts"]+1,"abort_preserves_journal")
            prevb,prevz,prior=x,z,payload
        need(v["latest"]==dict(tip=prev,next_seq=6,latest=prior) and v["verified"]["checkpoint_tip"]==prev and v["verified"]["witness_tip"]==prior["witness_tip"],"latest")
        flags(v["verified"]);need(v["verified"]["status"]=="CHECKPOINT_MATCHED_HISTORICAL","historical")
        need((q/"torn-checkpoint.jsonl").read_bytes()==b[:-1] and (q/"root-rollback-counterexample.jsonl").read_bytes()==lines[0],"retained_counterexample")
        need(v["refusals"]==REFUSALS and v["actual_service_sigkill"]==2 and v["actual_uid_denials"]==4 and v["root_uid"]==0 and v["unprivileged_uid"]>0 and len(set(v["separate_service_pids"]))>=2 and v["checkpoint_file_mode"]=="0600" and v["checkpoint_dir_mode"]=="0700" and v["same_snapshot_idempotent"] is True and v["root_joint_rollback_counterexample"] is True,"test_domain")
        combined=read(d/("r43-combined-"+mode+".json"));need(0<combined["cpu_usec"]<=180000000 and 0<combined["elapsed_ns"]<=240000000000,"budget")
        stats[mode]=dict(checkpoints=6,refusals=8,actual_uid_denials=4,actual_service_sigkill=2,combined_cpu_usec=combined["cpu_usec"],combined_elapsed_ns=combined["elapsed_ns"],fresh_r42_cpu_usec=meter["cpu_delta"]["usage_usec"])
        sem.append((v["refusals"],[x["latest"]["commits"] for x in v["transitions"]],[x["latest"]["aborts"] for x in v["transitions"]]))
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    return dict(boot=next(iter(boots)),modes=stats)
def parent(repo,archive,out):
    d=repo/P;rp=d/"receipt.json";v=read(rp);flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="28b0f43d6e859478b76972c0ba40147e2b40d55c","receipt_pin")
    need(v["status"]=="R43_R1_MONOTONE_CHECKPOINT_STORE_SANDBOX_PASS" and v["run_id"]=="48721407248" and v["runner"]==RUNNER and v["tested_head"]==TESTED and len(v["files"])==65,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==65 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"archive_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    x=audit(repo,d)
    put(out/"r43-independent-parent-audit.json",dict(members=65,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**x,authority=False,execution_permission=False))
def extra(repo,d,uid,gid):
    need(os.geteuid()==0 and uid>0 and gid>0,"root_fixture")
    c=mod(repo,"r43_monotone_checkpoint_store");old=mod(repo,"r43_checkpoint_sandbox")
    tests=[]
    for mode in ("normal","optimized"):
        fresh=d/("r42-"+mode);base=read(d/("r43-"+mode)/"result.json");ident=base["store_id"]
        log=(d/("r43-"+mode)/"checkpoint-log.jsonl").read_bytes();events=[json.loads(x) for x in log.splitlines()]
        def refused(name,fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));tests.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def rechain(xs):
            prev="0"*64;lines=[]
            for i,payload in enumerate(xs):
                e=dict(schema="r43-checkpoint-v1",seq=i,prev=prev,payload=payload);prev=pin(e);lines.append(raw(dict(**e,sha256=prev)))
            return b"".join(lines)
        def mutated(name,idx,change,reason):
            xs=copy.deepcopy([e["payload"] for e in events]);change(xs[idx]);b=rechain(xs)
            need(b!=log,"mutation");refused(name,lambda:c.state(b,ident),reason)
        mutated("foreign_store",1,lambda x:x.__setitem__("store_id","0"*64),"HOLD:checkpoint_domain")
        mutated("root_change",1,lambda x:x.__setitem__("root","0"*64),"HOLD:checkpoint_regression")
        mutated("witness_length_regression",1,lambda x:x["witness"].__setitem__("bytes",1),"HOLD:checkpoint_regression")
        mutated("journal_length_regression",1,lambda x:x["journal"].__setitem__("bytes",1),"HOLD:checkpoint_regression")
        mutated("commit_count_regression",2,lambda x:x.__setitem__("commits",0),"HOLD:checkpoint_regression")
        mutated("bool_count",1,lambda x:x.__setitem__("commits",True),"HOLD:counts")
        refused("truncated_checkpoint",lambda:c.state(log[:-1],ident),"HOLD:checkpoint_torn")
        # Separate root service processes race on the same expected tip.
        with tempfile.TemporaryDirectory(prefix="r43-independent-") as td:
            q=Path(td);path=q/"store.jsonl";store_id=h(uuid.uuid4().bytes)
            s=old.store(repo,path,store_id);a=s.init(*pair(fresh,"genesis"))
            py=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])
            cmd=py+[str(repo/"research/minimal_core/integration/r43_checkpoint_sandbox.py"),"service",str(repo),str(path),store_id,str(fresh),"advance","normal",a["tip"],"-"]
            procs=[subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE) for _ in range(2)]
            answers=[]
            try:
                for proc in procs:
                    stdout,stderr=proc.communicate(timeout=15);need(proc.returncode==0,"service:"+stderr.decode(errors="replace"))
                    v=json.loads(stdout);need(v["uid"]==0 and v["pid"]==proc.pid,"service_identity");answers.append(v)
            finally:
                for proc in procs:
                    if proc.poll() is None:proc.kill();proc.wait()
            good=[v for v in answers if v["ok"] is True];bad=[v for v in answers if v["ok"] is False]
            need(len(good)==len(bad)==1 and bad[0]["reason"]=="HOLD:checkpoint_cas" and s.read()==good[0]["result"] and s.read()["next_seq"]==2,"cross_process_cas")
            tests.append(dict(mode=mode,case="two_process_cas",refusal="HOLD:checkpoint_cas"))
            now=s.advance(s.read()["tip"],*pair(fresh,"clean"));before=path.read_bytes()
            b,z=pair(fresh,"clean")
            refused("same_length_journal_change",lambda:s.verify(b[:-2]+b"X\n",z),"HOLD:checkpoint_prefix:journal")
            refused("same_length_witness_change",lambda:s.verify(b,z[:-2]+b"X\n"),"HOLD:checkpoint_prefix:witness")
            refused("foreign_mode_snapshot",lambda:s.verify(*pair(d/("r42-"+("optimized" if mode=="normal" else "normal")),"clean")),"HOLD:checkpoint_prefix:journal")
            need(path.read_bytes()==before and s.read()==now,"no_refused_write")
    q=d/"r43-independent-extra.json"
    put(q,dict(additional_cases=tests,actual_two_process_cas=True,fixture_only=True,authority=False,execution_permission=False));os.chown(q,uid,gid)
def finish(repo,d):
    old=read(d/"r43-independent-parent-audit.json");v=audit(repo,d)
    need(old["members"]==65 and old["exact_git_bytes"] is True and v["boot"]!=old["boot"] and v["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    x=read(d/"r43-independent-extra.json");need(len(x["additional_cases"])==22 and x["actual_two_process_cas"] is True,"extra_count")
    report=read(d/"r43-result.json");report.update(status="R43_R1_MONOTONE_CHECKPOINT_STORE_INDEPENDENT_PASS",independent_runner_certified=True,independent_boot=v["boot"],independent_runner=os.environ["RUNNER_NAME"],parent_sandbox_members=65,parent_sandbox_exact_git_bytes=True,independent_checkpoint_reconstructions=12,additional_refusals=22,actual_two_process_cas=True,independent_mode_stats=v["modes"],extra_sha256=h(raw(x)))
    flags(report);put(d/"r43-independent-result.json",report);print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="extra":extra(Path(sys.argv[2]),Path(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
