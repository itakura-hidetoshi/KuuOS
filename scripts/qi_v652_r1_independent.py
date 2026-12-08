#!/usr/bin/env python3
"""Independent v6.52 certification: exact archived inputs, fresh Lean MCP,
then direct Lean and Lake. No reuse of the candidate olean or merge authority."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import sys
import time
import zipfile
import qi_v652_r1_sandbox as sb

HEAD="518e29c0ddd6b30d900476ffdc0af14730d8aa3a"
TREE="515438f991cb1fca57dffb634f7df62145d60b2e"
RUN=48156837044
JOB=147798401778
ART=16214207819
SIZE=18681337
DIGEST="e6c18811507ca411f24665900414a7cd2bb5894d2dc968d3d0175684fbc374ad"
SOURCE="0a1f09c47b40d0e4c444e413a22d4690e9d8ec24eccb5da63b0c429a4b3fabbc"
DIRECT="dac18a604860be3fde0b27d2ca20aeaf86523399cbae69891e555cf5c353b551"
IMPORT="f5901e5b568b638a99d35fbea422a19a0a3d9612c6b274584463379eb732308e"
INPUTS="60b520fde20ca7b9f7a1314854f3f360c2564c715511b115f8a8885e4db450fc"
RECEIPT="a2130892ff57ea37ede0b88284d03b1736b688106d6929ab955c135b66fa9505"
FILES={"scripts/qi_v652_r1_independent.py",".github/workflows/qi-v652-r1-independent.yml"}
need,read,save,sha,cmd=sb.need,sb.read,sb.save,sb.sha,sb.cmd
PREFIX="qi-v652/"

def binding(cur,root,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==HEAD and cmd(cur,"git","rev-parse",HEAD+"^{tree}")==TREE,"INDEPENDENT_HEAD")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",HEAD,h).splitlines())=={"A\t"+p for p in FILES},"APPEND_ONLY")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",sb.BASE,h).splitlines())=={"A\t"+p for p in sb.ALLOWED|FILES},"FORMAL_SCOPE")
    need(cmd(root,"git","rev-parse","HEAD")==sb.BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==sb.TREE and cmd(root,"git","rev-parse","HEAD^1")==sb.BASE1 and cmd(root,"git","rev-parse","HEAD^2")==sb.INTEGRATION,"CANONICAL")
    need(cmd(root,"git","status","--porcelain","--","formal","lean-toolchain","lakefile.toml","lake-manifest.json")=="","CANONICAL_TRACKED_INPUTS")
    need(sb.blob(cur/sb.SOURCE)==sb.BLOB and sha(cur/sb.SOURCE)==SOURCE and sb.blob(root/sb.PARENT)==sb.PARENT_BLOB and sha(root/sb.PARENT)==sb.PARENT_SHA and sb.blob(root/"formal"/sb.module_path(sb.HELPER_MOD,".lean"))==sb.HELPER_BLOB,"SOURCE_IDENTITY")
    need(sb.blob(cur/"scripts/qi_v652_r1_sandbox.py")=="43f99b9725b584ec7bd90ad139275e73a41e1bcc","REUSED_HARNESS_IDENTITY")
    save(out/"binding.json",dict(head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),base=sb.BASE,base_tree=sb.TREE,sandbox_head=HEAD,sandbox_tree=TREE,source_blob=sb.BLOB,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))
    return h

def metadata(out):
    t=Path(os.environ["RUNNER_TEMP"])
    r=read(t/"v652-sandbox-run.json"); a=read(t/"v652-sandbox-artifact.json"); jobs=read(t/"v652-sandbox-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"SANDBOX_RUN")
    need(a["id"]==ART and a["digest"]=="sha256:"+DIGEST and a["size_in_bytes"]==SIZE and not a["expired"] and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD,"SANDBOX_ARTIFACT")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"SANDBOX_JOB")
    nr=read(t/"v652-independent-run.json"); nj=read(t/"v652-independent-jobs.json")["jobs"]
    need(nr["id"]==int(os.environ["GITHUB_RUN_ID"]) and nr["id"]!=RUN and nr["head_sha"]==os.environ["GITHUB_SHA"] and len(nj)==1 and nj[0]["id"]!=JOB and nj[0]["head_sha"]==nr["head_sha"],"NEW_JOB")
    old=jobs[0].get("runner_name"); new=nj[0].get("runner_name")
    need(old and new and old!=new and new==os.environ["RUNNER_NAME"],"DISTINCT_RUNNER")
    save(out/"runner-binding.json",dict(old_run=RUN,old_job=JOB,old_runner=old,run=nr["id"],job=nj[0]["id"],runner=new,head=nr["head_sha"]))

def verify_archive(cur,out):
    t=Path(os.environ["RUNNER_TEMP"]); path=t/"v652-sandbox-original.zip"
    need(path.stat().st_size==SIZE and sha(path)==DIGEST,"ORIGINAL_BYTES")
    with zipfile.ZipFile(path) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==64 and z.testzip() is None,"ARCHIVE_CRC")
        hashes={n:sb.digest(z.read(n)) for n in names}
        def j(n):return json.loads(z.read(PREFIX+n))
        fixed={"candidate-source.lean":SOURCE,"candidate.olean":DIRECT,"import.olean":IMPORT,"sandbox.json":RECEIPT,"binding.json":"80958274e22d3d059db9d3cb72c89661a1d11edf9ec2a519142ed3ff1f2a4c83","inventory.json":"f22899d3d76e7808f65fdd68b0f24d881d42be1d98827957885e3e086ae0d30e","parent-evidence.json":"3ac5389e9afc017a2fb51b5bb20ccfc57ab7a0c360c5ee13979a991bb590443b","capsule-reuse.json":"ba46b8655f96fae523c60f2b7c630aae089ae0da5594f60be4454c425935fa9a","dependency-closure.json":"2b6ca1210a88773610a474fa7b86c606c18f21a69b51544af2f87eb1822382cf","declaration-observations.json":"5becfac0dd2bb6a506dd84d8202463a47fcf1637bf477e0ffc7a623409ab9c6d","mcp-full.json":"d13673bcff2e4cbd4e7343a57b58b997b901c70a35ac3a97df0f238ddb6a2066","mcp.json":"24b5bd2cf86cdd713196e6775191d989b560434493d3fe0402734c2b7e4e716d","direct.json":"49b48277ea4077a20149ccfdcf7f87fc892963c9a33446af928c6c6ead8843bd","lake.json":"cea1094b6700c0882dcaf4a9608422ddec7be80cc1d08d197c79ba8269b60e0c","parent-audit.json":"466b37eff0fb82bd734a92c9b2a7948a563067a869ce8dc0e005f57e5847a58b"}
        for n in ("expected-inputs.json","inputs-before.json","inputs-after-mcp.json","inputs-after-direct.json"):fixed[n]=INPUTS
        need(all(hashes[PREFIX+n]==h for n,h in fixed.items()),"FIXED_MEMBER_BYTES")
        b=j("binding.json"); old=j("sandbox.json"); inv=j("inventory.json")
        need(b["head"]==HEAD and b["tree"]==TREE and b["run"]==RUN and b["attempt"]=="1" and b["base"]==sb.BASE and b["base_tree"]==sb.TREE and b["source_blob"]==sb.BLOB,"SANDBOX_BINDING")
        need(z.read(PREFIX+"candidate-source.lean")==(cur/sb.SOURCE).read_bytes(),"EXACT_SOURCE")
        ns=[d["name"] for d in inv]; th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(len(ns)==len(set(ns))==30 and len(th)==24 and old["status"]=="QI_V652_R1_SANDBOX_GREEN" and old["head"]==HEAD and old["run"]==RUN and old["source_blob"]==sb.BLOB and old["source_sha256"]==SOURCE and old["source_lines"]==360 and old["declarations"]==30 and old["theorems"]==24 and old["input_stable"] is True and old["independent_ci"] is False and old["merge_authority"] is False and old["non_strict_bicategory_isomorphism"]=="PROVED" and all(old[k]=="NOT_CLAIMED" for k in ("arbitrary_weak_local_objects","weak_bilimit","hyperdescent")),"SANDBOX_SCOPE")
        m=j("mcp.json"); d=j("direct.json"); l=j("lake.json"); p=j("parent-audit.json")
        need(old["mcp"]==m and old["direct"]==d and old["lake"]==l and old["parent_audit"]==p and all(v["passed"] is True for v in (m,d,l,p)) and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and d["exit_code"]==l["build_exit"]==l["import_exit"]==0 and d["olean_sha256"]==DIRECT and l["olean_sha256"]==IMPORT and l["inherited_rebuilds"]==[],"SANDBOX_REPORTS")
        full=sb.structured(j("mcp-full.json"))
        axes,issues=sb.audit("\n".join(i["message"] for i in full["items"]),sb.NS,ns)
        need(sb.good(issues) and axes==m["axioms"]==d["axioms"]==l["axioms"] and all(set(x)==sb.AX for x in axes.values()) and full["success"] is True and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[] and all(i["severity"] not in ("error","warning") for i in full["items"]),"RAW_FULL_MCP")
        obs=j("declaration-observations.json")
        need(len(obs)==30 and [x["name"] for x in obs]==ns and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in obs),"DECLARATION_COVERAGE")
        for i,n in enumerate(th):
            row=sb.structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and sb.normalized(row["axioms"])==m["theorems"][n]==axes[n],"RAW_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            log=z.read(PREFIX+n).decode(); aa,ee=sb.audit(log,sb.NS,ns)
            need(aa==axes and sb.good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"RAW_LOG:"+n)
        log=z.read(PREFIX+"parent-direct.log").decode(); aa,ee=sb.audit(log,sb.PNS,sb.PNAMES)
        need(aa==sb.PAX==p["axioms"] and sb.good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"RAW_PARENT")
        need(not re.search(r"(?m)^.*(?:error|warning):",z.read(PREFIX+"lake-build.log").decode()),"RAW_LAKE_BUILD")
        inp=j("inputs-before.json")
        need(inp==j("expected-inputs.json")==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"ARCHIVE_INPUT_STABILITY")
        need({k:len(v) for k,v in inp.items()}==dict(local=998,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"ARCHIVE_INPUT_COUNTS")
        raw=z.read("qi-v651-independent-original.zip")
        need(sb.digest(raw)==sb.PARENT_DIGEST and len(raw)==sb.PARENT_BYTES and raw==(t/"qi-v651-independent-original.zip").read_bytes(),"EXACT_NESTED_PARENT")
        save(out/"r1-archive-audit.json",dict(status="R1_ARCHIVE_EXACT",run=RUN,job=JOB,head=HEAD,tree=TREE,artifact=ART,sha256=DIGEST,bytes=SIZE,members=64,member_sha256=hashes,axioms=axes,structured_mcp_records=25))
        return dict(old=old,inventory=inv,axes=axes,inputs=inp,graph=j("dependency-closure.json"),parent=j("parent-evidence.json"),capsule=j("capsule-reuse.json"))

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    start=time.monotonic();cur=Path.cwd().resolve();root=x.root.resolve();out=x.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    head=binding(cur,root,out);metadata(out);v=verify_archive(cur,out)
    want,capsule=sb.parent_evidence(root,out)
    current_parent=read(out/"parent-evidence.json")
    need({k:a for k,a in current_parent.items() if k!="seconds"}=={k:a for k,a in v["parent"].items() if k!="seconds"},"PARENT_REOBSERVATION")
    need(want==v["inputs"] and len(capsule)==47 and sum(map(len,capsule.values()))==29849312,"CAPSULE_SCOPE")
    need(set(capsule)==set(v["capsule"]["restored"]) and all(dict(bytes=len(raw),sha256=sb.digest(raw))==v["capsule"]["restored"][m] for m,raw in capsule.items()),"CAPSULE_ORIGINAL_BYTES")
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(graph==v["graph"],"DEPENDENCY_CLOSURE_REPRODUCED")
    before=sb.restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/sb.SOURCE).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    inv=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(def|theorem|structure) ([sS]electedV652\w+)",txt)]
    names=[d["name"] for d in inv]
    need(inv==v["inventory"] and len(txt.splitlines())==360 and names==re.findall(r"(?m)^#print axioms ([sS]electedV652\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[sb.PMOD,sb.HELPER_MOD],"CANDIDATE_INVENTORY")
    save(out/"inventory.json",inv)
    target=root/sb.SOURCE; ole=root/".lake/build/lib/lean"/sb.module_path(sb.MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=sb.evaluate_mcp(root,inv,txt,out)
    mid,md=sb.snapshot(root,want);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    need(mp["passed"] and mp["axioms"]==v["axes"] and mp["theorems"]==v["old"]["mcp"]["theorems"] and not md and mid==before,"FRESH_MCP_OR_INPUTS")
    with zipfile.ZipFile(Path(os.environ["RUNNER_TEMP"])/"v652-sandbox-original.zip") as z:
        comparisons={}
        for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(24))):
            comparisons[n]=sb.structured(json.loads(z.read(PREFIX+n)))==sb.structured(read(out/n))
        save(out/"mcp-comparison.json",comparisons)
        need(len(comparisons)==25 and all(comparisons.values()),"STRUCTURED_MCP_COMPARISON")
    pf=out/"parent-audit.lean";pf.write_text("import "+sb.PMOD+"\n"+"".join("#print axioms "+sb.PNS+n+"\n" for n in sb.PNAMES))
    rc,log,sec=sb.run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
    a,e=sb.audit(log,sb.PNS,sb.PNAMES)
    ok=rc==0 and a==sb.PAX and sb.good(e) and not re.search(r"(?m)^.*(?:error|warning):",log)
    save(out/"parent-audit.json",dict(passed=ok,axioms=a,issues=e,seconds=sec));need(ok,"FRESH_PARENT_AXIOMS")
    dest=out/"candidate.olean"
    rc,log,sec=sb.run(root,["lake","env","lean","-o",str(dest),str(sb.SOURCE)],out/"direct.log")
    a,e=sb.audit(log,sb.NS,names)
    ok=rc==0 and sb.good(e) and a==v["axes"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log)
    save(out/"direct.json",dict(passed=ok,axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None));need(ok,"FRESH_DIRECT")
    rc,log,sec=sb.run(root,["lake","build","+"+sb.MOD],out/"lake-build.log")
    ia=out/"import-audit.lean";ia.write_text("import "+sb.MOD+"\n"+"".join("#print axioms "+sb.NS+n+"\n" for n in names))
    ir,il,dt=sb.run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
    a,e=sb.audit(il,sb.NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
    inherited=sorted(set(built)&set(want["local"]))
    ok=rc==0 and ir==0 and ole.is_file() and sb.good(e) and a==v["axes"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and sb.MOD in built
    save(out/"lake.json",dict(passed=ok,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited,outside_capsule_rebuilds=sorted(set(inherited)-set(capsule))))
    if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=sb.snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    need(ok and not fd and before==mid==final and sha(target)==SOURCE,"FRESH_LAKE_OR_STABILITY")
    reuse=read(out/"capsule-reuse.json")
    result=dict(status="QI_V652_R1_INDEPENDENT_LEAN_GREEN",head=head,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=read(out/"runner-binding.json"),canonical_head=sb.BASE,canonical_tree=sb.TREE,sandbox_head=HEAD,sandbox_tree=TREE,sandbox_run=RUN,sandbox_job=JOB,sandbox_artifact=ART,sandbox_sha256=DIGEST,source_blob=sb.BLOB,source_sha256=SOURCE,source_lines=360,axioms=v["axes"],direct_audit_count=30,lake_import_audit_count=30,full_mcp_declaration_count=30,individual_mcp_theorem_count=24,structured_mcp_comparisons=25,parent_audit_count=7,matched_local_dependencies=998,matched_external_oleans=121,matched_mathlib_sources=361,matched_mathlib_oleans=530,dependency_capsule_verified=47,dependency_capsule_restored=len(reuse["restored"]),dependency_capsule_already_present=reuse["already_present"],dependency_restore_seconds=reuse["seconds"],lake_dependency_rebuilds=inherited,candidate_direct_sha256=sha(dest),candidate_import_sha256=sha(ole),direct_olean_equal=sha(dest)==DIRECT,import_olean_equal=sha(ole)==IMPORT,input_stable=True,error_warning_sorryAx=[0,0,0],parent_independent_reobserved=True,r1_r2_r3_failure_reobserved=True,independent_ci=True,merge_authority=False,non_strict_bicategory_isomorphism="PROVED",arbitrary_weak_local_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED",seconds=time.monotonic()-start)
    save(out/"independent.json",result);print(json.dumps(result,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
