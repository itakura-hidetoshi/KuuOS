"""R44 independent third-runner custody re-observation.
Requires the fixed provider artifact identity and exact archived evidence.
No current qualification or independent provider trust is constructed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-48722801628-1"
PIN="d8853304db4a204709391ecb784195f2989e6b0f"
TESTED="95631d1359bdd107625f9c44d80ab75407764c76"
CUSTODY="a5b2e9f3ef9190e3173b977450413555a79ad5bfe9b6cd41db3e3275b41933de"
CONSUMER="fa724d01c728d421d87e6df099a4ebe9f3980e831cd24934aec0360e3b4681f9"
PRODUCER="ee4ee5cd1ee76e729910d3c741fab028e60aba6e78a0f64fa1b4a02b2adb9f0b"
MANIFEST="a0604275badaa79dfc3115503a197d2eb2c073c0133dee4c68281657cb26ec57"
PB="b3cef6ff-d16c-4467-a8d0-d7d74f0104c4"
CB="bc95c03f-fba0-41e5-ada4-258ee886542a"
PR="GitHub Actions 1000448156";CR="GitHub Actions 1000448157"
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
def zip_bytes(path,digest,number):
    need(h(path.read_bytes())==digest,"archive_sha256")
    with zipfile.ZipFile(path) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==number and z.testzip() is None,"archive_crc_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and str(v["workflow_run"]["id"])=="48722801628" and v["workflow_run"]["head_sha"]==TESTED,"provider_identity")
def finish(repo,custody,consumer,producer,out):
    cpu=time.process_time_ns();start=time.monotonic_ns()
    old=mod(repo,"r44_cross_runner_checkpoint_sandbox");c=mod(repo,"r43_monotone_checkpoint_store");r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit");ind=mod(repo,"r42_witnessed_reservation_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="83ce4ccb98b051c29c0127abe7b27c5c4e5279a0" and v["tested_head"]==TESTED and v["status"]=="R44_R1_CROSS_RUNNER_CHECKPOINT_SANDBOX_PASS" and v["run_id"]=="48722801628" and v["runner"]==CR and v["producer_boot"]==PB and v["consumer_boot"]==CB and v["independent_runner_certified"] is False,"receipt")
    boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(boot not in (PB,CB,old.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,"GitHub Actions 1000448155"),"independent_runner_boot")
    cb=zip_bytes(consumer,CONSUMER,3)
    need(set(cb)==set(v["files"]) and {x.name for x in d.iterdir() if x.is_file()}==set(cb)|{"receipt.json"},"consumer_domain")
    for n,b in cb.items():need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"consumer_git_exact:"+n)
    metadata(json.loads(cb["custody-metadata.json"]),"16491505984",CUSTODY)
    for aid,digest,label in (("16491505984",CUSTODY,"custody"),("16490977330",CONSUMER,"consumer"),("16490747702",PRODUCER,"producer")):metadata(read(out/(label+"-metadata.json")),aid,digest)
    need(custody.read_bytes()==cb["custody.zip"],"third_download_byte_equality")
    blobs=zip_bytes(custody,CUSTODY,29);pb=zip_bytes(producer,PRODUCER,3)
    need(set(pb)=={"r44-parent-audit.json","r44-producer-receipt.json","r44-producer-meter.json"},"producer_domain")
    m=json.loads(blobs["manifest.json"]);old.flags(m)
    need(blobs["manifest.json"]==pb["r44-producer-receipt.json"] and h(blobs["manifest.json"])==MANIFEST and m["producer_boot"]==PB and m["producer_runner"]==PR and m["source_main"]==TESTED and m["run_id"]=="48722801628" and m["run_attempt"]=="1" and m["parent_commit"]==old.PIN,"manifest_binding")
    need(set(blobs)==set(m["files"])|{"manifest.json"} and all(h(blobs[n])==x for n,x in m["files"].items()),"manifest_exact")
    audit=json.loads(pb["r44-parent-audit.json"]);old.flags(audit)
    need(audit["members"]==68 and audit["exact_git_bytes"] is True and audit["crc"] is True and audit["parent_archive_sha256"]==old.ZIP,"parent_audit")
    meter=json.loads(pb["r44-producer-meter.json"]);old.flags(meter)
    need(0<meter["cpu_usec"]<=180000000 and 0<meter["elapsed_ns"]<=240000000000,"producer_budget")
    original=json.loads(cb["r44-result.json"]);old.flags(original)
    need(len(original["refusals"])==15 and original["independent_snapshot_reconstructions"]==12 and original["custody_members"]==29,"prior_scope")
    tests=[];modes={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));tests.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        mm=m["modes"][mode];log=blobs[mode+"/checkpoint-log.jsonl"];lines=log.splitlines(keepends=True);need(len(lines)==6,"checkpoint_count")
        prev="0"*64;prior=None;prevb=prevz=b""
        for i,(line,label) in enumerate(zip(lines,LABELS)):
            e=json.loads(line);base=dict(schema="r43-checkpoint-v1",seq=i,prev=prev,payload=e["payload"])
            need(e==dict(**base,sha256=h(raw(base))) and raw(e)==line and type(e["seq"]) is int,"checkpoint_chain")
            prev=e["sha256"]
            b=blobs[mode+"/"+label+"-journal.jsonl"];z=blobs[mode+"/"+label+"-witness.jsonl"]
            need(b.startswith(prevb) and z.startswith(prevz) and len(z)>len(prevz),"checkpoint_prefix")
            root=e["payload"]["root"] if prior is None else prior["root"];cp=root if prior is None else prior["witness_tip"]
            x=ind.inspect(z,b,cp,r,p,j);expected=dict(store_id=mm["store_id"],root=root,witness_tip=x["witness_tip"],journal=dict(bytes=len(b),sha256=h(b)),witness=dict(bytes=len(z),sha256=h(z)),commits=x["commits"],aborts=x["aborts"])
            need(x["status"]=="MATCHED" and raw(expected)==raw(e["payload"]),"independent_descriptor")
            prevb,prevz,prior=b,z,expected
        need(prev==mm["checkpoint_tip"] and prior["witness_tip"]==mm["witness_tip"] and mm["checkpoint_records"]==6,"checkpoint_tip")
        local=dict(checkpoint=log,journal=prevb,witness=prevz)
        actual=old.verify(c,r,p,j,w,m,blobs,mode,local,prev);old.flags(actual)
        need(raw(actual)==raw(original["mode_stats"][mode]["verification"]),"consumer_semantics")
        # Re-evaluate the prior rollback and all previous rejection reasons.
        g=blobs[mode+"/genesis-journal.jsonl"];gz=blobs[mode+"/genesis-witness.jsonl"];rolled=blobs[mode+"/root-rollback-counterexample.jsonl"]
        weak=c.state(rolled,mm["store_id"]);need(c.snapshot(r,p,j,w,mm["store_id"],g,gz,weak["latest"])==weak["latest"],"root_rollback_counterexample")
        other="optimized" if mode=="normal" else "normal"
        for name,loc,tip,reason in [
          ("joint_local_rollback",dict(checkpoint=rolled,journal=g,witness=gz),prev,"HOLD:local_checkpoint_rollback_or_change"),
          ("local_journal_witness_rollback",dict(local,journal=g,witness=gz),prev,"HOLD:checkpoint_prefix:journal"),
          ("old_external_pin",local,weak["tip"],"HOLD:external_checkpoint_pin"),
          ("same_length_checkpoint_change",dict(local,checkpoint=log[:-2]+b"X\n"),prev,"HOLD:local_checkpoint_rollback_or_change"),
          ("journal_change",dict(local,journal=prevb[:-2]+b"X\n"),prev,"HOLD:checkpoint_prefix:journal"),
          ("witness_change",dict(local,witness=prevz[:-2]+b"X\n"),prev,"HOLD:checkpoint_prefix:witness"),
          ("foreign_mode",dict(local,checkpoint=blobs[other+"/checkpoint-log.jsonl"]),prev,"HOLD:local_checkpoint_rollback_or_change")]:
            refused(mode,name,lambda loc=loc,tip=tip:old.verify(c,r,p,j,w,m,blobs,mode,loc,tip),reason)
        # Additional tests on local copies: append garbage, foreign pin,
        # foreign journal and witness. No mutation to retained evidence.
        for name,loc,tip,reason in [
          ("checkpoint_suffix",dict(local,checkpoint=log+b"{}\n"),prev,"HOLD:local_checkpoint_rollback_or_change"),
          ("journal_suffix",dict(local,journal=prevb+b"{}\n"),prev,"HOLD:unwitnessed_suffix"),
          ("foreign_checkpoint_pin",local,m["modes"][other]["checkpoint_tip"],"HOLD:external_checkpoint_pin"),
          ("foreign_journal",dict(local,journal=blobs[other+"/clean-journal.jsonl"]),prev,"HOLD:checkpoint_prefix:journal"),
          ("foreign_witness",dict(local,witness=blobs[other+"/clean-witness.jsonl"]),prev,"HOLD:checkpoint_prefix:witness")]:
            refused(mode,name,lambda loc=loc,tip=tip:old.verify(c,r,p,j,w,m,blobs,mode,loc,tip),reason)
        modes[mode]=dict(checkpoints=6,checkpoint_tip=prev,witness_tip=prior["witness_tip"],prior_refusals=7,additional_refusals=5)
    refused("shared","wrong_artifact_digest",lambda:old.read_custody(custody,"0"*64),"HOLD:artifact_digest")
    prior_cases=[x for x in tests if x["case"] not in {"checkpoint_suffix","journal_suffix","foreign_checkpoint_pin","foreign_journal","foreign_witness"}]
    need(prior_cases==original["refusals"] and len(tests)==25,"refusal_reconstruction")
    used=(time.process_time_ns()-cpu)//1000;elapsed=time.monotonic_ns()-start
    need(0<used<=180000000 and 0<elapsed<=240000000000,"independent_budget")
    put(out/"r44-independent-result.json",dict(status="R44_R1_CROSS_RUNNER_CHECKPOINT_INDEPENDENT_PASS",independent_runner_certified=True,independent_runner=os.environ["RUNNER_NAME"],independent_boot=boot,producer_boot=PB,consumer_boot=CB,producer_runner=PR,consumer_runner=CR,custody_artifact_id="16491505984",custody_archive_sha256=CUSTODY,producer_archive_sha256=PRODUCER,consumer_archive_sha256=CONSUMER,consumer_members_rehashed=3,custody_members=29,producer_members=3,exact_custody_redownload=True,consumer_git_exact=True,independent_checkpoint_reconstructions=12,prior_refusals_rederived=15,additional_refusals=10,refusals=tests,mode_stats=modes,producer_cpu_usec=meter["cpu_usec"],consumer_cpu_usec=original["consumer_cpu_usec"],independent_cpu_usec=used,independent_elapsed_ns=elapsed,process_only_budget=True,artifact_pin_required=True,provider_availability_required=True,local_rollback_fixture_only=True,**old.FLAGS))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:]))
