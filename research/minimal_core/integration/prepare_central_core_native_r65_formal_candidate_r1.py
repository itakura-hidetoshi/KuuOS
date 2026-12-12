"""R64-R65 formal preparation R1: exact independently evaluated source review.
Retain historical failed variants and their observer/verifier dependencies.
Source-review candidate only; actual candidate-root reexecution remains mandatory.
No production activation, authority or universal performance claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast,hashlib,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path,PurePosixPath
PARENT="4a3b3c6f79f358c4f82e618a3d6af1c54e9504d6"
PARENT_TREE="43842289feeba7f043f7d1e9abf0cee4e52a2ce0"
BASE="071957504b510c9e92544f9b7f08d1f2c5f2b318"
BASE_TREE="ddfcd09f741e299d4731ccebd99e3e08dad03e76"
FIXED_MAIN="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
FIXED_TREE="eb12826b3ea259e30d17fd4135be8b514cb11166"
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json"
OLD_MANIFESTS={
"docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json":("b7a58912858de5defc2ea70c95abb360ed9d39d0",95),
"docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json":("fc693c912d165c9b6f142afbf4dd59eea7dca331",72),
"docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json":("84a9e4fc6f698887747a588270c00fc7e2b7385c",9),
}
SOURCES={
"r64_live_stale_request_rejection.py":("5b0f3a3d7725a45ea3b67743595f1f2ca6c5edcc","certified_scoped_replay"),
"r64_live_stale_request_rejection_independent.py":("fed17406b94d10b8f67648fc94f10431caa1e92d","certified_independent_verifier"),
"r65_bounded_whole_cycle_native.py":("8634a9358594b67a0ada3282d3cb93190cf57bbc","retained_failed_historical_variant"),
"r65_bounded_whole_cycle_native_r2.py":("cf7641f9a12b6aa7e7a417dff5f99b018c0f5717","retained_observer_and_final_verifier_from_failed_cycle"),
"r65_bounded_whole_cycle_native_r3.py":("6d02f84899f46bc2704bc6fa41c02b0d3763b113","retained_fault_verifier_from_failed_cycle"),
"r65_bounded_whole_cycle_native_r4.py":("1d6276682d32aa52fcf377976f68bb2c56c17609","retained_failed_historical_variant"),
"r65_bounded_whole_cycle_native_r5.py":("dbd61e02698245256a1735f442cd3665155c24a4","retained_failed_historical_variant"),
"r65_bounded_whole_cycle_native_r6.py":("bb303d47f3c80d37e4bef189d1d7df483e088b41","certified_bounded_cycle_replay"),
"r65_bounded_whole_cycle_native_r6_independent.py":("5480fcb289a031fe3743b397355dc3eda96dcb85","certified_independent_verifier"),
}
CERTS=[
("R64","central-core-native-r21-r64-r1-independent-48909665469-1","88c78612e09cc0ee59ee4c3cd967231e4b484275","9a52f6dc628d1488e94216ceeb3964cb4222121f","735095b5f63a324c9bab633baab9fa001e81d5498fbdd5453e98dac07cd6ddc4",652,"e32e91eb6b03c0a30ab531c69b0a83aa66ba6a80","48909665469","R64_R1_LIVE_STALE_REQUEST_REJECTION_INDEPENDENT_PASS"),
("R65-Sandbox","central-core-native-r21-r65-r6-48931342304-1","1c805f1cd1d5aab912b3726d6177de241fb94c73","852e1a2b2639bdf7375a931bf24267e1a8c895dd","a703a58b0b21d3a698f9ec8b4d1d6f72f34ae6ff120897384b0a34f9cfbd4236",691,"29f25121b8ec7dff9b7b8d5768a26a58075ed43d","48931342304","R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS"),
("R65","central-core-native-r21-r65-r6-independent-48932802407-1",PARENT,"1f108ad3dfafb32e5a0c881e1780f52ed3c1c350","61a60205a276016d0b97049a8179b2dcf92e3e425c53109e78a4c9754a7ddddf",694,"4255760b0d699e47d170ed8339d4a04a2ef9c3fc","48932802407","R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_INDEPENDENT_PASS"),
]
RECEIPT_SHA={"R64":"1204c151a9d4bc302805e38b0d9a21d6bf2c333d04cd4eacad0171d317c48421","R65-Sandbox":"93357473f38ba04c549cf7b169104d46c06fe33827cac986a31aaf14648e02c3","R65":"7861dfeee1a7923afbe33c2b8a7e975fabe8448a4faca9fe11067531f99e2207"}
EVIDENCE_TREES={"R64":"d347935f60eb466c45de5d165feef97974de18cf","R65-Sandbox":"2c818ba11abec6aede9c5455403d0ca3b94100fb","R65":"6ab1db8f80269f57ea322e1076eea895077a5df2"}
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,v):
    with (out/n).open("xb") as f:f.write(raw(v))
def git(repo,*a,env=None,data=None):return subprocess.check_output(["git","-C",str(repo),*a],env=env,input=data)
def rev(repo,r):return git(repo,"rev-parse",r).decode().strip()
def at(repo,r,n):return git(repo,"show",r+":"+n)
def entries(repo,ref):
    ans={}
    for row in git(repo,"ls-tree","-r","-z",ref).split(b"\0"):
        if row:
            meta,n=row.split(b"\t",1);ans[n.decode()]=tuple(meta.decode().split())
    return ans
def safe(n):
    p=PurePosixPath(n);return n not in ("",".") and not p.is_absolute() and ".." not in p.parts and p.as_posix()==n
def archives(repo,paths,out):
    reports={}
    for (name,dirname,ref,rb,zd,count,tested,run,status),zp in zip(CERTS,paths,strict=True):
        p=E+dirname+"/";receipt=at(repo,ref,p+"receipt.json");r=json.loads(receipt)
        need(blob(receipt)==rb and (repo/p/"receipt.json").read_bytes()==receipt and sha(zp.read_bytes())==zd,"archive_binding:"+name)
        need(r["status"]==status and r["tested_head"]==tested and r["run_id"]==run and r["independent_runner_certified"] is (name!="R65-Sandbox") and r["authority"] is False and r["execution_permission"] is False and r["production_activation"] is False,"certificate_scope:"+name)
        need(sha(receipt)==RECEIPT_SHA[name] and rev(repo,ref+":"+p.rstrip("/"))==EVIDENCE_TREES[name],"exact_receipt_tree:"+name)
        if name.startswith("R65"):
            need(r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["old_completion_receipts"]==0 and r["prior_failure_members"]==1088 and r["universal_runner_feasibility"] is False,"cycle_scope:"+name)
            need((r["whole_cycle_cpu_limit_usec"],r["whole_cycle_wall_limit_ns"],r["whole_cycle_supervisor_limit_usec"],r["whole_cycle_service_limit_usec"])==(180000000,240000000000,5000000,10000000),"cycle_limits:"+name)
            for row in r["mode_stats"].values():
                need(0<row["cycle_cpu_usec"]<=180000000 and 0<row["cycle_elapsed_ns"]<=240000000000 and 0<row["combined_supervisor_cpu_usec"]<=5000000 and 0<row["combined_service_cpu_usec"]<=10000000,"cycle_budget:"+name)
        if name=="R65":
            need(r["fixed_R6_source_blob"]==SOURCES["r65_bounded_whole_cycle_native_r6.py"][0] and r["fixed_R6_tested_head"]==CERTS[1][6] and r["prior_boot"]!=r["independent_boot"] and r["prior_runner"]!=r["runner"] and r["sandbox_projection_exact"] is True,"independent_identity")
        with zipfile.ZipFile(zp) as z:
            ns=[x.filename for x in z.infolist() if not x.is_dir()]
            need(len(ns)==len(set(ns))==count and set(ns)==set(r["files"]) and z.testzip() is None,"archive_domain:"+name)
            for n in ns:
                need(safe(n),"archive_path");b=z.read(n)
                need(sha(b)==r["files"][n] and b==(repo/p/n).read_bytes() and b==at(repo,ref,p+n),"archive_member:"+name+":"+n)
        reports[name]=dict(evidence_commit=ref,tested_head=tested,run_id=run,receipt_blob=rb,receipt_sha256=sha(receipt),zip_sha256=zd,members=count,status=status)
    put(out,"independent-archives.json",reports);return reports
def tree(repo,base,adds):
    with tempfile.TemporaryDirectory() as t:
        env={**os.environ,"GIT_INDEX_FILE":str(Path(t)/"index")}
        git(repo,"read-tree",base,env=env)
        for n,oid in sorted(adds.items()):git(repo,"update-index","--add","--cacheinfo","100644,"+oid+","+n,env=env)
        return git(repo,"write-tree",env=env).decode().strip()
def retained(repo,ref):
    es=entries(repo,ref);counts={}
    for path,(oid,count) in OLD_MANIFESTS.items():
        b=at(repo,ref,path);m=json.loads(b)
        need(blob(b)==oid and len(m["source_members"])==count,"retained_manifest:"+path)
        for n,v in m["source_members"].items():
            need(es[n]==(v["mode"],"blob",v["git_blob"]) and sha(at(repo,ref,n))==v["sha256"],"retained_source:"+n)
        counts[path]=count
    return counts
def probe(root,path,mode):
    code="""import importlib.util,json,sys
