"""Qi v6.76 R6: exact archived source on a distinct runner; no merge authority."""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, zipfile
from qi_v676_r6_sandbox import (
    CUR,T,BASE,TREE,MOD,SOURCE,NS,h,inventory,parent,replay_r1,replay_r2,replay_r3,replay_r4,replay_r5,
    need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,
    module_path,snapshot,digest,write,AX,
)
from pathlib import Path

SB="0ee2cfeec86231a1710180b56ff766d3e3320a41"
SB_TREE="e1d49952f6c564bc06fb12c4643358c353067abe"
SB_RUN=48956991380
SB_JOB=150577204634
SB_ART=16610249330
SB_SIZE=155951813
SB_DIG="e7b1b07ba215152654f9641cf92f541a9a560347a06ba78a0b767e0711e9876b"
SRC="62efe56a05825fd33914d7f2c57be058ee58f993fb204fcc4b077bffd0789a2d"
BLOB="972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
DIRECT="5eb56b161520fcf1cad9a331a4241768493dc38d38a142e73fa44bd447bbec85"
IMPORT="170a3a646605cec8573a9c63faa533577c229e0117854a439dc98ac59cf921b3"
LABEL="native-five-bifunctor-and-obstruction"
PATCH="cc12afcd0f710d07a1ca925add94f3bf4d4b2c30fb1e8f6db336ce7e1ca0289a"
FIXED={
    "sandbox.json": "91fc3c790a7660e59c4170f61140b43ddf43b131f464e7bf3370b4394e5d808f",
    "candidate-source.lean": "62efe56a05825fd33914d7f2c57be058ee58f993fb204fcc4b077bffd0789a2d",
    "authored-proposal.lean": "62efe56a05825fd33914d7f2c57be058ee58f993fb204fcc4b077bffd0789a2d",
    "inventory.json": "031c2b646131d51ed609573ffcb056ca5ae6365af5321938484991afe9f9496b",
    "mcp-full.json": "ac22ba4341753efb1c0f886fddba86df68c9881ca80ae2bcd1b1e1f95e53bb1b",
    "mcp-source.json": "ffadbb0258efc5219f3494d05fb4a62cf9d2ee6bd70e0920f48f1536ba0e8d4d",
    "mcp.json": "4a3022fa7d1a5cf378d3edf995971cbb3fd8e531836e69e29cdd57a8b2250b11",
    "parent-audit.json": "32d5f4e05eecb7280ba3ffde5174ca147604cca460eec68fc8ef63dd13de5dbf",
    "inputs-before.json": "a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f",
    "inputs-after-mcp.json": "a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f",
    "inputs-after-direct.json": "a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f",
    "source-declaration-observations.json": "f614ca535d51383813846181a22dc924a4921d762a052d9741d8099f8a225488",
    "direct.json": "d93b988a22a9ee56d900d770eb5eb851f4b2ca4ae3454e270ebe06a76b165572",
    "direct.log": "5fc0099a72fe2281b39c065f0ae73e2158563d73dbc6115cbf6acb82fcf0267d",
    "lake.json": "a05ba27df2e7b141afa1ebe31eb1235b30ea819915fb8c10f22832d683cb7be1",
    "lake-build.log": "db6b6afd5fd992acd985806aa997fe6ef0e4da6b89786cd5124542fd6f9ab8ed",
    "lake-import.log": "5fc0099a72fe2281b39c065f0ae73e2158563d73dbc6115cbf6acb82fcf0267d",
    "mcp-import.json": "9e4032b575098b6f07851658cd06a65a429cbf76aae6bd74e5203615931f55d4",
    "codeai/portfolio.json": "53e1c4dc21d93bae211eee44d8a46da95227d41c8bfc9132d35285352062d4af",
    "codeai/synthesis-receipt.json": "f2b8bff607aced9203b96aa2bfc240ec4dce6050f31f8ae5bcdc13e224b4e7dc",
    "codeai/native-five-bifunctor-and-obstruction/candidate.diff": "cc12afcd0f710d07a1ca925add94f3bf4d4b2c30fb1e8f6db336ce7e1ca0289a",
    "candidate.olean": "5eb56b161520fcf1cad9a331a4241768493dc38d38a142e73fa44bd447bbec85",
    "import.olean": "170a3a646605cec8573a9c63faa533577c229e0117854a439dc98ac59cf921b3"
}
REPLAYS={
    1:"v676-failure-replay/r1-failure-replay.json",
    2:"v676-r2-failure-replay/r2-failure-replay.json",
    3:"v676-r3-failure-replay/r3-failure-replay.json",
    4:"v676-r4-failure-replay/r4-failure-replay.json",
    5:"v676-r5-failure-replay/r5-failure-replay.json",
}

