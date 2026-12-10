#!/usr/bin/env python3
"""Expanded physical face-boundary elimination candidate. Reuse the independently certified
v6.57 input capsule and exact earlier cache before advancing one additive
canonical commit. Replay R1/R2/R3 and all archived R4/independent evidence.
Fresh full actual MCP precedes direct Lean and Lake."""
import argparse,hashlib,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v658-fixed-helpers"))
import qi_v657_r4_codeai_sandbox as hist
hist.CUR=CUR
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,parent,graph,replay_r1,replay_r2,replay_r3,recover_capsule,digest,write,AX,VALID
BASE="47e7d862ac54bbb949f5ddecab601f12d225f811"
TREE="3f2f18ba5ba8742b3a196b0196e3bc324fc82d00"
V658_BASE="7acb31fa1650a4680fe42c45e1a6c9ac3c3f9365"
V658_TREE="c503e8fd2bb9426b378784bdb19d97fc226272b0"
P659MOD="KUOS.Architecture.QiC60SiteAnchorHolonomyV6_59"
P659NS="KUOS.Architecture.QiC60SharedEdgeV659."
P659HEAD="67c0b59fa33a6192ad58b3c1ef9c601527807eb4"
P659RUN=48463875857
P659JOB=148870804589
P659ART=16363685908
P659SIZE=184070670
P659DIG="a24966203f38452e1c09a08d3f9d88d066bdd3d4ef209cb072b01661aa10d459"
P659BLOB="67df2dff55e913b864428cb1864446793ce2a25a"
P659SHA="0b2b595dde8404d422a97884802a72c74f17c8063d59873d2780129101fa3842"
P659OLEAN="79471f0be41fb8e709694d1cc76962e30f2007897e265b96d42269af62e3e54d"
P659_R2_SHA="a220437a18211c2216ebb98ff053b78ac05f5086aea5ae1db914d75803445fc3"
P659_R1_SHA="c339f350f4baa6a4504679c0cf76e5d05cbfc93b0d569422ed0d8a14a887eff0"
PRE_BASE="c3a2fd386d4ceb1d614c46396fcfc71c27dc3a42"
PRE_TREE="f7b8e374af3bb4eee935f8d2a18de0119847b0c9"
P658MOD="KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58"
P658NS="KUOS.Architecture.QiC60SharedEdgeV658."
P658HEAD="c7cbb5a53ab6fea340af34150d77b182a1e93d4c"
P658RUN=48430555108
P658JOB=148755700770
P658ART=16346139811
P658SIZE=23137642
P658DIG="825ebd26bf21efdb159a543c32abc68bb4f924c3f86d0ff696fcba16ff390458"
P658BLOB="f82c225d091b1fe2e4be8693c3dc0062276ca6da"
P658SHA="bde19ca6f100484f7f9d974dc090c372ced985e8c819a94b82c26a0368340f12"
P658OLEAN="9691cd2485d33835cc863c2b9085692784577952a8787cc1cbbbd8845fb9d276"
P658SB_SHA="e727c99245282981bdfef0a6229cd6eafa536975114a512312f6b4a2247c08c7"
OLD="edea829d41f3f0c5de42b4c206bf4b7ca2504820"
OLD_TREE="261dfea205aefca7882f4c885fe0593825fd9813"
BASE661="8f69f68e8b6169bb8fbcc3ab30032c33b1d37e40"
TREE661="b93f469927946fe713a3dd4ecad61bc6510940f4"
P660MOD="KUOS.Architecture.QiC60RootedTreeHolonomyV6_60"
P660NS="KUOS.Architecture.QiC60SharedEdgeV660."
P660HEAD="fc3c544fd1094ad10562fa8553d772154d93861c"
P660RUN=48472734922
P660JOB=148900724387
P660ART=16367236748
P660SIZE=187734225
P660DIG="c0849dc1b0d8eda63850aaef7a7d6e92d2581ed2cb46f81e97ea6a6f76bf5373"
P660BLOB="2f093b55bbfdcc4130ffdac1cb5a9b8ac81dd852"
P660SHA="1af189bd47036134d26c4cdd607f6b9146e2da4e7855cd323b5243379fdcf426"
P660OLEAN="a976ea66d22b222ef7635e240153c314ea86f15da7a037b7990098a612ec96c0"
BASE662="dc70e05a3fd7925afe9d71afc6f92c122ff9a037"
TREE662="9ca17820474175742fc5980e013d4a9ba323a334"
P661MOD="KUOS.Architecture.QiC60PhysicalFaceHolonomyV6_61"
P661NS="KUOS.Architecture.QiC60SharedEdgeV661."
P661HEAD="7194db4e68096a007c135b79988093cd1fed94e8"
P661RUN=48484995209
P661JOB=148941560592
P661ART=16372207961
P661SIZE=191294944
P661DIG="b178919a5eeb9093f7e671588cc9cf2ebee7fa04daf27cee86d240d4a5b876ed"
P661BLOB="44a03ff075658b68da1988a57459cb8553f698b0"
P661SHA="0eaa2a6a6ae02488659cf1d5e37454045c8e731f49f20c2ed1f49ff99f031720"
P661OLEAN="83ea4b99ab07329a23cb7e78549a48a643d7fd89427bc896bda5f067a202726b"
SOURCE=Path("formal/KUOS/Architecture/QiC60ExpandedFaceBoundaryV6_62.lean")
MOD="KUOS.Architecture.QiC60ExpandedFaceBoundaryV6_62"
NS="KUOS.Architecture.QiC60SharedEdgeV662."
PMOD="KUOS.Architecture.QiC60NativeRootedPathCoherenceV6_57"
PNS="KUOS.Architecture.QiC60SharedEdgeV657."
PBLOB="9cfd1572dc7c162d57e1aef26f822d948b9852f0"
PSHA="ca32c9d8d8ee4053fd3bdf58fda37b4ed9767e0d69453de636fa1ac8477a1d6d"
POLEAN="ee887da45cb3ca57c8130a486ef904f0230e026ea09b2d40089216b07dc69127"
PHEAD="39e8421723a00d2bc44b0e269a696b2c864e5e5f"
PRUN=48396754132
PJOB=148635137776
PART=16332936988
PSIZE=5812440
PDIGEST="35720458a8be5d02cf3fb0a1af73c8402d3306212f51ebed72a51643dec10272"
ALLOWED={str(SOURCE),"scripts/qi_v662_r1_sandbox.py",".github/workflows/qi-v662-r1-sandbox.yml"}

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance|inductive) ([sS]electedV662\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==38 and sum(d["kind"]=="theorem" for d in ds)==17 and names==re.findall(r"(?m)^#print axioms ([sS]electedV662\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[P661MOD],"INVENTORY")
    return ds

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV662\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v662-R1-sandbox","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":2400}})
            save(out/"mcp-full.json",raw)
            d=structured(raw)
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            items=d["items"]
            axioms,issues=audit("\n".join(x["message"] for x in items),NS,names)
            need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_INCOMPLETE")
            need(all(any(n in x["message"] and x["line"]==prints[n] for x in items) for n in names),"MCP_UNOBSERVED")
            need(d["success"] is True and good(issues) and all(x["severity"] not in ("error","warning") for x in items),"MCP_DIAGNOSTICS_OR_AXIOMS")
        except Exception as e: errors.append(["full",str(e)])
        for i,n in enumerate(thms):
            try:
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(SOURCE),"theorem_name":NS+n,"scan_source":False}})
                save(out/f"mcp-theorem-{i:02d}.json",raw)
                d=structured(raw)
                v=normalized(d["axioms"])
                need(d["warnings"]==[] and n in axioms and v==axioms[n] and set(v)<=AX,"MCP_INDIVIDUAL")
                per[n]=v
            except Exception as e: errors.append([n,str(e)])
    except Exception as e: errors.append(["client",str(e)])
    finally:
        if client:
            try: client.close()
            except Exception as e: errors.append(["close",str(e)])
    obs=[]
    for i,d in enumerate(ds):
        n=d["name"]; end=ds[i+1]["line"]-1 if i+1<len(ds) else min(prints.values())-1
        diag=[x for x in items if d["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        seen=any(n in x["message"] and x["line"]==prints[n] for x in items)
        obs.append(dict(d,end_line=end,print_line=prints[n],print_observed=seen,local_diagnostics=diag,
                        state="standard_axioms_observed" if seen and n in axioms and set(axioms[n])<=AX and not diag else
                        ("diagnostic_observed" if diag else ("blocked_observed" if seen else "unobserved")),
                        individual=per.get(n)))
    save(out/"declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names) and set(per)==set(thms),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp.json",result)
    print("QI_V662_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result

def archived_parent(out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v657-parent.zip"
    need(p.stat().st_size==PSIZE and sha(p)==PDIGEST,"PARENT_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==79 and z.testzip() is None,"PARENT_CRC")
        hashes={n:digest(z.read(n)) for n in members};pref="qi-v657/"
        def q(n):return json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(hashes[pref+"independent.json"]=="14aa3edd5681008bf5ea4a4822273e0f6209511238109178558e8beed6d9d61f" and cert["status"]=="QI_V657_R4_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==PRUN and cert["base"]==OLD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and not cert["merge_authority"] and not cert["candidate_regenerated"],"PARENT_CERT")
        rb=q("runner-binding.json")
        need(rb==cert["runner"]==cert["independent_checks"]["runner"] and rb["old_runner_id"]==1000447435 and rb["runner_id"]==1000447441 and rb["old_runner_id"]!=rb["runner_id"],"PARENT_RUNNER")
        need(hashes[pref+"candidate-source.lean"]==PSHA and hashes[pref+"import.olean"]==POLEAN and hashes[pref+"original-source.lean"]==hist.R1_SOURCE,"PARENT_SOURCE_OLEAN")
        inp=q("inputs-before.json")
        need(inp==q("inputs-after-mcp.json")==q("inputs-after-direct.json")==q("post-capsule-inputs.json") and len(inp["local"])==1003 and len(inp["external"])==121 and cert["input_stable"],"PARENT_STABLE")
        for k,expected in ((1,hist.R1_DIGEST),(2,hist.R2_DIGEST),(3,hist.R3_DIGEST),(4,"a59a234185bc060317891e384573426d08d99a8cc7c08a74346faaca00b8e638")):
            name=f"v657-r{k}.zip";data=z.read(name);rec=q(f"r{k}-archive-audit.json")
            need(hashes[name]==expected and data==(t/name).read_bytes(),"PARENT_NESTED:"+name)
            with zipfile.ZipFile(io.BytesIO(data)) as nz:
                need(nz.testzip() is None and rec["member_sha256"]=={m:digest(nz.read(m)) for m in nz.namelist()},"PARENT_NESTED_MEMBERS:"+name)
        with zipfile.ZipFile(t/"v657-r4.zip") as sb:
            need(z.read(pref+"candidate-source.lean")==sb.read(pref+"candidate-source.lean") and z.read(pref+"candidate.olean")==sb.read(pref+"candidate.olean") and z.read(pref+"import.olean")==sb.read(pref+"import.olean"),"PARENT_EXACT_SANDBOX_BYTES")
            for fn in ("mcp-full.json","mcp-theorem-00.json","mcp-theorem-01.json","mcp-theorem-02.json"):
                need(structured(q(fn))==structured(json.loads(sb.read(pref+fn))),"PARENT_STRUCTURED:"+fn)
        save(out/"v657-independent-archive-audit.json",dict(head=PHEAD,run=PRUN,job=PJOB,artifact=PART,sha256=PDIGEST,member_sha256=hashes,runner=rb,structured_count=4,source_sha256=PSHA,import_olean_sha256=POLEAN))
        return z.read(pref+"original-source.lean"),inp,z.read(pref+"import.olean")


def archived_v658(out):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v658-parent.zip"; sb=t/"v658-r1.zip"
    need(p.stat().st_size==P658SIZE and sha(p)==P658DIG and sb.stat().st_size==11566359 and sha(sb)==P658SB_SHA,"V658_ARCHIVE_BYTES")
    with zipfile.ZipFile(p) as z, zipfile.ZipFile(sb) as old:
        members=z.namelist(); oldmembers=old.namelist(); pref="qi-v658/"
        need(len(members)==len(set(members))==93 and z.testzip() is None and len(oldmembers)==len(set(oldmembers))==84 and old.testzip() is None,"V658_ARCHIVE_CRC")
        def q(n):return json.loads(z.read(pref+n))
        def o(n):return json.loads(old.read(pref+n))
        cert=q("independent.json"); prev=o("sandbox.json"); bind=q("binding.json")
        need(digest(z.read(pref+"independent.json"))=="2d832ab4a71bc6c3b594542e02a8803b8f7ade067bf47be0bab883df64e35d16" and cert["status"]=="QI_V658_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==P658HEAD and cert["run"]==P658RUN and cert["base"]==PRE_BASE and cert["source_blob"]==P658BLOB and cert["source_sha256"]==P658SHA and cert["independent_ci"] and not cert["merge_authority"] and not cert["candidate_regenerated"] and bind["tree"]=="0e2bc7577360a4a7cfbc4dfa8c68914704f09836","V658_INDEPENDENT_CERT")
        need(digest(old.read(pref+"sandbox.json"))=="30c79f904d1fcb4ee97a7cbe433d4f8399455f6e0edd7c596e1bd3026346d70d" and prev["status"]=="QI_V658_R1_SANDBOX_GREEN" and prev["head"]=="d8f58d30696330afc42703045c0f6bae45b862be" and prev["run"]==48426028737 and not prev["independent_ci"] and not prev["merge_authority"],"V658_SANDBOX_CERT")
        rb=q("runner-binding.json")
        need(rb==cert["runner"]==cert["independent_checks"]["runner"] and rb["old_runner_id"]==1000447486 and rb["runner_id"]==1000447490 and rb["old_runner_id"]!=rb["runner_id"] and rb["old_job"]==148739787896 and rb["job"]==P658JOB,"V658_RUNNER")
        hashes={n:digest(z.read(n)) for n in members}
        need(z.read("v658-r1.zip")==sb.read_bytes() and q("v658-r1-archive-audit.json")["member_sha256"]=={n:digest(old.read(n)) for n in oldmembers},"V658_NESTED_SANDBOX")
        for n in ("candidate-source.lean","candidate.olean","import.olean"):
            need(z.read(pref+n)==old.read(pref+n),"V658_EXACT_BYTES:"+n)
        need(hashes[pref+"candidate-source.lean"]==P658SHA and hashes[pref+"import.olean"]==P658OLEAN and hashes[pref+"candidate.olean"]=="e88c97d544f4d9e0d030ecca39e2989cd3ad77c73b4f510053e60376c05d8bb3","V658_SOURCE_OLEAN")
        names=["mcp-full.json"]+[f"mcp-theorem-{i:02d}.json" for i in range(8)]
        need(all(structured(q(n))==structured(o(n)) for n in names),"V658_STRUCTURED_MCP")
        need(cert["mcp"]["axioms"]==prev["mcp"]["axioms"]==cert["direct"]["axioms"]==cert["lake"]["axioms"] and cert["mcp"]["theorems"]==prev["mcp"]["theorems"] and len(cert["mcp"]["axioms"])==19 and len(cert["mcp"]["theorems"])==8 and all(set(v)<=AX for v in cert["mcp"]["axioms"].values()),"V658_AXES")
        inp=q("inputs-before.json")
        need(inp==q("inputs-after-mcp.json")==q("inputs-after-direct.json")==o("inputs-before.json")==o("inputs-after-mcp.json")==o("inputs-after-direct.json") and len(inp["local"])==1004 and len(inp["external"])==121 and cert["input_stable"],"V658_INPUTS")
        nested_count=0
        for n in (x for x in members if x.endswith(".zip")):
            data=z.read(n);need(data==(t/n).read_bytes(),"V658_NESTED_BYTES:"+n)
            with zipfile.ZipFile(io.BytesIO(data)) as nz:
                ns=nz.namelist();need(len(ns)==len(set(ns)) and nz.testzip() is None,"V658_NESTED_CRC:"+n);nested_count+=len(ns)
        need(nested_count==334,"V658_NESTED_COVERAGE")
        save(out/"v658-independent-archive-audit.json",dict(head=P658HEAD,run=P658RUN,job=P658JOB,artifact=P658ART,sha256=P658DIG,member_sha256=hashes,nested_members=nested_count,runner=rb,structured_count=9,source_sha256=P658SHA,import_olean_sha256=P658OLEAN))
        return inp,z.read(pref+"import.olean"),cert


def archived_v659(out):
    t=Path(os.environ["RUNNER_TEMP"])
    p=t/"v659-parent.zip"; p2=t/"v659-r2.zip"; p1=t/"v659-r1.zip"
    need(p.stat().st_size==P659SIZE and sha(p)==P659DIG and p2.stat().st_size==92029601 and sha(p2)==P659_R2_SHA and p1.stat().st_size==45781707 and sha(p1)==P659_R1_SHA,"V659_ARCHIVE_BYTES")
    with zipfile.ZipFile(p) as z, zipfile.ZipFile(p2) as z2, zipfile.ZipFile(p1) as z1:
        for zz,n in ((z,119),(z2,119),(z1,81)):
            names=zz.namelist();need(len(names)==len(set(names))==n and zz.testzip() is None,"V659_CRC")
        pref="qi-v659/"
        def q(zz,n):return json.loads(zz.read(pref+n))
        cert=q(z,"independent.json"); c2=q(z2,"sandbox.json"); c1=q(z1,"sandbox.json")
        bind=q(z,"binding.json")
        hashes={n:digest(z.read(n)) for n in z.namelist()}
        need(hashes[pref+"independent.json"]=="ef6cdf98b5e850f5e18427c87e726e10d57d7a36b6b783a5eddd391ccebfc7f9" and cert["status"]=="QI_V659_R2_INDEPENDENT_LEAN_GREEN" and cert["head"]==P659HEAD and cert["run"]==P659RUN and cert["base"]==V658_BASE and cert["base_tree"]==V658_TREE and cert["source_blob"]==P659BLOB and cert["source_sha256"]==P659SHA and cert["independent_ci"] and not cert["merge_authority"] and not cert["candidate_regenerated"] and not cert["codeai_reexecuted"] and cert["r1_reobserved"] and cert["r2_reobserved"] and cert["historical_X"]=="HOLD" and bind["tree"]=="74b8da7ad9b461138d5f72ee426aa8d8548d782f","V659_CERT")
        need(digest(z2.read(pref+"sandbox.json"))=="028c28ac15e0cf63901ca563538d96b222af9c75a108cbfd5ad93a3367657711" and c2["status"]=="QI_V659_R2_SANDBOX_GREEN" and c2["head"]=="22627d45a789b637814e39b3bedc5e7e9ef82187" and c2["run"]==48450094293 and not c2["independent_ci"] and not c2["merge_authority"] and c2["preserved_r1_axioms"]==20 and c2["codeai_admitted"],"V659_R2_CERT")
        need(digest(z1.read(pref+"sandbox.json"))=="d82f9129c142d293043a669592eb133a4ecab1e1952500c5eaa75e6c546df92d" and c1["status"]=="HOLD" and c1["head"]=="7d6f12d333a61bdd3dbd0cd137b8a7c03f0c4101" and c1["run"]==48441704868 and c1["mcp"]["errors"]==[["full","MCP_DIAGNOSTICS_OR_AXIOMS"]] and not c1["independent_ci"],"V659_R1_FAILURE")
        rb=q(z,"runner-binding.json")
        need(rb==cert["runner"]==cert["independent_checks"]["runner"] and rb["old_runner_id"]==1000447520 and rb["runner_id"]==1000447525 and rb["old_job"]==148823801815 and rb["job"]==P659JOB,"V659_RUNNER")
        need(z.read("v659-r1.zip")==p1.read_bytes() and z.read("v659-r2.zip")==p2.read_bytes() and z2.read("v659-r1.zip")==p1.read_bytes(),"V659_NESTED_R1_R2")
        for name,zz in (("v659-r1",z1),("v659-r2",z2)):
            need(q(z,name+"-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in zz.namelist()},"V659_MEMBER_HASHES:"+name)
        raw=z.read(pref+"candidate-source.lean"); original=z1.read(pref+"candidate-source.lean")
        need(raw==z2.read(pref+"candidate-source.lean")==z2.read(pref+"codeai/remove-extra-closing-paren/candidate-source.lean")==z2.read(pref+"codeai/isolated-remove-extra-closing-paren/formal/"+str(module_path(P659MOD,".lean"))) and digest(raw)==P659SHA,"V659_SELECTED_SOURCE")
        need(original==z.read(pref+"original-source.lean")==z2.read(pref+"original-source.lean") and digest(original)=="91458a5c8dcd7252dce9e90be825f7b26b7d9d2fd5c85ec6617f91cfd23ad0e9","V659_ORIGINAL")
        anchor=b"(selectedV659ArmPath A g.2.2.common g.2.1 g.2.2.second)))))"
        need(original.count(anchor)==1 and original.replace(anchor,anchor[:-1],1)==raw,"V659_ONE_CHAR_REPAIR")
        native=q(z2,"codeai/synthesis-receipt.json"); port=q(z2,"codeai/portfolio.json"); sel=q(z2,"repair-selection.json")
        need(native["generated_candidate_count"]==1 and len(port["candidates"])==1 and sel["status"]=="MCP_GREEN" and sel["selected"]=="remove-extra-closing-paren" and sel["preserved_count"]==20 and all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"V659_CODEAI_SCOPE")
        patch=z2.read(pref+"codeai/remove-extra-closing-paren/candidate.diff")
        need(port["candidates"][0]["diff_sha256"]==digest(patch) and port["candidates"][0]["source_sha256"]==P659SHA and port["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"V659_CODEAI_PATCH")
        work=t/"v660-archived-v659-patch-replay"; work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        path=Path("formal")/module_path(P659MOD,".lean")
        write(work/path,original); diff=out/"v659-archived-codeai-candidate.diff";write(diff,patch)
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        need((work/path).read_bytes()==raw,"V659_PATCH_REPLAY")
        for n in ("candidate.olean","import.olean"):
            need(z.read(pref+n)==z2.read(pref+n),"V659_OLEAN_BYTES:"+n)
        need(hashes[pref+"candidate.olean"]=="7ce1b8be5cd0210938d1ac4b029c20317cf92f83a2a452d4d398c8c74f3a20b7" and hashes[pref+"import.olean"]==P659OLEAN,"V659_OLEAN_HASH")
        responses=["mcp-full.json"]+[f"mcp-theorem-{i:02d}.json" for i in range(12)]
        need(all(structured(q(z,n))==structured(q(z2,n)) for n in responses),"V659_STRUCTURED")
        need(cert["mcp"]["axioms"]==c2["mcp"]["axioms"]==c1["mcp"]["axioms"]==cert["direct"]["axioms"]==cert["lake"]["axioms"] and cert["mcp"]["theorems"]==c2["mcp"]["theorems"]==c1["mcp"]["theorems"] and len(cert["mcp"]["axioms"])==20 and len(cert["mcp"]["theorems"])==12 and all(set(a)==AX for a in cert["mcp"]["axioms"].values()),"V659_AXES")
        inp=q(z,"inputs-before.json")
        need(inp==q(z,"inputs-after-mcp.json")==q(z,"inputs-after-direct.json")==q(z2,"inputs-before.json")==q(z2,"inputs-after-mcp.json")==q(z2,"inputs-after-direct.json")==q(z1,"inputs-before.json")==q(z1,"inputs-after-mcp.json") and len(inp["local"])==1005 and len(inp["external"])==121 and cert["input_stable"],"V659_STABLE")
        count=0
        for n in (x for x in z.namelist() if x.endswith(".zip")):
            data=z.read(n);need(data==(t/n).read_bytes(),"V659_NESTED_BYTES:"+n)
            with zipfile.ZipFile(io.BytesIO(data)) as nz:
                ns=nz.namelist();need(len(ns)==len(set(ns)) and nz.testzip() is None,"V659_NESTED_CRC:"+n);count+=len(ns)
        need(count==627,"V659_NESTED_COUNT")
        save(out/"v659-independent-archive-audit.json",dict(head=P659HEAD,run=P659RUN,job=P659JOB,artifact=P659ART,sha256=P659DIG,member_sha256=hashes,nested_members=count,runner=rb,structured_count=13,source_sha256=P659SHA,import_olean_sha256=P659OLEAN,archived_patch_replayed=True,retained_r1_r2_member_count=200,duplicate_archive_upload_omitted=True))
        return inp,z.read(pref+"import.olean"),cert

def archived_v660(out):
    t=Path(os.environ["RUNNER_TEMP"])
    p=t/"v660-parent.zip"; sb=t/"v660-r1.zip"
    need(p.stat().st_size==P660SIZE and sha(p)==P660DIG and sb.stat().st_size==185898693 and sha(sb)=="3a59401641119723ee72eebcca9dcbd934bad1fb5ca04c0a92bcc2c93112f42c","V660_ARCHIVE_BYTES")
    sr=read(t/"v660-r1-run.json"); sa=read(t/"v660-r1-artifact.json")
    sj=next(j for j in read(t/"v660-r1-jobs.json")["jobs"] if j["id"]==148889249368)
    need(sr["head_sha"]=="8b5413a3db1a1fdf0841f254794b9606a79e647c" and sr["conclusion"]=="success" and sj["conclusion"]=="success" and sj["runner_id"]==1000447555 and sa["id"]==16365776313 and sa["workflow_run"]["id"]==48469328053 and sa["digest"]=="sha256:3a59401641119723ee72eebcca9dcbd934bad1fb5ca04c0a92bcc2c93112f42c","V660_SANDBOX_BIND")
    pref="qi-v660/"
    with zipfile.ZipFile(p) as z, zipfile.ZipFile(sb) as old:
        for zz,n in ((z,122),(old,114)):
            names=zz.namelist();need(len(names)==len(set(names))==n and zz.testzip() is None,"V660_CRC")
        def q(zz,n):return json.loads(zz.read(pref+n))
        cert=q(z,"independent.json");prev=q(old,"sandbox.json");bind=q(z,"binding.json")
        need(digest(z.read(pref+"independent.json"))=="4fde13ae4b41314c5a8cb34af8317b2b809cb3652ebfe673f6da29a2d204b960" and cert["status"]=="QI_V660_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==P660HEAD and cert["run"]==P660RUN and cert["base"]==BASE and cert["base_tree"]==TREE and cert["source_blob"]==P660BLOB and cert["source_sha256"]==P660SHA and cert["independent_ci"] and not cert["merge_authority"] and cert["historical_X"]=="HOLD" and bind["tree"]=="b8bb59a8b7993212811b952341e3402a003dc3dd","V660_INDEPENDENT_CERT")
        need(digest(old.read(pref+"sandbox.json"))=="8e076847c445e38b42155ce85067dab37d75ec3ff845c2337b16ad545d0817dd" and prev["status"]=="QI_V660_R1_SANDBOX_GREEN" and prev["head"]==sr["head_sha"] and prev["run"]==48469328053 and not prev["independent_ci"] and not prev["merge_authority"],"V660_SANDBOX_CERT")
        rb=q(z,"runner-binding.json")
        need(rb==cert["runner"]==cert["independent_checks"]["runner"] and rb["old_runner_id"]==1000447555 and rb["runner_id"]==1000447556 and rb["old_job"]==148889249368 and rb["job"]==P660JOB,"V660_RUNNER")
        need(z.read("v660-r1.zip")==sb.read_bytes() and old.read("v659-parent.zip")== (t/"v659-parent.zip").read_bytes(),"V660_NESTED_PARENT")
        raw=z.read(pref+"candidate-source.lean")
        need(raw==old.read(pref+"candidate-source.lean") and digest(raw)==P660SHA,"V660_SOURCE")
        for n,h in (("candidate.olean","2b2cc5fa54caf71b936adf2aa3c1ff070352816f0f0f93f169971e33009a0805"),("import.olean",P660OLEAN)):
            need(z.read(pref+n)==old.read(pref+n) and digest(z.read(pref+n))==h,"V660_OLEAN:"+n)
        responses=["mcp-full.json"]+[f"mcp-theorem-{k:02d}.json" for k in range(16)]
        need(all(structured(q(z,n))==structured(q(old,n)) for n in responses),"V660_STRUCTURED")
        axes=cert["mcp"]["axioms"]
        need(axes==prev["mcp"]["axioms"]==cert["direct"]["axioms"]==cert["lake"]["axioms"]==prev["direct"]["axioms"]==prev["lake"]["axioms"] and len(axes)==41 and len(cert["mcp"]["theorems"])==16 and cert["mcp"]["theorems"]==prev["mcp"]["theorems"] and all(set(a)<=AX for a in axes.values()),"V660_AXES")
        inp=q(z,"inputs-before.json")
        need(inp==q(z,"inputs-after-mcp.json")==q(z,"inputs-after-direct.json")==q(old,"inputs-before.json")==q(old,"inputs-after-mcp.json")==q(old,"inputs-after-direct.json") and len(inp["local"])==1006 and len(inp["external"])==121 and cert["input_stable"],"V660_INPUTS")
        save(out/"v660-independent-archive-audit.json",dict(head=P660HEAD,run=P660RUN,job=P660JOB,artifact=P660ART,sha256=P660DIG,member_sha256={n:digest(z.read(n)) for n in z.namelist()},sandbox_member_sha256={n:digest(old.read(n)) for n in old.namelist()},runner=rb,structured_count=17,source_sha256=P660SHA,import_olean_sha256=P660OLEAN))
        return inp,z.read(pref+"import.olean"),cert

def archived_v661(out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v661-parent.zip";pref="qi-v661/"
    need(p.stat().st_size==P661SIZE and sha(p)==P661DIG,"V661_ARCHIVE_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==143 and z.testzip() is None,"V661_INDEPENDENT_CRC")
        def q(zz,n):return json.loads(zz.read(pref+n))
        cert=q(z,"independent.json");bind=q(z,"binding.json")
        need(digest(z.read(pref+"independent.json"))=="7d78ac7c083643ab425d4418cc3aca4cd0e3abb0e7d12be882897435ca6ca511" and cert["status"]=="QI_V661_R2_INDEPENDENT_LEAN_GREEN" and cert["head"]==P661HEAD and cert["run"]==P661RUN and cert["base"]==BASE661 and cert["base_tree"]==TREE661 and cert["source_blob"]==P661BLOB and cert["source_sha256"]==P661SHA and cert["independent_ci"] and not cert["merge_authority"] and cert["historical_X"]=="HOLD" and cert["r1_reobserved"] and cert["r2_reobserved"] and cert["codeai_admitted"] and not cert["codeai_reexecuted"] and not cert["candidate_regenerated"] and cert["preserved_r1_axioms"]==28 and bind["tree"]=="86dc80b94fb60c323b4cd1c918351ecdb9c84227","V661_CERT")
        rb=q(z,"runner-binding.json")
        need(rb==cert["runner"]==cert["independent_checks"]["runner"] and rb["old_runner_id"]==1000447590 and rb["runner_id"]==1000447595 and rb["old_job"]==148934025981 and rb["job"]==P661JOB,"V661_RUNNER")
        r2bytes=z.read("v661-r2.zip")
        need(len(r2bytes)==189915088 and digest(r2bytes)=="63995b48a983c8d06d07a239be81c78e49126f0e9d8fe1f9cf452d041ea11735","V661_R2_BYTES")
        with zipfile.ZipFile(io.BytesIO(r2bytes)) as z2:
            ns=z2.namelist();need(len(ns)==len(set(ns))==145 and z2.testzip() is None,"V661_R2_CRC")
            c2=q(z2,"sandbox.json")
            need(digest(z2.read(pref+"sandbox.json"))=="1f37b47431477726e88d7055c3232a460ea4305a07eb65d8175057766609952a" and c2["status"]=="QI_V661_R2_SANDBOX_GREEN" and c2["head"]=="c70d36fc3b6ffdd81ddb6201cddcff14e04e32fa" and c2["run"]==48482725330 and not c2["independent_ci"] and not c2["merge_authority"] and c2["codeai_admitted"] and c2["preserved_r1_axioms"]==28,"V661_R2_CERT")
            a2=q(z,"v661-r2-archive-audit.json")
            need(digest(z.read(pref+"v661-r2-archive-audit.json"))=="169e9d1666f1647c8f7371df0cc4e72c206a63ab0e7a7e1e853b2e42202b897b" and a2["member_sha256"]=={n:digest(z2.read(n)) for n in ns},"V661_R2_MEMBERS")
            r1bytes=z2.read("v661-r1.zip")
            need(len(r1bytes)==188524029 and digest(r1bytes)=="a0c5cf7aa292a37f604fafb720767f49e37336de91536e3083a9634c87abcba5","V661_R1_BYTES")
            with zipfile.ZipFile(io.BytesIO(r1bytes)) as z1:
                ns1=z1.namelist();need(len(ns1)==len(set(ns1))==104 and z1.testzip() is None,"V661_R1_CRC")
                c1=q(z1,"sandbox.json")
                need(digest(z1.read(pref+"sandbox.json"))=="e49013491de3f9523d907774cafe3c57552e6c9beb63287dd5ae513ef77194ba" and c1["status"]=="HOLD" and c1["head"]=="6ff8df235579fd2e18675704c52c384fdf662d7b" and c1["run"]==48480974383 and not c1["independent_ci"] and not c1["merge_authority"] and c1["mcp"]["errors"]==[["full","MCP_DIAGNOSTICS_OR_AXIOMS"],["selectedV661BoundaryEquation","MCP_INDIVIDUAL"],["selectedV661FaceHolonomy_iff","MCP_INDIVIDUAL"]],"V661_R1_CERT")
                a1=q(z,"v661-r1-archive-audit.json")
                need(digest(z.read(pref+"v661-r1-archive-audit.json"))=="a201a8c47a5c0e2a4f9ac6bae8f754d53de1bd024b1c048191d670b9d65391bd" and a1["member_sha256"]=={n:digest(z1.read(n)) for n in ns1},"V661_R1_MEMBERS")
                need(z1.read("v660-parent.zip")== (t/"v660-parent.zip").read_bytes(),"V661_NESTED_PARENT")
                raw=z.read(pref+"candidate-source.lean")
                original=z1.read(pref+"candidate-source.lean")
                need(raw==z2.read(pref+"candidate-source.lean")==z2.read(pref+"codeai/remove-redundant-induction-binders/candidate-source.lean")==z2.read(pref+"codeai/isolated-remove-redundant-induction-binders/formal/"+str(module_path(P661MOD,".lean"))) and digest(raw)==P661SHA,"V661_SELECTED_SOURCE")
                need(original==z.read(pref+"original-source.lean")==z2.read(pref+"original-source.lean") and digest(original)=="e079b966fbc6993ef2521ca8e9fb623b6a873f7f65265f042518099263da3800","V661_ORIGINAL")
                changes=[("  | nil _ _ => exact ⟨.vLeft _⟩","  | nil _ => exact ⟨.vLeft _⟩"),("  | @cons e g k p W n hp hv hk ih =>","  | @cons g k p W n hp hv hk ih =>")]
                edited=original.decode()
                for old,new in changes:
                    need(edited.count(old)==1,"V661_REPAIR_ANCHOR")
                    edited=edited.replace(old,new,1)
                need(edited.encode()==raw,"V661_TWO_BINDER_REPAIR")
                native=q(z2,"codeai/synthesis-receipt.json");port=q(z2,"codeai/portfolio.json");sel=q(z2,"repair-selection.json")
                patch=z2.read(pref+"codeai/remove-redundant-induction-binders/candidate.diff")
                need(native["generated_candidate_count"]==1 and len(port["candidates"])==1 and sel["status"]=="MCP_GREEN" and sel["selected"]=="remove-redundant-induction-binders" and sel["preserved_count"]==28 and all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"V661_CODEAI_SCOPE")
                need(port["candidates"][0]["diff_sha256"]==digest(patch) and port["candidates"][0]["source_sha256"]==P661SHA and port["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"V661_CODEAI_PATCH")
                work=out/"v662-archived-v661-patch-replay";work.mkdir()
                target="formal/"+str(module_path(P661MOD,".lean"))
                write(work/target,original);diff=out/"v661-archived-codeai-candidate.diff";write(diff,patch)
                subprocess.run(["git","init","-q"],cwd=work,check=True)
                subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
                subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
                need((work/target).read_bytes()==raw,"V661_PATCH_REPLAY")
                for n,h in (("candidate.olean","0a851782a7dbba2ffdfe0a05332c1672064751715aaf72fdab993ca661c67c15"),("import.olean",P661OLEAN)):
                    need(z.read(pref+n)==z2.read(pref+n) and digest(z.read(pref+n))==h,"V661_OLEAN:"+n)
                responses=["mcp-full.json"]+[f"mcp-theorem-{k:02d}.json" for k in range(17)]
                need(all(structured(q(z,n))==structured(q(z2,n)) for n in responses),"V661_STRUCTURED")
                axes=cert["mcp"]["axioms"]
                blocked={"selectedV661BoundaryEquation","selectedV661FaceHolonomy_iff"}
                need(axes==c2["mcp"]["axioms"]==cert["direct"]["axioms"]==cert["lake"]["axioms"]==c2["direct"]["axioms"]==c2["lake"]["axioms"] and len(axes)==30 and len(cert["mcp"]["theorems"])==17 and cert["mcp"]["theorems"]==c2["mcp"]["theorems"] and all(set(a)<=AX for a in axes.values()) and all(axes[n]==v for n,v in c1["mcp"]["axioms"].items() if n not in blocked) and all("sorryAx" in c1["mcp"]["axioms"][n] for n in blocked),"V661_AXES")
                inp=q(z,"inputs-before.json")
                need(inp==q(z,"inputs-after-mcp.json")==q(z,"inputs-after-direct.json")==q(z2,"inputs-before.json")==q(z2,"inputs-after-mcp.json")==q(z2,"inputs-after-direct.json")==q(z1,"inputs-before.json")==q(z1,"inputs-after-mcp.json") and len(inp["local"])==1007 and len(inp["external"])==121 and cert["input_stable"],"V661_INPUTS")
        save(out/"v661-independent-archive-audit.json",dict(head=P661HEAD,run=P661RUN,job=P661JOB,artifact=P661ART,sha256=P661DIG,member_sha256={n:digest(z.read(n)) for n in members},r1_member_count=104,r2_member_count=145,runner=rb,structured_count=18,source_sha256=P661SHA,import_olean_sha256=P661OLEAN,archived_patch_replayed=True,duplicate_archive_upload_omitted=True))
        return inp,z.read(pref+"import.olean"),cert

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==BASE662 and cmd(CUR,"git","rev-parse",BASE662+"^{tree}")==TREE662,"CANDIDATE_HEAD")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE662,head).splitlines())=={"A\t"+s for s in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","rev-parse","HEAD")==OLD and cmd(root,"git","rev-parse","HEAD^{tree}")==OLD_TREE,"OLD_CACHE_BASE")
    need(cmd(root,"git","rev-parse",PRE_BASE+"^1")==OLD and cmd(root,"git","rev-parse",PRE_BASE+"^2")=="0bbba9d8ffbf685ad3c2f747fb09db4ce369c2e6" and cmd(root,"git","diff","--no-renames","--name-status",OLD,PRE_BASE)=="A\tformal/"+str(module_path(PMOD,".lean")),"EXACT_V657_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",V658_BASE+"^1")==PRE_BASE and cmd(root,"git","rev-parse",V658_BASE+"^2")=="016e2d69a362fba036d71eb0f0504029fb60078d" and cmd(root,"git","diff","--no-renames","--name-status",PRE_BASE,V658_BASE)=="A\tformal/"+str(module_path(P658MOD,".lean")),"EXACT_V658_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE+"^1")==V658_BASE and cmd(root,"git","rev-parse",BASE+"^2")=="92fe676cbac32336fc9160f04733d10b1fb39229" and cmd(root,"git","diff","--no-renames","--name-status",V658_BASE,BASE)=="A\tformal/"+str(module_path(P659MOD,".lean")),"EXACT_V659_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE661+"^1")==BASE and cmd(root,"git","rev-parse",BASE661+"^2")=="e5989b682ccf0b103bf5d1d950c0fba5294cfad4" and cmd(root,"git","diff","--no-renames","--name-status",BASE,BASE661)=="A\tformal/"+str(module_path(P660MOD,".lean")),"EXACT_V660_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE662+"^1")==BASE661 and cmd(root,"git","rev-parse",BASE662+"^2")=="31f9693fd1f45c99d80cc3bcce67c32f6da96717" and cmd(root,"git","diff","--no-renames","--name-status",BASE661,BASE662)=="A\tformal/"+str(module_path(P661MOD,".lean")),"EXACT_V661_CANONICAL_DELTA")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    need(blob(CUR/SOURCE)=="1b13189a75fedb3422279c5b8aab7f8ab6035487" and len(raw)==37065 and len(txt.splitlines())==621,"CANDIDATE_BYTES")
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE662,base_tree=TREE662,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),cache_base=OLD,merge_authority=False))
    original,expected,payload=archived_parent(out)
    oldg=replay_r1(out,original)
    old,old_delta,old_scope,absent=replay_r2(out,original)
    _,_,preserved,r3inputs=replay_r3(out,original)
    need(r3inputs==expected,"PARENT_R3_INPUTS")
    pa,prior=parent(root,out,"v656n-parent",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",48296381301,148276772418,"ac8e68639d6d7328da4cd931497d5a0249cb4471",16280388982,227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3","4320455bc8b7b8ed028ac5bb54dc7c680b1e6f8a","4b3230b9bcfef353ba8e70714db7866aea5afc184c6e1b5664100394949e53c7",38,14)
    ha,hprior=parent(root,out,"v655h-parent",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",48266655091,148173682828,"cdb99e49bca316d5e9fa211f3f3319c39e46a773",16266580215,146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2","e13b84daa9f2d6677baa5a277020d4970f181fcc","2a4c0b9b41f19ecde8a723ec1d15f89b21260653f8d9516bda5506045f4a15a2",27,15)
    g,ext=graph(root,out)
    need(oldg==dict(local=g,external=sorted(ext)),"EXACT_R1_ACTIVE_GRAPH")
    want={k:dict(v) for k,v in prior.items()}
    need(set(want)==set(hprior),"PARENT_SNAPSHOT_GROUPS")
    for k,v in hprior.items():
        for m,val in v.items():
            need(m not in want[k] or want[k][m]==val,"PARENT_SHARED_INPUT_CONFLICT")
            want[k].setdefault(m,val)
    historical=set(want["local"]);active=set(g)
    need(len(historical)==1001 and len(active)==975 and len(historical-active)==28 and active-historical=={hist.PARENT,hist.HMOD} and set(want["external"])==ext and len(ext)==121,"EXACT_SCOPE_PARTITION")
    for m in g:want["local"].setdefault(m,None)
    before=recover_capsule(root,out,want,old,old_delta,old_scope,absent)
    need(before==expected,"EXACT_V657_DEPENDENCY_INPUTS")
    subprocess.run(["git","checkout","--detach",PRE_BASE],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==PRE_TREE,"ADVANCED_V657_CANONICAL")
    pax,pp=parent(root,out,"v657-parent",PMOD,PNS,PRUN,PJOB,PHEAD,PART,PSIZE,PDIGEST,PBLOB,PSHA,18,3)
    need(pp==before and all(pax[n]==v for n,v in preserved.items()),"V657_PRESERVED_R3")
    want={k:dict(v) for k,v in before.items()}
    want["local"][PMOD]=dict(source=PSHA,olean=POLEAN)
    dest=root/".lake/build/lib/lean"/module_path(PMOD)
    if not dest.exists():write(dest,payload)
    need(sha(dest)==POLEAN and not dest.is_symlink(),"EXACT_PARENT_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1004,"EXACT_V658_INPUTS")
    p658inputs,p658payload,p658cert=archived_v658(out)
    need(current==p658inputs,"EXACT_V658_LIVE_INPUTS")
    subprocess.run(["git","checkout","--detach",V658_BASE],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==V658_TREE,"ADVANCED_V658_CANONICAL")
    ax658,inp658=parent(root,out,"v658-parent",P658MOD,P658NS,P658RUN,P658JOB,P658HEAD,P658ART,P658SIZE,P658DIG,P658BLOB,P658SHA,19,8)
    need(inp658==current and ax658==p658cert["mcp"]["axioms"] and all(p658cert["parent_audit"][k]["axioms"]==v for k,v in (("N",pa),("H",ha),("V657",pax))),"V658_PARENT_CHAIN")
    want["local"][P658MOD]=dict(source=P658SHA,olean=P658OLEAN)
    dest=root/".lake/build/lib/lean"/module_path(P658MOD)
    if not dest.exists():write(dest,p658payload)
    need(sha(dest)==P658OLEAN and not dest.is_symlink(),"EXACT_V658_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1005,"EXACT_V659_INPUTS")
    p659inputs,p659payload,p659cert=archived_v659(out)
    need(current==p659inputs,"EXACT_V659_LIVE_INPUTS")
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"ADVANCED_V659_CANONICAL")
    ax659,inp659=parent(root,out,"v659-parent",P659MOD,P659NS,P659RUN,P659JOB,P659HEAD,P659ART,P659SIZE,P659DIG,P659BLOB,P659SHA,20,12)
    need(inp659==current and ax659==p659cert["mcp"]["axioms"] and all(p659cert["parent_audit"][k]["axioms"]==v for k,v in (("N",pa),("H",ha),("V657",pax),("V658",ax658))),"V659_PARENT_CHAIN")
    want["local"][P659MOD]=dict(source=P659SHA,olean=P659OLEAN)
    dest=root/".lake/build/lib/lean"/module_path(P659MOD)
    if not dest.exists():write(dest,p659payload)
    need(sha(dest)==P659OLEAN and not dest.is_symlink(),"EXACT_V659_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1006,"EXACT_V660_INPUTS")
    p660inputs,p660payload,p660cert=archived_v660(out)
    need(current==p660inputs,"EXACT_V660_LIVE_INPUTS")
    subprocess.run(["git","checkout","--detach",BASE661],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==TREE661,"ADVANCED_V660_CANONICAL")
    ax660,inp660=parent(root,out,"v660-parent",P660MOD,P660NS,P660RUN,P660JOB,P660HEAD,P660ART,P660SIZE,P660DIG,P660BLOB,P660SHA,41,16)
    need(inp660==current and ax660==p660cert["mcp"]["axioms"] and all(p660cert["parent_audit"][k]["axioms"]==v for k,v in (("N",pa),("H",ha),("V657",pax),("V658",ax658),("V659",ax659))),"V660_PARENT_CHAIN")
    want["local"][P660MOD]=dict(source=P660SHA,olean=P660OLEAN)
    dest=root/".lake/build/lib/lean"/module_path(P660MOD)
    if not dest.exists():write(dest,p660payload)
    need(sha(dest)==P660OLEAN and not dest.is_symlink(),"EXACT_V660_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1007,"EXACT_V661_INPUTS")
    p661inputs,p661payload,p661cert=archived_v661(out)
    need(current==p661inputs,"EXACT_V661_LIVE_INPUTS")
    subprocess.run(["git","checkout","--detach",BASE662],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==TREE662,"ADVANCED_V661_CANONICAL")
    ax661,inp661=parent(root,out,"v661-parent",P661MOD,P661NS,P661RUN,P661JOB,P661HEAD,P661ART,P661SIZE,P661DIG,P661BLOB,P661SHA,30,17)
    need(inp661==current and ax661==p661cert["mcp"]["axioms"] and all(p661cert["parent_audit"][k]["axioms"]==v for k,v in (("N",pa),("H",ha),("V657",pax),("V658",ax658),("V659",ax659),("V660",ax660))),"V661_PARENT_CHAIN")
    want["local"][P661MOD]=dict(source=P661SHA,olean=P661OLEAN)
    dest=root/".lake/build/lib/lean"/module_path(P661MOD)
    if not dest.exists():write(dest,p661payload)
    need(sha(dest)==P661OLEAN and not dest.is_symlink(),"EXACT_V661_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1008,"EXACT_V662_INPUTS")
    save(out/"inputs-before.json",current);save(out/"dependency-scope-partition.json",dict(active_local=sorted(active|{PMOD,P658MOD,P659MOD,P660MOD,P661MOD}),historical_only=sorted(historical-active),monitored_local=sorted(want["local"]),external=sorted(ext),parent_restored_from_independent=True))
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==current and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE662,base_tree=TREE662,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    if not (mp["passed"] and stable):
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 2
    allparents={}
    for label,mod,ns,axes in [("N",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha),("V657",PMOD,PNS,pax),("V658",P658MOD,P658NS,ax658),("V659",P659MOD,P659NS,ax659),("V660",P660MOD,P660NS,ax660),("V661",P661MOD,P661NS,ax661)]:
        pf=out/("parent-"+label+".lean");pf.write_text("import "+mod+"\n"+"".join("#print axioms "+ns+n+"\n" for n in axes))
        rc,l,s=run(root,["lake","env","lean",str(pf)],out/("parent-"+label+".log"))
        aa,issues=audit(l,ns,list(axes));allparents[label]=dict(passed=rc==0 and aa==axes and good(issues) and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s)
    receipt["parent_audit"]=allparents;save(out/"parent-audit.json",allparents)
    if all(x["passed"] for x in allparents.values()):
        dst=out/"candidate.olean";rc,l,s=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(l,NS,names);d=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and dst.is_file() and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        receipt["direct"]=d;save(out/"direct.json",d)
        if d["passed"]:
            rc,l,s=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,ss=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",l);inherited=sorted(set(built)&set(want["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
            la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and ole.is_file() and MOD in built and not inherited and not re.search(r"(?m)^.*(?:error|warning):",l+"\n"+il),axioms=aa,issues=issues,seconds=s+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
            receipt["lake"]=la;save(out/"lake.json",la)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    receipt["input_stable"]=stable and not fd and final==current and (root/SOURCE).read_bytes()==raw
    ok=receipt["input_stable"] and all(x["passed"] for x in allparents.values()) and bool(receipt["direct"] and receipt["direct"]["passed"] and receipt["lake"] and receipt["lake"]["passed"])
    if ok:receipt["status"]="QI_V662_R1_SANDBOX_GREEN"
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
