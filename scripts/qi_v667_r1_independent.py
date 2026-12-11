"""Independent exact-source certification of Qi v6.67 R1.
Reobserve the archived Sandbox and all parent evidence. No regeneration,
replacement relations, or integration authority.
"""
import argparse,io,json,os,re,shutil,sys,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
import qi_v667_r1_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
SB="50cea8a0bd40c7340781ba2bcc9bf060caed94ae"
SB_TREE="6a75fd4f7882ba2ff4a18d5b146f88f89408e575"
SB_RUN=48711059789
SB_JOB=149734185227
SB_RUNNER=1000448125
SB_ART=16486812043
SB_SIZE=4914129
SB_DIG="dab83a18a6e20680867dc907bef6b735e92466bdc36ad9a60fbd37288af18ecc"
SRC="c87609cabff8a6a37f334247068e743b0679626a50983b9f7aab3f2cb7bea365"
BLOB="090ac8465f2409835cfaf9efeb433e50bd3eb473"
DIRECT="afb2194733920327545f3cd764d53eb37d5e99d568dfb34e83005e74edc5b604"
IMPORT="5aad442d76c8cbaa572c5b416d561717c648c30161d1d350f20d656b7f514767"
FIXED={
 "sandbox.json":"533d96c60025fb4242dece206103413b3b79938e2913f1c005cb58ffdb375a5f",
 "candidate-source.lean":SRC,
 "inputs-before.json":"8fafd5e763ab4f88ae98ab4eb37ff58c229c3f6b3b11ff8cf78ee089dc039125",
 "inventory.json":"3c77b4b516d3dcbdb39b4de13b456ec7d0a21c3c8b2444afbdf27dc9a0a28754",
 "mcp.json":"740be5aa19a00d423f8cd8f9b4f5ab51a037cd5584b453aa4981d59e01800981",
 "mcp-full.json":"3c07d579c853e323c16cee4c6560019eb52fd2eac2e2aff3a317c32536e42be9",
 "parent-audit.json":"d00ede3df0ce57afbc072f8fcc670321fae8735b04c64229e3b09e511c6c3060",
 "mcp-source.json":"5a0b005845f0311f535221226b671edd31c96f826e6d9518e74185a6c4e78497",
 "mcp-import.json":"9c6cf78417b0928c2288a2ccf327d9d57eec25d5ef5c268215e55f66c8cec8f1",
 "source-declaration-observations.json":"109ef29876d2578d1c21fe8ed60b02829048ff48fa87ed293f28f0e4d83725e8",
 "v666-parent-cert.json":"29887a764618b44798702022d833e3e69dcad9551464355d96901930182c6928"
}
def historical(root,out,head):
    p=T/"v667-r1-sandbox.zip"
    need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"SANDBOX_BYTES")
    rm=read(T/"v667-r1-sandbox-run.json");am=read(T/"v667-r1-sandbox-artifact.json")
    need(rm["id"]==SB_RUN and rm["head_sha"]==SB and rm["status"]=="completed" and rm["conclusion"]=="success","SANDBOX_RUN")
    need(am["id"]==SB_ART and am["workflow_run"]["id"]==SB_RUN and am["workflow_run"]["head_sha"]==SB and am["size_in_bytes"]==SB_SIZE and am["digest"]=="sha256:"+SB_DIG and not am["expired"],"SANDBOX_META")
    jobs=read(T/"v667-r1-sandbox-jobs.json")["jobs"]
    j=next(v for v in jobs if v["id"]==SB_JOB)
    own=[v for v in read(T/"v667-current-jobs.json")["jobs"] if v["name"]=="independent" and v["head_sha"]==head]
    need(j["runner_id"]==SB_RUNNER and j["head_sha"]==SB and j["conclusion"]=="success" and len(own)==1 and own[0]["runner_id"] and own[0]["runner_id"]!=SB_RUNNER,"DISTINCT_RUNNER")
    runner=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=SB_RUNNER,independent_run=int(os.environ["GITHUB_RUN_ID"]),independent_job=own[0]["id"],independent_runner=own[0]["runner_id"],distinct=True)
    save(out/"runner-binding.json",runner)
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==100 and z.testzip() is None,"SANDBOX_CRC")
        pref="qi-v667/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in FIXED.items()),"SANDBOX_FIXED_MEMBERS")
        c=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"]
        raw=b("candidate-source.lean");txt=raw.decode();ds=h.inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==22 and len(th)==15,"INVENTORY")
        need(c["status"]=="QI_V667_R1_SANDBOX_GREEN" and c["base"]==h.BASE and c["base_tree"]==h.TREE and c["head"]==SB and c["tree"]==SB_TREE and c["run"]==SB_RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["input_stable"] and not c["independent_ci"] and not c["merge_authority"],"SANDBOX_CERT")
        need(raw==(CUR/h.SOURCE).read_bytes() and blob(CUR/h.SOURCE)==BLOB and c["candidate_origin"]=="authored_R1","EXACT_SOURCE")
        need(c["mcp"]==mp and mp["passed"] and not mp["errors"] and c["direct"]["passed"] and c["lake"]["passed"] and c["mcp_import"]["passed"] and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()),"SANDBOX_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),h.NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"SANDBOX_FULL_MCP")
        term=q("source-declaration-observations.json")
        need([x["name"] for x in term]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"SANDBOX_TERMINAL")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n]==c["mcp_import"]["theorems"][n],"SANDBOX_THEOREM:"+n)
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(expected["local"])==1013 and len(expected["external"])==121,"SANDBOX_INPUTS")
        need(digest(b("candidate.olean"))==DIRECT==c["direct"]["olean_sha256"] and digest(b("import.olean"))==IMPORT==c["lake"]["olean_sha256"] and not c["lake"]["inherited_rebuilds"],"SANDBOX_OLEANS")
        pa=q("parent-audit.json");need(pa["declarations"]==342 and all(v["passed"] for v in pa["results"].values()),"SANDBOX_PARENT")
        parent=z.read("v666-independent.zip")
        need(parent==(T/"v666-independent.zip").read_bytes() and digest(parent)=="10718a0705622a927f9cc1c13eb38ae6401ab2558d6c9beae122cd3b098e36e4","EXACT_PARENT_ARCHIVE")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            pn=pz.namelist();need(len(pn)==len(set(pn))==110 and pz.testzip() is None,"PARENT_CRC")
            need(pz.read("qi-v666/independent.json")==b("v666-parent-cert.json"),"PARENT_CERT_BYTES")
            ps=pz.read("v666-r2-sandbox.zip")
            need(digest(ps)=="60765609f22ebd67fd7bacf99192974036cacbe702bf05556f236d2debb161ba","PARENT_SANDBOX_BYTES")
            with zipfile.ZipFile(io.BytesIO(ps)) as sz:
                sn=sz.namelist();need(len(sn)==len(set(sn))==116 and sz.testzip() is None,"PARENT_SANDBOX_CRC")
                need(json.loads(pz.read("qi-v666/sandbox-archive-audit.json"))["member_sha256"]=={n:digest(sz.read(n)) for n in sn},"PARENT_SANDBOX_MEMBERS")
                fr=json.loads(pz.read("qi-v666/failure-replay.json"))
                for rec in fr["history"]:
                    k=rec["label"];fb=sz.read("v666-"+k+".zip")
                    need(digest(fb)==rec["zip_sha256"],"PARENT_FAILURE_BYTES:"+k)
                    with zipfile.ZipFile(io.BytesIO(fb)) as fz:
                        fn=fz.namelist();need(len(fn)==len(set(fn))==rec["crc_count"] and fz.testzip() is None and rec["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"PARENT_FAILURE_MEMBERS:"+k)
        save(out/"sandbox-archive-audit.json",dict(sha256=SB_DIG,artifact=SB_ART,member_sha256={n:digest(z.read(n)) for n in ns},crc_count=100,structured_mcp_count=16,axioms=axes,runner=runner,parent_archive_sha256=digest(parent)))
    return c,raw,ds,expected,pa,runner
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=h.BASE,base_tree=h.TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC,independent_ci=False,merge_authority=False,candidate_regenerated=False)
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==SB and cmd(CUR,"git","rev-parse",SB+"^{tree}")==SB_TREE and cmd(CUR,"git","rev-parse","HEAD~2")==h.BASE and cmd(CUR,"git","rev-parse",h.BASE+"^{tree}")==h.TREE,"INDEPENDENT_ANCESTRY")
        need(cmd(root,"git","rev-parse","HEAD")==h.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==h.TREE,"CANONICAL")
        allowed={"A\tscripts/qi_v667_r1_independent.py","A\t.github/workflows/qi-v667-r1-independent.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",SB,head).splitlines())==allowed,"INDEPENDENT_SCOPE")
        need(blob(CUR/"scripts/qi_v667_r1_sandbox.py")=="69b591761624803f0d9fb418a13136f247170b17","FIXED_SANDBOX_SCRIPT")
        sb,raw,ds,expected,pa,runner=historical(root,out,head);receipt["runner"]=runner
        txt=raw.decode();names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==BLOB and digest(raw)==SRC,"FIXED_SOURCE")
        receipt.update(declarations=len(ds),theorems=len(th))
        current=h.parent(root,out);need(current==expected,"INDEPENDENT_INPUTS")
        parent=read(out/"parent-audit.json");need(parent["results"]==pa["results"] and parent["declarations"]==342,"INDEPENDENT_PARENT_AXES")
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
        checks=dict(axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],exact_inputs=current==expected,distinct_runner=runner["distinct"],historical_parent_reobserved=True,exact_source_reused=True)
        binaries=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,byte_identity_required=False)
        receipt["independent_checks"]=checks;receipt["binary_observations"]=binaries;save(out/"independent-checks.json",checks);save(out/"binary-observations.json",binaries)
        need(receipt["input_stable"] and mp["passed"] and all(checks.values()),"INDEPENDENT_FINAL")
        receipt["status"]="QI_V667_R1_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V667_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V667_R1_INDEPENDENT_LEAN_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
