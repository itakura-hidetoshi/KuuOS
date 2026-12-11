"""R44 R1: cross-runner checkpoint custody using an Actions artifact.
Only non-effect research snapshots; no production authority or provider-admin
rollback protection. Custody depends on an externally retained artifact identity
and digest and the provider's availability, integrity and access policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-checkpoint-r43-independent-48721774965-1"
PIN="e4e85c3b8ea49c8cca5a4dd56319893da27ca796"
BOOT="6c2a2e25-bc8f-4e3a-80e9-bf5c2091462a"
ZIP="f38a6db5a412b2842911d8003c14bb746c3267b799f37a9c03b07197270be29f"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
 production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
 external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
 current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
 universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,native_reservation=False,
 requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
 historical_resolution_not_current_qualification=True,provider_admin_rollback_protection=False,
 independent_provider_failure_domains=False,production_checkpoint_authority_certified=False)
MODES=("normal","optimized")
LABELS=("genesis","normal","aborted","recovered","committed_lost_response","clean")
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def inventory(d):return {x.relative_to(d).as_posix():h(x.read_bytes()) for x in sorted(d.rglob("*")) if x.is_file()}
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"non_authority")
def archive_audit(repo,archive,out):
    d=repo/P;rp=d/"receipt.json";v=read(rp)
    old=mod(repo,"r43_checkpoint_independent");old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="97ad8170f460038eb4fbcc4f21cf7aa39486b203","parent_receipt")
    need(v["status"]=="R43_R1_MONOTONE_CHECKPOINT_STORE_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["tested_head"]=="ae8094ffe5d1eb3792a63f074b35ebb3e1aea555" and v["run_id"]=="48721774965" and v["runner"]=="GitHub Actions 1000448155" and v["independent_boot"]==BOOT and v["additional_refusals"]==22 and v["independent_checkpoint_reconstructions"]==12,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==68 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_crc")
        need(set(inventory(d))==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    extra=read(d/"r43-independent-extra.json");need(h((d/"r43-independent-extra.json").read_bytes())==v["extra_sha256"] and len(extra["additional_cases"])==22 and extra["actual_two_process_cas"] is True,"parent_extra")
    put(out/"r44-parent-audit.json",dict(members=68,crc=True,exact_git_bytes=True,parent_archive_sha256=ZIP,parent_boot=BOOT,checkpoint_reconstructions=12,retained_additional_refusals=22,**FLAGS))
def pair(d,label):return ((d/(label+"-journal.jsonl")).read_bytes(),(d/(label+"-witness.jsonl")).read_bytes())
def copyfile(src,dst):
    dst.parent.mkdir(parents=True,exist_ok=True)
    with dst.open("xb") as f:f.write(src.read_bytes());f.flush();os.fsync(f.fileno())
def produce(repo,archive,out,custody):
    start=time.monotonic_ns();cpu=time.process_time_ns()
    archive_audit(repo,archive,out)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!="GitHub Actions 1000448155","fresh_producer")
    c=mod(repo,"r43_monotone_checkpoint_store");r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit")
    modes={}
    for mode in MODES:
        q=repo/P/("r43-"+mode);fresh=repo/P/("r42-"+mode);dst=custody/mode
        v=read(q/"result.json");b=(q/"checkpoint-log.jsonl").read_bytes();s=c.state(b,v["store_id"])
        need(s==v["latest"],"producer_tip")
        for n in ("checkpoint-log.jsonl","root-rollback-counterexample.jsonl"):
            copyfile(q/n,dst/n)
        for label in LABELS:
            for name in ("journal","witness"):
                n=label+"-"+name+".jsonl";copyfile(fresh/n,dst/n)
        a,z=pair(dst,"clean");need(c.snapshot(r,p,j,w,v["store_id"],a,z,s["latest"])==s["latest"],"producer_snapshot")
        modes[mode]=dict(store_id=v["store_id"],checkpoint_tip=s["tip"],witness_tip=s["latest"]["witness_tip"],checkpoint_records=s["next_seq"])
    manifest=dict(schema="r44-cross-runner-custody-v1",producer_boot=boot(),producer_runner=os.environ["RUNNER_NAME"],
        source_main=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],run_attempt=os.environ["GITHUB_RUN_ATTEMPT"],
        parent_commit=PIN,modes=modes,files=inventory(custody),**FLAGS)
    put(custody/"manifest.json",manifest);put(out/"r44-producer-receipt.json",manifest)
    elapsed=time.monotonic_ns()-start;used=(time.process_time_ns()-cpu)//1000
    need(0<used<=180000000 and 0<elapsed<=240000000000,"producer_observed_budget")
    put(out/"r44-producer-meter.json",dict(cpu_usec=used,elapsed_ns=elapsed,process_only=True,not_hard_realtime=True,**FLAGS))
def read_custody(zp,digest):
    need(h(zp.read_bytes())==digest,"HOLD:artifact_digest")
    with zipfile.ZipFile(zp) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==29 and z.testzip() is None,"HOLD:artifact_domain")
        m=json.loads(z.read("manifest.json"));flags(m)
        need(set(ns)==set(m["files"])|{"manifest.json"},"HOLD:artifact_members")
        b={n:z.read(n) for n in ns}
        need(all(h(b[n])==sha for n,sha in m["files"].items()),"HOLD:artifact_member_digest")
        return m,b
def verify(c,r,p,j,w,manifest,blobs,mode,local,expected):
    m=manifest["modes"][mode]
    need(expected==m["checkpoint_tip"],"HOLD:external_checkpoint_pin")
    log=blobs[mode+"/checkpoint-log.jsonl"];remote=c.state(log,m["store_id"])
    need(remote["tip"]==expected and remote["next_seq"]==6 and remote["latest"]["witness_tip"]==m["witness_tip"],"HOLD:external_checkpoint_binding")
    # Local checkpoint, journal and witness are all untrusted bytes.
    need(local["checkpoint"]==log,"HOLD:local_checkpoint_rollback_or_change")
    v=c.snapshot(r,p,j,w,m["store_id"],local["journal"],local["witness"],remote["latest"])
    need(v==remote["latest"],"HOLD:local_snapshot_not_checkpointed")
    return dict(status="CROSS_RUNNER_CHECKPOINT_MATCHED_HISTORICAL",external_tip=expected,witness_tip=v["witness_tip"],**FLAGS)
def consume(repo,zp,out,artifact_id,digest,expected_manifest_hash,producer_boot,producer_runner):
    start=time.monotonic_ns();cpu=time.process_time_ns()
    c=mod(repo,"r43_monotone_checkpoint_store");r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit");old=mod(repo,"r42_witnessed_reservation_independent")
    manifest,blobs=read_custody(zp,digest)
    need(h(blobs["manifest.json"])==expected_manifest_hash and manifest["producer_boot"]==producer_boot and manifest["producer_runner"]==producer_runner and manifest["source_main"]==os.environ["GITHUB_SHA"] and manifest["run_id"]==os.environ["GITHUB_RUN_ID"] and manifest["run_attempt"]==os.environ["GITHUB_RUN_ATTEMPT"],"custody_invocation")
    need(boot()!=producer_boot and boot()!=BOOT and os.environ["RUNNER_NAME"]!=producer_runner,"separate_runner_boot")
    need(set(manifest["modes"])==set(MODES) and manifest["parent_commit"]==PIN,"manifest_scope")
    tests=[];modes={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));tests.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        m=manifest["modes"][mode];tip=m["checkpoint_tip"]
        log=blobs[mode+"/checkpoint-log.jsonl"];events=json.loads(b"["+b",".join(log.splitlines())+b"]")
        prevb=prevz=b"";prev=None
        for idx,label in enumerate(LABELS):
            b=blobs[mode+"/"+label+"-journal.jsonl"];z=blobs[mode+"/"+label+"-witness.jsonl"]
            need(b.startswith(prevb) and z.startswith(prevz) and len(z)>len(prevz),"custody_prefix")
            s=old.inspect(z,b,(events[0]["payload"]["root"] if prev is None else prev["witness_tip"]),r,p,j)
            expected=dict(store_id=m["store_id"],root=events[0]["payload"]["root"],witness_tip=s["witness_tip"],journal=dict(bytes=len(b),sha256=h(b)),witness=dict(bytes=len(z),sha256=h(z)),commits=s["commits"],aborts=s["aborts"])
            need(s["status"]=="MATCHED" and raw(expected)==raw(events[idx]["payload"]),"independent_custody_reconstruction")
            prevb,prevz,prev=b,z,expected
        local=dict(checkpoint=log,journal=prevb,witness=prevz)
        ok=verify(c,r,p,j,w,manifest,blobs,mode,local,tip);flags(ok)
        rolled=blobs[mode+"/root-rollback-counterexample.jsonl"]
        weak=c.state(rolled,m["store_id"]);g=blobs[mode+"/genesis-journal.jsonl"];gz=blobs[mode+"/genesis-witness.jsonl"]
        need(c.snapshot(r,p,j,w,m["store_id"],g,gz,weak["latest"])==weak["latest"],"old_local_root_counterexample")
        refused(mode,"joint_local_rollback",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(checkpoint=rolled,journal=g,witness=gz),tip),"HOLD:local_checkpoint_rollback_or_change")
        refused(mode,"local_journal_witness_rollback",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(checkpoint=log,journal=g,witness=gz),tip),"HOLD:checkpoint_prefix:journal")
        refused(mode,"old_external_pin",lambda:verify(c,r,p,j,w,manifest,blobs,mode,local,weak["tip"]),"HOLD:external_checkpoint_pin")
        refused(mode,"same_length_checkpoint_change",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(local,checkpoint=log[:-2]+b"X\n"),tip),"HOLD:local_checkpoint_rollback_or_change")
        refused(mode,"journal_change",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(local,journal=prevb[:-2]+b"X\n"),tip),"HOLD:checkpoint_prefix:journal")
        refused(mode,"witness_change",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(local,witness=prevz[:-2]+b"X\n"),tip),"HOLD:checkpoint_prefix:witness")
        other="optimized" if mode=="normal" else "normal"
        refused(mode,"foreign_mode",lambda:verify(c,r,p,j,w,manifest,blobs,mode,dict(local,checkpoint=blobs[other+"/checkpoint-log.jsonl"]),tip),"HOLD:local_checkpoint_rollback_or_change")
        # No local repair or operation replay. Only read retained bytes.
        modes[mode]=dict(checkpoints=6,refusals=7,old_local_counterexample=True,verification=ok)
    refused("shared","wrong_artifact_digest",lambda:read_custody(zp,"0"*64),"HOLD:artifact_digest")
    elapsed=time.monotonic_ns()-start;used=(time.process_time_ns()-cpu)//1000
    need(0<used<=180000000 and 0<elapsed<=240000000000,"consumer_observed_budget")
    put(out/"r44-result.json",dict(status="R44_R1_CROSS_RUNNER_CHECKPOINT_SANDBOX_PASS",independent_runner_certified=False,
        parent_members_rehashed=68,custody_artifact_id=artifact_id,custody_archive_sha256=digest,manifest_sha256=expected_manifest_hash,
        producer_runner=producer_runner,producer_boot=producer_boot,consumer_runner=os.environ["RUNNER_NAME"],consumer_boot=boot(),
        custody_members=len(blobs),mode_stats=modes,refusals=tests,independent_snapshot_reconstructions=12,
        consumer_cpu_usec=used,consumer_elapsed_ns=elapsed,process_only_budget=True,
        actual_cross_runner_transfer=True,artifact_pin_required=True,provider_availability_required=True,
        local_rollback_fixture_only=True,**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="produce":produce(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
