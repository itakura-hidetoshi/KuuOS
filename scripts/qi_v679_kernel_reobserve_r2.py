#!/usr/bin/env python3
"""Fresh exact-scope source-local and imported Lean MCP observations, not admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import collections, gzip, hashlib, json, os, subprocess, sys, zipfile
from contextlib import ExitStack
from pathlib import Path

BASE="4ba78915642c981052e4d092a2bbe0eb5f08cad0"
TREE="1e1b27a4f8c9247da373980b7b47c6919230492b"
CAT="ee4151b198a0575da85fa9cd11b15c5a55850ee5658f06e86f3d8e6243b0a1d2"
REFRESH="13e8325a3db170f3bd82f41c165748254a1254f0d07254078c73a4ee081ae69e"
OLD_PACKET="2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
INPUT_SHA="52e09350dc85fe694c540c52087ac82d594c5be862e83457705d0751e121669a"
MOD="KUOS.Architecture.QiC60StrictKuuHigherInvertibilityObstructionV6_78"
NS="KUOS.Architecture.QiC60SharedEdgeV678."
SOURCE_SHA="b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
SOURCE_BLOB="06faea4dacd4f35b34f03eab377892f483ed316d"
IMPORT_SHA="f0a08066a1020626618ac96bef77e7303af6ff4d84590bde841ebfcf813ba7df"
AX=["Classical.choice","Quot.sound","propext"]
PINS=[["refresh",49063978074,16655525676,5248610,"c23cefce6ceba28282133f8aded58366a0af68b803597b209f127df00dee190a","95a3d30032e0a536ed9aac31ed21f327ec38f505"],["packet",49047260475,16647926737,111889,"4bed862e52643d55470fdfde40a1859520a3ff1f86d6b7c7fbc65da4982dc3ed","0108034e650cd4a172f5653cd5f06519ec71c24f"],["independent",49057498156,16653051402,21447071,"5050a3725ebb9d104db5d299b548077dac4e5c13739aa2f589ee15bbce4de7a4","2829dfce01bd848a87e6a074e582905d90ff0a8c"],["publication",49061336577,16653977805,1286480,"2eeb0a3c829afb5e5f2760b9ca00a75ff9c59ab20bd27def77b796c71750b8b5","bc4ed6bad4dadeb10ab700ce22647fb128c209d5"],["old-kernel",49040625243,16646111095,109456271,"92c2599e97f16cb55eec1e3d5c6a6fbbf3ed1b7e32bec5b0addb138f111e63d6","0cd834447fa36debc5353cbd92064f5bfff9fa52"],["r1-failure",49064278870,16655606147,631481,"b311a4632564216685744f550b8e4fb1324cbc0a51190af2c99016a04339b46e","22388b7178fb53915b72b938aef2f71f16459838"]]
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v679-kernel-reobserve"
H=T/"qi-v679-fixed-helpers"
P="qi-v678-candidate-independent-r2/"
sys.path.insert(0,str(H))
from qi_v657_r4_codeai_sandbox import snapshot,module_path,run,structured,normalized

def need(ok, why):
    if not ok:
        raise ValueError("HOLD: "+why)

def sha(b): return hashlib.sha256(b).hexdigest()
def read(p): return json.loads(p.read_text(encoding="utf-8"))
def save(name,obj):
    with (E/name).open("x",encoding="utf-8") as f:
        json.dump(obj,f,ensure_ascii=False,sort_keys=True,separators=(",",":"))
        f.write("\n")
def write(path,b):
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("xb") as f: f.write(b)

def archive(stack,pin):
    label,run_id,art,size,dg,head=pin
    rm=read(E/(label+"-run.json"));am=read(E/(label+"-artifact.json"))
    need(rm["id"]==run_id and rm["head_sha"]==head and rm["status"]=="completed"
         and rm["conclusion"]==("failure" if label=="r1-failure" else "success"),"run:"+label)
    need(am["id"]==art and am["size_in_bytes"]==size and am["digest"]=="sha256:"+dg
         and am["workflow_run"]["id"]==run_id and am["workflow_run"]["head_sha"]==head
         and not am["expired"],"artifact:"+label)
    p=T/("qi-v679-kernel-"+label+".zip")
    with p.open("rb") as f: actual=hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and actual==dg,"archive bytes:"+label)
    z=stack.enter_context(zipfile.ZipFile(p))
    names=z.namelist()
    need(len(names)==len(set(names)) and z.testzip() is None,"CRC:"+label)
    save(label+"-archive-audit.json",{"id":art,"sha256":actual,"size":size,"crc_count":len(names)})
    return z

def main():
    root=Path(sys.argv[1]).resolve()
    git=lambda *a:subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
    need(git("rev-parse","HEAD")==BASE and git("rev-parse","HEAD^{tree}")==TREE
         and not git("status","--porcelain","--untracked-files=no"),"exact canonical")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main changed")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import digest as jd,git_blob
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,PACKET_DIGESTS
    from scripts.codeai_prior_proof_kernel_recall_v0_4 import suffix,read_direct,canonical_direct_options
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,EXPECTED_SERVER_VERSION,DISABLED_DURING_PROBE,call_tool,server_version,tool_map
    with ExitStack() as stack:
        z={pin[0]:archive(stack,pin) for pin in PINS}
        r=z["refresh"]
        obs=json.loads(r.read("observation.json"))
        rr=json.loads(r.read("scope-refresh-receipt.json"))
        need(rr["status"]=="QI_V679_SCOPE_REFRESH_R2_REVIEW_REQUIRED"
             and rr["source_head"]==BASE and rr["source_tree"]==TREE and rr["catalog_digest"]==CAT
             and rr["receipt_digest"]==REFRESH==jd({k:v for k,v in rr.items() if k!="receipt_digest"})
             and rr["research_admission_granted"] is False,"fixed scope refresh")
        cat=build_catalog(root,obs)
        need(cat["catalog_digest"]==CAT and cat==json.loads(gzip.decompress(r.read("catalog.json.gz"))),
             "fresh catalog replay")
        save("observation.json",obs)
        old=json.loads(z["packet"].read("current-kernel-packet-v0_6-r1.json"))
        need(jd(old)==OLD_PACKET and len(old["observations"])==27
             and old["historical_packet_digests"]==PACKET_DIGESTS,"prior packet")
        p4,p5=load_packets(root)
        hist={x["name"]:x for x in p4["observations"]+p5["observations"]}
        prior={x["name"]:x for x in old["observations"]}
        need(len(hist)==13 and len(prior)==27,"old inventory")
        # Reevaluate the preserved failure against fixed original independent bytes.
        oldz=z["old-kernel"]; failz=z["r1-failure"]
        op="qi-v678-kernel-reobserve/"; fp="qi-v679-kernel-reobserve/"
        need(len(oldz.namelist())==334 and len(failz.namelist())==28,"historical archives")
        failure=json.loads(failz.read(fp+"failure.json"))
        need(failure["status"]=="HOLD" and "old kernel drift:KUOS.Architecture.QiC60SharedEdgeV677.selectedV677BifunctorSeparated" in failure["obstruction"],
             "actual R1 failure")
        old_selection=json.loads(oldz.read(op+"selection.json"))
        need(len(old_selection)==27 and {x["name"] for x in old_selection}==set(prior),"exact historical observation ordering")
        def logrows(raw):
            return {x["name"]:x for x in (json.loads(line[len("KUUOS_RECALL_KERNEL "):])
                for line in raw.decode("utf-8").splitlines() if line.startswith("KUUOS_RECALL_KERNEL "))}
        oldraw=oldz.read(op+"direct-0.log")
        failraw=failz.read(fp+"direct-0.log")
        oldrows=logrows(oldraw); failrows=logrows(failraw)
        need(len(oldrows)==len(failrows)==11 and set(oldrows)==set(failrows),"R1 observed inventory")
        audit_rows=[]
        for name,a in sorted(oldrows.items()):
            b=failrows[name]; u=a["type_expr_repr"]; v=b["type_expr_repr"]
            want_old="artifacts.«qi-v678-kernel-reobserve-r1».LocalRecall_0"
            got_r1="artifacts.«qi-v679-current-kernel».LocalRecall_0"
            need(sha(u.encode())==prior[name]["type_expr_sha256"] and u!=v
                 and u.count(want_old)==v.count(got_r1)==2
                 and u.replace(want_old,got_r1)==v
                 and all(a[k]==b[k] for k in ("type_pretty","universe_parameters","type_constants","proof_constants","axioms")),
                 "exact R1 hygiene diagnosis:"+name)
            audit_rows.append({"name":name,"old_type_sha256":sha(u.encode()),"failed_type_sha256":sha(v.encode()),
                               "only_two_exact_hygiene_prefixes_differ":True})
        save("r1-failure-reassessment.json",{"status":"EXACT_HYGIENE_PATH_DIFFERENCE_OBSERVED",
             "old_direct_log_sha256":sha(oldraw),"failed_direct_log_sha256":sha(failraw),
             "rows":audit_rows,"normalization_used_for_new_certification":False,
             "old_observation_order_preserved":True})
        del oldrows,failrows,oldraw,failraw
        ind=z["independent"]
        cert=json.loads(ind.read(P+"independent.json"))
        need(len(ind.namelist())==224 and cert["status"]=="QI_V678_ZERO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN"
             and cert["independent_ci"] is True and cert["source_sha256"]==SOURCE_SHA
             and cert["source_blob"]==SOURCE_BLOB and cert["input_stable"] is True
             and len(cert["independent_checks"])==13 and all(cert["independent_checks"].values()),
             "fixed independent parent")
        raw=ind.read(P+"inputs-before.json")
        need(sha(raw)==INPUT_SHA and raw==ind.read(P+"inputs-after-direct.json")==ind.read(P+"inputs-after-mcp.json"),
             "fixed stable input map")
        want=json.loads(raw)
        need({k:len(v) for k,v in want.items()}==dict(local=1024,external=121,
             mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"input inventory")
        leaf="formal/"+str(module_path(MOD,".lean"))
        source=(root/leaf).read_bytes()
        need(sha(source)==SOURCE_SHA and git_blob(source)==SOURCE_BLOB
             and source==ind.read(P+"candidate-source.lean")
             and sha(ind.read(P+"import.olean"))==IMPORT_SHA and MOD not in want["local"],
             "new exact leaf")
        want["local"][MOD]={"source":SOURCE_SHA,"olean":IMPORT_SHA}
        before,delta=snapshot(root,want)
        save("inputs-before-recovery.json",before)
        save("differences-before-recovery.json",delta)
        need(all(d["group"]=="local" and d["expected"]["source"]==d["actual"]["source"]
                 and d["actual"]["olean"] is None for d in delta),"only absent compiled local inputs")
        capsule_prefix=P+"dependency-capsule/"
        capsules=[n for n in ind.namelist() if n.startswith(capsule_prefix) and n.endswith(".olean")]
        need(len(capsules)==73,"fixed flat capsules")
        restored={}
        for d in delta:
            m=d["key"]
            member=P+"import.olean" if m==MOD else capsule_prefix+str(module_path(m))
            need(member in ind.namelist(),"missing fixed capsule:"+m)
            b=ind.read(member)
            need(sha(b)==want["local"][m]["olean"],"capsule bytes:"+m)
            target=root/".lake/build/lib/lean"/module_path(m)
            need(not target.exists() and not target.is_symlink(),"never overwrite:"+m)
            write(target,b)
            restored[m]={"member":member,"sha256":sha(b),"bytes":len(b)}
        current,delta=snapshot(root,want)
        need(current==want and not delta,"complete fixed input bytes")
        save("dependency-recovery.json",{"restored":restored,"overwrites":0,"rebuilds_invoked":0})
        save("input-bindings.json",current)
        # Selected old records are rebuilt from current catalog; no old receipt promoted.
        selection=[]
        for previous in old_selection:
            oldrow=prior[previous["name"]]
            keys=("name","path","module","blob","expected_direct_refs","historical")
            need(all(previous[k]==oldrow[k] for k in keys),"old selection role")
            selection.append({k:oldrow[k] for k in keys})
        for n in ("selectedV678ZeroWeightStep","selectedV678ZeroWeightEqToHom"):
            selection.append(dict(name=NS+n,path=leaf,module=MOD,blob=SOURCE_BLOB,
                                  expected_direct_refs=[],historical=False))
        need(len(selection)==29 and len({s["name"] for s in selection})==29,"selected 29")
        files={f["path"]:f for f in cat["files"]}
        for s in selection:
            short=s["name"].rsplit(".",1)[-1]
            f=files[s["path"]]
            q=search_catalog(cat,short,terms=[short],limit=500)
            hits=[h for h in q["hits"] if h["path"]==s["path"] and h["kind"]=="theorem" and h["name_lexical"]==short]
            need(f["blob"]==s["blob"] and f["module_path_lexical"]==s["module"]
                 and q["status"]=="REVIEW_REQUIRED" and len(hits)==1,"exact recall:"+short)
            h=hits[0]
            s.update(line=h["line"],lexical_id=h["id"],signature_preview_digest=h["signature_digest"],
                     lexical_receipt_digest=q["receipt_digest"])
        save("selection.json",selection)
        opts=canonical_direct_options((root/"lakefile.toml").read_bytes())
        save("canonical-direct-options.json",{"argv":opts})
        groups=collections.defaultdict(list)
        for s in selection: groups[s["path"]].append(s)
        oldpaths=sorted({x["path"] for x in old_selection})
        need(len(oldpaths)==4 and leaf not in oldpaths and set(groups)==set(oldpaths+[leaf]),"original group identities")
        ordered_groups=[(path,groups[path]) for path in oldpaths+[leaf]]
        save("historical-group-order.json",{"old_paths":oldpaths,"new_path":leaf,
             "module_path":"artifacts/qi-v678-kernel-reobserve-r1","new_group_index":4})
        scratch=root/"artifacts"/"qi-v678-kernel-reobserve-r1"
        scratch.mkdir(parents=True,exist_ok=False)
        rows=[]
        for i,(path,ss) in enumerate(ordered_groups):
            original=(root/path).read_bytes()
            need(git_blob(original)==ss[0]["blob"],"source changed")
            appended=original+suffix([s["name"] for s in ss]).encode()
            if i<4:
                need(appended==oldz.read(op+f"LocalRecall_{i}.lean"),"exact original scratch bytes:"+path)
            target=scratch/f"LocalRecall_{i}.lean"
            write(target,appended);write(E/f"LocalRecall_{i}.lean",appended)
            log=E/f"direct-{i}.log"
            rc,txt,seconds=run(root,["lake","env","lean",*opts,str(target.relative_to(root))],log)
            need(rc==0,"direct Lean exit:"+path)
            rr=read_direct(txt,ss)
            del txt
            for row in rr:
                name=row["name"]
                row.update(original_source_sha256=sha(original),scratch_source_sha256=sha(appended),
                           compiler_log_sha256=hashlib.file_digest(log.open("rb"),"sha256").hexdigest())
                # Full type expression remains in the actual compiler log; compact rows bind its hash.
                row.pop("type_expr_repr")
                if name in prior:
                    keys=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
                    need(all(row[k]==prior[name][k] for k in keys),"old kernel drift:"+name)
                else:
                    need(row["axioms"]==AX==cert["mcp"]["axioms"][name.rsplit(".",1)[-1]],
                         "new theorem axiom equality:"+name)
            need((root/path).read_bytes()==original,"source mutation")
            rows.extend(rr)
            print("QI_V679_DIRECT",path,len(rr),seconds,flush=True)
        rows.sort(key=lambda x:x["name"])
        save("direct-observations-compact.json",rows)
        by={x["name"]:x for x in rows}
        need(len(by)==29,"direct inventory")
        launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
        need(EXPECTED_SERVER_VERSION=="0.30.0","MCP pin")
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE",
            "LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        mrows=[]
        try:
            init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},
                            "clientInfo":{"name":"Qi-v679-kernel-reobserve","version":"1"}})
            save("mcp-init.json",init)
            need(init["result"]["serverInfo"]["version"]=="0.30.0","real MCP version")
            client.notify("notifications/initialized")
            need({"lean_diagnostic_messages","lean_hover_info","lean_verify"}<=set(tool_map(client.request("tools/list"))),
                 "MCP tools")
            for i,(path,ss) in enumerate(ordered_groups):
                names=[s["name"] for s in ss]
                probe="import "+ss[0]["module"]+"\n\n"+"\n".join("#check @"+n for n in names)+"\n"
                if i<4:
                    need(probe.encode()==oldz.read(op+f"ImportedRecall_{i}.lean"),"exact historical import probe")
                target=scratch/f"ImportedRecall_{i}.lean"
                write(target,probe.encode());write(E/f"ImportedRecall_{i}.lean",probe.encode())
                rel=str(target.relative_to(root))
                raw=call_tool(client,"lean_diagnostic_messages",{"file_path":rel,"timeout_s":2400})
                save(f"mcp-diagnostics-{i}.json",raw)
                d=structured(raw)
                need(d["success"] and not d["partial"] and not d["timed_out"]
                     and not d["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in d["items"]),
                     "real MCP diagnostics")
                for j,n in enumerate(names):
                    col=len("#check @")+len(n)-len(n.rsplit(".",1)[-1])+1
                    hr=call_tool(client,"lean_hover_info",{"file_path":rel,"line":3+j,"column":col})
                    vr=call_tool(client,"lean_verify",{"file_path":rel,"theorem_name":n,"scan_source":False})
                    save(f"mcp-hover-{i}-{j}.json",hr);save(f"mcp-verify-{i}-{j}.json",vr)
                    h,v=structured(hr),structured(vr)
                    need(isinstance(h["info"],str) and n.rsplit(".",1)[-1] in h["info"]
                         and all(x["severity"] not in ("error","warning") for x in h["diagnostics"])
                         and normalized(v["axioms"])==by[n]["axioms"] and v["warnings"]==[],
                         "MCP observation:"+n)
                    mrows.append({"name":n,"axioms":by[n]["axioms"],"source_blob":by[n]["blob"],
                         "type_expr_sha256_from_direct":by[n]["type_expr_sha256"],"hover_type_and_docs":h["info"]})
                print("QI_V679_REAL_MCP",path,len(names),flush=True)
        finally:
            client.close()
        need(len(mrows)==29,"MCP count")
        mrows.sort(key=lambda x:x["name"])
        save("mcp-observations.json",mrows)
        after,delta=snapshot(root,want)
        need(after==current and not delta and not git("diff","--name-only","HEAD")
             and build_catalog(root,obs)["catalog_digest"]==CAT,"input and catalog stability")
        save("inputs-after.json",after)
        receipt={"status":"QI_V679_R2_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN","source_head":BASE,"source_tree":TREE,
                 "catalog_digest":CAT,"refresh_receipt_digest":REFRESH,"old_packet_digest":OLD_PACKET,
                 "selected_count":29,"previous_observations_reobserved":27,"new_leaf_observations":2,
                 "r1_failure_reassessed":True,"original_historical_raw_type_sha256_equal":True,
                 "historical_scratch_bytes_equal":True,"normalized_hashes_used":False,
                 "direct_count":len(rows),"real_mcp_count":len(mrows),"direct_compact_digest":jd(rows),
                 "mcp_digest":jd(mrows),"original_type_expressions_in_raw_compiler_logs":True,
                 "input_stable":True,"historical_packets_unchanged":True,"old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
                 "independent_ci":False,"candidate_generated":False,"research_admission_granted":False,
                 "proof_authority":False,"novelty_certified":False,"execution_authority":False,"merge_authority":False,
                 "full_transitive_proof_dependencies_verified":False}
        receipt["receipt_digest"]=jd(receipt)
        save("kernel-reobservation-receipt.json",receipt)
        print("QI_V679_KERNEL_REOBSERVATION",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    try: main()
    except Exception as exc:
        save("failure.json",{"status":"HOLD","obstruction":repr(exc),"candidate_generated":False,
                             "research_admission_granted":False})
        raise
