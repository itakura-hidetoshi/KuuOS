"""Qi v6.74 R3 independent attempt 2, exact archived addition and scope failure replay."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v674_r3_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="7b4e953a03bd90817665b86d9e6c2c378bc48ca1"
SB_TREE="7581946dcdb47d2b31e57d42187eb09e4e40ddb0"
SB_RUN=48916484557
SB_JOB=150444647213
SB_RUNNER=1000448870
SB_ART=16591329735
SB_SIZE=8625497
SB_DIG="14f77d01fd06c53c4779615460f09caeec18647e5b625af00db680a0e23f0d54"
SRC="da39415a052b3b7d16868861ce4188049200ec46d9ed5271a29088f81daabf60"
BLOB="c5971dcbdaf83828b6df62e094144bf8d1472082"
DIRECT="2cf7aa2afd33314b8e572a5c3e297d491ed29a5d19870835fc5c03f9a11dd01c"
IMPORT="17a2d816d37116587a7e571a3eeac88115fa24ce1d15c1cae7791f9e2831208f"
LABEL="native-five-sequential-strict-presentation"
PATCH="187f9963245220b66302221a83cce7efa00eb7d9e10e197ca13832c6a4345a6f"
FIXED={
  "sandbox.json": "bf76f9ba4daabd69b731f0385fb1240ddbaac97687a4fdf96fa6854446bd2191",
  "candidate-source.lean": "da39415a052b3b7d16868861ce4188049200ec46d9ed5271a29088f81daabf60",
  "authored-proposal.lean": "da39415a052b3b7d16868861ce4188049200ec46d9ed5271a29088f81daabf60",
  "inputs-before.json": "f26e2127e847f65260949aed67524f7a5eefb9c7818c96be0e788d658fd1e011",
  "inventory.json": "33a89f4d002fed88dfca9741eef7b1dbaec5edd877f79f614cded3f6f90ed1c4",
  "mcp.json": "a32e3fac6bae15cd53e940fdcb7c86e399e57bb30086b0089aac83dbc5e2232f",
  "mcp-full.json": "242da5209c2a744af86a9e6a4493f4980f0b1d06290d8895ceafbc62aa748fe3",
  "mcp-source.json": "f93a2ae2eb727cc4e5b003cdbb2c81392942298a5cd1a35e67233492291a9d0a",
  "source-declaration-observations.json": "5927ccc4f08c2226e854a834987a0ce4b4c21511d8018435b4779e08954093f8",
  "parent-audit.json": "2a4c0105f0d4247ac6f9ccd552aa5c91c3315876cd1c9b6adbe5f75597811c02",
  "codeai/synthesis-receipt.json": "a671319e5ecd097fb166f5e5cc4787fcd7a7e381cc644e674ad523d9e3eedc9c",
  "codeai/portfolio.json": "a71eb3da9ceeaf121422e7d139587841e5a91fe4101324bade840d3861123df3",
  "v673-parent-cert.json": "551f5a143c06b8d6cc12fcf2d8d4e8254ca1beafad78f495b60cedb4b54a9784",
  "v673-parent-archive-audit.json": "1463a7731365193dd77ffd50b92fbf43500b440efd9b54a529d0019ba1664af9",
  "direct.json": "898d21efb8e8b8958510262c708fdd800d711be8ebc7910b31955162fe47c740",
  "lake.json": "a6e2e1cc4816abfd0f5566994255b030ccaff3e368ce741b93fe4ea49178afe1",
  "mcp-import.json": "97e1599caf7691857c51487d52c8313b8c8156d9003b24dd9ffecc0058b5c5e4",
  "r1-failure-replay.json": "cc8820666846138f938aafbc75c48bce4d2fae45cbf31db67a8561876d688026",
  "r2-failure-replay.json": "e137c7c8664196d7a4d146e855e11c539a5f8c83f63fb46e4208cf045ea3f2f2",
  "r1-failure-cert.json": "dca0f8bcee7de31e7168db474bdacf76ec43cb2177a72831075f4dc893a7a624",
  "r2-failure-cert.json": "670ed0e3d874ea01f2029e43396e2cf42175b628e45196c1642e3db8995611ff",
  "codeai/native-five-sequential-strict-presentation/candidate.diff": "187f9963245220b66302221a83cce7efa00eb7d9e10e197ca13832c6a4345a6f"
}
def historical(root,out,head):
    p=T/"v674-r3-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v674-r3-sandbox-run.json");am=read(T/"v674-r3-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v674-r3-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v674-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==238 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v674/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==22 and len(th)==10,"INVENTORY")
        need(c["status"]=="QI_V674_R3_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/h.SOURCE).read_bytes() and blob(CUR/h.SOURCE)==BLOB and digest(raw)==SRC and len(raw)==10132 and len(txt.splitlines())==223,"EXACT_SOURCE")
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
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1020 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==460 and sum(len(v["axioms"]) for v in pa["results"].values())==460 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        # All prior huge archives remain fixed at their original artifact IDs.
        # Parent recovery below fetches, hashes, and reaudits those exact bytes.
        parent=z.read("v673-archive-audit.zip")
        need(parent==(T/"v673-archive-audit.zip").read_bytes() and digest(parent)=="2f80e8d96d3b406dfba3b9d957d7472bacc1207d08e954f3b227bed44effa3da","PARENT_COMPACT_BYTES")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            pn=pz.namelist();need(len(pn)==len(set(pn))==20 and pz.testzip() is None and pz.read("independent.json")==b("v673-parent-cert.json"),"PARENT_COMPACT_RECEIPT")
            ar=json.loads(pz.read("audit-receipt.json"))
            need(ar==q("v673-parent-archive-audit.json") and ar["status"]=="QI_V673_R1_ARCHIVE_AUDIT_GREEN" and ar["archive_sha256"]=="f4a2b7be793d5c8e62765b3e2291627a122f6844c9768648d1f08d132b6d569e" and ar["independent_crc_count"]==199 and ar["sandbox_crc_count"]==200,"PARENT_ARCHIVE_RECEIPT")
        need(c["r1_failure_replayed"] and c["r2_failure_replayed"] and c["r1_forbidden_axioms_cleared"] and c["preserved_r1_clean_axioms"]==20 and c["preserved_r2_axioms"]==22,"REPAIR_LINEAGE")
        failure_records={}
        for label,count,dig in (("r1",199,"33bf2b151f38977202d20fa46f995ba29e2e41e8ba9c0187c01d6c71c2897107"),("r2",208,"bd16442c3d7739b5029c0429e93dc0faf8780ab51fc6d551d9c2a9484d4aa000")):
            name="v674-"+label+"-failure.zip";f=z.read(name)
            need(f==(T/name).read_bytes() and digest(f)==dig,"FAILURE_BYTES:"+label)
            rec=q(label+"-failure-replay.json")
            with zipfile.ZipFile(io.BytesIO(f)) as fz:
                fn=fz.namelist();need(len(fn)==len(set(fn))==count and fz.testzip() is None and rec["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"FAILURE_MEMBERS:"+label)
                need(fz.read(pref+"sandbox.json")==b(label+"-failure-cert.json"),"FAILURE_CERT:"+label)
                if label=="r2":
                    need(fz.read("v674-r1-failure.zip")==z.read("v674-r1-failure.zip"),"NESTED_R1")
            need(all(axes[n]==v for n,v in rec["clean_axioms"].items()),"FAILURE_CLEAN:"+label)
            failure_records[label]={"replay":rec,"cert":q(label+"-failure-cert.json")}
        need(len(failure_records["r1"]["replay"]["clean_axioms"])==20 and failure_records["r2"]["replay"]["clean_axioms"]==axes,"REPAIR_AXIOMS")
        save(out/"historical-failure-records.json",failure_records)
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
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=238,structured_mcp_count=11,axioms=axes,runner=runner,parent_compact_sha256=digest(parent),parent_archive_sha256=ar["archive_sha256"],r1_failure_sha256="33bf2b151f38977202d20fa46f995ba29e2e41e8ba9c0187c01d6c71c2897107",r2_failure_sha256="bd16442c3d7739b5029c0429e93dc0faf8780ab51fc6d551d9c2a9484d4aa000"))
    return c,raw,ds,expected,pa,runner
def replay_independent_scope_failure(out):
    """Bind the original failed independent run and reproduce its scope mismatch."""
    p=T/"v674-independent-r1-failure.zip"
    dig="80e5bbe5c48ece2bf2204943e3746d76b021b626a9d65c66fbbf85eaf7ec89a3"
    bad="4ea9f755d898b33afd59c1daede1e574395cb391"
    bad_tree="3820e823628603aad94ff196f198ff3eaaa742a0"
    need(p.stat().st_size==15149506 and sha(p)==dig,"INDEPENDENT_R1_ARCHIVE")
    r=read(T/"v674-independent-r1-failure-run.json")
    a=read(T/"v674-independent-r1-failure-artifact.json")
    need(r["id"]==48921078853 and r["head_sha"]==bad and r["status"]=="completed" and r["conclusion"]=="failure","INDEPENDENT_R1_RUN")
    need(a["id"]==16593796637 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==bad and a["size_in_bytes"]==15149506 and a["digest"]=="sha256:"+dig and not a["expired"],"INDEPENDENT_R1_ARTIFACT")
    need(cmd(CUR,"git","rev-parse",bad+"^")==SB and cmd(CUR,"git","rev-parse",bad+"^{tree}")==bad_tree,"INDEPENDENT_R1_ANCESTRY")
    old_script="scripts/qi_v674_r3_independent.py"
    old_workflow=".github/workflows/qi-v674-r3-independent.yml"
    need(cmd(CUR,"git","rev-parse",bad+":"+old_script)=="93d1cfb42e35e4f75b78027f9d301076f44b1722" and cmd(CUR,"git","rev-parse",bad+":"+old_workflow)=="d28805f046d84da26054f2f566b25f3329076e23","INDEPENDENT_R1_SOURCE")
    actual=set(cmd(CUR,"git","diff","--name-status",SB,bad).splitlines())
    wrong={"A\t"+old_script,"A\t.github/workflows/qi-v673-r1-independent.yml"}
    need(actual=={"A\t"+old_script,"A\t"+old_workflow} and actual!=wrong,"INDEPENDENT_R1_SCOPE_MISMATCH")
    oldtext=subprocess.check_output(["git","show",bad+":"+old_script],cwd=CUR,text=True)
    need("        allowed={\"A\\tscripts/qi_v674_r3_independent.py\",\"A\\t.github/workflows/qi-v673-r1-independent.yml\"}" in oldtext,"INDEPENDENT_R1_STALE_ALLOWLIST")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist()
        need(len(ns)==len(set(ns))==111 and z.testzip() is None,"INDEPENDENT_R1_CRC")
        rb=z.read("qi-v674/independent.json")
        need(digest(rb)=="1ebf62a4f26adb308946f2b145596ad78a0cc5cad5175b6840443bdf4cb09cfa","INDEPENDENT_R1_RECEIPT_HASH")
        c=json.loads(rb)
        need(c["status"]=="HOLD" and c["obstruction"]=="RuntimeError('INDEPENDENT_SCOPE')" and c["head"]==bad and c["tree"]==bad_tree and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["run"]==r["id"] and c["source_blob"]==BLOB and c["source_sha256"]==SRC and not c["independent_ci"] and not c["merge_authority"] and not c["candidate_regenerated"] and "mcp" not in c and "direct" not in c,"INDEPENDENT_R1_RECEIPT")
        archived=z.read("v674-r3-sandbox.zip")
        need(archived==(T/"v674-r3-sandbox.zip").read_bytes() and digest(archived)==SB_DIG,"INDEPENDENT_R1_FIXED_SANDBOX")
        save(out/"independent-r1-failure-replay.json",dict(archive_sha256=dig,artifact=a["id"],head=bad,crc_count=111,member_sha256={n:digest(z.read(n)) for n in ns},failure_receipt=c,expected_old_scope=sorted(wrong),actual_old_scope=sorted(actual),sandbox_sha256=SB_DIG,scope_failure_reproduced=True,lean_candidate_unchanged=True))
    return True

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v674_r3_independent_r2.py","A\t.github/workflows/qi-v674-r3-independent-r2.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v674_r3_sandbox.py")=="ce170f6cfec9be51c7021ce6a070b806e692ba89" and blob(CUR/".github/workflows/qi-v674-r3-sandbox.yml")=="24782bc27c85c59ffeddf10271889da55383ccd8","FIXED_SANDBOX_SCRIPT_AND_WORKFLOW")
        receipt["prior_independent_scope_replayed"]=replay_independent_scope_failure(out)
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==460,"INDEPENDENT_PARENT_AXES")
        # Re-evaluate the archived diagnostics and exact source repairs independently.
        r1_clean,r2_axes=h.replay_r2(root,out,txt,ds,current,parent)
        observed=read(out/"historical-failure-records.json")
        for label in ("r1","r2"):
            need(read(out/(label+"-failure-replay.json"))==observed[label]["replay"] and read(out/(label+"-failure-cert.json"))==observed[label]["cert"],"INDEPENDENT_REPAIR_REPLAY:"+label)
        need(len(r1_clean)==20 and r2_axes==sb["mcp"]["axioms"],"INDEPENDENT_REPAIR_AXIOMS")
        receipt["r1_failure_replayed"]=True
        receipt["r2_failure_replayed"]=True
        receipt["preserved_r1_clean_axioms"]=len(r1_clean)
        receipt["preserved_r2_axioms"]=len(r2_axes)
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
        if not direct["passed"]:print("QI_V674_DIRECT_FAILURE_LOG",log,flush=True)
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=True,exact_source_reused=True,archived_patch_replayed=True,prior_failure_replayed=receipt["historical_parent_failure_replayed"],r1_failure_replayed=receipt["r1_failure_replayed"],r2_failure_replayed=receipt["r2_failure_replayed"],all_r2_axioms_retained=mp["axioms"]==r2_axes,prior_independent_scope_replayed=receipt["prior_independent_scope_replayed"])
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V674_R3_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V674_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V674_R3_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
