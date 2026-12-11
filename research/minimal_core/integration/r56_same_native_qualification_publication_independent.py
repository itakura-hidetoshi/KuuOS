"""R56 third-runner independent reconstruction of retained Native qualification publication.
A stable observed ref and an external floor do not prove absolute latestness.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r56-r1-48771963509-1/"
PUB=P+"publication/";CON=P+"consumer/"
PIN="eceacfd47564af45d668e144f387a1b2144ddf0e"
SOURCE="7869f39f3ac4c81eecbd26a2faf8ce5b043b56f1"
G1="5f376abc0a7928438a5ad561191a5d9588639e5b"
G2="03c2638309b49a8436bf719fe04bbc4fbf8a82dc"
FIRST="a22a9f173913acdeb9cd0ae818b95fdf15bfe1ade559cb46aae2b84385f2f608"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
PB="f2180750-6387-4611-89fb-bf267b54efc2";CB="a78957fd-799e-42b5-8dca-0d0d55525afc"
PR="GitHub Actions 1000448300";CR="GitHub Actions 1000448301"
PZIP="f21cfa3066a17804d080063f945378502c59f1e5d6914d92900f9229b6389e01"
CZIP="5162a91c7700f4f5a67c0c349c98b4c3c70c5e5535c7e44b0196c1bc2cc71496"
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
    need(path.is_file() and h(path.read_bytes())==digest,"HOLD:r56i_archive_digest")
    with zipfile.ZipFile(path) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and z.testzip() is None,"HOLD:r56i_archive_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest,run,head):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and
        str(v["workflow_run"]["id"])==run and v["workflow_run"]["head_sha"]==head and
        v["workflow_run"]["head_branch"]=="research/minimal-core-v9-r17-native-cycle-20261208" and v["workflow_run"]["repository_id"]==1235298309 and v["workflow_run"]["head_repository_id"]==1235298309,
        "HOLD:r56i_artifact_identity")
def binding(repo):
    for commit,prev,name in ((G1,SOURCE,NAMES[0]),(G2,G1,NAMES[1])):
        need(git(repo,"rev-list","--parents","-n","1",commit).decode().split()==[commit,prev],"publication_parent")
        need(git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()==["A\t"+PUB+name],"publication_delta")
    a=git(repo,"show",G1+":"+PUB+NAMES[0]);b=git(repo,"show",G2+":"+PUB+NAMES[1])
    need(git(repo,"show",G2+":"+PUB+NAMES[0])==a,"first_generation_retained")
    return {NAMES[0]:a,NAMES[1]:b}
def namespace(repo,head,expected):
    need(sha(head),"HOLD:r56i_remote_missing")
    ancestry=subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",PIN,head],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode
    need(ancestry==0,"HOLD:r56i_retained_receipt_not_ancestor")
    paths=git(repo,"ls-tree","-r","--name-only",head,"--",PUB).decode().splitlines()
    need(paths==[PUB+n for n in NAMES],"HOLD:r56i_namespace")
    now={n:git(repo,"show",head+":"+PUB+n) for n in NAMES}
    need(now==expected,"HOLD:r56i_publication_bytes")
    return now
def observe(before,after,fetched,floor,requested,current,expected):
    need(all(sha(x) for x in (before,after,fetched)),"HOLD:r56i_remote_missing")
    need(before==after==fetched,"HOLD:r56i_remote_changed")
    need(floor==FLOOR,"HOLD:r56i_floor")
    need(set(current)==set(NAMES),"HOLD:r56i_namespace")
    need(current==expected,"HOLD:r56i_publication_bytes")
    need(requested==FLOOR,"HOLD:r56i_stale_publication")
    return dict(status="OBSERVED_REF_RETAINS_QUALIFICATION_PUBLICATION",generation=2,publication_sha256=FLOOR,observed_ref=fetched,qualification="HOLD",authority=False,execution_permission=False)
def finish(repo,parent_zip,publisher_zip,consumer_zip,out,before,fetched,after):
    old=mod(repo,"r56_same_native_qualification_publication")
    r55,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i55=mod(repo,"r55_same_native_qualification_custody_independent")
    i54=mod(repo,"r54_same_native_qualification_checkpoint_independent")
    i48=mod(repo,"r48_persistent_qualification_independent")
    start=cust.meter()
    def flags(x):old.require_flags(r55,r54,r53,pub,cust,g,q,k,x)
    v=read(repo/CON/"receipt.json");flags(v)
    need(git(repo,"hash-object",str(repo/CON/"receipt.json")).decode().strip()=="7eb8a2033804398ae53dd577de6880f5d1e331d2","receipt_pin")
    need(v["status"]=="R56_R1_SAME_NATIVE_QUALIFICATION_PUBLICATION_SANDBOX_PASS" and v["tested_head"]==SOURCE and v["source_commit"]==SOURCE and
        v["run_id"]=="48771963509" and v["attempt"]=="1" and v["runner"]==v["consumer_runner"]==CR and v["producer_runner"]==PR and
        v["producer_boot"]==PB and v["consumer_boot"]==CB and v["publication_floor"]==FLOOR and v["independent_runner_certified"] is False and len(v["files"])==4,"receipt_scope")
    need(cust.boot() not in (PB,CB,old.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,old.RUNNER),"independent_runner_identity")
    metadata(read(out/"publisher-metadata.json"),"16516883236",PZIP,"48771963509",SOURCE)
    metadata(read(out/"consumer-metadata.json"),"16517151994",CZIP,"48771963509",SOURCE)
    metadata(read(out/"parent-metadata.json"),"16516626273",old.ZIP,"48771197096",old.TESTED)
    producer=archive(publisher_zip,PZIP,5);consumer=archive(consumer_zip,CZIP,4)
    need(set(consumer)==set(v["files"])=={"publisher-status.txt","r56-parent-audit.json","r56-result.json","remote-observations.txt"} and
        set(producer)==set(NAMES)|{"r56-parent-audit.json","r56-publisher-meter.json","published-refs.txt"},"archive_members")
    for n,b0 in consumer.items():need(h(b0)==v["files"][n] and b0==(repo/CON/n).read_bytes()==git(repo,"show",PIN+":"+CON+n),"consumer_exact:"+n)
    need({x.relative_to(repo/CON).as_posix() for x in (repo/CON).rglob("*") if x.is_file()}==set(consumer)|{"receipt.json"},"consumer_git_domain")
    need(consumer["publisher-status.txt"]==b"publisher_result=success\n","publisher_success")
    need(producer["r56-parent-audit.json"]==consumer["r56-parent-audit.json"],"parent_audits_equal")
    need(producer["published-refs.txt"]==("0001 "+G1+"\n0002 "+G2+"\n").encode(),"published_refs")
    need(consumer["remote-observations.txt"]==(G2+"\n"+G2+"\n").encode(),"historical_observations")
    original=json.loads(consumer["r56-result.json"]);flags(original)
    need(all(v[n]==x for n,x in original.items()),"receipt_result_binding")
    need(original["observed_remote_before"]==original["observed_remote_after"]==G2 and original["generation_one_commit"]==G1 and original["generation_two_commit"]==G2 and len(original["refusals"])==16,"historical_scope")
    pm=json.loads(producer["r56-publisher-meter.json"]);flags(pm)
    need(all(0<x["cpu_usec"]<=180000000 and 0<x["elapsed_ns"]<=240000000000 for x in (pm,original)),"budget")
    m,blobs=old.parent_audit(repo,parent_zip,out)
    need((out/"r56-parent-audit.json").read_bytes()==producer["r56-parent-audit.json"],"parent_reaudit_exact")
    pa=read(out/"r56-parent-audit.json")
    need(pa["prior_refusals_rederived"]==38 and pa["additional_refusals_rederived"]==28 and pa["checkpoint_reconstructions"]==20 and pa["native_context_bindings"]==6,"parent_reaudit_domain")
    expected=binding(repo)
    need(all(expected[n]==producer[n] for n in NAMES),"publisher_exact")
    a,b=[json.loads(expected[n]) for n in NAMES]
    ctx=dict(branch=old.BRANCH,source_commit=SOURCE,run_id="48771963509",attempt="1",producer_boot=PB,producer_runner=PR)
    custody=dict(artifact_id="16517055250",archive_sha256=i55.CUSTODY,manifest_sha256=i55.MANIFEST,parent_commit=old.PIN)
    need(h(blobs["manifest.json"])==i55.MANIFEST,"manifest_pin")
    # Reconstruct both publications from independently parsed R53 source events,
    # not from the R56 publication builder or its serialized result.
    inputs={}
    for mode in MODES:
        rs,qs,rb,qb,bind,ident=i54.source(repo,mode);mm=m["modes"][mode]
        need(rb==blobs[mode+"/reservation.jsonl"] and qb==blobs[mode+"/qualification.jsonl"] and raw(bind)==blobs[mode+"/source-binding.json"],"source_bytes")
        need(pin(bind)==ident==mm["store_id"]==mm["source_binding_sha256"] and pin(bind["native_scope"])==mm["native_scope_sha256"] and bind["context_sha256"]==mm["native_context_sha256"] and len(bind["context_sha256"])==3,"source_scope")
        need(bind["source_worker_drained"] is True and bind["source_is_historical"] is True,"historical_source")
        for ix in range(3):
            z=json.loads(blobs[mode+"/context-%d.json"%ix])
            need(pin(z)==bind["context_sha256"][ix] and z["scope"]==bind["native_scope"] and z["source_plan_pin"]==bind["source_plan_pins"][ix] and z["same_confirmed_native_worker"] is True and z["owner_gate_retained"] is True and z["authority"] is False and z["execution_permission"] is False,"native_context")
        inputs[mode]=(rs,qs,bind,ident)
    previous=None;previous_bytes={}
    for generation,record,stage,tip in ((1,a,8,FIRST),(2,b,9,FLOOR)):
        flags(record);modes={}
        for mode in MODES:
            rs,qs,bind,ident=inputs[mode];mm=m["modes"][mode]
            cp=b"".join(blobs[mode+"/checkpoint.jsonl"].splitlines(keepends=True)[:stage+1])
            n,z=i55.STAGES[stage];rb=b"".join(raw(x) for x in rs[:n]);qb=b"".join(raw(x) for x in qs[:z])
            events=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
            need(len(events)==stage+1,"checkpoint_count")
            snap=ind.expected_snapshot(i48,g,ident,rb,qb)
            need(raw(snap)==raw(events[-1]["payload"]),"independent_snapshot")
            terminal={key:e for key,e in snap["entries"].items() if e["status"]=="TERMINAL"}
            if generation==1:
                need(len(terminal)==2 and len(snap["entries"])==3 and cp==blobs[mode+"/root-rollback.jsonl"] and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"old_generation")
            else:
                need(events[-1]["sha256"]==mm["checkpoint_tip"] and snap["reservation_tip"]==mm["reservation_tip"] and snap["qualification_tip"]==mm["qualification_tip"] and pin(snap)==mm["snapshot_sha256"],"final_custody")
                for x,y in zip(previous_bytes[mode],(cp,rb,qb)):need(y.startswith(x) and len(y)>len(x),"independent_prefix")
                for key,e in previous["modes"][mode]["entries"].items():
                    need(key in snap["entries"] and snap["entries"][key]["window_sha256"]==e["window_sha256"],"entry_identity")
                    if e["status"]=="TERMINAL":need(snap["entries"][key]==e,"terminal_monotone")
                need(len(terminal)==len(snap["entries"])==3 and {e["reason"] for e in terminal.values()}=={"EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED"},"final_terminals")
            previous_bytes[mode]=(cp,rb,qb)
            modes[mode]=dict(store_id=ident,source_binding_sha256=ident,native_scope_sha256=pin(bind["native_scope"]),native_context_sha256=bind["context_sha256"],
                native_source_boot=bind["source_boot"],native_source_commit=bind["source_commit"],
                reservation_root=snap["reservation_root"],qualification_root=snap["qualification_root"],checkpoint_tip=events[-1]["sha256"],reservation_tip=snap["reservation_tip"],qualification_tip=snap["qualification_tip"],
                checkpoint=desc(cp),reservation=desc(rb),qualification=desc(qb),records=stage+1,entries=snap["entries"],terminal_entries=len(terminal))
        body=dict(schema="r56-same-native-qualification-publication-v1",generation=generation,previous="0"*64 if previous is None else previous["sha256"],context=ctx,custody=custody,modes=modes,**old.flags(r55,r54,r53,pub,cust,g,q,k))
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
    refuse("old_generation",lambda:sel(requested=FIRST),"HOLD:r56_stale_publication")
    refuse("remote_missing",lambda:sel(lo=None),"HOLD:r56_remote_observation_missing")
    refuse("remote_changed_during_read",lambda:sel(lo=G1),"HOLD:r56_remote_ref_changed")
    refuse("cached_ref_not_observed",lambda:sel(fetch=G1),"HOLD:r56_remote_ref_changed")
    refuse("old_floor",lambda:sel(floor=FIRST),"HOLD:r56_publication_floor")
    refuse("missing_floor",lambda:sel(floor=None),"HOLD:r56_publication_floor")
    def forged(name,change,which=2):
        x=copy.deepcopy(b if which==2 else a);change(x);x["sha256"]=pin({n:y for n,y in x.items() if n!="sha256"})
        if which==2:refuse(name,lambda:sel(floor=x["sha256"],requested=x["sha256"],bb=x),"HOLD:r56_generation_two_binding")
        else:refuse(name,lambda:sel(aa=x),"HOLD:r56_generation_one_binding")
    forged("foreign_predecessor",lambda x:x.update(previous="0"*64))
    forged("foreign_mode",lambda x:x["modes"].update(normal=copy.deepcopy(x["modes"]["optimized"])))
    forged("custody_substitution",lambda x:x["custody"].update(archive_sha256="0"*64),which=1)
    key=next(iter(b["modes"]["normal"]["entries"]))
    forged("terminal_reopen",lambda x:x["modes"]["normal"]["entries"][key].update(status="OPEN_DIAGNOSTIC",reason=None))
    forged("old_qualification_tip",lambda x:x["modes"]["normal"].update(qualification_tip=a["modes"]["normal"]["qualification_tip"]))
    forged("native_source_substitution",lambda x:x["modes"]["normal"].update(native_source_commit="0"*40))
    forged("native_scope_substitution",lambda x:x["modes"]["normal"].update(native_scope_sha256="0"*64))
    forged("native_context_substitution",lambda x:x["modes"]["normal"]["native_context_sha256"].__setitem__(0,"0"*64))
    forged("authority_promotion",lambda x:x.update(authority=True,execution_permission=True))
    refuse("stale_commit_as_final",lambda:old.commit_binding(repo,SOURCE,G1,G1,PUB),"HOLD:r56_commit_domain")
    need(cases==original["refusals"] and len(cases)==16,"prior_refusals_rederived")
    need(fetched==os.environ["GITHUB_SHA"] and fetched!=G2,"fresh_ref_scope")
    current=namespace(repo,fetched,expected)
    for n,z in consumer.items():need(git(repo,"show",fetched+":"+CON+n)==z,"remote_consumer_exact")
    need(git(repo,"show",fetched+":"+CON+"receipt.json")==git(repo,"show",PIN+":"+CON+"receipt.json"),"remote_receipt_exact")
    good=observe(before,after,fetched,FLOOR,FLOOR,current,expected)
    prior_count=len(cases)
    refuse("new_remote_old_request",lambda:observe(before,after,fetched,FLOOR,FIRST,current,expected),"HOLD:r56i_stale_publication")
    refuse("new_remote_old_floor",lambda:observe(before,after,fetched,FIRST,FLOOR,current,expected),"HOLD:r56i_floor")
    refuse("new_remote_missing_floor",lambda:observe(before,after,fetched,None,FLOOR,current,expected),"HOLD:r56i_floor")
    refuse("new_remote_missing",lambda:observe(None,after,fetched,FLOOR,FLOOR,current,expected),"HOLD:r56i_remote_missing")
    refuse("new_remote_changed",lambda:observe(before,G2,fetched,FLOOR,FLOOR,current,expected),"HOLD:r56i_remote_changed")
    refuse("new_remote_cached_fetch",lambda:observe(before,after,G2,FLOOR,FLOOR,current,expected),"HOLD:r56i_remote_changed")
    refuse("actual_old_commit_namespace",lambda:namespace(repo,G1,expected),"HOLD:r56i_retained_receipt_not_ancestor")
    refuse("actual_pre_receipt_commit",lambda:namespace(repo,G2,expected),"HOLD:r56i_retained_receipt_not_ancestor")
    refuse("missing_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,{NAMES[0]:expected[NAMES[0]]},expected),"HOLD:r56i_namespace")
    refuse("unexpected_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,dict(current,extra=b"{}"),expected),"HOLD:r56i_namespace")
    changed=dict(current);changed[NAMES[1]]=changed[NAMES[1]][:-2]+b"X\n"
    refuse("same_length_publication_change",lambda:observe(before,after,fetched,FLOOR,FLOOR,changed,expected),"HOLD:r56i_publication_bytes")
    for key in ("source_binding_sha256","native_scope_sha256","native_context_sha256","native_source_boot","native_source_commit"):
        x=copy.deepcopy(b);x["modes"]["normal"][key]=x["modes"]["optimized"][key] if x["modes"]["normal"][key]!=x["modes"]["optimized"][key] else None
        refuse("new_remote_"+key,lambda x=x:observe(before,after,fetched,FLOOR,FLOOR,dict(current,**{NAMES[1]:raw(x)}),expected),"HOLD:r56i_publication_bytes")
    need(len(cases)-prior_count==16,"extra_count")
    measured=cust.measured(start)
    need(0<measured["cpu_usec"]<=180000000 and 0<measured["elapsed_ns"]<=240000000000,"independent_budget")
    put(out/"r56-independent-result.json",dict(status="R56_R1_SAME_NATIVE_QUALIFICATION_PUBLICATION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=cust.boot(),producer_boot=PB,consumer_boot=CB,parent_independent_boot=old.BOOT,
        parent_sandbox_members=4,publisher_members=5,parent_sandbox_exact_git_bytes=True,publication_exact_git_bytes=True,
        parent_members_rehashed=10,parent_refusals_rederived=66,independent_publications_reconstructed=2,checkpoint_prefix_pairs=6,independent_native_context_bindings=6,
        prior_refusals_rederived=16,additional_refusals=16,generation_one_commit=G1,generation_two_commit=G2,retained_receipt_commit=PIN,publication_floor=FLOOR,
        observed_remote_before=before,observed_remote_after=after,fetched_remote=fetched,verification=good,
        refusals=cases,actual_remote_ref_reobservation=True,rollback_outage_cases_fixture_only=True,
        producer_meter=pm,**measured,**old.flags(r55,r54,r53,pub,cust,g,q,k)))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:6]),*sys.argv[6:])
