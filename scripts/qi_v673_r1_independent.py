"""Qi v6.73 R1 independent exact archived addition, no regeneration or merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v673_r1_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="16a92ebbbfee67cb344295ea12b2ac8e113ce108"
SB_TREE="2851a8109a3268e1932af5dacc509a9e14c1227e"
SB_RUN=48898010529
SB_JOB=150381487547
SB_RUNNER=1000448629
SB_ART=16582820308
SB_SIZE=479127353
SB_DIG="ce511f28e2272de5de8a3df954906ad5b8708c35beec827b448ac3d5b6366263"
SRC="8bad7b679f179f54f14070c9c0e5bed32c9b0ab389b96ab2f925dc54587952ff"
BLOB="c2c9082b26e4c03fecc1acb1f362b5d81fa14d5f"
DIRECT="6071af6397b07bf34f7e08128e511b0046dfdc3707d666ea16b1591e5fd47214"
IMPORT="34ab0656ee577e0c84afa9baa203fa86dbd61d177bc2498b6defdef874ba7063"
LABEL="aligned-interchange-witness-paths"
PATCH="f30b0a2ec1c8d7549849e1420a06d43781e86b47a74934699f9192bbdde88655"
FIXED={
  "sandbox.json": "9f7d5bd42457bd2b9e28159c0c74f6129d2ea23913db22e15d4c1623e9795f70",
  "candidate-source.lean": "8bad7b679f179f54f14070c9c0e5bed32c9b0ab389b96ab2f925dc54587952ff",
  "authored-proposal.lean": "8bad7b679f179f54f14070c9c0e5bed32c9b0ab389b96ab2f925dc54587952ff",
  "inputs-before.json": "0ed0d295c7495245a7b50ab75910c51464bb0391fa6738efb138a1414e0f77ce",
  "inventory.json": "f603ea868740d5f6b8ea9486aca072419b3a45c1f5fa28f93a4c2f4086af3007",
  "mcp.json": "e950dadc9da26b32dec50041d5e1d57d83a2683b02da465992a10948cbeaa50b",
  "mcp-full.json": "8afd6db3077dee26b62eb69d424b983506ab15af34672e56772653479defae1b",
  "mcp-source.json": "f7ebcbeaa19bdacc622975b4f394d688a2cc7313331cfe462e32b4ca24291e61",
  "source-declaration-observations.json": "ceba03dffbfe5006022b12830f7ca12c8f69deff429fc4a56f2b7e730767b5d3",
  "parent-audit.json": "bcae9266f71c8a9a230796f1f14a35d7d5253af8d9e9b1416afac3f5ac0760c6",
  "codeai/synthesis-receipt.json": "b6ebb51b80b60c242da6c08c0b18eb4b8b29e159cf061e19d13ce08ceb2f7eb6",
  "codeai/portfolio.json": "32135662311232730b098c818c4444abbcd5c3f34a189d6ca9e4852d03697dcc",
  "v672-parent-cert.json": "d695f246375ff930577e9e666fdc2e0ecec0ab66c55daa78c4202455bc626b49",
  "direct.json": "b57aca7b74a5721bf80aab621f861927085d5093e0cea8f2e44b90451d31107c",
  "lake.json": "bb944ffa922f2792cfef297b9d4277e818f7dfe11c117ed88f50a5706a9cb595",
  "mcp-import.json": "b7c96a5c560e57fad177d72faa1adc2ba828f45b6416dd03976cd2ace7455fff",
  "codeai/aligned-interchange-witness-paths/candidate.diff": "f30b0a2ec1c8d7549849e1420a06d43781e86b47a74934699f9192bbdde88655"
}
def historical(root,out,head):
    p=T/"v673-r1-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v673-r1-sandbox-run.json");am=read(T/"v673-r1-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v673-r1-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v673-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==200 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v673/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==7 and len(th)==2,"INVENTORY")
        need(c["status"]=="QI_V673_R1_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/h.SOURCE).read_bytes() and blob(CUR/h.SOURCE)==BLOB and digest(raw)==SRC and len(raw)==6364 and len(txt.splitlines())==132,"EXACT_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["codeai_provider"]=="bounded_authored_strategy_not_live_model" and c["selected_candidate"]==LABEL,"CODEAI_ADDITION")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1019 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==453 and sum(len(v["axioms"]) for v in pa["results"].values())==453 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        parent=z.read("v672-independent.zip")
        need(parent==(T/"v672-independent.zip").read_bytes() and digest(parent)=="a835b18e405f54837bfbfc1658a5e1826ed501b2ba0a9428d6f32bbcd9b0d0fb","PARENT_ARCHIVE_BYTES")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            pn=pz.namelist();need(len(pn)==len(set(pn))==185 and pz.testzip() is None and pz.read("qi-v672/independent.json")==b("v672-parent-cert.json"),"PARENT_CRC_AND_RECEIPT")
            ps=pz.read("v672-r1-sandbox.zip");need(digest(ps)=="a0ecdc9b190325a415119fa6c01d0221a5c4b4069ca768e03f00a5f185731c2a","PARENT_SANDBOX_BYTES")
            with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                sn=sz.namelist();need(len(sn)==len(set(sn))==186 and sz.testzip() is None and json.loads(pz.read("qi-v672/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
                ancestor=sz.read("v671-independent.zip")
                need(ancestor==z.read("v671-independent.zip")== (T/"v671-independent.zip").read_bytes() and digest(ancestor)=="42a8d8b06936cdfc09ec1c59abc3cc3ad8d2dc4c5cdf06390456d2b9a6472469","ANCESTOR_BYTES")
                with zipfile.ZipFile(io.BytesIO(ancestor)) as az:
                    an=az.namelist();need(len(an)==len(set(an))==181 and az.testzip() is None,"ANCESTOR_CRC")
                    previous=az.read("v671-r2-sandbox.zip")
                    need(digest(previous)=="95a08088eac7838af6f4250f3e7e550110f32431e727a2274bc7b2c07a1822d9","ANCESTOR_SANDBOX_BYTES")
                    with zipfile.ZipFile(io.BytesIO(previous)) as fz:
                        fn=fz.namelist();need(len(fn)==len(set(fn))==183 and fz.testzip() is None and json.loads(az.read("qi-v671/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"ANCESTOR_SANDBOX_MEMBERS")
                        f=fz.read("v671-r1.zip");need(digest(f)=="658313a7e7ede65ab5e0fa98ded0e132520e1dcf162ea459a6bbfccd4822733d","PRIOR_FAILURE_BYTES")
                        with zipfile.ZipFile(io.BytesIO(f)) as rz:
                            rn=rz.namelist();need(len(rn)==len(set(rn))==146 and rz.testzip() is None and json.loads(fz.read("qi-v671/r1-failure-replay.json"))["member_sha256"]=={n:digest(rz.read(n)) for n in rn},"PRIOR_FAILURE_MEMBERS")
        need(q("direct.json")==c["direct"] and q("lake.json")==c["lake"] and q("mcp-import.json")==c["mcp_import"],"SANDBOX_STAGE_RECEIPTS")
        for name in ("direct.log","lake-build.log","lake-import.log"):
            need(not h.h.BAD.search(b(name).decode()),"SANDBOX_LOG:"+name)
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH and not target.exists(),"PATCH_HASH_AND_ABSENT_TARGET")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(target_initially_absent=True,patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=200,structured_mcp_count=3,axioms=axes,runner=runner,parent_archive_sha256=digest(parent),prior_failure_sha256=digest(f)))
    return c,raw,ds,expected,pa,runner
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v673_r1_independent.py","A\t.github/workflows/qi-v673-r1-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v673_r1_sandbox.py")=="31c962840347f3a418494faec8b5d5724a93d522" and blob(CUR/".github/workflows/qi-v673-r1-sandbox.yml")=="3f686efb907fd994ec3f7766b0e4ae06ba014ba7","FIXED_SANDBOX_SCRIPT_AND_WORKFLOW")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==453,"INDEPENDENT_PARENT_AXES")
        receipt["historical_parent_failure_replayed"]=True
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
        if not direct["passed"]:print("QI_V673_DIRECT_FAILURE_LOG",log,flush=True)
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=True,exact_source_reused=True,archived_patch_replayed=True,prior_failure_replayed=receipt["historical_parent_failure_replayed"])
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V673_R1_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V673_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V673_R1_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