from pathlib import Path
p=Path(sys.argv[1])
spec=importlib.util.spec_from_file_location('r63_formal_import_probe',p)
m=importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
print(json.dumps({'symbols':sorted(n for n in vars(m) if not n.startswith('__')),'optimized':bool(sys.flags.optimize)}))
"""
    env={"PATH":"/usr/bin:/bin","LANG":"C.UTF-8"}
    args=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])+["-c",code,str(root/path)]
    v=json.loads(subprocess.check_output(args,cwd=root,env=env,timeout=25))
    need(v["optimized"]==(mode=="optimized"),"probe_mode");return v["symbols"]
def prepare(repo,candidate,out,*zips):
    need(len(zips)==3 and rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,BASE+"^{tree}")==BASE_TREE and rev(repo,FIXED_MAIN+"^{tree}")==FIXED_TREE,"input_identity")
    need(set(git(repo,"diff","--no-renames","--name-status",FIXED_MAIN,BASE).decode().splitlines())=={"A\tformal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean","A\tformal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean"},"base_drift")
    for n in ("runtime","research",".github"):
        need(rev(repo,FIXED_MAIN+":"+n)==rev(repo,BASE+":"+n),"native_subtree:"+n)
    prior=archives(repo,zips,out)
    old=entries(repo,BASE);frozen=entries(repo,PARENT);members={};adds={}
    for n,(oid,role) in sorted(SOURCES.items()):
        p=D+n;b=at(repo,PARENT,p)
        need(p not in old and frozen[p]==("100644","blob",oid) and blob(b)==oid and (repo/p).read_bytes()==b,"source_identity:"+p)
        for o in (0,2):compile(b,p,"exec",optimize=o)
        syntax=ast.parse(b,filename=p)
        members[p]=dict(mode="100644",git_blob=oid,sha256=sha(b),role=role,activation=False,stage=int(n[1:3]),top_level_statements=len(syntax.body))
        adds[p]=oid
    counts=retained(repo,BASE)
    need(sum(counts.values())==176,"retained_domain")
    need(MANIFEST not in old and len(members)==9 and sum(v["role"].startswith("retained_") for v in members.values())==5,"candidate_domain")
    preview=tree(repo,BASE,adds)
    m=dict(schema="kuuos-central-core-native-r64-r65-scoped-source-review-candidate-v1",scope="SCOPED_NATIVE_RESEARCH_SOURCE_REVIEW_ONLY",base=BASE,base_tree=BASE_TREE,source_evidence_head=PARENT,certified_execution_main=FIXED_MAIN,certified_execution_tree=FIXED_TREE,preview_tree=preview,source_members=members,retained_prior_source_members=counts,independent_certificates={k:v for k,v in prior.items() if k!="R65-Sandbox"},sandbox_certificate=prior["R65-Sandbox"],whole_cycle_cpu_limit_usec=180000000,whole_cycle_wall_limit_ns=240000000000,whole_cycle_supervisor_limit_usec=5000000,whole_cycle_service_limit_usec=10000000,historical_variants_not_new_entrypoints=True,historical_evidence_not_committed=True,actual_candidate_live_reexecution_required=True,full_live_dependency_closure_certified=False,**FLAGS)
    mb=raw(m);moid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip();need(moid==blob(mb),"manifest_blob")
    ct=tree(repo,BASE,{**adds,MANIFEST:moid})
    diff=git(repo,"diff","--no-renames","--name-status",BASE,ct).decode().splitlines()
    need(set(diff)=={"A\t"+p for p in (*adds,MANIFEST)} and len(diff)==10,"candidate_append_only")
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-12T00:00:00Z","GIT_COMMITTER_DATE":"2026-12-12T00:00:00Z"}
    c=git(repo,"commit-tree",ct,"-p",BASE,"-m","R64-R65 fixed formal source-review candidate",env=env).decode().strip()
    git(repo,"worktree","add","--detach",str(candidate),c)
    need(rev(candidate,"HEAD^{tree}")==ct and not git(candidate,"diff","--name-only","HEAD","--"),"candidate_checkout")
    for p,v in members.items():need(blob((candidate/p).read_bytes())==v["git_blob"] and sha((candidate/p).read_bytes())==v["sha256"],"candidate_member:"+p)
    need((candidate/MANIFEST).read_bytes()==mb and retained(candidate,"HEAD")==counts,"candidate_retained")
    imports={}
    for mode in ("normal","optimized"):
        imports[mode]={p:probe(candidate,p,mode) for p in sorted(members)}
    need(imports["normal"]==imports["optimized"],"import_projection")
    need(rev(candidate,"HEAD^{tree}")==ct and not git(candidate,"diff","--name-only","HEAD","--") and not git(candidate,"ls-files","--others","--exclude-standard"),"candidate_mutation")
    put(out,"candidate-manifest.json",m);put(out,"import-projection.json",imports)
    result=dict(status="R65_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS",base=BASE,base_tree=BASE_TREE,candidate_commit=c,candidate_tree=ct,candidate_manifest_blob=moid,candidate_manifest_sha256=sha(mb),source_additions=9,manifest_additions=1,replacements=0,deletions=0,retained_prior_source_members=counts,independent_archive_members=sum(v["members"] for k,v in prior.items() if k!="R65-Sandbox"),sandbox_archive_members=prior["R65-Sandbox"]["members"],total_audited_archive_members=sum(v["members"] for v in prior.values()),normal_import_probes=9,optimized_import_probes=9,normal_optimized_import_projection_exact=True,failed_historical_variants_retained=5,source_review_certified=True,candidate_live_reexecution_certified=False,governance_certified=False,formal_candidate_ready_for_governance_review=False,**FLAGS)
    put(out,"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    prepare(*(Path(x).resolve() for x in sys.argv[1:]))
