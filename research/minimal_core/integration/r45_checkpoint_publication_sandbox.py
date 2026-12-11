"""R45 R1: two historical checkpoint generations, actually published in Git.
Freshness is scoped to two observations of a designated remote ref and the
retained publication floor, not a trusted UTC clock or production execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,resource,subprocess,sys,tempfile,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1"
PIN="1387bd8e0fc2e5d6e746aeabae5e08dec2c0c537"
TESTED="40b7c7ef9e6320ba0caa8a5f0e8548685bac3a40"
ZIP="e5c314a875d29d98bf46802b5dcaebf3e8bfe7abe1b600535e4ff3462e8a8b99"
CUSTODY="a5b2e9f3ef9190e3173b977450413555a79ad5bfe9b6cd41db3e3275b41933de"
MANIFEST="a0604275badaa79dfc3115503a197d2eb2c073c0133dee4c68281657cb26ec57"
BOOT="46465031-ff49-4ffa-b0ac-e2263c2d47eb"
RUNNER="GitHub Actions 1000448158"
BRANCH="research/minimal-core-v9-r17-native-cycle-20261208"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
 production_activation=False,current_compute_admission=False,current_native_execution_eligibility="HOLD",active_now=False,
 production_clock_validated=False,external_time_authority_verified=False,native_promotion="HOLD",production_resource_policy="HOLD",
 reservation_created=False,compute_cost_conversion=None,universal_budget_feasibility=False,research_ledger_only=True,
 native_reservation=False,kernel_reservation=False,requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
 production_checkpoint_authority_certified=False,historical_resolution_not_current_qualification=True,
 provider_admin_rollback_protection=False,independent_provider_failure_domains=False,
 current_native_qualification_constructed=False,provider_availability_required=True,provider_ref_authenticity_required=True,
 publication_floor_required=True,absolute_latest_guaranteed=False)
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"non_authority")
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def sha(x,n):return type(x) is str and re.fullmatch("[0-9a-f]{"+str(n)+"}",x) is not None
def desc(b):return dict(bytes=len(b),sha256=h(b))
def meter():
    q=resource.getrusage(resource.RUSAGE_CHILDREN)
    return (time.monotonic_ns(),time.process_time_ns(),q.ru_utime+q.ru_stime)
def measured(start):
    now=meter();cpu=(now[1]-start[1])//1000+int((now[2]-start[2])*1000000);elapsed=now[0]-start[0]
    need(0<cpu<=180000000 and 0<elapsed<=240000000000,"observed_budget")
    return dict(cpu_usec=cpu,elapsed_ns=elapsed,measurement="self_plus_waited_children",not_hard_realtime=True)
def parent_audit(repo,archive,out):
    old=mod(repo,"r44_cross_runner_checkpoint_sandbox");ind=mod(repo,"r44_cross_runner_checkpoint_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="c6b20618122f0f6d4d3410812588ea1d65cb56e0","parent_receipt")
    need(v["status"]=="R44_R1_CROSS_RUNNER_CHECKPOINT_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["run_id"]=="48723184021" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["prior_refusals_rederived"]==15 and v["additional_refusals"]==10 and v["exact_custody_redownload"] is True,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_zip_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==7 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_zip_domain")
        need({x.name for x in d.iterdir() if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    # Re-execute the certified independent R44 verifier on the exact archived bytes.
    with tempfile.TemporaryDirectory(dir=out) as td:
        t=Path(td)
        for n in ("custody","consumer","producer"):
            (t/(n+"-metadata.json")).write_bytes((d/(n+"-metadata.json")).read_bytes())
        ind.finish(repo,d/"custody.zip",d/"consumer.zip",d/"producer.zip",t)
        x=read(t/"r44-independent-result.json")
        for k in ("mode_stats","refusals","custody_archive_sha256","custody_members","independent_checkpoint_reconstructions","prior_refusals_rederived","additional_refusals","consumer_git_exact","exact_custody_redownload"):
            need(raw(x[k])==raw(v[k]),"parent_rederive:"+k)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"parent_new_runner")
    m,b=old.read_custody(d/"custody.zip",CUSTODY);need(h(b["manifest.json"])==MANIFEST,"custody_manifest")
    put(out/"r45-parent-audit.json",dict(members=7,crc=True,exact_git_bytes=True,parent_archive_sha256=ZIP,
        custody_members=29,checkpoint_reconstructions=12,refusals_rederived=25,**FLAGS))
    return m,b
def publication(repo,m,b,g,previous,context):
    need(type(g) is int and g in (1,2),"HOLD:generation_domain")
    c=mod(repo,"r43_monotone_checkpoint_store");r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit")
    modes={}
    label,count=("normal",2) if g==1 else ("clean",6)
    for mode in MODES:
        mm=m["modes"][mode];full=b[mode+"/checkpoint-log.jsonl"]
        cp=b"".join(full.splitlines(keepends=True)[:count])
        jr=b[mode+"/"+label+"-journal.jsonl"];wi=b[mode+"/"+label+"-witness.jsonl"]
        x=c.state(cp,mm["store_id"]);need(x["next_seq"]==count and c.snapshot(r,p,j,w,mm["store_id"],jr,wi,x["latest"])==x["latest"],"publication_snapshot")
        if g==2:need(x["tip"]==mm["checkpoint_tip"] and x["latest"]["witness_tip"]==mm["witness_tip"],"publication_final")
        modes[mode]=dict(store_id=mm["store_id"],root=x["latest"]["root"],checkpoint_tip=x["tip"],witness_tip=x["latest"]["witness_tip"],
            checkpoint=desc(cp),journal=desc(jr),witness=desc(wi),records=count,commits=x["latest"]["commits"],aborts=x["latest"]["aborts"])
    x=dict(schema="r45-checkpoint-publication-v1",generation=g,previous=previous,context=context,
        custody=dict(artifact_id="16491505984",archive_sha256=CUSTODY,manifest_sha256=MANIFEST,parent_commit=PIN),
        label=label,modes=modes,**FLAGS)
    return dict(**x,sha256=pin(x))
def context(producer_boot,producer_runner):
    return dict(branch=BRANCH,source_commit=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],
        attempt=os.environ["GITHUB_RUN_ATTEMPT"],producer_boot=producer_boot,producer_runner=producer_runner)
def validate_records(a,b,expected_a,expected_b,blobs):
    need(raw(a)==raw(expected_a),"HOLD:generation_one_binding")
    need(raw(b)==raw(expected_b),"HOLD:generation_two_binding")
    need(a["generation"]==1 and b["generation"]==2 and a["previous"]=="0"*64 and b["previous"]==a["sha256"],"HOLD:publication_chain")
    for mode in MODES:
        old=a["modes"][mode];new=b["modes"][mode]
        need(old["store_id"]==new["store_id"] and old["root"]==new["root"] and old["records"]<new["records"],"HOLD:publication_lineage")
        cp=blobs[mode+"/checkpoint-log.jsonl"]
        for field,data in (("checkpoint",cp),("journal",blobs[mode+"/clean-journal.jsonl"]),("witness",blobs[mode+"/clean-witness.jsonl"])):
            need(old[field]["bytes"]<new[field]["bytes"] and desc(data[:old[field]["bytes"]])==old[field] and desc(data)==new[field],"HOLD:publication_prefix")
    return b
def select(before,after,fetched,floor,requested,a,b,expected_a,expected_b,blobs):
    need(sha(before,40) and sha(after,40),"HOLD:remote_observation_missing")
    need(before==after==fetched,"HOLD:remote_ref_changed")
    need(floor==b["sha256"],"HOLD:publication_floor")
    latest=validate_records(a,b,expected_a,expected_b,blobs)
    need(requested==latest["sha256"],"HOLD:stale_publication")
    return dict(status="REMOTE_REF_MATCHED_HISTORICAL_GENERATION",generation=2,publication_sha256=latest["sha256"],remote_ref=fetched,**FLAGS)
def prepare(repo,archive,out):
    start=meter();m,b=parent_audit(repo,archive,out)
    x=context(boot(),os.environ["RUNNER_NAME"]);a=publication(repo,m,b,1,"0"*64,x);c=publication(repo,m,b,2,a["sha256"],x)
    validate_records(a,c,a,c,b)
    put(out/"generation-0001.json",a);put(out/"generation-0002.json",c)
    put(out/"r45-producer-meter.json",dict(**measured(start),**FLAGS))
def publish_path():
    run=os.environ["GITHUB_RUN_ID"];attempt=os.environ["GITHUB_RUN_ATTEMPT"]
    need(run.isdecimal() and attempt.isdecimal(),"publication_path")
    return "research/minimal_core/evidence/integration/reassembly-v9-r21-checkpoint-publication-r45-"+run+"-"+attempt+"/publication/"
def commit_binding(repo,source,g1,g2):
    need(all(sha(x,40) for x in (source,g1,g2)) and len({source,g1,g2})==3,"commit_domain")
    path=publish_path()
    for n,prev,commit in ((1,source,g1),(2,g1,g2)):
        f=path+("generation-%04d.json"%n)
        parents=git(repo,"rev-list","--parents","-n","1",commit).decode().split()
        need(parents==[commit,prev],"HOLD:publication_commit_parent")
        changes=git(repo,"diff","--no-renames","--name-status",prev,commit).decode().splitlines()
        need(changes==["A\t"+f],"HOLD:publication_commit_delta")
    return path
def consume(repo,archive,out,g1,g2,before,after,producer_boot,producer_runner,floor):
    start=meter();m,blobs=parent_audit(repo,archive,out)
    need(boot()!=producer_boot and os.environ["RUNNER_NAME"]!=producer_runner,"separate_runner_boot")
    source=os.environ["GITHUB_SHA"];path=commit_binding(repo,source,g1,g2)
    raw_a=git(repo,"show",g1+":"+path+"generation-0001.json");raw_b=git(repo,"show",g2+":"+path+"generation-0002.json")
    a=json.loads(raw_a);b=json.loads(raw_b)
    need(raw(a)==raw_a and raw(b)==raw_b and git(repo,"show",g2+":"+path+"generation-0001.json")==raw_a,"publication_exact_bytes")
    ctx=context(producer_boot,producer_runner)
    e1=publication(repo,m,blobs,1,"0"*64,ctx);e2=publication(repo,m,blobs,2,e1["sha256"],ctx)
    good=select(before,after,g2,floor,b["sha256"],a,b,e1,e2,blobs);flags(good)
    cases=[]
    def refused(name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    refused("old_generation",lambda:select(before,after,g2,floor,a["sha256"],a,b,e1,e2,blobs),"HOLD:stale_publication")
    refused("remote_missing",lambda:select(None,after,g2,floor,b["sha256"],a,b,e1,e2,blobs),"HOLD:remote_observation_missing")
    refused("remote_changed_during_read",lambda:select(g1,g2,g2,floor,b["sha256"],a,b,e1,e2,blobs),"HOLD:remote_ref_changed")
    refused("cached_ref_not_current",lambda:select(g2,g2,g1,floor,b["sha256"],a,b,e1,e2,blobs),"HOLD:remote_ref_changed")
    refused("old_publication_floor",lambda:select(before,after,g2,a["sha256"],b["sha256"],a,b,e1,e2,blobs),"HOLD:publication_floor")
    # Recomputed hashes do not substitute for fixed source and exact lineage.
    bad=copy.deepcopy(b);bad["previous"]="0"*64;bad["sha256"]=pin({k:v for k,v in bad.items() if k!="sha256"})
    refused("foreign_predecessor",lambda:select(before,after,g2,bad["sha256"],bad["sha256"],a,bad,e1,e2,blobs),"HOLD:generation_two_binding")
    bad=copy.deepcopy(b);bad["modes"]["normal"]=copy.deepcopy(b["modes"]["optimized"]);bad["sha256"]=pin({k:v for k,v in bad.items() if k!="sha256"})
    refused("foreign_mode",lambda:select(before,after,g2,bad["sha256"],bad["sha256"],a,bad,e1,e2,blobs),"HOLD:generation_two_binding")
    bad=copy.deepcopy(a);bad["custody"]["archive_sha256"]="0"*64;bad["sha256"]=pin({k:v for k,v in bad.items() if k!="sha256"})
    refused("custody_substitution",lambda:select(before,after,g2,floor,b["sha256"],bad,b,e1,e2,blobs),"HOLD:generation_one_binding")
    refused("stale_head_as_final",lambda:commit_binding(repo,source,g1,g1),"commit_domain")
    # A provider that rolls back both its ref and the retained floor is beyond this contract.
    need(len(cases)==9,"case_count")
    put(out/"r45-result.json",dict(status="R45_R1_CHECKPOINT_PUBLICATION_SANDBOX_PASS",independent_runner_certified=False,
        producer_runner=producer_runner,producer_boot=producer_boot,consumer_runner=os.environ["RUNNER_NAME"],consumer_boot=boot(),
        source_commit=source,publication_path=path,generation_one_commit=g1,generation_two_commit=g2,
        observed_remote_before=before,observed_remote_after=after,publication_floor=floor,generations=[a,b],verification=good,
        parent_members_rehashed=7,published_generations=2,checkpoint_prefix_pairs=6,refusals=cases,
        actual_remote_ref_observations=True,actual_cross_runner_publication=True,rollback_and_outage_cases_fixture_only=True,
        fixed_archived_resource_invocation=True,**measured(start),**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="prepare":prepare(*map(Path,sys.argv[2:]))
    elif op=="consume":consume(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    else:raise SystemExit("unknown operation")
