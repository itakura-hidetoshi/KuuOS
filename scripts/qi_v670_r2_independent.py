"""Independent exact-source certification of Qi v6.70 R2. No regeneration. Retain strict Kuu source boundaries and failure evidence; no merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v670_r2_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="fa9ddc5ebe8deda017f7538ea062f48e6108eb9e"
SB_TREE="5b560ba9e1ac3597701eec85ffa596542d226f9c"
SB_RUN=48775215579
SB_JOB=149949239987
SB_RUNNER=1000448306
SB_ART=16519831638
SB_SIZE=75091961
SB_DIG="50455590e1e0b6ddc87b0e43d154140baeaf5eadcf45e576bdc65b73a7c92960"
SRC="f85d4cb90dd5855317958c48a58a0a36b258184ba6071a638a042569e19aaaf9"
BLOB="90228708170ca351e347b0f84bf4bc82aac04055"
DIRECT="e8518a7a326f18c3c4e192bded6b69da6e4c87eb7fc37702ff376fb2c9ededc5"
IMPORT="4391eef90caf8363aefecdba6bda5244332796d9872580e1be7e314520e4b46c"
LABEL="doc-order-and-typed-structure-eta"
PATCH="7c680a46567fa1655aa25a430d811abd057c3ebc93269626b6da4e7b44d1d800"
FIXED={
 "sandbox.json":"51d68b6ae2e61976ae9bde3c0f81fa11737a412218cbddd27f8757db7a30a811",
 "candidate-source.lean":SRC,
 "original-source.lean":h.R1_SOURCE_SHA,
 "inputs-before.json":"340a3a0042863da9e097256817fdeda29f7ff7c5819ae2d1670aa40bf8c78714",
 "inventory.json":"4539edac3a0512c2876768287c7db9219101728b1df3daf28bf9364761c73453",
 "mcp.json":"55e1693c870efde9cd5f76afc186da85a9553a66b7a51ba8a0f73b6468600808",
 "mcp-full.json":"48f869c1511e72a396e639570148bcb38fbc26bc8977f8a770872c20d7b299b7",
 "mcp-source.json":"a70f31310807b98ead0e32b07351fdba4a42fd8eb330fb2da164cdbfed0ffd2f",
 "source-declaration-observations.json":"542047f8b932a220319ee3ddffa4a2a9ed5f0b9ce420e7566e1a4d116cae6094",
 "parent-audit.json":"132b381e0638b36080f2bcb353cf7d8f62d12c4fc56280d80c38387856cd1b40",
 "r1-failure-replay.json":"abfbd1bed18e1377f55433c996236c90ec663f4c166f798f7ceefc7672968ec6",
 "repair-selection.json":"fa3a6c37521b67a8ae3ec20515176278a816cee7148b5277f2d23161588cf609",
 "codeai/synthesis-receipt.json":"ce7bf6ad8c0a0e26fbab55ae5dae32a4bc02a2f50d785ac813b27e4191197212",
 "codeai/portfolio.json":"ae79a3bcb5e7f945eca51721de54d3db9fd4c17b03d1a0ad6f14da80e037ec9f",
 "v669-parent-cert.json":"c96ab5910f33358f242158adb8b10b72ea16743eb0728fd85c472bc9601f0d40",
 "direct.json":"b2774c89dc90710614dd143235ff729283b4c9abb548ee4593e113f251ac649e",
 "lake.json":"58f709dc0794d394bde53ac4aa97dfb3d45db8ecb3e8c64fd083e2cb9b6e7f42",
 "mcp-import.json":"81faa84096a2bca05d263855e801d920a54880e0ce607767fd33cffbfb7acb7b",
 "codeai/"+LABEL+"/candidate.diff":PATCH
}
def historical(root,out,head):
    p=T/"v670-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v670-r2-sandbox-run.json");am=read(T/"v670-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v670-r2-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v670-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==157 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v670/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==12 and len(th)==6,"INVENTORY")
        need(c["status"]=="QI_V670_R2_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        original=(CUR/h.SOURCE).read_bytes()
        need(original==b("original-source.lean") and digest(original)==h.R1_SOURCE_SHA and blob(CUR/h.SOURCE)==h.R1_SOURCE_BLOB,"ORIGINAL_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["failure_replayed"] and c["preserved_r1_axioms"]==10 and c["r1_forbidden_axioms_cleared"] and c["selected_candidate"]==LABEL and c["original_source_sha256"]==h.R1_SOURCE_SHA,"CODEAI_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1016 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==403 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==LABEL and sel["preserved_r1_axioms"]==10 and sel["r1_forbidden_axioms_cleared"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        failure=q("r1-failure-replay.json")
        rr=z.read("v670-r1.zip")
        need(rr==(T/"v670-r1.zip").read_bytes() and digest(rr)==h.R1_ARCHIVE_SHA,"R1_FAILURE_BYTES")
        with zipfile.ZipFile(io.BytesIO(rr)) as rz:
            rn=rz.namelist()
            need(len(rn)==len(set(rn))==128 and rz.testzip() is None and failure["member_sha256"]=={n:digest(rz.read(n)) for n in rn},"R1_FAILURE_CRC")
            need(original==rz.read(pref+"candidate-source.lean"),"R1_SOURCE")
            parent=rz.read("v669-independent.zip")
            need(parent==(T/"v669-independent.zip").read_bytes() and digest(parent)=="5c49fba49a5ed69d7baa0caab879d12821b09b3d804177fc2ed7ed73c1f1ec0c","PARENT_ARCHIVE_BYTES")
            with zipfile.ZipFile(io.BytesIO(parent)) as pz:
                pn=pz.namelist()
                need(len(pn)==len(set(pn))==144 and pz.testzip() is None and pz.read("qi-v669/independent.json")==b("v669-parent-cert.json"),"PARENT_CRC_AND_RECEIPT")
                ps=pz.read("v669-r3-sandbox.zip")
                need(digest(ps)=="f3003121d9d6bbc87d62e638083bb5b0e16caa12db950405fad67e43d6f18f7d" and ps==(T/"v669-r3-sandbox.zip").read_bytes(),"PARENT_SANDBOX_BYTES")
                with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                    sn=sz.namelist()
                    need(len(sn)==len(set(sn))==149 and sz.testzip() is None and json.loads(pz.read("qi-v669/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
        need(len(failure["clean_axioms"])==10 and all(axes[n]==v for n,v in failure["clean_axioms"].items()) and set(failure["forbidden_axioms"])==set(h.R1_FORBIDDEN) and all(set(axes[n])<=AX for n in h.R1_FORBIDDEN),"R1_RETAINED_AND_CLEARED_AXES")
        need(q("direct.json")==c["direct"] and q("lake.json")==c["lake"] and q("mcp-import.json")==c["mcp_import"],"SANDBOX_STAGE_RECEIPTS")
        for name in ("direct.log","lake-build.log","lake-import.log"):
            need(not h.h.BAD.search(b(name).decode()),"SANDBOX_LOG:"+name)
        need(digest(raw)==SRC and len(raw)==7799 and len(txt.splitlines())==177,"EXACT_SOURCE_BYTES")
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH,"PATCH_HASH")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=157,structured_mcp_count=7,axioms=axes,runner=runner,parent_archive_sha256=digest(parent)))
    return c,raw,ds,expected,pa,runner,failure
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.R1_HEAD and cmd(CUR,"git","rev-parse",h.R1_HEAD+"^{tree}")==h.R1_TREE and cmd(CUR,"git","rev-parse","HEAD~3")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v670_r2_independent.py","A\t.github/workflows/qi-v670-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v670_r2_codeai_sandbox.py")=="249cfb5b9e9bf29f872556810c4d8901f04f4235","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner,failure=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        _,_,replayed,ex,oldpa=h.replay_r1(root,out,original,origds)
        need(json.loads(json.dumps(replayed))==failure and ex==expected and oldpa["results"]==pa["results"],"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(failure_replayed=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1_axioms=10,r1_forbidden_axioms_cleared=True)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==403,"INDEPENDENT_PARENT_AXES")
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
        if not direct["passed"]:print("QI_V670_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V670_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V670_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V670_R2_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
