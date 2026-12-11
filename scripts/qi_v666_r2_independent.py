"""Independent certification of exact Qi v6.66 R2 source.
Replay archived CodeAI patch, never regenerate a candidate.
Preserve raw historical obstructions and run actual MCP, Lean, Lake anew.
"""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v666_r2_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="374260600c47d5be1d2801fd4fe036b76ded3ab9"
SB_TREE="6531246c09ec748a9a4b67323da090e4e167c50d"
SB_RUN=48690635169
SB_JOB=149664830773
SB_RUNNER=1000448090
SB_ART=16476702329
SB_SIZE=2569966
SB_DIG="60765609f22ebd67fd7bacf99192974036cacbe702bf05556f236d2debb161ba"
SRC="e86195bcb4c6881d33d0451f80ccfa23e0f7b951543ae982ba892c40a2ff8023"
BLOB="35dd028a004aad5435dc93d4cd3b19cc0e0ee1f0"
PATCH="5f7eed699842d5cc6adfd5cfb8613d3db829f474cd23f722d119a7686c2cde7f"
DIRECT="6ca47aea6f21b3c1c3651420bc240f158e6f32b2e61c146a7d97d26d4d79a9c6"
IMPORT="3463d70802d7c450aad9e6a2de5e5f433e978c1de80de42349d8358f7537c36e"
LABEL="typed-product-boundary-naturality"
FIXED={
 "sandbox.json":"f5b52eef40448b0f52fc3142c46628e8ad8e9196da348b6cc88cec789a934177",
 "candidate-source.lean":SRC,
 "original-source.lean":h.SOURCE_SHA,
 "inputs-before.json":"bd9da2aa9376c16613c8f1e2fc53b2f4cf2ee28f2037c88177def531499c72d2",
 "inventory.json":"9e3a41de317e96f9a23378cbf703bf3a087dfb4e83159834b719650e9eba804c",
 "mcp.json":"6e4516527d87343c843450c247744c50c22803cfb278cbd6f487f2a162a7902b",
 "mcp-full.json":"7e0ee3d597b6e53e5b23fdff64821c825e6ed229b50416297d0f318e50bf40b7",
 "parent-audit.json":"5615e4cc20c4052929e1c3db8991cbe5fe57278adfcf09933b314a438409fe64",
 "failure-replay.json":"96ad20d3d5de1d7bd75a6cf777596863cf9cdebc30ed2567eb6fbf8033518119",
 "repair-selection.json":"93a3515cb41ea7ceeb05013020c5976833676c3d152d862b00455044d5d9e82c",
 "codeai/synthesis-receipt.json":"c82b7f3d502a4cf58d1924f8ab5e5cc6f52a7cbd27a695fd4bcc7673830d1ac2",
 "codeai/portfolio.json":"b242948a2aebef67d070ba914f3c0c32ecd9f2e2590cf2adebf9a73a488b7a71"
}
def historical(root,out,head):
    p=T/"v666-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v666-r2-sandbox-run.json");am=read(T/"v666-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v666-r2-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    now=read(T/"v666-current-jobs.json")["jobs"]
    own=[v for v in now if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==116 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v666/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==21 and len(th)==16,"INVENTORY")
        need(c["status"]=="QI_V666_R2_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(c["codeai_admitted"] and c["failure_replayed"] and c["preserved_r1c_axioms"]==9 and c["selected_candidate"]==LABEL and c["original_source_sha256"]==h.SOURCE_SHA,"SANDBOX_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1012 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==321 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        original=(CUR/h.SOURCE).read_bytes()
        need(original==b("original-source.lean") and digest(original)==h.SOURCE_SHA and blob(CUR/h.SOURCE)==h.ORIGINAL_BLOB,"ORIGINAL_SOURCE")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==LABEL and sel["preserved_r1c_axioms"]==9,"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        failure=q("failure-replay.json");crc_counts={"r1":26,"r1b":31,"r1c":60}
        need([x["label"] for x in failure["history"]]==["r1","r1b","r1c"],"HISTORICAL_ORDER")
        for rec in failure["history"]:
            k=rec["label"];v=z.read("v666-"+k+".zip")
            need(v==(T/("v666-"+k+".zip")).read_bytes() and digest(v)==rec["zip_sha256"],"HISTORICAL_ARCHIVE:"+k)
            with zipfile.ZipFile(io.BytesIO(v)) as zz:
                nn=zz.namelist();need(len(nn)==len(set(nn))==rec["crc_count"]==crc_counts[k] and zz.testzip() is None and rec["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"HISTORICAL_CRC:"+k)
        need(len(failure["clean_axioms"])==9 and all(axes[n]==a for n,a in failure["clean_axioms"].items()),"RETAINED_AXES")
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH,"PATCH_HASH")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=116,structured_mcp_count=17,axioms=axes,runner=runner))
    return c,raw,ds,expected,pa,runner,failure
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.R1C_HEAD and cmd(CUR,"git","rev-parse",h.R1C_HEAD+"^{tree}")==h.R1C_TREE and cmd(CUR,"git","rev-parse","HEAD~3")=="e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389" and cmd(CUR,"git","rev-parse","HEAD~4")=="0d0f9e6f4bf4635896e366fcb1472821b07f22ce" and cmd(CUR,"git","rev-parse","HEAD~5")==h.BASE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v666_r2_independent.py","A\t.github/workflows/qi-v666-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v666_r2_codeai_sandbox.py")=="7263efe090e7a233aa94ca4b074d091a3519fb01","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner,failure=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        _,_,replayed,ex,oldpa=h.replay_failure(out,original,origds)
        need(replayed==failure and ex==expected and oldpa["results"]==pa["results"],"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(failure_replayed=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1c_axioms=9)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==321,"INDEPENDENT_PARENT_AXES")
        save(out/"inputs-before.json",current)
        need(not (root/h.SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(h.MOD)).exists(),"FRESH_CANDIDATE")
        write(root/h.SOURCE,raw)
        mp=h.h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md and mid==current and (root/h.SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(h.SOURCE)],out/"direct.log")
        aa,issues=audit(log,h.NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct;need(direct["passed"],"DIRECT")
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],prior_failure_replays=True,archived_patch_replayed=True)
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V666_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V666_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V666_R2_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
