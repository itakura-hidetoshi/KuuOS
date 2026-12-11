"""R60 formal preparation R3: exact current-main candidate live reexecution.
The historical R36 root is a separate reference only; live code and native root
are the main-derived candidate. Preserved upstream observations retain their
historical identifiers. No production activation or general execution authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,re,shutil,subprocess,sys,tempfile,zipfile
from pathlib import Path,PurePosixPath
PARENT="cbc75bba59c7b3049e7e412740065c3981497868"
PARENT_TREE="ce3f67ffd0696353f3e1c7a2bc9c38b0edba034f"
BASE="f141bb38e71c0025fdd145048251cf24bd237af8"
BASE_TREE="dd27b6ee511014a3995858259c556b5ec6c98c2a"
TREE="91a07568f63fac3da68339d314f790d27148b368"
FROZEN="9abb0d67dcff72b5ca783f5d3597438236bd8a7f"
HIST="dae017a705a8edb3587db5dca916a91a24714855"
HIST_TREE="00f1bd628817bf0e9cd4f7b42b67eb6f29915dc2"
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
R2=E+"central-core-native-r60-formal-preparation-r2-48804337447-1/"
R60=E+"central-core-native-r21-r60-r1-independent-48799901495-1/"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json"
R36_MANIFEST="docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json"
ENTRY=D+"r60_scoped_native_read_execution.py"
R2_ZIP="dbe5f964f09b12f211f16f284f93c7fb73d5063fb7053eeb6035d1af5c9b298e"
R60_ZIP="5f93447b996e2451fd8700f0152647099bae952ee7879a148c942e585a60fcfd"
def need(ok,why):
    if not ok:raise ValueError(why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,v):
    with (out/n).open("xb") as f:f.write(raw(v))
def git(repo,*a,env=None,data=None):return subprocess.check_output(["git","-C",str(repo),*a],env=env,input=data)
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def safe(n):
    p=PurePosixPath(n)
    return n not in ("",".") and not p.is_absolute() and ".." not in p.parts and p.as_posix()==n
def entries(repo,ref,paths=()):
    ans={}
    for item in git(repo,"ls-tree","-r","-z",ref,"--",*paths).split(b"\0"):
        if item:
            a,n=item.split(b"\t",1);ans[n.decode()]=tuple(a.decode().split())
    return ans
def data_at(repo,ref,n):return git(repo,"show",ref+":"+n)
def archive_audit(repo,archive,path,ref,rblob,zdigest,count):
    b=(repo/path/"receipt.json").read_bytes()
    need(blob(b)==rblob and b==data_at(repo,ref,path+"receipt.json"),"receipt_pin:"+path)
    r=json.loads(b)
    need(sha(archive.read_bytes())==zdigest,"archive_digest:"+path)
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and set(ns)==set(r["files"]) and z.testzip() is None,"archive_domain:"+path)
        for n in ns:
            v=z.read(n)
            need(safe(n) and sha(v)==r["files"][n] and v==(repo/path/n).read_bytes(),"archive_member:"+n)
    return r
def index_tree(repo,adds):
    with tempfile.TemporaryDirectory() as t:
        env={**os.environ,"GIT_INDEX_FILE":str(Path(t)/"index")}
        git(repo,"read-tree",BASE,env=env)
        for n,m,o in sorted(adds):git(repo,"update-index","--add","--cacheinfo",m+","+o+","+n,env=env)
        return git(repo,"write-tree",env=env).decode().strip()
def exact_additions(repo,tree,names):
    a=git(repo,"diff-tree","--no-commit-id","--name-status","-r","-z",BASE,tree).split(b"\0")
    need(a[-1]==b"" and len(a[:-1])==2*len(names) and set(zip(a[0:-1:2],a[1:-1:2]))=={(b"A",n.encode()) for n in names},"candidate_delta")
def file_bytes(p):return os.fsencode(os.readlink(p)) if p.is_symlink() else p.read_bytes()
def install(root,n,b,mode="100644"):
    need(safe(n),"unsafe_fixture_path")
    p=root/n
    need(not p.is_symlink() and (not p.exists() or p.is_file()),"fixture_type:"+n)
    if p.exists():need(p.read_bytes()==b,"fixture_collision:"+n)
    else:
        p.parent.mkdir(parents=True,exist_ok=True)
        with p.open("xb") as f:f.write(b)
        p.chmod(0o555 if mode=="100755" else 0o444)
def check_tree(root,m,known):
    need(rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"candidate_tracked_mutation")
    for n,v in m["source_members"].items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"candidate_source:"+n)
    r36=read(root/R36_MANIFEST)
    need(blob((root/R36_MANIFEST).read_bytes())=="b7a58912858de5defc2ea70c95abb360ed9d39d0" and len(r36["source_members"])==95,"R36_manifest")
    for n,v in r36["source_members"].items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"retained_R36_source:"+n)
    for n,v in known.items():
        b=file_bytes(root/n);need(blob(b)==v["git_blob"] and sha(b)==v["sha256"],"R2_observed_import_source:"+n)
    return {"candidate_sources":len(m["source_members"]),"retained_R36_sources":95,"R2_observed_import_sources":len(known)}
def inventory(root,paths):
    out={}
    for p in paths:
        d=root/p
        if d.is_file() or d.is_symlink():files=[d]
        else:files=[x for x in d.rglob("*") if x.is_file() or x.is_symlink()]
        for f in files:out[f.relative_to(root).as_posix()]=sha(file_bytes(f))
    return out
def prepare(repo,historical,candidate,out,r2zip,r60zip):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,BASE+"^{tree}")==BASE_TREE,"R3_input_identity")
    need(rev(historical,"HEAD")==HIST and rev(historical,"HEAD^{tree}")==HIST_TREE,"historical_reference_identity")
    r2=archive_audit(repo,r2zip,R2,PARENT,"e53b0a5983822ed05dffe29e9f91123242dd2552",R2_ZIP,8)
    need(r2["status"]=="R60_FORMAL_PREPARATION_R2_SOURCE_CLOSURE_REVIEW_PASS" and r2["candidate_tree"]==TREE and r2["base"]==BASE and r2["candidate_additions"]==73 and r2["normal_import_probes"]==r2["optimized_import_probes"]==72 and r2["normal_optimized_import_projection_exact"] is True and r2["execution_permission"] is False,"R2_receipt_scope")
    prior=archive_audit(repo,r60zip,R60,FROZEN,"62aff6844162da5703b3c3b44576e410616a46cd",R60_ZIP,400)
    need(prior["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_INDEPENDENT_PASS" and prior["tested_head"]=="e05e39a7d2e8a240a4a4507f34909f0c4f401356" and prior["actual_read_operations"]==2 and prior["authority"] is False and prior["execution_permission"] is False,"R60_prior_scope")
    need(os.environ["RUNNER_NAME"]!=prior["runner"] and Path("/proc/sys/kernel/random/boot_id").read_text().strip()!=prior["independent_boot"],"R3_runner_distinct")
    mb=(repo/R2/"candidate-manifest.json").read_bytes()
    need(blob(mb)==r2["candidate_manifest_blob"]=="fc693c912d165c9b6f142afbf4dd59eea7dca331" and sha(mb)==r2["candidate_manifest_sha256"],"manifest_pin")
    m=json.loads(mb);need(len(m["source_members"])==72 and m["authority"] is False and m["execution_permission"] is False,"manifest_scope")
    f=entries(repo,FROZEN,[D]);main=entries(repo,BASE);adds=[]
    for n,v in m["source_members"].items():
        need(n not in main and f[n]==(v["mode"],"blob",v["git_blob"]) and blob((repo/n).read_bytes())==v["git_blob"] and sha((repo/n).read_bytes())==v["sha256"],"candidate_member:"+n)
        adds.append((n,v["mode"],v["git_blob"]))
    moid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()
    need(moid==blob(mb) and MANIFEST not in main,"manifest_blob")
    t=index_tree(repo,adds+[(MANIFEST,"100644",moid)])
    need(t==TREE,"R2_candidate_tree")
    exact_additions(repo,t,set(m["source_members"])|{MANIFEST})
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-11T14:38:16Z","GIT_COMMITTER_DATE":"2026-12-11T14:38:16Z"}
    c=git(repo,"commit-tree",t,"-p",BASE,"-m","R60 exact R2 candidate for live validation",env=env).decode().strip()
    git(repo,"worktree","add","--detach",str(candidate),c)
    inp=read(out/"inputs.json")
    need(inp["main"]==HIST and inp["main_tree"]==HIST_TREE and inp["source_members"]==95,"historical_inputs")
    fixture_rows={**m["verification_fixture_sources"],**m["historical_data_images"]}
    need(set(fixture_rows)==set(inp["fixture_members"]) and len(fixture_rows)==8,"fixture_domain")
    for n,v in fixture_rows.items():
        b=(historical/n).read_bytes()
        need(blob(b)==v["git_blob"] and sha(b)==v["sha256"]==inp["fixture_members"][n],"historical_fixture:"+n)
        need(n not in entries(repo,TREE,[n]),"fixture_tracked_collision:"+n)
        install(candidate,n,b)
    for group,key in (("research/minimal_core/evidence","staged_evidence"),("research/minimal_core/memoryos/data","staged_memory")):
        for n,digest in inp[key].items():
            rel=group+"/"+n;b=(historical/rel).read_bytes()
            need(sha(b)==digest,"historical_data:"+rel)
            install(candidate,rel,b)
    # Stage only exact R37--R60 retained evidence directories from frozen research.
    # These bytes are verification inputs outside the candidate Git tree.
    later={}
    for n,(mode,typ,oid) in entries(repo,FROZEN,[E.rstrip("/")]).items():
        dirname=n[len(E):].split("/",1)[0]
        if not re.search(r"(?:^|[-_])r(?:3[7-9]|[45][0-9]|60)(?:[-_]|$)",dirname):continue
        need(typ=="blob" and mode in ("100644","100755") and not (repo/n).is_symlink(),"later_evidence_type:"+n)
        b=(repo/n).read_bytes()
        need(blob(b)==oid,"later_evidence_blob:"+n)
        install(candidate,n,b,mode);later[n]=sha(b)
    need(len(later)>=3649 and R60+"receipt.json" in later,"later_evidence_domain")
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    need(len(known)==206,"R2_import_domain")
    counts=check_tree(candidate,m,known)
    paths=["research/minimal_core/evidence","research/minimal_core/memoryos/data",*fixture_rows]
    staged=inventory(candidate,paths)
    need(all(staged[n]==v for n,v in later.items()),"later_evidence_staging")
    put(out,"r3-staged-verification-inputs.json",{"files":staged,"later_evidence_count":len(later),"historical_fixture_count":8,"outside_candidate_tree":True})
    put(out,"r3-candidate-binding.json",{"candidate_commit":c,"candidate_tree":t,"base":BASE,"research_verification_head":os.environ["GITHUB_SHA"],"historical_reference_commit":HIST,"historical_reference_tree":HIST_TREE,"candidate_root":str(candidate.resolve()),"historical_reference_root":str(historical.resolve()),"source_counts":counts,"entrypoint":ENTRY,"entrypoint_git_blob":m["source_members"][ENTRY]["git_blob"],"R2_archive_members":8,"R60_independent_archive_members":400,"previous_independent_boot":prior["independent_boot"],"previous_independent_runner":prior["runner"],"scope":"candidate live reexecution with pinned test-only inputs","authority":False,"execution_permission":False})
    print("R3 exact candidate",c,t,"staged verification files",len(staged),flush=True)
def boundary(repo,candidate,out,label):
    bind=read(out/"r3-candidate-binding.json");m=read(candidate/MANIFEST)
    need(rev(candidate,"HEAD")==bind["candidate_commit"] and str(candidate.resolve())==bind["candidate_root"],"candidate_identity:"+label)
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    counts=check_tree(candidate,m,known)
    need(counts==bind["source_counts"],"candidate_counts:"+label)
    put(out,"r3-candidate-boundary-"+label+".json",{"label":label,"candidate_commit":rev(candidate,"HEAD"),"candidate_tree":rev(candidate,"HEAD^{tree}"),"entrypoint":str((candidate/ENTRY).resolve()),"native_root":str(candidate.resolve()),"code_repository":str(candidate.resolve()),"verification_head":os.environ["GITHUB_SHA"],"counts":counts,"authority":False,"execution_permission":False})
def finish(repo,historical,candidate,out):
    bind=read(out/"r3-candidate-binding.json");m=read(candidate/MANIFEST)
    known=read(repo/R2/"import-closure.json")["normal"]["loaded"]
    check_tree(candidate,m,known)
    need(rev(candidate,"HEAD")==bind["candidate_commit"] and rev(historical,"HEAD")==HIST,"root_identity")
    fixture_rows={**m["verification_fixture_sources"],**m["historical_data_images"]}
    staged=inventory(candidate,["research/minimal_core/evidence","research/minimal_core/memoryos/data",*fixture_rows])
    need(staged==read(out/"r3-staged-verification-inputs.json")["files"],"candidate_verification_input_mutation")
    for n in ("normal-before","normal-after","optimized-before","optimized-after"):
        v=read(out/("r3-candidate-boundary-"+n+".json"))
        need(v["candidate_commit"]==bind["candidate_commit"] and v["candidate_tree"]==TREE and v["code_repository"]==v["native_root"]==bind["candidate_root"] and v["verification_head"]==os.environ["GITHUB_SHA"],"live_candidate_boundary:"+n)
    prior=read(repo/R60/"receipt.json")
    fresh=read(out/"r60-independent-result.json")
    need(fresh["status"]=="R60_R1_SCOPED_NATIVE_READ_EXECUTION_INDEPENDENT_PASS" and fresh["independent_runner_certified"] is True and fresh["independent_boot"]!=prior["independent_boot"] and fresh["independent_runner"]!=prior["runner"],"fresh_execution")
    for k in ("semantic","prior_protocol_refusals","additional_fixture_refusals"):
        need(fresh["independent_audit"][k]==prior["independent_audit"][k],"independent_projection:"+k)
    need(fresh["actual_read_operations"]==fresh["completed_receipts"]==fresh["worker_post_reobservations"]==2 and fresh["actual_protocol_refusals"]==16 and fresh["additional_fixture_refusals"]==20,"live_counts")
    for mode in ("normal","optimized"):
        s=fresh["mode_stats"][mode];o=prior["mode_stats"][mode]
        cp=(out/("r57-service-"+mode)/"checkpoint.jsonl").read_bytes()
        need(s["result"]["bytes"]==10834 and sha(cp[:10834])==s["result"]["sha256"] and s["execution_journal_sha256"]!=o["execution_journal_sha256"] and s["scope"]["boot_id"]!=o["scope"]["boot_id"] and 0<s["total_cpu_usec"]<=180000000,"live_operation:"+mode)
    for k in ("authority","execution_permission","production_activation","global_exactly_once_proved","crash_recovery_qualification_certified"):need(fresh[k] is False,"nonpromotion:"+k)
    result={"status":"R60_FORMAL_PREPARATION_R3_CANDIDATE_LIVE_REEXECUTION_PASS","base":BASE,"candidate_commit":bind["candidate_commit"],"candidate_tree":TREE,"candidate_manifest_sha256":sha((candidate/MANIFEST).read_bytes()),"verification_head":os.environ["GITHUB_SHA"],"actual_candidate_source_and_native_root":True,"historical_reference_only":True,"historical_R36_identity_not_reassigned":True,"verification_inputs_not_candidate_tree_members":True,"staged_verification_inputs":len(staged),"candidate_source_counts":bind["source_counts"],"actual_read_operations":2,"completed_receipts":2,"worker_post_reobservations":2,"actual_protocol_refusals":16,"additional_fixture_refusals":20,"fresh_boot":fresh["independent_boot"],"fresh_runner":fresh["independent_runner"],"prior_independent_semantics_exact":True,"mode_stats":fresh["mode_stats"],"candidate_live_reexecution_certified":True,"scope_limited_to_fixed_research_read_with_pinned_inputs":True,"formal_candidate_ready_for_governance_review":True,"governance_certified":False,"current_native_execution_eligibility":"HOLD","authority":False,"execution_permission":False,"production_activation":False}
    put(out,"r3-result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="prepare":prepare(*(Path(x).resolve() for x in sys.argv[2:]))
    elif sys.argv[1]=="boundary":boundary(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif sys.argv[1]=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
