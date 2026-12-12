"""Qi v6.77 R2: exact archived repair on a distinct runner; no merge authority."""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, zipfile
from pathlib import Path, PurePosixPath
from qi_v677_r2_sandbox import (
    CUR,T,BASE,TREE,MOD,SOURCE,NS,h,inventory,parent,replay_r1_failure,repair_scope,
    need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,
    module_path,snapshot,digest,write,AX,
)

SB="0e0a61293d6a59fcf877730e9901d8fbc0966a34"
SB_TREE="780076a59609dac692228ada238407595e15ae0b"
SB_RUN=48995602163
SRC="9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0"
BLOB="2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45"
LABEL="native-five-contextual-obstruction-repair-r2"
SB_HARNESS="74c24a63590a84dd43f6ec131a143f82962f2e40"
SB_WORKFLOW="30d1d4f4e72cbf31b41cf233269b3abccacd2c9f"
R1_AUDIT_BLOB="5bf9895efa29cfdef831179675e5020bc4aee9cd"
# BEGIN SANDBOX BINDING — filled only after raw-byte audit of successful R2.
SB_JOB=150699925331
SB_RUNNER=1000449239
SB_ART=16626871283
SB_SIZE=3189234
SB_CRC=305
SB_DIG="fdc943e11d7a840be9580bc054befd37fdc3a8669a4143279ebd0a286e3c67b4"
DIRECT="054a2a9edee59bb096272d6870eb06b8ccb3b297807c713155ff02b1bc14cb98"
IMPORT="676e2b2155f9529110e264a20dc48be44995e555d6c1151098baa41906e50081"
PATCH="596a30aaa620f03f57d85887acf303ebb341f373f3a060d8f2b9339963c5dfc8"
FIXED={
    "after-direct-differences.json": "37517e5f3dc66819f61f5a7bb8ace1921282415f10551d2defa5c3eb0985b570",
    "after-mcp-differences.json": "37517e5f3dc66819f61f5a7bb8ace1921282415f10551d2defa5c3eb0985b570",
    "authored-proposal.lean": "9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0",
    "candidate-source.lean": "9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0",
    "candidate.olean": "054a2a9edee59bb096272d6870eb06b8ccb3b297807c713155ff02b1bc14cb98",
    "codeai/native-five-contextual-obstruction-repair-r2/candidate-receipt.json": "b4557983e45d7afc57df8be0ee0cff3c3a593190aba56e69160e74c5dda16684",
    "codeai/native-five-contextual-obstruction-repair-r2/candidate.diff": "596a30aaa620f03f57d85887acf303ebb341f373f3a060d8f2b9339963c5dfc8",
    "codeai/native-five-contextual-obstruction-repair-r2/candidate.json": "d0483913ae7dc6fb3357c916655d68f9d8a7e824ab65b985bdd5da2d19228d9a",
    "codeai/portfolio.json": "2b199052e09af535b87d9ea5f432944e05399cb1492358eaed864fa07f01c77e",
    "codeai/synthesis-input.json": "90649ae867c7b03b28b2a6de5098e998447e5cf31fcf9cb6d132a1bc4803bbcf",
    "codeai/synthesis-receipt.json": "73ff8d0d99611b2e0016951c92c7ce14b16d857e3c166b7ac7df3438d2732b7c",
    "direct.json": "8e0098c72b406cc396614886b0e56626b73462a83556d253168e5336ef304b98",
    "direct.log": "6af82b9fdf24506deb276cc9b73382d90146524316aea6cb854a97e498184326",
    "import.olean": "676e2b2155f9529110e264a20dc48be44995e555d6c1151098baa41906e50081",
    "inputs-after-direct.json": "fde84b6fc6949258f95442d313ec1272797a7e66fd5b789bd4d1fbe09814aba2",
    "inputs-after-mcp.json": "fde84b6fc6949258f95442d313ec1272797a7e66fd5b789bd4d1fbe09814aba2",
    "inputs-before.json": "fde84b6fc6949258f95442d313ec1272797a7e66fd5b789bd4d1fbe09814aba2",
    "inventory.json": "04f872068b3afc0834a08c5e9b64e9a60a3c787b2d7cc0c8e9ee34e4dabae29b",
    "lake-build.log": "b1dd3749d5de3948ab5cac0e1fc9147a9f2d993c89d6deb6224769a26b13d312",
    "lake-import.log": "6af82b9fdf24506deb276cc9b73382d90146524316aea6cb854a97e498184326",
    "lake.json": "d9f5c37cc08da90a27732e98a63d3333b1300ffe9444c027077f2756d4b2a29f",
    "mcp-full.json": "2cbf2f138555e8c990b4b268bd299e2056991346be4f578cd435442715410ef9",
    "mcp-import-diagnostics.json": "c4b114ac3a4ecee03bd35fee682221068ac7ca12446e369efacb0a7aabcb8bd7",
    "mcp-import-init.json": "e6e053ad64999302c92abe443dae39717ba83efe77f97f67e47f36afad8d23ce",
    "mcp-import.json": "accab8485417407a1eeada971e5dbb4c8aa5154c296f685d246b8e06891f87c7",
    "mcp-source.json": "a1890dc376cb1279979b24e61c42d5ffcbcb86567ff0818123e65bdd3bb3a789",
    "mcp-theorem-00.json": "bfcbe0cb24773a8df46dc4cb69fcfdb34a03719bcc1e63b8da5e15b7b77dd74a",
    "mcp-theorem-01.json": "e98820d3979d3ec58993456f899eb40499954e554fd5b1c8272f0a3deaf69c26",
    "mcp-theorem-02.json": "9672c8d485e1ce23d173f37408a70bc6e18867da319401710e372db81325772c",
    "mcp-theorem-03.json": "f6532d52a003b44509c71128711c702b9cabc6147b03192cb1b7178ed1e2c987",
    "mcp-theorem-04.json": "5d555b1ddbdfa1f64965d459326769bb98c1cee7ebd0473e78f6c2387895e518",
    "mcp-theorem-05.json": "a2d1ee50aa68bb7cfea672f95b8a18915f88d02d47c7bba183e3ea1d4141c4c1",
    "mcp-theorem-06.json": "354e4bcb7dd5ecd48d376c294ed48de1e3e37775258f7f93061f2cad4022f36f",
    "mcp-theorem-07.json": "dcd1c812752718dc49eced4042740e53c7d36b1009f706bde0ad941d561084a4",
    "mcp-theorem-08.json": "dc62e506874a34e491bc83cd48d22ceb25faa7f9d2a65807d86030ee6b7dab2d",
    "mcp-theorem-09.json": "db22c0891fcef981d59d4b6335cc36151108c58d88afe27afbfd39d2da3183aa",
    "mcp-theorem-10.json": "fabfc014b8f302e0fc74d3aa0a3799d17afa8dda575665776a0a2ab84804a410",
    "mcp.json": "9e5bc7de469682b371e858c951540a6dee36e33b3dbcad14e4b53133966e376d",
    "parent-audit.json": "1e7add37094319705063c68efa908e756806b308f10e408567403cdc38c221f5",
    "r1-failure-replay/audit.json": "0a5c1dc61ace5b809189d7cefa7d8cad7a2d781a472285f3db0636a7c74d9711",
    "repair-scope.json": "3b5fb43d4074fcff6140c7cd12abd0ca209a1a3a41dc370f3f6fcf01311bba46",
    "sandbox.json": "bfa42e7c63aa9bc193f6341ada8021700940520523ec3fd4e09d473c631e2209",
    "source-declaration-observations.json": "4eb81cd77ea75f9e086e4e862997d59a4c7f7199d20605ccd29058ef89c23af4"
}
# END SANDBOX BINDING


