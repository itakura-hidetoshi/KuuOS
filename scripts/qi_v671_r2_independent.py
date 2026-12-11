"""Independent exact-source certification of Qi v6.71 R2. No regeneration. Retain strict Kuu source boundaries and failure evidence; no merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v671_r2_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="8822024393b74acfa855876aed759faefc823c76"
SB_TREE="775db1065bfed28dc84f7c6bd754381f9383e091"
SB_RUN=48797761715
SB_JOB=150027349761
SB_RUNNER=1000448349
SB_ART=16530406247
SB_SIZE=79613259
SB_DIG="95a08088eac7838af6f4250f3e7e550110f32431e727a2274bc7b2c07a1822d9"
SRC="9eace8eda4f19610bdc8133931432180b3be58264dfc9747976f55c3733522d3"
BLOB="b104b00e1521fdf935327125eb56c17bfe3dd990"
DIRECT="acf580d45c567fc5609be6b3aea0abba191ab2c1c187204ce42b79f145f2f7d8"
IMPORT="92790e35bb2d7c89f60dc4ac60aaed62b7ed53a172a96aeb42ad100a7204edd5"
LABEL="explicit-typed-iff-composition"
PATCH="3c3987a8b3e45aef1eaae56482a5ac0bef1ca125ab055bf615d442d146a2d290"
FIXED={
 "sandbox.json":"aa182830bf4b496fbfe28c8c08fd331cd3f97975618e16a2463087f046ab2583",
 "candidate-source.lean":SRC,
 "original-source.lean":h.R1_SOURCE_SHA,
 "inputs-before.json":"429b4804ab11a5682052a76be087a62e4330bc6d8a37d6a9d0bcd558d9a48500",
 "inventory.json":"20c9fba1daed23b45fc0bd557014d0990c84814e468415695e2aa0d11af70405",
 "mcp.json":"fd8924d301e7cdb2295efda4531b22e5cf8b3c769ca7d2687391c86c9f4c7a7a",
 "mcp-full.json":"fefaedf8d88ce52ec20585efb5386cff9300d45ee07ea048458b711278e3a5eb",
 "mcp-source.json":"58f0b1ffe28ea08f305d16353b372f480464636aa632816497a8454f5da431a7",
 "source-declaration-observations.json":"532a84a0c0c52b3511f6c0875516d370938b95208753a7ef2d3b593f1e38485b",
 "parent-audit.json":"24525a62b1aa0b1314aec44809ac9491f955ca00ee6195be2d1b5d0fd98d99b4",
 "r1-failure-replay.json":"17170f969e82512ab84202371f1a1ff57c3d0a1d9c13e38e3e92512b5a885a37",
 "repair-selection.json":"2ff21e81c1f8ded0bd494c8e5d3e34d025b4d0ca94f2322722897fa0843a56a0",
 "codeai/synthesis-receipt.json":"91cd62bd6053b86669d645835f0ad587268a1d9ab6d6738027713dd5f15a6ba5",
 "codeai/portfolio.json":"bbd6513ddc2ab23f9d75c5c74a3e3bf50fdd07e810e1dc394d22983b3657f591",
 "v670-parent-cert.json":"21293e1a402dc18d038efa80ca639ee9a3d43fa32843960df5b672ac77505c07",
 "direct.json":"866de3bf112efd3429017c7a4eb488b6d47f36a78e7085c2110dae1516a69375",
 "lake.json":"21e0dc662a11cb9fb8d21f340f59cd518de8d6c1a8de2954845fc3c0ed95d523",
 "mcp-import.json":"1edd8357e506f5fd931645d36738ed4ab24875d8740ef3311611f89f62130481",
 "codeai/"+LABEL+"/candidate.diff":PATCH
}
def historical(root,out,head):
    p=T/"v671-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v671-r2-sandbox-run.json");am=read(T/"v671-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v671-r2-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v671-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==183 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v671/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==29 and len(th)==14,"INVENTORY")
        need(c["status"]=="QI_V671_R2_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        original=(CUR/h.SOURCE).read_bytes()
        need(original==b("original-source.lean") and digest(original)==h.R1_SOURCE_SHA and blob(CUR/h.SOURCE)==h.R1_SOURCE_BLOB,"ORIGINAL_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["failure_replayed"] and c["preserved_r1_axioms"]==28 and c["r1_forbidden_axioms_cleared"] and c["selected_candidate"]==LABEL and c["original_source_sha256"]==h.R1_SOURCE_SHA,"CODEAI_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1017 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==415 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==LABEL and sel["preserved_r1_axioms"]==28 and sel["r1_forbidden_axioms_cleared"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        failure=q("r1-failure-replay.json")
        rr=z.read("v671-r1.zip")
        need(rr==(T/"v671-r1.zip").read_bytes() and digest(rr)==h.R1_ARCHIVE_SHA,"R1_FAILURE_BYTES")
        with zipfile.ZipFile(io.BytesIO(rr)) as rz:
            rn=rz.namelist()
            need(len(rn)==len(set(rn))==146 and rz.testzip() is None and failure["member_sha256"]=={n:digest(rz.read(n)) for n in rn},"R1_FAILURE_CRC")
            need(original==rz.read(pref+"candidate-source.lean"),"R1_SOURCE")
            parent=rz.read("v670-independent.zip")
            need(parent==(T/"v670-independent.zip").read_bytes() and digest(parent)=="fb6927fec3cb8fca898965acf934f37620fa33130e381bc053e6d89e39a8210d","PARENT_ARCHIVE_BYTES")
            with zipfile.ZipFile(io.BytesIO(parent)) as pz:
                pn=pz.namelist()
                need(len(pn)==len(set(pn))==155 and pz.testzip() is None and pz.read("qi-v670/independent.json")==b("v670-parent-cert.json"),"PARENT_CRC_AND_RECEIPT")
                ps=pz.read("v670-r2-sandbox.zip")
                need(digest(ps)=="50455590e1e0b6ddc87b0e43d154140baeaf5eadcf45e576bdc65b73a7c92960" and ps==(T/"v670-r2-sandbox.zip").read_bytes(),"PARENT_SANDBOX_BYTES")
                with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                    sn=sz.namelist()
                    need(len(sn)==len(set(sn))==157 and sz.testzip() is None and json.loads(pz.read("qi-v670/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
        need(len(failure["clean_axioms"])==28 and all(axes[n]==v for n,v in failure["clean_axioms"].items()) and set(failure["forbidden_axioms"])==set(h.R1_FORBIDDEN) and all(set(axes[n])<=AX for n in h.R1_FORBIDDEN),"R1_RETAINED_AND_CLEARED_AXES")
        need(q("direct.json")==c["direct"] and q("lake.json")==c["lake"] and q("mcp-import.json")==c["mcp_import"],"SANDBOX_STAGE_RECEIPTS")
        for name in ("direct.log","lake-build.log","lake-import.log"):
            need(not h.h.BAD.search(b(name).decode()),"SANDBOX_LOG:"+name)
        need(digest(raw)==SRC and len(raw)==13772 and len(txt.splitlines())==310,"EXACT_SOURCE_BYTES")
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH,"PATCH_HASH")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=183,structured_mcp_count=15,axioms=axes,runner=runner,parent_archive_sha256=digest(parent)))
    return c,raw,ds,expected,pa,runner,failure
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.R1_HEAD and cmd(CUR,"git","rev-parse",h.R1_HEAD+"^{tree}")==h.R1_TREE and cmd(CUR,"git","rev-parse","HEAD~3")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v671_r2_independent.py","A\t.github/workflows/qi-v671-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v671_r2_codeai_sandbox.py")=="11f3ea91b6242bee4c4d72916fc3f904e00f52c1","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner,failure=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        _,_,replayed,ex,oldpa=h.replay_r1(root,out,original,origds)
        need(json.loads(json.dumps(replayed))==failure and ex==expected and oldpa["results"]==pa["results"],"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(failure_replayed=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1_axioms=28,r1_forbidden_axioms_cleared=True)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==415,"INDEPENDENT_PARENT_AXES")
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
        if not direct["passed"]:print("QI_V671_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V671_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V671_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V671_R2_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
