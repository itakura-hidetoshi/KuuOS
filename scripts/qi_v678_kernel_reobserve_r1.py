#!/usr/bin/env python3
"""Fresh source-local kernel observations, not a candidate or a new gate.
Historical v0.4/v0.5 packets remain immutable. All output is append-only."""
import argparse, gzip, hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path
from copy import deepcopy
from collections import defaultdict
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v677_parent as parent
BASE="6ba7288aae9eec6727efaa905d28cbab7125fe8a"
TREE="f0baa0e62b510d38c47a91c415c259fd613aab38"
MOD="KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"
PREF="qi-v677/"
PLAN=read(CUR/"research/qi/v678-kernel-reobserve-r1-plan.json")

def archive(label, size, dg, count):
    p=T/(label+".zip")
    need(p.stat().st_size==size and sha(p)==dg,"ARCHIVE_BYTES:"+label)
    z=zipfile.ZipFile(p)
    names=z.namelist()
    need(len(names)==len(set(names))==count and z.testzip() is None,"ARCHIVE_CRC:"+label)
    return z

def fixed_parent(root,out):
    rm=read(T/"v677-independent-run.json");am=read(T/"v677-independent-artifact.json")
    need(rm["id"]==48997898075 and rm["head_sha"]=="c059a9faa95149c573ce9528b1639ddbcc9604fe" and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16627009702 and am["workflow_run"]["id"]==rm["id"] and am["workflow_run"]["head_sha"]==rm["head_sha"] and not am["expired"],"PARENT_ART")
    with archive("v677-independent",3193888,"4c4d4771802b2ec4cd8e9c6aa3c77b9f74d5ae898cb13c9a0fa8192698171ea4",305) as z:
        q=lambda n:json.loads(z.read(PREF+n))
        b=lambda n:z.read(PREF+n)
        cert=q("independent.json")
        need(cert["status"]=="QI_V677_R2_INDEPENDENT_LEAN_GREEN" and cert["independent_ci"] and cert["input_stable"] and not cert["merge_authority"] and cert["head"]==rm["head_sha"] and cert["run"]==rm["id"],"PARENT_CERT")
        need(len(cert["independent_checks"])==11 and all(cert["independent_checks"].values()) and cert["runner"]["distinct"],"PARENT_CHECKS")
        need(cert["source_blob"]=="2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45" and cert["source_sha256"]=="9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0","PARENT_SOURCE_BIND")
        ps=root/"formal"/module_path(MOD,".lean");raw=b("candidate-source.lean");ole=b("import.olean")
        need(ps.read_bytes()==raw and blob(ps)==cert["source_blob"] and digest(raw)==cert["source_sha256"] and digest(ole)=="676e2b2155f9529110e264a20dc48be44995e555d6c1151098baa41906e50081","PARENT_SOURCE_OLEAN")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==12 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()) and len(cert["mcp"]["theorems"])==11,"PARENT_AXES")
        full=structured(q("mcp-full.json"))
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),"KUOS.Architecture.QiC60SharedEdgeV677.",list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_MCP")
        want=q("inputs-before.json");pa=q("parent-audit.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1023 and len(want["external"])==121 and pa["declarations"]==540 and all(v["passed"] for v in pa["results"].values()),"PARENT_INPUTS")
        save(out/"v677-parent-certificate.json",cert)
        save(out/"v677-archive-audit.json",dict(crc_count=305,sha256=sha(T/"v677-independent.zip"),member_sha256={n:digest(z.read(n)) for n in z.namelist()}))
    # Use the already tested v6.77 recovery path, not an inferred cache hit.
    # No historical source or compiled object is overwritten.
    inherited=out/"ancestor-recovery";inherited.mkdir()
    parent.CUR=CUR
    current=parent.parent(root,inherited)
    need(current["local"].keys()==want["local"].keys() and all(current["local"][m]["source"]==v["source"] for m,v in want["local"].items()) and all(current[k]==want[k] for k in want if k!="local"),"PARENT_SCOPE")
    need(read(inherited/"parent-audit.json")["results"]==pa["results"],"ANCESTRAL_AXES")
    current=deepcopy(current);current["local"][MOD]=dict(source=cert["source_sha256"],olean=digest(ole))
    pre,delta=snapshot(root,current)
    dest=root/".lake/build/lib/lean"/module_path(MOD)
    if pre["local"][MOD]["olean"] is None:
        need(not dest.exists() and not dest.is_symlink(),"NO_OVERWRITE")
        write(dest,ole)
    post,diff=snapshot(root,current)
    need(post["local"][MOD]["olean"]==digest(ole) and all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in diff) and all(v["olean"] is not None for v in post["local"].values()),"PARENT_RECOVERY")
    save(out/"input-bindings.json",post)
    save(out/"input-recovery-differences.json",diff)
    return post,axes,pa

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import digest as jd
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,PACKET_DIGESTS
    from scripts.codeai_prior_proof_kernel_recall_v0_4 import suffix,read_direct,canonical_direct_options
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,EXPECTED_SERVER_VERSION,DISABLED_DURING_PROBE,call_tool,server_version,tool_map
    receipt=dict(status="HOLD",source_head=BASE,source_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),candidate_generated=False,research_admission_granted=False,proof_authority=False,novelty_certified=False,merge_authority=False)
    try:
        rm=read(T/"v678-pre-recall-run.json");am=read(T/"v678-pre-recall-artifact.json")
        need(rm["id"]==49004864921 and rm["head_sha"]=="e9f495fc30ebca95c171c7d80a0640e31392a0b3" and rm["status"]=="completed" and rm["conclusion"]=="success" and am["id"]==16629434559 and am["workflow_run"]["id"]==rm["id"] and am["workflow_run"]["head_sha"]==rm["head_sha"] and not am["expired"],"RECALL_BINDING")
        with archive("v678-pre-recall",5201097,"52165fb5714ce3a6bb2bdc2e172fa2121bab482d02a1c04f0284bf76e3eb2898",29) as z:
            old=json.loads(z.read("pre-generation-receipt.json"))
            need(old["receipt_digest"]==PLAN["pre_recall"]["receipt_digest"]==jd({k:v for k,v in old.items() if k!="receipt_digest"}) and old["source_head"]==BASE and old["source_tree"]==TREE and not old["candidate_generated"],"RECALL_RECEIPT")
            obs=json.loads(z.read("observation.json"))
            need(obs==read(CUR/"research/qi/v678-pre-generation-observation.json"),"OBSERVATION_BYTES")
            catalog=build_catalog(root,obs)
            need(catalog==json.loads(gzip.decompress(z.read("catalog.json.gz"))) and catalog["catalog_digest"]==old["catalog_digest"]==PLAN["pre_recall"]["catalog_digest"],"CATALOG_REPLAY")
            save(out/"prior-recall-audit.json",dict(receipt=old,crc_count=29,sha256=sha(T/"v678-pre-recall.zip"),catalog_replayed=True))
        # Historical packet selection is immutable; new current-scope evidence is separate.
        p4,p5=load_packets(root)
        hist={r["name"]:r for r in p4["observations"]+p5["observations"]}
        need(len(hist)==13,"HISTORICAL_COUNT")
        selected=[]
        for r in hist.values():
            selected.append(dict(name=r["name"],path=r["path"],module=r["module"],blob=r["blob"],expected_direct_refs=r["expected_direct_refs"],historical=True))
        for group in PLAN["selection"]["additional_theorems"]:
            for n in group["names"]:
                selected.append(dict(name=group["namespace"]+n,path="formal/"+str(module_path(group["module"],".lean")),module=group["module"],blob=group["blob"],expected_direct_refs=[],historical=False))
        need(len(selected)==27 and len({s["name"] for s in selected})==27,"SELECTION")
        files={f["path"]:f for f in catalog["files"]}
        for s in selected:
            short=s["name"].rsplit(".",1)[-1];f=files[s["path"]]
            need(f["blob"]==s["blob"] and f["module_path_lexical"]==s["module"],"SELECTED_SOURCE:"+short)
            q=search_catalog(catalog,short,terms=[short],limit=500)
            hit=[x for x in q["hits"] if x["path"]==s["path"] and x["name_lexical"]==short and x["kind"]=="theorem"]
            need(q["status"]=="REVIEW_REQUIRED" and len(hit)==1,"EXACT_RECALL:"+short)
            h=hit[0];s.update(line=h["line"],lexical_id=h["id"],signature_preview_digest=h["signature_digest"],lexical_receipt_digest=q["receipt_digest"])
        save(out/"selection.json",selected)
        current,axes,pa=fixed_parent(root,out)
        opts=canonical_direct_options((root/"lakefile.toml").read_bytes())
        save(out/"canonical-direct-options.json",dict(argv=opts))
        groups=defaultdict(list)
        for s in selected: groups[s["path"]].append(s)
        scratch=root/"artifacts"/"qi-v678-kernel-reobserve-r1";scratch.mkdir(parents=True,exist_ok=False)
        rows=[]
        for i,(path,ss) in enumerate(sorted(groups.items())):
            source=root/path;raw=source.read_bytes()
            need(blob(source)==ss[0]["blob"],"SOURCE_BLOB")
            target=scratch/f"LocalRecall_{i}.lean"
            appended=raw+suffix([s["name"] for s in ss]).encode()
            write(target,appended);write(out/f"LocalRecall_{i}.lean",appended)
            rc,log,seconds=run(root,["lake","env","lean",*opts,str(target.relative_to(root))],out/f"direct-{i}.log")
            if rc: print(log[-12000:],flush=True)
            need(rc==0,"DIRECT_EXIT:"+path)
            rr=read_direct(log,ss)
            for row in rr:
                row.update(original_source_sha256=digest(raw),scratch_source_sha256=digest(appended),compiler_log_sha256=digest(log.encode()))
                if row["historical"]:
                    h=hist[row["name"]]
                    keys=("type_expr_sha256","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
                    row["historical_comparison"]={k:row[k]==h[k] for k in keys}
                    need(all(row["historical_comparison"].values()),"HISTORICAL_KERNEL_CHANGED:"+row["name"])
                else:
                    ns,short=row["name"].rsplit(".",1);ns+="."
                    expected=axes[short] if ns=="KUOS.Architecture.QiC60SharedEdgeV677." else pa["results"][ns]["axioms"][short]
                    need(row["axioms"]==expected,"CURRENT_AXIOMS:"+row["name"])
            need(source.read_bytes()==raw,"SOURCE_MUTATED")
            rows.extend(rr);save(out/f"direct-{i}.json",rr)
            print("QI_V678_DIRECT_GROUP",path,len(rr),seconds,flush=True)
        save(out/"direct-observations.json",sorted(rows,key=lambda x:x["name"]))
        by={r["name"]:r for r in rows}
        need(len(by)==27,"DIRECT_COUNT")
        launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
        need(EXPECTED_SERVER_VERSION=="0.30.0","MCP_PIN")
        version=server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        mrows=[]
        try:
            init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v678-current-kernel-reobserve","version":"1"}})
            save(out/"mcp-init.json",init);need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
            client.notify("notifications/initialized")
            need({"lean_diagnostic_messages","lean_hover_info","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
            for i,(path,ss) in enumerate(sorted(groups.items())):
                names=[s["name"] for s in ss];probe="import "+ss[0]["module"]+"\n\n"+"\n".join("#check @"+n for n in names)+"\n"
                target=scratch/f"ImportedRecall_{i}.lean";write(target,probe.encode());write(out/f"ImportedRecall_{i}.lean",probe.encode())
                rel=str(target.relative_to(root));raw=call_tool(client,"lean_diagnostic_messages",{"file_path":rel,"timeout_s":2400});save(out/f"mcp-diagnostics-{i}.json",raw)
                v=structured(raw);need(v["success"] and not v["partial"] and not v["timed_out"] and not v["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in v["items"]),"MCP_DIAGNOSTICS")
                for j,n in enumerate(names):
                    col=len("#check @")+len(n)-len(n.rsplit(".",1)[-1])+1
                    hr=call_tool(client,"lean_hover_info",{"file_path":rel,"line":3+j,"column":col})
                    vr=call_tool(client,"lean_verify",{"file_path":rel,"theorem_name":n,"scan_source":False})
                    save(out/f"mcp-hover-{i}-{j}.json",hr);save(out/f"mcp-verify-{i}-{j}.json",vr)
                    hover,verify=structured(hr),structured(vr)
                    need(isinstance(hover.get("info"),str) and n.rsplit(".",1)[-1] in hover["info"] and all(x["severity"] not in ("error","warning") for x in hover["diagnostics"]),"MCP_HOVER")
                    need(normalized(verify["axioms"])==by[n]["axioms"] and verify["warnings"]==[],"MCP_AXIOMS:"+n)
                    mrows.append(dict(name=n,axioms=by[n]["axioms"],type_expr_sha256_from_direct=by[n]["type_expr_sha256"],source_blob=by[n]["blob"],hover_type_and_docs=hover["info"]))
                print("QI_V678_MCP_GROUP",path,len(names),flush=True)
        finally:
            client.close()
        need(len(mrows)==27,"MCP_COUNT")
        save(out/"mcp-observations.json",sorted(mrows,key=lambda x:x["name"]))
        final,diff=snapshot(root,current);need(final==current and not diff,"INPUT_DRIFT")
        need(not cmd(root,"git","diff","--name-only","HEAD"),"TRACKED_SOURCE_DRIFT")
        fresh=build_catalog(root,obs);need(fresh["catalog_digest"]==catalog["catalog_digest"],"CATALOG_DRIFT")
        receipt.update(status="QI_V678_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN",historical_packet_digests=PACKET_DIGESTS,historical_rows_reobserved=13,current_rows_reobserved=14,observations=27,source_local_direct_count=27,real_mcp_count=27,source_catalog_digest=catalog["catalog_digest"],direct_digest=jd(sorted(rows,key=lambda x:x["name"])),mcp_digest=jd(sorted(mrows,key=lambda x:x["name"])),historical_packets_unchanged=True,independent_ci=False,full_transitive_proof_dependencies_verified=False,old_v05_gate_status="HOLD_REOBSERVE_KERNEL",new_scope_gate_constructed=False)
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V678_HOLD",repr(e),flush=True)
    finally:
        save(out/"kernel-reobservation-receipt.json",receipt);print("QI_V678_KERNEL_REOBSERVATION",json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V678_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
