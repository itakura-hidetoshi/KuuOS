"""Qi v6.64 R1: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, sys, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v664_mcp_helper as h
BASE="d9d747b544601cc80da907c074af996810a85ee9"
TREE="4328b3891e0a42957e801ab729c6488215447d2e"
MOD="KUOS.Architecture.QiC60StrictCornerDescentV6_64"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV664."
PARENT="KUOS.Architecture.QiC60VertexFaceCornerCoherenceV6_63"
PNS="KUOS.Architecture.QiC60SharedEdgeV663."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="09a615f71d536bb8c020c9c01ee349805b7109c1"
PBLOB="742e9f71a83ca022b0567db0c89ac2fea9906640"
PSHA="885cb9f68d950763e5e8cab6c46b0941f376d3d16f65340fc4ac02558c39ffce"
POLE="a66afa8bf243ec2137a467a34a0dd6444e2a30adcea6bacd80b3b240f4805e10"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive) ([sS]electedV664\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV664\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    for name,size,dig in ARCHIVES:
        p=T/name;need(p.stat().st_size==size and sha(p)==dig,"ARCHIVE:"+name)
    with zipfile.ZipFile(T/ARCHIVES[0][0]) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==82 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v663/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json");need(digest(z.read(pref+"independent.json"))=="cfe3addb09186cf3ca0ae7977b488ba1e071166422f49f5611a92a4f67e6b463","CERT_HASH")
        need(cert["status"]=="QI_V663_R3_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()),"CERT")
        need(cert["mcp"]["passed"] and cert["direct"]["passed"] and cert["lake"]["passed"] and cert["mcp_import"]["passed"],"PARENT_PHASES")
        p=root/"formal"/module_path(PARENT,".lean")
        need(blob(p)==PBLOB and sha(p)==PSHA and p.read_bytes()==z.read(pref+"candidate-source.lean") and digest(z.read(pref+"import.olean"))==POLE,"PARENT_SOURCE_OLEAN")
        axes=cert["mcp"]["axioms"];need(len(axes)==44 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXIOMS")
        want=q("inputs-before.json");need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1009 and len(want["external"])==121,"PARENT_INPUTS")
        want=deepcopy(want);want["local"][PARENT]=dict(source=PSHA,olean=POLE)
        save(out/"parent-cert.json",cert)
    pre,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta),"PARENT_INPUT_MISMATCH")
    missing={m for m,v in pre["local"].items() if v["olean"] is None}
    initial=sorted(missing);restored={};seen=set()
    def recover(z,origin,depth=0):
        need(depth<=40,"ARCHIVE_DEPTH")
        ns=z.namelist();need(len(ns)==len(set(ns)),"DUPLICATE_MEMBERS:"+origin)
        for n in ns:
            if not missing:return
            if not n.endswith(".olean"):continue
            data=z.read(n);d=digest(data)
            for m in sorted(missing):
                if want["local"][m]["olean"]!=d:continue
                dest=root/".lake/build/lib/lean"/module_path(m)
                need(not dest.exists() and not dest.is_symlink(),"NO_OVERWRITE:"+m)
                write(dest,data);need(sha(dest)==d,"RESTORE_HASH:"+m)
                missing.remove(m);restored[m]=dict(archive=origin,member=n,sha256=d)
                break
        for n in ns:
            if not missing:return
            if not n.endswith(".zip"):continue
            data=z.read(n);d=digest(data)
            if d in seen:continue
            seen.add(d)
            with zipfile.ZipFile(io.BytesIO(data)) as child:recover(child,origin+"!"+n,depth+1)
    for name,_,_ in ARCHIVES:
        if not missing:break
        with zipfile.ZipFile(T/name) as z:recover(z,name)
    save(out/"dependency-recovery.json",dict(initial_absent=initial,restored=restored,still_missing=sorted(missing),overwrites=0))
    need(not missing,"MISSING_DEPENDENCIES:"+repr(sorted(missing)))
    current,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta) and all(v["olean"] is not None for v in current["local"].values()),"RECOVERED_INPUTS")
    save(out/"canonical-versus-historical-inputs.json",delta)
    parents=cert["parent_audit"]
    expected=[(ns,parents[label]["axioms"]) for label,_,ns,count in h.PARENTS]
    expected.append((PNS,axes))
    need(sum(len(a) for _,a in expected)==276,"PARENT_COUNT")
    pf=out/"parent-all.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected:
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=276,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current
def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="authored_R1")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==BASE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v664_r1_sandbox.py",".github/workflows/qi-v664-r1-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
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
        receipt["status"]="QI_V664_R1_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V664_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V664_R1_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
