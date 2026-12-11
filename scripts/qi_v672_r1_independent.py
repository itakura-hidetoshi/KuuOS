"""Qi v6.72 R1 independent exact archived addition, no regeneration or merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v672_r1_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="eda8fd466caf181bf0ddcda48f867e5885db3d90"
SB_TREE="e4849e434b2c40d042802bee33753c86539a37c7"
SB_RUN=48871063792
SB_JOB=150287367677
SB_RUNNER=1000448390
SB_ART=16568801214
SB_SIZE=159575242
SB_DIG="a0ecdc9b190325a415119fa6c01d0221a5c4b4069ca768e03f00a5f185731c2a"
SRC="293a7ea561380bfca601ec2caabf22a6e950d261b06aa34798d18374e94eeb81"
BLOB="7dcf2cf38ca7b547c6b9278b7c21347cbbc19293"
DIRECT="e24cc9065460a5f3fe7400c3d1e51e26f9276e7351d4356dfb30b381f19ae983"
IMPORT="d0bd9b5e90f5b53ac71badf391583491604383f9f45ed51b8981eccf7f011ea8"
LABEL="explicit-horizontal-input-witness"
PATCH="163d64cdbbacbe5b7a7069ce13c1a9440c340e98e55ce647599a82482404adbc"
FIXED={
 "sandbox.json":"76479bdfb35821a7da8f84e32163aa476366c3ee45e3cf5616d5382498237b15",
 "candidate-source.lean":SRC,
 "authored-proposal.lean":SRC,
 "inputs-before.json":"53b0d7bf2156158575a4fb9c4f1546a3ceabb4434db431cf9e06d99d1ba05551",
 "inventory.json":"4475607ec50e42bbcd37161ca8ab7f30b78f1d4e4240897209c435602b161212",
 "mcp.json":"fd07e5932bd36618aac18ec7bdf106715cea93d7a0dc16ebffd4a06c69e40ac7",
 "mcp-full.json":"16aa7ffa8cc9b78a43c9dd9c08813117a7f0e93533a59849da588a268f6c9485",
 "mcp-source.json":"cb7197e58778195228d16c5a25da4a8a4e617256964752717c759a5ed4ee09fe",
 "source-declaration-observations.json":"bc65bb58a618531250fb8ad1060e3ef1835f7a91f245aff1d5aa2553949abeb3",
 "parent-audit.json":"61769be510e5c43e931553ec9927c968c11ea591ab2c756076106c77b31d10a2",
 "codeai/synthesis-receipt.json":"b825125a93f90f551e34667d2654bd9a1e235903167deaa5364426f668ab2514",
 "codeai/portfolio.json":"291555331da3fde4b62242553baa264e0997a2b3480638e0cfc3b2ebe9df7540",
 "v671-parent-cert.json":"9cdf42ebd70bf9a5fb92f0eb5e1024eacc75cfc25ddbc81a386d9a594a1a36fd",
 "direct.json":"4d85dcf250cab05a91e45fca6997d74339d0525a8579b82d28cee54b92866b1a",
 "lake.json":"8ce2ac831ae10b15823eb8b40adad7a1b186396afe550275cff089351e7bc5d2",
 "mcp-import.json":"dd33822aefce17f3894b586d7b37d3a95e3ba6f63f4781394f8611d63ba6b20a",
 "codeai/"+LABEL+"/candidate.diff":PATCH
}
def historical(root,out,head):
    p=T/"v672-r1-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v672-r1-sandbox-run.json");am=read(T/"v672-r1-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v672-r1-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v672-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==186 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v672/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==9 and len(th)==5,"INVENTORY")
        need(c["status"]=="QI_V672_R1_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/h.SOURCE).read_bytes() and blob(CUR/h.SOURCE)==BLOB and digest(raw)==SRC and len(raw)==7128 and len(txt.splitlines())==144,"EXACT_SOURCE")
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
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1018 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==444 and sum(len(v["axioms"]) for v in pa["results"].values())==444 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        parent=z.read("v671-independent.zip")
        need(parent==(T/"v671-independent.zip").read_bytes() and digest(parent)=="42a8d8b06936cdfc09ec1c59abc3cc3ad8d2dc4c5cdf06390456d2b9a6472469","PARENT_ARCHIVE_BYTES")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            pn=pz.namelist();need(len(pn)==len(set(pn))==181 and pz.testzip() is None and pz.read("qi-v671/independent.json")==b("v671-parent-cert.json"),"PARENT_CRC_AND_RECEIPT")
            ps=pz.read("v671-r2-sandbox.zip");need(digest(ps)=="95a08088eac7838af6f4250f3e7e550110f32431e727a2274bc7b2c07a1822d9","PARENT_SANDBOX_BYTES")
            with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                sn=sz.namelist();need(len(sn)==len(set(sn))==183 and sz.testzip() is None and json.loads(pz.read("qi-v671/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
                f=sz.read("v671-r1.zip");need(digest(f)=="658313a7e7ede65ab5e0fa98ded0e132520e1dcf162ea459a6bbfccd4822733d","PRIOR_FAILURE_BYTES")
                with zipfile.ZipFile(io.BytesIO(f)) as fz:
                    fn=fz.namelist();need(len(fn)==len(set(fn))==146 and fz.testzip() is None and json.loads(sz.read("qi-v671/r1-failure-replay.json"))["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"PRIOR_FAILURE_MEMBERS")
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
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=186,structured_mcp_count=6,axioms=axes,runner=runner,parent_archive_sha256=digest(parent),prior_failure_sha256=digest(f)))
    return c,raw,ds,expected,pa,runner
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v672_r1_independent.py","A\t.github/workflows/qi-v672-r1-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v672_r1_sandbox.py")=="92a7261213c3b901442428a4010c22eaa82c501f" and blob(CUR/".github/workflows/qi-v672-r1-sandbox.yml")=="7cbb3478d581f5c809161f93b12a3eb57efb7283","FIXED_SANDBOX_SCRIPT_AND_WORKFLOW")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==444,"INDEPENDENT_PARENT_AXES")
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
        if not direct["passed"]:print("QI_V672_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V672_R1_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V672_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V672_R1_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
