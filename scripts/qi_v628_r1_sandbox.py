#!/usr/bin/env python3
"""Qi v6.28 R1: strict-cone object connectivity and unique underlying lift.
Retain the entire v6.27 independent archive and replay its exact receipts.
Run direct Lean and actual Lean MCP on the complete new candidate.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v627_r2_sandbox as p
import qi_v627_r2_independent as i
r=p.r
need,save,sha=r.need,r.save,r.sha
BASE="20bff292bf132a629ebcb754409552e14dbb9aa6"
TREE="5a2ece3fc3c556c5e0387e015ef69db4539d5d07"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeStrictConePrelaxDescentV6_28.lean"
BLOB="c480c91eb0c933bf600aea271885f443525f8473"
SOURCE_SHA="3a6ce1d1bc681508d388375e020babcdbe85fd3c178a37b6e95218d394a8becd"
SOURCE_LINES=407
DECL_COUNT=30
THEOREM_COUNT=22
NS="KUOS.Architecture.QiC60SharedEdgeV628."
PARENT=p.module(p.FILES[1][0])
CACHE=json.loads(os.environ["QI_V628_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47475816301,"job_id":145534884179,"artifact_id":15914263347,"artifact_digest":"9e84723fa445cb6a966094986853a039df42824bc8ed63e5e0c677f92f7ed26c","artifact_size":948371026,"head":"ac328ab79d40dc26400c8d0dac98332c5b66edd3","tree":"8ec7d323398890f085da5dec0a0cf4cc5416f171"}

def replay_parent(root,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v627-r2-independent.yml",
                     i.R2["head"],"Fresh independent two-module Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v627-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v627-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        receipt=rd("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and receipt["status"]=="QI_V627_R2_INDEPENDENT_LEAN_GREEN" and receipt["validation_head"]==PARENT_EVIDENCE["head"] and receipt["canonical_head"]==p.BASE and receipt["canonical_tree"]==p.TREE,"PARENT_SCOPE")
        need(receipt["sandbox_head"]==i.R2["head"] and receipt["sandbox_tree"]==i.R2["tree"] and receipt["sandbox_artifact_sha256"]==i.R2["artifact_digest"],"PARENT_SANDBOX_SCOPE")
        need(receipt["direct_audit_count"]==41 and receipt["replayed_actual_mcp_audit_count"]==32 and receipt["fresh_mcp_calls"]==0 and receipt["parent_audit_count"]==29 and receipt["parent_dependency_matches"]==971 and receipt["local_dependency_count"]==972 and receipt["error_warning_sorryAx"]==[0,0,0] and receipt["merge_authority"] is False,"PARENT_AUDIT_SCOPE")
        need(all(receipt[k] is True for k in ("fresh_independent_direct","fresh_independent_lake_imports","direct_olean_bytes_equal","lake_import_olean_bytes_equal","input_stable","parent_archive_bytes_verified","parent_nested_failure_replayed","r1_archive_bytes_verified","r1_axioms_preserved","r1_full_source_diagnostics")),"PARENT_CERTIFICATION")
        need(receipt["direct_olean_sha256"]==i.DIRECT_HASHES and receipt["lake_import_olean_sha256"]==i.IMPORT_HASHES and receipt["v627_r1_failure"]==p.R1 and receipt["parent_independent_evidence"]==p.PARENT_ARCHIVE,"PARENT_HASHES")
        nested=tmp/"sandbox-retained.zip"
        p.copy_member(z,"validation/sandbox-retained.zip",nested,i.R2)
        original=c.download_zip
        def retained(e,dest):
            need(e==i.R2 and dest==nested and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_SANDBOX")
        c.download_zip=retained
        try:
            sb,before,rows,mp,dh,ih=i.replay_r2(root,root,tmp,c)
        finally:
            c.download_zip=original
        need(rows==receipt["axioms"] and mp==receipt["mcp_axioms"] and dh==i.DIRECT_HASHES and ih==i.IMPORT_HASHES and sb["candidate_files"]==receipt["candidate_files"],"PARENT_SANDBOX_REPLAY")
        need(before==rd("inputs-before.json")==rd("inputs-after.json")==rd("inputs-after-direct.json"),"PARENT_INPUTS")
        for n,(f,b,h,l,nd,nt) in enumerate(p.FILES):
            raw=(root/f).read_bytes()
            need(r.blob(raw)==b and hashlib.sha256(raw).hexdigest()==h and len(raw.decode().splitlines())==l,"PARENT_SOURCE")
            ds=p.inventory(raw.decode(),627);names=[d["name"] for d in ds]
            need(ds==rd(f"inventory-{n}.json") and len(names)==nd,"PARENT_INVENTORY")
            prefix=f"module-{n}/"
            direct=rd(prefix+"direct.json");imp=rd(prefix+"lake-import.json")
            log=z.read("validation/"+prefix+"direct.log").decode()
            ar,issues=r.audit(log,p.NS,names)
            need(direct==receipt["direct"][n] and imp==receipt["lake_imports"][n] and direct["passed"] is True and imp["passed"] is True and not issues and not re.search(p.SEVERITY,log) and ar==rows[n]==direct["axioms"]==imp["axioms"],"PARENT_DIRECT_REPLAY")
            need(hashlib.sha256(z.read("validation/"+prefix+"candidate.olean")).hexdigest()==dh[n],"PARENT_STANDALONE_BYTES")
            ilog=z.read("validation/"+prefix+"import-audit.log").decode()
            iar,iissues=r.audit(ilog,p.NS,names)
            need(not iissues and not re.search(p.SEVERITY,ilog) and iar==ar and imp["olean_sha256"]==ih[n],"PARENT_IMPORT_REPLAY")
        retained_r1=tmp/"v627-r1-failure-retained.zip"
        def use_r1(e,dest):
            need(e==p.R1 and dest==retained_r1 and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_R1")
        c.download_zip=use_r1
        try:
            r1before,r1rows,r1mp=p.replay_failed_r1(root,root,tmp,c)
        finally:
            c.download_zip=original
        need(all(rows[n].get(k)==v for n,a in enumerate(r1rows) for k,v in a.items()) and all(mp[n].get(k)==v for n,a in enumerate(r1mp) for k,v in a.items()),"R1_AXIOM_PRESERVATION")
        need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1before.items() if k!="sources"},"R1_DEPENDENCIES")
        nested_parent=tmp/"v626-independent-retained.zip"
        def use_parent(e,dest):
            need(e==p.PARENT_ARCHIVE and dest==nested_parent and dest.is_file() and sha(dest)==e["artifact_digest"],"NESTED_PARENT")
        c.download_zip=use_parent
        try:
            ancestor,ancestor_inputs=p.replay(root,tmp,c)
        finally:
            c.download_zip=original
        for k in ("r1-replay.json","r1-input-stability-differences.json","parent-independent-replay.json","parent-inputs.json","sandbox-replay.json"):
            need(json.loads((tmp/k).read_text())==rd(k),"ANCESTOR_REPLAY:"+k)
        for k in ("parent_failure_lineage","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):
            need(receipt[k]==sb[k]==ancestor[k],"PARENT_LINEAGE:"+k)
    save(out/"parent-independent-replay.json",receipt)
    save(out/"parent-inputs.json",before)
    print("QI_V628_PARENT_REPLAY",sum(map(len,rows)),sum(map(len,mp)),len(before["local_dependencies"]),flush=True)
    return receipt,before

def main():
    parser=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):parser.add_argument("--"+k,type=Path,required=True)
    a=parser.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    prior,old=replay_parent(root,out,c)
    # Reuse certified dependency parser and bounded recovery only.
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=p.FILES[1][1];r.PARENT_SOURCE_SHA=p.FILES[1][2];r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old["local_dependencies"]
    parentmods=[p.module(f) for f,*_ in p.FILES]
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(len(paths)==974 and set(paths)-set(olddeps)==set(parentmods) and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need([fresh[m]["source"] for m in parentmods]==[f[2] for f in p.FILES] and [fresh[m]["olean"] for m in parentmods]==i.IMPORT_HASHES,"PARENT_IMPORT_BYTES")
    need(set(external)==set(old["external_imports"]),"EXTERNAL_IMPORTS")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in old["external_oleans"]}
    need({m:sha(v) for m,v in extpaths.items()}==old["external_oleans"],"EXTERNAL_OLEAN_IDENTITY")
    parent_rows={k:v for d in prior["axioms"] for k,v in d.items()}
    need(len(parent_rows)==41,"PARENT_DECLARATIONS")
    pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+p.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,p.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOMS")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":i.IMPORT_HASHES})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,628);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[sS]elected)V628\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external)}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    # Use the same proven direct and MCP evaluator with the new namespace.
    p.NS=NS
    dest=out/"module"
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v628-R1","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=p.mcp_eval(root,SOURCE,ds,dest,dr,client)
    except Exception as e:errors.append(str(e))
    finally:
        if client is not None:
            try:client.close()
            except Exception as e:errors.append(str(e))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,"import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V628_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr is not None else 0,"input_stable":stable,"input_drift":delta,"local_dependency_count":len(paths),"parent_dependency_matches":len(olddeps),"parent_audit_count":len(ar),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":"GENUINE_C60_STRICT_CONE_COMMON_OBJECTS_UNIQUE_PRELAX_LIFT_ID_COMP","strict_lift_five_coherence_laws":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k in ("parent_failure_lineage","v627_r1_failure","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):receipt[k]=prior[k]
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
