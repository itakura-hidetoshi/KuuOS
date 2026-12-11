"""Central Core Native R37-R60 formal preparation R2.
Exact source-review closure, historical input separation and standalone import audit.
No production activation or live-operation certification by import success.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast, hashlib, importlib.util, json, os, re, runpy, subprocess, sys, sysconfig, tempfile, zipfile
from pathlib import Path, PurePosixPath
PARENT="e1a6ac13a5273b71311e392e7f7aad922af08eef"
PARENT_TREE="3bfb415db999e273c7dc8383f9ca4d39a62a33ea"
BASE="f141bb38e71c0025fdd145048251cf24bd237af8"
BASE_TREE="dd27b6ee511014a3995858259c556b5ec6c98c2a"
FROZEN="9abb0d67dcff72b5ca783f5d3597438236bd8a7f"
HIST="dae017a705a8edb3587db5dca916a91a24714855"
FIXTURE_HEAD="17e9f3d0cadb0de91bf51b6eae3eac7694b34ae9"
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
P=E+"central-core-native-r60-formal-preparation-r1-48802944084-1/"
R4=E+"reassembly-v9-r21-native-v022-r36-formal-preparation-r4/"
R36_MANIFEST="docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json"
MANIFEST="docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json"
ENTRY=D+"r60_scoped_native_read_execution.py"
AUDIT=D+"r60_scoped_native_read_execution_independent.py"
PREVIEW="13cb27d70753c03cbd2c0b7a5aab14fd92d1b7f9"
R1_ZIP="f2a5036c477d2b212227a2549424334bdb229ea0ac04c8b6583b6a99ffbb87e5"
HISTORICAL={
"r37_independent_r2_counterevidence.py","r37_r3_immutable_validation.py",
"r38_native_clock_independent.py","r39_native_condition_sandbox.py",
"r40_native_resource_policy_independent_r4.py","r40_native_resource_policy_sandbox.py",
"r40_native_resource_policy_sandbox_r2.py","r40_native_resource_policy_sandbox_r3.py",
"r49_qualification_checkpoint_sandbox.py","r58_bounded_native_research_contract.py",
}
def need(ok,reason):
    if not ok: raise ValueError(reason)
def sha(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(j): return (json.dumps(j,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p): return json.loads(p.read_bytes())
def put(out,n,x):
    with (out/n).open("xb") as f: f.write(raw(x))
def git(repo,*args,env=None,data=None):
    return subprocess.check_output(["git","-C",str(repo),*args],env=env,input=data)
def rev(repo,ref): return git(repo,"rev-parse",ref).decode().strip()
def entries(repo,ref,paths=()):
    ans={}
    for rec in git(repo,"ls-tree","-r","-z",ref,"--",*paths).split(b"\0"):
        if not rec: continue
        meta,n=rec.split(b"\t",1)
        ans[n.decode()]=tuple(meta.decode().split())
    return ans
def safe(n):
    p=PurePosixPath(n)
    return n not in ("",".") and not p.is_absolute() and ".." not in p.parts and p.as_posix()==n
def bytes_at(repo,ref,n): return git(repo,"show",ref+":"+n)
def verify_r1(repo,archive):
    rp=(repo/P/"receipt.json").read_bytes()
    need(blob(rp)=="b90ef16ef5998da0a3ecfc21dff6f375a6f0e829","R1_receipt_blob")
    r=json.loads(rp)
    need(r["status"]=="R60_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS" and r["tested_head"]=="60618aa50fb19acbdb3d0f851e9e4c8833bf903c" and r["run_id"]=="48802944084" and r["independent_stages"]==24 and r["evidence_files_rehashed"]==3649 and r["preview_additions"]==72 and r["unbound_sources"]==0 and r["base"]==BASE and r["preview_tree"]==PREVIEW and r["authority"] is False and r["execution_permission"] is False,"R1_scope")
    need(sha(archive.read_bytes())==R1_ZIP,"R1_archive")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==6 and set(ns)==set(r["files"]) and z.testzip() is None,"R1_members")
        for n in ns:
            b=z.read(n)
            need(safe(n) and sha(b)==r["files"][n] and b==(repo/P/n).read_bytes()==bytes_at(repo,PARENT,P+n),"R1_bytes:"+n)
    v=read(repo/P/"source-review-preview.json")
    need(v["preview_tree"]==PREVIEW and len(v["source_members"])==72 and v["excluded"]==[],"R1_preview")
    return r,v["source_members"]
def index_tree(repo,base,additions):
    with tempfile.TemporaryDirectory() as t:
        env={**os.environ,"GIT_INDEX_FILE":str(Path(t)/"index")}
        git(repo,"read-tree",base,env=env)
        for n,m,o in sorted(additions):
            git(repo,"update-index","--add","--cacheinfo",m+","+o+","+n,env=env)
        return git(repo,"write-tree",env=env).decode().strip()
def only_additions(repo,base,tree,names):
    d=git(repo,"diff-tree","--no-commit-id","--name-status","-r","-z",base,tree).split(b"\0")
    need(d[-1]==b"" and len(d[:-1])==2*len(names) and set(zip(d[0:-1:2],d[1:-1:2]))=={(b"A",n.encode()) for n in names},"not_append_only")
def baseline(repo,root):
    b=(root/R36_MANIFEST).read_bytes()
    need(blob(b)=="b7a58912858de5defc2ea70c95abb360ed9d39d0","R36_manifest")
    m=json.loads(b); need(len(m["source_members"])==95,"R36_members")
    for n,r in m["source_members"].items():
        p=root/n
        bb=os.fsencode(os.readlink(p)) if p.is_symlink() else p.read_bytes()
        need(blob(bb)==r["git_blob"] and sha(bb)==r["sha256"] and bb==bytes_at(repo,BASE,n),"R36_base_member:"+n)
    return m["source_members"]
def fixtures(repo,root):
    rp=(repo/R4/"receipt.json").read_bytes()
    need(sha(rp)=="222653467bbf31c83b6a3a2a30d766b8f30165921ba912bd5382d85197fc489d","R4_receipt")
    rr=json.loads(rp)
    for n in ("source-closure.json","historical-source-image-fixtures.json"):
        b=(repo/R4/n).read_bytes();need(sha(b)==rr["files"][n],"R4_member:"+n)
    c=read(repo/R4/"source-closure.json")
    imgs=read(repo/R4/"historical-source-image-fixtures.json")
    support={}
    need(len(c["test_only_source_members"])==6 and len(imgs)==2,"R4_fixture_count")
    for n in sorted(c["test_only_source_members"]):
        p=root/n
        need(safe(n) and n.endswith(".py") and not p.exists() and not p.is_symlink(),"fixture_collision:"+n)
        b=bytes_at(repo,FIXTURE_HEAD,n)
        need(blob(b)==rev(repo,FIXTURE_HEAD+":"+n),"fixture_pin:"+n)
        p.parent.mkdir(parents=True,exist_ok=True)
        with p.open("xb") as f: f.write(b)
        p.chmod(0o444)
        support[n]={"source_commit":FIXTURE_HEAD,"git_blob":blob(b),"sha256":sha(b),"role":"isolated_verification_source_only","included_in_candidate_tree":False}
    for n,x in imgs.items():
        b=bytes_at(repo,FIXTURE_HEAD,n)
        need(blob(b)==x["git_blob"] and sha(b)==x["sha256"] and not (root/n).exists(),"historical_image_pin:"+n)
    return support,imgs
def role(n):
    stem=Path(n).name
    if stem in HISTORICAL: return "retained_historical_variant_or_counterevidence"
    if n==ENTRY: return "scoped_read_execution_review_entry"
    if n==AUDIT: return "independent_execution_review_entry"
    if n.endswith(".json"): return "fixed_scoped_policy"
    if "independent" in stem or "sandbox" in stem or "audit" in stem: return "verification_or_observation_support"
    return "scoped_research_component"
def scan(root,pool,tracked,support):
    # Literal references are conservative edges; ambiguity is retained.
    names={n for n in tracked if n.endswith(".py")}|set(support)
    idx={}
    for n in sorted(names):
        p=PurePosixPath(n)
        idx.setdefault(p.stem,[]).append(n)
    local={Path(n).stem:n for n in pool if n.endswith(".py")}
    local.update({Path(n).stem:n for n in support})
    std=set(sys.stdlib_module_names)|set(sys.builtin_module_names)
    edges={}; unresolved=[]; ambiguities=[]
    for n in sorted(pool):
        if not n.endswith(".py"): continue
        source=(root/n).read_bytes()
        a=ast.parse(source,filename=n)
        deps=set()
        for t in ast.walk(a):
            queries=[]
            if isinstance(t,ast.Import):
                queries.extend(x.name for x in t.names)
            elif isinstance(t,ast.ImportFrom):
                if t.level: unresolved.append({"path":n,"line":t.lineno,"name":t.module,"reason":"relative_import_review"})
                else:
                    module=t.module or ""
                    if module=="runtime" or module.endswith(".runtime"):
                        queries.extend("runtime."+x.name for x in t.names)
                    else: queries.append(module)
            elif isinstance(t,ast.Constant) and isinstance(t.value,str):
                v=t.value
                if v in local: deps.add(local[v])
                for x in re.findall(r"\b(?:r[0-9]{2}_[A-Za-z0-9_]+|probe_[A-Za-z0-9_]+|reconcile_[A-Za-z0-9_]+)\.py\b",v):
                    k=x[:-3]
                    if k in local: deps.add(local[k])
            for q in queries:
                lead=q.split(".")[0]
                if not q or lead in std: continue
                qpath=q.replace(".","/")
                opts=[x for x in (qpath+".py",qpath+"/__init__.py") if x in names]
                if not opts: opts=idx.get(q.split(".")[-1],[])
                if not opts: unresolved.append({"path":n,"line":t.lineno,"name":q,"reason":"unresolved_import"})
                else:
                    deps.update(opts)
                    if len(opts)>1: ambiguities.append({"path":n,"line":t.lineno,"name":q,"candidates":opts})
        deps.discard(n)
        edges[n]=sorted(deps)
    def reach(start):
        seen=set(); todo=[start]
        while todo:
            n=todo.pop()
            if n in seen: continue
            seen.add(n); todo.extend(edges.get(n,[]))
        return sorted(seen)
    return {"literal_dependency_edges":edges,"unresolved_imports":unresolved,"ambiguous_imports":ambiguities,"execution_entry_conservative_reach":reach(ENTRY),"independent_entry_conservative_reach":reach(AUDIT),"static_references_not_execution_proof":True}
def isolated_probe(root,target):
    # The audit hook observes executed file-backed code without altering loaders.
    loaded=set(); outside=set(); stdlib=Path(sysconfig.get_path("stdlib")).resolve()
    root=root.resolve(); selfpath=Path(__file__).resolve()
    def observe(name,args):
        if name!="exec": return
        f=getattr(args[0],"co_filename","")
        if not f or f.startswith("<"): return
        p=Path(f).resolve()
        if p.is_relative_to(root): loaded.add(p.relative_to(root).as_posix())
        elif p!=selfpath and not (p.is_relative_to(stdlib) and "site-packages" not in p.parts and "dist-packages" not in p.parts): outside.add(str(p))
    sys.addaudithook(observe)
    sys.path.insert(0,str(root))
    sys.path.insert(0,str(root/D))
    result={}
    if target=="bootstrap":
        p=root/ENTRY
        spec=importlib.util.spec_from_file_location("r60_review_entry",p)
        m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
        b,native,clock,core=m.deps(root,root)
        policy=m.fixed_policy(root)
        need(policy["operation"]=="READ_PROTECTED_CHECKPOINT_SHA256" and policy["execution_permission"] is False and policy["production_authority"] is False,"policy_scope")
        result={"runtime_modules":[Path(x.__file__).resolve().relative_to(root).as_posix() for x in native],"scoped_policy":policy["operation"],"core_modules":len(core)}
    else:
        runpy.run_path(str(root/target),run_name="r60_review_import_only")
    need(not outside,"outside_candidate_python:"+str(sorted(outside)))
    need(sys.flags.isolated==1 and os.geteuid()!=0,"isolated_unprivileged_import")
    return {"target":target,"loaded":sorted(loaded),"result":result,"isolated":True,"optimized":bool(sys.flags.optimize),"uid":os.geteuid(),"execution_permission":False}
def isolated_mode(root,out,mode,paths):
    need(mode in ("normal","optimized") and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    py=sys.executable
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])
    results=[]
    for target in paths+["bootstrap"]:
        p=subprocess.run(args+[str(Path(__file__).resolve()),"probe",str(root),target],capture_output=True,text=True,timeout=45)
        if p.returncode:
            print(target,mode,p.stdout,p.stderr,flush=True)
            raise ValueError("isolated_import_failed:"+mode+":"+target)
        results.append(json.loads(p.stdout.splitlines()[-1]))
    put(out,"import-"+mode+".json",results)
    print(mode,"isolated import probes",len(results),flush=True)
def verify_imports(root,out,pool,tracked,support):
    bymode={}
    for mode in ("normal","optimized"):
        results=read(out/("import-"+mode+".json"))
        need(len(results)==sum(n.endswith(".py") for n in pool)+1,"import_count:"+mode)
        rows={}
        for r in results:
            need(r["isolated"] is True and r["optimized"]==(mode=="optimized") and r["execution_permission"] is False and r["uid"]!=0,"import_scope")
            for n in r["loaded"]:
                need(n in tracked or n in support,"unbound_import:"+n)
                b=(root/n).read_bytes()
                need(blob(b)==(tracked[n][2] if n in tracked else support[n]["git_blob"]),"import_blob:"+n)
                rows[n]={"git_blob":blob(b),"sha256":sha(b),"role":("candidate_source" if n in pool else "isolated_verification_source" if n in support else "retained_main_source")}
        boot=next(r for r in results if r["target"]=="bootstrap")
        need(len(boot["result"]["runtime_modules"])==4 and boot["result"]["scoped_policy"]=="READ_PROTECTED_CHECKPOINT_SHA256","bootstrap_shape")
        bymode[mode]={"loaded":rows,"boot":boot["result"],"boot_loaded":boot["loaded"],"probes":len(results)}
    need(bymode["normal"]==bymode["optimized"],"normal_optimized_import_projection")
    return bymode
def main(repo,archive,out):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE,"R2_parent")
    need(rev(repo,BASE+"^{tree}")==BASE_TREE,"R2_base_tree")
    git(repo,"merge-base","--is-ancestor",HIST,BASE)
    need(all(rev(repo,BASE+":"+n)==rev(repo,HIST+":"+n) for n in ("runtime","research",".github")),"R36_base_changed")
    r,pool=verify_r1(repo,archive)
    old=entries(repo,BASE)
    frozen=entries(repo,FROZEN,[D])
    adds=[]
    members={}
    for n,v in sorted(pool.items()):
        need(safe(n) and n not in old and v["preview"]=="PREVIEW_ADDITION" and v["exact_at_own_independent_head"] is True,"candidate_member:"+n)
        mode,typ,oid=frozen[n]
        b=(repo/n).read_bytes()
        need(typ=="blob" and mode==v["mode"] and oid==v["git_blob"]==blob(b) and sha(b)==v["sha256"],"candidate_source_pin:"+n)
        adds.append((n,mode,oid))
        members[n]={"mode":mode,"git_blob":oid,"sha256":sha(b),"stage":v["stage"],"role":role(n),"activation":False}
    preview=index_tree(repo,BASE,adds)
    need(preview==PREVIEW,"R1_tree_reconstruction")
    only_additions(repo,BASE,preview,pool)
    # An ephemeral commit and detached worktree provide a real main-derived candidate.
    env={**os.environ,"GIT_AUTHOR_NAME":"KuuOS candidate verifier","GIT_AUTHOR_EMAIL":"candidate@invalid.example","GIT_COMMITTER_NAME":"KuuOS candidate verifier","GIT_COMMITTER_EMAIL":"candidate@invalid.example"}
    candidate=git(repo,"commit-tree",preview,"-p",BASE,"-m","ephemeral R60 source review preview",env=env).decode().strip()
    root=out.parent/"r60-candidate-preview"
    need(not root.exists(),"preview_collision")
    git(repo,"worktree","add","--detach",str(root),candidate)
    try:
        retained=baseline(repo,root)
        tracked=entries(repo,preview)
        support,images=fixtures(repo,root)
        graph=scan(root,pool,tracked,support)
        put(out,"static-dependency-review.json",graph)
        need(not graph["unresolved_imports"],"unresolved_static_imports")
        paths=sorted(n for n in pool if n.endswith(".py"))
        # No connector tokens or root privilege are passed to candidate imports.
        for mode in ("normal","optimized"):
            py=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])
            cmd=["sudo","-n","unshare","-n","--","setpriv","--reuid",str(os.getuid()),"--regid",str(os.getgid()),"--clear-groups","env","-i","PATH=/usr/bin:/bin","HOME="+str(Path.home()),"LANG=C.UTF-8",*py,str(Path(__file__).resolve()),"mode",str(root),str(out),mode,*paths]
            subprocess.run(cmd,check=True,timeout=180)
        imports=verify_imports(root,out,pool,tracked,support)
        need(not git(root,"diff","--name-only","HEAD","--"),"candidate_tracked_mutation")
        actual=set(git(root,"ls-files","--others","--exclude-standard","-z").decode().split("\0"))-{""}
        need(actual==set(support),"unexpected_untracked_candidate:"+str(sorted(actual-set(support))))
        need(all(sha((root/n).read_bytes())==v["sha256"] for n,v in support.items()),"fixture_mutation")
        put(out,"import-closure.json",imports)
        put(out,"historical-input-boundary.json",{"verification_sources":support,"historical_source_images":images,"historical_evidence_and_memory_archives_restored":False,"not_candidate_tree_members":True})
        manifest={"schema":"kuuos-central-core-native-r37-r60-scoped-source-review-candidate-v1","scope":"SCOPED_NATIVE_RESEARCH_SOURCE_REVIEW_ONLY","source_evidence_head":FROZEN,"formal_preparation_r1_receipt_blob":"b90ef16ef5998da0a3ecfc21dff6f375a6f0e829","base":BASE,"base_tree":BASE_TREE,"preview_tree":preview,"source_members":members,"retained_r36_source_members":95,"verification_fixture_sources":support,"historical_data_images":images,"static_dependency_review_sha256":sha((out/"static-dependency-review.json").read_bytes()),"isolated_import_projection_sha256":sha(raw(imports["normal"])),"standalone_import_audit":True,"conservative_source_review_closed":True,"full_live_dependency_closure_certified":False,"actual_candidate_live_reexecution_required":True,"historical_fixture_data_not_committed":True,"historical_variants_not_new_entrypoints":True,"current_native_execution_eligibility":"HOLD","authority":False,"execution_permission":False,"production_activation":False}
        put(out,"candidate-manifest.json",manifest)
        mb=(out/"candidate-manifest.json").read_bytes()
        moid=git(repo,"hash-object","-w","--stdin",data=mb).decode().strip()
        need(moid==blob(mb) and MANIFEST not in old,"manifest_blob")
        finaltree=index_tree(repo,BASE,adds+[(MANIFEST,"100644",moid)])
        only_additions(repo,BASE,finaltree,set(pool)|{MANIFEST})
        result={"status":"R60_FORMAL_PREPARATION_R2_SOURCE_CLOSURE_REVIEW_PASS","base":BASE,"base_tree":BASE_TREE,"preview_tree":preview,"candidate_tree":finaltree,"candidate_manifest_path":MANIFEST,"candidate_manifest_blob":moid,"candidate_manifest_sha256":sha(mb),"candidate_additions":73,"exact_source_members":72,"retained_r36_members":len(retained),"historical_variant_sources":sum(v["role"]=="retained_historical_variant_or_counterevidence" for v in members.values()),"verification_only_sources":len(support),"historical_data_images":len(images),"normal_import_probes":imports["normal"]["probes"],"optimized_import_probes":imports["optimized"]["probes"],"observed_import_sources":len(imports["normal"]["loaded"]),"normal_optimized_import_projection_exact":True,"source_review_closed":True,"full_live_dependency_closure_certified":False,"candidate_live_reexecution_certified":False,"formal_candidate_ready":False,"governance_ready":False,"current_native_execution_eligibility":"HOLD","authority":False,"execution_permission":False,"production_activation":False}
        put(out,"result.json",result)
        print(raw(result).decode(),flush=True)
    finally:
        git(repo,"worktree","remove","--force",str(root))
if __name__=="__main__":
    if sys.argv[1]=="probe":
        print(json.dumps(isolated_probe(Path(sys.argv[2]),sys.argv[3]),sort_keys=True),flush=True)
    elif sys.argv[1]=="mode":
        isolated_mode(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4],sys.argv[5:])
    elif sys.argv[1]=="prepare":
        main(Path(sys.argv[2]),Path(sys.argv[3]),Path(sys.argv[4]))
    else: raise ValueError("command")
