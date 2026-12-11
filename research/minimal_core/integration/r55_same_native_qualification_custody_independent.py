"""R55 third-runner re-download and independent Native custody reconstruction.
The exact historical invocation is explicit; no replay is a current grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,tempfile,warnings,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r55-r1-48770407455-1"
PIN="32c3f090fc5d34b03c5d9794e60c716faaf137e0"
TESTED="bdb9cb8772e5bcee02fa783c76c17bd9c5235e64"
RUN="48770407455"
CUSTODY="748ea1fa8b4fc130c9ef63ccabf7949504f0f91dfdf1615bacdcc1aeba54ec10"
CONSUMER="f416ab56c5e4c74559d5be8aeb6f1d9a42f90064f7d698d184af2834e1a2f8e4"
PRODUCER="47ce7c2552ac3b548501e85e13b3f84e0ab8396c5c866d54b49c1ab790efb0f9"
MANIFEST="a7c84a7953a3862331574aed2f3e4100cc27b5e3831941a7b2b571e39521460e"
PB="5927eaf3-e8f0-4c44-9c82-48f928c584de";CB="1730504e-da31-4597-a2bd-47c9e2e0bd58"
PR="GitHub Actions 1000448296";CR="GitHub Actions 1000448298"
MODES=("normal","optimized")
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
ARTIFACTS=(("custody","16517055250",CUSTODY,RUN,TESTED),("consumer","16516380405",CONSUMER,RUN,TESTED),
           ("producer","16517485135",PRODUCER,RUN,TESTED),
           ("r54-independent","16514631033","68dc9e77d0783e833c1a4fcb986c5d75d14ca6e23527726cb151a419ff6339d0","48769445406","c3aabf704b43599716d8fedfa895baf139b25299"))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def desc(b):return dict(bytes=len(b),sha256=h(b))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def archive(path,digest,count):
    need(path.is_file() and h(path.read_bytes())==digest,"HOLD:r55i_archive_digest")
    with zipfile.ZipFile(path) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==count and z.testzip() is None,"HOLD:r55i_archive_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest,run,head):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and
        str(v["workflow_run"]["id"])==run and v["workflow_run"]["head_sha"]==head and
        v["workflow_run"]["head_branch"]=="research/minimal-core-v9-r17-native-cycle-20261208" and
        v["workflow_run"]["repository_id"]==1235298309 and v["workflow_run"]["head_repository_id"]==1235298309,"HOLD:r55i_provider_identity")
def historical_manifest(repo,m,b,expected,producer_boot,producer_runner):
    old=mod(repo,"r55_same_native_qualification_custody");r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    old.require_flags(r54,r53,pub,cust,g,q,k,m)
    need(k.hexpin(expected) and h(b["manifest.json"])==expected and raw(m)==b["manifest.json"],"HOLD:r55_manifest_pin")
    # Explicit historical run binding, never substitute the new runner's environment.
    need(m["schema"]=="r55-same-native-qualification-custody-v1" and m["parent_commit"]==old.PIN and m["parent_archive_sha256"]==old.ZIP and
        m["source_main"]==old.MAIN and m["source_commit"]==TESTED and m["run_id"]==RUN and m["run_attempt"]=="1" and
        m["producer_boot"]==producer_boot==PB and m["producer_runner"]==producer_runner==PR and
        m["native_source_commit"]==r54.PIN and m["native_source_boot"]==r54.BOOT,"HOLD:r55_invocation_binding")
    names={mode+"/"+n for mode in MODES for n in old.NAMES}
    need(set(b)==names|{"manifest.json"} and set(m["files"])==names and all(h(b[n])==m["files"][n] for n in names),"HOLD:r55i_manifest_members")
    need(set(m["modes"])==set(MODES),"HOLD:r55_modes")
    for mode in MODES:
        files,details=old.fixed(repo,mode)
        need(raw(m["modes"][mode])==raw(details),"HOLD:r55_fixed_mode")
        need(all(b[mode+"/"+n]==v for n,v in files.items()),"HOLD:r55_fixed_parent_bytes")
def independent_modes(repo,m,b):
    old=mod(repo,"r55_same_native_qualification_custody");r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i54=mod(repo,"r54_same_native_qualification_checkpoint_independent");i48=mod(repo,"r48_persistent_qualification_independent")
    result={}
    for mode in MODES:
        rs,qs,rb,qb,binding,ident=i54.source(repo,mode);v=m["modes"][mode]
        local={n:b[mode+"/"+n] for n in old.NAMES}
        need(local["reservation.jsonl"]==rb and local["qualification.jsonl"]==qb and raw(binding)==local["source-binding.json"] and ident==pin(binding)==v["store_id"]==v["source_binding_sha256"],"source_binding")
        need(pin(binding["native_scope"])==v["native_scope_sha256"] and binding["context_sha256"]==v["native_context_sha256"] and binding["reservation"]==desc(rb) and binding["qualification"]==desc(qb),"source_descriptors")
        for i in range(3):
            x=json.loads(local["context-%d.json"%i]);need(pin(x)==binding["context_sha256"][i] and x["scope"]==binding["native_scope"] and x["source_plan_pin"]==binding["source_plan_pins"][i] and x["same_confirmed_native_worker"] is True and x["owner_gate_retained"] is True and x["qualification"]=="HOLD" and x["authority"] is False and x["execution_permission"] is False,"native_context")
        meter=json.loads(local["native-meter.json"]);sv=json.loads(local["native-anchor.json"])
        need(pin(meter)==binding["native_meter_sha256"] and pin(sv["anchor"])==binding["native_anchor_sha256"] and meter["drained"] is True and meter["exit_code"]==0 and meter["boot_id"]==binding["source_boot"] and sv["anchor"]==rs[0]["payload"]["anchor"],"native_meter_anchor")
        cp=local["checkpoint.jsonl"];es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");need(len(es)==10,"checkpoint_domain")
        previous=None
        for e,(n,z) in zip(es,STAGES):
            x=b"".join(raw(t) for t in rs[:n]);y=b"".join(raw(t) for t in qs[:z])
            snap=ind.expected_snapshot(i48,g,ident,x,y);need(raw(snap)==raw(e["payload"]),"independent_snapshot")
            if previous is not None:
                need(desc(x[:previous["reservation"]["bytes"]])==previous["reservation"] and desc(y[:previous["qualification"]["bytes"]])==previous["qualification"],"prefix_monotone")
                for key,entry in previous["entries"].items():
                    need(key in snap["entries"] and entry["window_sha256"]==snap["entries"][key]["window_sha256"],"entry_monotone")
                    if entry["status"]=="TERMINAL":need(entry==snap["entries"][key],"terminal_monotone")
            previous=snap
        need(es[-1]["sha256"]==v["checkpoint_tip"] and previous["reservation_tip"]==v["reservation_tip"] and previous["qualification_tip"]==v["qualification_tip"] and pin(previous)==v["snapshot_sha256"] and len(previous["entries"])==v["terminal_entries"]==3 and all(t["status"]=="TERMINAL" for t in previous["entries"].values()),"final_binding")
        need(local["root-rollback.jsonl"]==b"".join(raw(e) for e in es[:9]),"retained_rollback_bytes")
        result[mode]=dict(checkpoints=10,terminal_entries=3,native_contexts=3,source_binding_sha256=ident,checkpoint_tip=es[-1]["sha256"],checkpoint_sha256=h(cp))
    return result
def replay(repo,m,b,zp):
    old=mod(repo,"r55_same_native_qualification_custody");r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i53=mod(repo,"r53_same_native_worker_qualification_independent");cases=[];modes={}
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        v=m["modes"][mode];local={n:b[mode+"/"+n] for n in old.NAMES}
        cp=local["checkpoint.jsonl"];rb=local["reservation.jsonl"];qb=local["qualification.jsonl"];tip=v["checkpoint_tip"]
        es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");b8,z8=r54.pair(rb,qb,8);rolled=local["root-rollback.jsonl"];historical=es[8]["sha256"]
        s,snap=k.audit(r,p,j,g,q,v["store_id"],rolled,b8,z8,historical)
        need(s["next_seq"]==9 and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"retained_counterexample")
        other="optimized" if mode=="normal" else "normal"
        def run(loc=local,expected=tip):return old.verify(repo,m,b,mode,loc,expected)
        def change(n,x):return dict(local,**{n:x})
        ok=run();old.require_flags(r54,r53,pub,cust,g,q,k,ok)
        refused(mode,"joint_local_rollback",lambda:run(dict(local,**{"checkpoint.jsonl":rolled,"reservation.jsonl":b8,"qualification.jsonl":z8})),"HOLD:r55_local_checkpoint_rollback_or_change")
        refused(mode,"stale_external_pin",lambda:run(expected=historical),"HOLD:r55_external_checkpoint_pin")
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
    refused("shared","wrong_artifact_digest",lambda:old.read_custody(repo,zp,"0"*64),"HOLD:r55_artifact_digest")
    refused("shared","wrong_manifest_pin",lambda:historical_manifest(repo,m,b,"0"*64,PB,PR),"HOLD:r55_manifest_pin")
    refused("shared","wrong_producer_identity",lambda:historical_manifest(repo,m,b,MANIFEST,PB,"foreign-runner"),"HOLD:r55_invocation_binding")
    with tempfile.TemporaryDirectory() as td:
        refused("shared","unavailable_artifact_fixture",lambda:old.read_custody(repo,Path(td)/"missing.zip",CUSTODY),"HOLD:r55_artifact_unavailable")
    need(len(cases)==38,"prior_case_count")
    return modes,cases
def extra(repo,m,b,zp,out):
    old=mod(repo,"r55_same_native_qualification_custody");r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i53=mod(repo,"r53_same_native_worker_qualification_independent");cases=[]
    def refused(mode,name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    for mode in MODES:
        local={n:b[mode+"/"+n] for n in old.NAMES};tip=m["modes"][mode]["checkpoint_tip"];other="optimized" if mode=="normal" else "normal"
        def run(loc=local,expected=tip):return old.verify(repo,m,b,mode,loc,expected)
        def change(n,x):return dict(local,**{n:x})
        refused(mode,"other_plan_context",lambda:run(change("context-1.json",local["context-0.json"])),"HOLD:r55_native_context_binding")
        refused(mode,"actual_prior_native_meter",lambda:run(change("native-meter.json",(repo/i53.P/("cgroup-"+mode+".json")).read_bytes())),"HOLD:r55_native_meter_binding")
        refused(mode,"actual_prior_native_anchor",lambda:run(change("native-anchor.json",(repo/i53.P/("supervisor-anchor-"+mode+".json")).read_bytes())),"HOLD:r55_native_anchor_binding")
        refused(mode,"missing_source_binding",lambda:run({n:x for n,x in local.items() if n!="source-binding.json"}),"HOLD:r55_local_member_domain")
        refused(mode,"changed_rollback_evidence",lambda:run(change("root-rollback.jsonl",local["root-rollback.jsonl"][:-1])),"HOLD:r55_local_checkpoint_rollback_or_change")
        refused(mode,"torn_reservation",lambda:run(change("reservation.jsonl",local["reservation.jsonl"][:-1])),"HOLD:r49_prefix:reservation")
        refused(mode,"torn_qualification",lambda:run(change("qualification.jsonl",local["qualification.jsonl"][:-1])),"HOLD:r49_prefix:qualification")
        refused(mode,"foreign_mode_floor",lambda:run(expected=m["modes"][other]["checkpoint_tip"]),"HOLD:r55_external_checkpoint_pin")
    meta=read(out/"custody-metadata.json")
    for name,change in (("wrong_provider_id",lambda x:x.update(id=0)),("wrong_provider_digest",lambda x:x.update(digest="sha256:"+"0"*64)),
        ("expired_provider_artifact",lambda x:x.update(expired=True)),("wrong_provider_run",lambda x:x["workflow_run"].update(id=0)),
        ("wrong_provider_head",lambda x:x["workflow_run"].update(head_sha="0"*40))):
        v=copy.deepcopy(meta);change(v)
        refused("shared",name,lambda v=v:metadata(v,"16517055250",CUSTODY,RUN,TESTED),"HOLD:r55i_provider_identity")
    for name,field,value in (("rehashed_foreign_runner","producer_runner",CR),("rehashed_foreign_boot","producer_boot",CB),
        ("rehashed_foreign_run","run_id","0"),("rehashed_foreign_source","native_source_commit","0"*40)):
        bad=copy.deepcopy(m);bad[field]=value;blobs=dict(b);blobs["manifest.json"]=raw(bad)
        refused("shared",name,lambda bad=bad,blobs=blobs:historical_manifest(repo,bad,blobs,h(blobs["manifest.json"]),PB,PR),"HOLD:r55_invocation_binding")
    with tempfile.TemporaryDirectory() as td:
        wrong=Path(td)/"missing-member.zip"
        with zipfile.ZipFile(wrong,"w") as z:
            for n,x in b.items():
                if n!="normal/native-anchor.json":z.writestr(n,x)
        refused("shared","rehashed_missing_member",lambda:old.read_custody(repo,wrong,h(wrong.read_bytes())),"HOLD:r55_artifact_domain")
        dup=Path(td)/"duplicate-member.zip"
        with warnings.catch_warnings():
            warnings.simplefilter("ignore",UserWarning)
            with zipfile.ZipFile(dup,"w") as z:
                for n,x in b.items():z.writestr(n,x)
                z.writestr("normal/native-anchor.json",b["normal/native-anchor.json"])
        refused("shared","rehashed_duplicate_member",lambda:old.read_custody(repo,dup,h(dup.read_bytes())),"HOLD:r55_artifact_domain")
        bad=Path(td)/"changed-member.zip"
        with zipfile.ZipFile(bad,"w") as z:
            for n,x in b.items():z.writestr(n,x+b"X" if n=="normal/context-0.json" else x)
        refused("shared","rehashed_member_changed",lambda:old.read_custody(repo,bad,h(bad.read_bytes())),"HOLD:r55_member_digest")
    need(len(cases)==28,"additional_case_count")
    return cases
def finish(repo,custody_zip,consumer_zip,producer_zip,out):
    old=mod(repo,"r55_same_native_qualification_custody");r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo);start=cust.meter()
    i54=mod(repo,"r54_same_native_qualification_checkpoint_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(r54,r53,pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="f76f9cf6463378084e08636aa42d468e625c3924","receipt_pin")
    need(v["status"]=="R55_R1_SAME_NATIVE_QUALIFICATION_CUSTODY_SANDBOX_PASS" and v["tested_head"]==TESTED and v["run_id"]==RUN and
        v["runner"]==CR and v["producer_boot"]==PB and v["consumer_boot"]==CB and v["producer_runner"]==PR and v["consumer_runner"]==CR and
        v["independent_runner_certified"] is False and v["custody_artifact_id"]=="16517055250" and v["custody_archive_sha256"]==CUSTODY and v["manifest_sha256"]==MANIFEST and len(v["files"])==4,"receipt_scope")
    need(cust.boot() not in (PB,CB,old.BOOT,r54.BOOT,i54.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,old.RUNNER,r54.RUNNER,i54.RUNNER),"third_runner_identity")
    cb=archive(consumer_zip,CONSUMER,4)
    need(set(cb)==set(v["files"]) and {x.name for x in d.iterdir() if x.is_file()}==set(cb)|{"receipt.json"},"consumer_domain")
    for n,x in cb.items():need(h(x)==v["files"][n] and x==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"consumer_exact:"+n)
    need(cb["producer-status.txt"]==b"producer_result=success\n","producer_success")
    metadata(json.loads(cb["custody-metadata.json"]),"16517055250",CUSTODY,RUN,TESTED)
    for label,aid,digest,run,head in ARTIFACTS:metadata(read(out/(label+"-metadata.json")),aid,digest,run,head)
    need(custody_zip.read_bytes()==cb["custody.zip"],"third_download_exact")
    b=archive(custody_zip,CUSTODY,21);pb=archive(producer_zip,PRODUCER,3)
    need(set(pb)=={"r55-parent-audit.json","r55-producer-receipt.json","r55-producer-meter.json"},"producer_domain")
    m=json.loads(b["manifest.json"]);need(b["manifest.json"]==pb["r55-producer-receipt.json"],"producer_manifest_exact")
    historical_manifest(repo,m,b,MANIFEST,PB,PR)
    old.parent(repo,out/"r54-independent.zip",out)
    need((out/"r55-parent-audit.json").read_bytes()==pb["r55-parent-audit.json"],"parent_reaudit_exact")
    pm=json.loads(pb["r55-producer-meter.json"]);old.require_flags(r54,r53,pub,cust,g,q,k,pm)
    original=json.loads(cb["r55-result.json"]);old.require_flags(r54,r53,pub,cust,g,q,k,original)
    need(original["independent_snapshot_reconstructions"]==20 and original["custody_members"]==21 and len(original["refusals"])==38,"sandbox_scope")
    for mt in (pm,original["consumer_meter"]):
        need(0<mt["cpu_usec"]<=180000000 and 0<mt["elapsed_ns"]<=240000000000 and mt["measurement"]=="supervisor_plus_waited_children_rusage","budget")
    stats=independent_modes(repo,m,b);modes,prior=replay(repo,m,b,custody_zip)
    need(raw(modes)==raw(original["mode_stats"]) and raw(prior)==raw(original["refusals"]),"sandbox_semantics")
    cases=extra(repo,m,b,custody_zip,out)
    put(out/"r55-independent-result.json",dict(status="R55_R1_SAME_NATIVE_QUALIFICATION_CUSTODY_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=cust.boot(),producer_runner=PR,producer_boot=PB,consumer_runner=CR,consumer_boot=CB,
        source_main=old.MAIN,native_source_commit=r54.PIN,native_source_boot=r54.BOOT,custody_artifact_id="16517055250",custody_archive_sha256=CUSTODY,
        consumer_archive_sha256=CONSUMER,producer_archive_sha256=PRODUCER,manifest_sha256=MANIFEST,consumer_members_rehashed=4,producer_members=3,custody_members=21,
        parent_members_rehashed=20,exact_custody_redownload=True,consumer_git_exact=True,parent_reaudit_exact=True,
        independent_checkpoint_reconstructions=20,independent_native_context_bindings=6,prior_refusals_rederived=38,additional_refusals=28,
        historical_producer_identity_isolated=True,refusals=cases,mode_stats=stats,producer_meter=pm,consumer_meter=original["consumer_meter"],
        independent_meter=cust.measured(start),retained_root_rollback_counterexamples=2,provider_outage_tests_fixture_only=True,actual_provider_outage_observed=False,
        actual_cross_runner_transfer=True,**old.flags(r54,r53,pub,cust,g,q,k)))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:]))
