"""R50 third-runner re-observation of fixed qualification custody.
Provider identity and availability remain explicit conditions. No current
qualification, authority or independent provider failure domain is inferred.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r50-r1-48755339326-1"
PIN="a5b0d6262f86ea7891b8a0384f32a62a0ba9ba89"
TESTED="ce2e9d43888cdd28aeb1e84a2cb6f543bf3da87c"
RUN="48755339326"
CUSTODY="e4f0ede297c28a695413875aca1bae0c325de2fbbf5ad38eb5d83f9e8088d212"
CONSUMER="7efd7802e0d7f493246e5620a40b3de78243754916612237f647c9d5c8c02243"
PRODUCER="e57893cb46f78e0f98dc3ccfabe83e4e48bb7f4dfde2f646848dbbd5f2580e7f"
MANIFEST="7cb4886732c155a77e5eab19cd3323e85304bbfd9e25a1a77e93f067c859cc9a"
PB="2a349b66-8902-475e-8c37-61dd292ee378"
CB="ec90098c-ca37-4dee-98c5-a1c54854d1bd"
PR="GitHub Actions 1000448247"
CR="GitHub Actions 1000448248"
MODES=("normal","optimized")
ARTIFACTS=(("custody","16504793458",CUSTODY),("consumer","16506455359",CONSUMER),("producer","16505257143",PRODUCER))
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
def archive(path,digest,count):
    need(path.is_file() and h(path.read_bytes())==digest,"HOLD:r50i_archive_digest")
    with zipfile.ZipFile(path) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==count and z.testzip() is None,"HOLD:r50i_archive_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and
        str(v["workflow_run"]["id"])==RUN and v["workflow_run"]["head_sha"]==TESTED and
        v["workflow_run"]["head_branch"]=="research/minimal-core-v9-r17-native-cycle-20261208" and
        v["workflow_run"]["repository_id"]==1235298309 and v["workflow_run"]["head_repository_id"]==1235298309,
        "HOLD:r50i_provider_identity")
def historical_manifest(old,g,q,k,m,b,expected):
    old.require_flags(g,q,k,m)
    need(k.hexpin(expected) and h(b["manifest.json"])==expected and raw(m)==b["manifest.json"],"HOLD:r50i_manifest_pin")
    need(m["schema"]=="r50-qualification-pair-custody-v1" and m["source_commit"]==TESTED and
        m["source_main"]==old.MAIN and m["run_id"]==RUN and m["run_attempt"]=="1" and
        m["producer_runner"]==PR and m["producer_boot"]==PB and m["parent_commit"]==old.PIN and m["parent_archive_sha256"]==old.ZIP,
        "HOLD:r50i_historical_invocation")
    names={mode+"/"+name for mode in MODES for name in old.NAMES}
    need(set(b)==names|{"manifest.json"} and set(m["files"])==names and
        all(h(b[n])==m["files"][n] for n in names) and set(m["modes"])==set(MODES),"HOLD:r50i_manifest_members")
def finish(repo,custody,consumer,producer,out):
    old=mod(repo,"r50_qualification_checkpoint_custody");start=old.meter()
    ind=old.modules(repo);r,p,j,g,q,k=ind.modules(repo);r48=mod(repo,"r48_persistent_qualification_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="b7af98c2d3f54f91bc03b00f34f6d77deba10978","receipt_pin")
    need(v["status"]=="R50_R1_QUALIFICATION_CUSTODY_SANDBOX_PASS" and v["run_id"]==RUN and v["tested_head"]==TESTED and
        v["runner"]==CR and v["producer_boot"]==PB and v["consumer_boot"]==CB and v["producer_runner"]==PR and
        v["consumer_runner"]==CR and v["independent_runner_certified"] is False and v["custody_artifact_id"]=="16504793458" and
        v["custody_archive_sha256"]==CUSTODY and v["manifest_sha256"]==MANIFEST and len(v["files"])==4,"receipt_scope")
    need(old.boot() not in (PB,CB,old.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,old.RUNNER),"third_runner_identity")
    cb=archive(consumer,CONSUMER,4)
    need(set(cb)==set(v["files"]) and {x.name for x in d.iterdir() if x.is_file()}==set(cb)|{"receipt.json"},"consumer_domain")
    for n,b in cb.items():need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"consumer_git_exact:"+n)
    need(cb["producer-status.txt"]==b"producer_result=success\n","producer_success")
    metadata(json.loads(cb["custody-metadata.json"]),"16504793458",CUSTODY)
    for label,aid,digest in ARTIFACTS:metadata(read(out/(label+"-metadata.json")),aid,digest)
    need(custody.read_bytes()==cb["custody.zip"],"third_download_exact")
    blobs=archive(custody,CUSTODY,9);pb=archive(producer,PRODUCER,3)
    need(set(pb)=={"r50-parent-audit.json","r50-producer-receipt.json","r50-producer-meter.json"},"producer_domain")
    m=json.loads(blobs["manifest.json"])
    need(blobs["manifest.json"]==pb["r50-producer-receipt.json"],"producer_manifest_exact")
    historical_manifest(old,g,q,k,m,blobs,MANIFEST)
    audit=json.loads(pb["r50-parent-audit.json"]);old.require_flags(g,q,k,audit)
    need(audit["members"]==38 and audit["crc"] is True and audit["exact_git_bytes"] is True and
        audit["archive_sha256"]==old.ZIP and audit["reconstructed_checkpoints"]==12 and audit["retained_additional_refusals"]==34 and audit["retained_root_rollback_counterexamples"]==2,"parent_audit")
    # Re-run the parent audit using the actual independently downloaded R49 archive.
    old.parent(repo,out/"r49-independent.zip",out)
    need((out/"r50-parent-audit.json").read_bytes()==pb["r50-parent-audit.json"],"parent_reaudit_exact")
    pm=json.loads(pb["r50-producer-meter.json"]);old.require_flags(g,q,k,pm)
    need(0<pm["cpu_usec"]<=180000000 and 0<pm["elapsed_ns"]<=240000000000 and pm["measurement"]=="supervisor_plus_waited_children_rusage","producer_budget")
    original=json.loads(cb["r50-result.json"]);old.require_flags(g,q,k,original)
    need(original["independent_snapshot_reconstructions"]==12 and original["custody_members"]==9 and len(original["refusals"])==22,"sandbox_scope")
    need(0<original["consumer_meter"]["cpu_usec"]<=180000000 and 0<original["consumer_meter"]["elapsed_ns"]<=240000000000,"consumer_budget")
    # All original cases are replayed under the fixed historical manifest.
    # old.evaluate's manifest-pin negative test fails before any live run binding.
    modes,prior=old.evaluate(repo,m,blobs,custody,CUSTODY,MANIFEST,PB,PR)
    need(raw(modes)==raw(original["mode_stats"]) and raw(prior)==raw(original["refusals"]),"sandbox_semantics")
    cases=[];stats={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        mm=m["modes"][mode];ident=mm["store_id"];tip=mm["checkpoint_tip"]
        cp=blobs[mode+"/checkpoint.jsonl"];b=blobs[mode+"/reservation.jsonl"];z=blobs[mode+"/qualification.jsonl"]
        for name in old.NAMES:need(blobs[mode+"/"+name]==old.retained(repo,mode,name),"fixed_parent_bytes:"+name)
        es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");need(len(es)==6,"chain_domain")
        prev=None
        for i,e in enumerate(es):
            bb,zz=ind.pair(b,z,i);snap=ind.expected_snapshot(r48,g,ident,bb,zz)
            need(raw(snap)==raw(e["payload"]),"third_runner_snapshot")
            if prev is not None:
                need(h(bb[:prev["reservation"]["bytes"]])==prev["reservation"]["sha256"] and
                    h(zz[:prev["qualification"]["bytes"]])==prev["qualification"]["sha256"],"monotone_prefix")
                for key,val in prev["entries"].items():
                    need(key in snap["entries"] and snap["entries"][key]["window_sha256"]==val["window_sha256"],"monotone_identity")
                    if val["status"]=="TERMINAL":need(snap["entries"][key]==val,"monotone_terminal")
            prev=snap
        need(es[-1]["sha256"]==tip and h(raw(prev))==mm["snapshot_sha256"] and prev["reservation_tip"]==mm["reservation_tip"] and prev["qualification_tip"]==mm["qualification_tip"] and len(prev["entries"])==4 and all(x["status"]=="TERMINAL" for x in prev["entries"].values()),"manifest_terminal_binding")
        local=dict(checkpoint=cp,reservation=b,qualification=z)
        other="optimized" if mode=="normal" else "normal"
        def check(loc=local,expected=tip):return old.verify(repo,m,blobs,mode,loc,expected)
        refused(mode,"foreign_reservation",lambda:check(dict(local,reservation=blobs[other+"/reservation.jsonl"])),"HOLD:r49_prefix:reservation")
        refused(mode,"foreign_checkpoint_pin",lambda:check(expected=m["modes"][other]["checkpoint_tip"]),"HOLD:r50_external_checkpoint_pin")
        refused(mode,"checkpoint_suffix",lambda:check(dict(local,checkpoint=cp+b"{}\n")),"HOLD:r50_local_checkpoint_rollback_or_change")
        refused(mode,"torn_reservation",lambda:check(dict(local,reservation=b[:-1])),"HOLD:r49_prefix:reservation")
        refused(mode,"torn_qualification",lambda:check(dict(local,qualification=z[:-1])),"HOLD:r49_prefix:qualification")
        refused(mode,"missing_qualification",lambda:check(dict(checkpoint=cp,reservation=b)),"HOLD:r50_local_checkpoint_rollback_or_change")
        stats[mode]=dict(checkpoints=6,prior_refusals=10,additional_refusals=6,checkpoint_tip=tip,terminal_entries=4)
    meta=read(out/"custody-metadata.json")
    for name,change in (("wrong_provider_id",lambda x:x.update(id=0)),("wrong_provider_digest",lambda x:x.update(digest="sha256:"+"0"*64)),("expired_provider_artifact",lambda x:x.update(expired=True)),("wrong_provider_run",lambda x:x["workflow_run"].update(id=0)),("wrong_provider_head",lambda x:x["workflow_run"].update(head_sha="0"*40))):
        v1=copy.deepcopy(meta);change(v1)
        refused("shared",name,lambda v1=v1:metadata(v1,"16504793458",CUSTODY),"HOLD:r50i_provider_identity")
    for name,change in (("wrong_historical_attempt",lambda x:x.update(run_attempt="2")),("wrong_historical_producer",lambda x:x.update(producer_runner=CR))):
        v1=copy.deepcopy(m);change(v1);b1=dict(blobs);b1["manifest.json"]=raw(v1)
        refused("shared",name,lambda v1=v1,b1=b1:historical_manifest(old,g,q,k,v1,b1,h(b1["manifest.json"])),"HOLD:r50i_historical_invocation")
    with tempfile.TemporaryDirectory() as td:
        p0=Path(td)/"missing.zip"
        refused("shared","unavailable_artifact_fixture",lambda:old.read_custody(repo,p0,CUSTODY),"HOLD:r50_artifact_unavailable")
        p1=Path(td)/"wrong-members.zip"
        with zipfile.ZipFile(p1,"w") as f:f.writestr("manifest.json",blobs["manifest.json"])
        refused("shared","wrong_archive_members_rehashed",lambda:old.read_custody(repo,p1,h(p1.read_bytes())),"HOLD:r50_artifact_domain")
        p2=Path(td)/"changed-member.zip"
        with zipfile.ZipFile(p2,"w") as f:
            for n,b in blobs.items():f.writestr(n,b+b"X" if n=="normal/reservation.jsonl" else b)
        refused("shared","member_digest_mismatch_rehashed",lambda:old.read_custody(repo,p2,h(p2.read_bytes())),"HOLD:r50_member_digest")
    need(len(cases)==22,"additional_case_domain")
    put(out/"r50-independent-result.json",dict(status="R50_R1_QUALIFICATION_CUSTODY_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=old.boot(),producer_runner=PR,producer_boot=PB,consumer_runner=CR,consumer_boot=CB,
        source_main=old.MAIN,custody_artifact_id="16504793458",custody_archive_sha256=CUSTODY,consumer_archive_sha256=CONSUMER,
        producer_archive_sha256=PRODUCER,manifest_sha256=MANIFEST,consumer_members_rehashed=4,producer_members=3,custody_members=9,
        parent_members_rehashed=38,exact_custody_redownload=True,consumer_git_exact=True,parent_reaudit_exact=True,
        independent_checkpoint_reconstructions=12,prior_refusals_rederived=22,additional_refusals=22,refusals=cases,mode_stats=stats,
        producer_meter=pm,consumer_meter=original["consumer_meter"],independent_meter=old.measured(start),
        retained_root_rollback_counterexamples=2,provider_outage_tests_fixture_only=True,actual_provider_outage_observed=False,
        actual_cross_runner_transfer=True,**old.flags(g,q,k)))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:]))
