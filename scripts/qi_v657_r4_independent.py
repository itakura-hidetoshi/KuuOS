#!/usr/bin/env python3
"""Independent R4 exact-source verification. Replay all four prior artifacts, no CodeAI regeneration, fresh distinct runner MCP before direct Lean and Lake."""
import argparse,hashlib,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
import qi_v657_r4_codeai_sandbox as r4
from qi_v657_r4_codeai_sandbox import (
    CUR, BASE, TREE, SOURCE, MOD, NS, PARENT, HMOD, AX,
    R1, R1_TREE, R1_SOURCE, R1_GRAPH, R1_ALLOWED, R2, R2_TREE, R2_ALLOWED,
    R3, R3_TREE, R3_ALLOWED, R4_ALLOWED, need, read, save, sha, blob, cmd, run,
    audit, structured, normalized, good, module_path, snapshot, inventory,
    parent, graph, replay_r1, replay_r2, replay_r3, recover_capsule, digest, write)
R4="4563ed4f303c7163f19cd800581dc2c729c06e91"
R4_TREE="8e2c1db62c8954d544becf17f0b31eeac0bcd8d6"
R4_RUN=48393782705
R4_JOB=148624478763
R4_ART=16330795796
R4_SIZE=2913702
R4_DIGEST="a59a234185bc060317891e384573426d08d99a8cc7c08a74346faaca00b8e638"
R4_SOURCE="ca32c9d8d8ee4053fd3bdf58fda37b4ed9767e0d69453de636fa1ac8477a1d6d"
R4_BLOB="9cfd1572dc7c162d57e1aef26f822d948b9852f0"
PIN=Path("research/evidence/qi-v657-r4/selected-source.lean.txt")
INDEPENDENT_ALLOWED={str(PIN),"scripts/qi_v657_r4_independent.py",".github/workflows/qi-v657-r4-independent.yml"}

