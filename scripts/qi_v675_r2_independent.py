"""Qi v6.75 R2: exact archived source on a distinct runner; no merge authority."""
import argparse, json, os, re, shutil, subprocess, sys, zipfile
from qi_v675_r2_sandbox import (
    CUR,T,BASE,TREE,MOD,SOURCE,NS,h,inventory,parent,replay_r1,
    need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,
    module_path,snapshot,digest,write,AX,
)
from pathlib import Path

SB="3b5d71c980b1c5186bb3411f408fbeddc3627585"
SB_TREE="24efbb9b80eff530b291c66f9359bed4a5a2555f"
SB_RUN=48933844813
SB_JOB=150502307260
SB_RUNNER=1000448919
SB_ART=16599439985
SB_SIZE=49637040
SB_DIG="a10c75ac3bedbf73ffea74b17774f92d08d2357e92854dcf75c0af68e6ec064d"
SRC="33b9637a9bcab2d86cbb278cd2b7fc247b63829f2c417f3f9cd14a28b41200d8"
BLOB="642ae38d31732e1a7afa8d32c1b245f724d71c17"
DIRECT="f52230564502659bad52b28197381ccb20073cee96977f808e8a566051ae3d50"
IMPORT="a1f3f55971adafb036630de7d9679b8aed67ba1f8a5c62cc25ce03e9995a81d2"
LABEL="native-five-context-closed-presentation"
PATCH="4eb40b9942ef2310d565a1b11b7618ba25307dcef3e5b15c6ef4899bf084df66"
FIXED={
    "sandbox.json":"21d98c382014b8fc6a867cd6c2e6ddf29b00d54488191b5fb67da0edbbb16960",
    "candidate-source.lean":SRC,
    "authored-proposal.lean":SRC,
    "inventory.json":"57fb288377b61199a3d8d8e4830bbe1acc1807908479fad57f6fb55ec553a890",
    "mcp-full.json":"e98fe1544675920d99aae1eca67d78847ead8d71b6b03c44032a3c8a925b7d38",
    "mcp-source.json":"243ffaa677198ca1426e12c32f9a0595998ba82201e5cd6ce55010e46214afa7",
    "mcp.json":"302e1f4487d1780dfb4d2b38dc60703b8a46987903a414bfbecd094e7022bcda",
    "parent-audit.json":"f09c36342f11fc267d9062b9388f8a85195666b9df5effcd0ac53c44e4442ff1",
    "inputs-before.json":"4818f0333ab5975c034ef1c401dae0ebc5adb38a3bf46dee8e15a5f50ce6cace",
    "inputs-after-mcp.json":"4818f0333ab5975c034ef1c401dae0ebc5adb38a3bf46dee8e15a5f50ce6cace",
    "inputs-after-direct.json":"4818f0333ab5975c034ef1c401dae0ebc5adb38a3bf46dee8e15a5f50ce6cace",
    "source-declaration-observations.json":"6840d5cfcc2ebdcc6f09314a8e2a561d580faae8097f61649882080bd2f659c3",
    "direct.json":"022501f6268c33947cd1d7564f9874c722b4c4d436db724df4f62ee6fd346dcd",
    "lake.json":"824b07c1063ae5a9c393c8073b8deddd5115e3014e56467f7107fcb1c1cdf3d6",
    "mcp-import.json":"0bf82b9e6a8aefeefc13b1130ed584ce273c5c711846d86eeebb4341441ca899",
    "r1-failure-replay.json":"3110ba8d3bcdc458fb95e874a5650b99606e38c1e1a5d68e7d66f37b333a6d18",
    "r1-failure-cert.json":"305c1a36b2a1981014c81c85a288a17e23d26eba3428aa976bd5b97164985862",
    "codeai/portfolio.json":"5ec420479818aac7989c74c991d54dc0d12e33fc37b32a36b6e7e463a8545ade",
    "codeai/synthesis-receipt.json":"8ad3d5a1d836e3c259a825d0d638af1bce9c366684d9360bf9a9606ecbef5462",
    "codeai/"+LABEL+"/candidate.diff":PATCH,
    "candidate.olean":DIRECT,
    "import.olean":IMPORT,
}

