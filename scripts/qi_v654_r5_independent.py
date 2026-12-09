#!/usr/bin/env python3
"""Distinct-runner certification of the exact CodeAI-selected v6.54 R5 source.
The immutable R5 ZIP, not the pre-repair Git source, is the authority for
candidate bytes. Reuse only fixed historical verification helpers and
inherited dependency oleans. Fresh complete actual MCP precedes direct Lean.
No merge authority, no new mathematical repair or candidate selection."""
import argparse
import io
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v652-fixed-helpers"))
import qi_v654_r1_sandbox as sb

BASE,TREE,BASE1,BASE2=sb.BASE,sb.TREE,sb.BASE1,sb.BASE2
SOURCE,MOD,NS,PMOD,PNS=sb.SOURCE,sb.MOD,sb.NS,sb.PMOD,sb.PNS
need,read,save,sha,cmd,blob=sb.need,sb.read,sb.save,sb.sha,sb.cmd,sb.blob
audit,good,structured,normalized=sb.audit,sb.good,sb.structured,sb.normalized
run,digest,module_path,snapshot=sb.run,sb.digest,sb.module_path,sb.snapshot
parent_evidence,graph_for,restore_dependencies,evaluate_mcp=sb.parent_evidence,sb.graph_for,sb.restore_dependencies,sb.evaluate_mcp
AX=sb.AX
HEAD="e773a712d28d9755e0f41c1b74e3d2e6ba15ce9a"
RTREE="852ba39f303991ba2078761c469174189a64b13d"
RUN=48224850311
JOB=148033886764
ART=16248042486
SIZE=30181156
DIGEST="67091b930ae60263658ded705e033f97732c9315f7e19411068cd67b4ad440be"
BLOB="9e68b39dc77687ae875f2a20f534a8cf1d5bffab"
ORIGINAL="336840fd64956317a811766e992edd7dedbb7a67"
SRC="a93bac790c9534b50073eb370891b793b3a8b9565710b1ae59e73b291432ee65"
DIRECT="72af1e9d0b181375f24ee7beafac475544c98940665882bf81f0533b771615ae"
IMPORT="cc2ff251b6161aec2f271da5ccc5fc61c80bb6e5fd81581d9d7e4985c5d80dbf"
INPUTS="d37ec77a59c67e5a6edbff119097eeaa914a9c9abd91e93b5c495b509971fc2d"
PREFIX="qi-v654-r5/"
FILES={str(SOURCE),"scripts/qi_v654_r5_independent.py",".github/workflows/qi-v654-r5-independent.yml"}
HELPERS={"qi_v652_r1_sandbox.py":"43f99b9725b584ec7bd90ad139275e73a41e1bcc",
         "qi_v652_r1_independent.py":"844384f30087f85b9cc945bc2d337adb7685fbe2",
         "qi_v653_r1_sandbox.py":"d42e1fb7bf3e91cc806dd4b9f1897f21cdd21729",
         "qi_v653_r1_independent.py":"8bcfe423df1606818238800fa2f19482788f7ff9",
         "qi_v654_r1_sandbox.py":"3ea494e2a731db65f4e673738283da81ccb5c165"}

def archive():
    return T/"v654-r5-sandbox-original.zip"

def write(p,b):
    with p.open("xb") as f:f.write(b)

def recursive_crc(z,observations):
    for n in z.namelist():
        if n.endswith(".zip"):
            raw=z.read(n);h=digest(raw)
            with zipfile.ZipFile(io.BytesIO(raw)) as q:
                need(len(q.namelist())==len(set(q.namelist())) and q.testzip() is None,"NESTED_CRC:"+n)
                observations.append(dict(name=n,sha256=h,members=len(q.namelist())))
                recursive_crc(q,observations)

