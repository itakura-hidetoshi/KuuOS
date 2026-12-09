#!/usr/bin/env python3
"""Independent exact-source finite witnessed holonomy. Reuse the independently certified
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
BASE="c3a2fd386d4ceb1d614c46396fcfc71c27dc3a42"
TREE="f7b8e374af3bb4eee935f8d2a18de0119847b0c9"
OLD="edea829d41f3f0c5de42b4c206bf4b7ca2504820"
OLD_TREE="261dfea205aefca7882f4c885fe0593825fd9813"
SOURCE=Path("formal/KUOS/Architecture/QiC60FiniteWitnessedHolonomyV6_58.lean")
MOD="KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58"
NS="KUOS.Architecture.QiC60SharedEdgeV658."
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
ALLOWED={str(SOURCE),"scripts/qi_v658_r1_sandbox.py",".github/workflows/qi-v658-r1-sandbox.yml"}

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance) ([sS]electedV658\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==19 and sum(d["kind"]=="theorem" for d in ds)==8 and names==re.findall(r"(?m)^#print axioms ([sS]electedV658\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"INVENTORY")
    return ds

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV658\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v658-R1-independent","version":"1"}})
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
    print("QI_V658_INDEPENDENT_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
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


R1="d8f58d30696330afc42703045c0f6bae45b862be"
R1_TREE="3d7e1601dd26b9db25d139c0a8c893711e1f0cdf"
R1_RUN=48426028737
R1_JOB=148739787896
R1_ART=16345601163
R1_SIZE=11566359
R1_SHA="e727c99245282981bdfef0a6229cd6eafa536975114a512312f6b4a2247c08c7"
R1_SOURCE="bde19ca6f100484f7f9d974dc090c372ced985e8c819a94b82c26a0368340f12"
R1_BLOB="f82c225d091b1fe2e4be8693c3dc0062276ca6da"
INDEPENDENT_ALLOWED={"scripts/qi_v658_r1_independent.py",".github/workflows/qi-v658-r1-independent.yml"}
FIXED={
    "binding.json":"9be3bca3ec16404224e0f13e107decc516fd138335bf452a11ccdb89e9ecb6e3",
    "sandbox.json":"30c79f904d1fcb4ee97a7cbe433d4f8399455f6e0edd7c596e1bd3026346d70d",
    "candidate-source.lean":R1_SOURCE,
    "inventory.json":"60849a0304603e31f3951d6aa168953c763e47b2fc5c0c3553ca9f08df8fdbf0",
    "mcp-full.json":"74422cd980910fc79bf50b9821460cbe46c1fe8f7f8979e643e0f6fe927e9e73",
    "mcp.json":"3f33d8b3226fec010dffc589558c0a86c174352f9108ec99c1bdc77a7bb74b71",
    "declaration-observations.json":"4cf97c4cf0b0cffbb74093e70788b70dfd8c6f16f06d6d4eeedf6827eb1e4d50",
    "inputs-before.json":"21cc2687243e532f2bbe33102366563be0c2f292c152e50267f442ce78b36bad",
    "direct.log":"0780484d57743ade1eadd77fed9717697b6639a65203b07cfbe95322c4a77182",
    "lake-import.log":"0780484d57743ade1eadd77fed9717697b6639a65203b07cfbe95322c4a77182",
    "parent-audit.json":"2a66f9ff452a794b1b22695e2a01ea56ded2764566ce4776e7ed71b202dae6bb",
    "v657-independent-archive-audit.json":"18d112bc0aeae0ca8935e0878d6780cefdb1241b4d9eebcbd011f197ea857c93",
    "candidate.olean":"e88c97d544f4d9e0d030ecca39e2989cd3ad77c73b4f510053e60376c05d8bb3",
    "import.olean":"9691cd2485d33835cc863c2b9085692784577952a8787cc1cbbbd8845fb9d276",
}

def replay_v658(out,raw,ds):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v658-r1.zip"
    r=read(t/"v658-r1-run.json"); a=read(t/"v658-r1-artifact.json")
    j=next(v for v in read(t/"v658-r1-jobs.json")["jobs"] if v["id"]==R1_JOB)
    need(r["id"]==R1_RUN and r["head_sha"]==R1 and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R1_RUN")
    need(j["head_sha"]==R1 and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"]),"R1_JOB")
    need(a["id"]==R1_ART and a["workflow_run"]["id"]==R1_RUN and a["workflow_run"]["head_sha"]==R1 and a["size_in_bytes"]==R1_SIZE and a["digest"]=="sha256:"+R1_SHA and not a["expired"],"R1_ART")
    cur=next(v for v in read(t/"v658-current-jobs.json")["jobs"] if v["name"]=="sandbox" and v["head_sha"]==os.environ["GITHUB_SHA"])
    need(j["runner_id"]==1000447486 and cur["runner_id"] and j["runner_id"]!=cur["runner_id"] and j["runner_name"]!=cur["runner_name"] and j["id"]!=cur["id"] and cur["run_id"]==int(os.environ["GITHUB_RUN_ID"]),"DISTINCT_RUNNER")
    rb=dict(old_run=R1_RUN,old_job=R1_JOB,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=cur["id"],runner_id=cur["runner_id"],runner=cur["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"runner-binding.json",rb)
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_SHA,"R1_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist(); need(len(members)==len(set(members))==84 and z.testzip() is None,"R1_CRC")
        hashes={n:digest(z.read(n)) for n in members}; pref="qi-v658/"
        need(all(hashes[pref+n]==v for n,v in FIXED.items()),"R1_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        b=q("binding.json"); cert=q("sandbox.json"); m=q("mcp.json"); obs=q("declaration-observations.json")
        need(b["head"]==R1 and b["tree"]==R1_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==R1_RUN and b["source_blob"]==R1_BLOB and b["source_sha256"]==R1_SOURCE and b["source_lines"]==199 and not b["merge_authority"],"R1_BINDING")
        need(z.read(pref+"candidate-source.lean")==raw and digest(raw)==R1_SOURCE and blob(CUR/SOURCE)==R1_BLOB and len(raw.splitlines())==199,"R1_SOURCE")
        need(cert["status"]=="QI_V658_R1_SANDBOX_GREEN" and cert["head"]==R1 and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==R1_RUN and cert["source_blob"]==R1_BLOB and cert["source_sha256"]==R1_SOURCE and cert["input_stable"] and cert["historical_X"]=="HOLD" and not cert["independent_ci"] and not cert["merge_authority"] and cert["declarations"]==19 and cert["theorems"]==8,"R1_SCOPE")
        names=[d["name"] for d in ds]; th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==q("inventory.json") and len(names)==len(set(names))==19 and len(th)==8 and [d["name"] for d in obs]==names and all(d["print_observed"] and d["state"]=="standard_axioms_observed" and not d["local_diagnostics"] for d in obs),"R1_TERMINAL")
        full=structured(q("mcp-full.json")); aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"] and good(issues) and len(aa)==19 and sum(len(v)==3 for v in aa.values())==18 and sum(len(v)==2 for v in aa.values())==1 and all(set(v)<=AX for v in aa.values()),"R1_AXIOMS")
        need(m["passed"] and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()) and all(v["severity"] not in ("error","warning") for v in full["items"]) and cert["mcp"]==m,"R1_MCP")
        structured_old={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json"; v=structured(q(fn))
            need(v["warnings"]==[] and normalized(v["axioms"])==aa[n]==m["theorems"][n],"R1_THEOREM:"+n)
            structured_old[fn]=v
        dr=q("direct.json"); la=q("lake.json"); pa=q("parent-audit.json")
        need(dr["passed"] and la["passed"] and dr["exit_code"]==la["build_exit"]==la["import_exit"]==0 and la["inherited_rebuilds"]==[] and cert["direct"]==dr and cert["lake"]==la and cert["parent_audit"]==pa and all(v["passed"] for v in pa.values()),"R1_DIRECT_LAKE")
        for fn in ("direct.log","lake-import.log"):
            log=z.read(pref+fn).decode(); ax,iss=audit(log,NS,names)
            need(ax==aa==dr["axioms"]==la["axioms"] and good(iss) and not re.search(r"(?m)^.*(?:error|warning):",log),"R1_LOG:"+fn)
        need(hashes[pref+"candidate.olean"]==dr["olean_sha256"] and hashes[pref+"import.olean"]==la["olean_sha256"],"R1_OLEAN")
        for label,ns,count in (("N","KUOS.Architecture.QiC60SharedEdgeV656N.",38),("H","KUOS.Architecture.QiC60SharedEdgeV655H.",27),("V657",PNS,18)):
            pax=pa[label]["axioms"]; ax,iss=audit(z.read(pref+"parent-"+label+".log").decode(),ns,list(pax))
            need(ax==pax and good(iss) and len(pax)==count,"R1_PARENT:"+label)
        inp=q("inputs-before.json"); cap=q("capsule-reuse.json"); scope=q("dependency-scope-partition.json")
        need(inp==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(inp["local"])==1004 and len(inp["external"])==121 and all(q(n)==[] for n in ("after-mcp-differences.json","after-direct-differences.json","post-capsule-differences.json")),"R1_STABLE")
        need(len(scope["active_local"])==976 and len(scope["historical_only"])==28 and len(scope["monitored_local"])==1004 and set(scope["monitored_local"])==set(inp["local"]),"R1_SCOPE_PARTITION")
        need(cap["available"]==len(cap["restored"])==52 and cap["overwrite_count"]==0 and not cap["recovery_build_invoked"],"R1_CAPSULE")
        with zipfile.ZipFile(io.BytesIO(z.read("v657-parent.zip"))) as pz:
            r4audit=json.loads(pz.read("qi-v657/r4-archive-audit.json"))
        nested_count=0
        for label,expected,rec in (("v657-parent",PDIGEST,q("v657-independent-archive-audit.json")),("v657-r1",hist.R1_DIGEST,q("r1-archive-audit.json")),("v657-r2",hist.R2_DIGEST,q("r2-archive-audit.json")),("v657-r3",hist.R3_DIGEST,q("r3-archive-audit.json")),("v657-r4","a59a234185bc060317891e384573426d08d99a8cc7c08a74346faaca00b8e638",r4audit)):
            n=label+".zip"; data=z.read(n)
            need(hashes[n]==expected and data==(t/n).read_bytes(),"R1_NESTED:"+n)
            with zipfile.ZipFile(io.BytesIO(data)) as nz:
                nn=nz.namelist(); need(len(nn)==len(set(nn)) and nz.testzip() is None and rec["member_sha256"]=={v:digest(nz.read(v)) for v in nn},"R1_NESTED_MEMBERS:"+n); nested_count+=len(nn)
        need(nested_count==250 and len(structured_old)==9,"R1_NESTED_COVERAGE")
        save(out/"v658-r1-archive-audit.json",dict(status="EXACT_R1_SANDBOX_GREEN_REOBSERVED",head=R1,tree=R1_TREE,run=R1_RUN,job=R1_JOB,artifact=R1_ART,sha256=R1_SHA,member_sha256=hashes,nested_member_count=nested_count,source_blob=R1_BLOB,source_sha256=R1_SOURCE,axioms=aa,structured_mcp_count=9,runner=rb))
        return cert,inp,structured_old

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);a=ap.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R1 and cmd(CUR,"git","rev-parse",R1+"^{tree}")==R1_TREE and cmd(CUR,"git","rev-parse",R1+"^")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE,"INDEPENDENT_HEAD")
    need(blob(CUR/"scripts/qi_v658_r1_sandbox.py")=="879c69d98c9397d51a527088f2d225019f8a8d8b" and blob(CUR/".github/workflows/qi-v658-r1-sandbox.yml")=="cb285cbbac331527c6289d60e28fb3325972d02a","UNCHANGED_SANDBOX_HARNESS")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1,head).splitlines())=={"A\t"+s for s in INDEPENDENT_ALLOWED},"INDEPENDENT_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in ALLOWED|INDEPENDENT_ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","rev-parse","HEAD")==OLD and cmd(root,"git","rev-parse","HEAD^{tree}")==OLD_TREE,"OLD_CACHE_BASE")
    need(cmd(root,"git","rev-parse",BASE+"^1")==OLD and cmd(root,"git","rev-parse",BASE+"^2")=="0bbba9d8ffbf685ad3c2f747fb09db4ce369c2e6" and cmd(root,"git","diff","--no-renames","--name-status",OLD,BASE)=="A\tformal/"+str(module_path(PMOD,".lean")),"EXACT_NEW_CANONICAL_DELTA")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),cache_base=OLD,merge_authority=False))
    oldcert,oldinp,old_structured=replay_v658(out,raw,ds)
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
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"ADVANCED_CANONICAL")
    pax,pp=parent(root,out,"v657-parent",PMOD,PNS,PRUN,PJOB,PHEAD,PART,PSIZE,PDIGEST,PBLOB,PSHA,18,3)
    need(pp==before and all(pax[n]==v for n,v in preserved.items()),"V657_PRESERVED_R3")
    want={k:dict(v) for k,v in before.items()}
    want["local"][PMOD]=dict(source=PSHA,olean=POLEAN)
    dest=root/".lake/build/lib/lean"/module_path(PMOD)
    if not dest.exists():write(dest,payload)
    need(sha(dest)==POLEAN and not dest.is_symlink(),"EXACT_PARENT_OLEAN")
    current,delta=snapshot(root,want)
    need(current==want and not delta and len(current["local"])==1004,"EXACT_V658_INPUTS")
    need(current==oldinp,"EXACT_R1_LIVE_INPUTS")
    save(out/"inputs-before.json",current);save(out/"dependency-scope-partition.json",dict(active_local=sorted(active|{PMOD}),historical_only=sorted(historical-active),monitored_local=sorted(want["local"]),external=sorted(ext),parent_restored_from_independent=True))
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==current and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    structured_checks={n:structured(read(out/n))==v for n,v in old_structured.items()} if mp["passed"] else {}
    retained_axes=mp["axioms"]==oldcert["mcp"]["axioms"] and mp["theorems"]==oldcert["mcp"]["theorems"]
    save(out/"independent-mcp-comparison.json",dict(exact_axiom_sets=retained_axes,structured_checks=structured_checks))
    receipt.update(r1_reobserved=True,r1_run=R1_RUN,r1_artifact=R1_ART,runner=read(out/"runner-binding.json"),candidate_regenerated=False)
    if not (mp["passed"] and stable and retained_axes and len(structured_checks)==9 and all(structured_checks.values())):
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 2
    allparents={}
    for label,mod,ns,axes in [("N",hist.PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",hist.HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha),("V657",PMOD,PNS,pax)]:
        pf=out/("parent-"+label+".lean");pf.write_text("import "+mod+"\n"+"".join("#print axioms "+ns+n+"\n" for n in axes))
        rc,l,s=run(root,["lake","env","lean",str(pf)],out/("parent-"+label+".log"))
        aa,issues=audit(l,ns,list(axes));allparents[label]=dict(passed=rc==0 and aa==axes and good(issues) and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s)
    receipt["parent_audit"]=allparents;save(out/"parent-audit.json",allparents)
    if all(x["passed"] and x["axioms"]==oldcert["parent_audit"][k]["axioms"] for k,x in allparents.items()):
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
    if ok:
        need(all(allparents[k]["axioms"]==oldcert["parent_audit"][k]["axioms"] for k in ("N","H","V657")) and receipt["direct"]["axioms"]==receipt["lake"]["axioms"]==oldcert["mcp"]["axioms"],"INDEPENDENT_EXACT_PARENT_AND_AXES")
        receipt["independent_checks"]=dict(structured_mcp_comparisons=9,direct_olean_equal=receipt["direct"]["olean_sha256"]==oldcert["direct"]["olean_sha256"],import_olean_equal=receipt["lake"]["olean_sha256"]==oldcert["lake"]["olean_sha256"],old_direct_olean=oldcert["direct"]["olean_sha256"],old_import_olean=oldcert["lake"]["olean_sha256"],runner=receipt["runner"])
        receipt["status"]="QI_V658_R1_INDEPENDENT_LEAN_GREEN"
        receipt["independent_ci"]=True
        save(out/"independent.json",receipt)
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