def replay_r4(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v657-r4.zip"
    r=read(t/"v657-r4-run.json");a=read(t/"v657-r4-artifact.json")
    j=next(v for v in read(t/"v657-r4-jobs.json")["jobs"] if v["id"]==R4_JOB)
    need(r["id"]==R4_RUN and r["head_sha"]==R4 and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R4_RUN")
    need(j["head_sha"]==R4 and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"]),"R4_JOB")
    need(a["id"]==R4_ART and a["workflow_run"]["id"]==R4_RUN and a["workflow_run"]["head_sha"]==R4 and a["size_in_bytes"]==R4_SIZE and a["digest"]=="sha256:"+R4_DIGEST and not a["expired"],"R4_ART")
    current=next(v for v in read(t/"v657-current-jobs.json")["jobs"] if v["name"]=="sandbox" and v["head_sha"]==os.environ["GITHUB_SHA"])
    need(j["runner_id"] and current["runner_id"] and j["runner_id"]!=current["runner_id"] and j["runner_name"]!=current["runner_name"] and j["id"]!=current["id"],"DISTINCT_RUNNER")
    rb=dict(old_run=R4_RUN,old_job=R4_JOB,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=current["id"],runner_id=current["runner_id"],runner=current["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"runner-binding.json",rb)
    need(p.stat().st_size==R4_SIZE and sha(p)==R4_DIGEST,"R4_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==81 and z.testzip() is None,"R4_CRC")
        hashes={n:digest(z.read(n)) for n in members};pref="qi-v657/"
        fixed={"binding.json":"995de24c2a4d9242022bcac3c82bca19732792f79549241ed59c3ad7f62e5d3c","sandbox.json":"dc1b0890f1441d77d9d7f82780ea1e8f8b7b9351ab4fe3167de272b9ee3ad5d9","candidate-source.lean":R4_SOURCE,"original-source.lean":R1_SOURCE,"mcp.json":"21a7e40e142e262b3e60ddfd052428bff6fd3e708250a5a5ec1433ea251dd66a","mcp-full.json":"a5039ed5e5212b1195893d64d6fff392f49794be69da287fb532a63e17991e16","declaration-observations.json":"a02b0a2f800cfc1f8c1dc7f482f9006a2d268de2d2b4d9155161d427d7cb83e0","direct.log":"f8bf133e2080ad818ef5c1bb82ce35e13241c417ad24344a91d46239d3da6fb0","lake-import.log":"f8bf133e2080ad818ef5c1bb82ce35e13241c417ad24344a91d46239d3da6fb0","candidate.olean":"4a7a2f7b0714e40917ecd7f2716336a368f567834976ffa7640e096c9eb6bd41","import.olean":"ee887da45cb3ca57c8130a486ef904f0230e026ea09b2d40089216b07dc69127","codeai/synthesis-receipt.json":"927cb4554c3c5acc90d58981c98ecac2920af65eaea5a4d831dcf0f4cb34b05f","codeai/portfolio.json":"8a54f0b80bd09f2dea44979f8b7fc2a923c3fde249f6c2a0f08a7a803ce68ea1","repair-selection.json":"ee519dc0d491a171f7d02f70203d583981290ceec3e47bd66350e66e24ce7520","r3-archive-audit.json":"bce8eec2bb46e80e2ae69d8ce00ef8ed001d0bc2c368aeb7050b1ce3d2c300ca","inputs-before.json":"34089b6b80237e4dead3e1f3d05e4cb44b251f832388adc307bf5c9ae6e9c035"}
        need(all(hashes[pref+n]==h for n,h in fixed.items()),"R4_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        bind=q("binding.json");cert=q("sandbox.json");m=q("mcp.json");ds=q("inventory.json");term=q("declaration-observations.json")
        need(bind["head"]==R4 and bind["tree"]==R4_TREE and bind["base"]==BASE and bind["base_tree"]==TREE and bind["run"]==R4_RUN and bind["source_sha256"]==R1_SOURCE and z.read(pref+"original-source.lean")==original,"R4_BINDING")
        src=z.read(pref+"candidate-source.lean")
        need(src==(CUR/PIN).read_bytes()==z.read(pref+"codeai/explicit-count-target/candidate-source.lean")==z.read(pref+"codeai/isolated-explicit-count-target/"+str(SOURCE)) and digest(src)==R4_SOURCE and blob(CUR/PIN)==R4_BLOB and len(src.splitlines())==212,"R4_EXACT_SELECTED_SOURCE")
        need(cert["status"]=="QI_V657_R4_SANDBOX_GREEN" and cert["head"]==R4 and cert["run"]==R4_RUN and cert["source_blob"]==R4_BLOB and cert["source_sha256"]==R4_SOURCE and cert["input_stable"] and cert["r3_reobserved"] and cert["preserved_r3_axioms"]==17 and cert["historical_X"]=="HOLD" and not cert["independent_ci"] and not cert["merge_authority"],"R4_SCOPE")
        sel=q("repair-selection.json");native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(sel["status"]=="MCP_GREEN" and sel["selected"]==cert["selected"]=="explicit-count-target" and sel["stable_inputs"] and sel["preserved_corresponding_axiom_sets"] and not sel["merge_authority"] and native["generated_candidate_count"]==1 and not native["merge_authority_granted"] and not native["candidate_selected"] and len(portfolio["candidates"])==1,"R4_SELECTION")
        c=portfolio["candidates"][0]
        need(c["source_blob"]==R4_BLOB and c["source_sha256"]==R4_SOURCE and c["candidate_digest"] in native["generated_candidate_digests"],"R4_CODEAI")
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==inventory(src.decode()) and len(names)==len(set(names))==18 and len(th)==3 and [d["name"] for d in term]==names and all(d["print_observed"] and d["state"]=="standard_axioms_observed" and not d["local_diagnostics"] for d in term),"R4_TERMINAL")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"] and good(issues) and len(aa)==18 and sum(len(v)==3 for v in aa.values())==15 and sum(len(v)==2 for v in aa.values())==3 and all(set(v)<=AX for v in aa.values()),"R4_AXIOMS")
        need(m["passed"] and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()) and all(v["severity"] not in ("error","warning") for v in full["items"]) and cert["mcp"]==m,"R4_MCP")
        old_structured={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json";v=structured(q(fn))
            need(v["warnings"]==[] and normalized(v["axioms"])==aa[n]==m["theorems"][n],"R4_THEOREM:"+n)
            old_structured[fn]=v
        need(len(old_structured)==4,"R4_STRUCTURED")
        dr=q("direct.json");la=q("lake.json");pa=q("parent-audit.json")
        need(dr["passed"] and la["passed"] and dr["exit_code"]==la["build_exit"]==la["import_exit"]==0 and la["inherited_rebuilds"]==[] and cert["direct"]==dr and cert["lake"]==la and cert["parent_audit"]==pa and all(v["passed"] for v in pa.values()),"R4_DIRECT_LAKE")
        for fn in ("direct.log","lake-import.log"):
            log=z.read(pref+fn).decode();a,e=audit(log,NS,names)
            need(a==aa==dr["axioms"]==la["axioms"] and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),"R4_LOG:"+fn)
        need(hashes[pref+"candidate.olean"]==dr["olean_sha256"] and hashes[pref+"import.olean"]==la["olean_sha256"],"R4_OLEAN")
        for label,ns,count in (("N","KUOS.Architecture.QiC60SharedEdgeV656N.",38),("H","KUOS.Architecture.QiC60SharedEdgeV655H.",27)):
            pax=pa[label]["axioms"];a,e=audit(z.read(pref+"parent-"+label+".log").decode(),ns,list(pax))
            need(a==pax and good(e) and len(pax)==count,"R4_PARENT:"+label)
        inp=q("inputs-before.json");cap=q("capsule-reuse.json")
        need(inp==q("inputs-after-mcp.json")==q("inputs-after-direct.json")==q("post-capsule-inputs.json") and len(inp["local"])==1003 and len(inp["external"])==121 and all(q(n)==[] for n in ("after-mcp-differences.json","after-direct-differences.json","post-capsule-differences.json")),"R4_STABLE")
        need(cap["available"]==len(cap["restored"])==52 and cap["overwrite_count"]==0 and not cap["recovery_build_invoked"],"R4_CAPSULE")
        for k,expected in ((1,r4.R1_DIGEST),(2,r4.R2_DIGEST),(3,r4.R3_DIGEST)):
            n=f"v657-r{k}.zip";data=z.read(n);prior=q(f"r{k}-archive-audit.json")
            need(hashes[n]==expected and prior["sha256"]==expected and data==(t/n).read_bytes(),"R4_NESTED:"+n)
            with zipfile.ZipFile(io.BytesIO(data)) as old:
                need(old.testzip() is None and prior["member_sha256"]=={m:digest(old.read(m)) for m in old.namelist()},"R4_NESTED_MEMBERS:"+n)
        need(all(aa[n]==v for n,v in q("r3-archive-audit.json")["preserved_axioms"].items()),"R4_PRESERVED_R3")
        save(out/"r4-archive-audit.json",dict(status="EXACT_R4_SANDBOX_GREEN_REOBSERVED",head=R4,tree=R4_TREE,run=R4_RUN,job=R4_JOB,artifact=R4_ART,sha256=R4_DIGEST,member_sha256=hashes,source_blob=R4_BLOB,source_sha256=R4_SOURCE,axioms=aa,structured_mcp_count=4,runner=rb))
        return src,aa,inp,cert,old_structured


def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV657\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v657-R4-independent","version":"1"}})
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
    print("QI_V657N_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);a=p.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R4 and cmd(CUR,"git","rev-parse",R4+"^{tree}")==R4_TREE,"HEAD")
    need(cmd(CUR,"git","rev-parse",R4+"^")==R3 and cmd(CUR,"git","rev-parse",R3+"^{tree}")==R3_TREE,"R4_PARENT")
    need(blob(CUR/"scripts/qi_v657_r4_codeai_sandbox.py")=="7263ad0af7e5143feb5c15518a8086d27648c65e" and blob(CUR/".github/workflows/qi-v657-r4-sandbox.yml")=="c162900f16d79a2ae5a3b3be079a23acd893c887","FIXED_R4_HARNESS")
    need(blob(CUR/PIN)==R4_BLOB and sha(CUR/PIN)==R4_SOURCE,"FIXED_SELECTED_SOURCE")
    need(cmd(CUR,"git","rev-parse",R3+"^")==R2 and cmd(CUR,"git","rev-parse",R2+"^{tree}")==R2_TREE,"R3_PARENT")
    need(cmd(CUR,"git","rev-parse",R2+"^")==R1 and cmd(CUR,"git","rev-parse",R1+"^{tree}")==R1_TREE,"R2_PARENT")
    need(cmd(CUR,"git","rev-parse",R1+"^")==BASE,"R1_PARENT")
    need(blob(CUR/SOURCE)=="abb75c1f8e6644e0954623154aac388e44cb61a7" and sha(CUR/SOURCE)==R1_SOURCE,"UNCHANGED_LEAN_SOURCE")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1,R2).splitlines())=={"A\t"+s for s in R2_ALLOWED},"R2_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R2,R3).splitlines())=={"A\t"+s for s in R3_ALLOWED},"R3_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R3,R4).splitlines())=={"A\t"+s for s in R4_ALLOWED},"R4_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R4,head).splitlines())=={"A\t"+s for s in INDEPENDENT_ALLOWED},"INDEPENDENT_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in R1_ALLOWED|R2_ALLOWED|R3_ALLOWED|R4_ALLOWED|INDEPENDENT_ALLOWED},"APPEND_ONLY")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"original-source.lean",raw);save(out/"original-inventory.json",ds)
    oldg=replay_r1(out,raw)
    old,old_delta,old_scope,absent=replay_r2(out,raw)
    full,terminal,preserved,r3inputs=replay_r3(out,raw)
    selected,r4axes,r4inputs,r4cert,old_structured=replay_r4(out,raw)
    need(r3inputs==r4inputs and all(r4axes[n]==v for n,v in preserved.items()),"EXACT_HISTORICAL_CHAIN")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),merge_authority=False))
    pa,prior=parent(root,out,"v656n-parent",PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",48296381301,148276772418,"ac8e68639d6d7328da4cd931497d5a0249cb4471",16280388982,227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3","4320455bc8b7b8ed028ac5bb54dc7c680b1e6f8a","4b3230b9bcfef353ba8e70714db7866aea5afc184c6e1b5664100394949e53c7",38,14)
    ha,hprior=parent(root,out,"v655h-parent",HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",48266655091,148173682828,"cdb99e49bca316d5e9fa211f3f3319c39e46a773",16266580215,146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2","e13b84daa9f2d6677baa5a277020d4970f181fcc","2a4c0b9b41f19ecde8a723ec1d15f89b21260653f8d9516bda5506045f4a15a2",27,15)
    g,ext=graph(root,out)
    # Distinguish actual import closure from retained historical certification scope.
    # Preserve all historical inputs, not just those reachable from today's imports.
    need(oldg==dict(local=g,external=sorted(ext)),"EXACT_R1_ACTIVE_GRAPH")
    want={k:dict(v) for k,v in prior.items()}
    need(set(want)==set(hprior),"PARENT_SNAPSHOT_GROUPS")
    for k,v in hprior.items():
        for m,val in v.items():
            need(m not in want[k] or want[k][m]==val,"PARENT_SHARED_INPUT_CONFLICT:"+k+":"+m)
            if m not in want[k]:want[k][m]=val
    historical=set(want["local"])
    active=set(g)
    retained=historical-active
    fresh=active-historical
    need(len(historical)==1001 and len(active)==975 and len(retained)==28 and fresh=={PARENT,HMOD} and set(want["external"])==ext and len(ext)==121,"EXACT_SCOPE_PARTITION")
    need(len(historical|active)==1003,"MONITORED_UNION")
    save(out/"dependency-scope-partition.json",dict(r1_graph_sha256=R1_GRAPH,active_local=sorted(active),historical_only=sorted(retained),new_active=sorted(fresh),active_external=sorted(ext),shared_local=sorted(active&historical),monitored_local=sorted(active|historical),retention="all historical sources and oleans monitored, not claimed as active imports",source_unchanged=True))
    for m in g:want["local"].setdefault(m,None)
    for m in ext:want["external"].setdefault(m,None)
    need(read(out/"dependency-scope-partition.json")==old_scope,"EXACT_R2_SCOPE")
    before=recover_capsule(root,out,want,old,old_delta,old_scope,absent)
    need(before==r3inputs,"R3_EXACT_INPUT_REPLAY")
    save(out/"inputs-before.json",before);save(out/"historical-input-differences.json",[])
    need(set(before["local"])==historical|active and len(before["local"])==1003,"MONITORED_SCOPE_COVERAGE")
    save(out/"scoped-inputs-before.json",dict(active={m:before["local"][m] for m in sorted(active)},historical_only={m:before["local"][m] for m in sorted(retained)}))
    need(all(v["source"] and v["olean"] for v in before["local"].values()) and all(v for k,rows in before.items() if k!="local" for v in rows.values()),"MISSING_DEPENDENCY")
    # A new verified canonical build may change an olean byte sequence;
    # do not admit any changed source or pin, and re-audit both parent axiom inventories.
    for k,rows in prior.items():
        for m,v in rows.items():
            if k=="local":need(before[k][m]["source"]==v["source"],"SOURCE_DRIFT:"+m)
            elif k in ("pins","mathlib_sources","mathlib_blobs"):need(before[k][m]==v,"PIN_DRIFT:"+m)
    for k,rows in hprior.items():
        for m,v in rows.items():
            if k=="local":need(before[k][m]["source"]==v["source"],"H_SOURCE_DRIFT:"+m)
            elif k in ("pins","mathlib_sources","mathlib_blobs"):need(before[k][m]==v,"H_PIN_DRIFT:"+m)
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    # Exact fixed source: no repair generation, selection or CodeAI re-execution.
    need(before==r4inputs and selected==(CUR/PIN).read_bytes(),"R4_EXACT_LIVE_INPUTS")
    label="exact-r4-certified-source";raw=selected;txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,before);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==before and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    retained_axes=mp["axioms"]==r4axes and all(mp["axioms"].get(n)==a for n,a in preserved.items())
    structured_checks={n:structured(read(out/n))==v for n,v in old_structured.items()} if mp["passed"] else {}
    eligible=mp["passed"] and stable and retained_axes and len(structured_checks)==4 and all(structured_checks.values())
    save(out/"independent-mcp-comparison.json",dict(exact_axiom_sets=retained_axes,structured_checks=structured_checks))
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,mcp_passed=mp["passed"],stable_inputs=stable,preserved_corresponding_axiom_sets=retained_axes,preserved_count=17,merge_authority=False))
    receipt.update(r3_reobserved=True,r4_reobserved=True,r4_run=R4_RUN,r4_artifact=R4_ART,selected=label if eligible else None,preserved_r3_axioms=17 if retained_axes else None,preserved_r4_axioms=18 if retained_axes else None,original_source_sha256=R1_SOURCE,source_pin=str(PIN),runner=read(out/"runner-binding.json"),candidate_regenerated=False)
    if not eligible:
        save(out/"sandbox.json",receipt);return 2
    allparents={}
    for label,mod,ns,axes in [("N",PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha)]:
        pf=out/("parent-"+label+".lean");pf.write_text("import "+mod+"\n"+"".join("#print axioms "+ns+n+"\n" for n in axes))
        rc,l,s=run(root,["lake","env","lean",str(pf)],out/("parent-"+label+".log"))
        aa,issues=audit(l,ns,list(axes))
        allparents[label]=dict(passed=rc==0 and aa==axes and good(issues) and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s)
    receipt["parent_audit"]=allparents;save(out/"parent-audit.json",allparents)
    if all(x["passed"] for x in allparents.values()):
        dst=out/"candidate.olean";rc,l,s=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(l,NS,names)
        d=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and dst.is_file() and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        receipt["direct"]=d;save(out/"direct.json",d)
        if d["passed"]:
            rc,l,s=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,ss=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",l)
            inherited=sorted(set(built)&set(g));ole=root/".lake/build/lib/lean"/module_path(MOD)
            la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and ole.is_file() and MOD in built and not inherited and not re.search(r"(?m)^.*(?:error|warning):",l+"\n"+il),axioms=aa,issues=issues,seconds=s+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
            receipt["lake"]=la;save(out/"lake.json",la)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,before);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    receipt["input_stable"]=stable and not fd and final==before and (root/SOURCE).read_bytes()==raw
    ok=receipt["input_stable"] and all(x["passed"] for x in allparents.values()) and bool(receipt["direct"] and receipt["direct"]["passed"] and receipt["lake"] and receipt["lake"]["passed"])
    if ok:
        need(receipt["mcp"]["axioms"]==r4cert["mcp"]["axioms"] and receipt["mcp"]["theorems"]==r4cert["mcp"]["theorems"] and all(allparents[k]["axioms"]==r4cert["parent_audit"][k]["axioms"] for k in ("N","H")),"INDEPENDENT_EXACT_PARENT_AND_AXES")
        receipt["independent_checks"]=dict(structured_mcp_comparisons=4,direct_olean_equal=receipt["direct"]["olean_sha256"]==r4cert["direct"]["olean_sha256"],import_olean_equal=receipt["lake"]["olean_sha256"]==r4cert["lake"]["olean_sha256"],old_direct_olean=r4cert["direct"]["olean_sha256"],old_import_olean=r4cert["lake"]["olean_sha256"],runner=receipt["runner"])
        receipt["status"]="QI_V657_R4_INDEPENDENT_LEAN_GREEN"
        receipt["independent_ci"]=True
        save(out/"independent.json",receipt)
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
