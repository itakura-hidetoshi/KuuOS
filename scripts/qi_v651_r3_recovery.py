#!/usr/bin/env python3
"""R3: replay the exact R2 failure, recover exact archived oleans first, then
bounded dependency-only Lake recovery. No new baseline or math certification."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
import io

R2="32ca8166ac4d264f90b22aeeb16891dfcf7a67a3"
R2_TREE="7c73008a53c705a1d3c9115d4eacb31cb6e1c55c"
R2_ART=16167418287
R2_RUN=48061093348
R2_SHA="8b65f3cc03d6900054e9fc21225435c9352ea1bf610426e91de495676e0f0b09"
R1_SHA="158ea587ee1b58590d2b19279278a64137b713dd727ea2659537fd8222657604"
SOURCE_SHA="2bad5168585f7b0ea9256b1716f5a4ceb16f473e3798f1d449d263fa9e15379b"
MEMBERS={
    "qi-parent/nested-paths.json":"908224371570d38816e079fea0adc25ecc36c4c646b237b16dea6d24f8057615",
    "qi-parent/parent-external-mathlib-closure.json":"2316ebed06a0fe6889669d3e922f1c1c98cbf7a51722aa2d83e6e50a46f65760",
    "qi-parent/parent-inputs-after-direct.json":"2d2e35e80a479fc8a05eaaa963e46034fd7921c185e464ff4b9aad258cba3cc9",
    "qi-parent/parent-inputs-after-mcp.json":"2d2e35e80a479fc8a05eaaa963e46034fd7921c185e464ff4b9aad258cba3cc9",
    "qi-parent/parent-inputs-before.json":"2d2e35e80a479fc8a05eaaa963e46034fd7921c185e464ff4b9aad258cba3cc9",
    "qi-parent/parent-inventory.json":"83052909114fced5576b0cf8063a932ad2ff035a35b3e66d31ba90b33c7955f4",
    "qi-parent/parent-module-declaration-observations.json":"6e6a243afd296e578eb0458a233dec654f8c1037d46ea128a5191e1a65319be7",
    "qi-parent/receipt.json":"9420f80026eec2c9fdcac83ae8a8c78e92d9f9232d3726458e5403a8408b5c6e",
    "qi-v651/binding.json":"41de24a39e7ee42a04d83aae50e69e7c7a5d47b4a45ab369a092849ae8b2bb31",
    "qi-v651/candidate-source.lean":SOURCE_SHA,
    "qi-v651/inputs-before.json":"c3073d2dd70e9cdb742a8d767685e5f55f97874665d90a8252910f62386abd12",
    "qi-v651/inventory.json":"790ed497b74c48247990fe78cc9540d5605260d9c9f6859c3b7e8fb68ad3a556",
    "qi-v651/preflight-differences.json":"cfda32d57a2d40ce42bcadeaa9b8a6b74432a87b4faa5de642ebfcf42401adff",
    "qi-v651/r1-replay.json":"04dbb3d7de653e26726b0e3e34c50e381fb2027468398e5b9420c4871b1c0b9b",
    "qi-cache.log":"22f3f529cc0df893b2d2f7527633b194986626a9cb160e2ce7da175fe3ec3843",
    "qi-r1-run.json":"71d5ea3fcd07fe31abcc2df2c41732255ece1d38dd827904d01899fffeb46493",
    "qi-v651-r1-original.zip":R1_SHA,
}
VALID=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
PMOD="KUOS.Architecture.QiC60SharedEdgeNonStrictBicategoryV6_50"
EXTRA="Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo"

def need(ok,msg):
    if not ok:
        raise RuntimeError(msg)

def sha(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()

def digest(b):
    return hashlib.sha256(b).hexdigest()

def read(p):
    return json.loads(p.read_bytes())

def save(p,obj):
    with p.open("x",encoding="utf-8") as f:
        json.dump(obj,f,sort_keys=True,ensure_ascii=False)
        f.write("\n")

def cmd(root,*args):
    return subprocess.check_output(args,cwd=root,text=True).strip()

def rel(m,suffix=".olean"):
    need(VALID.fullmatch(m) is not None,"MODULE")
    return Path(m.replace(".","/")+suffix)

def verify_r2(path,arch=None,out=None,source=None):
    need(path.stat().st_size==1134508 and sha(path)==R2_SHA,"R2_ORIGINAL_BYTES")
    with zipfile.ZipFile(path) as z:
        need(set(z.namelist())==set(MEMBERS) and len(z.namelist())==17 and z.testzip() is None,"R2_ORIGINAL_ZIP")
        for name,h in MEMBERS.items():
            need(digest(z.read(name))==h,"R2_MEMBER:"+name)
            if arch is not None and name.startswith("qi-parent/") and not name.endswith("/receipt.json"):
                need(z.read(name)==(arch/Path(name).name).read_bytes(),"R2_FRESH_PARENT:"+name)
        def j(n): return json.loads(z.read(n))
        b=j("qi-v651/binding.json")
        need(b["head"]==R2 and b["tree"]==R2_TREE and b["run"]==R2_RUN and b["attempt"]=="1" and b["source_blob"]=="5215fb3a6d04ca2c57acd122decbc7f1c5d26ac5","R2_BINDING")
        r=j("qi-parent/receipt.json")
        need(r["head"]==R2 and r["run"]==R2_RUN and r["status"]=="QI_R5_CROSS_RUN_PARENT_AUDIT_GREEN" and r["actual_originals_restored"]==[16156732728,16156846555,16157814080],"R2_PARENT")
        prior=j("qi-parent/parent-inputs-before.json")
        expected=dict(prior["local_dependencies"])
        expected[PMOD]={"source":r["parent_audit"]["source_sha256"],"olean":r["parent_audit"]["import_olean"]}
        actual=j("qi-v651/inputs-before.json")
        diffs=j("qi-v651/preflight-differences.json")
        need(len(expected)==len(actual["local"])==997 and set(expected)==set(actual["local"]),"R2_DEPENDENCY_SCOPE")
        need(len(diffs)==46 and len({d["key"] for d in diffs})==46 and all(d["group"]=="local" and VALID.fullmatch(d["key"]) and d["expected"]==expected[d["key"]] and d["actual"]==actual["local"][d["key"]] and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None and re.fullmatch("[0-9a-f]{64}",d["expected"]["olean"]) for d in diffs),"R2_46_MISSING")
        missing={d["key"]:d["expected"] for d in diffs}
        need(all(actual["local"][m]==(dict(v,olean=None) if m in missing else v) for m,v in expected.items()),"R2_EXACT_951")
        c=prior["external_mathlib_closure"]
        need(actual["external"]==prior["external_oleans"] and actual["mathlib_sources"]==c["sources"] and actual["mathlib_oleans"]==c["oleans"] and actual["mathlib_blobs"]==c["fixed_source_blobs"] and actual["pins"]==prior["pins"],"R2_EXTERNAL_STABLE")
        inventory=j("qi-v651/inventory.json")
        need(len(inventory)==7 and sum(d["kind"]=="theorem" for d in inventory)==5,"R2_UNEVALUATED_SCOPE")
        nested=z.read("qi-v651-r1-original.zip")
        need(len(nested)==495326 and digest(nested)==R1_SHA,"R2_NESTED_R1")
        with zipfile.ZipFile(io.BytesIO(nested)) as nz:
            need(len(nz.namelist())==9 and nz.testzip() is None,"R2_NESTED_R1_CRC")
        if source is not None:
            need(z.read("qi-v651/candidate-source.lean")==source.read_bytes(),"R2_CANDIDATE_BYTES")
        if out is not None:
            need(z.read("qi-v651/r1-replay.json")== (out/"r1-replay.json").read_bytes(),"R2_R1_REPLAY")
            save(out/"r2-replay.json",dict(status="R2_PREFLIGHT_FAILURE_REOBSERVED",head=R2,tree=R2_TREE,run=R2_RUN,artifact=R2_ART,sha256=R2_SHA,zip_members=17,missing=sorted(missing),matching_local=951,source_matches=997,mathematical_evaluation="NOT_EXECUTED"))
    return missing

# Exact bytes are recovered by digest, not by a suggestive archive filename.
# Only the three already restored, fully verified R5 originals are scanned.
# No other remote originals are implicitly asserted to have been searched.
def scan_archives(paths,stage,missing):
    stage.mkdir(parents=True,exist_ok=False)
    wanted={}
    for m,v in missing.items():
        wanted.setdefault(v["olean"],[]).append(m)
    found={}
    seen=set()
    skipped=[]
    counters={"archive_occurrences":0,"unique_archives":0,"olean_members":0}
    def walk(z,chain,depth):
        need(depth<=32,"ARCHIVE_NESTING_LIMIT")
        need(len(set(z.namelist()))==len(z.namelist()),"DUPLICATE_ZIP_MEMBER")
        for i in z.infolist():
            if i.is_dir():
                continue
            name=i.filename
            if name.endswith(".olean"):
                counters["olean_members"]+=1
                if i.file_size>128*1024**2:
                    skipped.append(chain+[name])
                    continue
                raw=z.read(i)
                h=digest(raw)
                for m in wanted.get(h,[]):
                    if m not in found:
                        dest=stage/rel(m)
                        dest.parent.mkdir(parents=True,exist_ok=True)
                        with dest.open("xb") as f:
                            f.write(raw)
                        found[m]={"archive_path":chain+[name],"sha256":h,"bytes":len(raw)}
            elif name.endswith(".zip"):
                counters["archive_occurrences"]+=1
                if i.file_size>512*1024**2:
                    skipped.append(chain+[name])
                    continue
                with tempfile.TemporaryFile() as f,z.open(i) as g:
                    h=hashlib.sha256()
                    for chunk in iter(lambda:g.read(1024**2),b""):
                        h.update(chunk)
                        f.write(chunk)
                    d=h.hexdigest()
                    if d in seen:
                        continue
                    seen.add(d)
                    counters["unique_archives"]+=1
                    f.seek(0)
                    with zipfile.ZipFile(f) as inner:
                        walk(inner,chain+[name],depth+1)
    for aid,p in sorted(paths.items()):
        with zipfile.ZipFile(p) as z:
            walk(z,[str(aid)],0)
    save(stage/"archive-scan.json",dict(archive_ids=sorted(paths),found=found,not_found=sorted(set(missing)-set(found)),skipped_size_limit=skipped,counters=counters,scope="three R5 verified originals only"))
    return found

def archive_main():
    import qi_ci_parent_reuse_r5 as r5
    temp=Path(os.environ["RUNNER_TEMP"])
    missing=verify_r2(temp/"qi-v651-r2-original.zip")
    original=r5.parent_audit
    def audited(paths,out):
        result=original(paths,out)
        scan_archives(paths,temp/"qi-olean-stage",missing)
        return result
    r5.parent_audit=audited
    r5.main()

PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV626Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV626Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV626Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV626Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV626Visit (System.FilePath.mk root) roots []
  | _ => throw (IO.userError "missing root")
'''

def graph_for(root,out,prior,expected):
    helper=out/"ParseImports.lean"
    with helper.open("x") as f:
        f.write(PARSER)
    proc=subprocess.run(["lake","env","lean","--run",str(helper),str(root/"formal"),PMOD,EXTRA],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180)
    with (out/"dependency-parser.log").open("x") as f:
        f.write(proc.stdout)
    need(proc.returncode==0,"LEAN_IMPORT_PARSER")
    graph={}; external=set()
    for line in proc.stdout.splitlines():
        fields=line.split("\t")
        need(len(fields)>=2 and fields[0] in ("P","X") and all(VALID.fullmatch(n) for n in fields[1:]),"PARSER_RECORD:"+line)
        m=fields[1]
        need(m not in graph and m not in external,"DUPLICATE_MODULE:"+m)
        if fields[0]=="P":
            graph[m]=fields[2:]
        else:
            need(len(fields)==2,"EXTERNAL_RECORD")
            external.add(m)
    need(set(graph)==set(expected) and external==set(prior["external_oleans"]) and all(d in graph or d in external for ds in graph.values() for d in ds),"R3_EXACT_CLOSURE")
    return graph

def recover(root,arch,out,prior,receipt,source,snapshot):
    temp=Path(os.environ["RUNNER_TEMP"])
    old=verify_r2(temp/"qi-v651-r2-original.zip",arch,out,source)
    initial,diffs=snapshot(root,prior,receipt)
    save(out/"recovery-initial-inputs.json",initial)
    save(out/"recovery-initial-differences.json",diffs)
    expected=dict(prior["local_dependencies"])
    expected[PMOD]={"source":receipt["parent_audit"]["source_sha256"],"olean":receipt["parent_audit"]["import_olean"]}
    need(len(expected)==997 and all(d["group"]=="local" and d["key"] in old and d["expected"]==old[d["key"]] and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None for d in diffs),"R3_UNEXPECTED_LIVE_DIFF")
    missing={d["key"] for d in diffs}
    base=(root/".lake/build/lib/lean").resolve()
    paths=[(root/p).resolve() for p in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if p]
    paths.append(Path(cmd(root,"lake","env","lean","--print-prefix"))/"lib/lean")
    save(out/"recovery-search-path.json",{"lean_path":[str(p) for p in paths],"project_build_path":str(base)})
    need(base in paths,"R3_PROJECT_BUILD_NOT_ON_LEAN_PATH")
    stage=temp/"qi-olean-stage"
    archive=read(stage/"archive-scan.json")
    need(archive["archive_ids"]==[16156732728,16156846555,16157814080] and set(archive["found"])|set(archive["not_found"])==set(old) and not set(archive["found"])&set(archive["not_found"]),"R3_ARCHIVE_SCAN_SCOPE")
    # Identify off-path files independently of LEAN_PATH. Only exact bytes
    # may be copied to the normal project build location; never replace a file.
    names={rel(m).name:m for m in missing}
    locations={m:[] for m in missing}
    if names:
        for f in (root/".lake").rglob("*.olean"):
            m=names.get(f.name)
            if m is not None and f.is_file() and f.as_posix().endswith("/"+rel(m).as_posix()):
                locations[m].append({"path":str(f),"sha256":sha(f)})
    restored={}
    classification={}
    for m in sorted(missing):
        dest=base/rel(m)
        need(not dest.exists(),"R3_NO_OLEAN_OVERWRITE:"+m)
        classification[m]={"state":"off_path_file_observed" if locations[m] else "no_file_in_project_lake_tree","locations":locations[m]}
        h=expected[m]["olean"]
        candidates=[Path(x["path"]) for x in locations[m] if x["sha256"]==h]
        if m in archive["found"]:
            src=stage/rel(m)
            need(sha(src)==h==archive["found"][m]["sha256"],"R3_ARCHIVED_OLEAN:"+m)
            candidates.insert(0,src)
        if candidates:
            dest.parent.mkdir(parents=True,exist_ok=True)
            with candidates[0].open("rb") as g,dest.open("xb") as f:
                shutil.copyfileobj(g,f,1024**2)
            need(sha(dest)==h,"R3_RESTORED_BYTES:"+m)
            restored[m]={"origin":"verified_archive" if candidates[0]==stage/rel(m) else "exact_off_path_file","source":str(candidates[0]),"sha256":h,"archive_provenance":archive["found"].get(m) if candidates[0]==stage/rel(m) else None}
    save(out/"recovery-classification.json",classification)
    save(out/"recovery-exact-restorations.json",restored)
    middle,mid_diff=snapshot(root,prior,receipt)
    save(out/"recovery-after-exact-restore.json",middle)
    save(out/"recovery-after-exact-differences.json",mid_diff)
    remaining=missing-set(restored)
    need({d["key"] for d in mid_diff}==remaining and all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None for d in mid_diff),"R3_RESTORE_DRIFT")
    graph=graph_for(root,out,prior,expected)
    # Propagate unavailability through the actual Lean import graph as in
    # v6.26 prepare_dependencies. Do not expand beyond the observed 46.
    memo={}; visiting=set()
    def affected(m):
        if m not in graph:
            return False
        if m in memo:
            return memo[m]
        need(m not in visiting,"R3_IMPORT_CYCLE")
        visiting.add(m)
        deps=[affected(d) for d in graph[m]]
        memo[m]=m in remaining or any(deps)
        visiting.remove(m)
        return memo[m]
    scope={m for m in graph if affected(m)}
    need(scope<=set(old) and len(scope)<=46,"R3_RECOVERY_BUDGET:"+str(len(scope)))
    # Build only maximal affected modules, with Lake handling dependency order.
    imported={d for m in scope for d in graph[m] if d in scope}
    targets=sorted(scope-imported)
    plan=dict(graph=graph,initial_missing=sorted(missing),archive_restored=sorted(restored),remaining=sorted(remaining),affected=sorted(scope),targets=targets,limit=46,prior_method="qi_v626_r2_sandbox.prepare_dependencies",archive_scan_scope=archive["scope"])
    save(out/"dependency-closure-plan.json",plan)
    print("QI_V651_R3_RECOVERY_PLAN",json.dumps({k:v for k,v in plan.items() if k!="graph"},sort_keys=True),flush=True)
    log=out/"targeted-parent-build.log"; start=time.monotonic(); rc=0
    with log.open("x") as f:
        if targets:
            env=os.environ.copy(); env.pop("LEAN_ABORT_ON_PANIC",None)
            try:
                p=subprocess.run(["lake","-KleanArgs=-DwarningAsError=true","-KleanArgs=-DsorryAsError=true","build",*targets],cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=1800)
                rc=p.returncode
            except subprocess.TimeoutExpired:
                rc=124
        else:
            f.write("Exact dependency bytes present; no Lake recovery build.\n")
    txt=log.read_text(errors="replace")
    final,finaldiff=snapshot(root,prior,receipt)
    save(out/"recovery-final-inputs.json",final)
    save(out/"recovery-final-differences.json",finaldiff)
    built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",txt)
    outside=sorted(set(built)&(set(graph)-scope))
    changed=[m for m in expected if m not in missing and final["local"][m]!=initial["local"][m]]
    regen={m:final["local"][m] for m in sorted(remaining)}
    result=dict(status="EXACT_DEPENDENCIES_RECOVERED" if rc==0 and not finaldiff and not outside and not changed and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",txt) else "HOLD",exit_code=rc,seconds=time.monotonic()-start,observed_missing=sorted(missing),restored=restored,recomputed=regen,affected=sorted(scope),observed_built_modules=built,unexpected_project_rebuilds=outside,changed_reusable_oleans=changed,remaining_missing=[m for m,v in final["local"].items() if v["olean"] is None],final_differences=finaldiff,changed_olean_baseline_allowed=False,nonidentical_recomputation_requires_new_dependency_axiom_certification=True)
    save(out/"dependency-recovery.json",result)
    print("QI_V651_R3_DEPENDENCY_RECOVERY",json.dumps(result,sort_keys=True),flush=True)
    need(result["status"]=="EXACT_DEPENDENCIES_RECOVERED","R3_DEPENDENCY_HOLD")
    return result

if __name__=="__main__":
    archive_main()