def historical(root,out,head):
    p=T/"v675-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v675-r2-sandbox-run.json");am=read(T/"v675-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success" and rm["run_attempt"]==1,"SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v675-r2-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v675-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==261 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v675/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==37 and len(th)==19,"INVENTORY")
        need(c["status"]=="QI_V675_R2_SANDBOX_GREEN" and c["base"]==BASE and c["base_tree"]==TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/SOURCE).read_bytes() and blob(CUR/SOURCE)==BLOB and digest(raw)==SRC and len(raw)==18234 and len(txt.splitlines())==376,"EXACT_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["codeai_provider"]=="bounded_authored_strategy_not_live_model" and c["selected_candidate"]==LABEL,"CODEAI_ADDITION")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]==q("direct.json") and c["lake"]==q("lake.json") and c["mcp_import"]==q("mcp-import.json") and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1021 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==482 and sum(len(v["axioms"]) for v in pa["results"].values())==482 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(SOURCE)),"ADMITTED_BYTES")
        patch=b("codeai/"+LABEL+"/candidate.diff")
        work=out/"sandbox-exact-patch-replay";work.mkdir()
        pp=work/"candidate.diff";write(pp,patch)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(pp)],cwd=work,check=True)
        subprocess.run(["git","apply",str(pp)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==BLOB,"SANDBOX_PATCH_REPLAY")
        for n in ("v675-r1-failure.zip","v674-independent.zip","v674-r1-failure.zip","v674-r2-failure.zip","v673-archive-audit.zip"):
            need(z.read(n)==(T/n).read_bytes(),"SANDBOX_NESTED:"+n)
        need(c["r1_failure_replayed"] and c["r1_forbidden_axioms_cleared"] and c["preserved_r1_clean_axioms"]==29,"SANDBOX_REPAIR")
        fr=q("r1-failure-replay.json");fc=q("r1-failure-cert.json")
        need(fr["crc_count"]==220 and fr["patch_replayed"] and fr["statement_retention"] and fr["exact_source_repair"] and len(fr["clean_axioms"])==29 and all(axes[n]==v for n,v in fr["clean_axioms"].items()) and fc["status"]=="HOLD","SANDBOX_R1")
        save(out/"sandbox-archive-audit.json",dict(archive_sha256=SB_DIG,artifact=SB_ART,crc_count=261,member_sha256={n:digest(z.read(n)) for n in ns},patch_replayed=True,independent_authority=False))
        save(out/"historical-sandbox.json",c)
        save(out/"historical-r1.json",dict(replay=fr,cert=fc))
    return c,raw,ds,expected,pa,runner

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse",SB+"^")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v675_r2_independent.py","A\t.github/workflows/qi-v675-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v675_r2_sandbox.py")=="ab07df02c7143bdac9ab2d14952089c2ec94175c" and blob(CUR/".github/workflows/qi-v675-r2-sandbox.yml")=="951d75c3151051ed67746248c6a6ec4be3067836" and blob(CUR/SOURCE)==BLOB,"FIXED_SANDBOX")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        current=parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent_audit=read(out/"parent-audit.json")
        need(parent_audit["results"]==pa["results"] and parent_audit["declarations"]==482,"INDEPENDENT_PARENT_AXES")
        clean=replay_r1(root,out,txt,ds,current,parent_audit)
        old=read(out/"historical-r1.json")
        need(read(out/"r1-failure-replay.json")==old["replay"] and read(out/"r1-failure-cert.json")==old["cert"] and len(clean)==29,"INDEPENDENT_R1_REPLAY")
        receipt["r1_failure_replayed"]=True
        receipt["preserved_r1_clean_axioms"]=len(clean)
        save(out/"inputs-before.json",current)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        need(all(mp["axioms"][n]==v for n,v in clean.items()) and all(set(v)<=AX for v in mp["axioms"].values()),"R1_CLEAN_RETAINED")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V675_DIRECT_FAILURE_LOG",log,flush=True)
        need(direct["passed"],"DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(current["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log+"\n"+il) and ole.is_file() and MOD in built and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"LAKE")
        individual=h.evaluate_import_mcp(root,ds,out,mp,ole,raw);receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th) and mp["theorems"]==sb["mcp"]["theorems"]
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=parent_audit["results"]==pa["results"],exact_source_reused=digest(raw)==SRC,archived_patch_replayed=read(out/"sandbox-archive-audit.json")["patch_replayed"],r1_failure_replayed=receipt["r1_failure_replayed"],r1_clean_axioms_retained=all(mp["axioms"][n]==v for n,v in clean.items()),r1_forbidden_axioms_cleared=all(set(v)<=AX for v in mp["axioms"].values()))
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V675_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V675_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V675_R2_INDEPENDENT_LEAN_GREEN" else 2

if __name__=="__main__":
    sys.exit(main())
