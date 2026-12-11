"""Qi v6.69 R3: exact R1/R2 diagnostic replay and bounded CodeAI sequential-tactic repair, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v669_mcp_helper as h
BASE="c10037b780eb4634279669291c4de035ea8efe37"
TREE="ab5d9473dbd61c80837a8fd8b9655840566af4c6"
MOD="KUOS.Architecture.QiC60StrictLocalBicategoryDescentV6_69"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV669."
PARENT="KUOS.Architecture.QiC60StrictReceiverBicategoryDescentV6_68"
PNS="KUOS.Architecture.QiC60SharedEdgeV668."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="9dd0f92795e541c97a986f5e5629cb7e625cd935"
PBLOB="04b1d7f37e446ce60faedc406c1940e1e2eca730"
PSHA="350c70eee607ff7b0c55cd2b74ae409f89f78a4fd90813bd16d8469d94dbb646"
POLE="6829a2c7d0683636f3d46c55940c0483c5182a6ac6f43c0bb6bd351a9c13ed61"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV669\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV669\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT,"Mathlib.CategoryTheory.Bicategory.Functor.Pseudofunctor"],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v668_parent as old
    p=T/"v668-independent.zip"
    dig="2da35f035661d6c8faf202bc3001403b09f2068e99d96f94c5b3fbe85c3a7bdd"
    need(p.stat().st_size==9817951 and sha(p)==dig,"PARENT_ARCHIVE")
    rm=read(T/"v668-independent-run.json");am=read(T/"v668-independent-artifact.json")
    need(rm["id"]==48735066140 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16497670596 and am["workflow_run"]["id"]==48735066140 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==9817951 and not am["expired"],"PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==125 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v668/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))=="a5b1393c2a1e511a36d95d39c311463abaa92683093d6016ccfe97a36a4b3adb","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V668_R2_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"] and cert["failure_replayed"],"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=z.read(pref+"candidate-source.lean");ole=z.read(pref+"import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1014 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==23 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==364 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v668-r2-sandbox.zip")
        need(digest(sb)=="a97ae1355c4cfc4da8d00a444506c8e134553ba09eb1813908dffc45920696a2","PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==128 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            failure=zz.read("v668-r1.zip")
            need(digest(failure)=="1c9295a01ac7036f4b20f14f04c6bb459a9b0677f30f727ceb1a833fde42b1c2" and failure==(T/"v668-r1.zip").read_bytes(),"R1_FAILURE_RETAINED")
            with zipfile.ZipFile(io.BytesIO(failure)) as fz:
                need(len(fz.namelist())==82 and fz.testzip() is None,"R1_FAILURE_CRC")
        save(out/"v668-parent-cert.json",cert)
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
    need(sum(len(x) for x in expected.values())==387,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=387,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current

R1_HEAD="31be0840711741af38785b39837effd405fa402d"
R1_TREE="44367a4ae8201c00a6fd38aaebca000c53545feb"
R1_BRANCH="validation/qi-v669-r1-strict-local-bicategory-20261211"
R1_SOURCE_SHA="12b05b511242c1128ed0fd92f0ab1387ff2e873e0f25640b60edaf5f00263d10"
R1_SOURCE_BLOB="bf431948bbb262509e301d4bbd9f12fbb01cc838"
R1_ARCHIVE_SHA="0c70a3a6c7c363b0ded8518bddec7ac21213c85cb20b184cdb77b1a721ab8883"
R1_SIZE=17708449
R1_DIAGNOSTICS=[(88,"selectedV665Lift_comp"),(89,"selectedV665Lift_read"),(99,"selectedV665Lift_read"),(128,"selectedV665Lift_comp"),(129,"selectedV665Lift_read"),(139,"selectedV665Lift_read"),(179,"selectedV665Lift_read")]
R1_MEMBER_HASHES={
 "direct.log":"73209c9bc5cff45e4124628d0f638d94b07d1daa63c0883d138e655d8eae10d1",
 "direct.json":"eaf4cfc2a21744403de8bf4c7cac1446daa35ed36846dabdebde5b6f7d9123c9",
 "sandbox.json":"7401a6d841c368d00628ea93be9ab1ce3a62a1176af4e7085c745a6808a7ad8d",
 "mcp-full.json":"85a184f4fb10a365f3aaff7316a5698637a98d5fee33149688aa7d34e21b2cfe",
 "mcp-source.json":"f744e36898e28416ab8b9f868a24c76fb1e74ffd223bd22004a6644fa46cdbfc",
 "source-declaration-observations.json":"02384e176ecc8da4d8317343e0b395ebf807f14508c045d785e8cc7e1a5cd29a",
 "candidate-source.lean":R1_SOURCE_SHA,
 "inputs-before.json":"29c6ad2bb00767aaee52e9f70b79ebd15c80a08d54f61db3a5a381b7bca64501",
 "parent-audit.json":"54b894952e213ce9144d8abbe868a3908fad15167399cc859882c1ab62f68d70"}
def replay_r1(root,out,raw,ds):
    p=T/"v669-r1.zip"
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_ARCHIVE_SHA,"R1_ARCHIVE")
    rm=read(T/"v669-r1-run.json");am=read(T/"v669-r1-artifact.json")
    need(rm["id"]==48752505064 and rm["head_sha"]==R1_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","R1_RUN")
    need(am["id"]==16505775620 and am["workflow_run"]["id"]==48752505064 and am["workflow_run"]["head_sha"]==R1_HEAD and am["digest"]=="sha256:"+R1_ARCHIVE_SHA and am["size_in_bytes"]==R1_SIZE and not am["expired"],"R1_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==111 and z.testzip() is None,"R1_CRC")
        pref="qi-v669/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        for n,v in R1_MEMBER_HASHES.items():need(digest(b(n))==v,"R1_MEMBER:"+n)
        need(b("candidate-source.lean")==raw==b("authored-proposal.lean") and digest(raw)==R1_SOURCE_SHA and blob(CUR/SOURCE)==R1_SOURCE_BLOB,"R1_SOURCE")
        c=q("sandbox.json");mp=q("mcp-source.json");dr=q("direct.json")
        need(c["head"]==R1_HEAD and c["tree"]==R1_TREE and c["base"]==BASE and c["status"]=="HOLD" and c["obstruction"]=="RuntimeError('DIRECT')" and c["codeai_admitted"] and not c["merge_authority"],"R1_TERMINAL")
        names=[d["name"] for d in ds];axes=mp["axioms"]
        need(c["mcp"]==mp and mp["passed"] and set(axes)==set(names) and all(set(a)<=AX for a in axes.values()) and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]),"R1_MCP")
        raw_mcp=q("mcp-full.json");observations=q("source-declaration-observations.json")
        d=structured(raw_mcp)
        need(d["success"] and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in d["items"]),"R1_RAW_MCP")
        aa,issues=audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(aa==axes and good(issues) and [x["name"] for x in observations]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in observations),"R1_OBSERVATIONS")
        need(c["direct"]==dr and not dr["passed"] and dr["exit_code"]==1 and dr["olean_sha256"] is None and dr["axioms"]==axes and good(dr["issues"]),"R1_DIRECT")
        log=b("direct.log").decode();errors=re.findall(r"(?m)^"+re.escape(str(SOURCE))+r":(\d+):\d+: error: This simp argument is unused:\n  (\w+)\s*$",log)
        need([(int(i),v) for i,v in errors]==R1_DIAGNOSTICS and len(re.findall(r"(?m)^.*:\d+:\d+: (?:error|warning):",log))==7,"R1_DIAGNOSTIC_EXACT_SCOPE")
        da,di=audit(log,NS,names);need(da==axes and good(di),"R1_DIRECT_AXIOMS")
        prior=q("inputs-before.json");pa=q("parent-audit.json")
        need(prior==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and len(prior["local"])==1015 and len(prior["external"])==121,"R1_INPUT_STABLE")
        need(pa["declarations"]==387 and all(x["passed"] for x in pa["results"].values()),"R1_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["source_sha256"]==R1_SOURCE_SHA and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"R1_CODEAI")
        report=dict(status="R1_DIRECT_LINTER_ONLY_OBSERVED",source_sha256=R1_SOURCE_SHA,archive_sha256=R1_ARCHIVE_SHA,diagnostics=R1_DIAGNOSTICS,clean_axioms=axes,crc_count=len(ns),parent_count=387,member_sha256={n:digest(z.read(n)) for n in ns},merge_authority=False)
        save(out/"r1-failure-replay.json",report);write(out/"r1-direct.log",b("direct.log"));save(out/"r1-mcp-full.json",raw_mcp);save(out/"r1-source-observations.json",observations)
        return raw_mcp,observations,report,prior,pa

def repair_form(original):
    lines=original.splitlines(keepends=True)
    need(len(lines)==290,"R1_SOURCE_LINES")
    for i,unused in R1_DIAGNOSTICS:
        line=lines[i-1]
        if unused=="selectedV665Lift_comp":
            before="    simp only [selectedV665Lift_comp, selectedV665Lift_id,\n"
            after="    simp only [selectedV665Lift_id,\n"
        else:
            before="      selectedV666Lift_horizontal, selectedV665Lift_read] <;>\n"
            after="      selectedV666Lift_horizontal] <;>\n"
        need(line==before,"EXACT_DIAGNOSTIC_LINE:"+str(i))
        lines[i-1]=after
    result="".join(lines)
    need(len(result.splitlines())==290 and sum(a!=b for a,b in zip(original.splitlines(),result.splitlines()))==7,"REPAIR_SCOPE")
    return result

R2_HEAD="d995c4cee08e348211852fd8114700edaf7757dc"
R2_TREE="df411ce83c8e2b7b03b8a6d9049d0fad23bc628d"
R2_SOURCE_SHA="02f1b6d13ca462ee2af6b26a0483d2e7c0de9cd0bf236437a5c2e5a4b3a8272b"
R2_SOURCE_BLOB="fb0a5723db207b6fc7fb6fc1991c952d4396dae4"
R2_ARCHIVE_SHA="12f202ffef62e745eb5b6141351acd6da8361b9c5189685961cbe862dec3198c"
R2_SIZE=35320097
R2_PATCH_SHA="f3aacf9a9ca1dd0ea50c79d6c5c2c11b51f22baa965891bfac9e4783e9445377"
R2_DIAGNOSTICS=list(range(89,200,10))
R2_MEMBER_HASHES={
 "sandbox.json":"8af749e0afed1646aa84a682cbd701f19091bbade5222fab65a99bcd3c2afdf6",
 "direct.json":"a64a9ec24da16af177d0c238f72f70d279058e186028951b000485498124043f",
 "direct.log":"288111d08921e35667b8cd5792e716f77110f9278bb4cac2d930910980d672e0",
 "candidate-source.lean":R2_SOURCE_SHA,
 "original-source.lean":R1_SOURCE_SHA,
 "mcp-full.json":"85a184f4fb10a365f3aaff7316a5698637a98d5fee33149688aa7d34e21b2cfe",
 "mcp-source.json":"33b78d27d64c4fc0a2c765e8e4136058204caa04cae52d79ce006df743ee4f30",
 "source-declaration-observations.json":"02384e176ecc8da4d8317343e0b395ebf807f14508c045d785e8cc7e1a5cd29a",
 "inputs-before.json":"29c6ad2bb00767aaee52e9f70b79ebd15c80a08d54f61db3a5a381b7bca64501",
 "parent-audit.json":"59a565ab95f5200bd5a21fabb802a3d737375722609163e6540379aff7e2c11c",
 "r1-failure-replay.json":"cda8d492374e364a19773ba1002dd99946125c506d3213267731cfdca77f02b5",
 "repair-selection.json":"f5275f6aad77c906234d93bb879f74a8becd6ddfbbf47b7ac6a27e88bcb8a04f",
 "codeai/portfolio.json":"55da9542226b695243a658f211a4a307ceb9cc0472522bd79f4a26ac9fe0a2d5",
 "codeai/synthesis-receipt.json":"33ac9026e1f054b9b3ad0a9e42dec3d310cce480483aee4f146e58c21543faa5",
 "codeai/remove-seven-unused-simp-arguments/candidate.diff":R2_PATCH_SHA}

def replay_r2(root,out,raw,ds,r1full,r1terminal,r1failure,prior,pa):
    p=T/"v669-r2.zip"
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_ARCHIVE_SHA,"R2_ARCHIVE")
    rm=read(T/"v669-r2-run.json");am=read(T/"v669-r2-artifact.json")
    need(rm["id"]==48755636680 and rm["head_sha"]==R2_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","R2_RUN")
    need(am["id"]==16507747252 and am["workflow_run"]["id"]==48755636680 and am["workflow_run"]["head_sha"]==R2_HEAD and am["digest"]=="sha256:"+R2_ARCHIVE_SHA and am["size_in_bytes"]==R2_SIZE and not am["expired"],"R2_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==119 and z.testzip() is None,"R2_CRC")
        pref="qi-v669/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        for n,v in R2_MEMBER_HASHES.items():need(digest(b(n))==v,"R2_MEMBER:"+n)
        nested=z.read("v669-r1.zip")
        need(nested==(T/"v669-r1.zip").read_bytes() and digest(nested)==R1_ARCHIVE_SHA,"R2_NESTED_R1")
        with zipfile.ZipFile(io.BytesIO(nested)) as n:
            need(len(n.namelist())==111 and n.testzip() is None and q("r1-failure-replay.json")["member_sha256"]=={x:digest(n.read(x)) for x in n.namelist()},"R2_NESTED_R1_MEMBERS")
        need(q("r1-failure-replay.json")==json.loads(json.dumps(r1failure)) and b("original-source.lean")==raw,"R2_R1_REPLAY")
        c=q("sandbox.json");mp=q("mcp-source.json");dr=q("direct.json");axes=mp["axioms"];names=[d["name"] for d in ds]
        need(c["head"]==R2_HEAD and c["tree"]==R2_TREE and c["base"]==BASE and c["status"]=="HOLD" and c["obstruction"]=="RuntimeError('DIRECT')" and c["failure_replayed"] and c["codeai_admitted"] and c["preserved_r1_axioms"]==16 and not c["merge_authority"] and c["source_blob"]==R2_SOURCE_BLOB and c["source_sha256"]==R2_SOURCE_SHA,"R2_TERMINAL")
        need(c["mcp"]==mp and mp["passed"] and axes==r1failure["clean_axioms"] and set(axes)==set(names) and all(set(a)<=AX for a in axes.values()) and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]),"R2_MCP")
        full=q("mcp-full.json");terminal=q("source-declaration-observations.json");d=structured(full)
        need(full==r1full and terminal==r1terminal and d["success"] and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in d["items"]),"R2_RAW_MCP")
        aa,issues=audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(aa==axes and good(issues) and [x["name"] for x in terminal]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in terminal),"R2_OBSERVATIONS")
        need(c["direct"]==dr and not dr["passed"] and dr["exit_code"]==1 and dr["olean_sha256"] is None and dr["axioms"]==axes and good(dr["issues"]),"R2_DIRECT")
        log=b("direct.log").decode()
        errors=re.findall(r"(?m)^"+re.escape(str(SOURCE))+r":(\d+):\d+: error: Used `tac1 <;> tac2` where `\(tac1; tac2\)` would suffice$",log)
        need([int(i) for i in errors]==R2_DIAGNOSTICS and len(re.findall(r"(?m)^.*:\d+:\d+: (?:error|warning):",log))==12,"R2_DIAGNOSTIC_EXACT_SCOPE")
        da,di=audit(log,NS,names);need(da==axes and good(di),"R2_DIRECT_AXIOMS")
        need(prior==q("inputs-before.json")==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and q("parent-audit.json")["results"]==pa["results"] and q("parent-audit.json")["declarations"]==387,"R2_PARENT_INPUT_STABLE")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json");sel=q("repair-selection.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["source_sha256"]==R2_SOURCE_SHA and port["candidates"][0]["source_blob"]==R2_SOURCE_BLOB and port["candidates"][0]["diff_sha256"]==R2_PATCH_SHA and not sr["merge_authority_granted"] and not sr["verification_authority_granted"] and sel["status"]=="SOURCE_MCP_GREEN" and sel["preserved_r1_axioms"]==16,"R2_CODEAI")
        work=out/"r2-exact-patch-replay";work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/SOURCE,raw)
        patch=out/"r2-archived-candidate.diff";write(patch,b("codeai/remove-seven-unused-simp-arguments/candidate.diff"))
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        r2raw=(work/SOURCE).read_bytes()
        need(r2raw==b("candidate-source.lean")==repair_form(raw.decode()).encode() and digest(r2raw)==R2_SOURCE_SHA and blob(work/SOURCE)==R2_SOURCE_BLOB and inventory(r2raw.decode(),root)==ds,"R2_EXACT_PATCH_MATERIALIZATION")
        report=dict(status="R2_DIRECT_SEQUENCE_LINTER_ONLY_OBSERVED",source_sha256=R2_SOURCE_SHA,archive_sha256=R2_ARCHIVE_SHA,diagnostics=R2_DIAGNOSTICS,clean_axioms=axes,crc_count=len(ns),parent_count=387,member_sha256={n:digest(z.read(n)) for n in ns},nested_r1_sha256=R1_ARCHIVE_SHA,patch_replayed=True,merge_authority=False)
        save(out/"r2-failure-replay.json",report);write(out/"r2-direct.log",b("direct.log"));save(out/"r2-mcp-full.json",full);save(out/"r2-source-observations.json",terminal);write(out/"r2-source.lean",r2raw)
        return full,terminal,report,r2raw

def repair_sequence(r2raw):
    lines=r2raw.decode().splitlines(keepends=True)
    need(len(lines)==290 and digest(r2raw)==R2_SOURCE_SHA,"R2_SOURCE_LINES")
    original=list(lines)
    for i in R2_DIAGNOSTICS:
        need(lines[i-1].endswith(" <;>\n") and lines[i].startswith("      exact @Bicategory."),"R2_EXACT_SEQUENCE_LINE:"+str(i))
        lines[i-1]=lines[i-1].removesuffix(" <;>\n")+"\n"
        lines[i]=lines[i][2:]
    candidate="".join(lines)
    need(len(candidate.splitlines())==290 and sum(a!=b for a,b in zip(original,lines))==24 and digest(candidate.encode())=="23e452f08ec596b418a303d12081359eac00082a91f0bcf2ab3a0ba7018af94d","R3_EXACT_REPAIR_SCOPE")
    return candidate

NATIVE={
"runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
"runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
"runtime/kuuos_codeai_candidate_patch_envelope_v0_1.py":"2b4625277bde47c7575b936ab916551260c0e8f5",
"examples/codeai_intent_repository_observation_envelope_v0_1.json":"f454b3ba4fe87cb13b97e0705e1b351dadf9e7e4",
"examples/codeai_autonomous_structured_edit_synthesis_v0_1.json":"b905db81ba729a07ac97cfd3b4ffc6c442cab01d",
"examples/codeai_candidate_patch_envelope_v0_1.json":"d440b4d8350462f30b6a217df60bebe8e0c0b01c",
"formal/Kuu/F112/PolygonDisk.lean":"a15478b385b15766e5ff72e5282fb0aecbe660fa",
"formal/KUOS/Architecture/QiC60FiniteWitnessedHolonomyV6_58.lean":"f82c225d091b1fe2e4be8693c3dc0062276ca6da"
}
def fixture(n):return read(CUR/"examples"/n)


def admit_repair(out, original, candidate, root, full, terminal, failure, parent_audit, parent_inputs):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=R1_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictReceiverBicategoryDescentV6_68.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60StrictNativeCoherenceDescentV6_67.lean")}
    need(repo[target]==original and digest(original.encode())==R1_SOURCE_SHA and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_R1_SOURCE")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v669-r3-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r3",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["replay exact R1 and R2 raw MCP, direct Lean diagnostics and fixed archives","retain the seven diagnosed R1 simp argument removals and replace exactly twelve diagnosed unnecessary sequence-focus combinators by ordinary sequential tactics","preserve all sixteen declarations, warningAsError, all linters and proof structure","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["both R1 and R2 source MCP observations retained all sixteen axiom sets; R2 direct Lean rejected only twelve unnecessary sequence-focus combinators","R2 admitted source is preserved in its artifact, so the new candidate is a cumulative patch against the exact tracked R1 source","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","preserve all sixteen R1 and R2 axiom sets and fixed parent axioms"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1_BRANCH,tree_digest=R1_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(failure),canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"retain-r2-simp-repair-and-use-sequential-tactics":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r3",intent_text="The fixed R2 patch replays byte-for-byte, and its archived direct Lean rejected exactly twelve unnecessary sequence-focus combinators. Retain all seven R1 simp removals, change only those twelve R2 sequences, preserve every theorem statement and validator. Evidence: "+json.dumps(failure["diagnostics"],ensure_ascii=False),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":r1-r2-direct-linter-diagnostics"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r3",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+tag,producer_session_id=label+"-session-"+tag,response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:provider(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and res.receipt is not None and len(res.candidates)==len(strategies),"NATIVE_SYNTHESIS")
    need(all(res.receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"AUTHORITY")
    save(out/"synthesis-receipt.json",res.receipt)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["added_paths"]==[] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==candidate,"EXACT_LIMITED_REPAIR");inventory(raw.decode(),root);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]










def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==R2_HEAD and cmd(CUR,"git","rev-parse","HEAD~2")==R1_HEAD and cmd(CUR,"git","rev-parse","HEAD~3")==BASE and cmd(CUR,"git","rev-parse",R2_HEAD+"^{tree}")==R2_TREE and cmd(CUR,"git","rev-parse",R1_HEAD+"^{tree}")==R1_TREE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={"scripts/qi_v669_r3_codeai_sandbox.py",".github/workflows/qi-v669-r3-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",R2_HEAD,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==16 and len(th)==7,"DECLARATION_COUNT")
        write(out/"original-source.lean",raw)
        full,terminal,failure,prior,pa=replay_r1(root,out,raw,ds)
        r2full,r2terminal,r2failure,r2raw=replay_r2(root,out,raw,ds,full,terminal,failure,prior,pa)
        receipt["failure_replayed"]=True;receipt["r2_failure_replayed"]=True
        current=parent(root,out);save(out/"inputs-before.json",current)
        need(current==prior and read(out/"parent-audit.json")["results"]==pa["results"],"R1_EXACT_INPUT_AND_PARENT")
        candidate=repair_sequence(r2raw)
        combined=dict(diagnostics=dict(r1=failure["diagnostics"],r2=r2failure["diagnostics"]),r1=failure,r2=r2failure)
        portfolio=admit_repair(out/"codeai",txt,candidate,root,dict(r1=full,r2=r2full),dict(r1=terminal,r2=r2terminal),combined,pa,current)
        need(len(portfolio)==1,"CODEAI_PORTFOLIO")
        label,materialized=portfolio[0]
        need(materialized.decode()==candidate,"EXACT_REPAIR")
        raw=materialized;txt=raw.decode()
        newds=inventory(txt,root);need(newds==ds,"DECLARATION_RETENTION")
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(source_blob=blob(out/"candidate-source.lean"),source_sha256=digest(raw),declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_provider="bounded_authored_strategy_not_live_model",selected_candidate=label,original_source_sha256=R1_SOURCE_SHA,r2_source_sha256=R2_SOURCE_SHA)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        retained=sum(mp["axioms"].get(k)==v for k,v in failure["clean_axioms"].items())
        receipt["preserved_r1_axioms"]=retained
        retained2=sum(mp["axioms"].get(k)==v for k,v in r2failure["clean_axioms"].items())
        receipt["preserved_r2_axioms"]=retained2
        eligible=mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw and retained==16 and retained2==16
        save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,preserved_r1_axioms=retained,preserved_r2_axioms=retained2,merge_authority=False))
        need(eligible,"SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V669_DIRECT_FAILURE_LOG",log,flush=True)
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
        mp["theorems"]=individual["theorems"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th)
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        need(receipt["input_stable"] and mp["passed"],"FINAL")
        receipt["status"]="QI_V669_R3_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V669_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V669_R3_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
