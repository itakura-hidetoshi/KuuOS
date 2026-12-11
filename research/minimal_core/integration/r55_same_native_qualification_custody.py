"""R55: separate-runner custody of certified, drained Native worker evidence.
Preserve the exact source invocation and both journal roots. External custody
is conditional historical integrity, not a live checkpoint or execution grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r54-r1-independent-48769445406-1"
PIN="d0fdfb3e9862b467fab804ef761254fc0a4ea7a8"
TESTED="c3aabf704b43599716d8fedfa895baf139b25299"
ZIP="68dc9e77d0783e833c1a4fcb986c5d75d14ca6e23527726cb151a419ff6339d0"
BOOT="1f81db0e-70dd-4875-a2ed-07941f559aa0"
RUNNER="GitHub Actions 1000448280"
MAIN="454c9e92a1b80ee5d7326c056e654611e8daf8f7"
MODES=("normal","optimized")
NAMES=("checkpoint.jsonl","root-rollback.jsonl","source-binding.json","reservation.jsonl","qualification.jsonl",
       "context-0.json","context-1.json","context-2.json","native-meter.json","native-anchor.json")
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def modules(repo):
    old=mod(repo,"r54_same_native_qualification_checkpoint");return old,*old.modules(repo)
def flags(old,r53,pub,cust,g,q,k):
    return dict(**old.flags(r53,pub,cust,g,q,k),
        historical_native_pair_custody_only=True,native_source_binding_required=True,
        complete_native_observation_witness_required=True,provider_artifact_integrity_required_at_read=True)
def require_flags(old,r53,pub,cust,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(old,r53,pub,cust,g,q,k).items()),"HOLD:r55_non_authority")
def parent(repo,archive,out):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);i=mod(repo,"r54_same_native_qualification_checkpoint_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(r53,pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="cae228a6f375f4647320122eefe4e9080a62eee2","parent_receipt_pin")
    need(v["status"]=="R54_R1_SAME_NATIVE_QUALIFICATION_CHECKPOINT_INDEPENDENT_PASS" and v["run_id"]=="48769445406" and v["tested_head"]==TESTED and
        v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and v["independent_checkpoint_bytes_identical"] is True and
        v["independent_checkpoint_reconstructions"]==20 and v["prior_refusals_rederived"]==26 and v["additional_refusals"]==30 and len(v["files"])==20,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==20 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=i.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    extra=i.extra(repo,d);need(raw(extra)==(d/"r54-independent-extra.json").read_bytes() and pin(extra)==v["extra_sha256"],"parent_extra")
    need(len(extra["root_rollback_limitations"])==2 and all(x["coordinated_root_rollback_with_rolled_floor_accepted_historical_only"] is True and x["authority"] is False for x in extra["root_rollback_limitations"]),"parent_rollback_limits")
    need(cust.boot() not in (BOOT,old.BOOT,i.BOOT) and os.environ["RUNNER_NAME"] not in (RUNNER,old.RUNNER,i.RUNNER),"fresh_parent_runner")
    put(out/"r55-parent-audit.json",dict(members=20,crc=True,exact_git_bytes=True,parent_archive_sha256=ZIP,
        checkpoint_reconstructions=20,prior_refusals_rederived=26,additional_refusals_rederived=30,
        retained_root_rollback_counterexamples=2,source_native_boot=old.BOOT,**flags(old,r53,pub,cust,g,q,k)))
def fixed(repo,mode):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);i=mod(repo,"r54_same_native_qualification_checkpoint_independent")
    rs,qs,rb,qb,binding,ident=i.source(repo,mode);d=repo/P/("r54-"+mode)
    files={"reservation.jsonl":rb,"qualification.jsonl":qb}
    for n in ("checkpoint.jsonl","root-rollback.jsonl","source-binding.json"):
        b=git(repo,"show",PIN+":"+P+"/r54-"+mode+"/"+n)
        need(b==(d/n).read_bytes(),"fixed_checkpoint_bytes:"+n);files[n]=b
    for n in ("context-0.json","context-1.json","context-2.json"):files[n]=old.retained(repo,"r53-"+mode+"/"+n)
    files["native-meter.json"]=old.retained(repo,"cgroup-"+mode+".json")
    files["native-anchor.json"]=old.retained(repo,"supervisor-anchor-"+mode+".json")
    need(set(files)==set(NAMES) and raw(binding)==files["source-binding.json"] and h(files["source-binding.json"])==ident,"fixed_binding")
    v=read(d/"result.json");cp=files["checkpoint.jsonl"]
    st,snap=k.audit(r,p,j,g,q,ident,cp,rb,qb,v["latest"]["tip"])
    need(st==v["latest"] and st["next_seq"]==10 and len(snap["entries"])==3 and all(e["status"]=="TERMINAL" for e in snap["entries"].values()) and h(cp)==v["checkpoint_sha256"],"fixed_mode")
    return files,dict(store_id=ident,source_binding_sha256=ident,native_scope_sha256=pin(binding["native_scope"]),
        native_context_sha256=binding["context_sha256"],checkpoint_tip=st["tip"],reservation_tip=snap["reservation_tip"],
        qualification_tip=snap["qualification_tip"],checkpoint_records=10,terminal_entries=3,snapshot_sha256=pin(snap))
def produce(repo,archive,out,custody):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);start=cust.meter();parent(repo,archive,out)
    members={};modes={}
    for mode in MODES:
        files,modes[mode]=fixed(repo,mode);(custody/mode).mkdir()
        for n,b in files.items():
            with (custody/mode/n).open("xb") as f:f.write(b);f.flush();os.fsync(f.fileno())
            members[mode+"/"+n]=h(b)
    manifest=dict(schema="r55-same-native-qualification-custody-v1",source_commit=os.environ["GITHUB_SHA"],source_main=MAIN,
        run_id=os.environ["GITHUB_RUN_ID"],run_attempt=os.environ["GITHUB_RUN_ATTEMPT"],producer_boot=cust.boot(),producer_runner=os.environ["RUNNER_NAME"],
        parent_commit=PIN,parent_archive_sha256=ZIP,native_source_commit=old.PIN,native_source_boot=old.BOOT,modes=modes,files=members,**flags(old,r53,pub,cust,g,q,k))
    put(custody/"manifest.json",manifest);put(out/"r55-producer-receipt.json",manifest)
    put(out/"r55-producer-meter.json",dict(**cust.measured(start),**flags(old,r53,pub,cust,g,q,k)))
def read_custody(repo,zp,digest):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    need(zp.is_file(),"HOLD:r55_artifact_unavailable")
    need(k.hexpin(digest) and h(zp.read_bytes())==digest,"HOLD:r55_artifact_digest")
    with zipfile.ZipFile(zp) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()];expected={mode+"/"+n for mode in MODES for n in NAMES}
        need(len(ns)==len(set(ns))==21 and set(ns)==expected|{"manifest.json"} and z.testzip() is None,"HOLD:r55_artifact_domain")
        blobs={n:z.read(n) for n in ns};m=json.loads(blobs["manifest.json"]);require_flags(old,r53,pub,cust,g,q,k,m)
        need(raw(m)==blobs["manifest.json"] and set(m["files"])==expected and all(h(blobs[n])==m["files"][n] for n in expected),"HOLD:r55_member_digest")
    return m,blobs
def bind(repo,m,b,manifest_hash,producer_boot,producer_runner):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    need(k.hexpin(manifest_hash) and h(b["manifest.json"])==manifest_hash and raw(m)==b["manifest.json"],"HOLD:r55_manifest_pin")
    need(m["schema"]=="r55-same-native-qualification-custody-v1" and m["parent_commit"]==PIN and m["parent_archive_sha256"]==ZIP and m["source_main"]==MAIN and
        m["source_commit"]==os.environ["GITHUB_SHA"] and m["run_id"]==os.environ["GITHUB_RUN_ID"] and m["run_attempt"]==os.environ["GITHUB_RUN_ATTEMPT"] and
        m["producer_boot"]==producer_boot and m["producer_runner"]==producer_runner and m["native_source_commit"]==old.PIN and m["native_source_boot"]==old.BOOT,"HOLD:r55_invocation_binding")
    need(set(m["modes"])==set(MODES),"HOLD:r55_modes")
    for mode in MODES:
        files,desc=fixed(repo,mode)
        need(raw(m["modes"][mode])==raw(desc),"HOLD:r55_fixed_mode")
        need(all(b[mode+"/"+n]==v for n,v in files.items()),"HOLD:r55_fixed_parent_bytes")
def verify(repo,m,b,mode,local,expected):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);v=m["modes"][mode]
    need(k.hexpin(expected) and expected==v["checkpoint_tip"],"HOLD:r55_external_checkpoint_pin")
    need(set(local)==set(NAMES),"HOLD:r55_local_member_domain")
    cp=b[mode+"/checkpoint.jsonl"];rb=b[mode+"/reservation.jsonl"];qb=b[mode+"/qualification.jsonl"]
    binding=json.loads(b[mode+"/source-binding.json"]);old.require_flags(r53,pub,cust,g,q,k,binding)
    need(pin(binding)==v["source_binding_sha256"]==v["store_id"] and raw(binding)==b[mode+"/source-binding.json"] and pin(binding["native_scope"])==v["native_scope_sha256"],"HOLD:r55_source_binding")
    need(local["source-binding.json"]==b[mode+"/source-binding.json"],"HOLD:r55_local_source_binding")
    need(local["checkpoint.jsonl"]==cp and local["root-rollback.jsonl"]==b[mode+"/root-rollback.jsonl"],"HOLD:r55_local_checkpoint_rollback_or_change")
    for i in range(3):
        n="context-%d.json"%i
        need(h(b[mode+"/"+n])==binding["context_sha256"][i] and local[n]==b[mode+"/"+n],"HOLD:r55_native_context_binding")
    meter=json.loads(b[mode+"/native-meter.json"]);sv=json.loads(b[mode+"/native-anchor.json"])
    need(pin(meter)==binding["native_meter_sha256"] and meter["drained"] is True and local["native-meter.json"]==b[mode+"/native-meter.json"],"HOLD:r55_native_meter_binding")
    need(pin(sv["anchor"])==binding["native_anchor_sha256"] and local["native-anchor.json"]==b[mode+"/native-anchor.json"],"HOLD:r55_native_anchor_binding")
    st,snap=k.audit(r,p,j,g,q,v["store_id"],cp,rb,qb,expected)
    need(st["next_seq"]==v["checkpoint_records"]==10 and snap["reservation_tip"]==v["reservation_tip"] and snap["qualification_tip"]==v["qualification_tip"] and pin(snap)==v["snapshot_sha256"],"HOLD:r55_external_checkpoint_binding")
    _,current=k.audit(r,p,j,g,q,v["store_id"],cp,local["reservation.jsonl"],local["qualification.jsonl"],expected)
    need(raw(current)==raw(snap) and k.desc(rb)==binding["reservation"] and k.desc(qb)==binding["qualification"],"HOLD:r55_local_snapshot")
    return dict(status="CROSS_RUNNER_NATIVE_QUALIFICATION_CHECKPOINT_MATCHED_HISTORICAL",qualification="HOLD",
        external_checkpoint_tip=expected,source_binding_sha256=v["source_binding_sha256"],native_scope_sha256=v["native_scope_sha256"],
        reservation_tip=current["reservation_tip"],qualification_tip=current["qualification_tip"],terminal_entries=3,**flags(old,r53,pub,cust,g,q,k))
def evaluate(repo,m,b,zp,digest,manifest_hash,producer_boot,producer_runner):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);r48=mod(repo,"r48_persistent_qualification_independent")
    i53=mod(repo,"r53_same_native_worker_qualification_independent");cases=[];modes={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        v=m["modes"][mode];local={n:b[mode+"/"+n] for n in NAMES}
        cp=local["checkpoint.jsonl"];rb=local["reservation.jsonl"];qb=local["qualification.jsonl"];tip=v["checkpoint_tip"]
        es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");need(len(es)==10,"checkpoint_count")
        for i,(n,z) in enumerate(STAGES):
            x,y=old.pair(rb,qb,i);need(raw(ind.expected_snapshot(r48,g,v["store_id"],x,y))==raw(es[i]["payload"]),"independent_snapshot")
        ok=verify(repo,m,b,mode,local,tip);require_flags(old,r53,pub,cust,g,q,k,ok)
        b8,z8=old.pair(rb,qb,8);rolled=local["root-rollback.jsonl"];historical_tip=es[8]["sha256"]
        s,snap=k.audit(r,p,j,g,q,v["store_id"],rolled,b8,z8,historical_tip)
        need(s["next_seq"]==9 and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"retained_root_rollback_limit")
        other="optimized" if mode=="normal" else "normal"
        def run(loc=local,expected=tip):return verify(repo,m,b,mode,loc,expected)
        def change(n,v0):return dict(local,**{n:v0})
        refused(mode,"joint_local_rollback",lambda:run(dict(local,**{"checkpoint.jsonl":rolled,"reservation.jsonl":b8,"qualification.jsonl":z8})),"HOLD:r55_local_checkpoint_rollback_or_change")
        refused(mode,"stale_external_pin",lambda:run(expected=historical_tip),"HOLD:r55_external_checkpoint_pin")
        refused(mode,"missing_external_pin",lambda:run(expected=None),"HOLD:r55_external_checkpoint_pin")
        refused(mode,"reservation_rollback",lambda:run(change("reservation.jsonl",b8)),"HOLD:r49_prefix:reservation")
        refused(mode,"qualification_rollback",lambda:run(change("qualification.jsonl",z8)),"HOLD:r49_prefix:qualification")
        refused(mode,"checkpoint_change",lambda:run(change("checkpoint.jsonl",cp[:-2]+b"X\n")),"HOLD:r55_local_checkpoint_rollback_or_change")
        refused(mode,"reservation_change",lambda:run(change("reservation.jsonl",rb[:-2]+b"X\n")),"HOLD:r49_prefix:reservation")
        refused(mode,"qualification_change",lambda:run(change("qualification.jsonl",qb[:-2]+b"X\n")),"HOLD:r49_prefix:qualification")
        refused(mode,"foreign_checkpoint",lambda:run(change("checkpoint.jsonl",b[other+"/checkpoint.jsonl"])),"HOLD:r55_local_checkpoint_rollback_or_change")
        refused(mode,"foreign_qualification",lambda:run(change("qualification.jsonl",b[other+"/qualification.jsonl"])),"HOLD:r49_prefix:qualification")
        refused(mode,"foreign_reservation",lambda:run(change("reservation.jsonl",b[other+"/reservation.jsonl"])),"HOLD:r49_prefix:reservation")
        refused(mode,"foreign_source_binding",lambda:run(change("source-binding.json",b[other+"/source-binding.json"])),"HOLD:r55_local_source_binding")
        prior=repo/i53.P/("r53-"+mode)
        refused(mode,"actual_prior_native_context",lambda:run(change("context-0.json",(prior/"context-0.json").read_bytes())),"HOLD:r55_native_context_binding")
        refused(mode,"foreign_native_meter",lambda:run(change("native-meter.json",b[other+"/native-meter.json"])),"HOLD:r55_native_meter_binding")
        refused(mode,"foreign_native_anchor",lambda:run(change("native-anchor.json",b[other+"/native-anchor.json"])),"HOLD:r55_native_anchor_binding")
        refused(mode,"actual_prior_native_pair",lambda:run(dict(local,**{"reservation.jsonl":(prior/"reservation.jsonl").read_bytes(),"qualification.jsonl":(prior/"qualification.jsonl").read_bytes()})),"HOLD:r49_prefix:reservation")
        refused(mode,"missing_native_context",lambda:run({n:x for n,x in local.items() if n!="context-2.json"}),"HOLD:r55_local_member_domain")
        modes[mode]=dict(checkpoints=10,refusals=17,retained_root_rollback=True,verification=ok)
    refused("shared","wrong_artifact_digest",lambda:read_custody(repo,zp,"0"*64),"HOLD:r55_artifact_digest")
    refused("shared","wrong_manifest_pin",lambda:bind(repo,m,b,"0"*64,producer_boot,producer_runner),"HOLD:r55_manifest_pin")
    refused("shared","wrong_producer_identity",lambda:bind(repo,m,b,manifest_hash,producer_boot,"foreign-runner"),"HOLD:r55_invocation_binding")
    with tempfile.TemporaryDirectory() as td:
        refused("shared","unavailable_artifact_fixture",lambda:read_custody(repo,Path(td)/"missing.zip",digest),"HOLD:r55_artifact_unavailable")
    need(len(cases)==38,"case_domain")
    return modes,cases
def consume(repo,zp,out,artifact_id,digest,manifest_hash,producer_boot,producer_runner):
    old,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);start=cust.meter();i=mod(repo,"r54_same_native_qualification_checkpoint_independent")
    need(artifact_id.isascii() and artifact_id.isdecimal() and cust.boot() not in (producer_boot,BOOT,old.BOOT,i.BOOT) and producer_boot not in (BOOT,old.BOOT,i.BOOT) and os.environ["RUNNER_NAME"] not in (producer_runner,RUNNER,old.RUNNER,i.RUNNER) and producer_runner not in (RUNNER,old.RUNNER,i.RUNNER),"separate_runner_identity")
    meta=read(out/"custody-metadata.json")
    need(str(meta["id"])==artifact_id and meta["digest"]=="sha256:"+digest and str(meta["workflow_run"]["id"])==os.environ["GITHUB_RUN_ID"] and meta["workflow_run"]["head_sha"]==os.environ["GITHUB_SHA"] and meta["expired"] is False and meta["workflow_run"]["repository_id"]==1235298309 and meta["workflow_run"]["head_repository_id"]==1235298309,"custody_service_identity")
    m,b=read_custody(repo,zp,digest);bind(repo,m,b,manifest_hash,producer_boot,producer_runner)
    modes,cases=evaluate(repo,m,b,zp,digest,manifest_hash,producer_boot,producer_runner)
    put(out/"r55-result.json",dict(status="R55_R1_SAME_NATIVE_QUALIFICATION_CUSTODY_SANDBOX_PASS",independent_runner_certified=False,
        parent_members_rehashed=20,actual_cross_runner_transfer=True,source_main=MAIN,native_source_boot=old.BOOT,
        native_source_commit=old.PIN,source_worker_already_drained=True,custody_artifact_id=artifact_id,custody_archive_sha256=digest,manifest_sha256=manifest_hash,
        producer_boot=producer_boot,producer_runner=producer_runner,consumer_boot=cust.boot(),consumer_runner=os.environ["RUNNER_NAME"],
        custody_members=len(b),mode_stats=modes,refusals=cases,independent_snapshot_reconstructions=20,retained_root_rollback_counterexamples=2,
        provider_outage_tests_fixture_only=True,actual_provider_outage_observed=False,local_rollback_fixture_only=True,
        provider_admin_rollback_protection_not_constructed=True,consumer_meter=cust.measured(start),**flags(old,r53,pub,cust,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="produce":produce(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
