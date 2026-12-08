#!/usr/bin/env python3
"""Independent fresh hosted job: exact R4 archive, restored dependency bytes,
fresh full actual MCP, direct Lean and Lake import. No merge authority."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import sys
import time
import zipfile

import qi_v651_r4_light_sandbox as sb
import qi_v651_r4_replay as replay
import qi_v651_r3_recovery as dep

HEAD="30c556193567d02a9a4ed4cb03bddecbb255d26a"
TREE="e56debd70b5ae537a4d5ed9d7c078455ffb008e3"
RUN=48071098444
JOB=147493835349
ART=16172543923
SIZE=16354867
DIGEST="cb9da60d751b16c8be11c7d76cb5779a6f495db5aa7eb1223367ccedae732717"
SOURCE="17809ba946cecc3d7bec71cbd15d5b927f425486294c059995262c857c5b440d"
DIRECT="341c65acd1a5fd43056d9c3e1a2b31a42f8ac7fc463cb9e0a2fde6b4c2cdfb0a"
IMPORT="9bbaaa38cd5b5daaddf5309cfbd276d20519717ae11cd77512432acfae5971c0"
CAPSULE="cb41c4cf63381a578528285975e536d63affd2742f3355f8e769caa30c3133e8"
INPUTS="35c33418e709f2cabea8d86963718c4c765a6067db058ece87be55a9c201d825"
RECEIPT="5266325f14cec5533f04dcc11b7634cdd6255b5b4762b62b39b0df8da2b976f4"
FILES={"scripts/qi_v651_r4_independent.py",".github/workflows/qi-v651-r4-independent.yml"}
NS=sb.NS
need,read,save,sha,cmd=sb.need,sb.read,sb.save,sb.sha,sb.cmd

def digest(data):
    return hashlib.sha256(data).hexdigest()

def archive():
    return Path(os.environ["RUNNER_TEMP"])/"qi-v651-r4-original.zip"

def verify_binding(cur):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==HEAD and cmd(cur,"git","rev-parse",HEAD+"^{tree}")==TREE,"INDEPENDENT_HEAD")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",HEAD,h).splitlines())=={"A\t"+p for p in FILES},"APPEND_ONLY")
    need(cmd(cur,"git","diff","--name-status",sb.BASE,h,"--","formal","lakefile.toml","lake-manifest.json","lean-toolchain")=="A\t"+str(sb.SOURCE),"FORMAL_SCOPE")
    need(sb.blob(cur/sb.REPAIRED)==sb.BLOB and sha(cur/sb.REPAIRED)==SOURCE and sb.blob(cur/sb.SOURCE)==sb.ORIGINAL_BLOB,"INDEPENDENT_SOURCE")
    need(int(os.environ["GITHUB_RUN_ID"])!=RUN,"DISTINCT_RUN")
    return h

def verify_archive(cur,out,stage=False):
    p=archive()
    need(p.stat().st_size==SIZE and sha(p)==DIGEST,"R4_ORIGINAL_BYTES")
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==115 and z.testzip() is None,"R4_ZIP")
        hashes={n:digest(z.read(n)) for n in names}
        def j(n): return json.loads(z.read("qi-v651/"+n))
        for n,h in {"candidate-source.lean":SOURCE,"candidate.olean":DIRECT,"import.olean":IMPORT,"dependency-capsule/manifest.json":CAPSULE,"inputs-before.json":INPUTS,"sandbox.json":RECEIPT}.items():
            need(hashes["qi-v651/"+n]==h,"R4_FIXED_MEMBER:"+n)
        b=j("binding.json")
        need(b["head"]==HEAD and b["tree"]==TREE and b["run"]==RUN and b["attempt"]=="1" and b["base"]==sb.BASE and b["base_tree"]==sb.TREE and b["source_blob"]==sb.BLOB and b["original_source_blob"]==sb.ORIGINAL_BLOB,"R4_BINDING")
        src=z.read("qi-v651/candidate-source.lean")
        need(src==(cur/sb.REPAIRED).read_bytes() and len(src.decode().splitlines())==152,"R4_SOURCE_BYTES")
        old=j("sandbox.json"); inv=j("inventory.json")
        ns=[d["name"] for d in inv]; th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(len(ns)==len(set(ns))==7 and len(th)==5 and old["status"]=="QI_V651_R4_LIGHT_SANDBOX_GREEN" and old["head"]==HEAD and old["run"]==RUN and old["source_blob"]==sb.BLOB and old["source_lines"]==152 and old["declarations"]==7 and old["input_stable"] is True and old["independent_ci"] is False and old["merge_authority"] is False and old["bundled_localization_pseudofunctor"]=="PROVED" and old["bicategory_equivalence"]=="NOT_CLAIMED","R4_GREEN_SCOPE")
        m=j("mcp.json"); d=j("direct.json"); l=j("lake.json"); par=j("parent-audit.json")
        need(old["mcp"]==m and old["direct"]==d and old["lake"]==l and old["parent_audit"]==par and all(v["passed"] is True for v in (m,d,l,par)) and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and d["exit_code"]==l["build_exit"]==l["import_exit"]==0 and l["olean_sha256"]==IMPORT,"R4_CERTIFICATION")
        full=sb.structured(j("mcp-full.json"))
        need(full["success"] is True and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[] and all(i["severity"] not in ("error","warning") for i in full["items"]),"R4_RAW_MCP")
        axes,issues=sb.audit("\n".join(i["message"] for i in full["items"]),NS,ns)
        need(sb.good(issues) and axes==m["axioms"]==d["axioms"]==l["axioms"] and axes["selectedV651Transport"]==[] and all(set(axes[n])==sb.AX for n in ns if n!="selectedV651Transport"),"R4_AXIOMS")
        obs=j("declaration-observations.json")
        need(len(obs)==7 and [x["name"] for x in obs]==ns and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and x["local_diagnostics"]==[] for x in obs),"R4_DECLARATIONS")
        for i,n in enumerate(th):
            x=sb.structured(j(f"mcp-theorem-{i:02d}.json"))
            need(x["warnings"]==[] and sb.normalized(x["axioms"])==m["theorems"][n]==axes[n],"R4_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            log=z.read("qi-v651/"+n).decode()
            a,e=sb.audit(log,NS,ns)
            need(a==axes and sb.good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),"R4_LOG:"+n)
        need(not re.search(r"(?m)^.*(?:error|warning):",z.read("qi-v651/lake-build.log").decode()),"R4_BUILD_DIAGNOSTICS")
        pn=[d["name"] for d in json.loads(z.read("qi-parent/parent-inventory.json"))]
        pa,pi=sb.audit(z.read("qi-v651/parent-direct.log").decode(),sb.PNAMESPACE,pn)
        need(len(pn)==8 and pa==par["axioms"] and sb.good(pi) and all(set(a)==sb.AX for a in pa.values()),"R4_PARENT_AXES")
        inp=j("inputs-before.json")
        need(inp==j("inputs-after-mcp.json")==j("inputs-after-direct.json")==j("recovery-final-inputs.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json","recovery-final-differences.json")),"R4_INPUT_STABILITY")
        need(len(inp["local"])==997 and len(inp["external"])==121 and len(inp["mathlib_sources"])==361 and len(inp["mathlib_oleans"])==530,"R4_INPUT_COUNTS")
        cap=j("dependency-capsule/manifest.json")
        need(cap["head"]==HEAD and cap["run"]==RUN and cap["count"]==len(cap["modules"])==46 and cap["whole_workspace"] is False and cap["independent_ci"] is False,"R4_CAPSULE_SCOPE")
        rec=j("dependency-recovery.json")
        need(rec["status"]=="EXACT_DEPENDENCIES_RECOVERED" and rec["exit_code"]==0 and rec["remaining_missing"]==rec["final_differences"]==rec["changed_reusable_oleans"]==rec["unexpected_project_rebuilds"]==[] and set(rec["observed_missing"])==set(cap["modules"]),"R4_RECOVERY")
        expected_names={"qi-v651/dependency-capsule/"+dep.rel(n).as_posix() for n in cap["modules"]}
        need({n for n in names if n.startswith("qi-v651/dependency-capsule/") and n.endswith(".olean")}==expected_names,"CAPSULE_INVENTORY")
        total=0
        for m,v in cap["modules"].items():
            rel=dep.rel(m)
            data=z.read("qi-v651/dependency-capsule/"+rel.as_posix())
            need(v["path"]==rel.as_posix() and v["bytes"]==len(data) and v["olean"]==digest(data)==inp["local"][m]["olean"] and v["source"]==inp["local"][m]["source"],"CAPSULE_BYTES:"+m)
            total+=len(data)
        need(total==29670840,"CAPSULE_SIZE")
        temp=Path(os.environ["RUNNER_TEMP"])
        for n,h,size,count in [("qi-v651-r1-original.zip",dep.R1_SHA,495326,9),("qi-v651-r2-original.zip",dep.R2_SHA,1134508,17),("qi-v651-r3-original.zip",replay.R3_SHA,replay.R3_BYTES,57)]:
            raw=z.read(n)
            need(len(raw)==size and digest(raw)==h,"R4_NESTED_BYTES:"+n)
            with zipfile.ZipFile(io.BytesIO(raw)) as inner:
                need(len(inner.namelist())==len(set(inner.namelist()))==count and inner.testzip() is None,"R4_NESTED_CRC:"+n)
            if stage:
                with (temp/n).open("xb") as f:f.write(raw)
            else:
                need(sha(temp/n)==h,"R4_NESTED_STAGE:"+n)
        if stage:
            save(out/"r4-archive-audit.json",dict(status="R4_ARCHIVE_EXACT",artifact=ART,run=RUN,head=HEAD,tree=TREE,sha256=DIGEST,size=SIZE,members=115,member_sha256=hashes,nested_failures=3,capsule_count=46,capsule_bytes=total,axioms=axes))
        return dict(old=old,inventory=inv,axes=axes,inputs=inp,capsule=cap,hashes=hashes)

def metadata(cur,out):
    t=Path(os.environ["RUNNER_TEMP"])
    r=read(t/"r4-run.json"); a=read(t/"r4-artifact.json"); jobs=read(t/"r4-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1 and a["id"]==ART and a["digest"]=="sha256:"+DIGEST and a["size_in_bytes"]==SIZE and not a["expired"] and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD,"R4_REMOTE_METADATA")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"R4_JOB_METADATA")
    nr=read(t/"independent-run.json"); nj=read(t/"independent-jobs.json")["jobs"]
    need(nr["id"]==int(os.environ["GITHUB_RUN_ID"]) and nr["id"]!=RUN and nr["head_sha"]==os.environ["GITHUB_SHA"] and len(nj)==1 and nj[0]["id"]!=JOB and nj[0]["head_sha"]==nr["head_sha"],"NEW_JOB_BINDING")
    old_runner=jobs[0].get("runner_name"); new_runner=nj[0].get("runner_name")
    need(old_runner and new_runner and old_runner!=new_runner and new_runner==os.environ["RUNNER_NAME"],"DISTINCT_RUNNER")
    save(out/"runner-binding.json",dict(old_run=RUN,old_job=JOB,old_runner=old_runner,run=nr["id"],job=nj[0]["id"],runner=new_runner,head=nr["head_sha"],tree=cmd(cur,"git","rev-parse","HEAD^{tree}")))

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--stage",action="store_true")
    p.add_argument("--root",type=Path)
    p.add_argument("--parent",type=Path)
    p.add_argument("--out",type=Path,required=True)
    x=p.parse_args()
    cur=Path.cwd().resolve();out=x.out.resolve()
    head=verify_binding(cur)
    if x.stage:
        out.mkdir(parents=True,exist_ok=False)
        metadata(cur,out)
        verify_archive(cur,out,stage=True)
        print("QI_V651_R4_INDEPENDENT_ARCHIVE_GREEN",flush=True)
        return 0
    need(x.root is not None and x.parent is not None,"WORKSPACE_ARGS")
    root=x.root.resolve();arch=x.parent.resolve()
    start=time.monotonic()
    need(cmd(root,"git","rev-parse","HEAD")==sb.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==sb.TREE,"CANONICAL")
    v=verify_archive(cur,out)
    need(read(out/"r4-archive-audit.json")["member_sha256"]==v["hashes"],"R4_REOBSERVATION_STABLE")
    r=read(arch/"receipt.json");prior=read(arch/"parent-inputs-before.json")
    need(r["head"]==head and r["run"]==int(os.environ["GITHUB_RUN_ID"]) and r["status"]=="QI_R5_CROSS_RUN_PARENT_AUDIT_GREEN" and r["original_actions_archives_used"] is False and r["parent_audit"]["paths"]==595 and r["parent_audit"]["unique_crc"]==23 and r["parent_audit"]["fixed_members"]==15 and r["parent_audit"]["structured_mcp"]==6,"FRESH_PARENT")
    with zipfile.ZipFile(archive()) as z:
        for n in z.namelist():
            if n.startswith("qi-parent/") and n!="qi-parent/receipt.json":
                need(z.read(n)==(arch/Path(n).name).read_bytes(),"R4_PARENT_BYTES:"+n)
    sb.verify_r1(arch,out)
    r2=dep.verify_r2(Path(os.environ["RUNNER_TEMP"])/"qi-v651-r2-original.zip",arch,out,cur/sb.SOURCE)
    r3=replay.validate(cur,arch=arch,out=out)
    need(set(r2)==set(r3["missing"])==set(v["capsule"]["modules"]) and r3["inputs"]==v["inputs"] and r3["axioms"]==v["axes"],"FAILURE_LINEAGE")
    expected=dict(prior["local_dependencies"])
    expected[sb.PMOD]=dict(source=r["parent_audit"]["source_sha256"],olean=r["parent_audit"]["import_olean"])
    graph=dep.graph_for(root,out,prior,expected)
    need(set(graph)==set(v["inputs"]["local"]),"INDEPENDENT_CLOSURE")
    before,diffs=sb.live_snapshot(root,prior,r)
    save(out/"pre-capsule-inputs.json",before);save(out/"pre-capsule-differences.json",diffs)
    need(all(d["group"]=="local" and d["key"] in r2 and d["expected"]==r2[d["key"]] and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None for d in diffs),"UNEXPECTED_INPUT_DIFF")
    project=(root/".lake/build/lib/lean").resolve()
    search=[(root/p).resolve() for p in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if p]
    need(project in search,"PROJECT_LOAD_PATH")
    missing={d["key"] for d in diffs}
    restored={}
    t=time.monotonic()
    with zipfile.ZipFile(archive()) as z:
        for m in sorted(missing):
            rel=dep.rel(m)
            dest=project/rel
            need(not dest.exists(),"NO_OLEAN_OVERWRITE:"+m)
            data=z.read("qi-v651/dependency-capsule/"+rel.as_posix())
            need(digest(data)==r2[m]["olean"],"RESTORE_DIGEST:"+m)
            dest.parent.mkdir(parents=True,exist_ok=True)
            with dest.open("xb") as f:f.write(data)
            need(sha(dest)==r2[m]["olean"],"RESTORED_BYTES:"+m)
            restored[m]=dict(sha256=sha(dest),bytes=len(data))
    actual,ad=sb.live_snapshot(root,prior,r)
    save(out/"inputs-before.json",actual);save(out/"preflight-differences.json",ad)
    need(not ad and actual==v["inputs"],"FULL_INPUT_EQUALITY")
    save(out/"capsule-reuse.json",dict(status="EXACT_CAPSULE_REUSED",verified=46,restored=restored,already_present=sorted(set(r2)-missing),seconds=time.monotonic()-t,recovery_build_invoked=False,source_run=RUN,source_artifact=ART))
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/sb.REPAIRED).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    inv=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(def|theorem) (selectedV651\w+)",txt)]
    need(inv==v["inventory"] and len(txt.splitlines())==152,"INVENTORY")
    names=[d["name"] for d in inv]
    save(out/"inventory.json",inv)
    target=root/sb.SOURCE; ole=project/dep.rel(sb.MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=sb.evaluate_mcp(root,inv,txt,out)
    mid,md=sb.live_snapshot(root,prior,r);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    need(mp["passed"] and mp["axioms"]==v["axes"] and mp["theorems"]==v["old"]["mcp"]["theorems"] and not md and mid==actual,"FRESH_MCP_OR_INPUTS")
    with zipfile.ZipFile(archive()) as z:
        for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(5))):
            need(sb.structured(json.loads(z.read("qi-v651/"+n)))==sb.structured(read(out/n)),"MCP_STRUCTURED_COMPARISON:"+n)
    pn=[d["name"] for d in read(arch/"parent-inventory.json")]
    pa=out/"parent-audit.lean";pa.write_text("import "+sb.PMOD+"\n"+"".join("#print axioms "+sb.PNAMESPACE+n+"\n" for n in pn))
    rc,log,sec=sb.run(root,["lake","env","lean",str(pa)],out/"parent-direct.log")
    a,e=sb.audit(log,sb.PNAMESPACE,pn)
    need(rc==0 and sb.good(e) and a==v["old"]["parent_audit"]["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log),"FRESH_PARENT_AXIOMS")
    save(out/"parent-audit.json",dict(passed=True,axioms=a,seconds=sec))
    direct=out/"candidate.olean"
    rc,log,sec=sb.run(root,["lake","env","lean","-o",str(direct),str(sb.SOURCE)],out/"direct.log")
    a,e=sb.audit(log,NS,names)
    ok=rc==0 and sb.good(e) and a==v["axes"] and not re.search(r"(?m)^.*(?:error|warning):",log) and direct.is_file()
    save(out/"direct.json",dict(passed=ok,axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(direct) if direct.is_file() else None))
    need(ok,"FRESH_DIRECT")
    rc,log,sec=sb.run(root,["lake","build","+"+sb.MOD],out/"lake-build.log")
    ia=out/"import-audit.lean";ia.write_text("import "+sb.MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
    ir,il,dt=sb.run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
    a,e=sb.audit(il,NS,names)
    built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
    outside=sorted(set(built)&(set(graph)-set(r2)))
    ok=rc==0 and ir==0 and ole.is_file() and sb.good(e) and a==v["axes"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not outside
    save(out/"lake.json",dict(passed=ok,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,dependency_rebuilds=sorted(set(built)&set(r2)),outside_rebuilds=outside))
    if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=sb.live_snapshot(root,prior,r);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    need(ok and not fd and actual==mid==final and sha(target)==SOURCE,"FRESH_LAKE_OR_STABILITY")
    # Candidate object bytes are recorded, not confused with axiom equality.
    result=dict(status="QI_V651_R4_INDEPENDENT_LEAN_GREEN",head=head,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=read(out/"runner-binding.json"),canonical_head=sb.BASE,canonical_tree=sb.TREE,sandbox_head=HEAD,sandbox_tree=TREE,sandbox_run=RUN,sandbox_job=JOB,sandbox_artifact=ART,sandbox_sha256=DIGEST,source_blob=sb.BLOB,source_sha256=SOURCE,source_lines=152,axioms=v["axes"],direct_audit_count=7,lake_import_audit_count=7,full_mcp_declaration_count=7,individual_mcp_theorem_count=5,structured_mcp_comparisons=6,parent_audit_count=8,matched_local_dependencies=997,matched_external_oleans=121,matched_mathlib_sources=361,matched_mathlib_oleans=530,dependency_capsule_verified=46,dependency_capsule_restored=len(restored),lake_dependency_rebuilds=sorted(set(built)&set(r2)),candidate_direct_sha256=sha(direct),candidate_import_sha256=sha(ole),direct_olean_equal=sha(direct)==DIRECT,import_olean_equal=sha(ole)==IMPORT,input_stable=True,error_warning_sorryAx=[0,0,0],r1_r2_r3_failure_reobserved=True,independent_ci=True,merge_authority=False,bundled_localization_pseudofunctor="PROVED",bicategory_equivalence="NOT_CLAIMED",seconds=time.monotonic()-start)
    save(out/"independent.json",result)
    print(json.dumps(result,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
