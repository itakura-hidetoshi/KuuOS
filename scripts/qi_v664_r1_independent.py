"""Independent exact-source certification of Qi v6.64 R1."""
import argparse,json,os,re,shutil,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(CUR/"scripts"))
import qi_v664_r1_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="a74ea5bd6298a32e3aaf714511a87716afb86fc6"
SB_TREE="91d0c26bf3b5bb19604d574edd99292647571c44"
SB_RUN=48551758873
SB_JOB=149170319771
SB_RUNNER=1000447777
SB_ART=16410430459
SB_DIG="cb0e72ef826a8f491b40d17643b41d00ab71eab6c6dfc4159042750a01ecd3d5"
SRC="3e84592ccc4ba85f399d1c09ebbb9b1278d925f26b3ea493846bf3c29a4ca58e"
BLOB="ceac21ff43635281235b7d5ade23aa121fec9fbf"
DIRECT="9631efc2eba6a1efb6b4d18765e5f664343f085f93c0be17e9418f14b5d932cd"
IMPORT="4296b30a848ec52ee473b285143e106d94551c856d872d0aa6dcbededa22e9cd"
FIXED={
 "sandbox.json":"865bff416773a029dfc69ea0be7dc426390b4c1e87adba16f440a772bed1d0ef",
 "inputs-before.json":"06d976a2b297e4ff9fb1d3665d07bf7aafaef522c9a5f4c46cfa9cdc71d8817b",
 "inventory.json":"36b4182fa614f849eaf67545a41f11726d00833dd08de7c6d3f5b4394ef8400a",
 "mcp.json":"45f88d9a0bfdba99b8d1acdca3bb853ae3fb3f191243cd7c297e99c69a082f95",
 "parent-cert.json":"cfe3addb09186cf3ca0ae7977b488ba1e071166422f49f5611a92a4f67e6b463",
 "parent-audit.json":"cd277b08960b7975b006fbcc57acd30e31e27fa0737fb6131a06c10f6cb0a1f5",
 "dependency-recovery.json":"e3b2c12e5e9d43414608aeae73aeab5f03b1193659ad7e1aa74e0437e0a0e7c6"
}
def historical(out,head,raw,ds):
    p=T/"v664-sandbox.zip"
    need(p.stat().st_size==955976 and sha(p)==SB_DIG,"SANDBOX_ZIP")
    meta=read(T/"v664-sandbox-artifact.json");runmeta=read(T/"v664-sandbox-run.json")
    need(meta["id"]==SB_ART and meta["workflow_run"]["id"]==SB_RUN and meta["workflow_run"]["head_sha"]==SB and meta["size_in_bytes"]==955976 and meta["digest"]=="sha256:"+SB_DIG and not meta["expired"],"SANDBOX_META")
    need(runmeta["id"]==SB_RUN and runmeta["head_sha"]==SB and runmeta["status"]=="completed" and runmeta["conclusion"]=="success","SANDBOX_RUN")
    j=next(v for v in read(T/"v664-sandbox-jobs.json")["jobs"] if v["id"]==SB_JOB)
    now=read(T/"v664-current-jobs.json")["jobs"]
    own=[v for v in now if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==57 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v664/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(c["status"]=="QI_V664_R1_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==b("candidate-source.lean") and digest(raw)==SRC and ds==q("inventory.json") and len(names)==18 and len(th)==10,"SAME_SOURCE")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(not v["warnings"] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1010 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==276 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        dep=q("dependency-recovery.json");need(len(dep["restored"])==59 and not dep["still_missing"] and dep["overwrites"]==0,"SANDBOX_RECOVERY")
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=57,structured_mcp_count=11,axioms=axes,runner=runner))
    return c,expected,pa,runner
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse",SB+"^")==h.BASE,"INDEPENDENT_PARENT")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v664_r1_independent.py","A\t.github/workflows/qi-v664-r1-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        raw=(CUR/h.SOURCE).read_bytes();txt=raw.decode();need(blob(CUR/h.SOURCE)==BLOB and digest(raw)==SRC,"EXACT_SOURCE")
        ds=h.inventory(txt,root);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(declarations=len(ds),theorems=len(th))
        sb,expected,pa,runner=historical(out,head,raw,ds);receipt["runner"]=runner
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==276,"INDEPENDENT_PARENT_AXES")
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,exact_inputs=current==expected,distinct_runner=runner["distinct"])
        receipt["independent_checks"]=checks;save(out/"independent-checks.json",checks)
        need(receipt["input_stable"] and mp["passed"] and checks["axioms_equal"] and checks["individual_axioms_equal"] and checks["exact_inputs"] and checks["distinct_runner"],"INDEPENDENT_FINAL")
        receipt["status"]="QI_V664_R1_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V664_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V664_R1_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":sys.exit(main())
