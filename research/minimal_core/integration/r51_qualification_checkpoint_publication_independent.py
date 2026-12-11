"""R51 independent reconstruction of a retained qualification publication.
A stable observed ref and an external floor do not prove absolute latestness.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r51-r1-48757081413-1/"
PUB=P+"publication/";CON=P+"consumer/"
PIN="245821cff3b1a901470d6c90392f5d0f250287c1"
SOURCE="fbc4bdfb900d443ef6e9fee7df91e9a3365bcc06"
G1="ffa351fbf57ee2fc0183d6b210dd3ef843592e4d"
G2="2fc688c27ac233ee04ba2914ce44f2e6a82b9cfc"
FIRST="12c8db0b778949ad05a488324f72d3b5e474fc4cc942b7f416bc60b027633f73"
FLOOR="96420e44f21e6515de47bdb73a3dcb20fb8b1079bd09bf0058e11fd2fca895f2"
PB="bd81e5f3-1458-473d-a6f0-04c1d3e12f9f";CB="7477b2be-f1c8-4767-9137-2846d843624e"
PR="GitHub Actions 1000448254";CR="GitHub Actions 1000448255"
PZIP="cb5a39ec5b016546dc7087ca325fb334d5e3c5987b1fbf4c48b3d5787332759f"
CZIP="3c8810b2e9d5330126a84ba4fc1d23ec6dffdd479c3355862204d9d89a57c770"
NAMES=("generation-0001.json","generation-0002.json")
MODES=("normal","optimized")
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
def sha(x):return type(x) is str and re.fullmatch("[0-9a-f]{40}",x) is not None
def archive(path,digest,count):
    need(path.is_file() and h(path.read_bytes())==digest,"HOLD:r51i_archive_digest")
    with zipfile.ZipFile(path) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and z.testzip() is None,"HOLD:r51i_archive_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest,run,head):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and
        str(v["workflow_run"]["id"])==run and v["workflow_run"]["head_sha"]==head and
        v["workflow_run"]["repository_id"]==1235298309 and v["workflow_run"]["head_repository_id"]==1235298309,
        "HOLD:r51i_artifact_identity")
def binding(repo):
    for commit,prev,name in ((G1,SOURCE,NAMES[0]),(G2,G1,NAMES[1])):
        need(git(repo,"rev-list","--parents","-n","1",commit).decode().split()==[commit,prev],"publication_parent")
        need(git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()==["A\t"+PUB+name],"publication_delta")
    a=git(repo,"show",G1+":"+PUB+NAMES[0]);b=git(repo,"show",G2+":"+PUB+NAMES[1])
    need(git(repo,"show",G2+":"+PUB+NAMES[0])==a,"first_generation_retained")
    return {NAMES[0]:a,NAMES[1]:b}
def namespace(repo,head,expected):
    need(sha(head),"HOLD:r51i_remote_missing")
    ancestry=subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",PIN,head],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode
    need(ancestry==0,"HOLD:r51i_retained_receipt_not_ancestor")
    paths=git(repo,"ls-tree","-r","--name-only",head,"--",PUB).decode().splitlines()
    need(paths==[PUB+n for n in NAMES],"HOLD:r51i_namespace")
    now={n:git(repo,"show",head+":"+PUB+n) for n in NAMES}
    need(now==expected,"HOLD:r51i_publication_bytes")
    return now
def observe(before,after,fetched,floor,requested,current,expected):
    need(all(sha(x) for x in (before,after,fetched)),"HOLD:r51i_remote_missing")
    need(before==after==fetched,"HOLD:r51i_remote_changed")
    need(floor==FLOOR,"HOLD:r51i_floor")
    need(set(current)==set(NAMES),"HOLD:r51i_namespace")
    need(current==expected,"HOLD:r51i_publication_bytes")
    need(requested==FLOOR,"HOLD:r51i_stale_publication")
    return dict(status="OBSERVED_REF_RETAINS_QUALIFICATION_PUBLICATION",generation=2,publication_sha256=FLOOR,observed_ref=fetched,qualification="HOLD",authority=False,execution_permission=False)
def finish(repo,parent_zip,publisher_zip,consumer_zip,out,before,fetched,after):
    old=mod(repo,"r51_qualification_checkpoint_publication");cust,ind,r,p,j,g,q,k=old.modules(repo);start=cust.meter()
    r48=mod(repo,"r48_persistent_qualification_independent")
    v=read(repo/CON/"receipt.json");old.require_flags(cust,g,q,k,v)
    need(git(repo,"hash-object",str(repo/CON/"receipt.json")).decode().strip()=="c1bf8e2f7d7dae31f10e5c47f83e6892523f522e","receipt_pin")
    need(v["status"]=="R51_R1_QUALIFICATION_PUBLICATION_SANDBOX_PASS" and v["tested_head"]==SOURCE and v["run_id"]=="48757081413" and
        v["runner"]==CR and v["producer_boot"]==PB and v["consumer_boot"]==CB and v["publication_floor"]==FLOOR and v["independent_runner_certified"] is False and len(v["files"])==4,"receipt_scope")
    need(cust.boot() not in (PB,CB,old.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,old.RUNNER),"independent_runner_identity")
    metadata(read(out/"publisher-metadata.json"),"16507771776",PZIP,"48757081413",SOURCE)
    metadata(read(out/"consumer-metadata.json"),"16506052745",CZIP,"48757081413",SOURCE)
    metadata(read(out/"parent-metadata.json"),"16508096214",old.ZIP,"48756358300",old.TESTED)
    producer=archive(publisher_zip,PZIP,5);consumer=archive(consumer_zip,CZIP,4)
    need(set(consumer)==set(v["files"]) and set(producer)==set(NAMES)|{"r51-parent-audit.json","r51-publisher-meter.json","published-refs.txt"},"archive_members")
    for n,b in consumer.items():need(h(b)==v["files"][n] and b==(repo/CON/n).read_bytes()==git(repo,"show",PIN+":"+CON+n),"consumer_exact:"+n)
    need(consumer["publisher-status.txt"]==b"publisher_result=success\n","publisher_success")
    need(producer["r51-parent-audit.json"]==consumer["r51-parent-audit.json"],"parent_audits_equal")
    need(producer["published-refs.txt"]==("0001 "+G1+"\n0002 "+G2+"\n").encode(),"published_refs")
    need(consumer["remote-observations.txt"]==(G2+"\n"+G2+"\n").encode(),"historical_observations")
    original=json.loads(consumer["r51-result.json"]);old.require_flags(cust,g,q,k,original)
    need(original["observed_remote_before"]==original["observed_remote_after"]==G2 and original["generation_one_commit"]==G1 and original["generation_two_commit"]==G2 and len(original["refusals"])==12,"historical_scope")
    pm=json.loads(producer["r51-publisher-meter.json"]);old.require_flags(cust,g,q,k,pm)
    need(0<pm["cpu_usec"]<=180000000 and 0<pm["elapsed_ns"]<=240000000000 and 0<original["cpu_usec"]<=180000000 and 0<original["elapsed_ns"]<=240000000000,"budget")
    m,blobs=old.parent_audit(repo,parent_zip,out)
    need((out/"r51-parent-audit.json").read_bytes()==producer["r51-parent-audit.json"],"parent_reaudit_exact")
    expected=binding(repo)
    need(all(expected[n]==producer[n] for n in NAMES),"publisher_exact")
    a,b=[json.loads(expected[n]) for n in NAMES]
    ctx=dict(branch=old.BRANCH,source_commit=SOURCE,run_id="48757081413",attempt="1",producer_boot=PB,producer_runner=PR)
    custody=dict(artifact_id="16504793458",archive_sha256="e4f0ede297c28a695413875aca1bae0c325de2fbbf5ad38eb5d83f9e8088d212",manifest_sha256=h(blobs["manifest.json"]),parent_commit=old.PIN)
    previous=None;previous_bytes={}
    for generation,record,stage,tip in ((1,a,3,FIRST),(2,b,5,FLOOR)):
        old.require_flags(cust,g,q,k,record);modes={}
        for mode in MODES:
            cp=b"".join(blobs[mode+"/checkpoint.jsonl"].splitlines(keepends=True)[:stage+1])
            rb,qb=ind.pair(blobs[mode+"/reservation.jsonl"],blobs[mode+"/qualification.jsonl"],stage)
            events=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
            need(len(events)==stage+1,"checkpoint_count")
            snap=ind.expected_snapshot(r48,g,m["modes"][mode]["store_id"],rb,qb)
            need(raw(snap)==raw(events[-1]["payload"]),"independent_snapshot")
            terminal={key:e for key,e in snap["entries"].items() if e["status"]=="TERMINAL"}
            if generation==1:
                need(len(terminal)==1 and len(snap["entries"])==2 and cp==blobs[mode+"/root-rollback.jsonl"],"old_generation")
            else:
                mm=m["modes"][mode]
                need(events[-1]["sha256"]==mm["checkpoint_tip"] and snap["reservation_tip"]==mm["reservation_tip"] and snap["qualification_tip"]==mm["qualification_tip"] and h(raw(snap))==mm["snapshot_sha256"],"final_custody")
                for x,y in zip(previous_bytes[mode],(cp,rb,qb)):need(y.startswith(x) and len(y)>len(x),"independent_prefix")
                for key,e in previous["modes"][mode]["entries"].items():
                    need(key in snap["entries"] and snap["entries"][key]["window_sha256"]==e["window_sha256"],"entry_identity")
                    if e["status"]=="TERMINAL":need(snap["entries"][key]==e,"terminal_monotone")
                need(len(terminal)==len(snap["entries"])==4,"final_terminals")
            previous_bytes[mode]=(cp,rb,qb)
            modes[mode]=dict(store_id=snap["store_id"],reservation_root=snap["reservation_root"],qualification_root=snap["qualification_root"],
                checkpoint_tip=events[-1]["sha256"],reservation_tip=snap["reservation_tip"],qualification_tip=snap["qualification_tip"],
                checkpoint=desc(cp),reservation=desc(rb),qualification=desc(qb),records=stage+1,entries=snap["entries"],terminal_entries=len(terminal))
        body=dict(schema="r51-qualification-checkpoint-publication-v1",generation=generation,previous="0"*64 if previous is None else previous["sha256"],context=ctx,custody=custody,modes=modes,**old.flags(cust,g,q,k))
        need(pin(body)==tip and raw(dict(**body,sha256=tip))==expected[NAMES[generation-1]],"independent_publication")
        previous=record
    need(original["generations"]==[a,b],"receipt_publication")
    e1=old.publication(repo,m,blobs,1,"0"*64,ctx);e2=old.publication(repo,m,blobs,2,e1["sha256"],ctx)
    need(old.select(repo,G2,G2,G2,FLOOR,FLOOR,a,b,e1,e2,blobs)==original["verification"],"historical_selector")
    cases=[]
    def refuse(name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    def sel(lo=G2,hi=G2,fetch=G2,floor=FLOOR,requested=FLOOR,aa=a,bb=b):
        return old.select(repo,lo,hi,fetch,floor,requested,aa,bb,e1,e2,blobs)
    refuse("old_generation",lambda:sel(requested=FIRST),"HOLD:r51_stale_publication")
    refuse("remote_missing",lambda:sel(lo=None),"HOLD:r51_remote_observation_missing")
    refuse("remote_changed_during_read",lambda:sel(lo=G1),"HOLD:r51_remote_ref_changed")
    refuse("cached_ref_not_observed",lambda:sel(fetch=G1),"HOLD:r51_remote_ref_changed")
    refuse("old_floor",lambda:sel(floor=FIRST),"HOLD:r51_publication_floor")
    refuse("missing_floor",lambda:sel(floor=None),"HOLD:r51_publication_floor")
    def forged(name,change,which=2):
        x=copy.deepcopy(b if which==2 else a);change(x);x["sha256"]=pin({n:y for n,y in x.items() if n!="sha256"})
        if which==2:refuse(name,lambda:sel(floor=x["sha256"],requested=x["sha256"],bb=x),"HOLD:r51_generation_two_binding")
        else:refuse(name,lambda:sel(aa=x),"HOLD:r51_generation_one_binding")
    forged("foreign_predecessor",lambda x:x.update(previous="0"*64))
    forged("foreign_mode",lambda x:x["modes"].update(normal=copy.deepcopy(x["modes"]["optimized"])))
    forged("custody_substitution",lambda x:x["custody"].update(archive_sha256="0"*64),which=1)
    key=next(iter(b["modes"]["normal"]["entries"]))
    forged("terminal_reopen",lambda x:x["modes"]["normal"]["entries"][key].update(status="OPEN_DIAGNOSTIC",reason=None))
    forged("old_manifest_tip",lambda x:x["modes"]["normal"].update(qualification_tip=a["modes"]["normal"]["qualification_tip"]))
    refuse("stale_commit_as_final",lambda:old.commit_binding(repo,SOURCE,G1,G1,PUB),"HOLD:r51_commit_domain")
    need(cases==original["refusals"],"prior_refusals_rederived")
    need(fetched==os.environ["GITHUB_SHA"] and fetched!=G2,"fresh_ref_scope")
    current=namespace(repo,fetched,expected)
    good=observe(before,after,fetched,FLOOR,FLOOR,current,expected)
    prior_count=len(cases)
    refuse("new_remote_old_request",lambda:observe(before,after,fetched,FLOOR,FIRST,current,expected),"HOLD:r51i_stale_publication")
    refuse("new_remote_old_floor",lambda:observe(before,after,fetched,FIRST,FLOOR,current,expected),"HOLD:r51i_floor")
    refuse("new_remote_missing_floor",lambda:observe(before,after,fetched,None,FLOOR,current,expected),"HOLD:r51i_floor")
    refuse("new_remote_missing",lambda:observe(None,after,fetched,FLOOR,FLOOR,current,expected),"HOLD:r51i_remote_missing")
    refuse("new_remote_changed",lambda:observe(before,G2,fetched,FLOOR,FLOOR,current,expected),"HOLD:r51i_remote_changed")
    refuse("new_remote_cached_fetch",lambda:observe(before,after,G2,FLOOR,FLOOR,current,expected),"HOLD:r51i_remote_changed")
    refuse("actual_old_commit_namespace",lambda:namespace(repo,G1,expected),"HOLD:r51i_retained_receipt_not_ancestor")
    refuse("actual_pre_receipt_commit",lambda:namespace(repo,G2,expected),"HOLD:r51i_retained_receipt_not_ancestor")
    refuse("missing_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,{NAMES[0]:expected[NAMES[0]]},expected),"HOLD:r51i_namespace")
    refuse("unexpected_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,dict(current,extra=b"{}"),expected),"HOLD:r51i_namespace")
    changed=dict(current);changed[NAMES[1]]=changed[NAMES[1]][:-2]+b"X\n"
    refuse("same_length_publication_change",lambda:observe(before,after,fetched,FLOOR,FLOOR,changed,expected),"HOLD:r51i_publication_bytes")
    need(len(cases)-prior_count==11,"extra_count")
    put(out/"r51-independent-result.json",dict(status="R51_R1_QUALIFICATION_PUBLICATION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=cust.boot(),producer_boot=PB,consumer_boot=CB,
        parent_sandbox_members=4,publisher_members=5,parent_sandbox_exact_git_bytes=True,publication_exact_git_bytes=True,
        parent_members_rehashed=10,independent_publications_reconstructed=2,checkpoint_prefix_pairs=6,prior_refusals_rederived=12,additional_refusals=11,
        generation_one_commit=G1,generation_two_commit=G2,retained_receipt_commit=PIN,publication_floor=FLOOR,
        observed_remote_before=before,observed_remote_after=after,fetched_remote=fetched,verification=good,
        refusals=cases,actual_remote_ref_reobservation=True,rollback_outage_cases_fixture_only=True,
        producer_meter=pm,**cust.measured(start),**old.flags(cust,g,q,k)))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:6]),*sys.argv[6:])
