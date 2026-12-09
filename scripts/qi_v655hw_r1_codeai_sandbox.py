#!/usr/bin/env python3
"""Append-only v6.55 H/W first observations with actual MCP.
The two original candidates are byte-bound. Reuse the certified v6.53
parent chain and the exact v6.54 harness. Native CodeAI receives complete
terminal evidence; only bounded, evidence-matched comment repairs are
automatically proposed in this R1. Unsupported failures remain HOLD.
No theorem statement, import, proof token, pin, root, or main mutation.
Direct Lean and Lake only after actual full MCP plus all individual
theorems are GREEN; no independent/merge authority."""
from copy import deepcopy
from dataclasses import asdict
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time
from pathlib import Path

CUR=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(CUR))
sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"))
import qi_v654_r1_sandbox as sb
from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
    SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal)
need,read,save,sha,cmd,blob=sb.need,sb.read,sb.save,sb.sha,sb.cmd,sb.blob
audit,good,structured,normalized=sb.audit,sb.good,sb.structured,sb.normalized
run,digest,module_path,snapshot=sb.run,sb.digest,sb.module_path,sb.snapshot
AX=sb.AX
BASE,TREE=sb.BASE,sb.TREE
BRANCH="validation/qi-v655hw-r1-native-codeai-mcp-20261209"
SCRIPTPATH="scripts/qi_v655hw_r1_codeai_sandbox.py"
WF=".github/workflows/qi-v655hw-r1-codeai-sandbox.yml"
ARCH="formal/KUOS/Architecture/"
PARENT="KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26"
FIXED={
 "H":("QiC60SharedEdgeRawRecoveryBoundaryV6_55H","a06054eeacbaa4b0acc874f09b63e86ac502147f","11d7cb2abd19513a849743690e0f81d8d362068b0f16bbfcd1cc42fc43f2e1df",266,27,15,[PARENT,"Mathlib.Tactic"]),
 "W":("QiC60WeakIncidenceWitnessTransportV6_55W","a5b396dd7898b0c462ddbfc8df922024e687a299","397f85321fca7ac1057a75b979616fbbc9c2f17a45de81dd272030d5b885bca1",461,47,13,[PARENT])}
NATIVE={
 "runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
 "runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
 "runtime/kuuos_codeai_autonomous_structured_edit_types_v0_1.py":"7633194d0626045b6d6a2a04822fee4a5aa39f03",
 "runtime/kuuos_codeai_autonomous_structured_edit_provider_v0_1.py":"ae823019fdc8b638189570f2f53c3674f74d181d"}

def write(path,raw):
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("xb") as f:f.write(raw)
def fixture(n):return read(CUR/"examples"/n)
def inventory(txt, spec):
    masked=without_comments_strings(txt)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",masked),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV655\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==spec[4] and sum(d["kind"]=="theorem" for d in ds)==spec[5] and names==re.findall(r"(?m)^#print axioms ([sS]electedV655\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==spec[6],"INVENTORY")
    return ds
def stable_guard(original, candidate, spec):
    need(re.sub(r"\s+"," ",without_comments_strings(original)).strip()==re.sub(r"\s+"," ",without_comments_strings(candidate)).strip(),"PROOF_TOKEN_RETENTION")
    need([(x["kind"],x["name"]) for x in inventory(original,spec)]==[(x["kind"],x["name"]) for x in inventory(candidate,spec)],"BOUNDARY_RETENTION")
def bounded_strategies(txt, full, spec):
    # R5 exact observed parser pattern: a declaration doc comment
    # immediately preceding a universe command. Never guess a proof.
    if full.get("partial") or full.get("timed_out") or full.get("failed_dependencies"):return {}
    lines=txt.splitlines(keepends=True)
    edits=[]
    for d in full.get("items",[]):
        if d.get("severity") not in ("error","warning") or d.get("message")!="unexpected token 'universe'; expected 'lemma'":continue
        k=d["line"]-1
        if not 0<=k<len(lines) or not lines[k].lstrip().startswith("universe "):continue
        before="".join(lines[:k])
        m=re.search(r"/--(?:(?!-/).)*-/\s*$",before,re.S)
        if m and "/-" not in m.group()[3:]:edits.append(m.start())
    if not edits:return {}
    a=txt
    for k in sorted(set(edits),reverse=True):a=a[:k]+a[k:].replace("/--","/-",1)
    stable_guard(txt,a,spec)
    return {"observed-doc-comment-kind":a}

