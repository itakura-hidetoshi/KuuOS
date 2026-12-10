#!/usr/bin/env python3
"""Expanded physical face-boundary elimination candidate. Reuse the independently certified
v6.57 input capsule and exact earlier cache before advancing one additive
canonical commit. Replay R1/R2/R3 and all archived R4/independent evidence.
Fresh full actual MCP precedes direct Lean and Lake."""
import argparse,hashlib,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
from copy import deepcopy
from dataclasses import asdict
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


R6="51b840b9100d97e482212ac4512cf10c873ee594"
R6_TREE="a06983b7cb1a4e26e29f034763a7aafe1e8e3dec"
R6_RUN=48509989364
R6_JOB=149025516857
R6_RUNNER=1000447658
R6_ART=16387766721
R6_SIZE=197307654
R6_DIGEST="c8de041c10ffdf74984778175846495a89c331731b3cae38d5f6651bf4217a44"
R6_BLOB="d9d7df140c4ef65e9490039a726eb3177811f5fe"
R6_SOURCE="a75c8945932bf27c61b8f7a121522b9a241eb0328855f8ba7c7be1ed3a352247"
INDEPENDENT_ALLOWED={"scripts/qi_v662_r6_independent_fast.py",".github/workflows/qi-v662-r6-independent-fast.yml"}
FAST1="a4e1dcc871485b8d0e71a9c36da844368fcd384b"
FAST1_TREE="249792bde0b23e5cd5c015163b64db7095e4252e"
FAST1_RUN=48515697961
FAST1_JOB=149045066277
FAST1_ART=16390415341
FAST1_SIZE=197413613
FAST1_DIGEST="df0b6d926b402f337768f21193b87885d0325b0de8be9c22cb0a493ef1c651e2"
FAST_B_ALLOWED={"scripts/qi_v662_r6_independent_fast_b.py",".github/workflows/qi-v662-r6-independent-fast-b.yml"}
FAST_B="3cb42a198700a730baff0903905b5e4474fa2e24"
FAST_B_TREE="909dc3a0dd391e7bc4442eda95be3e6d1a6ba5cc"
FAST_B_RUN=48517345847
FAST_B_JOB=149050756805
FAST_B_ART=16390477023
FAST_B_SIZE=197475327
FAST_B_DIGEST="8a00d6ea79de0fb4f2bae208bd462d1a2a04fac602d122cce59fb60074c8483e"
FAST_C_ALLOWED={"scripts/qi_v662_r6_independent_fast_c.py",".github/workflows/qi-v662-r6-independent-fast-c.yml"}
HISTORICAL_ARCHIVES={"v656n-parent":[48296381301,16280388982,227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"],"v655h-parent":[48266655091,16266580215,146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2"],"v657-r1":[48304056571,16285560633,63849,"6c2a510d77ee8dcabe617a290e13860d33b123099bccb1106b26e8b540f22290"],"v657-r2":[48308261132,16287747164,393465,"bdc1bb9b89730ead52227d32419b36c1cc8760531fff57213cce0226168e5e19"],"v657-r3":[48384218916,16327006216,1219729,"2e240bbba1804c6afd865038bc90b61f0846ac8d36a18a1b02466f81252b497a"],"v657-r4":[48393782705,16330795796,2913702,"a59a234185bc060317891e384573426d08d99a8cc7c08a74346faaca00b8e638"],"v657-parent":[48396754132,16332936988,5812440,"35720458a8be5d02cf3fb0a1af73c8402d3306212f51ebed72a51643dec10272"],"v658-r1":[48426028737,16345601163,11566359,"e727c99245282981bdfef0a6229cd6eafa536975114a512312f6b4a2247c08c7"],"v658-parent":[48430555108,16346139811,23137642,"825ebd26bf21efdb159a543c32abc68bb4f924c3f86d0ff696fcba16ff390458"],"v659-r1":[48441704868,16351818019,45781707,"c339f350f4baa6a4504679c0cf76e5d05cbfc93b0d569422ed0d8a14a887eff0"],"v659-r2":[48450094293,16355074700,92029601,"a220437a18211c2216ebb98ff053b78ac05f5086aea5ae1db914d75803445fc3"],"v659-parent":[48463875857,16363685908,184070670,"a24966203f38452e1c09a08d3f9d88d066bdd3d4ef209cb072b01661aa10d459"],"v660-r1":[48469328053,16365776313,185898693,"3a59401641119723ee72eebcca9dcbd934bad1fb5ca04c0a92bcc2c93112f42c"],"v660-parent":[48472734922,16367236748,187734225,"c0849dc1b0d8eda63850aaef7a7d6e92d2581ed2cb46f81e97ea6a6f76bf5373"],"v661-parent":[48484995209,16372207961,191294944,"b178919a5eeb9093f7e671588cc9cf2ebee7fa04daf27cee86d240d4a5b876ed"],"v662-r1":[48497038096,16379700831,192115557,"3ec33b229d6d25d535aa13857d02314a7f5478f43071f7baca8e2227151922d0"],"v662-r2":[48499280462,16380322484,192232529,"60a7cb76d2d8b67b90db9350c16fec5e4e3b3f41e46cf13e03ebccd6b6d46764"],"v662-r3":[48501047123,16382145474,193743802,"d14c4cd08f5b660f09ed9c8837a4f2c883c010707f2af239011ddb605ccc6aa8"],"v662-r4":[48505930751,16385430986,194438206,"be9e83746b0dadaa2f360b2384f973e1b4cd600d4e30313849cac9ec4b6af4ab"],"v662-r5":[48507945628,16385364891,195165731,"454283f7ce7a00d17d0660045121e086ee154307783e32b86e64bc08a3c6408d"]}

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance|inductive) ([sS]electedV662\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==38+sum(n.endswith("ExportStatement") for n in names) and sum(d["kind"]=="theorem" for d in ds)==17 and names==re.findall(r"(?m)^#print axioms ([sS]electedV662\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[P661MOD],"INVENTORY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v662-R6-independent-source","version":"1"}})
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
    save(out/"source-declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp-source.json",result)
    print("QI_V662_MCP_SOURCE_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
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

R1="ddaf5dbe120927b03e827ae046912fab6baaff79"
R1_TREE="e85cdfeac9279eaccdb7bc613b85990eb254ec7a"
R1_BRANCH="validation/qi-v662-r1-expanded-face-boundary-20261210"
R1_RUN=48497038096
R1_JOB=148981766412
R1_ART=16379700831
R1_SIZE=192115557
R1_DIGEST="3ec33b229d6d25d535aa13857d02314a7f5478f43071f7baca8e2227151922d0"
R1_SOURCE="154ccd5f5e14e2bc49dee8551f6f08424a8f8d6cd95ede774d9e02e44d73f576"
R1_BLOB="1b13189a75fedb3422279c5b8aab7f8ab6035487"
R2_BLOB="8c0df23e9b5d4356807d4b81c37ad5f74aac8972"
R2_ALLOWED={"scripts/qi_v662_r2_codeai_sandbox.py",".github/workflows/qi-v662-r2-sandbox.yml"}
R2="ebc407e82910183a9ce1d5cb7934bc59ef5f6ec5"
R2_TREE="e79adc448d9b5ccf539f04b44349a65083bb1e5f"
R2_RUN=48499280462
R2_JOB=148989257741
R2_ART=16380322484
R2_SIZE=192232529
R2_DIGEST="60a7cb76d2d8b67b90db9350c16fec5e4e3b3f41e46cf13e03ebccd6b6d46764"
R3_BLOB="f9281fc03fcdb32c64ce3711a12e1e187d27bbd9"
R3_ALLOWED={"scripts/qi_v662_r3_codeai_sandbox.py",".github/workflows/qi-v662-r3-sandbox.yml"}
R3="15add169f9b0fb4a8faaefb9277fcd4af983a776"
R3_TREE="cbce92ba105b148316a7afe04a8ef3015d062d2c"
R3_RUN=48501047123
R3_JOB=148995157779
R3_ART=16382145474
R3_SIZE=193743802
R3_DIGEST="d14c4cd08f5b660f09ed9c8837a4f2c883c010707f2af239011ddb605ccc6aa8"
R3_SOURCE="c5e9355abfd3c2fc361c3844d5fd9823ec538aeae5bc5f048d469d1a98796789"
R4_ALLOWED={"scripts/qi_v662_r4_codeai_sandbox.py",".github/workflows/qi-v662-r4-sandbox.yml"}
R4="cc81b6603985fb617915f232349e70f692e333a4"
R4_TREE="817b8bdfb9b1443ee663eb8833b887cd93f3be12"
R4_RUN=48505930751
R4_JOB=149011687140
R4_ART=16385430986
R4_SIZE=194438206
R4_DIGEST="be9e83746b0dadaa2f360b2384f973e1b4cd600d4e30313849cac9ec4b6af4ab"
R5_ALLOWED={"scripts/qi_v662_r5_codeai_sandbox.py",".github/workflows/qi-v662-r5-sandbox.yml"}
R5="21e5b4730d1f3c10ca7a367070b6b200dfa7c397"
R5_TREE="d3ce90a5d95c204a5aa63a6f29ebe86e3f9a5984"
R5_RUN=48507945628
R5_JOB=149018522485
R5_ART=16385364891
R5_SIZE=195165731
R5_DIGEST="454283f7ce7a00d17d0660045121e086ee154307783e32b86e64bc08a3c6408d"
R6_ALLOWED={"scripts/qi_v662_r6_codeai_sandbox.py",".github/workflows/qi-v662-r6-sandbox.yml"}
NATIVE=hist.NATIVE
DIRECT="selectedV662WalkLinkLabel"
DEPENDENT={"selectedV662WalkChain","selectedV662BoundaryChain","SelectedV662FaceCheck","selectedV662PivotEquation","selectedV662VertexOfFaces","selectedV662FacesOfPath","selectedV662FaceBoundary_iff","selectedV662FaceBoundaryObstruction"}
BLOCKED=DEPENDENT|{DIRECT}

def replay_v662_r1(out,raw,ds):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v662-r1.zip"
    r=read(t/"v662-r1-run.json"); a=read(t/"v662-r1-artifact.json")
    j=next(v for v in read(t/"v662-r1-jobs.json")["jobs"] if v["id"]==R1_JOB)
    need(r["id"]==R1_RUN and r["head_sha"]==R1 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R1_RUN")
    need(j["head_sha"]==R1 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R1_JOB")
    need(a["id"]==R1_ART and a["workflow_run"]["id"]==R1_RUN and a["workflow_run"]["head_sha"]==R1 and a["size_in_bytes"]==R1_SIZE and a["digest"]=="sha256:"+R1_DIGEST and not a["expired"],"R1_ART")
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_DIGEST,"R1_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==113 and z.testzip() is None,"R1_CRC")
        hashes={n:digest(z.read(n)) for n in members};pref="qi-v662/"
        def q(n):return json.loads(z.read(pref+n))
        b=q("binding.json");cert=q("sandbox.json");mp=q("mcp.json");term=q("declaration-observations.json")
        need(b["head"]==R1 and b["tree"]==R1_TREE and b["base"]==BASE662 and b["base_tree"]==TREE662 and b["run"]==R1_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE and b["source_lines"]==621 and not b["merge_authority"],"R1_BINDING")
        need(raw==z.read(pref+"candidate-source.lean") and digest(raw)==R1_SOURCE and blob(CUR/SOURCE)==R1_BLOB,"R1_EXACT_SOURCE")
        need(cert["status"]=="HOLD" and cert["head"]==R1 and cert["run"]==R1_RUN and cert["base"]==BASE662 and cert["source_blob"]==R1_BLOB and cert["source_sha256"]==R1_SOURCE and cert["declarations"]==38 and cert["theorems"]==17 and cert["mcp"]==mp and cert["input_stable"] and cert["historical_X"]=="HOLD" and not cert["independent_ci"] and not cert["merge_authority"] and cert["direct"] is None and cert["lake"] is None and cert["parent_audit"] is None,"R1_SCOPE")
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(ds==q("inventory.json") and len(names)==38 and len(th)==17 and [d["name"] for d in term]==names and all(d["print_observed"] for d in term),"R1_TERMINAL")
        errors=[v for v in full["items"] if v["severity"] in ("error","warning")]
        need(hashes[pref+"mcp-full.json"]=="40fae7e769a9f2e54ecf3130bc49bc601fb7f5479cdeb2c3023a04a0294871b7" and hashes[pref+"declaration-observations.json"]=="45a1cafb77eb8956e03e5416bfa59f5330da27892ebe67a1016f3a927f083f2d" and hashes[pref+"sandbox.json"]=="b4e06975008590844c769620f359620378eb8189dee913657addf21ec20b3c50","R1_FIXED_RAW_EVIDENCE")
        need(len(errors)==2 and all(v["severity"]=="error" for v in errors) and [(v["line"],v["column"],digest(v["message"].encode())) for v in errors]==[(376,67,"bb4be6c2edb4aab6d19f18695475224ffe6e33955efdb30001de29783f841d7b"),(621,1,"362cfbbfcf6c126d03feb868955636ea6e483e76551d33130c52b9eab9ea1558")],"R1_EXACT_DIAGNOSTICS")
        local=[v for d in term for v in d["local_diagnostics"]]
        need(local==errors[:1] and errors[1]["line"]>max(d["end_line"] for d in term),"R1_GLOBAL_DIAGNOSTIC_SCOPE")
        save(out/"r1-global-diagnostics.json",dict(full_errors=errors,declaration_local=local,unassigned_global=errors[1:],source_head=R1,source_sha256=R1_SOURCE))
        states={d["name"]:d["state"] for d in term}
        need(states[DIRECT]=="diagnostic_observed" and all(states[n]=="blocked_observed" for n in DEPENDENT) and all(states[n]=="standard_axioms_observed" for n in names if n not in BLOCKED),"R1_EXACT_TERMINAL")
        need(mp["passed"] is False and mp["errors"]==[["full","MCP_DIAGNOSTICS_OR_AXIOMS"]]+[[n,"MCP_INDIVIDUAL"] for n in th if n in BLOCKED] and mp["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in mp["full_coverage"].items()) and aa==mp["axioms"] and set(aa)==set(names),"R1_AXES")
        need(all(set(aa[n])<=AX for n in names if n not in BLOCKED) and all(set(aa[n])==AX|{"sorryAx"} for n in BLOCKED),"R1_AXIOM_SCOPE")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            if n not in BLOCKED:need(v["warnings"]==[] and normalized(v["axioms"])==aa[n]==mp["theorems"][n],"R1_THEOREM:"+n)
            else:need(n not in mp["theorems"] and "sorryAx" in normalized(v["axioms"]),"R1_BLOCKED_THEOREM:"+n)
        inp=q("inputs-before.json")
        need(inp==q("inputs-after-mcp.json") and len(inp["local"])==1008 and len(inp["external"])==121 and q("after-mcp-differences.json")==[],"R1_STABLE")
        need(z.read("v661-parent.zip")== (t/"v661-parent.zip").read_bytes(),"R1_PARENT_BYTES")
        save(out/"v662-r1-archive-audit.json",dict(status="EXACT_R1_COMPLETE_FAILURE_REOBSERVED",head=R1,tree=R1_TREE,run=R1_RUN,job=R1_JOB,artifact=R1_ART,sha256=R1_DIGEST,member_sha256=hashes,source_sha256=R1_SOURCE,axioms=aa,structured_mcp_count=18,clean_declarations=29,diagnostics=errors,authority=False))
        return full,term,aa,inp

def fixture(n):return read(CUR/"examples"/n)

def replay_v662_r2(out,raw,ds):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-r2.zip"
    r=read(t/"v662-r2-run.json");a=read(t/"v662-r2-artifact.json")
    j=next(v for v in read(t/"v662-r2-jobs.json")["jobs"] if v["id"]==R2_JOB)
    need(r["id"]==R2_RUN and r["head_sha"]==R2 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R2_RUN")
    need(j["head_sha"]==R2 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R2_JOB")
    need(a["id"]==R2_ART and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2 and a["size_in_bytes"]==R2_SIZE and a["digest"]=="sha256:"+R2_DIGEST and not a["expired"],"R2_ART")
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_DIGEST,"R2_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==62 and z.testzip() is None,"R2_CRC")
        pref="qi-v662/"
        need(z.read(pref+"original-source.lean")==raw and json.loads(z.read(pref+"original-inventory.json"))==ds,"R2_ORIGINAL")
        need(z.read("v662-r1.zip")== (t/"v662-r1.zip").read_bytes(),"R2_R1_BYTES")
        need(set(n for n in members if n.startswith(pref))=={pref+"original-source.lean",pref+"original-inventory.json"},"R2_PRE_MCP_ONLY")
        receipt=dict(status="R2_PREFLIGHT_FAILURE_REOBSERVED",head=R2,run=R2_RUN,job=R2_JOB,artifact=R2_ART,sha256=R2_DIGEST,member_sha256={n:digest(z.read(n)) for n in members},candidate_generated=False,actual_mcp_evaluated=False,merge_authority=False)
        save(out/"v662-r2-archive-audit.json",receipt)
        return receipt

def repair_form(original):
    edits=[["  cases hd : l.2 <;> simp [selectedV662WalkLink, hd, selectedV660LinkArm]","  rcases l with ⟨t, d⟩\n  cases d <;> rfl"],["\nend KUOS.Architecture.QiC60SharedEdgeV662\n","\nend\nend KUOS.Architecture.QiC60SharedEdgeV662\n"]]
    need(digest(original.encode())==R1_SOURCE,"EXACT_R1_SOURCE")
    fixed=original
    for old,new in edits:
        need(fixed.count(old)==1,"EXACT_REPAIR_ANCHOR")
        fixed=fixed.replace(old,new,1)
    restored=fixed
    for old,new in reversed(edits):
        need(restored.count(new)==1,"EXACT_INVERSE_ANCHOR")
        restored=restored.replace(new,old,1)
    need(restored==original,"EXACT_TWO_LOCAL_EDITS")
    before=inventory(original);after=inventory(fixed)
    need([(x["kind"],x["name"]) for x in before]==[(x["kind"],x["name"]) for x in after],"RETAIN_ALL_DECLARATIONS")
    return fixed


def replay_v662_r3(out,original,r1axes,r1inputs):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-r3.zip";pref="qi-v662/"
    r=read(t/"v662-r3-run.json");a=read(t/"v662-r3-artifact.json")
    j=next(v for v in read(t/"v662-r3-jobs.json")["jobs"] if v["id"]==R3_JOB)
    need(r["id"]==R3_RUN and r["head_sha"]==R3 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R3_RUN")
    need(j["head_sha"]==R3 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R3_JOB")
    need(a["id"]==R3_ART and a["workflow_run"]["id"]==R3_RUN and a["workflow_run"]["head_sha"]==R3 and a["size_in_bytes"]==R3_SIZE and a["digest"]=="sha256:"+R3_DIGEST and not a["expired"],"R3_ART")
    need(p.stat().st_size==R3_SIZE and sha(p)==R3_DIGEST,"R3_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==156 and z.testzip() is None,"R3_CRC")
        hashes={n:digest(z.read(n)) for n in members}
        def q(n):return json.loads(z.read(pref+n))
        fixed={"sandbox.json":"bb1c8259d757c5027c53682485154671bc8a562ef3ae622c036550ae5926890a","mcp.json":"1a1b4d8f56730f316d8047cc927fbe1d964ba791340824cafa0647009386d9b2","mcp-full.json":"6c022dfc71c65ad0d65bb462b6ef2b87da4ef9b99e0255db2e61645bc0726fa1","direct.log":"0b467d80eb19c8a1fa9542cd9bb122b530ae8bcc3ebeeb8feca5fe5410638d16","direct.json":"3aeaf9a598a89cae2c2900347a230b1a0df6f189f72d4d272837e67a6569ff6f","parent-audit.json":"fa61301014c89d12a0ca5956fab4d7f093b46b73861de23ec23db9dbf0e7457f","inputs-before.json":"ecd3b72d523123b8804e71b7df825290eb6f3307e1627ab9a1be7c3ca89f801d"}
        need(all(hashes[pref+n]==v for n,v in fixed.items()),"R3_FIXED_MEMBERS")
        b=q("binding.json");cert=q("sandbox.json");mp=q("mcp.json");term=q("declaration-observations.json")
        need(b["head"]==R3 and b["tree"]==R3_TREE and b["base"]==BASE662 and b["base_tree"]==TREE662 and b["run"]==R3_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE and not b["merge_authority"],"R3_BINDING")
        raw=z.read(pref+"candidate-source.lean")
        need(original==z.read(pref+"original-source.lean") and digest(raw)==R3_SOURCE and raw.decode()==repair_form(original.decode()),"R3_SOURCE")
        path="codeai/destructure-oriented-pair-close-section/"
        need(raw==z.read(pref+path+"candidate-source.lean")==z.read(pref+"codeai/isolated-destructure-oriented-pair-close-section/"+str(SOURCE)),"R3_CODEAI_SOURCE")
        native=q("codeai/synthesis-receipt.json");port=q("codeai/portfolio.json");sel=q("repair-selection.json")
        patch=z.read(pref+path+"candidate.diff")
        need(native["generated_candidate_count"]==1 and len(port["candidates"])==1 and sel["status"]=="MCP_GREEN" and sel["preserved_count"]==29 and sel["selected"]=="destructure-oriented-pair-close-section" and all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"R3_CODEAI_SCOPE")
        need(port["candidates"][0]["diff_sha256"]==digest(patch) and port["candidates"][0]["source_sha256"]==R3_SOURCE and port["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"R3_PATCH")
        work=out/"v662-archived-r3-patch-replay";work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/SOURCE,original);diff=out/"v662-archived-r3-codeai.diff";write(diff,patch)
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==R3_BLOB,"R3_PATCH_REPLAY")
        ds=inventory(raw.decode());names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        full=structured(q("mcp-full.json"));axes,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(ds==q("inventory.json") and [d["name"] for d in term]==names and len(names)==38 and len(th)==17 and all(d["print_observed"] and d["state"]=="standard_axioms_observed" and not d["local_diagnostics"] for d in term),"R3_TERMINAL")
        need(cert["status"]=="HOLD" and cert["head"]==R3 and cert["run"]==R3_RUN and cert["source_blob"]==R3_BLOB and cert["source_sha256"]==R3_SOURCE and cert["mcp"]==mp and cert["input_stable"] and cert["historical_X"]=="HOLD" and cert["codeai_admitted"] and cert["r1_reobserved"] and cert["r2_preflight_reobserved"] and cert["preserved_r1_axioms"]==29 and not cert["independent_ci"] and not cert["merge_authority"],"R3_SCOPE")
        need(mp["passed"] and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in mp["full_coverage"].items()) and not any(v["severity"] in ("error","warning") for v in full["items"]) and axes==mp["axioms"] and good(issues) and all(set(v)<=AX for v in axes.values()) and all(axes[n]==v for n,v in r1axes.items() if n not in BLOCKED),"R3_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n],"R3_THEOREM:"+n)
        dr=q("direct.json");log=z.read(pref+"direct.log").decode()
        need(cert["direct"]==dr and not dr["passed"] and dr["exit_code"]==0 and cert["lake"] is None and hashes[pref+"candidate.olean"]==dr["olean_sha256"] and log.count("PANIC at _private.Lean.LibrarySuggestions.SymbolFrequency")==2 and "Lean.LibrarySuggestions.symbolFrequencyExt" in log and "Lean.LibrarySuggestions.SineQuaNon.sineQuaNonExt" in log and log.count("maximum recursion depth has been reached")==2,"R3_EXPORT_FAILURE")
        need(cert["parent_audit"]==q("parent-audit.json") and all(x["passed"] for x in cert["parent_audit"].values()) and sum(len(x["axioms"]) for x in cert["parent_audit"].values())==193,"R3_PARENTS")
        inp=q("inputs-before.json")
        need(inp==r1inputs==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(inp["local"])==1008 and len(inp["external"])==121 and q("after-mcp-differences.json")==q("after-direct-differences.json")==[],"R3_INPUTS")
        need(z.read("v662-r2.zip")== (t/"v662-r2.zip").read_bytes(),"R3_NESTED_R2")
        receipt=dict(status="R3_MCP_GREEN_EXPORT_PANIC_REOBSERVED",head=R3,run=R3_RUN,job=R3_JOB,artifact=R3_ART,sha256=R3_DIGEST,member_sha256=hashes,source_sha256=R3_SOURCE,axioms=axes,structured_mcp_count=18,export_panics=2,direct_log_sha256=hashes[pref+"direct.log"],independent_ci=False,merge_authority=False)
        save(out/"v662-r3-export-obstruction-audit.json",receipt)
        return raw,inp,cert,receipt


def replay_v662_r4(out,original,v662_r3_inputs,v662_r3_receipt):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-r4.zip";pref="qi-v662/"
    r=read(t/"v662-r4-run.json");a=read(t/"v662-r4-artifact.json")
    j=next(v for v in read(t/"v662-r4-jobs.json")["jobs"] if v["id"]==R4_JOB)
    need(r["id"]==R4_RUN and r["head_sha"]==R4 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R4_RUN")
    need(j["head_sha"]==R4 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R4_JOB")
    need(a["id"]==R4_ART and a["workflow_run"]["id"]==R4_RUN and a["workflow_run"]["head_sha"]==R4 and a["size_in_bytes"]==R4_SIZE and a["digest"]=="sha256:"+R4_DIGEST and not a["expired"],"R4_ART")
    need(p.stat().st_size==R4_SIZE and sha(p)==R4_DIGEST,"R4_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==104 and z.testzip() is None,"R4_CRC")
        hashes={n:digest(z.read(n)) for n in members}
        fixed={"binding.json":"894b256bbdb5e921838143f3d70bc683648126ac1b43f9cea959da3526e51f9b","inputs-before.json":"ecd3b72d523123b8804e71b7df825290eb6f3307e1627ab9a1be7c3ca89f801d","post-capsule-inputs.json":"34089b6b80237e4dead3e1f3d05e4cb44b251f832388adc307bf5c9ae6e9c035","v662-r3-export-obstruction-audit.json":"dc29bc2821cacfdc8e0cdbee918b926e4089f976345ba5ee1736346852f75814","original-source.lean":R1_SOURCE}
        need(all(hashes[pref+n]==v for n,v in fixed.items()),"R4_FIXED_MEMBERS")
        b=json.loads(z.read(pref+"binding.json"))
        need(b["head"]==R4 and b["tree"]==R4_TREE and b["base"]==BASE662 and b["base_tree"]==TREE662 and b["run"]==R4_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE and not b["merge_authority"],"R4_BINDING")
        need(z.read(pref+"original-source.lean")==original and z.read("v662-r3.zip")== (t/"v662-r3.zip").read_bytes(),"R4_ARCHIVED_INPUT")
        need(json.loads(z.read(pref+"v662-r3-export-obstruction-audit.json"))==v662_r3_receipt,"R4_REOBSERVED_R3")
        inp=json.loads(z.read(pref+"inputs-before.json"));older=json.loads(z.read(pref+"post-capsule-inputs.json"))
        need(inp==v662_r3_inputs and len(inp["local"])==1008 and len(older["local"])==1003 and older!=inp,"R4_DISTINCT_LINEAGE_INPUTS")
        with zipfile.ZipFile(io.BytesIO(z.read("v662-r3.zip"))) as q:
            need(q.testzip() is None and q.read(pref+"inputs-before.json")==z.read(pref+"inputs-before.json"),"R4_R3_BYTE_EQUAL")
        need(not any(n.startswith(pref) and ("export-probe" in n or "mcp-full" in n or n.endswith("/sandbox.json") or "/codeai/" in n or n.endswith("/candidate-source.lean")) for n in members),"R4_PRE_PROBE_SCOPE")
        receipt=dict(status="R4_VARIABLE_SHADOWING_PRE_PROBE_REOBSERVED",head=R4,run=R4_RUN,job=R4_JOB,artifact=R4_ART,sha256=R4_DIGEST,member_sha256=hashes,r3_live_input_sha256=hashes[pref+"inputs-before.json"],historical_input_sha256=hashes[pref+"post-capsule-inputs.json"],r3_live_local_count=1008,historical_local_count=1003,inputs_byte_equal=True,export_probe_executed=False,actual_mcp_evaluated=False,merge_authority=False)
        save(out/"v662-r4-lineage-shadowing-audit.json",receipt)
        return receipt


def replay_v662_r5(out,original,v662_r3_inputs):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-r5.zip";pref="qi-v662/"
    r=read(t/"v662-r5-run.json");a=read(t/"v662-r5-artifact.json")
    j=next(v for v in read(t/"v662-r5-jobs.json")["jobs"] if v["id"]==R5_JOB)
    need(r["id"]==R5_RUN and r["head_sha"]==R5 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R5_RUN")
    need(j["head_sha"]==R5 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R5_JOB")
    need(a["id"]==R5_ART and a["workflow_run"]["id"]==R5_RUN and a["workflow_run"]["head_sha"]==R5 and a["size_in_bytes"]==R5_SIZE and a["digest"]=="sha256:"+R5_DIGEST and not a["expired"],"R5_ART")
    need(p.stat().st_size==R5_SIZE and sha(p)==R5_DIGEST,"R5_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==111 and z.testzip() is None,"R5_CRC")
        hashes={n:digest(z.read(n)) for n in members}
        fixed={"binding.json":"b84b6397e54f48ee0af906026d38a4a9cca0113607b728dc4306026660561c40","inputs-before.json":"ecd3b72d523123b8804e71b7df825290eb6f3307e1627ab9a1be7c3ca89f801d","lineage-binding.json":"207b97ae76552ec80c46b3c67b008740fd91b3afd15f59e566068080f9646bb6","ExportProbe.lean":"d073ea4f59e6cbdf4c91dd38d4e7560b4a8b9cf56c7d416f5c4eed0c658fed57","export-probe.log":"385212685a6cb2d4a9db59b4bff364ec0346f834dfa470f0eff20d8cd8173a29","original-source.lean":R1_SOURCE}
        need(all(hashes[pref+n]==v for n,v in fixed.items()),"R5_FIXED_MEMBERS")
        b=json.loads(z.read(pref+"binding.json"))
        need(b["head"]==R5 and b["tree"]==R5_TREE and b["base"]==BASE662 and b["run"]==R5_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE and not b["merge_authority"],"R5_BINDING")
        need(z.read(pref+"original-source.lean")==original and z.read("v662-r4.zip")== (t/"v662-r4.zip").read_bytes(),"R5_ARCHIVED_INPUT")
        inp=json.loads(z.read(pref+"inputs-before.json"));lineage=json.loads(z.read(pref+"lineage-binding.json"))
        need(inp==v662_r3_inputs and len(inp["local"])==1008 and lineage["current_equals_v662_r3"] and lineage["historical_inputs_distinct"] and lineage["v657_r3_local_count"]==1003 and lineage["v662_r3_local_count"]==1008,"R5_LINEAGE_CORRECTED")
        log=z.read(pref+"export-probe.log").decode()
        errors=[l for l in log.splitlines() if re.search(r"\berror(?:\([^)]*\))?:",l)]
        need(len(errors)==2 and "Unknown identifier" in errors[0] and "liftIO" in errors[0] and "Invalid dotted identifier notation" in errors[1] and ".ok" in errors[1] and "PANIC at" not in log and "QI_V662_EXPORT_PROBE OK" not in log and "QI_V662_EXPORT_PROBE FAIL" not in log,"R5_EXACT_PROBE_DIAGNOSTICS")
        need(not any(n.startswith(pref) and ("mcp-full" in n or n.endswith("/sandbox.json") or "/codeai/" in n or n.endswith("/candidate-source.lean")) for n in members),"R5_PRE_CANDIDATE_SCOPE")
        receipt=dict(status="R5_PROBE_NAME_RESOLUTION_REOBSERVED",head=R5,run=R5_RUN,job=R5_JOB,artifact=R5_ART,sha256=R5_DIGEST,member_sha256=hashes,diagnostics=errors,export_probe_executed=True,export_probe_completed=False,actual_mcp_evaluated=False,merge_authority=False)
        save(out/"v662-r5-probe-obstruction-audit.json",receipt)
        return receipt

def export_probe(root,out,raw):
    """Reproduce pinned Lean's export MetaM context without writing a module."""
    th=[d["name"] for d in inventory(raw.decode()) if d["kind"]=="theorem"]
    probe=out/"ExportProbe.lean"
    names=", ".join(chr(96)*2+NS+n for n in th)
    code=r'''
set_option maxRecDepth 32768
set_option maxHeartbeats 256000000
open Lean Meta in
run_cmd do
  let env ← getEnv
  for n in [__NAMES__] do
    let some ci := env.find? n | throwError m!"missing export probe declaration {n}"
    let act : MetaM (Array Name) := ci.type.relevantConstants
    let result : Except Lean.Exception (Array Name) ← Lean.Elab.Command.liftIO <| do
      let r ← (((withoutExporting act).run' {} {}).run'
        { fileName := "symbolFrequency", fileMap := default } { env }).toIO'
      pure r
    match result with
    | Except.ok xs => logInfo m!"QI_V662_EXPORT_PROBE OK {n.toString} {xs.size}"
    | Except.error ex =>
      let msg ← Lean.Elab.Command.liftIO <| do
        let s ← ex.toMessageData.toString
        pure s
      logInfo m!"QI_V662_EXPORT_PROBE FAIL {n.toString} {msg}"
'''
    write(probe,raw+b"\n"+code.replace("__NAMES__",names).encode())
    rc,log,secs=run(root,["lake","env","lean",str(probe)],out/"export-probe.log")
    matches=re.findall(r"QI_V662_EXPORT_PROBE (OK|FAIL) "+re.escape(NS)+r"(\w+) ([^\n]*)",log)
    diagnostics=[line for line in log.splitlines() if re.search(r"(?i)(?:error|warning)(?:\([^)]*\))?:|PANIC at",line)]
    complete=rc==0 and not diagnostics and len(matches)==len(th) and {n for _,n,_ in matches}==set(th)
    save(out/"export-probe-coverage.json",dict(passed=complete,exit_code=rc,expected=th,observed=[n for _,n,_ in matches],diagnostics=diagnostics,log_sha256=sha(out/"export-probe.log"),source_sha256=sha(probe)))
    need(complete,"EXPORT_PROBE_COMPLETE")
    rows=[dict(name=n,status=s,detail=m) for s,n,m in matches]
    failures=[r["name"] for r in rows if r["status"]=="FAIL"]
    need(all("maximum recursion depth" in r["detail"] for r in rows if r["status"]=="FAIL"),"EXPORT_PROBE_UNEXPECTED_FAILURE")
    receipt=dict(source_sha256=digest(raw),pinned_context="withoutExporting; default Meta.Context, State and Core.Context",theorems=rows,failures=failures,seconds=secs,log_sha256=sha(out/"export-probe.log"),authority=False)
    save(out/"export-probe.json",receipt)
    print("QI_V662_EXPORT_PROBE_RESULT",json.dumps(receipt,ensure_ascii=False),flush=True)
    return receipt

def abstract_export_statements(raw,probe):
    """Only abstract theorem types actually rejected by the export probe.
    Reuse original proof bodies and check each old type by definitional equality."""
    original=raw.decode();txt=original
    failures=probe["failures"]
    changes=[];examples=[]
    for name in failures:
        start=txt.index("theorem "+name)
        need(start==0 or txt[start-1]=="\n","STATEMENT_ANCHOR")
        begin=start+len("theorem "+name)
        depth=0;colon=None
        for k in range(begin,len(txt)):
            c=txt[k]
            if c in "({[":depth+=1
            elif c in ")}]":depth-=1
            elif c==":" and depth==0:
                colon=k;break
        need(colon is not None,"STATEMENT_COLON")
        binders=txt[begin:colon].strip()
        m=re.search(r"\s:= (?=by\b)|\s:=(?=\n)",txt[colon+1:])
        need(m is not None,"STATEMENT_BODY")
        stop=colon+1+m.start()
        target=txt[colon+1:stop].strip()
        args=[]
        if binders:
            level=0;left=None
            for k,c in enumerate(binders):
                if c in "({[":
                    if level==0:left=k
                    level+=1
                elif c in ")}]":
                    level-=1
                    if level==0:
                        block=binders[left+1:k]
                        names=block.split(":",1)[0].split()
                        need(names and all(re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*",n) for n in names),"STATEMENT_BINDERS")
                        args.extend(names)
            need(level==0 and args,"STATEMENT_BINDER_SCOPE")
        prop=("∀ "+binders+",\n    " if binders else "")+target
        alias=name+"ExportStatement"
        has_ab="w : Edge → SelectedV613Three a b" in binders
        app="@"+alias+" a b" if has_ab else alias
        suffix_start=colon+1+m.end()
        inline=txt[suffix_start:].startswith("by")
        if inline:
            proof_begin=suffix_start+2
            proof_prefix="" if txt[proof_begin:proof_begin+1]=="\n" else "\n  "
            proof_begin+=0 if txt[proof_begin:proof_begin+1]=="\n" else 1
        else:
            proof_begin=suffix_start
            need(txt[proof_begin:].startswith("\n  fun "),"STATEMENT_TERM_MODE")
            proof_prefix="\n  exact "
            proof_begin+=3
        replacement=("def "+alias+" : Prop :=\n  "+prop+"\n\n"+
            "theorem "+name+" : "+app+" := by\n  change ("+prop+")"+
            ("\n  intro "+" ".join(args) if args else "")+proof_prefix)
        old_header=txt[start:proof_begin]
        txt=txt[:start]+replacement+txt[proof_begin:]
        old_app="@"+NS+name+(" a b" if has_ab else "")
        ex=("example {a b : Fin 9} : " if has_ab else "example : ")+prop+" := "+old_app
        examples.append(ex)
        changes.append(dict(theorem=name,alias=alias,original_header=old_header,new_header=replacement,original_type=prop,interface_audit=ex))
    order=[m.group(2) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance|inductive) ([sS]electedV662\w+)",txt)]
    before=txt
    txt=re.sub(r"(?m)(?:^#print axioms [sS]electedV662\w+\n)+","\n".join("#print axioms "+n for n in order)+"\n",txt,count=1)
    ds=inventory(txt);old_ds=inventory(original)
    need([(d["kind"],d["name"]) for d in ds if not d["name"].endswith("ExportStatement")]==[(d["kind"],d["name"]) for d in old_ds],"STATEMENT_ORIGINAL_DECLARATIONS")
    need({d["name"] for d in ds if d["name"].endswith("ExportStatement")}=={n+"ExportStatement" for n in failures},"STATEMENT_EXACT_SCOPE")
    reversed_txt=before
    for row in reversed(changes):
        need(reversed_txt.count(row["new_header"])==1,"STATEMENT_INVERSE_ANCHOR")
        reversed_txt=reversed_txt.replace(row["new_header"],row["original_header"],1)
    need(reversed_txt==original,"STATEMENT_INVERSE")
    return txt,changes,examples

def interface_audit(root,out,examples):
    if not examples:
        save(out/"interface-audit.json",dict(passed=True,checked=0,reason="identical_source"))
        return True
    source=(out/"candidate-source.lean").read_text()
    opens="\n".join(x for x in source.splitlines() if x.startswith("open "))
    pf=out/"InterfaceAudit.lean"
    pf.write_text("import "+MOD+"\n"+opens+"\nopen "+NS.rstrip(".")+"\nset_option autoImplicit false\nset_option warningAsError true\nset_option maxRecDepth 32768\nset_option maxHeartbeats 256000000\n\n"+"\n\n".join(examples)+"\n",encoding="utf-8")
    rc,log,secs=run(root,["lake","env","lean",str(pf)],out/"interface-audit.log")
    ok=rc==0 and not re.search(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)",log)
    save(out/"interface-audit.json",dict(passed=ok,checked=len(examples),seconds=secs,exit_code=rc,sha256=sha(pf),log_sha256=sha(out/"interface-audit.log")))
    return ok

def admit_repair(out, original, full, terminal, r2failure, r3receipt, r4receipt, r5receipt, probe, candidate):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=R1; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60PhysicalFaceHolonomyV6_61.lean","formal/KUOS/Architecture/QiC60RootedTreeHolonomyV6_60.lean")}
    need(repo[target]==original and digest(original.encode())==R1_SOURCE,"R1_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v662-r6-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r6",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete R1 actual terminal evaluation and retain every historical failure","retain the exact R3 repair and all source proof bodies; abstract only the theorem types failing the pinned export MetaM probe into definitionally equal named propositions; check old theorem interfaces after import; retain R1/R2/R3 failures","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked original; retain all statements and source outside the R3 repairs and the measured theorem type abstractions; preserve all 38 R3 axiom sets and the historical failure evidence"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1_BRANCH,tree_digest=R1_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(r2failure),canonical_digest(r3receipt),canonical_digest(r4receipt),canonical_digest(r5receipt),canonical_digest(probe),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"export-statement-abstraction":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r6",intent_text="R3 has all 38 declarations and all 17 theorems MCP GREEN, but pinned Lean module export PANICs in SymbolFrequency and SineQuaNon. Use exact R3 source, abstract only observed failing theorem types with definitionally equal named propositions, retain original proof bodies and verify the old interfaces. Do not suppress panic or alter toolchain, axioms, assumptions or existing canonical files. Evidence: "+json.dumps(dict(r3=r3receipt,r4=r4receipt,r5=r5receipt,probe=probe,terminal=terminal),ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r6",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+tag,producer_session_id=label+"-session-"+tag,response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:provider(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and res.receipt is not None and len(res.candidates)==len(strategies),"NATIVE_SYNTHESIS")
    need(all(res.receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"AUTHORITY")
    save(out/"synthesis-receipt.json",res.receipt)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["added_paths"]==[] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==candidate,"EXACT_LIMITED_REPAIR");inventory(raw.decode());write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]







def prepare_fast_b_failure():
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-fastb.zip"
    r=read(t/"v662-fastb-run.json");a=read(t/"v662-fastb-artifact.json")
    j=next(v for v in read(t/"v662-fastb-jobs.json")["jobs"] if v["id"]==FAST_B_JOB)
    need(r["id"]==FAST_B_RUN and r["head_sha"]==FAST_B and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"FAST_B_RUN")
    need(j["head_sha"]==FAST_B and j["conclusion"]=="failure" and j["runner_id"]==1000447675 and any(v["number"]==3 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==11 and v["conclusion"]=="skipped" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"FAST_B_JOB")
    need(a["id"]==FAST_B_ART and a["workflow_run"]["id"]==FAST_B_RUN and a["workflow_run"]["head_sha"]==FAST_B and a["size_in_bytes"]==FAST_B_SIZE and a["digest"]=="sha256:"+FAST_B_DIGEST and not a["expired"],"FAST_B_ART")
    need(p.stat().st_size==FAST_B_SIZE and sha(p)==FAST_B_DIGEST,"FAST_B_BYTES")
    log=(t/"v662-fastb-job.log").read_text(errors="replace")
    need("the response contains terminal escape sequences; pass --allow-escape-sequences to output it anyway" in log and "Process completed with exit code 1" in log,"FAST_B_RAW_FAILURE")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==11 and z.testzip() is None,"FAST_B_CRC")
        need(z.read("v662-fast1-job.log")==b"" and not any(n.startswith("qi-v662/") for n in names),"FAST_B_PRE_REPLAY_SCOPE")
        dest=t/"v662-fast1.zip"
        need(not dest.exists() and not dest.is_symlink(),"FAST1_FRESH")
        with z.open("v662-fast1.zip") as f,dest.open("xb") as g:shutil.copyfileobj(f,g,1024*1024)
        need(dest.stat().st_size==FAST1_SIZE and sha(dest)==FAST1_DIGEST,"FAST_B_RETAINED_FAST1")
        for suffix in ("-artifact.json","-run.json","-jobs.json"):
            path=t/("v662-fast1"+suffix)
            need(not path.exists(),"FAST1_METADATA_FRESH")
            write(path,z.read("v662-fast1"+suffix))
        receipt=dict(status="FAST_B_LOG_TRANSPORT_FAILURE_REOBSERVED",head=FAST_B,run=FAST_B_RUN,job=FAST_B_JOB,artifact=FAST_B_ART,sha256=FAST_B_DIGEST,member_sha256={n:digest(z.read(n)) for n in names},raw_log_sha256=sha(t/"v662-fastb-job.log"),archived_fast1_log_bytes=0,nested_fast1_sha256=FAST1_DIGEST,actual_mcp_executed=False,merge_authority=False)
        save(t/"v662-fastb-obstruction.json",receipt)
        print("QI_V662_FAST_B_REPLAY",json.dumps(receipt,sort_keys=True),flush=True)

def prepare_failed_transport():
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-fast1.zip"
    r=read(t/"v662-fast1-run.json");a=read(t/"v662-fast1-artifact.json")
    j=next(v for v in read(t/"v662-fast1-jobs.json")["jobs"] if v["id"]==FAST1_JOB)
    need(r["id"]==FAST1_RUN and r["head_sha"]==FAST1 and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"FAST1_RUN")
    need(j["head_sha"]==FAST1 and j["conclusion"]=="failure" and j["runner_id"]==1000447670 and any(v["number"]==3 and v["conclusion"]=="success" for v in j["steps"]) and any(v["number"]==10 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==11 and v["conclusion"]=="skipped" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"FAST1_JOB")
    need(a["id"]==FAST1_ART and a["workflow_run"]["id"]==FAST1_RUN and a["workflow_run"]["head_sha"]==FAST1 and a["size_in_bytes"]==FAST1_SIZE and a["digest"]=="sha256:"+FAST1_DIGEST and not a["expired"],"FAST1_ART")
    need(p.stat().st_size==FAST1_SIZE and sha(p)==FAST1_DIGEST,"FAST1_ZIP")
    rawlog=(t/"v662-fast1-job.log").read_text(errors="replace")
    need("E: Unable to locate package ripgrep" in rawlog and "Process completed with exit code 100" in rawlog and "QI_V662_ARCHIVE_TRANSPORT" in rawlog,"FAST1_RAW_FAILURE")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==76 and z.testzip() is None,"FAST1_CRC")
        need(not any(n.startswith("qi-v662/") for n in names),"FAST1_PRE_MCP_ONLY")
        hashes={n:digest(z.read(n)) for n in names}
        need(hashes["v662-current-jobs.json"]=="daf91afc0a41719849f459cd6ee049fee6ffc5990b6377ecee411cf79d8651e6" and hashes["v662-r6-run.json"]=="ca510abdaa1088d6bbe11e7f31f01dc944991f8ff89ab38d51acc88932426ff9" and hashes["v662-r6-artifact.json"]=="0248a0f5bb8e42e7d36f14b39c9b3192c5c01cbc80043b6e69d19ec5a530000d","FAST1_FIXED_MEMBERS")
        old=json.loads(z.read("v662-current-jobs.json"))
        need(any(v["id"]==FAST1_JOB and v["runner_id"]==1000447670 and v["head_sha"]==FAST1 for v in old["jobs"]),"FAST1_HISTORICAL_RUNNER")
        dest=t/"v662-r6.zip"
        need(not dest.exists() and not dest.is_symlink(),"R6_NESTED_FRESH")
        with z.open("v662-r6.zip") as f,dest.open("xb") as g:shutil.copyfileobj(f,g,1024*1024)
        need(dest.stat().st_size==R6_SIZE and sha(dest)==R6_DIGEST,"FAST1_RETAINED_R6")
        for suffix in ("-artifact.json","-run.json","-jobs.json"):
            path=t/("v662-r6"+suffix)
            need(not path.exists(),"R6_METADATA_FRESH")
            write(path,z.read("v662-r6"+suffix))
        receipt=dict(status="FAST1_EXTERNAL_SETUP_FAILURE_REOBSERVED",head=FAST1,run=FAST1_RUN,job=FAST1_JOB,artifact=FAST1_ART,sha256=FAST1_DIGEST,member_sha256=hashes,raw_log_sha256=sha(t/"v662-fast1-job.log"),diagnostic="E: Unable to locate package ripgrep",source_mcp_executed=False,independent_ci=False,merge_authority=False,r6_nested_sha256=R6_DIGEST)
        save(t/"v662-fast1-obstruction.json",receipt)
        print("QI_V662_FAST1_REPLAY",json.dumps(receipt,sort_keys=True),flush=True)

def prepare_archives():
    """Download only the two historical root archives and the fixed R6 archive.
    Rehydrate the other 18 archives from exact, digest-bound nested bytes.
    All original replay functions still run in the independent runner."""
    t=Path(os.environ["RUNNER_TEMP"]);start=time.monotonic()
    p=t/"v662-r6.zip"
    need(p.stat().st_size==R6_SIZE and sha(p)==R6_DIGEST,"R6_DOWNLOAD")
    restored={}
    def member(archive,label,size,hexdigest):
        dest=t/(label+".zip")
        need(not dest.exists() and not dest.is_symlink(),"ARCHIVE_FRESH:"+label)
        with zipfile.ZipFile(archive) as z:
            names=z.namelist();need(len(names)==len(set(names)) and names.count(label+".zip")==1,"ARCHIVE_MEMBER:"+label)
            with z.open(label+".zip") as f,dest.open("xb") as g:shutil.copyfileobj(f,g,1024*1024)
        need(dest.stat().st_size==size and sha(dest)==hexdigest,"NESTED_ARCHIVE_BYTES:"+label)
        restored[label]=dict(size=size,sha256=hexdigest,parent=archive.name)
        return dest
    with zipfile.ZipFile(p) as z:
        ns=z.namelist()
        need(len(ns)==len(set(ns))==184 and z.testzip() is None,"R6_PREPARE_CRC")
        for label,(runid,art,size,hexdigest) in HISTORICAL_ARCHIVES.items():
            a=json.loads(z.read(label+"-artifact.json"));r=json.loads(z.read(label+"-run.json"));j=json.loads(z.read(label+"-jobs.json"))
            need(a["id"]==art and a["workflow_run"]["id"]==runid and a["size_in_bytes"]==size and a["digest"]=="sha256:"+hexdigest and r["id"]==runid and r["status"]=="completed" and len(j["jobs"])>=1,"ARCHIVED_METADATA:"+label)
            for suffix in ("-artifact.json","-run.json","-jobs.json"):
                path=t/(label+suffix)
                if not path.exists():write(path,z.read(label+suffix))
        # The archive contains the prior certificates unchanged. The exact
        # current API observations of the two separately downloaded roots
        # remain in place; all earlier replay checks also validate their IDs.
    chain=["v662-r5","v662-r4","v662-r3","v662-r2","v662-r1","v661-parent","v661-r2","v661-r1","v660-parent","v660-r1","v659-parent"]
    intermediary={"v661-r2":(189915088,"63995b48a983c8d06d07a239be81c78e49126f0e9d8fe1f9cf452d041ea11735"),"v661-r1":(188524029,"a0c5cf7aa292a37f604fafb720767f49e37336de91536e3083a9634c87abcba5")}
    current=p
    for label in chain:
        size,hexdigest=intermediary[label] if label in intermediary else HISTORICAL_ARCHIVES[label][2:]
        current=member(current,label,size,hexdigest)
    for label in ("v657-parent","v657-r1","v657-r2","v657-r3","v657-r4","v658-parent","v658-r1","v659-r1","v659-r2"):
        size,hexdigest=HISTORICAL_ARCHIVES[label][2:]
        member(current,label,size,hexdigest)
    need(set(restored)-set(intermediary)==set(HISTORICAL_ARCHIVES)-{"v655h-parent","v656n-parent"},"COMPLETE_NESTED_ARCHIVE_SET")
    for label in intermediary:(t/(label+".zip")).unlink()
    for label,(_,_,size,hexdigest) in HISTORICAL_ARCHIVES.items():
        q=t/(label+".zip")
        need(q.stat().st_size==size and sha(q)==hexdigest,"PREPARED_ARCHIVE:"+label)
    receipt=dict(status="EXACT_ARCHIVE_REHYDRATION",old_downloads=20,new_downloads=3,old_download_bytes=sum(v[2] for v in HISTORICAL_ARCHIVES.values()),new_download_bytes=FAST_B_SIZE+HISTORICAL_ARCHIVES["v655h-parent"][2]+HISTORICAL_ARCHIVES["v656n-parent"][2],recovered_archive_count=18,intermediary_count=2,restored=restored,seconds=time.monotonic()-start,merge_authority=False)
    save(t/"qi-v662-archive-transport.json",receipt)
    print("QI_V662_ARCHIVE_TRANSPORT",json.dumps(receipt,sort_keys=True),flush=True)

def replay_v662_r6(out,original,r3raw,r3cert,r3inputs):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-r6.zip";pref="qi-v662/"
    r=read(t/"v662-r6-run.json");a=read(t/"v662-r6-artifact.json")
    j=next(v for v in read(t/"v662-r6-jobs.json")["jobs"] if v["id"]==R6_JOB)
    need(r["id"]==R6_RUN and r["head_sha"]==R6 and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R6_RUN")
    need(j["head_sha"]==R6 and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"]) and j["runner_id"]==R6_RUNNER,"R6_JOB")
    cur=next(v for v in read(t/"v662-current-jobs.json")["jobs"] if v["name"]=="sandbox" and v["head_sha"]==os.environ["GITHUB_SHA"])
    need(cur["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and cur["id"]!=j["id"] and cur["runner_id"] and cur["runner_id"]!=j["runner_id"] and cur["runner_name"]!=j["runner_name"],"DISTINCT_RUNNER")
    rb=dict(old_run=R6_RUN,old_job=R6_JOB,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=cur["id"],runner_id=cur["runner_id"],runner=cur["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"runner-binding.json",rb)
    need(a["id"]==R6_ART and a["workflow_run"]["id"]==R6_RUN and a["workflow_run"]["head_sha"]==R6 and a["size_in_bytes"]==R6_SIZE and a["digest"]=="sha256:"+R6_DIGEST and not a["expired"],"R6_ART")
    need(p.stat().st_size==R6_SIZE and sha(p)==R6_DIGEST,"R6_ZIP")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==184 and z.testzip() is None,"R6_CRC")
        hashes={n:digest(z.read(n)) for n in members}
        fixed={"sandbox.json":"c13c1b1286eb1ba03b29b9ab492ec901890bf0b22b38534c572a310ba00093a2","binding.json":"8b8f5d250509dd83ac4e4cf2f289a67ddea824d72da8f5c23b74b42ea5497c37","candidate-source.lean":R6_SOURCE,"mcp-full.json":"e53d8347b5b947d9ca588474b2f41700180533f5db9cd3c695d9596b7c564a96","declaration-observations.json":"a0298f3059f3f4df212b0ae8c64c2e45b401a54fd652c5b3cb05fc154ade1331","inputs-before.json":"ecd3b72d523123b8804e71b7df825290eb6f3307e1627ab9a1be7c3ca89f801d","export-probe.json":"1f83be4c68a4e5c6a725c790f8de0c299ec3e67cfe5fb1b05144edbc689b18a8","export-statement-abstractions.json":"19eeab921c7b04c996cb1b3b1dfd0361c4fa7092406c909a2961d08e2f3dc559","interface-audit.json":"fab57e7cf8451a2c94d0a6ec00cb4d71f032ec2ad744c66f5b1fd24b06d58dc1","codeai/synthesis-receipt.json":"d113b264dbe54f00a7b6e76c3e7aad66f9bb1b4de17d12dd7baf02c51dacde19","codeai/export-statement-abstraction/candidate.diff":"f8b6811810f4a69bddd2038919e3dbe7c1fcd787230a03ccfd283771cda1e0d2","candidate.olean":"75e5034607dc0e3b008d544a492ef06820c29598204a30138343f87202165849","import.olean":"f95d8e5b0dd3a579a236c317aafd87d9f9fbc0db8020ee02cfe6582faf1efb7d"}
        need(all(hashes[pref+n]==v for n,v in fixed.items()),"R6_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        cert=q("sandbox.json");mp=q("mcp.json");b=q("binding.json")
        need(b["head"]==R6 and b["tree"]==R6_TREE and b["base"]==BASE662 and b["run"]==R6_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE,"R6_BINDING")
        need(cert["status"]=="QI_V662_R6_SANDBOX_GREEN" and cert["head"]==R6 and cert["run"]==R6_RUN and cert["base"]==BASE662 and cert["base_tree"]==TREE662 and cert["source_blob"]==R6_BLOB and cert["source_sha256"]==R6_SOURCE and cert["declarations"]==39 and cert["theorems"]==17 and cert["input_stable"] and cert["historical_X"]=="HOLD" and cert["preserved_r1_axioms"]==29 and cert["preserved_r3_axioms"]==38 and not cert["independent_ci"] and not cert["merge_authority"] and cert["codeai_admitted"] and not cert["candidate_regenerated"],"R6_CERT")
        need(all(cert[k] for k in ("r1_reobserved","r2_preflight_reobserved","r3_export_obstruction_reobserved","r4_lineage_shadowing_reobserved","r5_probe_obstruction_reobserved")),"R6_FAILURE_LINEAGE")
        raw=z.read(pref+"candidate-source.lean")
        path="codeai/export-statement-abstraction/"
        need(original==z.read(pref+"original-source.lean") and raw==z.read(pref+path+"candidate-source.lean")==z.read(pref+"codeai/isolated-export-statement-abstraction/"+str(SOURCE)) and len(raw)==37371 and len(raw.splitlines())==631,"R6_EXACT_SOURCE")
        native=q("codeai/synthesis-receipt.json");port=q("codeai/portfolio.json");sel=q("repair-selection.json")
        patch=z.read(pref+path+"candidate.diff")
        need(native["generated_candidate_count"]==1 and len(port["candidates"])==1 and sel["status"]=="MCP_GREEN" and sel["preserved_count"]==38 and sel["selected"]=="export-statement-abstraction" and all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"R6_CODEAI_SCOPE")
        need(port["candidates"][0]["diff_sha256"]==digest(patch) and port["candidates"][0]["source_sha256"]==R6_SOURCE and port["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"R6_CODEAI_PATCH")
        work=out/"v662-archived-r6-patch-replay";work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/SOURCE,original);diff=out/"v662-archived-r6-codeai.diff";write(diff,patch)
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==R6_BLOB,"R6_PATCH_REPLAY")
        probe=q("export-probe.json");ab=q("export-statement-abstractions.json");row=ab["changes"][0]
        need(probe["source_sha256"]==R3_SOURCE and len(probe["theorems"])==17 and probe["failures"]==["selectedV662WalkLinkLabel"] and len(ab["changes"])==1 and row["theorem"]==probe["failures"][0] and row["alias"]=="selectedV662WalkLinkLabelExportStatement" and ab["source_sha256"]==R6_SOURCE and ab["original_source_sha256"]==R3_SOURCE and ab["interface_examples"]==[row["interface_audit"]],"R6_ABSTRACTION_SCOPE")
        restored=raw.decode().replace(row["new_header"],row["original_header"],1).replace("#print axioms "+row["alias"]+"\n","",1)
        need(restored.encode()==r3raw,"R6_DEF_EQ_PRESENTATION_ONLY")
        ia=q("interface-audit.json")
        need(ia==cert["interface_audit"] and ia["passed"] and ia["checked"]==1 and ia["exit_code"]==0 and hashes[pref+"InterfaceAudit.lean"]==ia["sha256"] and hashes[pref+"interface-audit.log"]==ia["log_sha256"],"R6_INTERFACE")
        ds=inventory(raw.decode());names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        term=q("declaration-observations.json")
        need(ds==q("inventory.json") and len(names)==39 and len(th)==17 and [d["name"] for d in term]==names and all(d["state"]=="standard_axioms_observed" and d["print_observed"] and not d["local_diagnostics"] for d in term),"R6_TERMINAL")
        full=structured(q("mcp-full.json"));axes,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(cert["mcp"]==mp and mp["passed"] and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in mp["full_coverage"].items()) and not any(v["severity"] in ("error","warning") for v in full["items"]) and axes==mp["axioms"] and good(issues) and len(axes)==39 and all(axes[n]==v for n,v in r3cert["mcp"]["axioms"].items()),"R6_MCP")
        responses={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json";v=structured(q(fn))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n],"R6_INDIVIDUAL:"+n)
            responses[fn]=v
        dr=q("direct.json");la=q("lake.json");pa=q("parent-audit.json")
        need(dr==cert["direct"] and la==cert["lake"] and dr["passed"] and la["passed"] and dr["exit_code"]==la["build_exit"]==la["import_exit"]==0 and not la["inherited_rebuilds"] and pa==cert["parent_audit"] and all(v["passed"] for v in pa.values()),"R6_DIRECT_LAKE")
        for n in ("direct.log","lake-import.log"):
            log=z.read(pref+n).decode();aa,issues=audit(log,NS,names)
            need(aa==axes==dr["axioms"]==la["axioms"] and good(issues) and not re.search(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)",log),"R6_LOG:"+n)
        need(hashes[pref+"candidate.olean"]==dr["olean_sha256"] and hashes[pref+"import.olean"]==la["olean_sha256"],"R6_OLEAN")
        for label,ns,count in (("N","KUOS.Architecture.QiC60SharedEdgeV656N.",38),("H","KUOS.Architecture.QiC60SharedEdgeV655H.",27),("V657",PNS,18),("V658",P658NS,19),("V659",P659NS,20),("V660",P660NS,41),("V661",P661NS,30)):
            pax=pa[label]["axioms"];aa,issues=audit(z.read(pref+"parent-"+label+".log").decode(),ns,list(pax))
            need(aa==pax and good(issues) and len(pax)==count,"R6_PARENT:"+label)
        inp=q("inputs-before.json")
        need(inp==r3inputs==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(inp["local"])==1008 and len(inp["external"])==121 and all(q(n)==[] for n in ("after-mcp-differences.json","after-direct-differences.json","post-capsule-differences.json")),"R6_INPUTS")
        need(z.read("v662-r5.zip")==(t/"v662-r5.zip").read_bytes(),"R6_NESTED_R5")
        save(out/"v662-r6-archive-audit.json",dict(status="EXACT_R6_SANDBOX_GREEN_REOBSERVED",head=R6,tree=R6_TREE,run=R6_RUN,job=R6_JOB,artifact=R6_ART,sha256=R6_DIGEST,member_sha256=hashes,source_blob=R6_BLOB,source_sha256=R6_SOURCE,axioms=axes,structured_mcp_count=18,runner=rb,archived_patch_replayed=True,codeai_reexecuted=False,export_probe_reexecuted=False))
        write(out/"archived-export-statement-abstractions.json",z.read(pref+"export-statement-abstractions.json"))
        return raw,inp,cert,responses,ab["interface_examples"]

def evaluate_import_mcp(root,ds,out,mp,oldresponses,olean,source_raw):
    """After the independent full-source MCP and fresh Lake build, verify
    each theorem in a tiny import-only document. This avoids re-elaborating
    the 631-line theorem module in the serial scratch pool seventeen times.
    Each actual MCP response must still equal its archived R6 counterpart."""
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    th=[d["name"] for d in ds if d["kind"]=="theorem"]
    rel=Path("formal/QiV662IndependentImportAudit.lean")
    stub=("import "+MOD+"\nset_option warningAsError true\n").encode()
    write(root/rel,stub);write(out/"mcp-import-source.lean",stub)
    before=sha(olean);start=time.monotonic();client=None;per={};errors=[];times={}
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v662-R6-independent-import","version":"1"}})
        save(out/"mcp-import-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_IMPORT_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_IMPORT_TOOLS")
        diag=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(rel),"start_line":1,"end_line":2,"timeout_s":2400}})
        save(out/"mcp-import-diagnostics.json",diag)
        v=structured(diag)
        need(v["success"] and not v["partial"] and not v["timed_out"] and v["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in v["items"]),"MCP_IMPORT_DIAGNOSTICS")
        for i,n in enumerate(th):
            st=time.monotonic()
            try:
                fn=f"mcp-theorem-{i:02d}.json"
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(rel),"theorem_name":NS+n,"scan_source":False}})
                save(out/fn,raw)
                d=structured(raw);v=normalized(d["axioms"])
                need(d==oldresponses[fn] and d["warnings"]==[] and v==mp["axioms"][n] and set(v)<=AX,"MCP_IMPORT_INDIVIDUAL:"+n)
                per[n]=v
            except Exception as e:errors.append([n,str(e)])
            times[n]=time.monotonic()-st
    except Exception as e:errors.append(["client",str(e)])
    finally:
        if client:
            try:client.close()
            except Exception as e:errors.append(["close",str(e)])
    elapsed=time.monotonic()-start
    stable=before==sha(olean) and (root/rel).read_bytes()==stub and (root/SOURCE).read_bytes()==source_raw
    result=dict(passed=not errors and stable and set(per)==set(th),theorems=per,errors=errors,seconds=elapsed,per_theorem_seconds=times,import_olean_sha256=before,source_sha256=digest(source_raw),stub_sha256=digest(stub),stable=stable,mode="fresh_independent_olean_import")
    save(out/"mcp-import.json",result)
    print("QI_V662_IMPORT_MCP_TIMINGS",json.dumps(result,sort_keys=True),flush=True)
    return result


def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==FAST_B and cmd(CUR,"git","rev-parse",FAST_B+"^{tree}")==FAST_B_TREE and cmd(CUR,"git","rev-parse",FAST_B+"^")==FAST1 and cmd(CUR,"git","rev-parse",FAST1+"^{tree}")==FAST1_TREE and cmd(CUR,"git","rev-parse",FAST1+"^")==R6 and cmd(CUR,"git","rev-parse",R6+"^{tree}")==R6_TREE and cmd(CUR,"git","rev-parse",R6+"^")==R5 and cmd(CUR,"git","rev-parse",R5+"^{tree}")==R5_TREE and cmd(CUR,"git","rev-parse",R5+"^")==R4 and cmd(CUR,"git","rev-parse",R4+"^{tree}")==R4_TREE and cmd(CUR,"git","rev-parse",R4+"^")==R3 and cmd(CUR,"git","rev-parse",R3+"^{tree}")==R3_TREE and cmd(CUR,"git","rev-parse",R3+"^")==R2 and cmd(CUR,"git","rev-parse",R2+"^{tree}")==R2_TREE and cmd(CUR,"git","rev-parse",R2+"^")==R1 and cmd(CUR,"git","rev-parse",R1+"^{tree}")==R1_TREE and cmd(CUR,"git","rev-parse",R1+"^")==BASE662 and cmd(CUR,"git","rev-parse",BASE662+"^{tree}")==TREE662,"CANDIDATE_HEAD")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",FAST_B,head).splitlines())=={"A\t"+s for s in FAST_C_ALLOWED},"FAST_C_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",FAST1,FAST_B).splitlines())=={"A\t"+s for s in FAST_B_ALLOWED},"FAST_B_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r6_independent_fast_b.py")=="34da4ad95003cd74422b50bcbefe76c5007b610c" and blob(CUR/".github/workflows/qi-v662-r6-independent-fast-b.yml")=="2ee11123d11727ed16174bc0e0403ea6c668a50f","UNCHANGED_FAST_B_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R6,FAST1).splitlines())=={"A\t"+s for s in INDEPENDENT_ALLOWED},"INDEPENDENT_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r6_independent_fast.py")=="42d039aac3f42e24c57def2249316c29085f87dc" and blob(CUR/".github/workflows/qi-v662-r6-independent-fast.yml")=="a5d7f2b364d82ef74ff566714a14bfbf0a5fc90c","UNCHANGED_FAST1_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R5,R6).splitlines())=={"A\t"+s for s in R6_ALLOWED},"R6_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r6_codeai_sandbox.py")=="4ce294aea8896c81f198e18c457aadbcdfd07f02" and blob(CUR/".github/workflows/qi-v662-r6-sandbox.yml")=="d07b2623cf6d9127a370ffdd256cf81b666719ef","UNCHANGED_R6_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R4,R5).splitlines())=={"A\t"+s for s in R5_ALLOWED},"R5_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r5_codeai_sandbox.py")=="7a66ea4d71aeb5bc13852ffb9d732c1e1851aa0e" and blob(CUR/".github/workflows/qi-v662-r5-sandbox.yml")=="cc3b312ea42071493cc51d35c3af3f18404f5693","UNCHANGED_R5_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R3,R4).splitlines())=={"A\t"+s for s in R4_ALLOWED},"R4_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r4_codeai_sandbox.py")=="269c7687e88f9bb640afe73f82d1517d4c49c1b7" and blob(CUR/".github/workflows/qi-v662-r4-sandbox.yml")=="0b8f6d4495f36bd5c116f5778d50dbb3b10396e3","UNCHANGED_R4_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R2,R3).splitlines())=={"A\t"+s for s in R3_ALLOWED},"R3_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r3_codeai_sandbox.py")=="9b2236b0c06d1765a335b2d707478970eec44acc" and blob(CUR/".github/workflows/qi-v662-r3-sandbox.yml")=="5eda2339a8d80c8cfd9adc6f96975467243144fa","UNCHANGED_R3_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1,R2).splitlines())=={"A\t"+s for s in R2_ALLOWED},"R2_APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r2_codeai_sandbox.py")=="4ee6f742706a882f61b31378ca730e7a4af2b98b" and blob(CUR/".github/workflows/qi-v662-r2-sandbox.yml")=="63a2a20d1df16a020ea7d1697dadece23b127311","UNCHANGED_R2_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE662,head).splitlines())=={"A\t"+s for s in ALLOWED|R2_ALLOWED|R3_ALLOWED|R4_ALLOWED|R5_ALLOWED|R6_ALLOWED|INDEPENDENT_ALLOWED|FAST_B_ALLOWED|FAST_C_ALLOWED},"APPEND_ONLY")
    need(blob(CUR/"scripts/qi_v662_r1_sandbox.py")=="9d83a17f9e9de4f30bb738f1719190506ba7f48e" and blob(CUR/".github/workflows/qi-v662-r1-sandbox.yml")=="dafe724af8db98c62c64155df260ed9ce331f00f","UNCHANGED_R1_HARNESS")
    need(cmd(root,"git","rev-parse","HEAD")==OLD and cmd(root,"git","rev-parse","HEAD^{tree}")==OLD_TREE,"OLD_CACHE_BASE")
    need(cmd(root,"git","rev-parse",PRE_BASE+"^1")==OLD and cmd(root,"git","rev-parse",PRE_BASE+"^2")=="0bbba9d8ffbf685ad3c2f747fb09db4ce369c2e6" and cmd(root,"git","diff","--no-renames","--name-status",OLD,PRE_BASE)=="A\tformal/"+str(module_path(PMOD,".lean")),"EXACT_V657_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",V658_BASE+"^1")==PRE_BASE and cmd(root,"git","rev-parse",V658_BASE+"^2")=="016e2d69a362fba036d71eb0f0504029fb60078d" and cmd(root,"git","diff","--no-renames","--name-status",PRE_BASE,V658_BASE)=="A\tformal/"+str(module_path(P658MOD,".lean")),"EXACT_V658_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE+"^1")==V658_BASE and cmd(root,"git","rev-parse",BASE+"^2")=="92fe676cbac32336fc9160f04733d10b1fb39229" and cmd(root,"git","diff","--no-renames","--name-status",V658_BASE,BASE)=="A\tformal/"+str(module_path(P659MOD,".lean")),"EXACT_V659_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE661+"^1")==BASE and cmd(root,"git","rev-parse",BASE661+"^2")=="e5989b682ccf0b103bf5d1d950c0fba5294cfad4" and cmd(root,"git","diff","--no-renames","--name-status",BASE,BASE661)=="A\tformal/"+str(module_path(P660MOD,".lean")),"EXACT_V660_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE662+"^1")==BASE661 and cmd(root,"git","rev-parse",BASE662+"^2")=="31f9693fd1f45c99d80cc3bcce67c32f6da96717" and cmd(root,"git","diff","--no-renames","--name-status",BASE661,BASE662)=="A\tformal/"+str(module_path(P661MOD,".lean")),"EXACT_V661_CANONICAL_DELTA")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    need(blob(CUR/SOURCE)=="1b13189a75fedb3422279c5b8aab7f8ab6035487" and len(raw)==37065 and len(txt.splitlines())==621,"CANDIDATE_BYTES")
    write(out/"original-source.lean",raw);save(out/"original-inventory.json",ds)
    r1full,r1terminal,r1axes,r1inputs=replay_v662_r1(out,raw,ds)
    r2failure=replay_v662_r2(out,raw,ds)
    r3raw,v662_r3_inputs,r3cert,r3receipt=replay_v662_r3(out,raw,r1axes,r1inputs)
    r4receipt=replay_v662_r4(out,raw,v662_r3_inputs,r3receipt)
    r5receipt=replay_v662_r5(out,raw,v662_r3_inputs)
    fixed_raw,r6inputs,r6cert,oldresponses,examples=replay_v662_r6(out,raw,r3raw,r3cert,v662_r3_inputs)
    write(out/"archive-transport.json",(Path(os.environ["RUNNER_TEMP"])/"qi-v662-archive-transport.json").read_bytes())
    write(out/"fast1-obstruction.json",(Path(os.environ["RUNNER_TEMP"])/"v662-fast1-obstruction.json").read_bytes())
    write(out/"fastb-obstruction.json",(Path(os.environ["RUNNER_TEMP"])/"v662-fastb-obstruction.json").read_bytes())
    write(out/"ripgrep-provenance.json",(Path(os.environ["RUNNER_TEMP"])/"v662-ripgrep-provenance.json").read_bytes())
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE662,base_tree=TREE662,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),cache_base=OLD,merge_authority=False))
    original,expected,payload=archived_parent(out)
    oldg=replay_r1(out,original)
    old,old_delta,old_scope,absent=replay_r2(out,original)
    _,_,preserved,v657_r3_inputs=replay_r3(out,original)
    need(v657_r3_inputs==expected and len(v657_r3_inputs["local"])==1003 and v657_r3_inputs!=v662_r3_inputs,"PARENT_R3_INPUTS")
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
    need(current==r1inputs,"EXACT_R1_LIVE_INPUTS")
    sys.path.insert(0,str(CUR))
    need(current==v662_r3_inputs and len(current["local"])==1008 and current!=v657_r3_inputs,"EXACT_V662_R3_LIVE_INPUTS")
    save(out/"lineage-binding.json",dict(v657_r3_local_count=len(v657_r3_inputs["local"]),v662_r3_local_count=len(v662_r3_inputs["local"]),current_local_count=len(current["local"]),historical_inputs_distinct=True,current_equals_v662_r3=True,r4_reobserved=True,authority=False))
    need(current==r6inputs,"EXACT_R6_LIVE_INPUTS")
    raw=fixed_raw;txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    label="export-statement-abstraction"
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    need(blob(out/"candidate-source.lean")==R6_BLOB and sha(out/"candidate-source.lean")==R6_SOURCE,"FIXED_R6_CANDIDATE")
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==current and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE662,base_tree=TREE662,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    retained_axes=all(mp["axioms"].get(n)==v for n,v in r3cert["mcp"]["axioms"].items())
    eligible=mp["passed"] and stable and retained_axes and mp["axioms"]==r6cert["mcp"]["axioms"] and structured(read(out/"mcp-full.json"))==oldresponses["mcp-full.json"]
    save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,mcp_passed=mp["passed"],stable_inputs=stable,preserved_corresponding_axiom_sets=retained_axes,preserved_count=38 if retained_axes else None,merge_authority=False))
    receipt.update(r5_probe_obstruction_reobserved=True,r5_run=R5_RUN,r5_artifact=R5_ART,r4_lineage_shadowing_reobserved=True,r4_run=R4_RUN,r4_artifact=R4_ART,lineage_binding=read(out/"lineage-binding.json"),r3_export_obstruction_reobserved=True,r3_run=R3_RUN,r3_artifact=R3_ART,export_probe_failures=r6cert["export_probe_failures"],export_statement_abstractions=r6cert["export_statement_abstractions"],preserved_r3_axioms=38 if retained_axes else None,r1_reobserved=True,r1_run=R1_RUN,r1_artifact=R1_ART,r2_preflight_reobserved=True,r2_run=R2_RUN,r2_artifact=R2_ART,original_source_sha256=R1_SOURCE,selected=label if eligible else None,preserved_r1_axioms=29 if retained_axes else None,codeai_admitted=True,candidate_regenerated=False)
    receipt.update(fast_b_log_transport_failure_reobserved=True,fast_b_run=FAST_B_RUN,fast_b_artifact=FAST_B_ART,fast1_setup_failure_reobserved=True,fast1_run=FAST1_RUN,fast1_artifact=FAST1_ART,r6_reobserved=True,r6_run=R6_RUN,r6_artifact=R6_ART,runner=read(out/"runner-binding.json"),codeai_reexecuted=False,export_probe_reexecuted=False,source_mcp_before_direct=True,individual_mcp_mode="fresh_independent_olean_import")
    if not eligible:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 2
    allparents={}
    parent_specs=[("N",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha),("V657",PMOD,PNS,pax),("V658",P658MOD,P658NS,ax658),("V659",P659MOD,P659NS,ax659),("V660",P660MOD,P660NS,ax660),("V661",P661MOD,P661NS,ax661)]
    need(sum(len(axes) for _,_,_,axes in parent_specs)==193,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("".join("import "+mod+"\n" for _,mod,_,_ in parent_specs)+"".join("#print axioms "+ns+n+"\n" for _,_,ns,axes in parent_specs for n in axes))
    rc,l,s=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    batch_ok=rc==0 and not re.search(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)",l)
    for label,mod,ns,axes in parent_specs:
        aa,issues=audit(l,ns,list(axes))
        subset="\n".join(line for line in l.splitlines() if "'"+ns in line)+"\n"
        write(out/("parent-"+label+".log"),subset.encode())
        allparents[label]=dict(passed=batch_ok and aa==axes==r6cert["parent_audit"][label]["axioms"] and good(issues),axioms=aa,issues=issues,seconds=s,timing_scope="shared_parent_batch",derived_log_from="parent-all.log")
    save(out/"parent-batch.json",dict(passed=all(v["passed"] for v in allparents.values()),declarations=193,processes=1,seconds=s,raw_log_sha256=sha(out/"parent-all.log")))
    receipt["parent_audit"]=allparents;save(out/"parent-audit.json",allparents)
    if all(x["passed"] for x in allparents.values()):
        dst=out/"candidate.olean";rc,l,s=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(l,NS,names);d=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and dst.is_file() and not re.search(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)",l),axioms=aa,issues=issues,seconds=s,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        receipt["direct"]=d;save(out/"direct.json",d)
        if d["passed"]:
            rc,l,s=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,ss=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",l);inherited=sorted(set(built)&set(want["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
            la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and ole.is_file() and MOD in built and not inherited and not re.search(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)",l+"\n"+il),axioms=aa,issues=issues,seconds=s+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
            receipt["lake"]=la;save(out/"lake.json",la)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    ok=stable and all(x["passed"] for x in allparents.values()) and bool(receipt["direct"] and receipt["direct"]["passed"] and receipt["lake"] and receipt["lake"]["passed"])
    individual=None
    if ok:
        ole=root/".lake/build/lib/lean"/module_path(MOD)
        individual=evaluate_import_mcp(root,ds,out,mp,oldresponses,ole,raw)
        ok=individual["passed"]
        receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"]
        mp["errors"]+=individual["errors"]
        mp["seconds"]+=individual["seconds"]
    mp["passed"]=bool(ok and individual and set(mp["theorems"])=={d["name"] for d in ds if d["kind"]=="theorem"})
    save(out/"mcp.json",mp)
    obs=read(out/"source-declaration-observations.json")
    for row in obs:row["individual"]=mp["theorems"].get(row["name"])
    save(out/"declaration-observations.json",obs)
    print("QI_V662_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    if ok:
        ok=interface_audit(root,out,examples)
        receipt["interface_audit"]=read(out/"interface-audit.json")
    final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    receipt["input_stable"]=stable and not fd and final==current and (root/SOURCE).read_bytes()==raw
    ok=ok and mp["passed"] and receipt["input_stable"]
    if ok:
        need(mp["axioms"]==receipt["direct"]["axioms"]==receipt["lake"]["axioms"]==r6cert["mcp"]["axioms"] and mp["theorems"]==r6cert["mcp"]["theorems"],"INDEPENDENT_EXACT_AXES")
        receipt["independent_checks"]=dict(structured_mcp_comparisons=18,direct_olean_equal=receipt["direct"]["olean_sha256"]==r6cert["direct"]["olean_sha256"],import_olean_equal=receipt["lake"]["olean_sha256"]==r6cert["lake"]["olean_sha256"],old_direct_olean=r6cert["direct"]["olean_sha256"],old_import_olean=r6cert["lake"]["olean_sha256"],runner=receipt["runner"],all_source_diagnostics=True,all_individual_theorems=True,prior_failure_replays=True,source_regenerated=False)
        receipt["timing"]=dict(source_mcp_seconds=read(out/"mcp-source.json")["seconds"],individual_import_mcp_seconds=individual["seconds"],parent_batch_seconds=read(out/"parent-batch.json")["seconds"],archive_transport=read(out/"archive-transport.json"),omitted_duplicate_export_probe_seconds=r6cert.get("export_probe_seconds",129.926763466),sandbox_job_seconds=1364,sandbox_mcp_seconds=r6cert["mcp"]["seconds"])
        receipt["status"]="QI_V662_R6_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
        save(out/"independent.json",receipt)
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":
    if sys.argv[1:]==["--prepare-archives"]:
        prepare_fast_b_failure();prepare_failed_transport();prepare_archives()
    else:sys.exit(main())
