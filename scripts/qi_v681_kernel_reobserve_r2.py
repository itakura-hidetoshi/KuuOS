#!/usr/bin/env python3
"""Current-root native boundary and obstruction reobservation; preserve v0.8, no new proof or admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import collections, gzip, hashlib, json, os, subprocess, sys, zipfile
from contextlib import ExitStack
from pathlib import Path

BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
CAT="0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
OLD_PACKET="bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
MOD="KUOS.Architecture.QiC60StrictKuuHigherInvertibilityClassificationV6_79"
NAME="KUOS.Architecture.QiC60SharedEdgeV679.selectedV679IsIso_iff_weight_zero"
LEAF="formal/"+MOD.replace(".","/")+".lean"
SOURCE_SHA="6f9637d283e3743765fa34516f86debb27d399a3c3e9a7983768dcc311d35b1c"
SOURCE_BLOB="7ecd62c4413a89221421c155524fdcff2638a59c"
IMPORT_SHA="170cf92f8bf305b58452feaa5cec5239ec7b79b86c7fed11cdcab5cc0ce0c67e"
INPUT_SHA="cf3d73966023a59f0014e7f8f63cb0c56e5700b357bbb5014362ff9caf04278a"
AX=["Classical.choice","Quot.sound","propext"]
PINS=[
 ("packet",49073375448,16658399141,152703,"ed482436203d2a286089cf9414fb8e0a9a1fbb47ef4681fd2f3c9c43011f7608","8c2f76164670cd16414856cc5674607233879095",30),
 ("old-kernel",49070127004,16658672839,41661741,"4541e41c7ce8a63dd1241556926e6c8536e02c6b2ecab609baf0f370028b5dff","54b30be08ec1dbd9fea0800b74f8cd3c574b81a6",168),
 ("independent",49079293328,16661244188,20592786,"b2869820c98ea0df1a36d30365d8507f33f10f5eb45476b9e983a1f5089ca053","cef90016db141a1044931a87fa7f39ac91abe865",159),
 ("catalog",49083969331,16663886099,5090156,"c86e8fb6ba15324eb4e774b4724584f9319bb904e6ab65636e97496bf37e2853",BASE,6)]
V08="72b9ba15b07b4a9527de8e767c2cfd4a48976b2466ecd10509f997e2d5f5a6ba"
MECHANISM="899093ca2ba3953122de01f86c7306d811f2b20e72394a017c2299c7f595e76f"
CONSTRUCTION="e8458dddbab2bdf46eeb7faeae6cd131cfd9a858ebf632486986214948fe43c7"
PINS += [
 ("v08-construction",49102333311,16671007405,319133,"a2456347a2a77e550ff7b5984b562773e8d6dc122154bdee63c57109ace67b7b","1608017164336aa0db2b0275d3282d2f5cfb16c4",37),
 ("v08-mechanism",49103164057,16671638401,327477,"7121e22144215f3f4a9af9c9c2ea0e492afc08f0f615f142a2907f0b987d7368","c33d4a9cafc796e9e0fc04418e2bea72a31642e7",42)]
PINS += [
 ("v680-kernel-independent",49098492724,16670613652,37799492,"0ecd2dc03d9d9c409afef684953bc49389ceba3339eac40c2457f4d764020b32","6985655c3a02de056445733e2d3c4a826b1dde5b",170),
 ("r1-failure",49106739604,16673450954,799939,"dc3a566ad3fc231715132444717425b5503fc4746e4ee0fb135e129c41e395bd","dcfaa31eca462d19aac8c5d2502549a5cfdf151e",42)]
EXTRA=[
 ("formal/Kuu/Strict.lean","3de6a7b3e95bc657e9b46275b97df77c0f12c59d","Kuu",["one_assoc","two_interchange","two_horizontal_assoc"]),
 ("formal/Kuu/F112/PolygonNativeF55P87ClosedHorizontalCategory.lean","6ab499ee7d253a55f68c0a8afd400668423f3088","Kuu.F112.Physical",["nativeF55P87_interchange_shadow"]),
 ("formal/Kuu/F112/PolygonNativeF55P94UnitFourQuotientHorizontalCategory.lean","a8ef0ec8201e1f4fb12254963c96de28489fbc0d","Kuu.F112.Physical",["nativeF55P94_interchange","nativeF55P94Horizontal_id","northHexagonNativeF55P94_horizontal_id_and_old_no_go"]),
 ("formal/Kuu/F112/PolygonNativeF55ThreeCategory.lean","89e4d471e30a57f2ce459c08bb6605988ddf764b","Kuu.F112.Physical",["nativeF55Three_horizontal_vertical_interchange"])]
EXTRA += [
 ("formal/Kuu/F112/PolygonNativeF55P90AssociatorSourceBoundary.lean","4731484bff7ff03916bd5d89b7802f6019485195","Kuu.F112.Physical",["nativeF54P90_assoc_cast_source_ne"]),
 ("formal/Kuu/F112/PolygonNativeF55P90TripleRouteNaturalityBoundary.lean","2602ee7c928f7bacda7ebc12e64a1759c1004c61","Kuu.F112.Physical",["nativeF54P90AssocNaturality_routes_ne"]),
 ("formal/Kuu/F112/PolygonNativeF55P91FullWitnessRouteQuotient.lean","714a12259bc0db677e8808285cc5ec04c46cba74","Kuu.F112.Physical",["nativeF55P91FullWitnessRouteClass_eq_iff","nativeF55P91FullWitnessRoute_rotationCount_noDescent"]),
 ("formal/Kuu/F112/PolygonNativeF55P91HorizontalRouteCongruence.lean","02f1c03a426ec461857171fa1020491906cd20cc","Kuu.F112.Physical",["nativeF55P91TripleClass_eq_iff_original_filler"]),
 ("formal/Kuu/F112/PolygonNativeF55P92OriginalUnitNaturalityNoGo.lean","2a339e216891620cda270580ab5be428431f5b9b","Kuu.F112.Physical",["nativeF55P92_original_unit_naturality_no_filler"]),
 ("formal/Kuu/F112/PolygonNativeF55P92ExplicitAssocNaturalityPresentation.lean","c6594a6314b010524dcb955841846dadd24f4ae3","Kuu.F112.Physical",["nativeF55P92_unit_old_no_filler_but_new_certificate"]),
 ("formal/Kuu/F112/PolygonNativeF55P93AssocQuotientHorizontalCoherence.lean","b0a73d9ba9f4bb4cfc0ebaea610b9f3488fc63a0","Kuu.F112.Physical",["nativeF55P93TripleClass_assocNaturality"]),
 ("formal/Kuu/F112/PolygonNativeF55P93OriginalToAssocNonfaithfulness.lean","600832300d725f790bcdf6b77b2ab45b6adfda34","Kuu.F112.Physical",["nativeF55P93OriginalToAssocClass_not_injective","nativeF55P93OriginalWords_cannot_descend"]),
 ("formal/Kuu/F112/PolygonNativeF55P93AssocFourCellCoherence.lean","7b86558938d42c2984ae3673b6a75268ba94bb60","Kuu.F112.Physical",["nativeF55P93AssocFourClass_eq_iff"]),
 ("formal/Kuu/F112/PolygonNativeF55P94CPentagonPastingBoundary.lean","f8718ef1e14e2eb268fda1d0810028c2541ed875","Kuu.F112.Physical",["nativeF55P94CPentagonPasting_class_eq"]),
 ("formal/Kuu/F112/PolygonNativeC60AQFullPentagonPhysicalNativeGK5CFOriginalPhiTypedPentagonComparison.lean","15e2b1026df6ba6ba7e4e7cac63989c4b9190101","Kuu.F112.Physical",["nativeGK5CFPentagonHigherComparison_iff","nativeGK5CFNoNumericalPentagonToSourceSeam"])
]
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v681-kernel-reobserve"
H=T/"qi-v681-fixed-helpers"
P="qi-v679-candidate-independent-r2/"
OP="qi-v679-kernel-reobserve/"
sys.path.insert(0,str(H))
from qi_v657_r4_codeai_sandbox import snapshot,module_path,run,structured,normalized

def need(ok,why):
    if not ok: raise ValueError("HOLD: "+why)
def sha(b): return hashlib.sha256(b).hexdigest()
def jd(o): return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p): return json.loads(p.read_text(encoding="utf-8"))
def save(n,obj):
    with (E/n).open("x",encoding="utf-8") as f:
        json.dump(obj,f,sort_keys=True,ensure_ascii=False,separators=(",",":"));f.write("\n")
def write(p,b):
    p.parent.mkdir(parents=True,exist_ok=True)
    with p.open("xb") as f:f.write(b)
def archive(stack,pin):
    label,rid,aid,size,dg,head,count=pin
    r=read(E/(label+"-run.json"));a=read(E/(label+"-artifact.json"))
    need(r["id"]==rid and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]==("failure" if label=="r1-failure" else "success"),"run "+label)
    need(a["id"]==aid and a["size_in_bytes"]==size and a["digest"]=="sha256:"+dg and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==head and not a["expired"],"artifact "+label)
    p=T/("qi-v681-kernel-"+label+".zip")
    with p.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and h==dg,"actual archive "+label)
    z=stack.enter_context(zipfile.ZipFile(p))
    need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"archive CRC "+label)
    save(label+"-byte-audit.json",dict(id=aid,sha256=h,size=size,crc_count=count))
    return z

def main():
    root=Path(sys.argv[1]).resolve()
    git=lambda *a:subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
    need(git("rev-parse","HEAD")==BASE and git("rev-parse","HEAD^{tree}")==TREE and not git("status","--porcelain","--untracked-files=no"),"canonical root")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"main drift")
    need(git("diff","--name-status","e36c1ecb07fea51107cb4eeb7d1476aa445cc47f",BASE)=="A\t"+LEAF,"one exact additive leaf")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from scripts.codeai_prior_proof_kernel_recall_v0_4 import suffix,read_direct,canonical_direct_options
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,EXPECTED_SERVER_VERSION,DISABLED_DURING_PROBE,call_tool,server_version,tool_map
    with ExitStack() as stack:
        z={pin[0]:archive(stack,pin) for pin in PINS}
        historic=z["v680-kernel-independent"]
        failed=z["r1-failure"]
        hp="qi-v680-kernel-reobserve/"
        fp="qi-v681-kernel-reobserve/"
        failure=json.loads(failed.read(fp+"failure.json"))
        need(failure=={"candidate_generated":False,"obstruction":"ValueError('HOLD: old raw kernel drift KUOS.Architecture.QiC60SharedEdgeV677.selectedV677BifunctorSeparated')","research_admission_granted":False,"status":"HOLD"},"historical R1 refusal")
        a=historic.read(hp+"direct-0.log")
        b=failed.read(fp+"direct-0.log")
        need(sha(a)=="4005dbe1e0b8a34d6d7454c29fc3dab1e81ebe53acda54aa8d236586b1a84d6b" and sha(b)=="66000ad77e433c987009b52e61cfa3e81fcf515ea364a664c327a8fff7040e94" and a!=b,"historical raw log mismatch")
        need(historic.read(hp+"LocalRecall_0.lean")==failed.read(fp+"LocalRecall_0.lean"),"identical historical scratch bytes")
        badpath=b"qi-v681-native-three-boundary-reobserve-r1"
        oldpath=b"qi-v678-kernel-reobserve-r1"
        # This is an explanatory diagnosis of the old FAILURE only.
        # The new run must match the untouched old raw hashes directly.
        need(b.count(badpath)==22 and b.replace(badpath,oldpath)==a,"historical path-only diagnostic")
        save("r1-failure-reassessment.json",dict(failure=failure,raw_old_log_sha256=sha(a),raw_failed_log_sha256=sha(b),same_source_bytes=True,hygiene_path_occurrences=22,diagnostic_only=True,raw_hash_normalization_for_acceptance=False))
        del a,b
        pc=z["v08-construction"]; mi=z["v08-mechanism"]
        pp="qi-v680-packet-v08/"
        packet=json.loads(pc.read("current-kernel-packet-v0_8-r1.json"))
        mr=json.loads(mi.read("qi-v680-packet-v08-independent/mechanism-independent-receipt.json"))
        cr=json.loads(pc.read("packet-construction-receipt.json"))
        need(jd(packet)==V08 and packet["source_head"]==BASE and packet["source_tree"]==TREE and packet["catalog_digest"]==CAT and len(packet["observations"])==38,"v0.8 fixed current packet")
        need(mr["receipt_digest"]==MECHANISM==jd({k:v for k,v in mr.items() if k!="receipt_digest"}) and mr["status"]=="QI_V680_V08_CONSTRUCTION_MECHANISM_INDEPENDENT_GREEN" and mr["packet_gate_independent_ci"] and mr["packet_digest"]==V08 and mr["source_head"]==BASE and mr["source_tree"]==TREE and mr["catalog_digest"]==CAT and mr["selected_count"]==38 and mr["construction_runner"]!=mr["replay_runner"],"v0.8 independent mechanism")
        need(cr["receipt_digest"]==CONSTRUCTION==mr["original_construction_receipt_digest"]==jd({k:v for k,v in cr.items() if k!="receipt_digest"}),"v0.8 original construction")
        need(len(mr["exact_output_sha256"])==mr["exact_output_count"]==26 and all(sha(pc.read(n))==h==sha(mi.read(pp+n)) for n,h in mr["exact_output_sha256"].items()),"v0.8 exact replay members")
        need(pc.read("current-kernel-packet-v0_8-r1.json")==mi.read(pp+"current-kernel-packet-v0_8-r1.json"),"same v0.8 packet bytes")
        need(all(not mr[k] for k in ("mathematical_review_complete","candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified")),"no parent authority")
        prior38={x["name"]:x for x in packet["observations"]}
        need(len(prior38)==38,"v0.8 name uniqueness")
        save("v08-parent-audit.json",dict(packet_digest=V08,mechanism_receipt_digest=MECHANISM,construction_receipt_digest=CONSTRUCTION,exact_members=26,prior_count=38,distinct_runner=True))
        old=json.loads(z["packet"].read("current-kernel-packet-v0_7-r1.json"))
        need(jd(old)==OLD_PACKET and len(old["observations"])==29 and old["source_head"]=="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f","old packet exact")
        prior={r["name"]:r for r in old["observations"]}
        oz=z["old-kernel"]; comp=json.loads(oz.read(OP+"independent-audit/independent-comparison.json"))
        need(comp["receipt_digest"]==old["independent_comparison_digest"]=="3bb1dbd4df7c98fe7479ec5cec196c333de27b064d7e18e8fc681cc2d83c87e8" and jd({k:v for k,v in comp.items() if k!="receipt_digest"})==comp["receipt_digest"] and comp["independent_ci"],"old independent receipt")
        oldsel=json.loads(oz.read(OP+"selection.json"))
        grouporder=json.loads(oz.read(OP+"historical-group-order.json"))
        ordered_paths=grouporder["old_paths"]+[grouporder["new_path"]]
        need(len(oldsel)==29 and set(prior)=={s["name"] for s in oldsel} and len(ordered_paths)==5,"previous exact inventory")
        ind=z["independent"]; ib=ind.read(P+"independent.json"); cert=json.loads(ib)
        need(sha(ib)=="66ec38faf596b8bc15d5dc1f94fd9bede5822b0651d96af90c9e56a7303276ce" and cert["independent_ci"] and all(cert["independent_checks"].values()) and len(cert["independent_checks"])==14,"certified v679")
        raw=ind.read(P+"inputs-before.json")
        need(sha(raw)==INPUT_SHA and raw==ind.read(P+"inputs-after-direct.json")==ind.read(P+"inputs-after-mcp.json"),"fixed inputs")
        want=json.loads(raw)
        need({k:len(v) for k,v in want.items()}==dict(local=1025,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"input inventory")
        source=(root/LEAF).read_bytes()
        need(source==ind.read(P+"candidate-source.lean") and sha(source)==SOURCE_SHA and git_blob(source)==SOURCE_BLOB and sha(ind.read(P+"import.olean"))==IMPORT_SHA and MOD not in want["local"],"exact leaf bytes")
        want["local"][MOD]={"source":SOURCE_SHA,"olean":IMPORT_SHA}
        before,delta=snapshot(root,want)
        save("inputs-before-recovery.json",before);save("differences-before-recovery.json",delta)
        need(all(d["group"]=="local" and d["expected"]["source"]==d["actual"]["source"] and d["actual"]["olean"] is None for d in delta),"only absent compiled inputs")
        restored={}
        for d in delta:
            m=d["key"];member=P+"import.olean" if m==MOD else P+"dependency-capsule/"+str(module_path(m))
            need(member in ind.namelist(),"missing capsule "+m)
            b=ind.read(member);need(sha(b)==want["local"][m]["olean"],"capsule bytes "+m)
            target=root/".lake/build/lib/lean"/module_path(m)
            need(not target.exists() and not target.is_symlink(),"no overwrite "+m)
            write(target,b);restored[m]={"member":member,"sha256":sha(b),"bytes":len(b)}
        current,delta=snapshot(root,want)
        need(current==want and not delta,"fixed restored inputs")
        save("dependency-recovery.json",dict(restored=restored,overwrites=0,rebuilds_invoked=0))
        save("inputs-before.json",current)
        cz=z["catalog"]; obs=json.loads(cz.read("observation.json"))
        cat=build_catalog(root,obs)
        need(cat["catalog_digest"]==CAT and cat==json.loads(gzip.decompress(cz.read("catalog.json.gz"))),"exact current catalog replay")
        save("observation.json",obs)
        selection=[]; keys=("name","path","module","blob","expected_direct_refs","historical")
        for s in oldsel:
            need(all(s[k]==prior[s["name"]][k] for k in keys),"old selection unchanged")
            selection.append({k:s[k] for k in keys})
        selection.append(dict(name=NAME,path=LEAF,module=MOD,blob=SOURCE_BLOB,expected_direct_refs=[],historical=False))
        ordered_paths.append(LEAF)
        for path,blob,ns,names in EXTRA:
            ordered_paths.append(path)
            for n in names:selection.append(dict(name=ns+"."+n,path=path,module=path.removeprefix("formal/").removesuffix(".lean").replace("/","."),blob=blob,expected_direct_refs=[],historical=False))
        need(len(selection)==52 and len({s["name"] for s in selection})==52 and len(set(ordered_paths))==21 and {s["name"] for s in selection[:38]}==set(prior38),"52 selected theorem inventory")
        def additional_module_inputs():
            result={}
            for entry in selection[38:]:
                m=entry["module"]
                source=root/entry["path"]; compiled=root/".lake/build/lib/lean"/module_path(m)
                need(source.is_file() and compiled.is_file(),"missing additional module source or olean "+m)
                result[m]={"source":sha(source.read_bytes()),"olean":sha(compiled.read_bytes())}
            need(len(result)==11,"additional source module inventory")
            return result
        additional_before=additional_module_inputs()
        save("additional-module-inputs-before.json",additional_before)
        files={f["path"]:f for f in cat["files"]}
        for s in selection:
            short=s["name"].rsplit(".",1)[-1]
            f=files[s["path"]];q=search_catalog(cat,short,terms=[short],limit=500)
            hits=[h for h in q["hits"] if h["path"]==s["path"] and h["kind"]=="theorem" and h["name_lexical"]==short]
            need(f["blob"]==s["blob"] and f["module_path_lexical"]==s["module"] and q["status"]=="REVIEW_REQUIRED" and len(hits)==1,"current exact recall "+short)
            h=hits[0];s.update(line=h["line"],lexical_id=h["id"],signature_preview_digest=h["signature_digest"],lexical_receipt_digest=q["receipt_digest"])
        save("selection.json",selection)
        for i,terms in enumerate([["strict","three"],["horizontal","interchange"],["globular","boundary"],["associativity","unit"],["hyperdescent"],["C60","incidence"]]):
            q=search_catalog(cat," ".join(terms),terms=terms,limit=500)
            save("subject-recall-"+str(i)+".json",q)
        opts=canonical_direct_options((root/"lakefile.toml").read_bytes())
        save("canonical-direct-options.json",{"argv":opts})
        groups=collections.defaultdict(list)
        for s in selection:groups[s["path"]].append(s)
        ordered=[(p,groups[p]) for p in ordered_paths]
        scratch=root/"artifacts"/"qi-v678-kernel-reobserve-r1"
        scratch.mkdir(parents=True,exist_ok=False)
        rows=[]
        for i,(path,ss) in enumerate(ordered):
            original=(root/path).read_bytes()
            need(git_blob(original)==ss[0]["blob"],"source changed "+path)
            appended=original+suffix([s["name"] for s in ss]).encode()
            if i<5:need(appended==oz.read(OP+f"LocalRecall_{i}.lean"),"old hygiene bytes "+path)
            if i<10:need(appended==historic.read(hp+f"LocalRecall_{i}.lean"),"v0.8 exact source-local probe bytes")
            target=scratch/f"LocalRecall_{i}.lean";write(target,appended);write(E/target.name,appended)
            log=E/f"direct-{i}.log"
            rc,txt,seconds=run(root,["lake","env","lean",*opts,str(target.relative_to(root))],log)
            need(rc==0,"direct Lean "+path)
            with log.open("rb") as stream:log_sha=hashlib.file_digest(stream,"sha256").hexdigest()
            if i<10:
                with historic.open(hp+f"direct-{i}.log") as stream:parent_log_sha=hashlib.file_digest(stream,"sha256").hexdigest()
                need(log_sha==parent_log_sha,"v0.8 exact raw log "+path)
            rr=read_direct(txt,ss);del txt
            for row in rr:
                n=row["name"]
                row.update(original_source_sha256=sha(original),scratch_source_sha256=sha(appended),compiler_log_sha256=log_sha)
                row.pop("type_expr_repr")
                if n in prior:
                    ks=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
                    need(all(row[k]==prior[n][k] for k in ks),"old raw kernel drift "+n)
                elif n==NAME:need(row["axioms"]==AX==cert["direct"]["axioms"][NAME.rsplit(".",1)[-1]],"new leaf axiom equality")
                if n in prior38:
                    ks=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256","scratch_source_sha256","compiler_log_sha256")
                    need(all(row[k]==prior38[n][k] for k in ks),"v0.8 raw kernel drift "+n)
            need((root/path).read_bytes()==original,"source mutation")
            rows.extend(rr);save(f"direct-group-{i}.json",rr)
            print("QI_V681_DIRECT",path,len(rr),seconds,flush=True)
        rows.sort(key=lambda x:x["name"]);save("direct-observations-compact.json",rows)
        by={r["name"]:r for r in rows};need(len(by)==52 and set(prior38)<=set(by),"direct 52")
        launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
        need(EXPECTED_SERVER_VERSION=="0.30.0","MCP pin");server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        mrows=[]
        try:
            init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v681-kernel-reobserve","version":"1"}})
            save("mcp-init.json",init);need(init["result"]["serverInfo"]["version"]=="0.30.0","real MCP version")
            client.notify("notifications/initialized")
            need({"lean_diagnostic_messages","lean_hover_info","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP tools")
            for i,(path,ss) in enumerate(ordered):
                names=[s["name"] for s in ss]
                probe="import "+ss[0]["module"]+"\n\n"+"\n".join("#check @"+n for n in names)+"\n"
                if i<5:need(probe.encode()==oz.read(OP+f"ImportedRecall_{i}.lean"),"old imported probe bytes")
                if i<10:need(probe.encode()==historic.read(hp+f"ImportedRecall_{i}.lean"),"v0.8 exact imported probe bytes")
                target=scratch/f"ImportedRecall_{i}.lean";write(target,probe.encode());write(E/target.name,probe.encode());rel=str(target.relative_to(root))
                raw=call_tool(client,"lean_diagnostic_messages",{"file_path":rel,"timeout_s":2400});save(f"mcp-diagnostics-{i}.json",raw);d=structured(raw)
                need(d["success"] and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in d["items"]),"real MCP diagnostics "+path)
                for j,n in enumerate(names):
                    col=len("#check @")+len(n)-len(n.rsplit(".",1)[-1])+1
                    hr=call_tool(client,"lean_hover_info",{"file_path":rel,"line":3+j,"column":col})
                    vr=call_tool(client,"lean_verify",{"file_path":rel,"theorem_name":n,"scan_source":False})
                    save(f"mcp-hover-{i}-{j}.json",hr);save(f"mcp-verify-{i}-{j}.json",vr)
                    h,v=structured(hr),structured(vr)
                    need(isinstance(h["info"],str) and n.rsplit(".",1)[-1] in h["info"] and all(x["severity"] not in ("error","warning") for x in h["diagnostics"]) and normalized(v["axioms"])==by[n]["axioms"] and v["warnings"]==[],"MCP "+n)
                    mrows.append(dict(name=n,axioms=by[n]["axioms"],source_blob=by[n]["blob"],type_expr_sha256_from_direct=by[n]["type_expr_sha256"],hover_type_and_docs=h["info"]))
                print("QI_V681_REAL_MCP",path,len(names),flush=True)
        finally:client.close()
        mrows.sort(key=lambda x:x["name"]);need(len(mrows)==52 and {r["name"] for r in mrows}==set(by),"MCP 52");save("mcp-observations.json",mrows)
        after,delta=snapshot(root,want)
        need(after==current and not delta and not git("diff","--name-only","HEAD") and build_catalog(root,obs)["catalog_digest"]==CAT,"fixed input and catalog stability")
        save("inputs-after.json",after)
        additional_after=additional_module_inputs()
        need(additional_after==additional_before,"additional module inputs unchanged")
        save("additional-module-inputs-after.json",additional_after)
        receipt=dict(status="QI_V681_R2_NATIVE_BOUNDARY_REOBSERVATION_SANDBOX_GREEN",source_head=BASE,source_tree=TREE,catalog_digest=CAT,predecessor_packet_digest=OLD_PACKET,old_observations_reobserved=29,new_v679_leaf=1,three_category_prerequisites=8,prior_v08_packet_digest=V08,prior_v08_mechanism_receipt=MECHANISM,prior_v08_observations_reobserved=38,additional_native_boundary_observations=14,additional_source_modules=11,selected_count=52,direct_count=52,real_mcp_count=52,direct_compact_digest=jd(rows),mcp_digest=jd(mrows),r1_failure_reassessed=True,historical_probe_path_restored=True,prior_v08_raw_logs_equal=10,raw_old_type_hashes_equal=True,historical_scratch_bytes_equal=True,normalized_hashes_used=False,input_stable=True,full_transitive_proof_dependencies_verified=False,independent_ci=False,mathematical_review_complete=False,candidate_generated=False,research_admission_granted=False,proof_authority=False,novelty_certified=False,execution_authority=False,merge_authority=False)
        receipt["receipt_digest"]=jd(receipt);save("kernel-reobservation-receipt.json",receipt);print("QI_V681",json.dumps(receipt,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main()
    except Exception as exc:
        save("failure.json",dict(status="HOLD",obstruction=repr(exc),candidate_generated=False,research_admission_granted=False))
        raise
