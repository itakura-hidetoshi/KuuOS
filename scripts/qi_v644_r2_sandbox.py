#!/usr/bin/env python3
"""Qi v6.44 R2: explicit endpoints and exact R1 failure replay; exact all-site projection and unique pseudofunctor descent.
Replay the fixed v6.43 independent archive and inherited failures, recover the
certified prefix in eight bounded stages, then run fresh direct Lean, Lake
import and full-source actual MCP. No weak bilimit or merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path

BASE="32d324059b1f9c940f5270617e77f83bba36fcc5"
TREE="2f0d094d9eddc10990aa4eb997a8c8fa304cc100"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictPseudofunctorFactorizationV6_44.lean"
BLOB="6756b7c8899f1fe7cd02b8905ec9a7df895b2f4b"
SOURCE_SHA="5df1128e81faf0cbb0629097b24b68fc86743a9c1f9f72f14a7e7ed3fb555fc0"
NS="KUOS.Architecture.QiC60SharedEdgeV644."
DECL_COUNT=18
THEOREM_COUNT=14
SOURCE_LINES=258
FILES=[SOURCE,"scripts/qi_v644_r2_sandbox.py",".github/workflows/qi-v644-r2-sandbox.yml"]
E={"run_id":47642026865,"job_id":146058340739,"artifact_id":15985341543,
   "artifact_digest":"d732ee036e65a3130e5f8722f8e0f34dbc4447710823052f2897e15f26f7c24c",
   "artifact_size":4168093787,"head":"15278075a31f07a8a7a7a6177e0db02b3e64a126",
   "tree":"4039b71fa531658cb611f970e04e403d850c80a9"}
SB_HEAD="98ce1506888c8549553e4664bb6875bd76769487"
PARENT_DIRECT="a0b5341931747acf52f5ceb49eeb624b60284221795c8f0fe9fa4f0517a26d54"
PARENT_IMPORT="4e91473efc183d8fdf960b61f0a1e199687974ef1f5f66ce77ad7ae883ea0fcf"

def download_parent(c,dest,need):
    return download_exact(c,dest,need,E)

def download_exact(c,dest,need,e):
    # Separate exact historical-evidence allowance; never change cache limit.
    need(c.MAX_ZIP==3*1024**3 and c.HEX64.fullmatch(e["artifact_digest"]) and 0<e["artifact_size"]<=5*1024**3,"EVIDENCE_BOUND")
    req=c.Request(c.API+"/actions/artifacts/"+str(e["artifact_id"])+"/zip",
        headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-v644-parent-replay"})
    try:
        with c.build_opener(c.NoRedirect()).open(req,timeout=45):
            raise c.Miss("historical artifact download did not redirect")
    except c.HTTPError as exc:
        need(exc.code in (301,302,303,307,308),"EVIDENCE_REDIRECT")
        url=exc.headers["Location"];exc.close()
    u=c.urlsplit(url)
    need(u.scheme=="https" and u.hostname and not u.username and not u.password,"EVIDENCE_LOCATION")
    h=hashlib.sha256();size=0
    with c.urlopen(c.Request(url,headers={"User-Agent":"KuuOS-v644-parent-replay"}),timeout=90) as stream:
        need(c.urlsplit(stream.geturl()).scheme=="https","EVIDENCE_HTTPS")
        with dest.open("xb") as f:
            for chunk in iter(lambda:stream.read(1024**2),b""):
                size+=len(chunk);need(size<=e["artifact_size"],"EVIDENCE_SIZE")
                h.update(chunk);f.write(chunk)
    need(size==e["artifact_size"] and h.hexdigest()==e["artifact_digest"] and c.MAX_ZIP==3*1024**3,"EVIDENCE_BYTES")

def replay_and_recover(root,history,out,c,s,prior):
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    jobs=p.check_run(c,E,".github/workflows/qi-v643-r1b-independent.yml",SB_HEAD,
        "Compare exact archived Sandbox bytes and fresh independent Lean and MCP")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v643-independent-retained.zip"
    download_parent(c,archive,need)
    raw=(root/s.SOURCE).read_bytes()
    need(raw==(history/s.SOURCE).read_bytes() and r.blob(raw)==s.BLOB and hashlib.sha256(raw).hexdigest()==s.SOURCE_SHA,"PARENT_SOURCE")
    ds=p.inventory(raw.decode(),643);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==31 and len(thms)==16,"PARENT_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())) and z.read("research-head.txt").decode().strip()==E["head"],"PARENT_ARCHIVE_SCOPE")
        def rd(n):return json.loads(z.read("validation/"+n))
        def ir(n):return json.loads(z.read("independent/"+n))
        pr=ir("independent.json");sb=rd("sandbox.json");original_sb=ir("sandbox-receipt.json");replay=ir("sandbox-replay.json")
        need(pr["status"]=="QI_V643_R1B_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==E["head"] and pr["validation_tree"]==E["tree"] and pr["independent_run_id"]==E["run_id"] and pr["independent_run_attempt"]==1,"PARENT_RECEIPT_SCOPE")
        need(pr["canonical_head"]==s.BASE and pr["canonical_tree"]==s.TREE and pr["source_blob"]==s.BLOB and pr["source_sha256"]==s.SOURCE_SHA and pr["source"]==s.SOURCE and pr["sandbox"]==prior.SB,"PARENT_FIXED_INPUTS")
        need(pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["fresh_mcp_calls"]==17 and pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==31 and pr["replayed_actual_mcp_audit_count"]==16,"PARENT_AUDIT_COUNTS")
        need(pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_sha256_equal"] is True and pr["merge_authority"] is False and pr["r1_failure_replayed"] is True and pr["parent_nested_failures_replayed"] is True,"PARENT_CERTIFICATION")
        need(pr["scope"]=="GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_PSEUDOFUNCTOR_CONSTRUCTION" and pr["exact_comparison_projection_all_sites"]==pr["arbitrary_weak_transformations_descent"]==pr["weak_bilimit"]=="NOT_CLAIMED","PARENT_MATH_SCOPE")
        need(pr["direct_olean_sha256"]==prior.DIRECT==PARENT_DIRECT and pr["lake_import_olean_sha256"]==prior.IMPORT==PARENT_IMPORT,"PARENT_OLEAN_RECEIPTS")
        need(replay["artifact"]==prior.SB and replay["archive_bytes_verified"] is True and replay["source_bytes_equal"] is True and replay["failure_bytes_equal"] is True and replay["input_snapshots_equal"] is True,"PARENT_SANDBOX_REPLAY")
        for rec in (sb,original_sb):
            need(rec["status"]=="QI_V643_R1B_SANDBOX_GREEN" and rec["validation_head"]==SB_HEAD and rec["canonical_head"]==s.BASE and rec["canonical_tree"]==s.TREE and rec["canonical_cache"]==s.CACHE and rec["source_blob"]==s.BLOB and rec["source_sha256"]==s.SOURCE_SHA and rec["direct_axiom_count"]==31 and rec["mcp_theorem_count"]==16 and rec["input_stable"] is True,"PARENT_SANDBOX_RECEIPT")
            need(rec["direct"]["passed"] and rec["lake_import"]["passed"] and rec["mcp"]["passed"] and rec["mcp_errors"]==rec["mcp"]["errors"]==[] and rec["parent_nested_failures_replayed"] and rec["v643_r1_prelean_failure"]["archive_bytes_verified"],"PARENT_SANDBOX_GREEN")
            need(rec["direct"]["olean_sha256"]==PARENT_DIRECT and rec["lake_import"]["olean_sha256"]==PARENT_IMPORT,"PARENT_SANDBOX_OLEAN")
        rows=pr["axioms"];mrows=pr["mcp_axioms"]
        need(set(rows)==set(names) and mrows=={n:rows[n] for n in thms} and replay["direct_axioms"]==rows and replay["mcp_axioms"]==mrows,"PARENT_AXIOM_ROWS")
        for rec in (sb,original_sb):
            need(rec["direct"]["axioms"]==rec["lake_import"]["axioms"]==rec["mcp"]["full_diagnostic_axioms"]==rows and rec["mcp"]["axioms"]==mrows,"PARENT_AXIOM_REPLAY")
        need(rd("inventory.json")==ds==ir("sandbox-inventory.json") and z.read("validation/candidate-source.lean")==raw,"PARENT_RAW_SOURCE")
        for log in ("module/direct.log","module/import-audit.log"):
            txt=z.read("validation/"+log).decode()
            ax,issues=r.audit(txt,s.NS,names)
            need(ax==rows and issues==[] and not re.search(p.SEVERITY,txt),"PARENT_RAW_LEAN:"+log)
        need(not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"PARENT_RAW_LAKE")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==PARENT_DIRECT,"PARENT_RAW_OLEAN")
        d=r.structured(rd("module/mcp-diagnostics-full.json"))
        need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"PARENT_RAW_MCP")
        ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),s.NS,names)
        need(ax==rows and issues==[],"PARENT_RAW_MCP_AXIOMS")
        for i,n in enumerate(thms):
            ans=r.structured(rd(f"module/mcp-verify-{i:02d}.json"))
            need(ans.get("warnings")==[] and r.normalized(ans.get("axioms"))==mrows[n],"PARENT_RAW_MCP_THEOREM:"+n)
            save(out/f"parent-mcp-verify-{i:02d}.json",rd(f"module/mcp-verify-{i:02d}.json"))
        save(out/"parent-mcp-diagnostics-full.json",rd("module/mcp-diagnostics-full.json"))
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json")==ir("sandbox-inputs-before.json")==ir("sandbox-inputs-after-direct.json")==ir("sandbox-inputs-after-mcp.json"),"PARENT_STABLE_INPUTS")
        need(len(before["local_dependencies"])==989 and before["sources"]=={s.SOURCE:s.SOURCE_SHA},"PARENT_DEPENDENCY_SCOPE")
        with tempfile.TemporaryDirectory(prefix="v644-parent-lineage-") as td:
            temp=Path(td)
            failure=s.replay_prelean_r1(root,history,temp,c)
            need(failure==rd("v643-r1-prelean-replay.json")==ir("sandbox-v643-r1-prelean-replay.json") and failure["unobserved_declarations"]==31,"PARENT_PRELEAN_FAILURE")
            need((temp/"v643-r1-prelean-retained.zip").read_bytes()==z.read("validation/v643-r1-prelean-retained.zip") and (temp/"v643-r1-prelean-job.log").read_bytes()==z.read("validation/v643-r1-prelean-job.log"),"PARENT_PRELEAN_FAILURE_BYTES")
            save(out/"v643-r1-prelean-replay.json",failure)
            original=s.download_exact_evidence
            def retained(client,ev,dest):
                need(all(ev[k]==v for k,v in s.PARENT_EVIDENCE.items()),"V642_EVIDENCE_SCOPE")
                p.copy_member(z,"validation/v642-independent-retained.zip",dest,ev)
            s.download_exact_evidence=retained
            try:
                parent_old,before_old,old,prev,grand,older,oldest,failed_plan=s.replay_parent(root,history,temp,c)
            finally:
                s.download_exact_evidence=original
            need(parent_old==rd("parent-independent.json") and before_old==rd("parent-independent-inputs.json"),"V642_NESTED_REPLAY")
            for path in sorted(temp.iterdir()):
                if path.is_file() and path.suffix in (".json",".log",".lean"):
                    member="validation/"+path.name
                    need(member in z.namelist(),"LINEAGE_MEMBER:"+path.name)
                    if path.suffix==".json":
                        need(json.loads(path.read_text())==rd(path.name),"LINEAGE_JSON:"+path.name)
                    else:
                        need(path.read_bytes()==z.read(member),"LINEAGE_BYTES:"+path.name)
        save(out/"parent-independent.json",pr);save(out/"parent-independent-inputs.json",before)
        save(out/"parent-sandbox-replay.json",replay)
    # Prior certified seven-stage function is reused unchanged. The new
    # canonical checkout has the historical first-parent commits available.
    prefix=out/"dependency-prefix";prefix.mkdir()
    stage8=out/"dependency-stage8";stage8.mkdir()
    paths0,external0=s.recover_dependencies(root,prefix,before_old,old,prev,grand,older,oldest,failed_plan)
    rec0=json.loads((prefix/"dependency-recovery.json").read_text());plan0=json.loads((prefix/"dependency-closure-plan.json").read_text())
    need(len(paths0)==989 and set(paths0)==set(before["local_dependencies"]) and all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()),"PREFIX_CERTIFIED_BYTES")
    parent=p.module(s.SOURCE)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=parent;r.PARENT_BLOB=s.BLOB;r.PARENT_SOURCE_SHA=s.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,stage8)
    plan8=json.loads((stage8/"dependency-closure-plan.json").read_text());rec8=json.loads((stage8/"dependency-recovery.json").read_text())
    need(len(paths)==990 and set(paths)==set(paths0)|{parent} and set(rec8["affected"])<={parent} and len(rec8["affected"])<=1,"STAGE8_SCOPE")
    need(external0==external and plan0["external_paths"]==plan8["external_paths"] and plan0["package_pins"]==plan8["package_pins"] and plan0["source_blobs"]=={k:v for k,v in plan8["source_blobs"].items() if k!=parent},"STAGE8_CLOSURE")
    need(all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()) and {"source":sha(paths[parent][0]),"olean":sha(paths[parent][1])}=={"source":s.SOURCE_SHA,"olean":PARENT_IMPORT},"STAGE8_CERTIFIED_BYTES")
    affected=sorted(set(rec0["affected"])|set(rec8["affected"]));missing=sorted(set(rec0["observed_missing"])|set(rec8["observed_missing"]));reuse=sorted(set(paths)-set(affected))
    need(len(affected)<=39,"BOUNDED_RECOVERY")
    recovery={"exit_code":0,"seconds":rec0["seconds"]+rec8["seconds"],"reused_count":len(reuse),"observed_missing":missing,"affected":affected,"observed_built_modules":sorted(set(rec0["observed_built_modules"])|set(rec8["observed_built_modules"])),"unexpected_project_rebuilds":sorted(set(rec0["unexpected_project_rebuilds"])|set(rec8["unexpected_project_rebuilds"])),"changed_reusable_oleans":sorted(set(rec0["changed_reusable_oleans"])|set(rec8["changed_reusable_oleans"])),"remaining_missing":sorted(set(rec0["remaining_missing"])|set(rec8["remaining_missing"])),"source_stable":rec0["source_stable"] and rec8["source_stable"],"staged_recovery":True,"stage_affected_counts":rec0["stage_affected_counts"]+[len(rec8["affected"])],"per_stage_original_budget":32}
    need(recovery["source_stable"] and recovery["unexpected_project_rebuilds"]==recovery["changed_reusable_oleans"]==recovery["remaining_missing"]==[] and sum(recovery["stage_affected_counts"])==len(affected) and len(recovery["stage_affected_counts"])==8,"RECOVERY_STABILITY")
    save(out/"dependency-closure-plan.json",dict(plan8,missing=missing,affected=affected,reused=reuse,targets=[parent] if affected else [],reused_olean_hashes={k:sha(paths[k][1]) for k in reuse}))
    save(out/"dependency-recovery.json",recovery)
    parser=(stage8/"ParseImports.lean").read_bytes()
    need(parser==(prefix/"ParseImports.lean").read_bytes()==r.PARSER.encode(),"PARSER_STAGE_IDENTITY")
    with (out/"ParseImports.lean").open("xb") as f:f.write(parser)
    save(out/"parser-handoff.json",{"source":"dependency-stage8/ParseImports.lean","target":"ParseImports.lean","sha256":sha(out/"ParseImports.lean"),"stage_bytes_equal":True})
    print("QI_V644_STAGED_DEPENDENCY_RECOVERY",json.dumps(recovery,sort_keys=True),flush=True)
    return pr,before,paths,external

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV644\w+)\s*$",txt)}
    coverage={};errors=[];printed={};printissues=[];items=[];mp={};raw_thms={}
    try:
        res=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":source,"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1050}})
        save(dest/"mcp-diagnostics-full.json",res)
        d=r.structured(res);coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        items=d["items"];printed,printissues=r.audit("\n".join(x["message"] for x in items),NS,names)
        need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_FULL_SOURCE_INCOMPLETE")
        need(all(any(n in x["message"] and x["line"]==printlines[n] for x in items) for n in names),"MCP_DECLARATIONS_UNOBSERVED")
        need(printed==dr["axioms"] and printissues==dr["issues"],"MCP_DIRECT_AXIOM_MISMATCH")
        need(d["success"] is True and dr["passed"] and all(x["severity"] not in ("error","warning") for x in items),"MCP_FULL_SOURCE_FAILURE")
    except Exception as exc:
        errors.append(["full_diagnostics",str(exc)])
    # Do not suppress individual observations merely because an earlier
    # declaration failed. Retain all returned raw responses.
    for i,n in enumerate(thms):
        try:
            ans=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":source,"theorem_name":NS+n,"scan_source":False}})
            save(dest/f"mcp-verify-{i:02d}.json",ans)
            d=r.structured(ans);ax=r.normalized(d.get("axioms"))
            raw_thms[n]={"axioms":ax,"warnings":d.get("warnings")}
            need(n in dr["axioms"] and d.get("warnings")==[] and ax==dr["axioms"][n],"MCP_THEOREM_AXIOMS")
            mp[n]=ax
        except Exception as exc:
            errors.append([n,str(exc)])
    observations=[]
    for i,decl in enumerate(ds):
        n=decl["name"];end=ds[i+1]["line"]-1 if i+1<len(ds) else min(printlines.values())-1
        seen=any(n in x["message"] and x["line"]==printlines[n] for x in items)
        related=[x for x in items if decl["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        observations.append(dict(decl,end_line=end,print_line=printlines[n],print_observed=seen,
            direct="standard_axioms_observed" if n in dr["axioms"] else "blocked_or_unobserved",
            mcp="standard_axioms_observed" if n in printed and not related else ("diagnostic_observed" if related else ("blocked_observed" if seen else "unobserved")),
            local_diagnostics=related,individual_theorem=raw_thms.get(n)))
    save(dest/"declaration-observations.json",observations)
    print("QI_V644_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result


R1={"run_id":47650098056,"job_id":146083930260,"artifact_id":15988798218,
    "artifact_digest":"57a74703beba73bfb30bf8c7e9f920453519d6c98efbdb25d60c47959671c237",
    "artifact_size":4173579872,"head":"5592a41382994441551405e5a1dbef28ca8af505",
    "tree":"866d8fcb4f8885dbeaae1e1599e3b976ed2e2acc"}
R1_BLOB="056e895b5f872fda3b1806d36a44af0e1ddbeede"
R1_SHA="e759e65570025ecad45ee0bb391fefbfc9c28915e1443c18e229af594c1b2ab7"
R1_BLOCKED={"selectedV644LiftPseudo_fac","selectedV644LiftPseudo_uniq","selectedV644ConeOf"}
R1_DEPENDENT={"selectedV644LiftPseudo_existsUnique","selectedV644ConeOf_lift","selectedV644Lift_coneOf","selectedV644ObjectEquiv"}
R1_ROWS={"selectedV644Pseudo_ext":["Quot.sound"],"selectedV644IdHom_heq":[],
"selectedV644CompHom_heq":[],"selectedV644Rebase":[],"selectedV644Rebase_eq":[],
"selectedV644Normalized":["Classical.choice","Quot.sound","propext"],
"selectedV644Normalized_eq":["Classical.choice","Quot.sound","propext"],
"selectedV644Normalized_restrict":["Classical.choice","Quot.sound","propext"],
"selectedV644Id_compatible":["Classical.choice","Quot.sound","propext"],
"selectedV644Comp_compatible":["Classical.choice","Quot.sound","propext"],
"selectedV644Cone_ext":["Classical.choice","Quot.sound","propext"]}
FIXES=[["  apply selectedV644Pseudo_ext rfl\n  · intro a","  refine selectedV644Pseudo_ext\n    (F := (selectedV643LiftPseudo T).comp (selectedV627StrictProject s).toPseudofunctor)\n    (G := selectedV644Normalized T s) rfl ?_ ?_\n  · intro a"],["      apply selectedV644Pseudo_ext rfl\n      · intro a","      refine selectedV644Pseudo_ext (F := N) (G := selectedV643LiftPseudo T) rfl ?_ ?_\n      · intro a"],["    apply selectedV644Pseudo_ext rfl\n    · intro a","    refine selectedV644Pseudo_ext\n      (F := (F.comp (selectedV627StrictProject s).toPseudofunctor).comp\n        (selectedV627StrictRestrict h).toPseudofunctor)\n      (G := F.comp (selectedV627StrictProject t).toPseudofunctor) rfl ?_ ?_\n    · intro a"]]

def replay_r1(root,candidate,failed,history,out,c,s,prior):
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]));run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARTIFACT_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v644-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    need(r.cmd(failed,"git","rev-parse","HEAD")==e["head"] and r.cmd(failed,"git","rev-parse","HEAD^{tree}")==e["tree"],"R1_CHECKOUT")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure","R1_JOB")
    need(all(steps[x]=="success" for x in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures")) and steps["Replay v6.43 independent and failure evidence, recover eight bounded stages and evaluate full exact pseudofunctor factorization candidate"]=="failure","R1_STEPS")
    save(out/"v644-r1-job.json",jobs)
    raw=(failed/SOURCE).read_bytes();new=(candidate/SOURCE).read_bytes()
    need(r.blob(raw)==R1_BLOB and hashlib.sha256(raw).hexdigest()==R1_SHA and len(raw.decode().splitlines())==253,"R1_SOURCE")
    patched=raw.decode()
    for before,after in FIXES:
        need(patched.count("\n"+before)==1,"R1_REPAIR_TARGET")
        patched=patched.replace("\n"+before,"\n"+after,1)
    need(patched.encode()==new and r.blob(new)==BLOB and hashlib.sha256(new).hexdigest()==SOURCE_SHA,"R1_EXACT_REPAIR")
    ds=p.inventory(raw.decode(),644);names=[x["name"] for x in ds];thms=[x["name"] for x in ds if x["kind"]=="theorem"]
    need(len(names)==18 and len(thms)==14 and set(names)==set(R1_ROWS)|R1_BLOCKED|R1_DEPENDENT,"R1_INVENTORY")
    need([(x["kind"],x["name"]) for x in ds]==[(x["kind"],x["name"]) for x in p.inventory(new.decode(),644)],"R2_INVENTORY")
    with tempfile.TemporaryDirectory(prefix="v644-r1-exact-replay-") as td:
        archive=Path(td)/"r1.zip"
        download_exact(c,archive,need,e)
        with zipfile.ZipFile(archive) as z:
            need(len(z.namelist())==len(set(z.namelist())) and z.read("research-head.txt").decode().strip()==e["head"],"R1_ARCHIVE_SCOPE")
            def rd(n):return json.loads(z.read("validation/"+n))
            q=rd("sandbox.json");d0=rd("module/direct.json");m0=rd("module/mcp.json")
            need(q["status"]=="HOLD" and q["validation_head"]==e["head"] and q["canonical_head"]==BASE and q["canonical_tree"]==TREE and q["source_blob"]==R1_BLOB and q["source_sha256"]==R1_SHA and q["source_line_count"]==253 and q["declaration_count"]==18 and q["theorem_count"]==14,"R1_RECEIPT")
            need(q["canonical_cache"]==json.loads(os.environ["QI_V644_CACHE_EXPECTED"]) and q["direct"]==d0 and q["mcp"]==m0 and q["direct_axiom_count"]==11 and q["mcp_theorem_count"]==9 and q["parent_audit_count"]==31 and q["parent_dependency_matches"]==989 and q["local_dependency_count"]==990 and q["parent_archive_bytes_verified"] and q["parent_nested_failures_replayed"] and q["input_stable"] and q["merge_authority"] is False and q["independent_ci"] is False,"R1_OBSERVED_SCOPE")
            need(q["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"} and d0["exit_code"]==1 and d0["passed"] is False and d0["olean_sha256"] is None and set(d0["missing"])==R1_BLOCKED|R1_DEPENDENT,"R1_DIRECT_FAILURE")
            need(z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"R1_ARCHIVE_SOURCE")
            direct=z.read("validation/module/direct.log").decode()
            rows,issues=r.audit(direct,NS,names)
            need(rows==d0["axioms"]==m0["full_diagnostic_axioms"]==R1_ROWS and issues==d0["issues"]==m0["full_diagnostic_axiom_issues"] and set(issues)=={n+":AXIOM_OUTSIDE_STANDARD" for n in R1_BLOCKED|R1_DEPENDENT},"R1_RAW_AXIOMS")
            need(re.findall(r"\.lean:(\d+):\d+: error: Tactic .apply. failed: could not unify the conclusion of .selectedV644Pseudo_ext rfl.",direct)==["121","157","191"],"R1_DIRECT_DIAGNOSTICS")
            full=rd("module/mcp-diagnostics-full.json");d=r.structured(full)
            need(d["success"] is False and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"R1_FULL_MCP")
            ax,axissues=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
            need(ax==rows and axissues==issues,"R1_FULL_MCP_AXIOMS")
            errors=[x for x in d["items"] if x["severity"]=="error"]
            need([x["line"] for x in errors]==[121,157,191] and all("selectedV644Pseudo_ext rfl" in x["message"] for x in errors),"R1_MCP_DIAGNOSTICS")
            observations=rd("module/declaration-observations.json")
            need([x["name"] for x in observations]==names and all(x["print_observed"] for x in observations),"R1_COMPLETE_OBSERVATIONS")
            need({x["name"] for x in observations if x["mcp"]=="diagnostic_observed"}==R1_BLOCKED and {x["name"] for x in observations if x["mcp"]=="blocked_observed"}==R1_DEPENDENT,"R1_OBSERVATION_CLASSIFICATION")
            for i,n in enumerate(thms):
                response=rd(f"module/mcp-verify-{i:02d}.json")
                v=r.structured(response)
                if n in rows:
                    need(v.get("warnings")==[] and r.normalized(v.get("axioms"))==rows[n]==m0["axioms"][n],"R1_MCP_THEOREM:"+n)
                else:
                    need(isinstance(v.get("axioms"),list) and "sorryAx" in v["axioms"] and n not in m0["axioms"],"R1_MCP_BLOCKED_THEOREM:"+n)
                save(out/f"v644-r1-mcp-verify-{i:02d}.json",response)
            need(set(m0["axioms"])==set(thms)&set(rows),"R1_INDIVIDUAL_COUNT")
            before=rd("inputs-before.json")
            need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==990 and before["sources"]=={SOURCE:R1_SHA},"R1_INPUTS")
            save(out/"v644-r1-sandbox.json",q);save(out/"v644-r1-inputs.json",before)
            save(out/"v644-r1-mcp-diagnostics-full.json",full);save(out/"v644-r1-declaration-observations.json",observations)
            (out/"v644-r1-direct.log").write_text(direct);(out/"v644-r1-source.lean").write_bytes(raw)
            original=globals()["download_parent"]
            def retained(client,dest,check):
                p.copy_member(z,"validation/v643-independent-retained.zip",dest,E)
            globals()["download_parent"]=retained
            try:
                pr,old,paths,external=replay_and_recover(root,history,out,c,s,prior)
            finally:
                globals()["download_parent"]=original
            need(pr==rd("parent-independent.json") and old==rd("parent-independent-inputs.json"),"R1_PARENT_REPLAY")
            need({k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}==before["local_dependencies"],"R1_REPLAY_DEPENDENCIES")
            rec={"artifact":e,"archive_bytes_verified":True,"original_archive_retained_at_source":True,"source_sha256":R1_SHA,"exact_three_repairs":True,"declared":18,"full_mcp_observed":18,"individual_mcp_observed":14,"direct_axioms":rows,"direct_blocked":sorted(R1_BLOCKED),"dependency_blocked":sorted(R1_DEPENDENT),"parent_replay_verified":True,"prior_dependencies_verified":True}
            save(out/"v644-r1-replay.json",rec)
            print("QI_V644_R1_REPLAY",json.dumps(rec,sort_keys=True),flush=True)
    return pr,old,paths,external,before,rec


def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","history","failed","cache-log","out"):ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args();root,candidate,history,out=(getattr(a,k).resolve() for k in ("root","candidate","history","out"))
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(history/"scripts"));sys.path.insert(0,str(root))
    import qi_v643_r1b_sandbox as s
    import qi_v643_r1b_independent as prior
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    cache_expected=json.loads(os.environ["QI_V644_CACHE_EXPECTED"])
    need(cache_expected["source_head"]==BASE and cache_expected["run_id"]==47649048579,"CACHE_FIXED_MAIN")
    need(not candidate.is_relative_to(root) and not history.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(history,"git","rev-parse","HEAD")==E["head"] and r.cmd(history,"git","rev-parse","HEAD^{tree}")==E["tree"],"HISTORICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in FILES),"CANDIDATE_APPEND_ONLY")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[cache_expected],"CACHE_IDENTITY")
    pr,old,paths,external,r1_inputs,r1_replay=replay_r1(root,candidate,a.failed.resolve(),history,out,c,s,prior)
    parent=p.module(s.SOURCE)
    plan=json.loads((out/"dependency-closure-plan.json").read_text());extpaths={m:Path(plan["external_paths"][m]) for m in external}
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(len(paths)==990 and set(paths)-set(old["local_dependencies"])=={parent} and all(fresh.get(k)==v for k,v in old["local_dependencies"].items()),"PARENT_DEPENDENCY_IDENTITY")
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"EXTERNAL_OLEANS")
    snapshot_extra=s.external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+parent+"\n"+"".join("#print axioms "+s.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log");ar,issues=r.audit(log,s.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows and len(ar)==31,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":PARENT_IMPORT})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"SOURCE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[parent],"IMPORT_SCOPE")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,644);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV644\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_inputs.items() if k!="sources"},"R1_R2_SAME_DEPENDENCIES")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None;ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v644-R2","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=evaluate_mcp(root,SOURCE,ds,dest,dr,client,s)
    except Exception as exc:errors.append(str(exc))
    finally:
        if client is not None:
            try:client.close()
            except Exception as exc:errors.append(str(exc))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,"import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    r1_axioms_preserved=all(dr["axioms"].get(n)==ax for n,ax in R1_ROWS.items()) and mr is not None and all(mr["full_diagnostic_axioms"].get(n)==ax for n,ax in R1_ROWS.items())
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and r1_axioms_preserved
    receipt={"status":"QI_V644_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(old["local_dependencies"]),"local_dependency_count":len(paths),"parent_independent_evidence":E,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":16,"parent_full_mcp_declarations_replayed":31,"parent_nested_failures_replayed":True,"canonical_cache":cache_expected,"staged_recovery":json.loads((out/"dependency-recovery.json").read_text()),"parser_handoff":json.loads((out/"parser-handoff.json").read_text()),"scope":"GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_PSEUDOFUNCTOR_FACTORIZATION","exact_comparison_projection_all_sites":"PROVED" if ok else "NOT_CERTIFIED","unique_pseudofunctor_descent":"PROVED" if ok else "NOT_CERTIFIED","object_type_equivalence":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_weak_transformations_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","independent_ci":False,"merge_authority":False}
    receipt.update({"v644_r1_failure_replayed":True,"v644_r1_success_axioms_preserved":r1_axioms_preserved,"v644_r1_replay":r1_replay})
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