def historical(root,out,head):
    p=T/"v676-r6-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v676-r6-sandbox-run.json");am=read(T/"v676-r6-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success" and rm["run_attempt"]==1,"SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v676-r6-sandbox-jobs.json")["jobs"]
    found=[v for v in jobs if v["id"]==SB_JOB]
    own=[v for v in read(T/"v676-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(len(found)==1 and len(own)==1,"RUNNER_JOB_BINDING")
    j=found[0];k=own[0]
    need(j["run_id"]==SB_RUN and j["head_sha"]==SB and j["conclusion"]=="success" and j["runner_id"] and k["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and k["runner_id"] and k["runner_id"]!=j["runner_id"],"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=j["runner_id"],independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=k["id"],independent_runner=k["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==311 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v676/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        observed={n:digest(b(n)) for n in FIXED}
        save(out/"sandbox-fixed-members.json",dict(expected=FIXED,observed=observed))
        need(all(re.fullmatch(r"[0-9a-f]{64}",v) for v in FIXED.values()) and observed==FIXED,"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==21 and len(th)==16,"INVENTORY")
        need(c["status"]=="QI_V676_R6_SANDBOX_GREEN" and c["base"]==BASE and c["base_tree"]==TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("authored-proposal.lean")== (CUR/SOURCE).read_bytes() and blob(CUR/SOURCE)==BLOB and digest(raw)==SRC and len(raw)==22773 and len(txt.splitlines())==446,"EXACT_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["codeai_provider"]=="bounded_authored_strategy_not_live_model" and c["selected_candidate"]==LABEL,"CODEAI_ADDITION")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]==q("direct.json") and c["lake"]==q("lake.json") and c["mcp_import"]==q("mcp-import.json") and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        for name in ("direct.log","lake-import.log"):
            log=b(name).decode();a0,i0=audit(log,NS,names)
            need(a0==axes and good(i0) and not h.BAD.search(log),"SANDBOX_LOG:"+name)
        need(not h.BAD.search(b("lake-build.log").decode()),"SANDBOX_BUILD_LOG")
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1022 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==519 and sum(len(v["axioms"]) for v in pa["results"].values())==519 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(SOURCE)),"ADMITTED_BYTES")
        patch=b("codeai/"+LABEL+"/candidate.diff")
        work=out/"sandbox-exact-patch-replay";work.mkdir()
        pp=work/"candidate.diff";write(pp,patch)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(pp)],cwd=work,check=True)
        subprocess.run(["git","apply",str(pp)],cwd=work,check=True)
        restored=(work/SOURCE).read_bytes()
        need(restored==raw and blob(work/SOURCE)==BLOB,"SANDBOX_PATCH_REPLAY")
        for n in ("v675-independent.zip","v675-r1-failure.zip","v674-independent.zip","v674-r1-failure.zip","v674-r2-failure.zip","v673-archive-audit.zip"):
            with z.open(n) as f:
                nested=hashlib.file_digest(f,"sha256").hexdigest()
            need(nested==sha(T/n),"SANDBOX_NESTED:"+n)
        for i,path in REPLAYS.items():
            fr=q(path)
            need(fr==c[f"r{i}_failure_replay"],"SANDBOX_REPAIR_RECEIPT:"+str(i))
            clean=fr.get("clean_axioms",{})
            need(all(axes[n]==v for n,v in clean.items()),"SANDBOX_REPAIR_AXES:"+str(i))
            if i in (4,5):
                need(clean==axes,"SANDBOX_ALL_AXES:"+str(i))
        need(c["r1_failure_replay"]["patch_replayed"] and c["r2_failure_replay"]["old_obstruction_reproduced"] and c["r3_failure_replay"]["patch_replayed"] and c["r4_failure_replay"]["exact_ten_line_repair"] and c["r5_failure_replay"]["exact_eight_line_repair"],"SANDBOX_REPAIR_CHAIN")
        members={}
        for n in ns:
            with z.open(n) as f:
                members[n]=hashlib.file_digest(f,"sha256").hexdigest()
        save(out/"sandbox-archive-audit.json",dict(archive_sha256=SB_DIG,artifact=SB_ART,crc_count=len(ns),member_sha256=members,patch_replayed=True,independent_authority=False))
        save(out/"historical-sandbox.json",c)
    return c,restored,ds,expected,pa,runner

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse",SB+"^")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v676_r6_independent.py","A\t.github/workflows/qi-v676-r6-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v676_r6_sandbox.py")=="4701f52a375080579b43e0540e3efec5302d4795" and blob(CUR/".github/workflows/qi-v676-r6-sandbox.yml")=="080573d370184dd42f2c8a768b818787bf020b3c" and blob(CUR/SOURCE)==BLOB,"FIXED_SANDBOX")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_reexecuted=False)
        current=parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent_audit=read(out/"parent-audit.json")
        need(parent_audit["results"]==pa["results"] and parent_audit["declarations"]==519,"INDEPENDENT_PARENT_AXES")
        r3raw=subprocess.check_output(["git","show","c4585616dc08e2f8697ef6d056424dfff00c4825:"+str(SOURCE)],cwd=CUR)
        replay_r2(root,out/"v676-r2-failure-replay",r3raw,current)
        clean=replay_r1(root,out/"v676-failure-replay",txt,current)
        r4raw=subprocess.check_output(["git","show","93902e38b74ed6faf84f005db6a64ffa63148454:"+str(SOURCE)],cwd=CUR)
        clean3=replay_r3(root,out/"v676-r3-failure-replay",r4raw.decode(),current)
        r5raw=subprocess.check_output(["git","show","0ac8676d4d29cf198962a8d4e8ab451ee43d9d06:"+str(SOURCE)],cwd=CUR)
        clean4=replay_r4(root,out/"v676-r4-failure-replay",r5raw.decode(),current)
        clean5=replay_r5(root,out/"v676-r5-failure-replay",txt,current)
        historical_replays={str(i):read(out/path)==sb[f"r{i}_failure_replay"] for i,path in REPLAYS.items()}
        need(all(historical_replays.values()),"INDEPENDENT_R1_R5_REPLAY")
        need(len(clean)==4 and len(clean3)==5 and len(clean4)==len(clean5)==21 and clean4==clean5==sb["mcp"]["axioms"] and all(clean3[n]==v for n,v in clean.items()) and all(clean4[n]==v for n,v in clean3.items()),"HISTORICAL_AXIOMS")
        receipt["historical_replays"]=historical_replays
        receipt["preserved_r4_r5_axioms"]=21
        save(out/"inputs-before.json",current)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        need(mp["axioms"]==clean4==clean5 and all(mp["axioms"][n]==v for n,v in clean.items()) and all(mp["axioms"][n]==v for n,v in clean3.items()) and all(set(v)<=AX for v in mp["axioms"].values()),"R1_R5_CLEAN_RETAINED")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V676_DIRECT_FAILURE_LOG",log,flush=True)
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=parent_audit["results"]==pa["results"],exact_source_reused=digest(raw)==SRC,archived_patch_replayed=read(out/"sandbox-archive-audit.json")["patch_replayed"],r1_r5_failure_replayed=all(historical_replays.values()),r4_r5_all_21_axioms_retained=mp["axioms"]==clean4==clean5,forbidden_axioms_cleared=all(set(v)<=AX for v in mp["axioms"].values()))
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V676_R6_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V676_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V676_R6_INDEPENDENT_LEAN_GREEN" else 2

if __name__=="__main__":
    sys.exit(main())
