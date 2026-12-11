"""R45 independent re-observation of a retained publication namespace.
Current remote observation is not a historical assertion of branch HEAD.
The provider and fixed external floor are assumptions; no Native authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-checkpoint-publication-r45-48724043944-1/"
PUB=P+"publication/";CON=P+"consumer/"
PIN="9ff249173eeecfc94b794459cd690b771a76361c"
SOURCE="8fd31d91e962c674df6df93f3eae3cb6238cc1de"
G1="04b2aa1636a2753b680e84e3b8ee4dc8e23dfdf1"
G2="4b6b07d1351cf055c94ab444d8406152f60a1637"
FLOOR="de69008ee97343ebdbfd4545a98d282d52617d9080449c0a2556b5b47d84963e"
FIRST="eff5577a139aea6076a0d61f71c20b1388913c8dbb4a1ce0c10744f0f794af28"
PB="ce9b1931-0d30-4299-a35d-40c858a4138c";CB="4258beb2-e548-4a10-bef9-a5cf3826117c"
PR="GitHub Actions 1000448160";CR="GitHub Actions 1000448161"
PZIP="36b1b6b319e9755a95b7e799f3f843859acb5bda4d770abd7f14b83f6a5e739b"
CZIP="a10bcd36520f650105a9b13d75f93965c12acb58d1e209c5043ba9cdaa939343"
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
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def sha(x):return type(x) is str and re.fullmatch("[0-9a-f]{40}",x) is not None
def zipread(path,digest,count):
    need(h(path.read_bytes())==digest,"archive_digest")
    with zipfile.ZipFile(path) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==count and z.testzip() is None,"archive_crc_domain")
        return {n:z.read(n) for n in ns}
def metadata(v,aid,digest):
    need(str(v["id"])==aid and v["digest"]=="sha256:"+digest and v["expired"] is False and str(v["workflow_run"]["id"])=="48724043944" and v["workflow_run"]["head_sha"]==SOURCE,"artifact_identity")
def binding(repo):
    for commit,prev,name in ((G1,SOURCE,NAMES[0]),(G2,G1,NAMES[1])):
        need(git(repo,"rev-list","--parents","-n","1",commit).decode().split()==[commit,prev],"publication_parent")
        need(git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()==["A\t"+PUB+name],"publication_delta")
    a=git(repo,"show",G1+":"+PUB+NAMES[0]);b=git(repo,"show",G2+":"+PUB+NAMES[1])
    need(git(repo,"show",G2+":"+PUB+NAMES[0])==a,"publication_first_retained")
    return {NAMES[0]:a,NAMES[1]:b}
def namespace(repo,head,expected):
    need(sha(head),"HOLD:remote_observation_missing")
    # Only a descendant of the retained complete publication is admissible.
    ancestry=subprocess.run(["git","-C",str(repo),"merge-base","--is-ancestor",PIN,head],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode
    need(ancestry==0,"HOLD:retained_publication_not_ancestor")
    paths=git(repo,"ls-tree","-r","--name-only",head,"--",PUB).decode().splitlines()
    need(paths==[PUB+n for n in NAMES],"HOLD:publication_namespace")
    now={n:git(repo,"show",head+":"+PUB+n) for n in NAMES}
    need(now==expected,"HOLD:publication_bytes_changed")
    return now
def observe(before,after,fetched,minimum,requested,current,expected):
    need(all(sha(x) for x in (before,after,fetched)),"HOLD:remote_observation_missing")
    need(before==after==fetched,"HOLD:remote_ref_changed")
    need(minimum==FLOOR,"HOLD:retained_floor")
    need(set(current)==set(NAMES),"HOLD:publication_namespace")
    need(current==expected,"HOLD:publication_bytes_changed")
    need(requested==FLOOR,"HOLD:stale_publication")
    return dict(status="OBSERVED_REF_RETAINS_PUBLICATION_GENERATION",generation=2,publication_sha256=FLOOR,observed_ref=fetched)
def finish(repo,parent_zip,publisher_zip,consumer_zip,out,before,fetched,after):
    old=mod(repo,"r45_checkpoint_publication_sandbox");start=old.meter()
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");ind=mod(repo,"r42_witnessed_reservation_independent")
    v=read(repo/CON/"receipt.json");old.flags(v)
    need(git(repo,"hash-object",str(repo/CON/"receipt.json")).decode().strip()=="0f29a9f00f1b7d96505533dcb48db618ced1d0fb","receipt_pin")
    need(v["status"]=="R45_R1_CHECKPOINT_PUBLICATION_SANDBOX_PASS" and v["tested_head"]==SOURCE and v["run_id"]=="48724043944" and v["runner"]==CR and v["producer_boot"]==PB and v["consumer_boot"]==CB and v["publication_floor"]==FLOOR and v["independent_runner_certified"] is False,"receipt_scope")
    need(old.boot() not in (PB,CB,old.BOOT) and os.environ["RUNNER_NAME"] not in (PR,CR,old.RUNNER),"independent_runner_boot")
    metadata(read(out/"publisher-metadata.json"),"16491371962",PZIP)
    metadata(read(out/"consumer-metadata.json"),"16492061917",CZIP)
    producer=zipread(publisher_zip,PZIP,5);consumer=zipread(consumer_zip,CZIP,3)
    need(set(consumer)==set(v["files"]) and set(producer)==set(NAMES)|{"r45-parent-audit.json","r45-producer-meter.json","published-refs.txt"},"archive_members")
    for n,b in consumer.items():
        need(h(b)==v["files"][n] and b==(repo/CON/n).read_bytes()==git(repo,"show",PIN+":"+CON+n),"consumer_exact:"+n)
    need(producer["r45-parent-audit.json"]==consumer["r45-parent-audit.json"],"parent_audits_equal")
    need(producer["published-refs.txt"]==("0001 "+G1+"\n0002 "+G2+"\n").encode(),"actual_publication_refs")
    need(consumer["remote-observations.txt"]==(G2+"\n"+G2+"\n").encode(),"historical_ref_observations")
    original=json.loads(consumer["r45-result.json"]);old.flags(original)
    need(original["observed_remote_before"]==original["observed_remote_after"]==G2 and original["generation_one_commit"]==G1 and original["generation_two_commit"]==G2 and len(original["refusals"])==9,"historical_scope")
    m,blobs=old.parent_audit(repo,parent_zip,out)
    expected=binding(repo)
    need(all(expected[n]==producer[n] for n in NAMES),"publisher_exact")
    a,b=[json.loads(expected[n]) for n in NAMES]
    ctx=dict(branch=old.BRANCH,source_commit=SOURCE,run_id="48724043944",attempt="1",producer_boot=PB,producer_runner=PR)
    custody=dict(artifact_id="16491505984",archive_sha256=old.CUSTODY,manifest_sha256=old.MANIFEST,parent_commit=old.PIN)
    prior=None;previous_bytes={}
    for generation,record,label,count,tip in ((1,a,"normal",2,FIRST),(2,b,"clean",6,FLOOR)):
        flags=old.FLAGS;old.flags(record)
        modes={}
        for mode in MODES:
            log=blobs[mode+"/checkpoint-log.jsonl"];cp=b"".join(log.splitlines(keepends=True)[:count])
            events=[json.loads(x) for x in cp.splitlines()]
            need(len(events)==count,"checkpoint_count")
            prev="0"*64
            for i,e in enumerate(events):
                base=dict(schema="r43-checkpoint-v1",seq=i,prev=prev,payload=e["payload"])
                need(type(e["seq"]) is int and e==dict(**base,sha256=pin(base)),"checkpoint_chain");prev=e["sha256"]
            jr=blobs[mode+"/"+label+"-journal.jsonl"];wi=blobs[mode+"/"+label+"-witness.jsonl"]
            latest=events[-1]["payload"];root=events[0]["payload"]["root"]
            observed=ind.inspect(wi,jr,root if generation==1 else prior["modes"][mode]["witness_tip"],r,p,j)
            need(observed["status"]=="MATCHED" and observed["pending"] is None,"historical_match")
            need(latest["journal"]==desc(jr) and latest["witness"]==desc(wi) and latest["witness_tip"]==observed["witness_tip"] and latest["commits"]==observed["commits"] and latest["aborts"]==observed["aborts"],"independent_snapshot")
            if generation==2:
                need(prev==m["modes"][mode]["checkpoint_tip"] and latest["witness_tip"]==m["modes"][mode]["witness_tip"],"final_custody_pin")
                for oldb,newb in zip(previous_bytes[mode],(cp,jr,wi)):need(newb.startswith(oldb) and len(newb)>len(oldb),"independent_prefix")
            previous_bytes[mode]=(cp,jr,wi)
            modes[mode]=dict(store_id=latest["store_id"],root=root,checkpoint_tip=prev,witness_tip=observed["witness_tip"],checkpoint=desc(cp),journal=desc(jr),witness=desc(wi),records=count,commits=observed["commits"],aborts=observed["aborts"])
        body=dict(schema="r45-checkpoint-publication-v1",generation=generation,previous="0"*64 if prior is None else prior["sha256"],context=ctx,custody=custody,label=label,modes=modes,**flags)
        need(pin(body)==tip and raw(dict(**body,sha256=tip))==expected[NAMES[generation-1]],"independent_publication")
        prior=record
    need(original["generations"]==[a,b],"receipt_publication")
    # Re-evaluate every original refusal using the historical scoped selector.
    e1=old.publication(repo,m,blobs,1,"0"*64,ctx);e2=old.publication(repo,m,blobs,2,e1["sha256"],ctx)
    need(old.select(G2,G2,G2,FLOOR,FLOOR,a,b,e1,e2,blobs)==original["verification"],"historical_selector")
    cases=[]
    def refuse(name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"unexpected_refusal:"+name+":"+str(ex));cases.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    sel=lambda x,y,z,f,q,aa=a,bb=b:old.select(x,y,z,f,q,aa,bb,e1,e2,blobs)
    refuse("old_generation",lambda:sel(G2,G2,G2,FLOOR,FIRST),"HOLD:stale_publication")
    refuse("remote_missing",lambda:sel(None,G2,G2,FLOOR,FLOOR),"HOLD:remote_observation_missing")
    refuse("remote_changed_during_read",lambda:sel(G1,G2,G2,FLOOR,FLOOR),"HOLD:remote_ref_changed")
    refuse("cached_ref_not_current",lambda:sel(G2,G2,G1,FLOOR,FLOOR),"HOLD:remote_ref_changed")
    refuse("old_publication_floor",lambda:sel(G2,G2,G2,FIRST,FLOOR),"HOLD:publication_floor")
    x=copy.deepcopy(b);x["previous"]="0"*64;x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
    refuse("foreign_predecessor",lambda:sel(G2,G2,G2,x["sha256"],x["sha256"],a,x),"HOLD:generation_two_binding")
    x=copy.deepcopy(b);x["modes"]["normal"]=copy.deepcopy(x["modes"]["optimized"]);x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
    refuse("foreign_mode",lambda:sel(G2,G2,G2,x["sha256"],x["sha256"],a,x),"HOLD:generation_two_binding")
    x=copy.deepcopy(a);x["custody"]["archive_sha256"]="0"*64;x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
    refuse("custody_substitution",lambda:sel(G2,G2,G2,FLOOR,FLOOR,x,b),"HOLD:generation_one_binding")
    refuse("stale_head_as_final",lambda:old.commit_binding(repo,SOURCE,G1,G1),"commit_domain")
    need(cases==original["refusals"],"prior_refusals")
    # Actually re-observed remote HEAD now includes the retained evidence and
    # new independent verifier, not the earlier publication commit.
    need(fetched==os.environ["GITHUB_SHA"] and fetched!=G2,"fresh_ref_scope")
    current=namespace(repo,fetched,expected)
    good=observe(before,after,fetched,FLOOR,FLOOR,current,expected)
    prior_count=len(cases)
    refuse("new_remote_old_request",lambda:observe(before,after,fetched,FLOOR,FIRST,current,expected),"HOLD:stale_publication")
    refuse("new_remote_old_floor",lambda:observe(before,after,fetched,FIRST,FLOOR,current,expected),"HOLD:retained_floor")
    refuse("new_remote_missing",lambda:observe(None,after,fetched,FLOOR,FLOOR,current,expected),"HOLD:remote_observation_missing")
    refuse("new_remote_changed",lambda:observe(before,G2,fetched,FLOOR,FLOOR,current,expected),"HOLD:remote_ref_changed")
    refuse("new_remote_cached_fetch",lambda:observe(before,after,G2,FLOOR,FLOOR,current,expected),"HOLD:remote_ref_changed")
    refuse("actual_old_commit_namespace",lambda:namespace(repo,G1,expected),"HOLD:retained_publication_not_ancestor")
    refuse("actual_pre_receipt_commit",lambda:namespace(repo,G2,expected),"HOLD:retained_publication_not_ancestor")
    refuse("missing_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,{NAMES[0]:expected[NAMES[0]]},expected),"HOLD:publication_namespace")
    refuse("unexpected_generation",lambda:observe(before,after,fetched,FLOOR,FLOOR,dict(current,extra=b"{}"),expected),"HOLD:publication_namespace")
    changed=dict(current);changed[NAMES[1]]=changed[NAMES[1]][:-2]+b"X\n"
    refuse("same_length_publication_change",lambda:observe(before,after,fetched,FLOOR,FLOOR,changed,expected),"HOLD:publication_bytes_changed")
    need(len(cases)-prior_count==10,"extra_count")
    put(out/"r45-independent-result.json",dict(status="R45_R1_CHECKPOINT_PUBLICATION_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=old.boot(),producer_boot=PB,consumer_boot=CB,
        parent_sandbox_members=3,publisher_members=5,parent_sandbox_exact_git_bytes=True,publication_exact_git_bytes=True,
        parent_members_rehashed=7,independent_publications_reconstructed=2,checkpoint_prefix_pairs=6,prior_refusals_rederived=9,additional_refusals=10,
        generation_one_commit=G1,generation_two_commit=G2,retained_receipt_commit=PIN,publication_floor=FLOOR,
        observed_remote_before=before,observed_remote_after=after,fetched_remote=fetched,verification=good,
        refusals=cases,actual_remote_ref_reobservation=True,rollback_outage_cases_fixture_only=True,
        **old.measured(start),**old.FLAGS))
if __name__=="__main__":
    finish(*map(Path,sys.argv[1:6]),*sys.argv[6:])
