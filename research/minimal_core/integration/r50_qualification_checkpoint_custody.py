"""R50: separate-runner custody of the certified R49 qualification pair.
An immutable artifact and retained identity/digest are conditional custody,
not independent provider authority, production qualification or a live lease.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,resource,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r49-r2-independent-48754650111-1"
PIN="b3d0444a33ffa92852207e836b50ab384dc40dd2"
TESTED="8a7bc33982d8a468812db31980ed5b04522a9ed8"
BOOT="e3dea6ba-d5f6-4c19-9f4f-72777d3f982b"
RUNNER="GitHub Actions 1000448244"
ZIP="f741e25a17e0082ad8e083c1031a969c264ae66e2a2d35870b4ef65aa737aba6"
MAIN="c10037b780eb4634279669291c4de035ea8efe37"
MODES=("normal","optimized")
NAMES=("checkpoint.jsonl","root-rollback.jsonl","reservation.jsonl","qualification.jsonl")
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def modules(repo):return mod(repo,"r49_qualification_checkpoint_independent")
def flags(g,q,k):
    # Do not overwrite R49's false global/host/provider protection claims.
    return dict(**k.flags(g,q),independent_provider_failure_domains=False,
        provider_availability_required=True,provider_artifact_integrity_required=True,
        artifact_pin_required=True,history_not_live_qualification=True)
def require_flags(g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(g,q,k).items()),"HOLD:r50_non_authority")
def meter():
    return (time.monotonic_ns(),time.process_time_ns(),resource.getrusage(resource.RUSAGE_CHILDREN))
def measured(start):
    t,c,r=start;end=resource.getrusage(resource.RUSAGE_CHILDREN)
    cpu=(time.process_time_ns()-c)//1000+int((end.ru_utime+end.ru_stime-r.ru_utime-r.ru_stime)*1000000);elapsed=time.monotonic_ns()-t
    need(0<cpu<=180000000 and 0<elapsed<=240000000000,"HOLD:r50_observed_budget")
    return dict(cpu_usec=cpu,elapsed_ns=elapsed,measurement="supervisor_plus_waited_children_rusage",not_hard_realtime=True)
def parent(repo,archive,out):
    old=modules(repo);r,p,j,g,q,k=old.modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="ed8691fcb0f37b1c15232700a1fbda2dba1562e9","parent_receipt_pin")
    need(v["status"]=="R49_R2_QUALIFICATION_PAIR_CHECKPOINT_INDEPENDENT_PASS" and v["run_id"]=="48754650111" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and v["additional_refusals"]==34 and v["independent_checkpoint_reconstructions"]==12 and len(v["files"])==38,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==38 and set(names)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    extra=old.extra(repo,d);need(raw(extra)==(d/"r49-independent-extra.json").read_bytes() and h(raw(extra))==v["extra_sha256"],"parent_extra")
    need(len(extra["root_rollback_limitations"])==2 and all(x["root_checkpoint_and_both_logs_rollback_accepted_with_rolled_floor"] is True and x["historical_only"] is True for x in extra["root_rollback_limitations"]),"parent_limit")
    put(out/"r50-parent-audit.json",dict(members=38,crc=True,exact_git_bytes=True,archive_sha256=ZIP,reconstructed_checkpoints=12,retained_additional_refusals=34,retained_root_rollback_counterexamples=2,**flags(g,q,k)))
def retained(repo,mode,name):
    rel=P+"/"+("r49-" if name in ("checkpoint.jsonl","root-rollback.jsonl") else "r48-")+mode+"/"+name
    return git(repo,"show",PIN+":"+rel)
def fixed_mode(repo,old,mode):
    r,p,j,g,q,k=old.modules(repo)
    files={name:retained(repo,mode,name) for name in NAMES}
    v=read(repo/P/("r49-"+mode)/"result.json");ident=v["store_id"]
    st,snap=k.audit(r,p,j,g,q,ident,files["checkpoint.jsonl"],files["reservation.jsonl"],files["qualification.jsonl"],v["latest"]["tip"])
    need(raw(st)==raw(v["latest"]) and st["next_seq"]==6 and len(snap["entries"])==4 and all(e["status"]=="TERMINAL" for e in snap["entries"].values()),"fixed_mode")
    return files,dict(store_id=ident,checkpoint_tip=st["tip"],reservation_tip=snap["reservation_tip"],
        qualification_tip=snap["qualification_tip"],checkpoint_records=6,terminal_entries=4,snapshot_sha256=h(raw(snap)))
def produce(repo,archive,out,custody):
    start=meter();parent(repo,archive,out);old=modules(repo);r,p,j,g,q,k=old.modules(repo)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_producer")
    allfiles={};modes={}
    for mode in MODES:
        files,modes[mode]=fixed_mode(repo,old,mode)
        (custody/mode).mkdir()
        for name,b in files.items():
            with (custody/mode/name).open("xb") as f:f.write(b);f.flush();os.fsync(f.fileno())
            allfiles[mode+"/"+name]=h(b)
    manifest=dict(schema="r50-qualification-pair-custody-v1",source_commit=os.environ["GITHUB_SHA"],source_main=MAIN,
        run_id=os.environ["GITHUB_RUN_ID"],run_attempt=os.environ["GITHUB_RUN_ATTEMPT"],producer_runner=os.environ["RUNNER_NAME"],producer_boot=boot(),
        parent_commit=PIN,parent_archive_sha256=ZIP,modes=modes,files=allfiles,**flags(g,q,k))
    put(custody/"manifest.json",manifest);put(out/"r50-producer-receipt.json",manifest)
    put(out/"r50-producer-meter.json",dict(**measured(start),**flags(g,q,k)))
def read_custody(repo,zp,digest):
    old=modules(repo);r,p,j,g,q,k=old.modules(repo)
    need(zp.is_file(),"HOLD:r50_artifact_unavailable")
    need(k.hexpin(digest) and h(zp.read_bytes())==digest,"HOLD:r50_artifact_digest")
    with zipfile.ZipFile(zp) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        expected={mode+"/"+name for mode in MODES for name in NAMES}
        need(len(ns)==len(set(ns))==9 and set(ns)==expected|{"manifest.json"} and z.testzip() is None,"HOLD:r50_artifact_domain")
        b={n:z.read(n) for n in ns};m=json.loads(b["manifest.json"]);require_flags(g,q,k,m)
        need(raw(m)==b["manifest.json"] and set(m["files"])==expected and all(h(b[n])==m["files"][n] for n in expected),"HOLD:r50_member_digest")
    return m,b
def bind(repo,m,b,manifest_hash,producer_boot,producer_runner):
    old=modules(repo);r,p,j,g,q,k=old.modules(repo)
    need(k.hexpin(manifest_hash) and h(b["manifest.json"])==manifest_hash and raw(m)==b["manifest.json"],"HOLD:r50_manifest_pin")
    need(m["schema"]=="r50-qualification-pair-custody-v1" and m["parent_commit"]==PIN and m["parent_archive_sha256"]==ZIP and m["source_main"]==MAIN and m["source_commit"]==os.environ["GITHUB_SHA"] and m["run_id"]==os.environ["GITHUB_RUN_ID"] and m["run_attempt"]==os.environ["GITHUB_RUN_ATTEMPT"] and m["producer_boot"]==producer_boot and m["producer_runner"]==producer_runner,"HOLD:r50_invocation_binding")
    need(set(m["modes"])==set(MODES),"HOLD:r50_modes")
    for mode in MODES:
        files,desc=fixed_mode(repo,old,mode)
        need(raw(m["modes"][mode])==raw(desc),"HOLD:r50_fixed_mode")
        need(all(b[mode+"/"+n]==data for n,data in files.items()),"HOLD:r50_fixed_parent_bytes")
def verify(repo,manifest,blobs,mode,local,expected):
    old=modules(repo);r,p,j,g,q,k=old.modules(repo);m=manifest["modes"][mode]
    need(k.hexpin(expected) and expected==m["checkpoint_tip"],"HOLD:r50_external_checkpoint_pin")
    cp=blobs[mode+"/checkpoint.jsonl"];rb=blobs[mode+"/reservation.jsonl"];qb=blobs[mode+"/qualification.jsonl"]
    st,snap=k.audit(r,p,j,g,q,m["store_id"],cp,rb,qb,expected)
    need(st["next_seq"]==m["checkpoint_records"]==6 and snap["reservation_tip"]==m["reservation_tip"] and snap["qualification_tip"]==m["qualification_tip"] and h(raw(snap))==m["snapshot_sha256"],"HOLD:r50_external_checkpoint_binding")
    need(set(local)=={"checkpoint","reservation","qualification"} and local["checkpoint"]==cp,"HOLD:r50_local_checkpoint_rollback_or_change")
    _,v=k.audit(r,p,j,g,q,m["store_id"],cp,local["reservation"],local["qualification"],expected)
    need(raw(v)==raw(snap),"HOLD:r50_local_snapshot_not_checkpointed")
    return dict(status="CROSS_RUNNER_QUALIFICATION_CHECKPOINT_MATCHED_HISTORICAL",qualification="HOLD",external_checkpoint_tip=expected,reservation_tip=v["reservation_tip"],qualification_tip=v["qualification_tip"],terminal_entries=len(v["entries"]),**flags(g,q,k))
def evaluate(repo,m,b,zp,digest,manifest_hash,producer_boot,producer_runner):
    old=modules(repo);r,p,j,g,q,k=old.modules(repo);cases=[];modes={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    r48=mod(repo,"r48_persistent_qualification_independent")
    for mode in MODES:
        d=m["modes"][mode];cp=b[mode+"/checkpoint.jsonl"];rb=b[mode+"/reservation.jsonl"];qb=b[mode+"/qualification.jsonl"]
        ident=d["store_id"];tip=d["checkpoint_tip"];es=old.chain(cp,"r49-qualification-pair-checkpoint-v1")
        need(len(es)==6,"checkpoint_count")
        for i,e in enumerate(es):
            x,y=old.pair(rb,qb,i)
            need(raw(old.expected_snapshot(r48,g,ident,x,y))==raw(e["payload"]),"independent_snapshot")
        local=dict(checkpoint=cp,reservation=rb,qualification=qb)
        ok=verify(repo,m,b,mode,local,tip);require_flags(g,q,k,ok)
        b3,z3=old.pair(rb,qb,3);b4,z4=old.pair(rb,qb,4)
        rolled=b[mode+"/root-rollback.jsonl"];historical_tip=es[3]["sha256"]
        st,snap=k.audit(r,p,j,g,q,ident,rolled,b3,z3,historical_tip)
        need(st["next_seq"]==4 and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"retained_root_rollback_limit")
        other="optimized" if mode=="normal" else "normal"
        def run(local0=local,expected=tip):return verify(repo,m,b,mode,local0,expected)
        refused(mode,"joint_local_rollback",lambda:run(dict(checkpoint=rolled,reservation=b3,qualification=z3)),"HOLD:r50_local_checkpoint_rollback_or_change")
        refused(mode,"stale_external_pin",lambda:run(expected=historical_tip),"HOLD:r50_external_checkpoint_pin")
        refused(mode,"missing_external_pin",lambda:run(expected=None),"HOLD:r50_external_checkpoint_pin")
        refused(mode,"reservation_rollback",lambda:run(dict(local,reservation=b4)),"HOLD:r49_prefix:reservation")
        refused(mode,"qualification_rollback",lambda:run(dict(local,qualification=z3)),"HOLD:r49_prefix:qualification")
        refused(mode,"checkpoint_change",lambda:run(dict(local,checkpoint=cp[:-2]+b"X\n")),"HOLD:r50_local_checkpoint_rollback_or_change")
        refused(mode,"reservation_change",lambda:run(dict(local,reservation=rb[:-2]+b"X\n")),"HOLD:r49_prefix:reservation")
        refused(mode,"qualification_change",lambda:run(dict(local,qualification=qb[:-2]+b"X\n")),"HOLD:r49_prefix:qualification")
        refused(mode,"foreign_checkpoint",lambda:run(dict(local,checkpoint=b[other+"/checkpoint.jsonl"])),"HOLD:r50_local_checkpoint_rollback_or_change")
        refused(mode,"foreign_qualification",lambda:run(dict(local,qualification=b[other+"/qualification.jsonl"])),"HOLD:r49_prefix:qualification")
        modes[mode]=dict(checkpoints=6,refusals=10,old_local_counterexample=True,verification=ok)
    refused("shared","wrong_artifact_digest",lambda:read_custody(repo,zp,"0"*64),"HOLD:r50_artifact_digest")
    refused("shared","wrong_manifest_pin",lambda:bind(repo,m,b,"0"*64,producer_boot,producer_runner),"HOLD:r50_manifest_pin")
    need(len(cases)==22,"case_domain")
    return modes,cases
def consume(repo,zp,out,artifact_id,digest,manifest_hash,producer_boot,producer_runner):
    start=meter();old=modules(repo);r,p,j,g,q,k=old.modules(repo)
    need(artifact_id.isascii() and artifact_id.isdecimal() and boot()!=producer_boot and boot()!=BOOT and producer_boot!=BOOT and os.environ["RUNNER_NAME"]!=producer_runner and producer_runner!=RUNNER and os.environ["RUNNER_NAME"]!=RUNNER,"separate_runner_boot")
    meta=read(out/"custody-metadata.json")
    need(str(meta["id"])==artifact_id and meta["digest"]=="sha256:"+digest and str(meta["workflow_run"]["id"])==os.environ["GITHUB_RUN_ID"] and meta["workflow_run"]["head_sha"]==os.environ["GITHUB_SHA"] and meta["expired"] is False,"custody_service_identity")
    m,b=read_custody(repo,zp,digest);bind(repo,m,b,manifest_hash,producer_boot,producer_runner)
    modes,cases=evaluate(repo,m,b,zp,digest,manifest_hash,producer_boot,producer_runner)
    put(out/"r50-result.json",dict(status="R50_R1_QUALIFICATION_CUSTODY_SANDBOX_PASS",independent_runner_certified=False,
        parent_members_rehashed=38,actual_cross_runner_transfer=True,source_main=MAIN,custody_artifact_id=artifact_id,
        custody_archive_sha256=digest,manifest_sha256=manifest_hash,producer_runner=producer_runner,producer_boot=producer_boot,
        consumer_runner=os.environ["RUNNER_NAME"],consumer_boot=boot(),custody_members=len(b),mode_stats=modes,refusals=cases,
        independent_snapshot_reconstructions=12,retained_root_rollback_counterexamples=2,local_rollback_fixture_only=True,
        provider_admin_rollback_protection_not_constructed=True,consumer_meter=measured(start),**flags(g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="produce":produce(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
