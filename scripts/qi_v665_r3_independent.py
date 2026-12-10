"""Independent exact-source certification of Qi v6.65 R3, with historical failure and admitted patch replay."""
import argparse,json,os,re,shutil,sys,zipfile,subprocess,io
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(CUR/"scripts"))
import qi_v665_r3_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="2c009b24f12f7b2547eaba740d9ca596c059a796"
SB_TREE="5be06932367e5e110de1283719faf9a6d9693c8c"
SB_RUN=48669825967
SB_JOB=149592597846
SB_RUNNER=1000448056
SB_ART=16467674430
SB_DIG="86cbcd6f53ae1b478bf1a7ed38bfe206f082f5dfdc40414da9a3a0d1d7c665d9"
SRC="42dcfa49c32b3cefa68688ce225d8b3f7c1a2648f176e077ba63a805fb3b0f9d"
BLOB="56cd567b1b2cbc23323d194f78cbf593cff3b7fc"
DIRECT="5dcd2b8c06a8603d36c811008cf6c9da1fc25e4633926e4c349c98dde3e4e2c7"
IMPORT="b28c2afa2da956075b12576db5dbe59f92d5e35689cba2539cc131f76f40fdb8"
FIXED={
 "sandbox.json":"76036fc4f04820ddd8283304876263c2f7048320641dac413a4bfc15c286d5bb",
 "inputs-before.json":"169e733888a44246e5ab0fa36bbf7ce12a941ad615363a3967730f36e67c7b2c",
 "inventory.json":"988227a04dcf4765554b723dd9f2b7b21cf4252f15970c1d9c3ebe9eff336f99",
 "mcp.json":"3b18918dd70197630678bfeadede59a1690d7779d05958150d6da4fc73095683",
 "mcp-full.json":"78dc5ae23f1e269466f676825671fd095f2556bdec24ba55180a57b384667362",
 "parent-audit.json":"8391dba0e53b4de036e5643697b8856e85310b6e00949a445ac32da0368e5976",
 "r1-failure-replay.json":"793b621209f36a3c3e160eb97bc91272441edb1dbd4a3125e58d2fbaccdbb1c6",
 "r2-failure-replay.json":"a87f72bbe23de46a5e87225facbeaa3e322c338d88c46684438c31756cc3167f",
 "repair-selection.json":"f2ff9806aae4b8b6ea2cac3f51ab810e79ae33d731ce77525f1d71812265dbde",
 "codeai/synthesis-receipt.json":"d2d1660a5467d419e2926e1ebaf28fb31864de327bdc613b72e055cac8e1a9db",
 "codeai/portfolio.json":"ac1a76a3e86a758fbfcd34cd80cb68cbbfc7b728eba8d944bfb468ebb844154a"
}
def historical(out,head,raw,ds):
    p=T/"v665-sandbox.zip"
    need(p.stat().st_size==2932051 and sha(p)==SB_DIG,"SANDBOX_ZIP")
    meta=read(T/"v665-sandbox-artifact.json");runmeta=read(T/"v665-sandbox-run.json")
    need(meta["id"]==SB_ART and meta["workflow_run"]["id"]==SB_RUN and meta["workflow_run"]["head_sha"]==SB and meta["size_in_bytes"]==2932051 and meta["digest"]=="sha256:"+SB_DIG and not meta["expired"],"SANDBOX_META")
    need(runmeta["id"]==SB_RUN and runmeta["head_sha"]==SB and runmeta["status"]=="completed" and runmeta["conclusion"]=="success","SANDBOX_RUN")
    j=next(v for v in read(T/"v665-sandbox-jobs.json")["jobs"] if v["id"]==SB_JOB)
    now=read(T/"v665-current-jobs.json")["jobs"]
    own=[v for v in now if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==96 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v665/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(c["status"]=="QI_V665_R3_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("candidate-source.lean") and digest(raw)==SRC and ds==q("inventory.json") and len(names)==27 and len(th)==12,"SAME_SOURCE")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(not v["warnings"] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1011 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==294 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        dep=q("dependency-recovery.json");need(dep["parent_restored"] and dep["overwrites"]==0,"SANDBOX_RECOVERY")
        original=(CUR/h.SOURCE).read_bytes()
        need(digest(original)==h.SOURCE_SHA and original==b("original-source.lean"),"ORIGINAL_SOURCE")
        label="typed-eq-trans-path-induction"
        need(c["codeai_admitted"] and c["r1_reobserved"] and c["r2_reobserved"] and c["preserved_r1_axioms"]==12 and c["preserved_r2_axioms"]==16 and c["selected_candidate"]==label and c["original_source_sha256"]==h.SOURCE_SHA,"REPAIR_CERT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["source_sha256"]==SRC and port["candidates"][0]["source_blob"]==BLOB and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==label,"CODEAI_BOUND")
        need(raw==b("codeai/"+label+"/candidate-source.lean")==b("codeai/isolated-"+label+"/"+str(h.SOURCE)),"ADMITTED_BYTES")
        r1=q("r1-failure-replay.json");r2=q("r2-failure-replay.json")
        for k,count,rec,sha256 in (("r1",44,r1,h.R1_DIG),("r2",63,r2,h.R2_DIG)):
            v=z.read("v665-"+k+".zip")
            need(v==(T/("v665-"+k+".zip")).read_bytes() and digest(v)==sha256,"HISTORICAL_ARCHIVE:"+k)
            with zipfile.ZipFile(io.BytesIO(v)) as zz:
                nn=zz.namelist();need(len(nn)==len(set(nn))==count and zz.testzip() is None and rec["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"HISTORICAL_CRC:"+k)
                if k=="r2":need(zz.read("v665-r1.zip")==z.read("v665-r1.zip"),"NESTED_R1")
            need(all(axes[n]==a for n,a in rec["clean_axioms"].items()),"RETAINED_AXES:"+k)
        d=out/"exact-patch-replay";d.mkdir()
        target=d/h.SOURCE;target.parent.mkdir(parents=True)
        write(target,original);patch=d/"candidate.diff";write(patch,b("codeai/"+label+"/candidate.diff"))
        subprocess.run(["git","init","-q"],cwd=d,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=d,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=d,check=True)
        need(target.read_bytes()==raw and blob(target)==BLOB,"ARCHIVED_PATCH_REPLAY")
        save(out/"exact-patch-replay.json",dict(original_sha256=digest(original),patch_sha256=sha(patch),source_sha256=digest(raw),source_blob=BLOB,replayed=True,regenerated=False))
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=96,structured_mcp_count=13,axioms=axes,runner=runner))
    return c,expected,pa,runner,r1,r2
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse",SB+"^")==h.R2_HEAD and cmd(CUR,"git","rev-parse",h.R2_HEAD+"^")==h.R1_HEAD and cmd(CUR,"git","rev-parse",h.R1_HEAD+"^")==h.BASE,"INDEPENDENT_PARENT")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v665_r3_independent.py","A\t.github/workflows/qi-v665-r3-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        p=T/"v665-sandbox.zip";need(p.stat().st_size==2932051 and sha(p)==SB_DIG,"FIXED_ARCHIVE")
        with zipfile.ZipFile(p) as z:raw=z.read("qi-v665/candidate-source.lean")
        txt=raw.decode();need(digest(raw)==SRC,"EXACT_SOURCE")
        ds=h.inventory(txt,root);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(declarations=len(ds),theorems=len(th))
        need(blob(out/"candidate-source.lean")==BLOB,"FIXED_SOURCE_BLOB")
        sb,expected,pa,runner,r1,r2=historical(out,head,raw,ds);receipt["runner"]=runner
        original=(CUR/h.SOURCE).read_bytes();origds=h.inventory(original.decode(),root)
        _,_,observed1,ex1,pa1=h.replay_failure(out,original,origds)
        _,_,_,observed2=h.replay_r2(out,original,observed1,ex1,pa1,root)
        need(observed1==r1 and observed2==r2 and ex1==expected and pa1["results"]==pa["results"],"INDEPENDENT_HISTORICAL_REPLAY")
        receipt.update(r1_reobserved=True,r2_reobserved=True,codeai_admitted=True,codeai_reexecuted=False,preserved_r1_axioms=12,preserved_r2_axioms=16)
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==294,"INDEPENDENT_PARENT_AXES")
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,exact_inputs=current==expected,distinct_runner=runner["distinct"],prior_failure_replays=True,archived_patch_replayed=True)
        receipt["independent_checks"]=checks;save(out/"independent-checks.json",checks)
        need(receipt["input_stable"] and mp["passed"] and checks["axioms_equal"] and checks["individual_axioms_equal"] and checks["exact_inputs"] and checks["distinct_runner"],"INDEPENDENT_FINAL")
        receipt["status"]="QI_V665_R3_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V665_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V665_R3_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":sys.exit(main())
