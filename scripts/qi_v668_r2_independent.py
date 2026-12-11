"""Independent certification of the exact admitted v6.68 R2 source. Replay fixed archived patch, never regenerate. Reobserve actual MCP, Lean and Lake, preserve failure evidence and grant no merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v668_r2_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="6da0a73cdcf96335b49cd4d3ce1232faee30b3e6"
SB_TREE="bf53fc5416f83fa56cb588f273765994ec4321ba"
SB_RUN=48728843968
SB_JOB=149792943574
SB_RUNNER=1000448166
SB_ART=16494597216
SB_SIZE=8416645
SB_DIG="a97ae1355c4cfc4da8d00a444506c8e134553ba09eb1813908dffc45920696a2"
SRC="350c70eee607ff7b0c55cd2b74ae409f89f78a4fd90813bd16d8469d94dbb646"
BLOB="04b1d7f37e446ce60faedc406c1940e1e2eca730"
DIRECT="79796b7c8de6665d451e59d60955640a3bf5e67a603b38534a82e0be04ee9c07"
IMPORT="6829a2c7d0683636f3d46c55940c0483c5182a6ac6f43c0bb6bd351a9c13ed61"
LABEL="explicit-whisker-implicit-boundaries"
PATCH="47a7ba8f727f139dcc5f33320ea57aad3ae10973dc61c84aea37589ab46e165f"
FIXED={
 "sandbox.json":"95f11d2ac3fe8af1805d3b7f76417896211a2fd5ee5b530cf851f5d8a6fb3abe",
 "candidate-source.lean":SRC,
 "original-source.lean":h.SOURCE_SHA,
 "inputs-before.json":"da66ba8ce022ff4a49fc6402c112d15f1d3c22ce3e1e2513f1562141b85988d1",
 "inventory.json":"f1aca7a4c9be983ee86a7f3d64e4e80ba18921a8f06714478678ce5fff70db04",
 "mcp.json":"58ba1ca0f6469869573856ee17ab9076ecefc276e402a28655ed4ad4dbc7f83f",
 "mcp-full.json":"ee114a968c17ef3e20a1289f93accafd606f7463c51f5137f83bb0674bd9dba7",
 "parent-audit.json":"ebe947de2c3304767f6565b71a9d2b97c310e7427ab062750f248306f278f97c",
 "failure-replay.json":"d27621f9ad6c6c304a036c9b68d0ffe3640036a350ce18504d1bf4503445d454",
 "failure-archive-audit.json":"982f23950fef5652b55b60a7063b2e99dea9489cc4ea4a2d236ca43bb45520bc",
 "repair-selection.json":"cb5302a685d3d9104f911500f847713028114a36083f6449f8d787a28f7ce4c0",
 "codeai/synthesis-receipt.json":"51b738555bb7916790241f87615d8217e751e9f56237a2c5cd589429a70e280a",
 "codeai/portfolio.json":"9c4d1df5448198c49a72c6a46e6bc9b413d18bf9b0dfb5908e89e43035cd7154",
 "mcp-source.json":"d522637bbd0259d5bf786f13f731946ccf2d143b3cb97dfb5ca701f1e47396a6",
 "source-declaration-observations.json":"bf5335024c232b850764dde1c090703ac819da6db851475af2876691713e6439",
 "v667-parent-cert.json":"de779e9dfdecc04a65ff2b371ec0e40c15ff84b70fef34abf8e4ca7cfe650d52"
}
def historical(root,out,head):
    p=T/"v668-r2-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v668-r2-sandbox-run.json");am=read(T/"v668-r2-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v668-r2-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v668-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==128 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v668/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==23 and len(th)==13,"INVENTORY")
        need(c["status"]=="QI_V668_R2_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        original=(CUR/h.SOURCE).read_bytes()
        need(original==b("original-source.lean") and digest(original)==h.SOURCE_SHA and blob(CUR/h.SOURCE)==h.ORIGINAL_BLOB,"ORIGINAL_SOURCE")
        need(c["candidate_origin"]=="native_codeai_bounded_authored_strategy" and c["codeai_admitted"] and c["failure_replayed"] and c["preserved_r1_axioms"]==21 and c["selected_candidate"]==LABEL and c["original_source_sha256"]==h.SOURCE_SHA,"CODEAI_REPAIR")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1014 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==364 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==LABEL and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["diff_sha256"]==PATCH and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==LABEL and sel["preserved_r1_axioms"]==21,"CODEAI_BOUND")
        need(raw==b("codeai/"+LABEL+"/candidate-source.lean")==b("codeai/isolated-"+LABEL+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        failure=q("failure-replay.json");fa=q("failure-archive-audit.json")
        need(len(failure["history"])==1 and failure["history"][0]["zip_sha256"]==h.FAIL_DIG and failure["history"][0]["member_map_receipt_sha256"]==digest(b("failure-archive-audit.json")) and fa["zip_sha256"]==h.FAIL_DIG,"FAILURE_RECEIPT")
        rr=z.read("v668-r1.zip")
        need(rr==(T/"v668-r1.zip").read_bytes() and digest(rr)==h.FAIL_DIG,"FAILURE_BYTES")
        with zipfile.ZipFile(io.BytesIO(rr)) as rz:
            rn=rz.namelist()
            need(len(rn)==len(set(rn))==fa["crc_count"]==82 and rz.testzip() is None and fa["member_sha256"]=={n:digest(rz.read(n)) for n in rn},"FAILURE_CRC")
            need(original==rz.read("qi-v668/candidate-source.lean"),"FAILED_SOURCE_BYTES")
            parent=rz.read("v667-independent.zip")
            need(parent==(T/"v667-independent.zip").read_bytes() and digest(parent)=="c2b7a1bbbb52a910507c6ee65f23fedb4c9dd1f4a6ec6483276b5443fe749ae4","PARENT_ARCHIVE_BYTES")
            with zipfile.ZipFile(io.BytesIO(parent)) as pz:
                pn=pz.namelist();need(len(pn)==len(set(pn))==107 and pz.testzip() is None,"PARENT_CRC")
                need(pz.read("qi-v667/independent.json")==b("v667-parent-cert.json"),"PARENT_CERT_BYTES")
                ps=pz.read("v667-r1-sandbox.zip")
                need(digest(ps)=="dab83a18a6e20680867dc907bef6b735e92466bdc36ad9a60fbd37288af18ecc","PARENT_SANDBOX_BYTES")
                with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                    sn=sz.namelist()
                    need(len(sn)==len(set(sn))==100 and sz.testzip() is None and json.loads(pz.read("qi-v667/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
        need(len(failure["clean_axioms"])==21 and all(axes[n]==a for n,a in failure["clean_axioms"].items()),"RETAINED_AXES")
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+LABEL+"/candidate.diff"))
        need(sha(patch)==PATCH,"PATCH_HASH")
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=128,structured_mcp_count=14,axioms=axes,runner=runner,parent_archive_sha256=digest(parent)))
    return c,raw,ds,expected,pa,runner,failure,fa
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.R1_HEAD and cmd(CUR,"git","rev-parse",h.R1_HEAD+"^{tree}")==h.R1_TREE and cmd(CUR,"git","rev-parse","HEAD~3")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v668_r2_independent.py","A\t.github/workflows/qi-v668-r2-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v668_r2_codeai_sandbox.py")=="5fe2759fc61569bd452feb18987b1bf7f7d1e293","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner,failure,fa=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        _,_,replayed,ex,oldpa=h.replay_failure(out,original,origds)
        need(replayed==failure and read(out/"failure-archive-audit.json")==fa and ex==expected and oldpa["results"]==pa["results"],"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(failure_replayed=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1_axioms=21)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==364,"INDEPENDENT_PARENT_AXES")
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=True,exact_source_reused=True,archived_patch_replayed=True,prior_failure_replayed=True)
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V668_R2_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V668_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V668_R2_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
