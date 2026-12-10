#!/usr/bin/env python3
"""Rooted spanning-tree holonomy candidate. Reuse the independently certified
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
SOURCE=Path("formal/KUOS/Architecture/QiC60RootedTreeHolonomyV6_60.lean")
MOD="KUOS.Architecture.QiC60RootedTreeHolonomyV6_60"
NS="KUOS.Architecture.QiC60SharedEdgeV660."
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
ALLOWED={str(SOURCE),"scripts/qi_v660_r1_sandbox.py",".github/workflows/qi-v660-r1-sandbox.yml"}

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance) ([sS]electedV660\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==41 and sum(d["kind"]=="theorem" for d in ds)==16 and names==re.findall(r"(?m)^#print axioms ([sS]electedV660\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[P659MOD],"INVENTORY")
    return ds

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV660\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v660-R1-sandbox","version":"1"}})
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
    print("QI_V660_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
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

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"CANDIDATE_HEAD")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","rev-parse","HEAD")==OLD and cmd(root,"git","rev-parse","HEAD^{tree}")==OLD_TREE,"OLD_CACHE_BASE")
    need(cmd(root,"git","rev-parse",PRE_BASE+"^1")==OLD and cmd(root,"git","rev-parse",PRE_BASE+"^2")=="0bbba9d8ffbf685ad3c2f747fb09db4ce369c2e6" and cmd(root,"git","diff","--no-renames","--name-status",OLD,PRE_BASE)=="A\tformal/"+str(module_path(PMOD,".lean")),"EXACT_V657_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",V658_BASE+"^1")==PRE_BASE and cmd(root,"git","rev-parse",V658_BASE+"^2")=="016e2d69a362fba036d71eb0f0504029fb60078d" and cmd(root,"git","diff","--no-renames","--name-status",PRE_BASE,V658_BASE)=="A\tformal/"+str(module_path(P658MOD,".lean")),"EXACT_V658_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE+"^1")==V658_BASE and cmd(root,"git","rev-parse",BASE+"^2")=="92fe676cbac32336fc9160f04733d10b1fb39229" and cmd(root,"git","diff","--no-renames","--name-status",V658_BASE,BASE)=="A\tformal/"+str(module_path(P659MOD,".lean")),"EXACT_V659_CANONICAL_DELTA")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),cache_base=OLD,merge_authority=False))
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
    save(out/"inputs-before.json",current);save(out/"dependency-scope-partition.json",dict(active_local=sorted(active|{PMOD,P658MOD,P659MOD}),historical_only=sorted(historical-active),monitored_local=sorted(want["local"]),external=sorted(ext),parent_restored_from_independent=True))
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==current and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    if not (mp["passed"] and stable):
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 2
    allparents={}
    for label,mod,ns,axes in [("N",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha),("V657",PMOD,PNS,pax),("V658",P658MOD,P658NS,ax658),("V659",P659MOD,P659NS,ax659)]:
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
    if ok:receipt["status"]="QI_V660_R1_SANDBOX_GREEN"
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
