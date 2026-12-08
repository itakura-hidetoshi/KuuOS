#!/usr/bin/env python3
"""Exact R3 failure replay and three-unused-simp-argument R4 repair.
Preserve R3 observations, retain reusable exact dependency bytes. No merge authority."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import zipfile

import qi_v651_r3_light_sandbox as r3
import qi_v651_r3_recovery as dep

R3="abcf6282b2e0bde436845491f2581e0082704a6c"
R3_TREE="ea6c7bbea6b23dff3bcf07f86013330468b8f902"
R3_RUN=48064544540
R3_ART=16168699807
R3_BYTES=3293949
R3_SHA="22ce0c3db97a1b6194ae3bc697e3ef6b7d1fc3f7ab361f5fdbfa73014dfa47ac"
ORIGINAL="5215fb3a6d04ca2c57acd122decbc7f1c5d26ac5"
REPAIRED="430370a8a8d90ff9d8fa78c04ca30b903bdf7f73"
REPAIRED_SHA="17809ba946cecc3d7bec71cbd15d5b927f425486294c059995262c857c5b440d"
REPAIRED_PATH=Path("research/qi-ci/r5/v651-r4-candidate.lean")
FIXES=[101,116,131]
need=r3.need
sha=r3.sha
save=r3.save
read=r3.read

def archive():
    return Path(os.environ["RUNNER_TEMP"])/"qi-v651-r3-original.zip"

def verify_repair(raw,new):
    need(hashlib.sha256(raw).hexdigest()==dep.SOURCE_SHA and len(raw.decode().splitlines())==152,"R3_SOURCE")
    lines=raw.decode().splitlines(keepends=True)
    for i in FIXES:
        old=lines[i-1]
        anchor="simp only [Category.assoc, "
        need(old.count(anchor)==1,"R4_EXACT_REPAIR:"+str(i))
        lines[i-1]=old.replace(anchor,"simp only [",1)
    need("".join(lines).encode()==new and hashlib.sha256(new).hexdigest()==REPAIRED_SHA and len(new.decode().splitlines())==152,"R4_REPAIR_BYTES")
    need(len(raw)-len(new)==48,"R4_REMOVED_BYTES")

def validate(cur,stage=False,arch=None,out=None):
    p=archive()
    need(p.stat().st_size==R3_BYTES and sha(p)==R3_SHA,"R3_ORIGINAL_BYTES")
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==57 and z.testzip() is None,"R3_ORIGINAL_CRC")
        hashes={n:hashlib.sha256(z.read(n)).hexdigest() for n in names}
        def j(n):return json.loads(z.read("qi-v651/"+n))
        b=j("binding.json")
        need(b["head"]==R3 and b["tree"]==R3_TREE and b["run"]==R3_RUN and b["attempt"]=="1" and b["base"]==r3.BASE and b["base_tree"]==r3.TREE and b["source_blob"]==ORIGINAL,"R3_BINDING")
        raw=z.read("qi-v651/candidate-source.lean")
        need(raw==(cur/r3.SOURCE).read_bytes() and r3.blob(cur/r3.SOURCE)==ORIGINAL and r3.blob(cur/REPAIRED_PATH)==REPAIRED,"R4_SOURCE_BLOBS")
        verify_repair(raw,(cur/REPAIRED_PATH).read_bytes())
        for name,digest,size,count in [("qi-v651-r1-original.zip",dep.R1_SHA,495326,9),("qi-v651-r2-original.zip",dep.R2_SHA,1134508,17)]:
            data=z.read(name)
            need(len(data)==size and hashlib.sha256(data).hexdigest()==digest,"R3_NESTED_BYTES:"+name)
            with zipfile.ZipFile(io.BytesIO(data)) as nested:
                need(len(nested.namelist())==count and nested.testzip() is None,"R3_NESTED_CRC:"+name)
        inv=j("inventory.json")
        allnames=[d["name"] for d in inv]
        thms=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(len(allnames)==len(set(allnames))==7 and len(thms)==5,"R3_INVENTORY")
        obs=j("declaration-observations.json")
        mp=j("mcp.json")
        need(mp["passed"] is True and mp["errors"]==[] and mp["source_lines"]==152 and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and len(obs)==7 and all(d["state"]=="standard_axioms_observed" and d["print_observed"] and d["local_diagnostics"]==[] for d in obs),"R3_MCP_SCOPE")
        full=r3.structured(j("mcp-full.json"))
        need(full["success"] is True and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in full["items"]),"R3_RAW_MCP_FULL")
        axes,issues=r3.audit("\n".join(x["message"] for x in full["items"]),r3.NS,allnames)
        need(r3.good(issues) and axes==mp["axioms"] and set(axes)==set(allnames) and axes["selectedV651Transport"]==[] and all(set(axes[n])==r3.AX for n in allnames if n!="selectedV651Transport"),"R3_MCP_AXES")
        for i,n in enumerate(thms):
            x=r3.structured(j(f"mcp-theorem-{i:02d}.json"))
            need(x["warnings"]==[] and r3.normalized(x["axioms"])==mp["theorems"][n]==axes[n],"R3_INDIVIDUAL:"+n)
        direct=j("direct.json")
        log=z.read("qi-v651/direct.log").decode()
        loc=re.findall(r"(?m)^"+re.escape(str(r3.SOURCE))+r":(\d+):(\d+): (error|warning): ([^\n]+)",log)
        need(loc==[(str(i),"19","error","This simp argument is unused:") for i in FIXES] and len(re.findall(r"(?m)^.*(?:error|warning):",log))==3 and log.count("  Category.assoc\n")==3,"R3_EXACT_DIAGNOSTICS")
        da,di=r3.audit(log,r3.NS,allnames)
        need(da==axes==direct["axioms"] and r3.good(di) and direct["issues"]==di and direct["exit_code"]==1 and direct["passed"] is False,"R3_DIRECT_AXES")
        s=j("sandbox.json")
        need(s["status"]=="HOLD" and s["head"]==R3 and s["run"]==R3_RUN and s["source_blob"]==ORIGINAL and s["mcp"]==mp and s["direct"]==direct and s["lake"] is None and s["input_stable"] is True and s["parent_audit"]["passed"] is True and len(s["parent_audit"]["axioms"])==8 and s["independent_ci"] is False and s["merge_authority"] is False,"R3_SANDBOX_SCOPE")
        before=j("inputs-before.json")
        need(before==j("inputs-after-mcp.json")==j("inputs-after-direct.json")==j("recovery-final-inputs.json") and all(j(n)==[] for n in ["preflight-differences.json","after-mcp-differences.json","after-direct-differences.json","recovery-final-differences.json"]),"R3_STABLE_INPUTS")
        rec=j("dependency-recovery.json")
        old=j("recovery-initial-differences.json")
        missing={d["key"]:d["expected"] for d in old}
        need(len(missing)==46 and rec["status"]=="EXACT_DEPENDENCIES_RECOVERED" and rec["exit_code"]==0 and rec["remaining_missing"]==rec["final_differences"]==rec["changed_reusable_oleans"]==rec["unexpected_project_rebuilds"]==[] and len(rec["restored"])==2 and len(rec["recomputed"])==44 and set(rec["restored"])|set(rec["recomputed"])==set(missing) and len(before["local"])==997 and all(before["local"][m]==v for m,v in missing.items()),"R3_RECOVERY_SCOPE")
        need(all(rec["recomputed"][m]==missing[m] for m in rec["recomputed"]),"R3_RECOMPUTATION_BYTES")
        scan=json.loads(z.read("qi-olean-stage/archive-scan.json"))
        need(scan["archive_ids"]==[16156732728,16156846555,16157814080] and set(scan["found"])==set(rec["restored"]) and set(scan["not_found"])==set(rec["recomputed"]),"R3_ARCHIVE_SCAN")
        if stage:
            target=Path(os.environ["RUNNER_TEMP"])/"qi-olean-stage"
            target.mkdir(parents=True,exist_ok=False)
            for m,v in scan["found"].items():
                n="qi-olean-stage/"+dep.rel(m).as_posix()
                raw=z.read(n)
                need(hashlib.sha256(raw).hexdigest()==v["sha256"]==missing[m]["olean"] and len(raw)==v["bytes"],"R3_STAGED_OLEAN:"+m)
                f=target/dep.rel(m)
                f.parent.mkdir(parents=True,exist_ok=True)
                with f.open("xb") as g:g.write(raw)
            with (target/"archive-scan.json").open("xb") as f:f.write(z.read("qi-olean-stage/archive-scan.json"))
        if arch is not None:
            for n in names:
                if n.startswith("qi-parent/") and n!="qi-parent/receipt.json":
                    need(z.read(n)==(arch/Path(n).name).read_bytes(),"R3_FRESH_PARENT:"+n)
        if out is not None:
            save(out/"r3-replay.json",dict(status="R3_MCP_SUCCESS_DIRECT_LINTER_FAILURE_REOBSERVED",head=R3,tree=R3_TREE,run=R3_RUN,artifact=R3_ART,sha256=R3_SHA,zip_members=57,member_sha256=hashes,fix_lines=FIXES,source_blob=ORIGINAL,repaired_blob=REPAIRED,repaired_sha256=REPAIRED_SHA,axioms=axes,theorems=mp["theorems"],inputs_sha256=hashes["qi-v651/inputs-before.json"],restored=2,recomputed=44,matched_local_dependencies=997,independent_ci=False,merge_authority=False))
        return dict(axioms=axes,theorems=mp["theorems"],inputs=before,inventory=inv,missing=missing)

def retain_dependencies(root,out,old):
    """Save only the recovered 46 module oleans, bound to the old exact digests.
    This is not a replacement Lake workspace or a new certified dependency baseline."""
    dest=out/"dependency-capsule"
    dest.mkdir(exist_ok=False)
    base=root/".lake/build/lib/lean"
    rows={}
    for m,v in sorted(old["missing"].items()):
        src=base/dep.rel(m)
        need(src.is_file() and sha(src)==v["olean"],"CAPSULE_SOURCE:"+m)
        f=dest/dep.rel(m)
        f.parent.mkdir(parents=True,exist_ok=True)
        with src.open("rb") as g,f.open("xb") as h:shutil.copyfileobj(g,h,1024**2)
        need(sha(f)==v["olean"],"CAPSULE_BYTES:"+m)
        rows[m]=dict(source=v["source"],olean=v["olean"],bytes=f.stat().st_size,path=dep.rel(m).as_posix())
    save(dest/"manifest.json",dict(status="EXACT_R3_DEPENDENCY_OLEAN_CAPSULE",head=os.environ["GITHUB_SHA"],run=int(os.environ["GITHUB_RUN_ID"]),count=46,modules=rows,whole_workspace=False,independent_ci=False))
    return rows

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--stage",action="store_true",required=True)
    p.parse_args()
    validate(Path.cwd(),stage=True)
    print("QI_V651_R3_FAILURE_REPLAY_AND_EXACT_REPAIR_GREEN",flush=True)