def verify_archive(cur,out,stage):
    p=archive()
    need(p.stat().st_size==SIZE and sha(p)==DIGEST,"R5_ARCHIVE_BYTES")
    r=read(T/"v654-r5-run.json");a=read(T/"v654-r5-artifact.json");jobs=read(T/"v654-r5-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R5_RUN")
    need(a["id"]==ART and a["size_in_bytes"]==SIZE and a["digest"]=="sha256:"+DIGEST and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD and not a["expired"],"R5_ARTIFACT")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"R5_JOB")
    need(cmd(cur,"git","rev-parse",HEAD+"^{tree}")==RTREE and cmd(cur,"git","rev-parse",HEAD+":"+str(SOURCE))==ORIGINAL,"R5_FIXED_TREE")
    need(blob(cur/SOURCE)==BLOB and sha(cur/SOURCE)==SRC,"FIXED_SELECTED_SOURCE")
    with zipfile.ZipFile(p) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==167 and z.testzip() is None,"R5_ZIP")
        hashes={n:digest(z.read(n)) for n in nn}
        fixed={"sandbox.json":"3b52505d5562ef06a611d012f0ceef90410e5792f6b0889759e90d907c7fb64c","binding.json":"f0b4fcc5577a932f92b30cd9071905327ec2f4c694a687c3160f1171e6905200","candidate-source.lean":SRC,"candidate.olean":DIRECT,"import.olean":IMPORT,"inventory.json":"e888c41e8cfb4a31c6be9de8dd1259536879410c8de5ee4f33fd04b62feddbe7","dependency-closure.json":"e53de836c239d41990cdc1992088460e308b5ff9c7693a15d60ee48aa8c5efc3","mcp-full.json":"97f18136e01b153e110e0676e296cb957c1381c81fb782ba99a73d6333d68e59","mcp.json":"c8bec5ac5a28d749ab75cca342e5b884b79c8b32c7330cd11c1202b2336ead4f","direct.json":"5cc26f6f9738663053c6519d85fa93d4db6bc877d7fd16f68e244cbeff9a32df","lake.json":"39037388fd3af7a3e2f5665d94c358b7a2e2b558e86be6100b709bf594af07d0","parent-audit.json":"22400f43048876a4e17980ffecac570af0fb951a3d193f4fafe1943b3449394d","declaration-observations.json":"2c3ce0000833437de238238b80b833e55101034486b38e3e21f7bd540cc14171","capsule-reuse.json":"3ad7c84a8cbbe1a70a9314c6388fa59be262516c30994ca3e8b00f52c22b7d58"}
        for n in ("expected-inputs.json","inputs-before.json","inputs-after-mcp.json","inputs-after-direct.json"):fixed[n]=INPUTS
        need(all(hashes[PREFIX+n]==v for n,v in fixed.items()),"R5_MEMBER_HASHES")
        def j(n):return json.loads(z.read(PREFIX+n))
        b=j("binding.json");s=j("sandbox.json");inv=j("inventory.json");sel=j("repair-selection.json")
        need(b["head"]==HEAD and b["tree"]==RTREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==RUN and b["source_blob"]==ORIGINAL,"R5_INPUT_BINDING")
        need(s["status"]=="QI_V654_R5_SANDBOX_GREEN" and s["head"]==HEAD and s["base"]==BASE and s["base_tree"]==TREE and s["run"]==RUN and s["source_blob"]==BLOB and s["original_source_blob"]==ORIGINAL and s["source_sha256"]==SRC and s["source_lines"]==983 and s["declarations"]==65 and s["theorems"]==46 and s["input_stable"] and not s["independent_ci"] and not s["merge_authority"] and s["arbitrary_exact_compatible_nonstrict_bicategory_isomorphism"]=="PROVED" and all(s[k]=="NOT_CLAIMED" for k in ("arbitrary_weak_transition_objects","weak_bilimit","hyperdescent")),"R5_SCOPE")
        raw=z.read(PREFIX+"candidate-source.lean"); old=subprocess.check_output(["git","show",HEAD+":"+str(SOURCE)],cwd=cur)
        anchor=b"/-- Exact strict inverse data for the intrinsic arbitrary-cone\nbicategory and the actual global bicategory. -/\nuniverse uF uI"
        need(old.count(anchor)==1 and raw==old.replace(anchor,anchor.replace(b"/--",b"/-",1),1)==(cur/SOURCE).read_bytes() and len(raw)==42221,"EXACT_ARCHIVED_CODEAI_SOURCE")
        pre="qi-v654-r5-preflight/"
        pf=json.loads(z.read(pre+"portfolio.json"));native=json.loads(z.read(pre+"synthesis-receipt.json"))
        need(s["codeai_repair_receipt"]==sel and sel["status"]=="MCP_ELIGIBLE_REPAIR" and not sel["merge_authority"] and sel["selected"]["proposal_id"]=="a-comment-kind" and sel["selected"]["source_blob"]==BLOB and sel["selected"]["source_sha256"]==SRC and len(sel["attempts"])==1 and sel["attempts"][0]["eligible"] and sel["attempts"][0]["mcp_passed"] and sel["not_evaluated"]==["b-universe-before-merged-doc"],"R5_REPAIR_SELECTION")
        need(sel["portfolio_sha256"]==hashes[pre+"portfolio.json"] and sel["native_synthesis_sha256"]==hashes[pre+"synthesis-receipt.json"] and pf["receipt_sha256"]==sel["native_synthesis_sha256"] and sel["selected"] in pf["candidates"] and native["generated_candidate_count"]==2 and not native["candidate_selected"] and not native["merge_authority_granted"] and raw==z.read(pre+"a-comment-kind/candidate-source.lean")==z.read(PREFIX+"attempts/a-comment-kind/candidate-source.lean"),"R5_CODEAI_PROVENANCE")
        names=[d["name"] for d in inv];th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(len(names)==len(set(names))==65 and len(th)==46,"R5_INVENTORY")
        m=j("mcp.json");d=j("direct.json");l=j("lake.json");pa=j("parent-audit.json");pe=j("parent-evidence.json")
        need(s["mcp"]==m and s["direct"]==d and s["lake"]==l and s["parent_audit"]==pa and all(v["passed"] for v in (m,d,l,pa)) and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and d["exit_code"]==l["build_exit"]==l["import_exit"]==0 and d["olean_sha256"]==DIRECT and l["olean_sha256"]==IMPORT and l["inherited_rebuilds"]==[],"R5_REPORTS")
        full=structured(j("mcp-full.json"));axes,issues=audit("\n".join(i["message"] for i in full["items"]),NS,names)
        need(full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(i["severity"] not in ("error","warning") for i in full["items"]) and good(issues) and axes==s["expected_axiom_sets"]==m["axioms"]==d["axioms"]==l["axioms"] and axes["SelectedV654InverseData"]==[] and all(set(v)==AX for n,v in axes.items() if n!="SelectedV654InverseData"),"R5_RAW_MCP")
        obs=j("declaration-observations.json")
        need(len(obs)==65 and [x["name"] for x in obs]==names and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in obs),"R5_OBSERVATIONS")
        for i,n in enumerate(th):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==m["theorems"][n]==axes[n],"R5_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            log=z.read(PREFIX+n).decode();aa,ee=audit(log,NS,names)
            need(aa==axes and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"R5_RAW_LOG:"+n)
        log=z.read(PREFIX+"parent-direct.log").decode();aa,ee=audit(log,PNS,list(pe["axioms"]))
        need(aa==pa["axioms"]==pe["axioms"] and len(aa)==50 and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"R5_PARENT_AXIOMS")
        need(not re.search(r"(?m)^.*(?:error|warning):",z.read(PREFIX+"lake-build.log").decode()),"R5_BUILD_LOG")
        inp=j("inputs-before.json")
        need(inp==j("expected-inputs.json")==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")) and {k:len(v) for k,v in inp.items()}==dict(local=1000,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"R5_INPUTS")
        nested=[];recursive_crc(z,nested);unique={q["sha256"]:q["members"] for q in nested}
        need(len(nested)==17 and sum(q["members"] for q in nested)==806 and len(unique)==13 and sum(unique.values())==762,"NESTED_ARCHIVE_SCOPE")
        with zipfile.ZipFile(io.BytesIO(z.read("v654-r4-original.zip"))) as r4:
            with zipfile.ZipFile(io.BytesIO(r4.read("v654-r2-original.zip"))) as r2:
                with zipfile.ZipFile(io.BytesIO(r2.read("v654-r1-original.zip"))) as r1:
                    parent=r1.read("v654-parent-independent.zip")
                    need(len(parent)==sb.PSIZE and digest(parent)==sb.PDIGEST,"PARENT_ORIGINAL")
                    if stage:
                        write(T/"v654-parent-independent.zip",parent)
                        for n in ("v654-parent-run.json","v654-parent-jobs.json","v654-parent-artifact.json","v654-cache-run.json","v654-cache-artifact.json"):
                            need(r4.read(n)==r1.read(n),"HISTORICAL_METADATA:"+n)
                            write(T/n,r4.read(n))
        save(out/"r5-archive-audit.json",dict(status="R5_ARCHIVE_EXACT",run=RUN,head=HEAD,tree=RTREE,artifact=ART,sha256=DIGEST,bytes=SIZE,members=167,member_sha256=hashes,nested_archives=nested,unique_nested_count=13,unique_nested_members=762,axioms=axes,structured_mcp_records=47,selected_source_blob=BLOB))
        return dict(old=s,inventory=inv,axes=axes,inputs=inp,graph=j("dependency-closure.json"),parent=pe,capsule=j("capsule-reuse.json"))

def bind_independent(root,cur,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==BASE,"INDEPENDENT_HEAD")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,h).splitlines())=={"A\t"+p for p in FILES},"APPEND_ONLY")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==BASE2,"CANONICAL")
    need(cmd(root,"git","diff","--no-renames","--name-status",BASE1,BASE)=="A\t"+str(sb.prev.SOURCE),"CERTIFIED_ADDITIVE_PARENT")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="" and not (root/SOURCE).exists(),"FRESH_TRACKED_INPUTS")
    need(blob(cur/SOURCE)==BLOB and sha(cur/SOURCE)==SRC and blob(root/sb.prev.SOURCE)==sb.prev.BLOB and sha(root/sb.prev.SOURCE)==sb.ind.SRC,"SOURCE_BYTES")
    need(all(blob(T/"qi-v652-fixed-helpers"/n)==v for n,v in HELPERS.items()),"FIXED_HELPERS")
    cr=read(T/"v654-cache-run.json");ca=read(T/"v654-cache-artifact.json")
    need(cr["id"]==sb.CACHE_RUN and cr["head_sha"]==BASE1 and cr["status"]=="completed" and cr["conclusion"]=="success" and ca["id"]==sb.CACHE_ART and ca["workflow_run"]["id"]==sb.CACHE_RUN and ca["workflow_run"]["head_sha"]==BASE1 and ca["size_in_bytes"]==sb.CACHE_SIZE and ca["digest"]=="sha256:"+sb.CACHE_DIGEST and not ca["expired"],"CACHE_BINDING")
    jobs=read(T/"v654-r5-jobs.json")["jobs"];nr=read(T/"v654-independent-run.json");nj=read(T/"v654-independent-jobs.json")["jobs"]
    need(nr["id"]==int(os.environ["GITHUB_RUN_ID"]) and nr["id"]!=RUN and nr["head_sha"]==h and len(nj)==1 and nj[0]["id"]!=JOB and nj[0]["head_sha"]==h,"NEW_JOB")
    old=jobs[0]["runner_name"];new=nj[0]["runner_name"]
    need(old and new and old!=new and new==os.environ["RUNNER_NAME"],"DISTINCT_RUNNER")
    save(out/"runner-binding.json",dict(old_run=RUN,old_job=JOB,old_runner=old,run=nr["id"],job=nj[0]["id"],runner=new,head=h))
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,source_sha256=SRC,sandbox_head=HEAD,sandbox_tree=RTREE,helpers=HELPERS,run=nr["id"],attempt=os.environ["GITHUB_RUN_ATTEMPT"]))

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path);p.add_argument("--out",type=Path,required=True);p.add_argument("--archive-preflight",action="store_true");x=p.parse_args()
    cur=Path.cwd().resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    if x.archive_preflight:
        verify_archive(cur,out,True)
        return 0
    need(x.root is not None,"CANONICAL_WORKSPACE_REQUIRED")
    root=x.root.resolve();bind_independent(root,cur,out)
    v=verify_archive(cur,out,False)
    want,capsule,pnames,pax=parent_evidence(root,out)
    current_parent=read(out/"parent-evidence.json")
    need({k:a for k,a in current_parent.items() if k!="seconds"}=={k:a for k,a in v["parent"].items() if k!="seconds"},"PARENT_REOBSERVATION")
    need(want==v["inputs"] and len(capsule)==49 and sum(map(len,capsule.values()))==31259592,"CAPSULE_SCOPE")
    need(set(capsule)==set(v["capsule"]["restored"]) and all(dict(bytes=len(raw),sha256=digest(raw))==v["capsule"]["restored"][m] for m,raw in capsule.items()),"CAPSULE_BYTES")
    graph=graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(graph==v["graph"],"EXACT_CLOSURE")
    before=restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    old=subprocess.check_output(["git","show",HEAD+":"+str(SOURCE)],cwd=cur).decode()
    after=without_comments_strings(txt);prior=without_comments_strings(old)
    need(re.sub(r"\s+"," ",prior).strip()==re.sub(r"\s+"," ",after).strip(),"MATHEMATICAL_TOKEN_RETENTION")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",after),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV654\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==983 and len(names)==len(set(names))==65 and sum(d["kind"]=="theorem" for d in ds)==46 and names==re.findall(r"(?m)^#print axioms ([sS]electedV654\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD] and ds==v["inventory"],"CANDIDATE_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,want);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    comparisons={}
    with zipfile.ZipFile(archive()) as z:
        for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(46))):
            comparisons[n]=(out/n).is_file() and structured(json.loads(z.read(PREFIX+n)))==structured(read(out/n))
    save(out/"mcp-comparison.json",comparisons)
    need(mp["passed"] and mp["axioms"]==v["axes"] and mp["theorems"]==v["old"]["mcp"]["theorems"] and not md and mid==before and len(comparisons)==47 and all(comparisons.values()),"FRESH_MCP_OR_INPUTS")
    pa=direct=lake=None
    if mp["passed"] and not md and mid==before:
        pf=out/"parent-audit.lean";pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
        rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
        a,e=audit(log,PNS,pnames)
        pa=dict(passed=rc==0 and a==pax and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,seconds=sec);save(out/"parent-audit.json",pa)
        if pa["passed"]:
            dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
            a,e=audit(log,NS,names)
            direct=dict(passed=rc==0 and good(e) and a==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
            if direct["passed"]:
                rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
                ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
                ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
                a,e=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
                lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(e) and a==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
                save(out/"lake.json",lake)
                if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=not md and not fd and before==mid==final and sha(target)==sha(cur/SOURCE)
    ok=bool(mp["passed"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V654_R5_INDEPENDENT_LEAN_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,source_blob=BLOB,source_sha256=sha(cur/SOURCE),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=983,declarations=65,theorems=46,mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=1000 if stable else None,parent_independent_reobserved=True,independent_ci=ok,merge_authority=False,arbitrary_exact_compatible_nonstrict_bicategory_isomorphism="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_transition_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    receipt.update(runner=read(out/"runner-binding.json"),sandbox_head=HEAD,sandbox_tree=RTREE,sandbox_run=RUN,sandbox_job=JOB,sandbox_artifact=ART,sandbox_sha256=DIGEST,codeai_selected_candidate="a-comment-kind",structured_mcp_comparisons=sum(comparisons.values()),dependency_capsule_verified=len(capsule),dependency_capsule_restored=len(read(out/"capsule-reuse.json")["restored"]),direct_olean_equal=bool(direct and direct["passed"] and sha(out/"candidate.olean")==DIRECT),import_olean_equal=bool(lake and lake["passed"] and sha(out/"import.olean")==IMPORT),error_warning_sorryAx=[0,0,0] if ok else None)
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
