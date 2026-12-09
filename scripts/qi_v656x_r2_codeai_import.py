#!/usr/bin/env python3
"""Qi v6.56X R2: exact R1 archive replay and native CodeAI single-import repair. All original mathematical bodies and successful axiom sets retained. Historical dependency closure explicit. Candidate MCP before direct Lean/Lake."""
from copy import deepcopy
from dataclasses import asdict
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, zipfile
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
BASE="a33d167471f62553142946bbf980cbc4d7033658"
TREE="3563b9b47217166695fd4bfa4960ed966558cf77"
BRANCH="validation/qi-v656x-r2-codeai-historical-import-20261209"
SCRIPTPATH="scripts/qi_v656x_r2_codeai_import.py"
WF=".github/workflows/qi-v656x-r2-sandbox.yml"
SOURCE=Path("formal/KUOS/Architecture/QiC60WitnessedCrossEdgeHigherTransportV6_56X.lean")
MOD="KUOS.Architecture.QiC60WitnessedCrossEdgeHigherTransportV6_56X"
NS="KUOS.Architecture.QiC60SharedEdgeV656X."
PARENT="KUOS.Architecture.QiC60WeakIncidenceWitnessTransportV6_55W"
PNS="KUOS.Architecture.QiC60SharedEdgeV655W."
PBLOB="3c6370ea961d4553117598cf264a6b8395fa4df5"
PSHA="4bb147a68b3dcfb0a4cb8c679a0f42347ccabf0102c1022cc41d554d41baf803"
POLEAN="12ca57ff08347d4ca059275820c48a59e0b3ed273f2e8ff14f54bb25eaf4f35c"
PHEAD="0596fa0968404851cab2c96f6fe88057589ab76d"
PTREE="72508d06c9b9da78e1e58a52fa136e2c93996f3e"
PRUN=48271117128
PJOB=148188955229
PART=16265919776
PSIZE=196094062
PDIGEST="78a906a2e0ce8b3f1c3ed1f4adf1cf0a20974262d5a751682ff32d6da6baf447"
SPEC=("QiC60WitnessedCrossEdgeHigherTransportV6_56X","5f569209ef0e7212c098c457c799df4f1aa6868f",None,239,24,14,[PARENT])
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
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV656\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==spec[4] and sum(d["kind"]=="theorem" for d in ds)==spec[5] and names==re.findall(r"(?m)^#print axioms ([sS]electedV656\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==spec[6],"INVENTORY")
    return ds

R1_HEAD="8b0e3b980d61488cc96b52f535251d6bacf46d93"
R1_TREE="0654c382be4fd2456fd0699a61804a7ea730d747"
R1_BRANCH="validation/qi-v656x-r1-witnessed-cross-edge-20261209"
R1_RUN=48278014913
R1_JOB=148212777108
R1_ART=16271960078
R1_SIZE=220244985
R1_SHA="e9235ea695f2f4eb25c8c03ee686bea00a12c4ffc348877a2a531e6b3c48956b"
R1_SOURCE="dbf02f7410caef7f1a1b5958f082b8968210ec5e36504a712966231806a36164"
HISTORICAL="KUOS.DependentOriginationC60KuuWitnessedOverlapPathGrothendieckV5_278"
HIST_FIXED={
 "formal/KUOS/DependentOriginationC60KuuTwoActualFaceInterchangeV5_265.lean":"d4207dc24749456f31de0e1ca709dfe0b1bec48d",
 "formal/KUOS/DependentOriginationC60KuuCrossEdgePhysicalOverlapF47V5_277.lean":"34053b0349d7f8f9d085f08d9c91965e2d1d72ae",
 "formal/KUOS/DependentOriginationC60KuuWitnessedOverlapPathGrothendieckV5_278.lean":"1c29120b4b40b3193e00e14b780f1fd0e493e2e9"}
REPAIRED_SPEC=SPEC[:3]+(SPEC[3]+1,SPEC[4],SPEC[5],[PARENT,HISTORICAL])
R1_FIXED={
 "binding.json":"ad4fe2f80c4f706db0435d57f67f76509c05e409c447fa825cf4e7e88a14581e",
 "sandbox.json":"fa8d40f0c402a4fd4a0cbc14dbb80f841fa3aa095660b664af3bc9f95dc4278e",
 "original-source.lean":R1_SOURCE,
 "attempts/original/candidate-source.lean":R1_SOURCE,
 "attempts/original/declaration-observations.json":"f2a71f665b470135478c97c12e7a347d0f63ada52ec2203df9cf5bc9ad40237b",
 "attempts/original/mcp-full.json":"f6b86430022a9926499b2ae17d711ef5159b87d571d06aca052c4dfaf48aaf59",
 "attempts/original/mcp.json":"2930d0f7bfd4f432094c6acca0e9ddcd6b6c045be96cbaf65e3e017d5f071043",
 "attempts/original/inventory.json":"32327c58a2c8e0271843325303697e26db3f7d786c65a66aa1a4a4eebb250c5b",
 "inputs-before.json":"89f163438386336eb68bbc09cfe866c0c71f0ae1ed3327569d0684119fd2ea4e",
 "attempts/original/inputs-after-mcp.json":"89f163438386336eb68bbc09cfe866c0c71f0ae1ed3327569d0684119fd2ea4e",
 "dependency-closure.json":"e53de836c239d41990cdc1992088460e308b5ff9c7693a15d60ee48aa8c5efc3",
 "codeai/observation-receipt.json":"4461a6e5b72204614e842a671f7968656a97cdd31d0c695313d6ae276c3c6799",
 "codeai/portfolio.json":"5e0a0b77b01bd7c954fbfbeaa6bb3c0781f07c60d43f1cbcef5a6178676de240",
 "w-parent-evidence.json":"8d04490d2548f248a51634a654c0d7cbcc97469fe5dfcd908dea2e6be4bc8d1b",
 "repair-selection.json":"d7891b20efa06f13b25a89ff07d193bd0b1a05d6887f54a82fa5bf28846bfbac"}
R1_GOOD={"selectedV656XReanchor","selectedV656XReanchorRoundTrip","selectedV656XCommonWord","selectedV656XRealizeWord","selectedV656XFormalWord","selectedV656XJointWord"}

def r1_archive(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656-r1-original.zip";pref="qi-v656x/"
    r=read(t/"v656-r1-run.json");a=read(t/"v656-r1-artifact.json")
    j=next(x for x in read(t/"v656-r1-jobs.json")["jobs"] if x["id"]==R1_JOB)
    need(r["id"]==R1_RUN and r["head_sha"]==R1_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R1_RUN")
    need(a["id"]==R1_ART and a["workflow_run"]["id"]==R1_RUN and a["workflow_run"]["head_sha"]==R1_HEAD and a["size_in_bytes"]==R1_SIZE and a["digest"]=="sha256:"+R1_SHA and not a["expired"],"R1_ART")
    need(j["head_sha"]==R1_HEAD and j["conclusion"]=="failure" and any(x["name"]=="Preserve every observation including failure without duplicating the dependency capsule" and x["conclusion"]=="success" for x in j["steps"]),"R1_JOB")
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_SHA,"R1_ZIP_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==57 and z.testzip() is None,"R1_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in R1_FIXED.items()),"R1_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        d="attempts/original/"
        b=q("binding.json");cert=q("sandbox.json");m=q(d+"mcp.json");full=structured(q(d+"mcp-full.json"));term=q(d+"declaration-observations.json")
        need(b["head"]==R1_HEAD and b["tree"]==R1_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["source_blob"]==SPEC[1] and b["source_sha256"]==R1_SOURCE and b["run"]==R1_RUN,"R1_BINDING")
        need(z.read(pref+"original-source.lean")==z.read(pref+d+"candidate-source.lean")==original and digest(original)==R1_SOURCE,"R1_SOURCE")
        need(cert["status"]=="HOLD" and cert["head"]==R1_HEAD and cert["stage"]=="actual_mcp" and cert["direct"] is None and cert["lake"] is None and not cert["independent_ci"] and not cert["merge_authority"],"R1_SCOPE")
        need(cert["attempts"]==q("repair-selection.json")["attempts"] and len(cert["attempts"])==1 and cert["attempts"][0]["stable_inputs"] and not cert["attempts"][0]["mcp_passed"],"R1_ATTEMPTS")
        ds=inventory(original.decode(),SPEC);names=[x["name"] for x in ds]
        need(q(d+"inventory.json")==ds and [x["name"] for x in term]==names and len(term)==24 and all(x["print_observed"] for x in term),"R1_TERMINAL")
        need({x["name"] for x in term if x["state"]=="standard_axioms_observed"}==R1_GOOD and sum(x["state"]=="diagnostic_observed" for x in term)==18,"R1_STATES")
        need(not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()),"R1_MCP")
        diagnostics=[x for x in full["items"] if x["severity"] in ("error","warning")]
        need(len(diagnostics)==49,"R1_DIAGNOSTIC_COUNT")
        namespaces=[x for x in diagnostics if x["line"]<37]
        need(len(namespaces)==3 and [x["line"] for x in namespaces]==[20,21,22] and {x["message"] for x in namespaces}=={"unknown namespace "+chr(96)+p.removeprefix("formal/").removesuffix(".lean").replace("/",".")+chr(96) for p in HIST_FIXED},"R1_IMPORT_ROOT_CAUSE")
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),NS,names)
        need(aa==m["axioms"] and not issues["extra"] and not issues["duplicate"] and set(issues["missing"])=={"selectedV656XEdge_surj","selectedV656XSite_exact","selectedV656XActualOverlap","selectedV656XAppendFive","selectedV656XAtRoot_common"},"R1_RAW_AXES")
        prior={k:aa[k] for k in R1_GOOD}
        need(all(set(v)<=AX for v in prior.values()),"R1_GOOD_AXES")
        th=[x for x in term if x["kind"]=="theorem"]
        for i,x in enumerate(th):
            if x["individual"] is not None:
                v=structured(q(d+f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==m["theorems"][x["name"]],"R1_INDIVIDUAL")
        need(len(m["theorems"])==3,"R1_THEOREM_COUNT")
        inp=q("inputs-before.json")
        need(inp==q(d+"inputs-after-mcp.json") and q(d+"after-mcp-differences.json")==[] and len(inp["local"])==1001,"R1_INPUTS")
        need(q("codeai/portfolio.json")["status"]=="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR","R1_NO_REPAIR")
        need(hashes["v656-w-independent.zip"]==PDIGEST and hashes["v654-parent-independent.zip"]==sb.PDIGEST,"R1_PARENT_ARCHIVES")
        # Stage only exact, known archived parent inputs. Keep R1 ZIP immutable.
        stage=("v656-w-independent.zip","v656-w-run.json","v656-w-jobs.json","v656-w-artifact.json",
               "v654-parent-independent.zip","v654-parent-run.json","v654-parent-jobs.json","v654-parent-artifact.json",
               "v654-cache-run.json","v654-cache-artifact.json")
        for n in stage:write(t/n,z.read(n))
        save(out/"r1-archive-audit.json",dict(status="R1_FULL_MCP_IMPORT_OBSTRUCTION_REOBSERVED",head=R1_HEAD,tree=R1_TREE,run=R1_RUN,artifact=R1_ART,sha256=R1_SHA,member_sha256=hashes,all_declarations=len(term),terminal=term,root_diagnostics=namespaces,diagnostic_count=len(diagnostics),preserved_axioms=prior))
        return full,term,prior,inp

def repaired_form(txt):
    line="import "+PARENT+"\n"
    need(txt.startswith(line) and txt.count("import "+HISTORICAL+"\n")==0,"EXACT_IMPORT_ANCHOR")
    return line+"import "+HISTORICAL+"\n"+txt[len(line):]

def stable_guard(original,candidate,spec):
    need(candidate==repaired_form(original),"ONLY_ONE_EXPLICIT_IMPORT_ADDED")
    need([(x["kind"],x["name"]) for x in inventory(original,SPEC)]==[(x["kind"],x["name"]) for x in inventory(candidate,REPAIRED_SPEC)],"DECLARATION_RETENTION")

def bounded_strategies(txt,full,spec):
    need(full["success"] is False and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[],"COMPLETE_R1")
    for p,h in HIST_FIXED.items():need(blob(CUR/p)==h,"HISTORICAL_SOURCE:"+p)
    need(any(x["severity"]=="error" and x["line"]==22 and "unknown namespace" in x["message"] and HISTORICAL in x["message"] for x in full["items"]),"HISTORICAL_IMPORT_DIAG")
    return {"explicit-historical-v5-278-import":repaired_form(txt)}

def extend_inputs(root,out,want,old_graph):
    # Run the exact existing Lean import parser on the two explicit roots.
    helper=out/"ParseExtendedImports.lean";write(helper,sb.PARSER.encode())
    rc,log,sec=run(root,["lake","env","lean","--run",str(helper),str(root/"formal"),PARENT,HISTORICAL],out/"extended-dependency-parser.log")
    need(rc==0,"EXTENDED_IMPORT_PARSER")
    graph={};external=set()
    for l in log.splitlines():
        f=l.split("\t");need(len(f)>=2 and f[0] in ("P","X") and all(sb.VALID.fullmatch(n) for n in f[1:]),"EXTENDED_IMPORT_RECORD:"+l)
        m=f[1];need(m not in graph and m not in external,"EXTENDED_DUPLICATE")
        if f[0]=="P":graph[m]=f[2:]
        else:need(len(f)==2,"EXTENDED_EXTERNAL");external.add(m)
    need(PARENT in graph and HISTORICAL in graph and all(m in graph or m in external for v in graph.values() for m in v),"EXTENDED_CLOSURE")
    need(all(old_graph[m]==d for m,d in graph.items() if m in old_graph),"OLD_IMPORT_GRAPH_CHANGED")
    for p,h in HIST_FIXED.items():need(blob(root/p)==h and p.removeprefix("formal/").removesuffix(".lean").replace("/",".") in graph,"HISTORICAL_FIXED_CLOSURE")
    save(out/"extended-dependency-closure.json",dict(graph=graph,external=sorted(external)))
    old_actual,old_diffs=snapshot(root,want);need(old_actual==want and not old_diffs,"INHERITED_BEFORE_HISTORICAL")
    search=[(root/p).resolve() for p in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if p]
    search.append(Path(cmd(root,"lake","env","lean","--print-prefix"))/"lib/lean")
    def resolved(m):
        return next((p/module_path(m) for p in search if (p/module_path(m)).is_file()),None)
    added=sorted(set(graph)-set(want["local"]))
    missing=[m for m in added if resolved(m) is None]
    # Preparation builds only the existing historical root, never the new candidate.
    # If the exact cached historical closure is already present, reuse it.
    build=None
    if missing:
        rc,log,sec=run(root,["lake","build","+"+HISTORICAL],out/"historical-dependency-build.log")
        built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        build=dict(exit_code=rc,seconds=sec,built_modules=built,inherited_rebuilds=sorted(set(built)&set(want["local"])))
        save(out/"historical-dependency-build.json",build)
        need(rc==0 and not re.search(r"(?m)^.*(?:error|warning):",log),"HISTORICAL_BUILD")
    after,diff=snapshot(root,want);save(out/"inherited-after-historical.json",after);save(out/"inherited-after-historical-differences.json",diff)
    need(after==want and not diff,"INHERITED_AFTER_HISTORICAL")
    extended=deepcopy(want);new={}
    for m in added:
        f=root/"formal"/module_path(m,".lean");o=resolved(m)
        need(f.is_file() and o is not None,"HISTORICAL_MODULE:"+m)
        new[m]=dict(source=sha(f),olean=sha(o));extended["local"][m]=new[m]
    for m in sorted(external-set(want["external"])):
        o=resolved(m);need(o is not None,"EXTENDED_EXTERNAL_MODULE:"+m)
        extended["external"][m]=sha(o)
        f=root/".lake/packages/mathlib"/module_path(m,".lean")
        if f.is_file():
            extended["mathlib_sources"][m]=sha(f);extended["mathlib_oleans"][m]=sha(o)
    actual,diff=snapshot(root,extended)
    need(actual==extended and not diff,"EXTENDED_SNAPSHOT")
    save(out/"extended-inputs-before.json",actual)
    save(out/"extended-dependency-receipt.json",dict(status="EXACT_OLD_INPUTS_AND_HISTORICAL_CLOSURE",inherited_local=len(want["local"]),added_local=new,added_external=sorted(external-set(want["external"])),missing_before=missing,dependency_build=build,parser_seconds=sec,source_closure_roots=[PARENT,HISTORICAL]))
    return extended,actual

def codeai_observe_and_repair(out, original, full, terminal, spec):
    out.mkdir()
    head=R1_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json",*HIST_FIXED)}
    need(repo[target]==original,"REPO_ORIGINAL")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v656-"+spec[0]+"-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="r2",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete actual MCP terminal evaluation before repair","preserve every declaration and mathematical token","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategies are not live model inference"],preserved_invariants=["append-only","same-root","no theorem statement or proof-token change"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1_BRANCH,tree_digest=R1_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies=bounded_strategies(original,full,spec)
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="r2",intent_text="Repair only the three observed unknown namespaces and dependent diagnostics by importing the fixed original v5.278 module, with no mathematical body changes. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(repo),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="r2",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV656\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v656X-R2","version":"1"}})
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
    print("QI_V656_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result



def w_parent(root,out,want,capsule):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656-w-independent.zip"
    r=read(t/"v656-w-run.json");a=read(t/"v656-w-artifact.json");jobs=read(t/"v656-w-jobs.json")["jobs"]
    need(r["id"]==PRUN and r["head_sha"]==PHEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"W_RUN")
    need(a["id"]==PART and a["workflow_run"]["id"]==PRUN and a["workflow_run"]["head_sha"]==PHEAD and a["size_in_bytes"]==PSIZE and a["digest"]=="sha256:"+PDIGEST and not a["expired"],"W_ART")
    j=next(x for x in jobs if x["id"]==PJOB)
    need(j["head_sha"]==PHEAD and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"]),"W_JOB")
    need(p.stat().st_size==PSIZE and sha(p)==PDIGEST,"W_ZIP_BYTES")
    pref="qi-v655-W/"
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==105 and z.testzip() is None,"W_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        def q(n):return json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(hashes[pref+"independent.json"]=="2c622ced29de06db69743eb41ebcc81438423805751d8def5c8e6ba88f66e182" and cert["status"]=="QI_V655_W_R4_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==PRUN and cert["independent_ci"] and not cert["merge_authority"] and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["input_stable"],"W_CERT")
        src=root/"formal"/module_path(PARENT,".lean")
        need(blob(src)==PBLOB and sha(src)==PSHA and src.read_bytes()==z.read(pref+"candidate-source.lean"),"W_SOURCE")
        inp=q("inputs-before.json")
        need(inp==want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and all(q(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"W_INPUTS")
        m=q("mcp.json");dr=q("direct.json");la=q("lake.json");ds=q("inventory.json");names=[x["name"] for x in ds];th=[x["name"] for x in ds if x["kind"]=="theorem"]
        axes=m["axioms"];need(len(names)==len(set(names))==47 and len(th)==13 and set(axes)==set(names) and all(set(v)==AX for v in axes.values()) and axes==dr["axioms"]==la["axioms"] and m["passed"] and dr["passed"] and la["passed"] and la["inherited_rebuilds"]==[] and cert["mcp"]==m and cert["direct"]==dr and cert["lake"]==la,"W_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,names)
        need(aa==axes and good(issues) and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()) and all(x["severity"] not in ("error","warning") for x in full["items"]),"W_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==m["theorems"][n],"W_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            l=z.read(pref+n).decode();aa,e=audit(l,PNS,names)
            need(aa==axes and good(e) and not re.search(r"(?m)^.*(?:error|warning):",l),"W_LOG:"+n)
        need(cert["independent_checks"]["structured_mcp_comparisons"]==14 and cert["independent_checks"]["direct_olean_equal"] and cert["independent_checks"]["import_olean_equal"] and cert["independent_checks"]["runner"]["runner_id"]==1000447346 and cert["independent_checks"]["runner"]["old_runner_id"]==1000447340,"W_INDEPENDENT_RUNNER")
        need(hashes[pref+"candidate.olean"]==dr["olean_sha256"] and hashes[pref+"import.olean"]==POLEAN==la["olean_sha256"],"W_OLEAN")
        need(PARENT not in want["local"] and PARENT not in capsule,"W_NEW_PARENT")
        want=dict(want);want["local"]=dict(want["local"],**{PARENT:dict(source=PSHA,olean=POLEAN)})
        capsule=dict(capsule);capsule[PARENT]=z.read(pref+"import.olean")
        save(out/"w-parent-evidence.json",dict(status="W_R4_INDEPENDENT_REOBSERVED",run=PRUN,job=PJOB,head=PHEAD,artifact=PART,sha256=PDIGEST,member_sha256=hashes,source_sha256=PSHA,axioms=axes,capsule_available=len(capsule)))
        return want,capsule,names,axes

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    h=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==h and cmd(CUR,"git","rev-parse","HEAD^")==R1_HEAD,"RESEARCH_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1_HEAD,h).splitlines())=={"A\t"+x for x in (SCRIPTPATH,WF)},"APPEND_ONLY")
    need(blob(CUR/SOURCE)==SPEC[1],"CANDIDATE_BLOB")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();need(len(txt.splitlines())==SPEC[3],"SOURCE_LINES")
    ds=inventory(txt,SPEC);write(out/"original-source.lean",raw)
    save(out/"binding.json",dict(head=h,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=SPEC[1],source_sha256=digest(raw),merge_authority=False))
    full,terminal,prior_axes,prior_inputs=r1_archive(out,raw)
    queue=codeai_observe_and_repair(out/"codeai",txt,full,terminal,SPEC)
    need(len(queue)==1,"NATIVE_IMPORT_PORTFOLIO")
    want,cap,_,_=sb.parent_evidence(root,out)
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    want,cap,pnames,pax=w_parent(root,out,want,cap)
    before=sb.restore_dependencies(root,out,want,cap)
    need(before==prior_inputs,"R1_R2_INHERITED_INPUTS")
    want,before=extend_inputs(root,out,want,graph)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    def stable_inputs():
        now,diff=snapshot(root,want)
        return now,diff,now==before and not diff
    attempts=[];selected=None;mp=None
    while queue:
        label,raw=queue.pop(0);d=out/"attempts"/label;d.mkdir(parents=True)
        ds=inventory(raw.decode(),REPAIRED_SPEC);write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds);write(target,raw)
        mp=evaluate_mcp(root,ds,raw.decode(),d)
        mid,md,stable=stable_inputs();stable=stable and sha(target)==digest(raw)
        save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
        attempts.append(dict(proposal_id=label,source_blob=blob(target),source_sha256=digest(raw),mcp_passed=mp["passed"],stable_inputs=stable,coverage=mp["full_coverage"]))
        preserved=all(mp["axioms"].get(n)==ax for n,ax in prior_axes.items())
        attempts[-1]["preserved_r1_axiom_sets"]=preserved
        if mp["passed"] and stable and preserved:
            selected=label
            for f in d.iterdir():
                if f.is_file():write(out/f.name,f.read_bytes())
            break
        need(stable and not ole.exists(),"FAILED_ATTEMPT_MUTATION")
        target.unlink()
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if selected else "HOLD",selected=selected,attempts=attempts,merge_authority=False))
    if selected is None:
        save(out/"sandbox.json",dict(status="HOLD",head=h,stage="actual_mcp",attempts=attempts,direct=None,lake=None,independent_ci=False,merge_authority=False));return 2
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
    final,fd,stable=stable_inputs();save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=stable and sha(target)==digest(raw)
    ok=bool(mp["passed"] and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(r1_reobserved=True,r1_run=R1_RUN,r1_artifact=R1_ART,preserved_r1_axiom_sets=len(prior_axes),historical_import=HISTORICAL,status="QI_V656X_R2_SANDBOX_GREEN" if ok else "HOLD",head=h,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(target),source_sha256=digest(raw),selected=selected,source_lines=len(raw.decode().splitlines()),declarations=len(names),theorems=SPEC[5],mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,w_independent_reobserved=True,independent_ci=False,merge_authority=False,cross_edge_comparison="SUPPLIED_TYPED_WITNESSES_ONLY",arbitrary_F47_lift="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
