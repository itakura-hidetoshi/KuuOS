"""Qi v6.75 R2: exact R1 dependent-map reduction and name-shadowing repair."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v675_mcp_helper as h
import qi_v674_parent as old
BASE="071957504b510c9e92544f9b7f08d1f2c5f2b318"
TREE="ddfcd09f741e299d4731ccebd99e3e08dad03e76"
MOD="KUOS.Architecture.QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV675."
PARENT="KUOS.Architecture.QiC60StrictKuuHigherReplacementDescentV6_74"
PNS="KUOS.Architecture.QiC60SharedEdgeV674."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="1a8dc8d65ec2d2797f6fea6106dd8c7611f4b643"
PBLOB="c5971dcbdaf83828b6df62e094144bf8d1472082"
PSHA="da39415a052b3b7d16868861ce4188049200ec46d9ed5271a29088f81daabf60"
POLE="17a2d816d37116587a7e571a3eeac88115fa24ce1d15c1cae7791f9e2831208f"
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV675\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV675\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds

def parent(root,out):
    archive=T/"v674-independent.zip"
    dg="a008b4cd23b50d66792ef1079f7eea654bee9484295221410e4d390352727180"
    rm=read(T/"v674-independent-run.json");am=read(T/"v674-independent-artifact.json")
    need(rm["id"]==48926581306 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16595504772 and am["workflow_run"]["id"]==48926581306 and am["workflow_run"]["head_sha"]==PHEAD and am["size_in_bytes"]==17106897 and am["digest"]=="sha256:"+dg and not am["expired"],"PARENT_ART")
    need(archive.stat().st_size==17106897 and sha(archive)==dg,"PARENT_BYTES")
    pref="qi-v674/"
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==241 and z.testzip() is None,"PARENT_CRC")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(digest(b("independent.json"))=="52c8fabbdaa61313b449b20c9fa3ade83e4965ec8cc6f4b5cb096416b74a9382" and cert["status"]=="QI_V674_R3_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==48926581306 and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and not cert["merge_authority"],"PARENT_CERT")
        need(len(cert["independent_checks"])==12 and all(cert["independent_checks"].values()) and cert["binary_observations"]["direct_olean_equal"] and cert["binary_observations"]["import_olean_equal"],"PARENT_CHECKS")
        rr=q("runner-binding.json");need(rr["distinct"] and rr["sandbox_runner"]==1000448870 and rr["independent_runner"]==1000448883,"PARENT_RUNNERS")
        raw=b("candidate-source.lean");ole=b("import.olean")
        ps=root/"formal"/module_path(PARENT,".lean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==22 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()),"PARENT_AXES")
        need(len(cert["mcp"]["theorems"])==10 and all(axes[n]==v for n,v in cert["mcp"]["theorems"].items()),"PARENT_INDIVIDUAL")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_FULL_MCP")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1020 and len(want["external"])==121,"PARENT_INPUTS")
        pa=q("parent-audit.json");need(pa["declarations"]==460 and all(v["passed"] for v in pa["results"].values()),"PARENT_ANCESTRY")
        nested=z.read("v674-r3-sandbox.zip")
        need(digest(nested)=="14f77d01fd06c53c4779615460f09caeec18647e5b625af00db680a0e23f0d54","PARENT_SANDBOX_HASH")
        with zipfile.ZipFile(io.BytesIO(nested)) as zz:
            need(len(zz.namelist())==len(set(zz.namelist()))==238 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole and zz.read(pref+"candidate.olean")==b("candidate.olean"),"PARENT_SANDBOX_BYTES")
            patchraw=zz.read(pref+"codeai/native-five-sequential-strict-presentation/candidate.diff")
            need(digest(patchraw)=="187f9963245220b66302221a83cce7efa00eb7d9e10e197ca13832c6a4345a6f","PARENT_PATCH_HASH")
            work=out/"parent-patch-replay";work.mkdir()
            patch=work/"candidate.diff";write(patch,patchraw)
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need((work/"formal"/module_path(PARENT,".lean")).read_bytes()==raw,"PARENT_PATCH_REPLAY")
        for label,count,dig in (("r1",199,"33bf2b151f38977202d20fa46f995ba29e2e41e8ba9c0187c01d6c71c2897107"),("r2",208,"bd16442c3d7739b5029c0429e93dc0faf8780ab51fc6d551d9c2a9484d4aa000")):
            failure=z.read("v674-"+label+"-failure.zip")
            need(digest(failure)==dig and failure==(T/("v674-"+label+"-failure.zip")).read_bytes(),"PARENT_FAILURE_BYTES")
            with zipfile.ZipFile(io.BytesIO(failure)) as fz:
                need(len(fz.namelist())==len(set(fz.namelist()))==count and fz.testzip() is None and fz.read(pref+"sandbox.json")==b(label+"-failure-cert.json"),"PARENT_FAILURE_CRC")
        save(out/"v674-parent-cert.json",cert)
        save(out/"parent-archive-audit.json",dict(archive_sha256=dg,crc_count=241,nested_crc_count=238,patch_replayed=True,member_sha256={n:digest(z.read(n)) for n in nn}))
    inherited=out/"ancestor-recovery";inherited.mkdir()
    current=old.parent(root,inherited)
    need(current["local"].keys()==want["local"].keys() and all(current["local"][m]["source"]==v["source"] for m,v in want["local"].items()),"PARENT_LOCAL_SCOPE")
    need(all(current[k]==want[k] for k in want if k!="local"),"PARENT_EXTERNAL_SCOPE")
    oldaudit=read(inherited/"parent-audit.json")
    need(oldaudit["results"]==pa["results"],"PARENT_ANCESTRAL_AXIOMS")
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
    need(sum(len(x["axioms"]) for x in results.values())==482,"PARENT_COUNT")
    save(out/"parent-audit.json",dict(declarations=482,seconds=seconds,results=results))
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
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in ("lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean","formal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean","formal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean","formal/KUOS/Architecture/QiC60StrictLocalGlobalIsomorphismV6_70.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeBicategoricalCoherenceV6_22.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60WeakIncidenceWitnessTransportV6_55W.lean","formal/Kuu/Strict.lean","formal/Kuu/Presentation.lean")}
    need(target not in repo and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_ABSENT_TARGET")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v675-r2-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r2",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["use actual native four-cell endpoints and five-cell generators in Kuu.Presentation","declare typed contextual and two-order composition laws explicitly","prove exact replacement and unique observer descent","retain old quotient and prove its whiskering obstruction","no geometric six-cell, unrestricted higher interchange, or new-quotient path equality claim","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["parent independent evidence and exact source bound to this proposal","representative choice is noncanonical","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","existing source and certified parent axioms unchanged"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch="main",tree_digest=TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=["main"],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"native-five-context-closed-presentation":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_ADDITION",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-addition",request_revision="native-r2",intent_text="Construct a typed contextual extension of the actual native five-cell Kuu presentation with pre/post/one-sided vcomp descent, exact quotient, and two-order middle-four comparison. Retain the old presentation and its obstruction. No geometric filler or observer-kernel relation.",candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":parent-axiom-observation"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r2",edits=[dict(path=target,operation="add",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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











# R1 was a complete source observation, not a successful proof evaluation.
R1_HEAD="5a5e79386c75854ace2075eda5a6c5da574103b9"
R1_TREE="fb71d79051066cda0e034e63f3f7922bcc97ce55"
R1_ART=16599560586
R1_RUN=48931482135
R1_DIG="abb057b2a4e565b91041b9c269ced1b400d436fa45cd777686aa7d4e508defcb"
R1_REPAIRS=[["  change (selectedV675Project f g ⋙ selectedV675Pre k f g).map (arr w) = _\n  rw [show selectedV675Project f g ⋙ selectedV675Pre k f g =\n      selectedV675PreRaw k f g ⋙ selectedV675Project (.trans k f) (.trans k g) from Kuu.descend_spec _ _ _]\n  change (selectedV675Project (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map (arr w)) = _\n  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from\n    Paths.lift_toPath (selectedV675PrePref k f g) w]","  change (selectedV675Project (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map (arr w)) =\n    (selectedV675Project (.trans k f) (.trans k g)).map (arr (.pre k w))\n  exact congrArg (fun z => (selectedV675Project (.trans k f) (.trans k g)).map z)\n    (Paths.lift_toPath (selectedV675PrePref k f g) w)"],["  change (selectedV675Project f g ⋙ selectedV675Post f g k).map (arr w) = _\n  rw [show selectedV675Project f g ⋙ selectedV675Post f g k =\n      selectedV675PostRaw f g k ⋙ selectedV675Project (.trans f k) (.trans g k) from Kuu.descend_spec _ _ _]\n  change (selectedV675Project (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map (arr w)) = _\n  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from\n    Paths.lift_toPath (selectedV675PostPref f g k) w]","  change (selectedV675Project (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map (arr w)) =\n    (selectedV675Project (.trans f k) (.trans g k)).map (arr (.post w k))\n  exact congrArg (fun z => (selectedV675Project (.trans f k) (.trans g k)).map z)\n    (Paths.lift_toPath (selectedV675PostPref f g k) w)"],["  change (selectedV675Project f g ⋙ selectedV675Left f g beta₀).map (arr w) = _\n  rw [show selectedV675Project f g ⋙ selectedV675Left f g beta₀ =\n      selectedV675LeftRaw f g beta₀ ⋙ selectedV675Project f h from Kuu.descend_spec _ _ _]\n  change (selectedV675Project f h).map ((selectedV675LeftRaw f g beta₀).map (arr w)) = _\n  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from\n    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]","  change (selectedV675Project f h).map ((selectedV675LeftRaw f g beta₀).map (arr w)) =\n    (selectedV675Project f h).map (arr (.vcomp w (.refl beta₀)))\n  exact congrArg (fun z => (selectedV675Project f h).map z)\n    (Paths.lift_toPath (selectedV675LeftPref f g beta₀) w)"],["  change (selectedV675Project g h ⋙ selectedV675Right alpha₀ h).map (arr w) = _\n  rw [show selectedV675Project g h ⋙ selectedV675Right alpha₀ h =\n      selectedV675RightRaw alpha₀ h ⋙ selectedV675Project f h from Kuu.descend_spec _ _ _]\n  change (selectedV675Project f h).map ((selectedV675RightRaw alpha₀ h).map (arr w)) = _\n  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from\n    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]","  change (selectedV675Project f h).map ((selectedV675RightRaw alpha₀ h).map (arr w)) =\n    (selectedV675Project f h).map (arr (.vcomp (.refl alpha₀) w))\n  exact congrArg (fun z => (selectedV675Project f h).map z)\n    (Paths.lift_toPath (selectedV675RightPref alpha₀ h) w)"],["  intro X Y l r' h\n  exact Kuu.declared_replacement (selectedV675Relations f h)\n    (.leftContext beta₀ h)","  intro X Y l r' e\n  exact Kuu.declared_replacement (selectedV675Relations f h)\n    (.leftContext beta₀ e)"],["  intro X Y l r' h\n  exact Kuu.declared_replacement (selectedV675Relations f h)\n    (.rightContext alpha₀ h)","  intro X Y l r' e\n  exact Kuu.declared_replacement (selectedV675Relations f h)\n    (.rightContext alpha₀ e)"]]
def replay_r1(root,out,txt,ds,current,pa):
    archive=T/"v675-r1-failure.zip"
    rm=read(T/"v675-r1-failure-run.json");am=read(T/"v675-r1-failure-artifact.json")
    need(rm["id"]==R1_RUN and rm["head_sha"]==R1_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","R1_RUN")
    need(am["id"]==R1_ART and am["workflow_run"]["id"]==R1_RUN and am["workflow_run"]["head_sha"]==R1_HEAD and am["size_in_bytes"]==24240842 and am["digest"]=="sha256:"+R1_DIG and not am["expired"],"R1_ART")
    need(archive.stat().st_size==24240842 and sha(archive)==R1_DIG,"R1_ARCHIVE_BYTES")
    fixed={
      "sandbox.json":"305c1a36b2a1981014c81c85a288a17e23d26eba3428aa976bd5b97164985862",
      "candidate-source.lean":"c885a39dd7f616d815f3906050ae705dced21756c2e13fe850eada643fbfdefc",
      "authored-proposal.lean":"c885a39dd7f616d815f3906050ae705dced21756c2e13fe850eada643fbfdefc",
      "inventory.json":"36772e498b6bfa078ea6bc3f14dd40e5195a0f09fd7dd537e35fbc57484b0e3e",
      "mcp-full.json":"837d18dcd57e7034c062c7218e47fba4d0b1874f459348666481091ebac627e5",
      "mcp-source.json":"9c15f8a52a5df29f952419ff4824d7d9e5b9b3d17d047df6838089c608caf3ac",
      "source-declaration-observations.json":"ef3fbe54f26bf05e761df8b6a669b36f0212cb08e6f2f6afc15471cb35f250a7",
      "parent-audit.json":"55b5b73266af067fb3960258fe7cce8b6246a71de08406c1a3e34aaf7a7e33b3",
      "inputs-before.json":"4818f0333ab5975c034ef1c401dae0ebc5adb38a3bf46dee8e15a5f50ce6cace",
      "inputs-after-mcp.json":"4818f0333ab5975c034ef1c401dae0ebc5adb38a3bf46dee8e15a5f50ce6cace",
      "after-mcp-differences.json":"37517e5f3dc66819f61f5a7bb8ace1921282415f10551d2defa5c3eb0985b570"
    }
    fixed.update({
      "codeai/portfolio.json":"f4af006b716b5738c4485091437d60eb693453e4777d6225ae85d1130f950a82",
      "codeai/synthesis-receipt.json":"2adbde7773bc8442dafb1a0fb8263f571684196195a4eea31ec2c1081930bd2f",
      "codeai/native-five-context-closed-presentation/candidate.diff":"f7b1d0cc68927f7cc6d83837e56e4a4271be317cd69ab5730f9bb8410125bf6d"})
    pref="qi-v675/"
    with zipfile.ZipFile(archive) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==220 and z.testzip() is None,"R1_CRC")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in fixed.items()),"R1_FIXED_MEMBERS")
        c=q("sandbox.json")
        need(c["status"]=="HOLD" and c["obstruction"]=="RuntimeError('SOURCE_MCP')" and c["head"]==R1_HEAD and c["tree"]==R1_TREE and c["base"]==BASE and c["base_tree"]==TREE and c["run"]==R1_RUN and c["source_blob"]=="778660abf3620043463e7a8e42e8956a38489f03" and c["source_sha256"]==fixed["candidate-source.lean"] and c["codeai_admitted"] and not c["independent_ci"] and not c["merge_authority"] and not c["mcp"]["passed"] and "direct" not in c and "lake" not in c,"R1_RECEIPT")
        old=b("candidate-source.lean")
        need(old==b("authored-proposal.lean") and old==subprocess.check_output(["git","show",R1_HEAD+":"+str(SOURCE)],cwd=CUR),"R1_SOURCE")
        need(cmd(CUR,"git","rev-parse",R1_HEAD+"^{tree}")==R1_TREE,"R1_TREE")
        expected=old.decode()
        for before,after in R1_REPAIRS:
            need(expected.count(before)==1,"R1_REPAIR_ANCHOR")
            expected=expected.replace(before,after,1)
        need(expected==txt,"R1_EXACT_REPAIR")
        inv=q("inventory.json");identity=lambda ds:[(d["kind"],d["name"]) for d in ds]
        need(inv==inventory(old.decode(),root) and identity(inv)==identity(ds) and len(ds)==37,"R1_DECLARATION_RETENTION")
        need(q("inputs-before.json")==q("inputs-after-mcp.json")==current and q("after-mcp-differences.json")==[],"R1_INPUT_STABILITY")
        need(q("parent-audit.json")["results"]==pa["results"] and pa["declarations"]==482,"R1_PARENT_AXIOMS")
        mp=q("mcp-source.json");need(mp==c["mcp"],"R1_SOURCE_MCP_RECEIPT")
        axes=mp["axioms"];full=structured(q("mcp-full.json"))
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,[d["name"] for d in inv])
        need(aa==axes and len(axes)==37 and full["success"] is False and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and not issues["missing"] and not issues["extra"] and not issues["duplicate"],"R1_COMPLETE_OBSERVATION")
        direct={ "selectedV675"+n for n in ("PreStep","PostStep","LeftStep","RightStep","LeftRespects","RightRespects")}
        blocked={"selectedV675Left","selectedV675Right"}
        bad={n:v for n,v in axes.items() if not set(v)<=AX}
        need(set(bad)==direct|blocked and all(set(v)-AX=={"sorryAx"} for v in bad.values()),"R1_AXIOM_OBSTRUCTION")
        terminal=q("source-declaration-observations.json")
        need({d["name"] for d in terminal if d["state"]=="diagnostic_observed"}==direct and {d["name"] for d in terminal if d["state"]=="blocked_observed"}==blocked and sum(d["state"]=="standard_axioms_observed" for d in terminal)==29,"R1_TERMINAL")
        errors=[v for v in full["items"] if v["severity"] in ("error","warning")]
        need(len(errors)==6 and all(v["severity"]=="error" for v in errors) and sum("motive is not type correct" in v["message"] for v in errors)==4 and sum("Application type mismatch" in v["message"] and "selectedV675Relations f h" in v["message"] and "motive is not type correct" not in v["message"] for v in errors)==2,"R1_DIAGNOSTICS")
        work=out/"r1-exact-patch-replay";work.mkdir()
        patch=work/"candidate.diff";write(patch,b("codeai/native-five-context-closed-presentation/candidate.diff"))
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==old and blob(work/SOURCE)==c["source_blob"],"R1_PATCH_REPLAY")
        for n in ("v674-independent.zip","v674-r1-failure.zip","v674-r2-failure.zip","v673-archive-audit.zip"):
            need(z.read(n)==(T/n).read_bytes(),"R1_NESTED:"+n)
        clean={n:v for n,v in axes.items() if n not in bad}
        need(len(clean)==29,"R1_CLEAN_COUNT")
        save(out/"r1-failure-cert.json",c)
        save(out/"r1-failure-replay.json",dict(head=R1_HEAD,artifact=R1_ART,archive_sha256=R1_DIG,crc_count=220,member_sha256={n:digest(z.read(n)) for n in ns},diagnostics=errors,clean_axioms=clean,forbidden_axioms=bad,exact_source_repair=True,statement_retention=True,patch_replayed=True,input_stable=True))
        return clean


def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v675_r2_sandbox.py",".github/workflows/qi-v675-r2-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==37 and len(th)==19,"DECLARATION_COUNT")
        write(out/"authored-proposal.lean",raw)
        current=parent(root,out);save(out/"inputs-before.json",current)
        clean=replay_r1(root,out,txt,ds,current,read(out/"parent-audit.json"))
        receipt["r1_failure_replayed"]=True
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
        need(all(mp["axioms"][n]==v for n,v in clean.items()),"R1_CLEAN_AXIOMS_RETAINED")
        receipt["preserved_r1_clean_axioms"]=len(clean)
        receipt["r1_forbidden_axioms_cleared"]=True
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V675_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V675_R2_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V675_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V675_R2_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
