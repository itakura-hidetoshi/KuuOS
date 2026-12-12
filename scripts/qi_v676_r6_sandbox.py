"""Qi v6.76 R6: actual higher bifunctor and obstruction preservation candidate."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v676_mcp_helper as h
import qi_v675_parent as old
BASE="cf3b8520b860678f4c0a6f7692124e187ffb11cf"
TREE="fbf0606f6fa1137ca9f7791b2dbe0507b3feb30f"
MOD="KUOS.Architecture.QiC60StrictKuuHigherBifunctorObstructionV6_76"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV676."
PARENT="KUOS.Architecture.QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75"
PNS="KUOS.Architecture.QiC60SharedEdgeV675."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="442184a53236695da79eb8b68088bf8ce148fa23"
PBLOB="642ae38d31732e1a7afa8d32c1b245f724d71c17"
PSHA="33b9637a9bcab2d86cbb278cd2b7fc247b63829f2c417f3f9cd14a28b41200d8"
POLE="a1f3f55971adafb036630de7d9679b8aed67ba1f8a5c62cc25ce03e9995a81d2"
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV676\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV676\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds


def parent(root,out):
    archive=T/"v675-independent.zip"
    dg="d3a745b753b21f1abb0b6e26bc62958a3d85a79e968a8e2abcb615bbe61de213"
    rm=read(T/"v675-independent-run.json");am=read(T/"v675-independent-artifact.json")
    need(rm["id"]==48935734192 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16600359601 and am["workflow_run"]["id"]==48935734192 and am["workflow_run"]["head_sha"]==PHEAD and am["size_in_bytes"]==99101433 and am["digest"]=="sha256:"+dg and not am["expired"],"PARENT_ART")
    need(archive.stat().st_size==99101433 and sha(archive)==dg,"PARENT_BYTES")
    pref="qi-v675/"
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==261 and z.testzip() is None,"PARENT_CRC")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(digest(b("independent.json"))=="e8097983c68399c7a27399e226e3eab593f972024c67b4776b286e5d723a4f4d" and cert["status"]=="QI_V675_R2_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==48935734192 and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and not cert["merge_authority"],"PARENT_CERT")
        need(len(cert["independent_checks"])==10 and all(cert["independent_checks"].values()) and cert["binary_observations"]["direct_olean_equal"] and cert["binary_observations"]["import_olean_equal"],"PARENT_CHECKS")
        rr=q("runner-binding.json");need(rr["distinct"] and rr["sandbox_runner"]==1000448919 and rr["independent_runner"]==1000448923,"PARENT_RUNNERS")
        raw=b("candidate-source.lean");ole=b("import.olean")
        ps=root/"formal"/module_path(PARENT,".lean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==37 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()),"PARENT_AXES")
        need(len(cert["mcp"]["theorems"])==19 and all(axes[n]==v for n,v in cert["mcp"]["theorems"].items()),"PARENT_INDIVIDUAL")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_FULL_MCP")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1021 and len(want["external"])==121,"PARENT_INPUTS")
        pa=q("parent-audit.json");need(pa["declarations"]==482 and all(v["passed"] for v in pa["results"].values()),"PARENT_ANCESTRY")
        nested=z.read("v675-r2-sandbox.zip")
        need(digest(nested)=="a10c75ac3bedbf73ffea74b17774f92d08d2357e92854dcf75c0af68e6ec064d","PARENT_SANDBOX_HASH")
        with zipfile.ZipFile(io.BytesIO(nested)) as zz:
            need(len(zz.namelist())==len(set(zz.namelist()))==261 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole and zz.read(pref+"candidate.olean")==b("candidate.olean"),"PARENT_SANDBOX_BYTES")
            patchraw=zz.read(pref+"codeai/native-five-context-closed-presentation/candidate.diff")
            need(digest(patchraw)=="4eb40b9942ef2310d565a1b11b7618ba25307dcef3e5b15c6ef4899bf084df66","PARENT_PATCH_HASH")
            work=out/"parent-patch-replay";work.mkdir()
            patch=work/"candidate.diff";write(patch,patchraw)
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need((work/"formal"/module_path(PARENT,".lean")).read_bytes()==raw,"PARENT_PATCH_REPLAY")
            for name in ("v675-r1-failure.zip","v674-independent.zip"):
                need(zz.read(name)==z.read(name)==(T/name).read_bytes(),"PARENT_NESTED:"+name)
        failure=z.read("v675-r1-failure.zip")
        need(digest(failure)=="abb057b2a4e565b91041b9c269ced1b400d436fa45cd777686aa7d4e508defcb","PARENT_FAILURE_BYTES")
        with zipfile.ZipFile(io.BytesIO(failure)) as fz:
            need(len(fz.namelist())==len(set(fz.namelist()))==220 and fz.testzip() is None and fz.read(pref+"sandbox.json")==b("r1-failure-cert.json"),"PARENT_FAILURE_CRC")
        replay=q("r1-failure-replay.json")
        need(replay["exact_source_repair"] and replay["patch_replayed"] and replay["statement_retention"] and len(replay["clean_axioms"])==29 and all(axes[n]==v for n,v in replay["clean_axioms"].items()),"PARENT_REPAIR")
        save(out/"v675-parent-cert.json",cert)
        save(out/"parent-archive-audit.json",dict(archive_sha256=dg,crc_count=261,nested_crc_count=261,failure_crc_count=220,patch_replayed=True,member_sha256={n:digest(z.read(n)) for n in nn}))
    inherited=out/"ancestor-recovery";inherited.mkdir()
    old.CUR=CUR
    current=old.parent(root,inherited)
    need(current["local"].keys()==want["local"].keys() and all(current["local"][m]["source"]==v["source"] for m,v in want["local"].items()),"PARENT_LOCAL_SCOPE")
    need(all(current[k]==want[k] for k in want if k!="local"),"PARENT_EXTERNAL_SCOPE")
    oldaudit=read(inherited/"parent-audit.json")
    need(oldaudit["results"]==pa["results"],"PARENT_ANCESTRAL_AXIOMS")
    replay_out=out/"v675-failure-replay";replay_out.mkdir()
    clean=old.replay_r1(root,replay_out,raw.decode(),old.inventory(raw.decode(),root),want,pa)
    need(len(clean)==29 and read(replay_out/"r1-failure-replay.json")==replay,"PARENT_FAILURE_REPLAY")
    current=deepcopy(current);current["local"][PARENT]=dict(source=PSHA,olean=POLE)
    pre,delta=snapshot(root,current)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta),"CURRENT_SOURCE_SCOPE")
    dest=root/".lake/build/lib/lean"/module_path(PARENT)
    restored=False
    if pre["local"][PARENT]["olean"] is None:
        need(not dest.exists() and not dest.is_symlink(),"PARENT_NO_OVERWRITE")
        write(dest,ole);need(sha(dest)==POLE,"PARENT_RESTORE");restored=True
    current,delta=snapshot(root,current)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta) and all(v["olean"] is not None for v in current["local"].values()),"PARENT_RECOVERY")
    save(out/"dependency-recovery.json",dict(parent_restored=restored,overwrites=0,differences=delta))
    pf=out/"parent-new.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in axes))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-new.log")
    aa,issues=audit(log,PNS,list(axes))
    need(rc==0 and aa==axes and good(issues) and not h.BAD.search(log),"PARENT_REOBSERVATION")
    results=dict(oldaudit["results"]);results[PNS]=dict(passed=True,axioms=aa,issues=issues)
    need(sum(len(x["axioms"]) for x in results.values())==519,"PARENT_COUNT")
    save(out/"parent-audit.json",dict(declarations=519,seconds=seconds,results=results))
    return current

NATIVE={
"runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
"runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
"runtime/kuuos_codeai_candidate_patch_envelope_v0_1.py":"2b4625277bde47c7575b936ab916551260c0e8f5",
"examples/codeai_intent_repository_observation_envelope_v0_1.json":"f454b3ba4fe87cb13b97e0705e1b351dadf9e7e4",
"examples/codeai_autonomous_structured_edit_synthesis_v0_1.json":"b905db81ba729a07ac97cfd3b4ffc6c442cab01d",
"examples/codeai_candidate_patch_envelope_v0_1.json":"d440b4d8350462f30b6a217df60bebe8e0c0b01c",
"formal/Kuu/F112/PolygonDisk.lean":"a15478b385b15766e5ff72e5282fb0aecbe660fa",
"formal/KUOS/Architecture/QiC60FiniteWitnessedHolonomyV6_58.lean":"f82c225d091b1fe2e4be8693c3dc0062276ca6da"
}
def fixture(n):return read(CUR/"examples"/n)


def admit_addition(out, candidate, root, parent_audit, parent_inputs):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=BASE; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in ("lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean","formal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean","formal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean","formal/KUOS/Architecture/QiC60StrictLocalGlobalIsomorphismV6_70.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeBicategoricalCoherenceV6_22.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60WeakIncidenceWitnessTransportV6_55W.lean","formal/Kuu/Strict.lean","formal/Kuu/Presentation.lean")}
    need(target not in repo and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_ABSENT_TARGET")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v676-r6-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r6",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["use actual native four-cell endpoints and five-cell generators in Kuu.Presentation","use the already certified context-closed quotient without enlarging relations","extend generator squares to all quotient arrows and build a product functor","construct a sound context-compatible count observer and test the actual C60 aligned pair","no geometric six-cell or unrestricted higher coherence","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["parent independent evidence and exact source bound to this proposal","representative choice is noncanonical","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","existing source and certified parent axioms unchanged"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch="main",tree_digest=TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=["main"],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"native-five-bifunctor-and-obstruction":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_ADDITION",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-addition",request_revision="native-r6",intent_text="Construct the genuine product-category bifunctor on the fixed v6.75 quotient, full typed interchange and a sound contextual count observer separating the actual v6.73 paths. No extra replacement relations.",candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":parent-axiom-observation"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r6",edits=[dict(path=target,operation="add",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==candidate,"EXACT_ADDITION");inventory(raw.decode(),root);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]











def replay_r1(root,out,txt,current):
    archive=T/"v676-r1-failure.zip"
    dg="f86edad4102c19d7852c789420ce3a42b6721d423bb7aa33df4247025200f975"
    rm=read(T/"v676-r1-failure-run.json");am=read(T/"v676-r1-failure-artifact.json")
    rh="b9c13644f2dde51ef9bd3dc516ddf1891498d65c"
    need(rm["id"]==48942537967 and rm["head_sha"]==rh and rm["status"]=="completed" and rm["conclusion"]=="failure","R1_RUN")
    need(am["id"]==16603912119 and am["workflow_run"]["id"]==48942537967 and am["workflow_run"]["head_sha"]==rh and am["size_in_bytes"]==147424768 and am["digest"]=="sha256:"+dg and not am["expired"],"R1_ART")
    need(archive.stat().st_size==147424768 and sha(archive)==dg,"R1_BYTES")
    out.mkdir()
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==242 and z.testzip() is None,"R1_CRC")
        pref="qi-v676/"
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        hashes={"sandbox.json":"940c249476efe9e50e9ab0eeae84b8ffd0bba385631a8e7f10fc89c0d027ad0b","mcp-full.json":"c0520777a446df78fb511bf793b16c564ce02567df8acc2a3c88c4dad8e4c228","mcp-source.json":"cdd83f07581575e27129d4abc60391a4813a33e083392e4717d95bb1a7cdb091","source-declaration-observations.json":"b2e6389a04a3b340746c212e169b46fd0c00ab26c9558856da5ceaeb9b2df8c3","inputs-before.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","inputs-after-mcp.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f"}
        observed={n:digest(b(n)) for n in hashes}
        save(out/"r1-member-hash-audit.json",dict(expected=hashes,observed=observed,mismatches=[n for n in hashes if observed[n]!=hashes[n]]))
        need(all(re.fullmatch(r"[0-9a-f]{64}",v) for v in hashes.values()),"R1_HASH_FORMAT")
        need(observed==hashes,"R1_MEMBERS")
        cert=q("sandbox.json")
        need(cert["head"]==rh and cert["tree"]=="49df141fd014042f07fef9deacb3c06ed795b4d9" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==48942537967 and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and not cert["mcp"]["passed"] and cert["declarations"]==21 and cert["theorems"]==16,"R1_CERT")
        raw=b("candidate-source.lean")
        need(digest(raw)=="f6399d8c3a75677352c8f930ef78980e51d18cac2bf32613d532f6877ea7e089" and raw==b("authored-proposal.lean") and raw==subprocess.check_output(["git","show",rh+":"+str(SOURCE)],cwd=CUR),"R1_SOURCE")
        patchraw=b("codeai/native-five-bifunctor-and-obstruction/candidate.diff")
        need(digest(patchraw)=="54e22b4ec4ed09ca4fb1c477f155759f28a756cb7d07721fd2d95c3784b74bfa","R1_PATCH")
        work=out/"isolated";work.mkdir();patch=out/"candidate.diff";write(patch,patchraw)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)=="68fdea441b1846c65f0d73dbf7436757b368ad4c","R1_PATCH_REPLAY")
        axes=cert["mcp"]["axioms"];rows=q("source-declaration-observations.json")
        clean={v["name"]:axes[v["name"]] for v in rows if v["state"]=="standard_axioms_observed"}
        want={"selectedV676Weight":["propext"],"selectedV676WeightPref":["Quot.sound","propext"],"selectedV676RawWeight":["Quot.sound","propext"],"selectedV676RawWeightArrow":["Quot.sound","propext"]}
        need(clean==want and len(rows)==21 and sum(v["state"]=="diagnostic_observed" for v in rows)==10 and sum(v["state"]=="blocked_observed" for v in rows)==7 and sum(len(v["local_diagnostics"]) for v in rows)==20,"R1_DIAGNOSTICS")
        historical=q("inputs-before.json")
        need(historical==q("inputs-after-mcp.json") and len(historical["local"])==1022 and len(historical["external"])==121,"R1_STABLE_INPUT")
        need(historical["local"].keys()==current["local"].keys() and all(historical["local"][k]["source"]==current["local"][k]["source"] for k in historical["local"]) and all(historical[k]==current[k] for k in historical if k!="local"),"R1_INPUT_SCOPE")
        need(q("parent-audit.json")["declarations"]==519 and q("parent-audit.json")["results"]==read(out.parent/"parent-audit.json")["results"],"R1_PARENT_AXES")
        need(z.read("v675-independent.zip")== (T/"v675-independent.zip").read_bytes() and z.read("v675-r1-failure.zip")== (T/"v675-r1-failure.zip").read_bytes(),"R1_PARENT_ARCHIVES")
        prior=raw.decode()
        def blocks(t):
            return {m.group(2):m.group(0) for m in re.finditer(r"(?ms)^(def|theorem) (selectedV676\w+).*?(?=^(?:def|theorem) selectedV676|^end Native|^#print axioms)",t)}
        pb=blocks(prior);nb=blocks(txt)
        def header(t):return re.split(r"\s*:=|\s+where\b",t,maxsplit=1)[0]
        need(len(pb)==len(nb)==21 and pb.keys()==nb.keys() and all(header(pb[k])==header(nb[k]) for k in pb),"R1_STATEMENT_RETENTION")
        need(all(pb[k]==nb[k] for k in clean),"R1_CLEAN_SOURCE_RETENTION")
        need(pb["selectedV676Bifunctor"].split("  map_id X := by")[0]==nb["selectedV676Bifunctor"].split("  map_id X := by")[0],"R1_BIFUNCTOR_MAP_RETENTION")
        changed=sorted(k for k in pb if pb[k]!=nb[k])
        need(set(changed)<={"selectedV676Induction","selectedV676SquareGenerator","selectedV676Square","selectedV676Bifunctor","selectedV676RawInvariant","selectedV676PreInvariant","selectedV676PostInvariant","selectedV676LeftInvariant","selectedV676RightInvariant","selectedV676WeightRespects"},"R1_REPAIR_SCOPE")
        save(out/"r1-failure-replay.json",dict(archive_sha256=dg,crc_count=242,patch_replayed=True,statement_retention=True,clean_axioms=clean,changed_declarations=changed,diagnostics=20,old_head=rh))
        return clean

def replay_r2(root,out,raw,current):
    archive=T/"v676-r2-failure.zip"
    dg="353773bd06824c59b8bd579715af878a33e7dc858ed548d129bfc82c2744085a"
    rh="4a60bd6c1509a7653ed7b7b0321a133695fcd254"
    rm=read(T/"v676-r2-failure-run.json");am=read(T/"v676-r2-failure-artifact.json")
    need(rm["id"]==48945775967 and rm["head_sha"]==rh and rm["status"]=="completed" and rm["conclusion"]=="failure","R2_RUN")
    need(am["id"]==16605385288 and am["workflow_run"]["id"]==48945775967 and am["workflow_run"]["head_sha"]==rh and am["size_in_bytes"]==294542118 and am["digest"]=="sha256:"+dg and not am["expired"],"R2_ART")
    need(archive.stat().st_size==294542118 and sha(archive)==dg,"R2_BYTES")
    out.mkdir()
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==226 and z.testzip() is None,"R2_CRC")
        pref="qi-v676/"
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        fixed={"sandbox.json":"4dd4442c9e8f391a4ba01ca4052cda6d1af0d755f2ecd6261c48301d4b388d86","authored-proposal.lean":"e36b22fa161eddda8d5cd0107a71e5d8c400c00c7c5f61e634371803a35054dc","inputs-before.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","parent-audit.json":"7ca036e513ced428a3debdf1fce7c2f02f7db420c87fc35e494c131db7390b9f"}
        need(all(digest(b(n))==v for n,v in fixed.items()),"R2_MEMBERS")
        cert=q("sandbox.json")
        need(cert["head"]==rh and cert["tree"]=="0e5f38cacb7e5c454e07a7a83e8284938ea0263b" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==48945775967 and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('R1_MEMBERS')" and "mcp" not in cert and "direct" not in cert and "lake" not in cert and not cert["merge_authority"],"R2_CERT")
        need(raw==b("authored-proposal.lean")==subprocess.check_output(["git","show",rh+":"+str(SOURCE)],cwd=CUR),"R2_PROOF_BYTES_UNCHANGED")
        need(cmd(CUR,"git","rev-parse",rh+":"+str(SOURCE))=="a6413628ab90d96d3c4965503583b2ed51b8ab7f","R2_PROOF_BLOB")
        historic=q("inputs-before.json")
        need(historic["local"].keys()==current["local"].keys() and all(historic["local"][k]["source"]==current["local"][k]["source"] for k in historic["local"]) and all(historic[k]==current[k] for k in historic if k!="local"),"R2_INPUT_SCOPE")
        need(q("parent-audit.json")["declarations"]==519 and q("parent-audit.json")["results"]==read(out.parent/"parent-audit.json")["results"],"R2_PARENT_AXES")
        with z.open("v676-r1-failure.zip") as f:
            nested_digest=hashlib.file_digest(f,"sha256").hexdigest()
        need(nested_digest==sha(T/"v676-r1-failure.zip")=="f86edad4102c19d7852c789420ce3a42b6721d423bb7aa33df4247025200f975","R2_NESTED_R1")
        oldscript=subprocess.check_output(["git","show",rh+":scripts/qi_v676_r2_sandbox.py"],cwd=CUR).decode()
        old_blob=cmd(CUR,"git","rev-parse",rh+":scripts/qi_v676_r2_sandbox.py")
        need(old_blob=="738e8bbe899383f4cbf11867fa36c77a6dbb1716","R2_SCRIPT_BLOB")
        bad="c0520777a446df78fb511bf793b16c564ce02567df8cc2a3c88c4dad8e4c228";good_hash="c0520777a446df78fb511bf793b16c564ce02567df8acc2a3c88c4dad8e4c228"
        with zipfile.ZipFile(T/"v676-r1-failure.zip") as prior:
            observed=digest(prior.read(pref+"mcp-full.json"))
        need(len(bad)==63 and oldscript.count(bad)==1 and observed==good_hash and bad!=observed,"R2_OBSTRUCTION_REPRODUCED")
        corrected=(CUR/"scripts/qi_v676_r6_sandbox.py").read_text()
        # Check the effective R1 hash map, not the historical bad literal retained below.
        mapline=next(line for line in corrected.splitlines() if line.lstrip().startswith('hashes={"sandbox.json"'))
        need(good_hash in mapline and bad not in mapline,"R2_CORRECTED_HASH_MAP")
        save(out/"r2-failure-replay.json",dict(archive_sha256=dg,crc_count=226,old_head=rh,source_sha256=digest(raw),source_unchanged=True,old_obstruction_reproduced=True,old_expected=bad,actual=observed,corrected_expected=good_hash,proof_evaluation_in_r2=False,nested_r1_sha256=nested_digest,member_hashes=fixed))

def replay_r3(root,out,txt,current):
    archive=T/"v676-r3-failure.zip"
    dg="a75a978e759c29751342b872b2ec95888c92a5bd3614fcb759403d48f7ad9fff"
    rh="c4585616dc08e2f8697ef6d056424dfff00c4825"
    rm=read(T/"v676-r3-failure-run.json");am=read(T/"v676-r3-failure-artifact.json")
    need(rm["id"]==48948840724 and rm["head_sha"]==rh and rm["status"]=="completed" and rm["conclusion"]=="failure","R3_RUN")
    need(am["id"]==16606139218 and am["workflow_run"]["id"]==48948840724 and am["workflow_run"]["head_sha"]==rh and am["size_in_bytes"]==589199165 and am["digest"]=="sha256:"+dg and not am["expired"],"R3_ART")
    need(archive.stat().st_size==589199165 and sha(archive)==dg,"R3_BYTES")
    out.mkdir()
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn)) and z.testzip() is None,"R3_CRC")
        pref="qi-v676/"
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("sandbox.json")
        need(cert["head"]==rh and cert["tree"]=="8b36dfeae89b6c91a0b890f62248ef635dbff576" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==48948840724 and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and not cert["mcp"]["passed"] and cert["declarations"]==21 and cert["theorems"]==16 and not cert["merge_authority"],"R3_CERT")
        need(cert["mcp"]["full_coverage"]==dict(failed_dependencies=[],partial=False,success=False,timed_out=False) and cert["r1_failure_replay"]["patch_replayed"] and cert["r2_failure_replay"]["old_obstruction_reproduced"],"R3_PROVENANCE")
        raw=b("candidate-source.lean")
        need(raw==b("authored-proposal.lean")==subprocess.check_output(["git","show",rh+":"+str(SOURCE)],cwd=CUR) and digest(raw)=="e36b22fa161eddda8d5cd0107a71e5d8c400c00c7c5f61e634371803a35054dc" and cert["source_sha256"]==digest(raw) and cert["source_blob"]=="a6413628ab90d96d3c4965503583b2ed51b8ab7f","R3_SOURCE")
        patchraw=b("codeai/native-five-bifunctor-and-obstruction/candidate.diff")
        work=out/"isolated";work.mkdir();patch=out/"candidate.diff";write(patch,patchraw)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==cert["source_blob"],"R3_PATCH_REPLAY")
        axes=cert["mcp"]["axioms"];rows=q("source-declaration-observations.json")
        clean={v["name"]:axes[v["name"]] for v in rows if v["state"]=="standard_axioms_observed"}
        want={"selectedV676Induction":["Quot.sound","propext"],"selectedV676Weight":["propext"],"selectedV676WeightPref":["Quot.sound","propext"],"selectedV676RawWeight":["Quot.sound","propext"],"selectedV676RawWeightArrow":["Quot.sound","propext"]}
        direct={v["name"] for v in rows if v["state"]=="diagnostic_observed"}
        need(clean==want and len(rows)==21 and direct==set(["selectedV676SquareGenerator","selectedV676Square","selectedV676Bifunctor","selectedV676RawInvariant","selectedV676PreInvariant","selectedV676PostInvariant","selectedV676LeftInvariant","selectedV676RightInvariant"]) and sum(v["state"]=="blocked_observed" for v in rows)==8 and sum(len(v["local_diagnostics"]) for v in rows)==10,"R3_DIAGNOSTICS")
        historical=q("inputs-before.json")
        need(historical==q("inputs-after-mcp.json") and len(historical["local"])==1022 and len(historical["external"])==121,"R3_STABLE_INPUT")
        need(historical["local"].keys()==current["local"].keys() and all(historical["local"][k]["source"]==current["local"][k]["source"] for k in historical["local"]) and all(historical[k]==current[k] for k in historical if k!="local"),"R3_INPUT_SCOPE")
        need(q("parent-audit.json")["declarations"]==519 and q("parent-audit.json")["results"]==read(out.parent/"parent-audit.json")["results"],"R3_PARENT_AXES")
        nested={}
        for n,hsh in (("v676-r1-failure.zip","f86edad4102c19d7852c789420ce3a42b6721d423bb7aa33df4247025200f975"),("v676-r2-failure.zip","353773bd06824c59b8bd579715af878a33e7dc858ed548d129bfc82c2744085a")):
            with z.open(n) as f:
                nested[n]=hashlib.file_digest(f,"sha256").hexdigest()
            need(nested[n]==hsh==sha(T/n),"R3_NESTED:"+n)
        def blocks(t):
            return {m.group(2):m.group(0) for m in re.finditer(r"(?ms)^(def|theorem) (selectedV676\w+).*?(?=^(?:def|theorem) selectedV676|^end Native|^#print axioms)",t)}
        pb=blocks(raw.decode());nb=blocks(txt)
        def header(t):return re.split(r"\s*:=|\s+where\b",t,maxsplit=1)[0]
        need(len(pb)==len(nb)==21 and pb.keys()==nb.keys() and all(header(pb[k])==header(nb[k]) for k in pb),"R3_STATEMENT_RETENTION")
        need(all(pb[k]==nb[k] for k in clean),"R3_CLEAN_SOURCE_RETENTION")
        need(pb["selectedV676Bifunctor"].split("  map_id X := by")[0]==nb["selectedV676Bifunctor"].split("  map_id X := by")[0],"R3_BIFUNCTOR_MAP_RETENTION")
        changed=sorted(k for k in pb if pb[k]!=nb[k])
        need(set(changed)==direct,"R3_REPAIR_SCOPE")
        members={n:digest(b(n)) for n in ("sandbox.json","mcp-full.json","mcp-source.json","source-declaration-observations.json","candidate-source.lean","inputs-before.json","inputs-after-mcp.json","parent-audit.json")}
        save(out/"r3-failure-replay.json",dict(archive_sha256=dg,crc_count=len(nn),patch_replayed=True,patch_sha256=digest(patchraw),statement_retention=True,clean_axioms=clean,changed_declarations=changed,diagnostics=10,old_head=rh,nested_hashes=nested,member_hashes=members))
        write(out/"r3-source-diagnostics.json",b("source-declaration-observations.json"))
        write(out/"r3-sandbox.json",b("sandbox.json"))
        return clean

def replay_r4(root,out,txt,current):
    archive=T/"v676-r4-failure.zip"
    dg="3c457820ed971f4530bc361a4aeeeecf45c86ca6c6bb096b546e69b81ccd7e0d"
    rh="93902e38b74ed6faf84f005db6a64ffa63148454"
    rm=read(T/"v676-r4-failure-run.json");am=read(T/"v676-r4-failure-artifact.json")
    need(rm["id"]==48951418456 and rm["head_sha"]==rh and rm["status"]=="completed" and rm["conclusion"]=="failure","R4_RUN")
    need(am["id"]==16607394915 and am["workflow_run"]["id"]==48951418456 and am["workflow_run"]["head_sha"]==rh and am["size_in_bytes"]==147458901 and am["digest"]=="sha256:"+dg and not am["expired"],"R4_ART")
    need(archive.stat().st_size==147458901 and sha(archive)==dg,"R4_BYTES")
    out.mkdir()
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==260 and z.testzip() is None,"R4_CRC")
        pref="qi-v676/"
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        fixed={"sandbox.json":"ed8105fbe08922c1287fe68c637f6fa77640740a3b57351b43d8b04649d30bcc","mcp-full.json":"ac22ba4341753efb1c0f886fddba86df68c9881ca80ae2bcd1b1e1f95e53bb1b","mcp-source.json":"223acb9873f4a0ad56799ccdae859076144bcd2c5a20bc48e156d52d207f48a0","direct.json":"1ffa5aebbee39553056b0eaad0e7d595f9877179a556daf949449820bce6db9b","direct.log":"2b51f80c244161cd7df12e7b3451afeb5efb2a57949a0347242eec148198c152","source-declaration-observations.json":"f614ca535d51383813846181a22dc924a4921d762a052d9741d8099f8a225488","candidate-source.lean":"9d4542e8600928edfad417fce57a9f21d2a342034d2fe2249cc7bcad9e1c609d","inputs-before.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","inputs-after-mcp.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","parent-audit.json":"a06d085b76a38d6d2c4c2f1fed51524acd1c91d36b18f02c4601e70d9d1d7e5b","codeai/native-five-bifunctor-and-obstruction/candidate.diff":"4d9cc66bf8d18ec16cfbdc12dcddca092371e630adb9284f3d2d7b4c223162cb"}
        observed={n:digest(b(n)) for n in fixed}
        save(out/"r4-member-hash-audit.json",dict(expected=fixed,observed=observed))
        need(all(re.fullmatch(r"[0-9a-f]{64}",v) for v in fixed.values()) and observed==fixed,"R4_MEMBERS")
        cert=q("sandbox.json")
        need(cert["head"]==rh and cert["tree"]=="7959519fc0065ad60967f50bba0e6e52024720b8" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==48951418456 and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('DIRECT')" and cert["declarations"]==21 and cert["theorems"]==16 and not cert["merge_authority"],"R4_CERT")
        mp=cert["mcp"];direct=cert["direct"];axes=mp["axioms"]
        need(mp["passed"] and mp["errors"]==[] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=True,timed_out=False) and len(axes)==21 and all(set(v)<=AX for v in axes.values()),"R4_MCP")
        need(direct==q("direct.json") and not direct["passed"] and direct["exit_code"]==1 and direct["olean_sha256"] is None and direct["axioms"]==axes and good(direct["issues"]),"R4_DIRECT")
        log=b("direct.log").decode()
        da,di=audit(log,NS,list(axes))
        need(da==axes and good(di),"R4_DIRECT_REAUDIT")
        rows=q("source-declaration-observations.json")
        need(len(rows)==21 and set(v["name"] for v in rows)==set(axes) and all(v["state"]=="standard_axioms_observed" and not v["local_diagnostics"] for v in rows),"R4_SOURCE_OBSERVATIONS")
        errors=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): error: (.*)$",log)
        # Exact locations and categories were recovered from the saved direct Lean log.
        expected=[(253,42),(338,65),(338,79),(341,37),(341,51),(345,65),(345,79),(348,37),(348,51),(352,65),(355,37),(359,65),(362,51),(370,51)]
        need([(int(n),int(c)) for n,c,_ in errors]==expected and errors[0][2]=="Used `tac1 <;> tac2` where `(tac1; tac2)` would suffice" and all(v[2]=="This simp argument is unused:" for v in errors[1:]) and len(re.findall(r"(?m)^.*?: error:",log))==14 and not re.search(r"(?m)^.*?: warning:",log),"R4_LINTER_DIAGNOSTICS")
        raw=b("candidate-source.lean")
        need(raw==b("authored-proposal.lean")==subprocess.check_output(["git","show",rh+":"+str(SOURCE)],cwd=CUR) and cert["source_sha256"]==digest(raw) and cert["source_blob"]=="a98d018bb8562729e07673dc0971a238257c6d78","R4_SOURCE")
        patchraw=b("codeai/native-five-bifunctor-and-obstruction/candidate.diff")
        work=out/"isolated";work.mkdir();patch=out/"candidate.diff";write(patch,patchraw)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==cert["source_blob"],"R4_PATCH_REPLAY")
        historic=q("inputs-before.json")
        need(historic==q("inputs-after-mcp.json") and len(historic["local"])==1022 and len(historic["external"])==121,"R4_STABLE_INPUT")
        need(historic["local"].keys()==current["local"].keys() and all(historic["local"][k]["source"]==current["local"][k]["source"] for k in historic["local"]) and all(historic[k]==current[k] for k in historic if k!="local"),"R4_INPUT_SCOPE")
        need(q("parent-audit.json")["declarations"]==519 and q("parent-audit.json")["results"]==read(out.parent/"parent-audit.json")["results"],"R4_PARENT_AXES")
        rules=[[253," <;> rfl","; rfl"],[338,", Nat.zero_add, Nat.add_zero",""],[341,", Nat.zero_add, Nat.add_zero",""],[345,", Nat.zero_add, Nat.add_zero",""],[348,", Nat.zero_add, Nat.add_zero",""],[352,", Nat.zero_add",""],[355,", Nat.zero_add",""],[359,", Nat.zero_add",""],[362,", Nat.add_zero",""],[370,", Nat.add_zero",""]]
        source_lines=raw.decode().splitlines(keepends=True)
        for n,old,new in rules:
            need(source_lines[n-1].count(old)==1,"R4_REPAIR_LINE:"+str(n))
            source_lines[n-1]=source_lines[n-1].replace(old,new,1)
        need("".join(source_lines)==txt,"R4_EXACT_TEN_LINE_REPAIR")
        need("set_option warningAsError true" in txt and not re.search(r"set_option linter\.",txt),"R4_LINTER_POLICY")
        for n in ("sandbox.json","mcp-full.json","direct.json","direct.log","source-declaration-observations.json"):
            write(out/("r4-"+n),b(n))
        save(out/"r4-failure-replay.json",dict(archive_sha256=dg,crc_count=len(nn),old_head=rh,patch_replayed=True,exact_ten_line_repair=True,changed_lines=[n for n,_,_ in rules],linter_errors=14,statement_retention=True,source_mcp_passed=True,direct_axioms_equal=True,clean_axioms=axes,member_hashes=observed))
        return axes

def replay_r5(root,out,txt,current):
    archive=T/"v676-r5-failure.zip"
    dg="912312a2d108e5bccb93d42e42831e2d83419e3e6b1cef8d27d31aec0401c25e"
    rh="0ac8676d4d29cf198962a8d4e8ab451ee43d9d06"
    rm=read(T/"v676-r5-failure-run.json");am=read(T/"v676-r5-failure-artifact.json")
    need(rm["id"]==48954337825 and rm["head_sha"]==rh and rm["status"]=="completed" and rm["conclusion"]=="failure","R5_RUN")
    need(am["id"]==16609235429 and am["workflow_run"]["id"]==48954337825 and am["workflow_run"]["head_sha"]==rh and am["size_in_bytes"]==147479435 and am["digest"]=="sha256:"+dg and not am["expired"],"R5_ART")
    need(archive.stat().st_size==147479435 and sha(archive)==dg,"R5_BYTES")
    out.mkdir()
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==271 and z.testzip() is None,"R5_CRC")
        pref="qi-v676/"
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        fixed={"sandbox.json":"b7dd7a2b19aab39be940d54f71820ff8997c168eb543dd74eafe4541d0c06d8f","mcp-full.json":"ac22ba4341753efb1c0f886fddba86df68c9881ca80ae2bcd1b1e1f95e53bb1b","mcp-source.json":"f3f1e56610baf300987573c8558c1dd783c7c37a63989840fa84c43bf27c8e52","direct.json":"b7566f605ed4a332ae73ab8aabf5ed442904038a7764cc377cddcc4f631c4a25","direct.log":"ca85e26654068db7a7f4c3f3a4e65e4fdc6bd15f2a9ac6fa9556b62c713186de","source-declaration-observations.json":"f614ca535d51383813846181a22dc924a4921d762a052d9741d8099f8a225488","candidate-source.lean":"b444e84b3d6b3636b3abca2ea95bfdf9fc1b3018228dca991dad17b470018009","inputs-before.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","inputs-after-mcp.json":"a0cae1e1c649ff4c46b116b666b961801fcf640dd8e9699f617b586a25c9a01f","parent-audit.json":"65664706dba9e5187b668a5375300d1e4fa4fa1e4b049df676e59174276c1dac","codeai/native-five-bifunctor-and-obstruction/candidate.diff":"7edeba1eeeb98e89e155e983af2d3afc2bf207f495a62e2e3554bba3b9916a8e"}
        observed={n:digest(b(n)) for n in fixed}
        save(out/"r5-member-hash-audit.json",dict(expected=fixed,observed=observed))
        need(all(re.fullmatch(r"[0-9a-f]{64}",v) for v in fixed.values()) and observed==fixed,"R5_MEMBERS")
        cert=q("sandbox.json")
        need(cert["head"]==rh and cert["tree"]=="c40f72a61097c68fe33426cbe0e3f4dfcccab25b" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["run"]==48954337825 and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('DIRECT')" and cert["declarations"]==21 and cert["theorems"]==16 and not cert["merge_authority"],"R5_CERT")
        mp=cert["mcp"];direct=cert["direct"];axes=mp["axioms"]
        need(mp["passed"] and mp["errors"]==[] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=True,timed_out=False) and len(axes)==21 and all(set(v)<=AX for v in axes.values()),"R5_MCP")
        need(cert["r4_failure_replay"]["clean_axioms"]==axes and cert["r4_failure_replay"]["exact_ten_line_repair"],"R5_R4_AXIOM_BINDING")
        need(direct==q("direct.json") and not direct["passed"] and direct["exit_code"]==1 and direct["olean_sha256"] is None and direct["axioms"]==axes and good(direct["issues"]),"R5_DIRECT")
        log=b("direct.log").decode()
        da,di=audit(log,NS,list(axes))
        need(da==axes and good(di),"R5_DIRECT_REAUDIT")
        rows=q("source-declaration-observations.json")
        need(len(rows)==21 and set(v["name"] for v in rows)==set(axes) and all(v["state"]=="standard_axioms_observed" and not v["local_diagnostics"] for v in rows),"R5_SOURCE_OBSERVATIONS")
        errors=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): error: (.*)$",log)
        expected=[(326,54),(335,50),(340,64),(347,66),(354,92),(361,94),(366,84),(369,84)]
        need([(int(n),int(c)) for n,c,_ in errors]==expected and all(v[2]=="Used `tac1 <;> tac2` where `(tac1; tac2)` would suffice" for v in errors) and len(re.findall(r"(?m)^.*?: error:",log))==8 and not re.search(r"(?m)^.*?: warning:",log),"R5_LINTER_DIAGNOSTICS")
        raw=b("candidate-source.lean")
        need(raw==b("authored-proposal.lean")==subprocess.check_output(["git","show",rh+":"+str(SOURCE)],cwd=CUR) and cert["source_sha256"]==digest(raw) and cert["source_blob"]=="06678aeb833b21c4b82c6d439a09221929275e69","R5_SOURCE")
        patchraw=b("codeai/native-five-bifunctor-and-obstruction/candidate.diff")
        work=out/"isolated";work.mkdir();patch=out/"candidate.diff";write(patch,patchraw)
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==cert["source_blob"],"R5_PATCH_REPLAY")
        historic=q("inputs-before.json")
        need(historic==q("inputs-after-mcp.json") and len(historic["local"])==1022 and len(historic["external"])==121,"R5_STABLE_INPUT")
        need(historic["local"].keys()==current["local"].keys() and all(historic["local"][k]["source"]==current["local"][k]["source"] for k in historic["local"]) and all(historic[k]==current[k] for k in historic if k!="local"),"R5_INPUT_SCOPE")
        need(q("parent-audit.json")["declarations"]==519 and q("parent-audit.json")["results"]==read(out.parent/"parent-audit.json")["results"],"R5_PARENT_AXES")
        source_lines=raw.decode().splitlines(keepends=True)
        changed=[n for n,_,_ in errors]
        for n in map(int,changed):
            need(source_lines[n-1].count(" <;>")==1,"R5_REPAIR_LINE:"+str(n))
            source_lines[n-1]=source_lines[n-1].replace(" <;>",";",1)
        need("".join(source_lines)==txt and "<;>" not in txt,"R5_EXACT_EIGHT_LINE_REPAIR")
        need("set_option warningAsError true" in txt and not re.search(r"set_option linter\.",txt),"R5_LINTER_POLICY")
        for n in ("sandbox.json","mcp-full.json","direct.json","direct.log","source-declaration-observations.json"):
            write(out/("r5-"+n),b(n))
        save(out/"r5-failure-replay.json",dict(archive_sha256=dg,crc_count=len(nn),old_head=rh,patch_replayed=True,exact_eight_line_repair=True,changed_lines=list(map(int,changed)),linter_errors=8,statement_retention=True,source_mcp_passed=True,direct_axioms_equal=True,clean_axioms=axes,member_hashes=observed))
        return axes

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v676_r6_sandbox.py",".github/workflows/qi-v676-r6-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==21 and len(th)==16,"DECLARATION_COUNT")
        write(out/"authored-proposal.lean",raw)
        current=parent(root,out);save(out/"inputs-before.json",current)
        r3raw=subprocess.check_output(["git","show","c4585616dc08e2f8697ef6d056424dfff00c4825:"+str(SOURCE)],cwd=CUR)
        replay_r2(root,out/"v676-r2-failure-replay",r3raw,current)
        receipt["r2_failure_replay"]=read(out/"v676-r2-failure-replay/r2-failure-replay.json")
        clean=replay_r1(root,out/"v676-failure-replay",txt,current)
        receipt["r1_failure_replay"]=read(out/"v676-failure-replay/r1-failure-replay.json")
        r4raw=subprocess.check_output(["git","show","93902e38b74ed6faf84f005db6a64ffa63148454:"+str(SOURCE)],cwd=CUR)
        clean3=replay_r3(root,out/"v676-r3-failure-replay",r4raw.decode(),current)
        receipt["r3_failure_replay"]=read(out/"v676-r3-failure-replay/r3-failure-replay.json")
        need(all(clean3[n]==v for n,v in clean.items()),"R1_R3_CLEAN_COMPATIBLE")
        r5raw=subprocess.check_output(["git","show","0ac8676d4d29cf198962a8d4e8ab451ee43d9d06:"+str(SOURCE)],cwd=CUR)
        clean4=replay_r4(root,out/"v676-r4-failure-replay",r5raw.decode(),current)
        receipt["r4_failure_replay"]=read(out/"v676-r4-failure-replay/r4-failure-replay.json")
        need(all(clean4[n]==v for n,v in clean3.items()),"R3_R4_CLEAN_COMPATIBLE")
        clean5=replay_r5(root,out/"v676-r5-failure-replay",txt,current)
        receipt["r5_failure_replay"]=read(out/"v676-r5-failure-replay/r5-failure-replay.json")
        need(clean5==clean4,"R4_R5_ALL_21_COMPATIBLE")
        portfolio=admit_addition(out/"codeai",txt,root,read(out/"parent-audit.json"),current)
        need(len(portfolio)==1,"CODEAI_PORTFOLIO")
        label,materialized=portfolio[0]
        need(materialized==raw,"EXACT_PROPOSAL")
        raw=materialized;txt=raw.decode()
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(source_blob=blob(CUR/SOURCE),source_sha256=digest(raw),declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_provider="bounded_authored_strategy_not_live_model",selected_candidate=label)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"SOURCE_MCP")
        need(all(set(a)<=AX for a in mp["axioms"].values()),"STANDARD_AXIOMS")
        need(all(mp["axioms"][n]==v for n,v in clean.items()),"R1_CLEAN_AXIOMS")
        need(all(mp["axioms"][n]==v for n,v in clean3.items()),"R3_CLEAN_AXIOMS")
        need(mp["axioms"]==clean4,"R4_ALL_21_AXIOMS")
        need(mp["axioms"]==clean5,"R5_ALL_21_AXIOMS")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V676_DIRECT_FAILURE_LOG",log,flush=True)
        need(direct["passed"],"DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(current["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log+"\n"+il) and ole.is_file() and MOD in built and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"LAKE")
        individual=h.evaluate_import_mcp(root,ds,out,mp,ole,raw);receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th)
        save(out/"mcp.json",mp)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        need(receipt["input_stable"] and mp["passed"],"FINAL")
        receipt["status"]="QI_V676_R6_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V676_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V676_R6_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
