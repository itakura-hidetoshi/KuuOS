#!/usr/bin/env python3
"""v6.56N R1, distinct append-only alternative after historical axiom
obstruction. Replay R1/R2 evidence, admit the authored native source
through native CodeAI ADD, then run actual MCP over every declaration.
No alteration or certification of the historical X candidate."""
from copy import deepcopy
from dataclasses import asdict
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, zipfile
from pathlib import Path
import qi_v656x_r2_codeai_import as hist
CUR=hist.CUR
sb=hist.sb
need,read,save,sha,cmd,blob=hist.need,hist.read,hist.save,hist.sha,hist.cmd,hist.blob
audit,good,structured,normalized=hist.audit,hist.good,hist.structured,hist.normalized
run,digest,module_path,snapshot=hist.run,hist.digest,hist.module_path,hist.snapshot
obs,synth,seal,canonical_digest=hist.obs,hist.synth,hist.seal,hist.canonical_digest
SOURCE_RECEIPT_DIGEST_FIELD=hist.SOURCE_RECEIPT_DIGEST_FIELD
CANDIDATE_DIGEST_FIELD=hist.CANDIDATE_DIGEST_FIELD
write,fixture=hist.write,hist.fixture
NATIVE,AX=hist.NATIVE,hist.AX
BASE,TREE=hist.BASE,hist.TREE
PARENT,PNS=hist.PARENT,hist.PNS
R2_HEAD="a0801eef2db93adaa6a0e76c5bff63892a67f648"
R2_TREE="07ca2ba6ffad49bdf5c5c361991a958ae8070ed1"
R2_BRANCH="validation/qi-v656x-r2-codeai-historical-import-20261209"
R2_RUN=48283269626
R2_JOB=148231168690
R2_ART=16272239145
R2_SIZE=221641998
R2_SHA="c42c80b99c72827fa7c77d0f21cf49d95ebab4c876e83aac2fe2fc9031b54802"
R2_MEMBER_HASHES={"binding.json":"e5863157074b908ced50b696ba3bca812cba92ac2af7ff3fac67bc48022b1623","sandbox.json":"45e2f9e008ac1d95c8918a023be5e6df8f413308e82f11d559bc60d95f977ab3","r1-archive-audit.json":"43768074e649efee76aae9c4ec61688a765e62ac88bc3a453db946e11fe15358","codeai/synthesis-receipt.json":"f1f33193e04eda85cb6842fc155416a555d31ecf315ec13e2208f30019f09fce","extended-inputs-before.json":"e227268e9bb8a3a639d01039adab1f927cb7fd10b1829a5a649ad33c0368f85c","attempts/explicit-historical-v5-278-import/mcp-full.json":"d6f0d478e0b9bc4084985f434c3b6756d9c1f019dfddf31e3beda30b4482c7d4","attempts/explicit-historical-v5-278-import/declaration-observations.json":"668ff79763e78b07d596c1564131d07ec8006cafd6be15dd57b7008c4a589afb","attempts/explicit-historical-v5-278-import/mcp.json":"0e0e559faba0da7b19a3a553eae3501eeeee51e9ae94c3548a94dc6044a08fa0","attempts/explicit-historical-v5-278-import/candidate-source.lean":"2da4fe56f9a1447d59f8da3b02f3e2413d7c7d429a888c3c2c9d0c5fdac2b9e9"}
FORBIDDEN_INHERITED={"pentagonalSlotIndex_bijective._native.native_decide.ax_1_1",*("pentagonalSlotIndex_next._native.native_decide.ax_1_"+str(i) for i in range(1,6))}
SOURCE=Path("formal/KUOS/Architecture/QiC60NativeWitnessedHigherTransportV6_56N.lean")
MOD="KUOS.Architecture.QiC60NativeWitnessedHigherTransportV6_56N"
NS="KUOS.Architecture.QiC60SharedEdgeV656N."
SCRIPTPATH="scripts/qi_v656n_r1_codeai_alternative.py"
WF=".github/workflows/qi-v656n-r1-sandbox.yml"
SPEC=("QiC60NativeWitnessedHigherTransportV6_56N","236abe2018fd7a16bc3726980bff771458d49606",None,346,38,14,[PARENT,"Kuu.F112.Overlap"])

def inventory(txt,spec):return hist.inventory(txt,spec)

