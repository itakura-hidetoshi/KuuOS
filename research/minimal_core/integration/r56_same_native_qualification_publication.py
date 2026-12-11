"""R56: publish the retained Native qualification pair in two monotone generations.
The first generation is a reconstructed historical prefix, not a live lease.
This closes a historical evidence dependency for future positive admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,subprocess,sys,tempfile,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r55-r1-independent-48771197096-1"
PIN="6f14c5672455c9b0bc4bb016e8813720f101b252"
TESTED="34faf7fd2a8236b380cf44837bee3db8cc3d063b"
ZIP="2d2198bf8d0487402c58de5587944f2bdbe105b82b551f74ea1164e8ce32981d"
BOOT="7972d513-2001-4ea4-9683-38b1ddb4d5b3"
RUNNER="GitHub Actions 1000448299"
BRANCH="research/minimal-core-v9-r17-native-cycle-20261208"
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
def sha(x,n):return type(x) is str and re.fullmatch("[0-9a-f]{"+str(n)+"}",x) is not None
def modules(repo):
    old=mod(repo,"r55_same_native_qualification_custody")
    return old,*old.modules(repo)
def flags(old,r54,r53,pub,cust,g,q,k):
    return dict(**old.flags(r54,r53,pub,cust,g,q,k),historical_native_publication_only=True,
        retrospective_prefix_not_live_publication=True,positive_native_admission_is_future_target=True)
def require_flags(old,r54,r53,pub,cust,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(old,r54,r53,pub,cust,g,q,k).items()),"HOLD:r56_non_authority")
def parent_audit(repo,archive,out):
    old,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);i=mod(repo,"r55_same_native_qualification_custody_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(r54,r53,pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="133e7fe2c82b20909736670b5f024c06d70539d6","parent_receipt_pin")
    need(v["status"]=="R55_R1_SAME_NATIVE_QUALIFICATION_CUSTODY_INDEPENDENT_PASS" and v["run_id"]=="48771197096" and
        v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and
        v["exact_custody_redownload"] is True and v["independent_checkpoint_reconstructions"]==20 and v["independent_native_context_bindings"]==6 and
        v["prior_refusals_rederived"]==38 and v["additional_refusals"]==28 and len(v["files"])==10,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[a.filename for a in z.infolist() if not a.is_dir()]
        need(len(ns)==len(set(ns))==10 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({a.relative_to(d).as_posix() for a in d.rglob("*") if a.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    with tempfile.TemporaryDirectory(dir=out) as td:
        t=Path(td)
        for n in ("custody","consumer","producer","r54-independent"):
            (t/(n+"-metadata.json")).write_bytes((d/(n+"-metadata.json")).read_bytes())
        (t/"r54-independent.zip").write_bytes((d/"r54-independent.zip").read_bytes())
        i.finish(repo,d/"custody.zip",d/"consumer.zip",d/"producer.zip",t)
        x=read(t/"r55-independent-result.json")
        for name in ("mode_stats","refusals","custody_archive_sha256","manifest_sha256","custody_members","parent_members_rehashed",
            "independent_checkpoint_reconstructions","independent_native_context_bindings","prior_refusals_rederived","additional_refusals",
            "exact_custody_redownload","consumer_git_exact","parent_reaudit_exact"):
            need(raw(x[name])==raw(v[name]),"parent_rederive:"+name)
    need(cust.boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_parent_runner")
    m,b=old.read_custody(repo,d/"custody.zip",i.CUSTODY);i.historical_manifest(repo,m,b,i.MANIFEST,i.PB,i.PR)
    put(out/"r56-parent-audit.json",dict(members=10,crc=True,exact_git_bytes=True,parent_archive_sha256=ZIP,
        custody_members=21,checkpoint_reconstructions=20,native_context_bindings=6,prior_refusals_rederived=38,additional_refusals_rederived=28,
        **flags(old,r54,r53,pub,cust,g,q,k)))
    return m,b
def publication(repo,m,b,generation,previous,ctx):
    need(type(generation) is int and generation in (1,2),"HOLD:r56_generation_domain")
    old,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);i=mod(repo,"r55_same_native_qualification_custody_independent")
    r48=mod(repo,"r48_persistent_qualification_independent");stage=8 if generation==1 else 9;modes={}
    for mode in MODES:
        mm=m["modes"][mode];full=b[mode+"/checkpoint.jsonl"];cp=b"".join(full.splitlines(keepends=True)[:stage+1])
        rb,qb=r54.pair(b[mode+"/reservation.jsonl"],b[mode+"/qualification.jsonl"],stage)
        binding=json.loads(b[mode+"/source-binding.json"]);ident=mm["store_id"]
        need(pin(binding)==ident==mm["source_binding_sha256"] and binding["source_worker_drained"] is True and binding["source_is_historical"] is True,"native_binding")
        es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");tip=es[-1]["sha256"]
        st,snap=k.audit(r,p,j,g,q,ident,cp,rb,qb,tip)
        need(raw(snap)==raw(ind.expected_snapshot(r48,g,ident,rb,qb)) and st["next_seq"]==stage+1,"publication_snapshot")
        terminals={n:e for n,e in snap["entries"].items() if e["status"]=="TERMINAL"}
        if generation==1:
            need(cp==b[mode+"/root-rollback.jsonl"] and len(terminals)==2 and len(snap["entries"])==3 and any(e["status"]=="OPEN_DIAGNOSTIC" for e in snap["entries"].values()),"historical_open_prefix")
        else:
            need(tip==mm["checkpoint_tip"] and snap["reservation_tip"]==mm["reservation_tip"] and snap["qualification_tip"]==mm["qualification_tip"] and pin(snap)==mm["snapshot_sha256"] and len(terminals)==len(snap["entries"])==3,"publication_terminal")
        modes[mode]=dict(store_id=ident,source_binding_sha256=ident,native_scope_sha256=mm["native_scope_sha256"],
            native_context_sha256=binding["context_sha256"],native_source_boot=binding["source_boot"],native_source_commit=binding["source_commit"],
            reservation_root=snap["reservation_root"],qualification_root=snap["qualification_root"],checkpoint_tip=tip,
            reservation_tip=snap["reservation_tip"],qualification_tip=snap["qualification_tip"],checkpoint=desc(cp),reservation=desc(rb),qualification=desc(qb),
            records=stage+1,entries=snap["entries"],terminal_entries=len(terminals))
    v=dict(schema="r56-same-native-qualification-publication-v1",generation=generation,previous=previous,context=ctx,
        custody=dict(artifact_id="16517055250",archive_sha256=i.CUSTODY,manifest_sha256=i.MANIFEST,parent_commit=PIN),
        modes=modes,**flags(old,r54,r53,pub,cust,g,q,k))
    return dict(**v,sha256=pin(v))
def validate_records(a,b,e1,e2,blobs):
    need(raw(a)==raw(e1),"HOLD:r56_generation_one_binding")
    need(raw(b)==raw(e2),"HOLD:r56_generation_two_binding")
    need(a["generation"]==1 and b["generation"]==2 and a["previous"]=="0"*64 and b["previous"]==a["sha256"],"HOLD:r56_publication_chain")
    for mode in MODES:
        prev=a["modes"][mode];new=b["modes"][mode]
        need(all(prev[n]==new[n] for n in ("store_id","source_binding_sha256","native_scope_sha256","native_context_sha256","native_source_boot","native_source_commit","reservation_root","qualification_root")) and prev["records"]==9 and new["records"]==10,"HOLD:r56_native_lineage")
        for n in ("checkpoint","reservation","qualification"):
            data=blobs[mode+"/"+n+".jsonl"]
            need(prev[n]["bytes"]<new[n]["bytes"] and desc(data[:prev[n]["bytes"]])==prev[n] and desc(data)==new[n],"HOLD:r56_prefix:"+n)
        for key,e in prev["entries"].items():
            need(key in new["entries"] and new["entries"][key]["window_sha256"]==e["window_sha256"],"HOLD:r56_entry_lineage")
            if e["status"]=="TERMINAL":need(new["entries"][key]==e,"HOLD:r56_terminal_regression")
        need(len(prev["entries"])==len(new["entries"])==3 and prev["terminal_entries"]==2 and new["terminal_entries"]==3 and all(e["status"]=="TERMINAL" for e in new["entries"].values()),"HOLD:r56_terminal_domain")
    return b
def context(producer_boot,producer_runner):
    return dict(branch=BRANCH,source_commit=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],
        attempt=os.environ["GITHUB_RUN_ATTEMPT"],producer_boot=producer_boot,producer_runner=producer_runner)
def select(repo,before,after,fetched,floor,requested,a,b,e1,e2,blobs):
    old,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    need(all(sha(x,40) for x in (before,after,fetched)),"HOLD:r56_remote_observation_missing")
    need(before==after==fetched,"HOLD:r56_remote_ref_changed")
    need(sha(floor,64) and floor==b["sha256"],"HOLD:r56_publication_floor")
    latest=validate_records(a,b,e1,e2,blobs)
    need(requested==latest["sha256"],"HOLD:r56_stale_publication")
    return dict(status="REMOTE_REF_MATCHED_HISTORICAL_NATIVE_QUALIFICATION_GENERATION",qualification="HOLD",generation=2,
        publication_sha256=latest["sha256"],remote_ref=fetched,**flags(old,r54,r53,pub,cust,g,q,k))
def prepare(repo,archive,out):
    old,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);start=cust.meter();m,b=parent_audit(repo,archive,out)
    ctx=context(cust.boot(),os.environ["RUNNER_NAME"]);a=publication(repo,m,b,1,"0"*64,ctx);z=publication(repo,m,b,2,a["sha256"],ctx)
    validate_records(a,z,a,z,b);put(out/"generation-0001.json",a);put(out/"generation-0002.json",z)
    put(out/"r56-publisher-meter.json",dict(**cust.measured(start),**flags(old,r54,r53,pub,cust,g,q,k)))
def publish_path(run,attempt):
    need(type(run) is type(attempt) is str and run.isdecimal() and attempt.isdecimal(),"publication_path")
    return "research/minimal_core/evidence/integration/central-core-native-r21-r56-r1-"+run+"-"+attempt+"/publication/"
def commit_binding(repo,source,g1,g2,path):
    need(all(sha(x,40) for x in (source,g1,g2)) and len({source,g1,g2})==3,"HOLD:r56_commit_domain")
    for n,prev,commit in ((1,source,g1),(2,g1,g2)):
        f=path+("generation-%04d.json"%n)
        need(git(repo,"rev-list","--parents","-n","1",commit).decode().split()==[commit,prev],"HOLD:r56_commit_parent")
        need(git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()==["A\t"+f],"HOLD:r56_commit_delta")
def consume(repo,archive,out,g1,g2,before,after,producer_boot,producer_runner,floor):
    old,r54,r53,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);start=cust.meter();m,blobs=parent_audit(repo,archive,out)
    need(cust.boot()!=producer_boot and os.environ["RUNNER_NAME"]!=producer_runner,"separate_runner")
    ctx=context(producer_boot,producer_runner);source=ctx["source_commit"];path=publish_path(ctx["run_id"],ctx["attempt"])
    commit_binding(repo,source,g1,g2,path)
    ra=git(repo,"show",g1+":"+path+"generation-0001.json");rb=git(repo,"show",g2+":"+path+"generation-0002.json")
    a=json.loads(ra);b=json.loads(rb)
    need(raw(a)==ra and raw(b)==rb and git(repo,"show",g2+":"+path+"generation-0001.json")==ra,"publication_exact_bytes")
    e1=publication(repo,m,blobs,1,"0"*64,ctx);e2=publication(repo,m,blobs,2,e1["sha256"],ctx)
    good=select(repo,before,after,g2,floor,b["sha256"],a,b,e1,e2,blobs);require_flags(old,r54,r53,pub,cust,g,q,k,good)
    cases=[]
    def refused(name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    def run(lo=before,hi=after,fetched=g2,pin0=floor,requested=b["sha256"],v1=a,v2=b):
        return select(repo,lo,hi,fetched,pin0,requested,v1,v2,e1,e2,blobs)
    refused("old_generation",lambda:run(requested=a["sha256"]),"HOLD:r56_stale_publication")
    refused("remote_missing",lambda:run(lo=None),"HOLD:r56_remote_observation_missing")
    refused("remote_changed_during_read",lambda:run(lo=g1),"HOLD:r56_remote_ref_changed")
    refused("cached_ref_not_observed",lambda:run(fetched=g1),"HOLD:r56_remote_ref_changed")
    refused("old_floor",lambda:run(pin0=a["sha256"]),"HOLD:r56_publication_floor")
    refused("missing_floor",lambda:run(pin0=None),"HOLD:r56_publication_floor")
    def forged(name,change,which=2):
        bad=copy.deepcopy(b if which==2 else a);change(bad);bad["sha256"]=pin({n:x for n,x in bad.items() if n!="sha256"})
        if which==2:refused(name,lambda:run(pin0=bad["sha256"],requested=bad["sha256"],v2=bad),"HOLD:r56_generation_two_binding")
        else:refused(name,lambda:run(v1=bad),"HOLD:r56_generation_one_binding")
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
    refused("stale_commit_as_final",lambda:commit_binding(repo,source,g1,g1,path),"HOLD:r56_commit_domain")
    need(len(cases)==16,"case_domain")
    put(out/"r56-result.json",dict(status="R56_R1_SAME_NATIVE_QUALIFICATION_PUBLICATION_SANDBOX_PASS",independent_runner_certified=False,
        producer_runner=producer_runner,producer_boot=producer_boot,consumer_runner=os.environ["RUNNER_NAME"],consumer_boot=cust.boot(),
        source_commit=source,source_main=old.MAIN,publication_path=path,generation_one_commit=g1,generation_two_commit=g2,
        observed_remote_before=before,observed_remote_after=after,publication_floor=floor,generations=[a,b],verification=good,
        parent_members_rehashed=10,published_generations=2,checkpoint_prefix_pairs=6,native_context_bindings=6,refusals=cases,
        actual_remote_ref_observations=True,actual_cross_runner_publication=True,rollback_and_outage_cases_fixture_only=True,
        fixed_archived_native_invocation=True,**cust.measured(start),**flags(old,r54,r53,pub,cust,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="prepare":prepare(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
