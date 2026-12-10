#!/usr/bin/env python3
"""Site-anchor holonomy candidate. Reuse the independently certified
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
BASE="7acb31fa1650a4680fe42c45e1a6c9ac3c3f9365"
TREE="c503e8fd2bb9426b378784bdb19d97fc226272b0"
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
SOURCE=Path("formal/KUOS/Architecture/QiC60SiteAnchorHolonomyV6_59.lean")
MOD="KUOS.Architecture.QiC60SiteAnchorHolonomyV6_59"
NS="KUOS.Architecture.QiC60SharedEdgeV659."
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
ALLOWED={str(SOURCE),"scripts/qi_v659_r1_sandbox.py",".github/workflows/qi-v659-r1-sandbox.yml"}

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance) ([sS]electedV659\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==20 and sum(d["kind"]=="theorem" for d in ds)==12 and names==re.findall(r"(?m)^#print axioms ([sS]electedV659\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[P658MOD],"INVENTORY")
    return ds

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV659\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v659-R1-sandbox","version":"1"}})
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
    print("QI_V659_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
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

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"CANDIDATE_HEAD")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","rev-parse","HEAD")==OLD and cmd(root,"git","rev-parse","HEAD^{tree}")==OLD_TREE,"OLD_CACHE_BASE")
    need(cmd(root,"git","rev-parse",PRE_BASE+"^1")==OLD and cmd(root,"git","rev-parse",PRE_BASE+"^2")=="0bbba9d8ffbf685ad3c2f747fb09db4ce369c2e6" and cmd(root,"git","diff","--no-renames","--name-status",OLD,PRE_BASE)=="A\tformal/"+str(module_path(PMOD,".lean")),"EXACT_V657_CANONICAL_DELTA")
    need(cmd(root,"git","rev-parse",BASE+"^1")==PRE_BASE and cmd(root,"git","rev-parse",BASE+"^2")=="016e2d69a362fba036d71eb0f0504029fb60078d" and cmd(root,"git","diff","--no-renames","--name-status",PRE_BASE,BASE)=="A\tformal/"+str(module_path(P658MOD,".lean")),"EXACT_V658_CANONICAL_DELTA")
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
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"ADVANCED_V658_CANONICAL")
    ax658,inp658=parent(root,out,"v658-parent",P658MOD,P658NS,P658RUN,P658JOB,P658HEAD,P658ART,P658SIZE,P658DIG,P658BLOB,P658SHA,19,8)
    need(inp658==current and ax658==p658cert["mcp"]["axioms"] and all(p658cert["parent_audit"][k]["axioms"]==v for k,v in (("N",pa),("H",ha),("V657",pax))),"V658_PARENT_CHAIN")
    want["local"][P658MOD]=dict(source=P658SHA,olean=P658OLEAN)
    dest=root/".lake/build/lib/lean"/module_path(P658MOD)
    if not dest.exists():write(dest,p658payload)
    need(sha(dest)==P658OLEAN and not dest.is_symlink(),"EXACT_V658_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1005,"EXACT_V659_INPUTS")
    save(out/"inputs-before.json",current);save(out/"dependency-scope-partition.json",dict(active_local=sorted(active|{PMOD,P658MOD}),historical_only=sorted(historical-active),monitored_local=sorted(want["local"]),external=sorted(ext),parent_restored_from_independent=True))
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==current and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    if not (mp["passed"] and stable):
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 2
    allparents={}
    for label,mod,ns,axes in [("N",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha),("V657",PMOD,PNS,pax),("V658",P658MOD,P658NS,ax658)]:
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
    if ok:receipt["status"]="QI_V659_R1_SANDBOX_GREEN"
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