def replay_r2(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656-r2-original.zip";pref="qi-v656x/"
    r=read(t/"v656-r2-run.json");a=read(t/"v656-r2-artifact.json")
    j=next(x for x in read(t/"v656-r2-jobs.json")["jobs"] if x["id"]==R2_JOB)
    need(r["id"]==R2_RUN and r["head_sha"]==R2_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R2_RUN")
    need(a["id"]==R2_ART and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2_HEAD and a["size_in_bytes"]==R2_SIZE and a["digest"]=="sha256:"+R2_SHA and not a["expired"],"R2_ART")
    need(j["head_sha"]==R2_HEAD and j["conclusion"]=="failure","R2_JOB")
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_SHA,"R2_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==69 and z.testzip() is None,"R2_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in R2_MEMBER_HASHES.items()),"R2_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        d="attempts/explicit-historical-v5-278-import/"
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json")
        need(b["head"]==R2_HEAD and b["tree"]==R2_TREE and b["base"]==BASE and b["run"]==R2_RUN and b["source_blob"]==hist.SPEC[1] and z.read(pref+"original-source.lean")==original,"R2_BINDING")
        need(cert["status"]=="HOLD" and cert["head"]==R2_HEAD and cert["stage"]=="actual_mcp" and cert["direct"] is None and cert["lake"] is None and not cert["merge_authority"] and not cert["independent_ci"],"R2_SCOPE")
        need(cert["attempts"]==sel["attempts"] and len(sel["attempts"])==1 and sel["selected"] is None and sel["attempts"][0]["stable_inputs"] and sel["attempts"][0]["preserved_r1_axiom_sets"],"R2_ATTEMPT")
        source=z.read(pref+d+"candidate-source.lean")
        need(source==hist.repaired_form(original.decode()).encode()==z.read(pref+"codeai/explicit-historical-v5-278-import/candidate-source.lean"),"R2_EXACT_IMPORT")
        term=q(d+"declaration-observations.json");full=structured(q(d+"mcp-full.json"));m=q(d+"mcp.json")
        ds=hist.inventory(source.decode(),hist.REPAIRED_SPEC);names=[x["name"] for x in ds]
        need([x["name"] for x in term]==names and len(term)==24 and all(x["print_observed"] for x in term),"R2_TERMINAL")
        need(not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()),"R2_COVERAGE")
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),hist.NS,names)
        need(aa==m["axioms"] and not issues["missing"] and not issues["extra"] and not issues["duplicate"],"R2_RAW_AXES")
        clean={n:v for n,v in aa.items() if set(v)<=AX}
        affected={n:v for n,v in aa.items() if set(v)-AX}
        need(set(clean)==hist.R1_GOOD and len(affected)==18 and all(FORBIDDEN_INHERITED<=set(v) and set(v)<=AX|FORBIDDEN_INHERITED|{"sorryAx"} for v in affected.values()),"R2_INHERITED_AXES")
        bad={x["name"] for x in term if x["local_diagnostics"]}
        need(bad=={"selectedV656XNativeSites_exact","selectedV656XAppendFive"} and {n for n,v in affected.items() if "sorryAx" in v}==bad,"R2_DIRECT_ERRORS")
        for i,x in enumerate(v for v in term if v["kind"]=="theorem"):
            if x["individual"] is not None:
                v=structured(q(d+f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==clean[x["name"]],"R2_CLEAN_THEOREM")
        need(q("extended-inputs-before.json")==q(d+"inputs-after-mcp.json") and q(d+"after-mcp-differences.json")==[],"R2_STABLE_EXTENDED")
        need(hashes["v656-r1-original.zip"]==hist.R1_SHA,"R1_NESTED")
        for n in ("v656-r1-original.zip","v656-r1-run.json","v656-r1-jobs.json","v656-r1-artifact.json"):write(t/n,z.read(n))
        save(out/"r2-archive-audit.json",dict(status="EXACT_R2_HISTORICAL_AXIOM_OBSTRUCTION",run=R2_RUN,job=R2_JOB,artifact=R2_ART,sha256=R2_SHA,member_sha256=hashes,terminal=term,forbidden_inherited=sorted(FORBIDDEN_INHERITED),affected=affected,clean=clean,direct_errors=sorted(bad)))
        return full,term,clean,q("inputs-before.json")

def admit_alternative(out, original, full, terminal, spec):
    out.mkdir()
    head=R2_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (str(hist.SOURCE),"lean-toolchain","lake-manifest.json",*hist.HIST_FIXED,"formal/Kuu/F112/Overlap.lean","formal/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.lean")}
    need(target not in repo and repo[str(hist.SOURCE)]==(CUR/hist.SOURCE).read_text(),"R2_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v656-"+spec[0]+"-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r1",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete R2 actual terminal evaluation; preserve inherited historical axiom obstruction","append separate native-carrier alternative; retain original X source and all historical evidence","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategies are not live model inference"],preserved_invariants=["append-only","same-root","no modification or weakening of original X declarations; new N scope separately stated"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R2_BRANCH,tree_digest=R2_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R2_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"native-existing-overlap-alternative":original}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r1",intent_text="R2 imports succeed but 18 declarations inherit six historical native evaluation axioms. Admit a separately named native alternative using existing SharedSite and Quiver.Path Edge, preserving exact original X source, all evidence, actual geometry and noncommutative obstructions. Do not claim equivalence of old F108/F47 source types. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r1",edits=[dict(path=target,operation="add",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["added_paths"]==[target] and p["modified_paths"]==[],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        need(not (work/target).exists(),"APPEND_ONLY_ALTERNATIVE")
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==original,"EXACT_ALTERNATIVE");inventory(raw.decode(),spec);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV656\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v656N-R1","version":"1"}})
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
    print("QI_V656N_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result



def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R2_HEAD,"NEW_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R2_HEAD,head).splitlines())=={"A\t"+p for p in (str(SOURCE),SCRIPTPATH,WF)},"APPEND_ONLY")
    need(blob(CUR/hist.SOURCE)==hist.SPEC[1] and blob(CUR/SOURCE)==SPEC[1],"OLD_NEW_SOURCE")
    need(blob(CUR/"scripts/qi_v656x_r2_codeai_import.py")=="06f6711eabca93eb8b1918cb43177a4ca2d98340","FIXED_R2_CODE")
    need(blob(root/"formal/Kuu/F112/Overlap.lean")=="d8dfd87c5003c80999af0f5f3634c284bbcb30b6","EXACT_NATIVE_OVERLAP")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();need(len(txt.splitlines())==SPEC[3],"SOURCE_LINES")
    ds=inventory(txt,SPEC);write(out/"original-source.lean",raw)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=SPEC[1],source_sha256=digest(raw),historical_x_source_blob=hist.SPEC[1],merge_authority=False))
    orig=(CUR/hist.SOURCE).read_bytes()
    full,term,clean,prior_inputs=replay_r2(out,orig)
    _,_,r1_axes,r1_inputs=hist.r1_archive(out,orig)
    need(clean==r1_axes and prior_inputs==r1_inputs,"R1_R2_CLEAN_SCOPE")
    queue=admit_alternative(out/"codeai",txt,full,term,SPEC)
    need(len(queue)==1 and queue[0][1]==raw,"NATIVE_ADD_PORTFOLIO")
    want,cap,_,_=sb.parent_evidence(root,out)
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    want,cap,pnames,pax=hist.w_parent(root,out,want,cap)
    before=sb.restore_dependencies(root,out,want,cap)
    need(before==prior_inputs and "Kuu.F112.Overlap" in want["local"] and len(want["local"])==1001,"EXACT_NATIVE_CLOSURE")
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    label,raw=queue[0];d=out/"attempts"/label;d.mkdir(parents=True)
    write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds);write(target,raw)
    mp=evaluate_mcp(root,ds,raw.decode(),d)
    mid,md=snapshot(root,want);save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
    stable=not md and mid==before and sha(target)==digest(raw)
    retained=all(mp["axioms"].get(n.replace("V656X","V656N"))==v for n,v in clean.items())
    eligible=bool(mp["passed"] and stable and retained)
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,mcp_passed=mp["passed"],stable_inputs=stable,preserved_corresponding_axiom_sets=retained,merge_authority=False))
    if not eligible:
        save(out/"sandbox.json",dict(status="HOLD",head=head,stage="actual_mcp",mcp=mp,stable_inputs=stable,preserved_corresponding_axiom_sets=retained,direct=None,lake=None,historical_X="HOLD",independent_ci=False,merge_authority=False));return 2
    for f in d.iterdir():
        if f.is_file():write(out/f.name,f.read_bytes())
    names=[d["name"] for d in ds]
    pf=out/"parent-audit.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
    rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
    aa,ee=audit(log,PNS,pnames)
    pa=dict(passed=rc==0 and aa==pax and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,seconds=sec);save(out/"parent-audit.json",pa)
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
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=stable and not fd and final==before and sha(target)==digest(raw)
    ok=bool(eligible and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V656N_R1_SANDBOX_GREEN" if ok else "HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(target),source_sha256=digest(raw),selected=label,source_lines=len(raw.decode().splitlines()),declarations=len(names),theorems=SPEC[5],mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,r1_r2_reobserved=True,historical_X="HOLD",independent_ci=False,merge_authority=False,all_edges_native_paths="PROVED" if ok else "NOT_CERTIFIED",higher_transport="SUPPLIED_TYPED_WITNESSES_ONLY",arbitrary_F47_lift="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
