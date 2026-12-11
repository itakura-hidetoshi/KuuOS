"""R51: monotone two-generation publication of a historical qualification pair.
Ref observations and a retained publication floor are conditional evidence,
not proof of absolute latest state, provider trust, or current qualification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,tempfile,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r50-r1-independent-48756358300-1"
PIN="9476bca3a510005660bdeb490a67dea15b253cca"
TESTED="9f8f4de6cb55dd47906189e6e88a9e62ddb31bc6"
ZIP="654eeff19b3cd920dc8914912eb9b51a0c2864abf143f0fe4f2c21cd776244b0"
BOOT="b48b0999-5aae-4b38-8f66-3f63df983a52"
RUNNER="GitHub Actions 1000448251"
BRANCH="research/minimal-core-v9-r17-native-cycle-20261208"
MODES=("normal","optimized")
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
def sha(x,n):return type(x) is str and re.fullmatch("[0-9a-f]{"+str(n)+"}",x) is not None
def desc(b):return dict(bytes=len(b),sha256=h(b))
def modules(repo):
    old=mod(repo,"r50_qualification_checkpoint_custody");ind=old.modules(repo)
    return old,ind,*ind.modules(repo)
def flags(old,g,q,k):
    return dict(**old.flags(g,q,k),publication_floor_required=True,
        provider_ref_authenticity_required=True,absolute_latest_guaranteed=False,
        publication_is_not_live_qualification=True)
def require_flags(old,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(old,g,q,k).items()),"HOLD:r51_non_authority")
def parent_audit(repo,archive,out):
    old,ind,r,p,j,g,q,k=modules(repo);audit=mod(repo,"r50_qualification_checkpoint_custody_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="f37aa81f72a9a658d0d31710332abae9082661a8","parent_receipt_pin")
    need(v["status"]=="R50_R1_QUALIFICATION_CUSTODY_INDEPENDENT_PASS" and v["run_id"]=="48756358300" and v["tested_head"]==TESTED and
        v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and v["exact_custody_redownload"] is True and
        v["independent_checkpoint_reconstructions"]==12 and v["prior_refusals_rederived"]==22 and v["additional_refusals"]==22 and len(v["files"])==10,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==10 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    with tempfile.TemporaryDirectory(dir=out) as td:
        t=Path(td)
        for n in ("custody","consumer","producer"):
            (t/(n+"-metadata.json")).write_bytes((d/(n+"-metadata.json")).read_bytes())
        (t/"r49-independent.zip").write_bytes((d/"r49-independent.zip").read_bytes())
        audit.finish(repo,d/"custody.zip",d/"consumer.zip",d/"producer.zip",t)
        x=read(t/"r50-independent-result.json")
        for name in ("mode_stats","refusals","custody_archive_sha256","manifest_sha256","custody_members","parent_members_rehashed",
                     "independent_checkpoint_reconstructions","prior_refusals_rederived","additional_refusals","exact_custody_redownload","consumer_git_exact","parent_reaudit_exact"):
            need(raw(x[name])==raw(v[name]),"parent_rederive:"+name)
    need(old.boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_parent_runner")
    m,b=old.read_custody(repo,d/"custody.zip",audit.CUSTODY);audit.historical_manifest(old,g,q,k,m,b,audit.MANIFEST)
    put(out/"r51-parent-audit.json",dict(members=10,crc=True,exact_git_bytes=True,parent_archive_sha256=ZIP,
        custody_members=9,checkpoint_reconstructions=12,prior_refusals_rederived=22,additional_refusals_rederived=22,**flags(old,g,q,k)))
    return m,b
def slices(ind,b,mode,stage):
    cp=b[mode+"/checkpoint.jsonl"];rb=b[mode+"/reservation.jsonl"];qb=b[mode+"/qualification.jsonl"]
    x,y=ind.pair(rb,qb,stage)
    return b"".join(cp.splitlines(keepends=True)[:stage+1]),x,y
def publication(repo,m,b,generation,previous,ctx):
    need(type(generation) is int and generation in (1,2),"HOLD:r51_generation_domain")
    old,ind,r,p,j,g,q,k=modules(repo);r48=mod(repo,"r48_persistent_qualification_independent")
    stage=3 if generation==1 else 5;modes={}
    for mode in MODES:
        mm=m["modes"][mode];cp,rb,qb=slices(ind,b,mode,stage);ident=mm["store_id"]
        events=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");tip=events[-1]["sha256"]
        st,snap=k.audit(r,p,j,g,q,ident,cp,rb,qb,tip)
        need(raw(snap)==raw(ind.expected_snapshot(r48,g,ident,rb,qb)) and st["next_seq"]==stage+1,"publication_snapshot")
        terminals={key:e for key,e in snap["entries"].items() if e["status"]=="TERMINAL"}
        if generation==1:
            need(cp==b[mode+"/root-rollback.jsonl"] and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"publication_before_revocation")
        else:
            need(tip==mm["checkpoint_tip"] and snap["reservation_tip"]==mm["reservation_tip"] and snap["qualification_tip"]==mm["qualification_tip"] and h(raw(snap))==mm["snapshot_sha256"] and len(terminals)==len(snap["entries"])==4,"publication_terminal")
        modes[mode]=dict(store_id=ident,reservation_root=snap["reservation_root"],qualification_root=snap["qualification_root"],checkpoint_tip=tip,
            reservation_tip=snap["reservation_tip"],qualification_tip=snap["qualification_tip"],checkpoint=desc(cp),reservation=desc(rb),qualification=desc(qb),
            records=stage+1,entries=snap["entries"],terminal_entries=len(terminals))
    v=dict(schema="r51-qualification-checkpoint-publication-v1",generation=generation,previous=previous,context=ctx,
        custody=dict(artifact_id="16504793458",archive_sha256="e4f0ede297c28a695413875aca1bae0c325de2fbbf5ad38eb5d83f9e8088d212",
          manifest_sha256=h(b["manifest.json"]),parent_commit=PIN),modes=modes,**flags(old,g,q,k))
    return dict(**v,sha256=pin(v))
def context(producer_boot,producer_runner):
    return dict(branch=BRANCH,source_commit=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],
        attempt=os.environ["GITHUB_RUN_ATTEMPT"],producer_boot=producer_boot,producer_runner=producer_runner)
def validate_records(a,b,e1,e2,blobs):
    need(raw(a)==raw(e1),"HOLD:r51_generation_one_binding")
    need(raw(b)==raw(e2),"HOLD:r51_generation_two_binding")
    need(a["generation"]==1 and b["generation"]==2 and a["previous"]=="0"*64 and b["previous"]==a["sha256"],"HOLD:r51_publication_chain")
    for mode in MODES:
        prev=a["modes"][mode];new=b["modes"][mode]
        need(all(prev[n]==new[n] for n in ("store_id","reservation_root","qualification_root")) and prev["records"]<new["records"],"HOLD:r51_lineage")
        for n in ("checkpoint","reservation","qualification"):
            data=blobs[mode+"/"+n+".jsonl"]
            need(prev[n]["bytes"]<new[n]["bytes"] and desc(data[:prev[n]["bytes"]])==prev[n] and desc(data)==new[n],"HOLD:r51_prefix:"+n)
        for key,e in prev["entries"].items():
            need(key in new["entries"] and new["entries"][key]["window_sha256"]==e["window_sha256"],"HOLD:r51_entry_lineage")
            if e["status"]=="TERMINAL":need(new["entries"][key]==e,"HOLD:r51_terminal_regression")
        need(all(x["status"]=="TERMINAL" for x in new["entries"].values()) and new["terminal_entries"]==4,"HOLD:r51_terminal_domain")
    return b
def select(repo,before,after,fetched,floor,requested,a,b,e1,e2,blobs):
    old,ind,r,p,j,g,q,k=modules(repo)
    need(sha(before,40) and sha(after,40) and sha(fetched,40),"HOLD:r51_remote_observation_missing")
    need(before==after==fetched,"HOLD:r51_remote_ref_changed")
    need(sha(floor,64) and floor==b["sha256"],"HOLD:r51_publication_floor")
    latest=validate_records(a,b,e1,e2,blobs)
    need(requested==latest["sha256"],"HOLD:r51_stale_publication")
    return dict(status="REMOTE_REF_MATCHED_HISTORICAL_QUALIFICATION_GENERATION",qualification="HOLD",generation=2,publication_sha256=latest["sha256"],remote_ref=fetched,**flags(old,g,q,k))
def prepare(repo,archive,out):
    old,ind,r,p,j,g,q,k=modules(repo);start=old.meter();m,b=parent_audit(repo,archive,out)
    ctx=context(old.boot(),os.environ["RUNNER_NAME"]);a=publication(repo,m,b,1,"0"*64,ctx);c=publication(repo,m,b,2,a["sha256"],ctx)
    validate_records(a,c,a,c,b)
    put(out/"generation-0001.json",a);put(out/"generation-0002.json",c)
    put(out/"r51-publisher-meter.json",dict(**old.measured(start),**flags(old,g,q,k)))
def publish_path(run,attempt):
    need(type(run) is type(attempt) is str and run.isdecimal() and attempt.isdecimal(),"publication_path")
    return "research/minimal_core/evidence/integration/central-core-native-r21-r51-r1-"+run+"-"+attempt+"/publication/"
def commit_binding(repo,source,g1,g2,path):
    need(all(sha(x,40) for x in (source,g1,g2)) and len({source,g1,g2})==3,"HOLD:r51_commit_domain")
    for n,prev,commit in ((1,source,g1),(2,g1,g2)):
        f=path+("generation-%04d.json"%n)
        need(git(repo,"rev-list","--parents","-n","1",commit).decode().split()==[commit,prev],"HOLD:r51_commit_parent")
        need(git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()==["A\t"+f],"HOLD:r51_commit_delta")
def consume(repo,archive,out,g1,g2,before,after,producer_boot,producer_runner,floor):
    old,ind,r,p,j,g,q,k=modules(repo);start=old.meter();m,blobs=parent_audit(repo,archive,out)
    need(old.boot()!=producer_boot and os.environ["RUNNER_NAME"]!=producer_runner,"separate_runner_boot")
    ctx=context(producer_boot,producer_runner);source=ctx["source_commit"];path=publish_path(ctx["run_id"],ctx["attempt"])
    commit_binding(repo,source,g1,g2,path)
    ra=git(repo,"show",g1+":"+path+"generation-0001.json");rb=git(repo,"show",g2+":"+path+"generation-0002.json")
    a=json.loads(ra);b=json.loads(rb)
    need(raw(a)==ra and raw(b)==rb and git(repo,"show",g2+":"+path+"generation-0001.json")==ra,"publication_exact_bytes")
    e1=publication(repo,m,blobs,1,"0"*64,ctx);e2=publication(repo,m,blobs,2,e1["sha256"],ctx)
    good=select(repo,before,after,g2,floor,b["sha256"],a,b,e1,e2,blobs);require_flags(old,g,q,k,good)
    cases=[]
    def refused(name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    def run(lo=before,hi=after,fetched=g2,pin0=floor,requested=b["sha256"],v1=a,v2=b):
        return select(repo,lo,hi,fetched,pin0,requested,v1,v2,e1,e2,blobs)
    refused("old_generation",lambda:run(requested=a["sha256"]),"HOLD:r51_stale_publication")
    refused("remote_missing",lambda:run(lo=None),"HOLD:r51_remote_observation_missing")
    refused("remote_changed_during_read",lambda:run(lo=g1),"HOLD:r51_remote_ref_changed")
    refused("cached_ref_not_observed",lambda:run(fetched=g1),"HOLD:r51_remote_ref_changed")
    refused("old_floor",lambda:run(pin0=a["sha256"]),"HOLD:r51_publication_floor")
    refused("missing_floor",lambda:run(pin0=None),"HOLD:r51_publication_floor")
    def forged(name,change,which=2):
        bad=copy.deepcopy(b if which==2 else a);change(bad);bad["sha256"]=pin({n:x for n,x in bad.items() if n!="sha256"})
        if which==2:refused(name,lambda:run(pin0=bad["sha256"],requested=bad["sha256"],v2=bad),"HOLD:r51_generation_two_binding")
        else:refused(name,lambda:run(v1=bad),"HOLD:r51_generation_one_binding")
    forged("foreign_predecessor",lambda x:x.update(previous="0"*64))
    forged("foreign_mode",lambda x:x["modes"].update(normal=copy.deepcopy(x["modes"]["optimized"])))
    forged("custody_substitution",lambda x:x["custody"].update(archive_sha256="0"*64),which=1)
    key=next(iter(b["modes"]["normal"]["entries"]))
    forged("terminal_reopen",lambda x:x["modes"]["normal"]["entries"][key].update(status="OPEN_DIAGNOSTIC",reason=None))
    forged("old_manifest_tip",lambda x:x["modes"]["normal"].update(qualification_tip=a["modes"]["normal"]["qualification_tip"]))
    refused("stale_commit_as_final",lambda:commit_binding(repo,source,g1,g1,path),"HOLD:r51_commit_domain")
    need(len(cases)==12,"case_domain")
    put(out/"r51-result.json",dict(status="R51_R1_QUALIFICATION_PUBLICATION_SANDBOX_PASS",independent_runner_certified=False,
        producer_runner=producer_runner,producer_boot=producer_boot,consumer_runner=os.environ["RUNNER_NAME"],consumer_boot=old.boot(),
        source_commit=source,source_main=old.MAIN,publication_path=path,generation_one_commit=g1,generation_two_commit=g2,
        observed_remote_before=before,observed_remote_after=after,publication_floor=floor,generations=[a,b],verification=good,
        parent_members_rehashed=10,published_generations=2,checkpoint_prefix_pairs=6,refusals=cases,
        actual_remote_ref_observations=True,actual_cross_runner_publication=True,rollback_and_outage_cases_fixture_only=True,
        fixed_archived_resource_invocation=True,**old.measured(start),**flags(old,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="prepare":prepare(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
