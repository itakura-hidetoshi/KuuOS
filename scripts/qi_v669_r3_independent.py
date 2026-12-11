"""Independent certification of exact v6.69 R3. Replay archived patches and historical observations; no candidate regeneration or merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v669_r3_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="218d0efc48eedb0a91b2c7673a6b3039af2d7b33"
SB_TREE="045498bebcfbe00e65be9447dda7e21881e5421d"
SB_RUN=48760169180
SB_JOB=149897735621
SB_RUNNER=1000448258
SB_ART=16509848704
SB_SIZE=71019379
SB_DIG="f3003121d9d6bbc87d62e638083bb5b0e16caa12db950405fad67e43d6f18f7d"
SRC="23e452f08ec596b418a303d12081359eac00082a91f0bcf2ab3a0ba7018af94d"
BLOB="a3c9542e4e5065e8842a2bd2bfec7c1b787119a1"
DIRECT="a8965b51c7afe93c4a4d389bdc3f00ca46f77810024e6a746d167dadf0c5250e"
IMPORT="e149592cba2d1863e3a8544f38f2f5c6034b5dff9592ed0e76d73b55f200bac3"
LABEL="retain-r2-simp-repair-and-use-sequential-tactics"
PATCH="426816dbc449c7359998863a9d5eba0430691ca5c0d02d8713fe716f0c297658"
FIXED={
 "sandbox.json":"4a612ef309bbce899ccded74b69c43ccaf1cf475ce25407454c2280c9de19d99",
 "candidate-source.lean":SRC,
 "original-source.lean":h.R1_SOURCE_SHA,
 "r2-source.lean":h.R2_SOURCE_SHA,
 "inputs-before.json":"29c6ad2bb00767aaee52e9f70b79ebd15c80a08d54f61db3a5a381b7bca64501",
 "inventory.json":"82850af9a058792b82da9f8508ca68fdcb9728191adbe56fedb70bf1a93bda8d",
 "mcp.json":"ad90287c83b4eaf54364c38a723d7225d0c66a6288160649125edf6aac7f0839",
 "mcp-full.json":"85a184f4fb10a365f3aaff7316a5698637a98d5fee33149688aa7d34e21b2cfe",
 "parent-audit.json":"a64b1964d1d9d6964a46c23c2cc8938c270cf775267d129951dcb80206e70c1f",
 "r1-failure-replay.json":"cda8d492374e364a19773ba1002dd99946125c506d3213267731cfdca77f02b5",
 "r2-failure-replay.json":"9a9009673b181fdb3451e62e1eb00197b6e2e630604d55b3bae31fd65d1b97d3",
 "repair-selection.json":"0a4edd71c7b7e4b3432a8096213b4006c1a6a3acc51ad555961d8f532ac5b833",
 "codeai/synthesis-receipt.json":"7142585cfee1d5650ab3411c3b292223d89d31a1d1e2aea19ed9dc058b2e6707",
 "codeai/portfolio.json":"4609c11b8c03d9d0d8ff260bfb7d97228bea95f9ae50b1745bda446305da0971",
 "mcp-source.json":"2265bb98d9d8b5a3aee86dd639b52d8f9b3fcc9116b54ee9fa7dea31d25bebf1",
 "source-declaration-observations.json":"02384e176ecc8da4d8317343e0b395ebf807f14508c045d785e8cc7e1a5cd29a",
 "v668-parent-cert.json":"a5b1393c2a1e511a36d95d39c311463abaa92683093d6016ccfe97a36a4b3adb",
 "direct.json":"db570550be097a129dc7568d5bd4480f05d61c907eaf422772aba8f617f68639",
 "lake.json":"a6073501d4e618c54456b7c3dd04f27114f3d375c6cf7ece33580086d5578b10",
 "mcp-import.json":"a6d8085df01797548d91339651de2b2130514c9e777f6f8c16fc40a75ba56430"
}
def historical(root,out,head):
    p=T/"v669-r3-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v669-r3-sandbox-run.json");am=read(T/"v669-r3-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v669-r3-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v669-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==149 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v669/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==16 and len(th)==7,"INVENTORY")
        need(c["status"]=="QI_V669_R3_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        original=(CUR/h.SOURCE).read_bytes()
        need(original==b("original-source.lean") and digest(original)==h.R1_SOURCE_SHA and blob(CUR/h.SOURCE)==h.R1_SOURCE_BLOB,"ORIGINAL_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["failure_replayed"] and c["preserved_r1_axioms"]==16 and c["preserved_r2_axioms"]==16 and c["r2_failure_replayed"] and c["r2_source_sha256"]==h.R2_SOURCE_SHA and c["selected_candidate"]==LABEL and c["original_source_sha256"]==h.R1_SOURCE_SHA,"CODEAI_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1015 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==387 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==LABEL and sel["preserved_r1_axioms"]==16 and sel["preserved_r2_axioms"]==16,"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        failures=[q("r1-failure-replay.json"),q("r2-failure-replay.json")]
        for i,failure,count,expected_digest in ((1,failures[0],111,h.R1_ARCHIVE_SHA),(2,failures[1],119,h.R2_ARCHIVE_SHA)):
            name=f"v669-r{i}.zip"
            rr=z.read(name)
            need(rr==(T/name).read_bytes() and digest(rr)==expected_digest,"FAILURE_BYTES:"+name)
            with zipfile.ZipFile(io.BytesIO(rr)) as rz:
                rn=rz.namelist()
                need(len(rn)==len(set(rn))==count and rz.testzip() is None and failure["member_sha256"]=={n:digest(rz.read(n)) for n in rn},"FAILURE_CRC:"+name)
                need(failure["clean_axioms"]==axes,"RETAINED_AXES:"+name)
                if i==1:need(original==rz.read("qi-v669/candidate-source.lean"),"R1_SOURCE")
                else:
                    need(rz.read("v669-r1.zip")==z.read("v669-r1.zip") and rz.read("qi-v669/candidate-source.lean")==b("r2-source.lean"),"R2_NESTED_R1_AND_SOURCE")
        parent=z.read("v668-independent.zip")
        need(parent==(T/"v668-independent.zip").read_bytes() and digest(parent)=="2da35f035661d6c8faf202bc3001403b09f2068e99d96f94c5b3fbe85c3a7bdd","PARENT_ARCHIVE_BYTES")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            pn=pz.namelist()
            need(len(pn)==len(set(pn))==125 and pz.testzip() is None and pz.read("qi-v668/independent.json")==b("v668-parent-cert.json"),"PARENT_CRC_AND_RECEIPT")
        need(q("direct.json")==c["direct"] and q("lake.json")==c["lake"] and q("mcp-import.json")==c["mcp_import"],"SANDBOX_STAGE_RECEIPTS")
        for name in ("direct.log","lake-build.log","lake-import.log"):
            need(not h.h.BAD.search(b(name).decode()),"SANDBOX_LOG:"+name)
        need(digest(raw)==SRC and len(raw)==17858 and len(txt.splitlines())==290,"EXACT_SOURCE_BYTES")
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH,"PATCH_HASH")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=149,structured_mcp_count=8,axioms=axes,runner=runner,parent_archive_sha256=digest(parent)))
    return c,raw,ds,expected,pa,runner,failures
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.R2_HEAD and cmd(CUR,"git","rev-parse",h.R2_HEAD+"^{tree}")==h.R2_TREE and cmd(CUR,"git","rev-parse","HEAD~3")==h.R1_HEAD and cmd(CUR,"git","rev-parse",h.R1_HEAD+"^{tree}")==h.R1_TREE and cmd(CUR,"git","rev-parse","HEAD~4")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v669_r3_independent.py","A\t.github/workflows/qi-v669-r3-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v669_r3_codeai_sandbox.py")=="bdd91b9b435ff0d5bb8e4ea8e7ad79d657ce030a","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner,failures=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        full,terminal,replayed1,ex,oldpa=h.replay_r1(root,out,original,origds)
        _,_,replayed2,r2raw=h.replay_r2(root,out,original,origds,full,terminal,replayed1,ex,oldpa)
        need(json.loads(json.dumps(replayed1))==failures[0] and json.loads(json.dumps(replayed2))==failures[1] and ex==expected and oldpa["results"]==pa["results"] and digest(r2raw)==h.R2_SOURCE_SHA,"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(failure_replayed=True,r2_failure_replayed=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1_axioms=16,preserved_r2_axioms=16)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==387,"INDEPENDENT_PARENT_AXES")
        save(out/"inputs-before.json",current)
        need(not (root/h.SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(h.MOD)).exists(),"FRESH_CANDIDATE")
        write(root/h.SOURCE,raw)
        mp=h.h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md and mid==current and (root/h.SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(h.SOURCE)],out/"direct.log")
        aa,issues=audit(log,h.NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V669_DIRECT_FAILURE_LOG",log,flush=True)
        need(direct["passed"],"DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+h.MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+h.MOD+"\n"+"".join("#print axioms "+h.NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,h.NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(current["local"]));ole=root/".lake/build/lib/lean"/module_path(h.MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and not h.h.BAD.search(log+"\n"+il) and ole.is_file() and h.MOD in built and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"LAKE")
        individual=h.h.evaluate_import_mcp(root,ds,out,mp,ole,raw);receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th) and mp["theorems"]==sb["mcp"]["theorems"]
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/h.SOURCE).read_bytes()==raw
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=True,exact_source_reused=True,archived_patch_replayed=True,prior_failure_replayed=True)
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V669_R3_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V669_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V669_R3_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
