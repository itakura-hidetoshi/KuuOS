"""Qi v6.68 R2: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, sys, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v668_mcp_helper as h
BASE="8767795919da8028c6bd09174c49ed12996598fa"
TREE="33caeb8175875f3052b79808486bfd68103540e4"
MOD="KUOS.Architecture.QiC60StrictReceiverBicategoryDescentV6_68"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV668."
PARENT="KUOS.Architecture.QiC60StrictNativeCoherenceDescentV6_67"
PNS="KUOS.Architecture.QiC60SharedEdgeV667."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="7ef8bb5441077fc194ef16edfb9b7ae262a6ff30"
PBLOB="090ac8465f2409835cfaf9efeb433e50bd3eb473"
PSHA="c87609cabff8a6a37f334247068e743b0679626a50983b9f7aab3f2cb7bea365"
POLE="5aad442d76c8cbaa572c5b416d561717c648c30161d1d350f20d656b7f514767"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV668\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV668\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v667_parent as old
    h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
    p=T/"v667-independent.zip"
    dig="c2b7a1bbbb52a910507c6ee65f23fedb4c9dd1f4a6ec6483276b5443fe749ae4"
    need(p.stat().st_size==6128312 and sha(p)==dig,"PARENT_ARCHIVE")
    rm=read(T/"v667-independent-run.json");am=read(T/"v667-independent-artifact.json")
    need(rm["id"]==48716322361 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16488163732 and am["workflow_run"]["id"]==48716322361 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==6128312 and not am["expired"],"PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==107 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v667/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))=="de779e9dfdecc04a65ff2b371ec0e40c15ff84b70fef34abf8e4ca7cfe650d52","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V667_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"],"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=z.read(pref+"candidate-source.lean");ole=z.read(pref+"import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1013 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==22 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==342 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v667-r1-sandbox.zip")
        need(digest(sb)=="dab83a18a6e20680867dc907bef6b735e92466bdc36ad9a60fbd37288af18ecc","PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==100 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            historical=zz.read("v666-independent.zip")
            need(digest(historical)=="10718a0705622a927f9cc1c13eb38ae6401ab2558d6c9beae122cd3b098e36e4" and historical==(T/"v666-independent.zip").read_bytes(),"PARENT_HISTORICAL_ARCHIVE")
            with zipfile.ZipFile(io.BytesIO(historical)) as hz:
                hn=hz.namelist();need(len(hn)==len(set(hn))==110 and hz.testzip() is None,"HISTORICAL_CRC")
        save(out/"v667-parent-cert.json",cert)
    inherited=out/"ancestor-recovery";inherited.mkdir()
    current=old.parent(root,inherited)
    need(current["local"].keys()==want["local"].keys(),"PARENT_LOCAL_SCOPE")
    need(all(current["local"][m]["source"]==v["source"] for m,v in want["local"].items()),"PARENT_SOURCE_SCOPE")
    need(all(current[k]==want[k] for k in want if k!="local"),"PARENT_EXTERNAL_SCOPE")
    oldaudit=read(inherited/"parent-audit.json")
    need(oldaudit["results"]==prev["results"],"ANCESTRAL_AXIOM_MATCH")
    want=deepcopy(want);want["local"][PARENT]=dict(source=PSHA,olean=POLE)
    pre,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta),"CURRENT_SOURCE_SCOPE")
    dest=root/".lake/build/lib/lean"/module_path(PARENT)
    restored=False
    if pre["local"][PARENT]["olean"] is None:
        need(not dest.exists() and not dest.is_symlink(),"PARENT_NO_OVERWRITE")
        write(dest,ole);need(sha(dest)==POLE,"PARENT_RESTORE")
        restored=True
    current,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta) and all(v["olean"] is not None for v in current["local"].values()),"PARENT_RECOVERY")
    save(out/"canonical-versus-historical-inputs.json",delta)
    save(out/"dependency-recovery.json",dict(parent_restored=restored,overwrites=0))
    expected=dict((k,v["axioms"]) for k,v in prev["results"].items());expected[PNS]=axes
    need(sum(len(x) for x in expected.values())==364,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=364,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current
import subprocess,time
from dataclasses import asdict
R1_HEAD="d9b170a1c899aa54c8f8a06b074baaa087a569b8"
R1_TREE="f4d2942669b81212f829994684764cd7ad053c5f"
R1_BRANCH="validation/qi-v668-r1-receiver-bicategory-descent-20261211"
SOURCE_SHA="f5e3e40aec100b9ee111b71088ce7f0e5c909a7b0153ac7c46457e06af1e60be"
ORIGINAL_BLOB="e4c1a028451664af5320aab03e179f033ce0a977"
FAIL_DIG="1c9295a01ac7036f4b20f14f04c6bb459a9b0677f30f727ceb1a833fde42b1c2"
DIRECT=["selectedV668Bicategory","selectedV668Hom_eq"]
CLEAN=["selectedV668LeftNatural","selectedV668RightNatural","selectedV668AssocNatural","SelectedV668Object","selectedV668Eval","selectedV668Eval_horizontal","selectedV668Eval_assoc","SelectedV668LocalReceiver","selectedV668LocalCategory","selectedV668LocalLiftFunctor","selectedV668LocalFullyFaithful","selectedV668LocalSurjective","selectedV668LocalHomEquivalence","selectedV668LocalHomEquivalence_functor","selectedV668LocalHorizontalFunctor","selectedV668GlobalHorizontalFunctor","selectedV668HorizontalLift","selectedV668FlagReflect","selectedV668LocalFaceReflect","selectedV668NoNOne","selectedV668LocalObstruction"]
def replay_failure(out,raw,ds):
    p=T/"v668-r1.zip"
    need(p.stat().st_size==6995683 and sha(p)==FAIL_DIG,"FAILURE_ZIP")
    rm=read(T/"v668-r1-run.json");am=read(T/"v668-r1-artifact.json")
    need(rm["id"]==48721664005 and rm["head_sha"]==R1_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","FAILURE_RUN")
    need(am["id"]==16490164921 and am["workflow_run"]["id"]==48721664005 and am["workflow_run"]["head_sha"]==R1_HEAD and am["digest"]=="sha256:"+FAIL_DIG and am["size_in_bytes"]==6995683 and not am["expired"],"FAILURE_META")
    jobs=read(T/"v668-r1-jobs.json")["jobs"];j=next(v for v in jobs if v["id"]==149769284607)
    need(j["head_sha"]==R1_HEAD and j["conclusion"]=="failure" and any(s["name"]=="Receiver bicategory descent actual source MCP direct Lean Lake import MCP" and s["conclusion"]=="failure" for s in j["steps"]) and any(s["name"]=="Preserve success and failure evidence" and s["conclusion"]=="success" for s in j["steps"]),"FAILURE_JOB")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)>0 and len(ns)==len(set(ns)) and z.testzip() is None,"FAILURE_CRC")
        pref="qi-v668/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("sandbox.json");mp=q("mcp-source.json");full=q("mcp-full.json");terminal=q("source-declaration-observations.json")
        need(cert["head"]==R1_HEAD and cert["tree"]==R1_TREE and cert["base"]==BASE and cert["base_tree"]==TREE and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and cert["source_blob"]==ORIGINAL_BLOB and cert["source_sha256"]==SOURCE_SHA and not cert["independent_ci"] and not cert["merge_authority"],"R1_CERT")
        need(raw==z.read(pref+"candidate-source.lean") and digest(raw)==SOURCE_SHA and q("inventory.json")==ds and len(ds)==23,"R1_SOURCE")
        need(cert["mcp"]==mp and not mp["passed"] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=False,timed_out=False),"R1_MCP")
        observed=structured(full);aa,issues=audit("\n".join(v["message"] for v in observed["items"]),NS,[d["name"] for d in ds])
        need(aa==mp["axioms"] and not observed["partial"] and not observed["timed_out"] and observed["failed_dependencies"]==[],"R1_RAW_MCP")
        need(len(terminal)==23 and [d["name"] for d in terminal]==[d["name"] for d in ds] and all(d["print_observed"] for d in terminal),"R1_TERMINAL")
        direct=[d["name"] for d in terminal if d["state"]=="diagnostic_observed"]
        blocked=[d["name"] for d in terminal if d["state"]=="blocked_observed"]
        clean={d["name"]:mp["axioms"][d["name"]] for d in terminal if d["state"]=="standard_axioms_observed"}
        need(direct==DIRECT and list(clean)==CLEAN and not blocked and len(clean)==21 and all(set(a)<=AX for a in clean.values()),"R1_FAILURE_SCOPE")
        diagnostics={d["name"]:d["local_diagnostics"] for d in terminal if d["name"] in DIRECT}
        need(all(len(v)==2 for v in diagnostics.values()) and "implicit lambda feature" in diagnostics[DIRECT[0]][0]["message"] and "Not a definitional equality" in diagnostics[DIRECT[1]][0]["message"],"R1_EXACT_DIAGNOSTICS")
        expected=q("inputs-before.json");pa=q("parent-audit.json")
        need(expected==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and len(expected["local"])==1014 and len(expected["external"])==121,"R1_INPUT_STABLE")
        need(pa["declarations"]==364 and all(v["passed"] for v in pa["results"].values()),"R1_PARENT_AUDIT")
        hist=z.read("v667-independent.zip")
        need(hist==(T/"v667-independent.zip").read_bytes() and digest(hist)=="c2b7a1bbbb52a910507c6ee65f23fedb4c9dd1f4a6ec6483276b5443fe749ae4","R1_PARENT_ARCHIVE")
        # The complete per-member map is stored outside the CodeAI intent to
        # keep intent size bounded. Its digest binds the evidence to admission.
        archive=dict(run=48721664005,job=149769284607,artifact=16490164921,zip_sha256=FAIL_DIG,crc_count=len(ns),member_sha256={n:digest(z.read(n)) for n in ns})
        save(out/"failure-archive-audit.json",archive)
    summary=dict(history=[dict(run=48721664005,head=R1_HEAD,artifact=16490164921,zip_sha256=FAIL_DIG,crc_count=len(ns),member_map_receipt_sha256=sha(out/"failure-archive-audit.json"))],direct_diagnostics=diagnostics,dependent_blocks=blocked,clean_axioms=clean,source_sha256=SOURCE_SHA,obstruction=cert["obstruction"])
    save(out/"failure-replay.json",summary)
    return full,terminal,summary,expected,pa

def repair_form(original):
    pairs=[["  whiskerLeft f η := selectedV666GlobalHorizontal (𝟙 f) η","  whiskerLeft {_ _ _} f {_ _} η := selectedV666GlobalHorizontal (𝟙 f) η"],["  whiskerRight η h := selectedV666GlobalHorizontal η (𝟙 h)","  whiskerRight {_ _ _} {_ _} η h := selectedV666GlobalHorizontal η (𝟙 h)"]]
    candidate=original
    for before,after in pairs:
        need(candidate.count(before)==1,"REPAIR_EXACT_BOUNDARY")
        candidate=candidate.replace(before,after)
    need(candidate!=original,"REPAIR_NONTRIVIAL")
    return candidate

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


def admit_repair(out, original, full, terminal, failure, candidate, root):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=R1_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60SharedEdgeGlobalNativeBicategoryV6_26.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60StrictNativeCoherenceDescentV6_67.lean")}
    need(repo[target]==original and digest(original.encode())==SOURCE_SHA,"R1_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v668-r2-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r2",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["retain exact R1 failed run, complete archive and actual R1 terminal observations","repair only the whiskerLeft and whiskerRight binder lists using the exact implicit argument positions of v6.26; preserve all theorem statements and all bicategory laws","only actual source MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked original; preserve all 23 declarations and theorem statements and all 21 unaffected R1 axiom sets"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1_BRANCH,tree_digest=R1_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(failure),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"explicit-whisker-implicit-boundaries":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r2",intent_text="Actual full R1 MCP observed 23 declarations: two diagnosed declarations, 21 clean axiom sets, no blocked declarations. Explicitly bind whiskerLeft and whiskerRight implicit boundaries following the certified v6.26 instance. Preserve all theorem statements and all clean axiom sets. Evidence: "+json.dumps(failure,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r2",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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
        need(raw.decode()==candidate,"EXACT_LIMITED_REPAIR");inventory(raw.decode(),root);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]










def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==R1_HEAD and cmd(CUR,"git","rev-parse","HEAD~2")==BASE and cmd(CUR,"git","rev-parse",R1_HEAD+"^{tree}")==R1_TREE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={"A\tscripts/qi_v668_r2_codeai_sandbox.py","A\t.github/workflows/qi-v668-r2-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",R1_HEAD,head).splitlines())==allowed and blob(CUR/SOURCE)==ORIGINAL_BLOB,"ADDITIVE_SCOPE")
        original=(CUR/SOURCE).read_bytes();txt=original.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"original-source.lean",original);save(out/"original-inventory.json",ds)
        full,terminal,failure,expected,pa=replay_failure(out,original,ds)
        receipt["failure_replayed"]=True
        current=parent(root,out);need(current==expected,"R1_EXACT_INPUTS")
        need(read(out/"parent-audit.json")["results"]==pa["results"],"R1_PARENT_AXES")
        save(out/"inputs-before.json",current)
        candidate=repair_form(txt)
        portfolio=admit_repair(out/"codeai",txt,full,terminal,failure,candidate,root)
        need(len(portfolio)==1,"CODEAI_PORTFOLIO")
        label,raw=portfolio[0];txt=raw.decode();ds=inventory(txt,root)
        need([d["name"] for d in ds]==names and [d["name"] for d in ds if d["kind"]=="theorem"]==th,"DECLARATION_RETENTION")
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        receipt.update(source_blob=blob(out/"candidate-source.lean"),source_sha256=digest(raw),declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_provider="bounded_authored_strategy_not_live_model",selected_candidate=label,original_source_sha256=SOURCE_SHA)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        retained=sum(mp["axioms"].get(k)==v for k,v in failure["clean_axioms"].items())
        receipt["preserved_r1_axioms"]=retained
        eligible=mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw and retained==21
        save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,preserved_r1_axioms=retained,merge_authority=False))
        need(eligible,"SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct;need(direct["passed"],"DIRECT")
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
        receipt["status"]="QI_V668_R2_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V668_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V668_R2_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