def codeai_observe_and_repair(out, original, full, terminal, spec):
    out.mkdir()
    head=os.environ["GITHUB_SHA"]; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json")}
    need(repo[target]==original,"REPO_ORIGINAL")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v655-"+spec[0]+"-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="r1",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete actual MCP terminal evaluation before repair","preserve every declaration and mathematical token","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategies are not live model inference"],preserved_invariants=["append-only","same-root","no theorem statement or proof-token change"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=BRANCH,tree_digest=cmd(CUR,"git","rev-parse","HEAD^{tree}"),dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies=bounded_strategies(original,full,spec)
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="r1",intent_text="Repair only the observed Lean parser obstruction. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(repo),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="r1",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        stable_guard(original,raw.decode(),spec);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV655\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v655-R1","version":"1"}})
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
    print("QI_V655_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result


def main():
    global SOURCE,MOD,NS
    p=argparse.ArgumentParser();p.add_argument("--candidate",choices=FIXED,required=True);p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    spec=FIXED[x.candidate];SOURCE=Path(ARCH+spec[0]+".lean");MOD="KUOS.Architecture."+spec[0];NS="KUOS.Architecture.QiC60SharedEdgeV655"+x.candidate+"."
    root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]; need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==BASE,"RESEARCH_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    allowed={ARCH+s[0]+".lean" for s in FIXED.values()}|{SCRIPTPATH,WF}
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+p for p in allowed},"APPEND_ONLY")
    for s in FIXED.values():need(blob(CUR/(ARCH+s[0]+".lean"))==s[1] and sha(CUR/(ARCH+s[0]+".lean"))==s[2],"SOURCE_BYTES")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    original=(CUR/SOURCE).read_bytes();txt=original.decode();need(len(txt.splitlines())==spec[3],"SOURCE_LINES");inventory(txt,spec)
    write(out/"original-source.lean",original)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),candidate=x.candidate,source_blob=spec[1],source_sha256=spec[2],merge_authority=False))
    want,capsule,pnames,pax=sb.parent_evidence(root,out)
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(PARENT in want["local"],"PARENT_NOT_CERTIFIED")
    before=sb.restore_dependencies(root,out,want,capsule)
    # The H original imports Mathlib.Tactic in addition to the certified Qi
    # closure. Bind that exact pinned import, never silently weaken imports.
    extra={}
    search=[(root/v).resolve() for v in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if v]
    for m in spec[6]:
        if m not in want["local"] and m not in want["external"]:
            paths=[v/module_path(m) for v in search if (v/module_path(m)).is_file()]
            need(len(paths)>0,"EXTRA_IMPORT:"+m);extra[str(paths[0])]=sha(paths[0])
    save(out/"extra-imports.json",extra)
    def check_inputs():
        actual,diffs=snapshot(root,want)
        return actual,diffs,bool(actual==before and not diffs and all(sha(Path(k))==v for k,v in extra.items()))
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    attempts=[]; selected=None; mp=None; ds=None; raw=None
    queue=[("original",original)]
    while queue:
        label,raw=queue.pop(0);d=out/"attempts"/label;d.mkdir(parents=True)
        ds=inventory(raw.decode(),spec);write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds);write(target,raw)
        mp=evaluate_mcp(root,ds,raw.decode(),d)
        mid,md,stable=check_inputs();save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
        stable=stable and sha(target)==digest(raw)
        attempts.append(dict(proposal_id=label,source_blob=blob(target),source_sha256=digest(raw),mcp_passed=mp["passed"],stable_inputs=stable,coverage=mp["full_coverage"]))
        if mp["passed"] and stable:
            selected=label
            for f in d.iterdir():
                if f.is_file():write(out/f.name,f.read_bytes())
            break
        need(stable and not ole.exists(),"FAILED_ATTEMPT_MUTATION")
        target.unlink() # only disposable copy; original and all observations retained.
        cov=mp["full_coverage"]
        if label=="original" and cov and not cov.get("partial") and not cov.get("timed_out") and not cov.get("failed_dependencies") and (d/"mcp-full.json").exists():
            full=structured(read(d/"mcp-full.json"));terminal=read(d/"declaration-observations.json")
            need(len(terminal)==spec[4],"TERMINAL_OBSERVATION_COUNT")
            queue.extend(codeai_observe_and_repair(out/"codeai",txt,full,terminal,spec))
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if selected else "HOLD",selected=selected,attempts=attempts,merge_authority=False))
    if selected is None:
        save(out/"sandbox.json",dict(status="HOLD",head=head,candidate=x.candidate,stage="actual_mcp",attempts=attempts,direct=None,lake=None,independent_ci=False,merge_authority=False));return 2
    names=[d["name"] for d in ds]; need(sha(target)==digest(raw),"SELECTED_SOURCE")
    # Re-audit the fixed immediate Qi parent after the candidate MCP gate.
    parent_src=root/"formal"/module_path(PARENT,".lean")
    parent_prints=re.findall(r"(?m)^#print axioms ([A-Za-z_]\w*)\s*$",parent_src.read_text())
    need(parent_prints,"PARENT_AUDIT_NAMES")
    pf=out/"parent-audit.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV626."+n+"\n" for n in parent_prints))
    rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
    aa,ee=audit(log,"KUOS.Architecture.QiC60SharedEdgeV626.",parent_prints)
    pa=dict(passed=rc==0 and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,seconds=sec);save(out/"parent-audit.json",pa)
    direct=lake=None
    if pa["passed"]:
        dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
        aa,ee=audit(log,NS,names)
        direct=dict(passed=rc==0 and good(ee) and aa==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
        if direct["passed"]:
            rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,ee=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
            lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(ee) and aa==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=aa,issues=ee,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
            save(out/"lake.json",lake)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd,stable=check_inputs();save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=stable and sha(target)==digest(raw)
    ok=bool(mp["passed"] and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V655_"+x.candidate+"_R1_SANDBOX_GREEN" if ok else "HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),candidate=x.candidate,source_blob=blob(target),source_sha256=digest(raw),selected=selected,source_lines=len(raw.decode().splitlines()),declarations=len(names),theorems=spec[5],mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,independent_ci=False,merge_authority=False,hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
