"""Qi v6.66 R1: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, sys, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v666_mcp_helper as h
BASE="b11fe75cb8a3c39c51d60c36183832f61335695e"
TREE="ce9f42d31dd9f1bff9fc9494f89ce2fa366a3e02"
MOD="KUOS.Architecture.QiC60StrictHorizontalComparisonDescentV6_66"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV666."
PARENT="KUOS.Architecture.QiC60StrictComparisonDescentV6_65"
PNS="KUOS.Architecture.QiC60SharedEdgeV665."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="ccb47ce94c5abd93936ac65fb33a273723553b19"
PBLOB="56cd567b1b2cbc23323d194f78cbf593cff3b7fc"
PSHA="42dcfa49c32b3cefa68688ce225d8b3f7c1a2648f176e077ba63a805fb3b0f9d"
POLE="b28c2afa2da956075b12576db5dbe59f92d5e35689cba2539cc131f76f40fdb8"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive) ([sS]electedV666\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV666\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v665_parent as old
    h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
    p=T/"v665-independent.zip"
    dig="635d996d188370cc6a017706865c209085c95379a7cd7407f0c368d99e488c0a"
    need(p.stat().st_size==5820875 and sha(p)==dig,"PARENT_ARCHIVE")
    rm=read(T/"v665-independent-run.json");am=read(T/"v665-independent-artifact.json")
    need(rm["id"]==48673547127 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16467904005 and am["workflow_run"]["id"]==48673547127 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==5820875 and not am["expired"],"PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==93 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v665/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))=="6a8ea008a2281fba2fb9c6d715cce9c3f53f21dc4226785d11ffee6dd325cfd2","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V665_R3_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"],"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=z.read(pref+"candidate-source.lean");ole=z.read(pref+"import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1011 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==27 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==294 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v665-sandbox.zip")
        need(digest(sb)=="86cbcd6f53ae1b478bf1a7ed38bfe206f082f5dfdc40414da9a3a0d1d7c665d9","PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==96 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            for k,count,hashval in (("r1",44,"082a91916b72b6693d996cdd95d365ee79a89054a078896dd18425c69fda0c4b"),("r2",63,"a34ee6394d28b8c75026abeb110af642aabeb3f3e8f43fa492970b9636beb182")):
                rr=zz.read("v665-"+k+".zip")
                need(digest(rr)==hashval,"PARENT_FAILURE_SHA:"+k)
                with zipfile.ZipFile(io.BytesIO(rr)) as fz:
                    need(len(fz.namelist())==len(set(fz.namelist()))==count and fz.testzip() is None,"PARENT_FAILURE_CRC:"+k)
        save(out/"v665-parent-cert.json",cert)
    inherited=out/"ancestor-recovery";inherited.mkdir()
    current=old.parent(root,inherited)
    need(current["local"].keys()==want["local"].keys(),"PARENT_LOCAL_SCOPE")
    need(all(current["local"][m]["source"]==v["source"] for m,v in want["local"].items()),"PARENT_SOURCE_SCOPE")
    need(all(current[k]==want[k] for k in want if k!="local"),"PARENT_EXTERNAL_SCOPE")
    oldaudit=read(inherited/"parent-audit.json")
    need(oldaudit["results"]==prev["results"],"ANCESTRAL_AXIOM_MATCH")
    want=deepcopy(want);want["local"][PARENT]=dict(source=PSHA,olean=POLE)
    pre,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta),"CURRENT_SOURCE_SCOPE")
    dest=root/".lake/build/lib/lean"/module_path(PARENT)
    restored=False
    if pre["local"][PARENT]["olean"] is None:
        need(not dest.exists() and not dest.is_symlink(),"PARENT_NO_OVERWRITE")
        write(dest,ole);need(sha(dest)==POLE,"PARENT_RESTORE")
        restored=True
    current,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta) and all(v["olean"] is not None for v in current["local"].values()),"PARENT_RECOVERY")
    save(out/"canonical-versus-historical-inputs.json",delta)
    save(out/"dependency-recovery.json",dict(parent_restored=restored,overwrites=0))
    expected=dict((k,v["axioms"]) for k,v in prev["results"].items());expected[PNS]=axes
    need(sum(len(x) for x in expected.values())==321,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=321,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="authored_R1")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")=="e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389" and cmd(CUR,"git","rev-parse","HEAD~2")=="0d0f9e6f4bf4635896e366fcb1472821b07f22ce" and cmd(CUR,"git","rev-parse","HEAD~3")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(CUR,"git","rev-parse","e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389^{tree}")=="8becb4ba9e8effb71e0ac54b191c86f2def0291b" and cmd(CUR,"git","rev-parse","0d0f9e6f4bf4635896e366fcb1472821b07f22ce^{tree}")=="b7950cfdc6abdbf834e392ad7d89182d76f77a4d" and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v666_r1_sandbox.py",".github/workflows/qi-v666-r1-sandbox.yml","scripts/qi_v666_r1b_sandbox.py",".github/workflows/qi-v666-r1b-sandbox.yml","scripts/qi_v666_r1c_sandbox.py",".github/workflows/qi-v666-r1c-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        need(blob(CUR/SOURCE)=="cd78eae3b563e81a4605781b7153989843cd7cc4","UNCHANGED_LEAN_SOURCE")
        need(tree!=" 8becb4ba9e8effb71e0ac54b191c86f2def0291b".strip() and cmd(CUR,"git","rev-parse","HEAD~3")==BASE,"R1C_PARENT")
        p=read(T/"v665-cache-artifact.json")
        need(p["id"]==16474601037 and p["digest"]=="sha256:25afc31c00ce6fc8ba5bebd8d5f4cc3f5b0c46d513982e711e3d4f9bb5ed12ea" and p["size_in_bytes"]==940783259,"CACHE_FIXED")
        save(out/"cache-transport-observation.json",dict(prior_run=48686715261,prior_head="0d0f9e6f4bf4635896e366fcb1472821b07f22ce",publisher_run=48685768576,cache_artifact=16474601037,diagnostics_artifact=16472479553,source_unchanged=True,prior_run_terminal_claim=False,r1b_run=48686898821,r1b_head="e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389",ancestry_method="fixed_sha_and_explicit_tilde_distance"))
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(source_blob=blob(CUR/SOURCE),source_sha256=digest(raw),declarations=len(ds),theorems=len(th))
        current=parent(root,out);save(out/"inputs-before.json",current)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct;need(direct["passed"],"DIRECT")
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
        mp["theorems"]=individual["theorems"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th)
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        need(receipt["input_stable"] and mp["passed"],"FINAL")
        receipt["status"]="QI_V666_R1C_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V666_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V666_R1C_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