def historical(root,out,head):
    need(all(isinstance(x,int) and x>0 for x in (SB_JOB,SB_RUNNER,SB_ART,SB_SIZE,SB_CRC))
         and all(re.fullmatch(r"[0-9a-f]{64}",x) for x in (SB_DIG,DIRECT,IMPORT,PATCH))
         and len(FIXED)>=26 and all(re.fullmatch(r"[0-9a-f]{64}",x) for x in FIXED.values()),
         "SANDBOX_BINDINGS_COMPLETE")
    p=T/"v677-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v677-r2-sandbox-run.json");am=read(T/"v677-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed"
         and rm["conclusion"]=="success" and rm["run_attempt"]==1,"SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN
         and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE
         and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    found=[v for v in read(T/"v677-r2-sandbox-jobs.json")["jobs"] if v["id"]==SB_JOB]
    own=[v for v in read(T/"v677-current-jobs.json")["jobs"]
         if v["name"]=="independent" and v["head_sha"]==head]
    need(len(found)==len(own)==1,"RUNNER_JOB_BINDING")
    j=found[0];k=own[0]
    need(j["run_id"]==SB_RUN and j["head_sha"]==SB and j["status"]=="completed"
         and j["conclusion"]=="success" and j["runner_id"]==SB_RUNNER
         and k["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and k["runner_id"]
         and k["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=j["runner_id"],
                independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=k["id"],
                independent_runner=k["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist()
        need(len(ns)==len(set(ns))==SB_CRC and z.testzip() is None,"SANDBOX_CRC")
        need(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts
                 for n in ns),"SANDBOX_MEMBER_PATHS")
        pref="qi-v677/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        observed={n:digest(b(n)) for n in FIXED}
        save(out/"sandbox-fixed-members.json",dict(expected=FIXED,observed=observed))
        need(observed==FIXED,"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==12 and len(th)==11,"INVENTORY")
        need(c["status"]=="QI_V677_R2_SANDBOX_GREEN" and c["base"]==BASE
             and c["base_tree"]==TREE and c["head"]==SB and c["tree"]==SB_TREE
             and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC
             and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/SOURCE).read_bytes()
             and blob(CUR/SOURCE)==BLOB and digest(raw)==SRC and len(raw)==8302
             and len(txt.splitlines())==177,"EXACT_SOURCE")
        need(c["candidate_origin"]=="bounded_repair_of_fixed_r1_candidate"
             and c["codeai_admitted"] and c["codeai_provider"]=="bounded_authored_repair_not_live_model"
             and c["selected_candidate"]==LABEL and not c["new_mathematical_proposition"]
             and not c["novelty_claimed"] and not c["prior_proof_recall_execution_claimed"],"CODEAI_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"]
             and c["direct"]==q("direct.json") and c["lake"]==q("lake.json")
             and c["mcp_import"]==q("mcp-import.json") and c["direct"]["passed"]
             and c["lake"]["passed"] and c["mcp_import"]["passed"]
             and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names)
             and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"]
             and not full["timed_out"] and full["failed_dependencies"]==[]
             and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        source_mcp=q("mcp-source.json")
        need(source_mcp["passed"] and source_mcp["axioms"]==axes and not source_mcp["errors"],"SANDBOX_SOURCE_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed"
             and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        need(set(mp["theorems"])==set(th),"SANDBOX_THEOREM_COUNT")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]
                 ==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        for name in ("direct.log","lake-import.log"):
            log=b(name).decode();a0,i0=audit(log,NS,names)
            need(a0==axes and good(i0) and not h.BAD.search(log),"SANDBOX_LOG:"+name)
        need(not h.BAD.search(b("lake-build.log").decode()),"SANDBOX_BUILD_LOG")
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json")
             and q("after-mcp-differences.json")==q("after-direct-differences.json")==[]
             and len(expected["local"])==1023 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"]
             and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"]
             and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json")
        need(pa["declarations"]==540 and sum(len(v["axioms"]) for v in pa["results"].values())==540
             and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1
             and port["candidates"][0]["proposal_id"]==LABEL
             and port["candidates"][0]["source_sha256"]==SRC
             and port["candidates"][0]["source_blob"]==BLOB
             and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"]
             and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")
             ==b("codeai/isolated-"+LABEL+"/"+str(SOURCE)),"ADMITTED_BYTES")
        patch=b("codeai/"+LABEL+"/candidate.diff")
        need(digest(patch)==PATCH,"PATCH_DIGEST")
        work=out/"sandbox-exact-patch-replay";work.mkdir()
        pp=work/"candidate.diff";write(pp,patch)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(pp)],cwd=work,check=True)
        subprocess.run(["git","apply",str(pp)],cwd=work,check=True)
        restored=(work/SOURCE).read_bytes()
        need(restored==raw and blob(work/SOURCE)==BLOB,"SANDBOX_PATCH_REPLAY")
        fr=q("r1-failure-replay/audit.json");retention=q("repair-scope.json")
        need(fr==c["r1_failure_replay"] and fr["patch_replayed"] and fr["crc_count"]==261
             and fr["old_status"]=="HOLD" and len(fr["clean_axioms"])==6
             and all(axes[n]==v for n,v in fr["clean_axioms"].items()),"SANDBOX_R1_FAILURE")
        need(retention==c["repair_scope"] and retention["status"]=="EXACT_R1_STATEMENTS_RETAINED"
             and retention["source_sha256"]==SRC and retention["declarations"]==12
             and retention["theorems"]==11 and retention["definition_unchanged"]
             and retention["prelude_retained"] and retention["blocked_proof_retained"]
             and retention["assumptions_unchanged"] and not retention["new_mathematical_proposition"]
             and not retention["novelty_claimed"],"SANDBOX_REPAIR_SCOPE")
        members={}
        for n in ns:
            with z.open(n) as f:members[n]=hashlib.file_digest(f,"sha256").hexdigest()
        save(out/"sandbox-archive-audit.json",dict(archive_sha256=SB_DIG,artifact=SB_ART,
             crc_count=len(ns),member_sha256=members,patch_replayed=True,independent_authority=False))
        save(out/"historical-sandbox.json",c)
    return c,restored,ds,expected,pa,runner


def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True)
    ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,
        run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,
        independent_ci=False,merge_authority=False,candidate_regenerated=False,
        new_mathematical_proposition=False,novelty_claimed=False,prior_proof_recall_execution_claimed=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==SB
             and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE
             and cmd(CUR,"git","rev-parse",SB+"^")==BASE
             and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v677_r2_independent.py","A\t.github/workflows/qi-v677-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v677_r2_sandbox.py")==SB_HARNESS
             and blob(CUR/".github/workflows/qi-v677-r2-sandbox.yml")==SB_WORKFLOW
             and blob(CUR/"research/qi/v677-r2/r1-failure-byte-audit.json")==R1_AUDIT_BLOB
             and blob(CUR/SOURCE)==BLOB,"FIXED_SANDBOX")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        repair=replay_r1_failure(T/"v677-r1-failure.zip",read(T/"v677-r1-failure-run.json"),
             read(T/"v677-r1-failure-artifact.json"),out/"r1-failure-replay",raw)
        retention=repair_scope(raw);save(out/"repair-scope.json",retention)
        need(repair==sb["r1_failure_replay"] and retention==sb["repair_scope"],"INDEPENDENT_REPAIR_REPLAY")
        receipt["r1_failure_replay"]=repair;receipt["repair_scope"]=retention
        current=parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent_audit=read(out/"parent-audit.json")
        need(parent_audit["results"]==pa["results"] and parent_audit["declarations"]==540,"INDEPENDENT_PARENT_AXES")
        save(out/"inputs-before.json",current)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md
             and mid==current and (root/SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        need(all(mp["axioms"][n]==v for n,v in repair["clean_axioms"].items())
             and all(set(v)<=AX for v in mp["axioms"].values()),"R1_CLEAN_RETAINED")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log)
             and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,
             olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V677_DIRECT_FAILURE_LOG",log,flush=True)
        need(direct["passed"],"DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(current["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues)
             and not h.BAD.search(log+"\n"+il) and ole.is_file() and MOD in built
             and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,
             inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,
             olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"LAKE")
        individual=h.evaluate_import_mcp(root,ds,out,mp,ole,raw);receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"]
        mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th) and mp["theorems"]==sb["mcp"]["theorems"]
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],
             individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,
             distinct_runner=runner["distinct"],historical_parent_reobserved=parent_audit["results"]==pa["results"],
             exact_source_reused=digest(raw)==SRC,
             archived_patch_replayed=read(out/"sandbox-archive-audit.json")["patch_replayed"],
             r1_failure_replayed=repair==sb["r1_failure_replay"],
             exact_statements_retained=retention==sb["repair_scope"] and retention["assumptions_unchanged"],
             r1_clean_six_axioms_retained=len(repair["clean_axioms"])==6
                  and all(mp["axioms"][n]==v for n,v in repair["clean_axioms"].items()),
             forbidden_axioms_cleared=all(set(v)<=AX for v in mp["axioms"].values()))
        binaries=dict(sandbox_direct_olean_sha256=DIRECT,independent_direct_olean_sha256=direct["olean_sha256"],
             sandbox_import_olean_sha256=IMPORT,independent_import_olean_sha256=la["olean_sha256"],
             direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,
             byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries
        save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V677_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V677_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V677_R2_INDEPENDENT_LEAN_GREEN" else 2


if __name__=="__main__":
    sys.exit(main())
