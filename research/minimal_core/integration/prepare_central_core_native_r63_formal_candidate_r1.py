"""R61-R63 formal candidate R1: exact source and historical evidence review.
This is a source-review candidate, not candidate live execution or Governance.
Retain failed variants as historical counterevidence only; no production activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast,hashlib,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path,PurePosixPath
PARENT="a33c90ef43e718036f6734eaab7c1c336b3d37fc"
PARENT_TREE="f2bbe06668c095ea8ec4c6f0d47adcfd88a04a32"
BASE="1ed442fbe647f3b99f1e81e2ded643d5a92f710e"
BASE_TREE="620c7e78b0e7650a23121411b39b963593bc7934"
FIXED_MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
FIXED_TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json"
OLD_MANIFESTS={"docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json":("b7a58912858de5defc2ea70c95abb360ed9d39d0",95),"docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json":("fc693c912d165c9b6f142afbf4dd59eea7dca331",72)}
SOURCES={
"r61_crash_bound_execution_recovery.py":("312cef070a2c7c08b77af73bd1d6ecc6bb71b775","certified_recovery_core"),
"r61_crash_bound_execution_recovery_sandbox.py":("48cfab7b49681afe650a02bdd413a4f191497c59","certified_sandbox_verifier"),
"r61_crash_bound_execution_recovery_independent.py":("3115a1e49fe2c674581ac87de5a89671e781e976","certified_independent_verifier"),
"r62_live_native_service_crash_reentry.py":("e95755dae61310b06cac21a38a28ac1e6fbede73","retained_failed_historical_variant"),
"r62_live_native_service_crash_reentry_r2.py":("b4b0bacfc27fe0ee54ff2d6ace7b66ad0d1ca024","certified_sandbox_verifier"),
"r62_live_native_service_crash_reentry_independent.py":("cfa1555b5237be26481845662cf686f54a658a47","certified_independent_verifier"),
"r63_fresh_native_invocation_after_crash.py":("75b7fddd1f960db6b9f8fcf1306b43adfee861cd","retained_failed_historical_variant"),
"r63_fresh_native_invocation_after_crash_r2.py":("306cc0cd28934610cff9faed01e11d23fb5c0a49","certified_sandbox_verifier"),
"r63_fresh_native_invocation_after_crash_independent.py":("7539a8c899500b94be9cd65781b3c3a3958c6f73","certified_independent_verifier"),
}
CERTS=[
("R61","central-core-native-r21-r61-r1-independent-48881817111-1","00c94bc22fa94035eacc7056c5056836722f5492","459535d50ec8bbc5391271f9b27883e16db51f91","c83f5d3fc738cddf3d0a57e233e17b035531c8a6c3f5b88d309d43f40a9c2aed",11,"563e93999efa531e3e375636d7dee93559ee03b9","48881817111","R61_R1_CRASH_BOUND_EXECUTION_RECOVERY_INDEPENDENT_PASS"),
("R62","central-core-native-r21-r62-r2-independent-48888192308-1","4036cb7b077e1a8903df12630f8a640ae4bc2044","48164c82f8ea7c36bd8c36bc3ba9e88159bc5b3d","4de19935dbc22d5ea2fac857b468bb38ec79bd520f7b89fc156aabb7ed461f97",291,"a69d5c42a59aec1c63787396605481f1bf78d378","48888192308","R62_R2_LIVE_NATIVE_SERVICE_CRASH_REENTRY_INDEPENDENT_PASS"),
("R63","central-core-native-r21-r63-r2-independent-48897846196-1",PARENT,"3565b389380c89290a621c6482b2c951f08e54df","d73cc824035ab9408cda3e9c8985cda447147123fdafa9f0c7900031ff931f5b",638,"8490bda5a8bdb63ece3aa658c3ebdb6fa90d78ea","48897846196","R63_R2_FRESH_NATIVE_INVOCATION_AFTER_CRASH_INDEPENDENT_PASS"),
]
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
        need(r["status"]==status and r["tested_head"]==tested and r["run_id"]==run and r["independent_runner_certified"] is True and r["authority"] is False and r["execution_permission"] is False,"certificate_scope:"+name)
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
    need(git(repo,"diff","--no-renames","--name-status",FIXED_MAIN,BASE).decode().splitlines()==["A\tformal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean"],"base_drift")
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
    need(MANIFEST not in old and len(members)==9 and sum(v["role"]=="retained_failed_historical_variant" for v in members.values())==2,"candidate_domain")
    preview=tree(repo,BASE,adds)
    m=dict(schema="kuuos-central-core-native-r61-r63-scoped-source-review-candidate-v1",scope="SCOPED_NATIVE_RESEARCH_SOURCE_REVIEW_ONLY",base=BASE,base_tree=BASE_TREE,source_evidence_head=PARENT,certified_execution_main=FIXED_MAIN,certified_execution_tree=FIXED_TREE,preview_tree=preview,source_members=members,retained_prior_source_members=counts,independent_certificates=prior,historical_variants_not_new_entrypoints=True,historical_evidence_not_committed=True,actual_candidate_live_reexecution_required=True,full_live_dependency_closure_certified=False,**FLAGS)
    mb=raw(m);moid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip();need(moid==blob(mb),"manifest_blob")
    ct=tree(repo,BASE,{**adds,MANIFEST:moid})
    diff=git(repo,"diff","--no-renames","--name-status",BASE,ct).decode().splitlines()
    need(set(diff)=={"A\t"+p for p in (*adds,MANIFEST)} and len(diff)==10,"candidate_append_only")
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example","GIT_AUTHOR_DATE":"2026-12-12T00:00:00Z","GIT_COMMITTER_DATE":"2026-12-12T00:00:00Z"}
    c=git(repo,"commit-tree",ct,"-p",BASE,"-m","R61-R63 fixed formal source-review candidate",env=env).decode().strip()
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
    result=dict(status="R63_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS",base=BASE,base_tree=BASE_TREE,candidate_commit=c,candidate_tree=ct,candidate_manifest_blob=moid,candidate_manifest_sha256=sha(mb),source_additions=9,manifest_additions=1,replacements=0,deletions=0,retained_prior_source_members=counts,independent_archive_members=sum(x["members"] for x in prior.values()),normal_import_probes=9,optimized_import_probes=9,normal_optimized_import_projection_exact=True,failed_historical_variants_retained=2,source_review_certified=True,candidate_live_reexecution_certified=False,governance_certified=False,formal_candidate_ready_for_governance_review=False,**FLAGS)
    put(out,"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    prepare(*(Path(x).resolve() for x in sys.argv[1:]))
