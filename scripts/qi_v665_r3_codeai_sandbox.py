"""Qi v6.65 R1: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, sys, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v665_mcp_helper as h
BASE="a216458393866d262274070a8262149503979f12"
TREE="30cdc4a9c08cfcc14a84e156fde84729c171378f"
MOD="KUOS.Architecture.QiC60StrictComparisonDescentV6_65"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV665."
PARENT="KUOS.Architecture.QiC60StrictCornerDescentV6_64"
PNS="KUOS.Architecture.QiC60SharedEdgeV664."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="901d4bab15ea0649b72495442080fb15d688159e"
PBLOB="ceac21ff43635281235b7d5ade23aa121fec9fbf"
PSHA="3e84592ccc4ba85f399d1c09ebbb9b1278d925f26b3ea493846bf3c29a4ca58e"
POLE="4296b30a848ec52ee473b285143e106d94551c856d872d0aa6dcbededa22e9cd"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive) ([sS]electedV665\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV665\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v664_parent as old
    # The imported historical helper binds its module globals; restore the
    # new evaluation module before source checks.
    h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
    for name,size,dig in ARCHIVES:
        p=T/name;need(p.stat().st_size==size and sha(p)==dig,"ARCHIVE:"+name)
    p=T/"v664-independent.zip"
    need(p.stat().st_size==1911908 and sha(p)=="6e058bbfa5eb1c9258ec2740a85a8e1574189595621c446e32771bf278be87ce","PARENT_ARCHIVE")
    rm=read(T/"v664-independent-run.json");am=read(T/"v664-independent-artifact.json")
    need(rm["head_sha"]==PHEAD and rm["conclusion"]=="success" and rm["status"]=="completed" and rm["id"]==48556461466,"PARENT_RUN")
    need(am["id"]==16411681099 and am["workflow_run"]["id"]==48556461466 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:6e058bbfa5eb1c9258ec2740a85a8e1574189595621c446e32771bf278be87ce","PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==65 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v664/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))=="7587e3c7cf0ea2491dbc85e271c70404f58eef53b44d5f52018f842699d15bd3","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V664_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"],"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=z.read(pref+"candidate-source.lean");ole=z.read(pref+"import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1010 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==18 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==276 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v664-sandbox.zip")
        need(digest(sb)=="cb0e72ef826a8f491b40d17643b41d00ab71eab6c6dfc4159042750a01ecd3d5","PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==57 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
        save(out/"v664-parent-cert.json",cert)
    # Restore missing ancestral dependencies using the previously audited
    # exact recovery routine. Existing canonical files are never replaced.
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
    need(sum(len(x) for x in expected.values())==294,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=294,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current

import subprocess,time
from dataclasses import asdict
R1_HEAD="08da26e884d3a2525b3b4bd311568910f03e4d2f"
R1_TREE="f74ccf1d4aed9a492ebb2932aefb87dc047d09e9"
R1_BRANCH="validation/qi-v665-r1-strict-comparison-descent-20261211"
SOURCE_SHA="e0b822ae96855b482ec4570c6ccc9310780514d334fcfff044ee9be10ae3a29f"
R1_DIG="082a91916b72b6693d996cdd95d365ee79a89054a078896dd18425c69fda0c4b"
def replay_failure(out,raw,ds):
    p=T/"v665-r1.zip"
    need(p.stat().st_size==613826 and sha(p)==R1_DIG,"R1_ZIP")
    rm=read(T/"v665-r1-run.json");am=read(T/"v665-r1-artifact.json")
    need(rm["id"]==48651537772 and rm["head_sha"]==R1_HEAD and rm["conclusion"]=="failure" and rm["status"]=="completed","R1_RUN")
    need(am["id"]==16458363071 and am["workflow_run"]["head_sha"]==R1_HEAD and am["workflow_run"]["id"]==48651537772 and am["digest"]=="sha256:"+R1_DIG,"R1_META")
    jobs=read(T/"v665-r1-jobs.json")["jobs"]
    need(any(j["id"]==149527987970 and j["head_sha"]==R1_HEAD and j["conclusion"]=="failure" for j in jobs),"R1_JOB")
    fixed={"sandbox.json":"3a179686e30c8db5250373b753f64f253195ef274cc2fcad78615baef9ad2511","mcp-full.json":"747ac6f91f0ddf8e7958b64f0f66e46dc2b31486df193276292f0e08b7ec5b11","source-declaration-observations.json":"48763f6990f36099cf22f537c5de35da322fb0a7e48e01f2d5be8b38e3d11a32","parent-audit.json":"b86f61c983ee3f745bb1b1d61dd2b0e5e1e86535cb416e7ec866062f40ba110d","inputs-before.json":"169e733888a44246e5ab0fa36bbf7ce12a941ad615363a3967730f36e67c7b2c"}
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==44 and z.testzip() is None,"R1_CRC")
        pref="qi-v665/"; q=lambda n:json.loads(z.read(pref+n))
        need(all(digest(z.read(pref+n))==d for n,d in fixed.items()),"R1_FIXED_MEMBERS")
        cert=q("sandbox.json");full=q("mcp-full.json");terminal=q("source-declaration-observations.json")
        need(cert["head"]==R1_HEAD and cert["tree"]==R1_TREE and cert["base"]==BASE and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and not cert["independent_ci"] and not cert["merge_authority"],"R1_CERT")
        need(raw==z.read(pref+"candidate-source.lean") and digest(raw)==SOURCE_SHA and q("inventory.json")==ds,"R1_SOURCE")
        mp=cert["mcp"];need(mp==q("mcp-source.json") and not mp["passed"] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=False,timed_out=False),"R1_MCP")
        structured(full)
        direct=[d["name"] for d in terminal if d["state"]=="diagnostic_observed"]
        blocked=[d["name"] for d in terminal if d["state"]=="blocked_observed"]
        clean={d["name"]:mp["axioms"][d["name"]] for d in terminal if d["state"]=="standard_axioms_observed"}
        need(len(terminal)==27 and [d["name"] for d in terminal]==[d["name"] for d in ds] and set(direct)=={"selectedV665PathNatural","selectedV665FlagRead","selectedV665FlagEquiv","selectedV665FaceReflect","selectedV665Restrict","selectedV665Lift_site_app"} and len(blocked)==9 and len(clean)==12 and all(set(a)<=AX for a in clean.values()),"R1_SCOPE")
        expected=q("inputs-before.json")
        need(expected==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[],"R1_STABILITY")
        pa=q("parent-audit.json");need(pa["declarations"]==294 and all(x["passed"] for x in pa["results"].values()),"R1_PARENT")
        summary=dict(head=R1_HEAD,tree=R1_TREE,run=48651537772,job=149527987970,artifact=16458363071,zip_sha256=R1_DIG,crc_count=44,member_sha256={n:digest(z.read(n)) for n in ns},direct_diagnostics=direct,dependent_blocks=blocked,clean_axioms=clean,source_sha256=SOURCE_SHA,obstruction=cert["obstruction"])
    save(out/"r1-failure-replay.json",summary)
    return full,terminal,summary,expected,pa

def repair_form(original):
    start="  let A := selectedV664Project ⋙ F\n"
    end="\nabbrev SelectedV665Compatible"
    need(original.count(start)==1 and original.count(end)==1,"PROOF_BOUNDARY")
    i=original.index(start);j=original.index(end,i)
    proof="""  let A : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ F
  let B : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ G
  change A.map p ≫ η f = η e ≫ B.map p
  refine Paths.induction (V := Edge)
    (P := fun {x y} t => A.map t ≫ η y = η x ≫ B.map t) ?_ ?_ p
  · intro v
    change A.map (𝟙 ((Paths.of Edge).obj v)) ≫ η v =
      η v ≫ B.map (𝟙 ((Paths.of Edge).obj v))
    calc
      A.map (𝟙 ((Paths.of Edge).obj v)) ≫ η v =
          𝟙 (A.obj ((Paths.of Edge).obj v)) ≫ η v :=
        congrArg (fun k => k ≫ η v) (A.map_id ((Paths.of Edge).obj v))
      _ = η v := Category.id_comp _
      _ = η v ≫ 𝟙 (B.obj ((Paths.of Edge).obj v)) := (Category.comp_id _).symm
      _ = η v ≫ B.map (𝟙 ((Paths.of Edge).obj v)) :=
        congrArg (fun k => η v ≫ k) (B.map_id ((Paths.of Edge).obj v)).symm
  · intro u v w prior step ih
    let t := (Paths.of Edge).map step
    change A.map prior ≫ η v = η u ≫ B.map prior at ih
    have ht : A.map t ≫ η w = η v ≫ B.map t := by
      funext q
      exact h ⟨v, w, step⟩ q
    change A.map (prior ≫ t) ≫ η w = η u ≫ B.map (prior ≫ t)
    calc
      A.map (prior ≫ t) ≫ η w = (A.map prior ≫ A.map t) ≫ η w :=
        congrArg (fun k => k ≫ η w) (A.map_comp prior t)
      _ = A.map prior ≫ (A.map t ≫ η w) := Category.assoc _ _ _
      _ = A.map prior ≫ (η v ≫ B.map t) :=
        congrArg (fun k => A.map prior ≫ k) ht
      _ = (A.map prior ≫ η v) ≫ B.map t := (Category.assoc _ _ _).symm
      _ = (η u ≫ B.map prior) ≫ B.map t :=
        congrArg (fun k => k ≫ B.map t) ih
      _ = η u ≫ (B.map prior ≫ B.map t) := Category.assoc _ _ _
      _ = η u ≫ B.map (prior ≫ t) :=
        congrArg (fun k => η u ≫ k) (B.map_comp prior t).symm
"""
    candidate=original[:i]+proof+original[j:]
    candidate=re.sub(r"(?<![\w.])whiskerRight\b","Functor.whiskerRight",candidate)
    candidate=re.sub(r"(?<![\w.])whiskerLeft\b","Functor.whiskerLeft",candidate)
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


def admit_repair(out, original, full, terminal, r2failure, candidate, root):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=R2_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/Kuu/F112/PolygonDisk.lean","formal/KUOS/Architecture/QiC60FiniteWitnessedHolonomyV6_58.lean")}
    need(repo[target]==original and digest(original.encode())==SOURCE_SHA,"R1_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v665-r3-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r3",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["retain R1 and R2 actual terminal observations and both complete failure archives","repair only the R2 path naturality proof by typed equality intermediates and Eq.trans; preserve the R2 qualified whiskering and every theorem statement","only actual source MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked original; preserve all 27 declarations and theorem statements and the 16 unaffected R2 axiom sets including all 12 R1 clean axiom sets"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R2_BRANCH,tree_digest=R2_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(r2failure),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R2_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"typed-eq-trans-path-induction":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r3",intent_text="Actual full R2 MCP observed 27 declarations: one directly diagnosed path theorem with two Trans Eq Eq errors, ten dependent blocks, sixteen clean axiom sets. Replace calc chaining by separately typed equalities and explicit Eq.trans. Preserve all R2 namespace repairs and all mathematical statements. Evidence: "+json.dumps(r2failure,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r3",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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










R2_HEAD="700cd69b76ef5bf553377b80d5c59c3c439fc1fd"
R2_TREE="ac1e008d56ec0f42403d5246fe3b424b4ffe767f"
R2_BRANCH="validation/qi-v665-r2-codeai-20261211"
R2_DIG="a34ee6394d28b8c75026abeb110af642aabeb3f3e8f43fa492970b9636beb182"
R2_SOURCE_SHA="97329d903dd83ac69095be3143c9602e0dcd907cd16ea11524e3f315c9d59197"
R2_BLOB="cbc2415f5748a4e77f93b7a04f1722d330ef8757"
def replay_r2(out,original,prior,expected,pa,root):
    p=T/"v665-r2.zip"
    need(p.stat().st_size==1235102 and sha(p)==R2_DIG,"R2_ZIP")
    rm=read(T/"v665-r2-run.json");am=read(T/"v665-r2-artifact.json")
    need(rm["id"]==48663813929 and rm["head_sha"]==R2_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","R2_RUN")
    need(am["id"]==16464851871 and am["workflow_run"]["head_sha"]==R2_HEAD and am["workflow_run"]["id"]==48663813929 and am["digest"]=="sha256:"+R2_DIG,"R2_META")
    jobs=read(T/"v665-r2-jobs.json")["jobs"]
    need(any(j["id"]==149571490065 and j["head_sha"]==R2_HEAD and j["conclusion"]=="failure" for j in jobs),"R2_JOB")
    fixed={"sandbox.json":"6e70c4eeb44d5d514061f543ad8526894fbb41af77cecd04033d4a5144351345","mcp-full.json":"dc750f50f6e11da9aa9129986fb4c5c9f6d50edf09701a65e59fcb5da1a637d0","source-declaration-observations.json":"990f26c51b2500e0e1b5d2d15c44faf2c44dbf68c586894ec6f2219dfc41774a","parent-audit.json":"21afa56409a87d374ac8d46525ae2251470e0aab0eaa84224095fb940d591611","inputs-before.json":"169e733888a44246e5ab0fa36bbf7ce12a941ad615363a3967730f36e67c7b2c","repair-selection.json":"3bfdfdf4e05712fe0600e883713da1409a45334d43cd50d3f498c576d8f7ecf4","r1-failure-replay.json":"793b621209f36a3c3e160eb97bc91272441edb1dbd4a3125e58d2fbaccdbb1c6","codeai/synthesis-receipt.json":"cd8f15bf1a5436fd3da23652b4a2eedb136f65545bf3645f405724c0d97dff98","codeai/portfolio.json":"c5b90baf71ad57bfdec5ec12f6c0f7358a0d198a8f5f42fddd864ba7b43017ec"}
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==63 and z.testzip() is None,"R2_CRC")
        pref="qi-v665/";q=lambda n:json.loads(z.read(pref+n))
        need(all(digest(z.read(pref+n))==d for n,d in fixed.items()),"R2_FIXED_MEMBERS")
        cert=q("sandbox.json");full=q("mcp-full.json");terminal=q("source-declaration-observations.json")
        need(cert["head"]==R2_HEAD and cert["tree"]==R2_TREE and cert["base"]==BASE and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and not cert["independent_ci"] and not cert["merge_authority"] and cert["codeai_admitted"] and cert["r1_reobserved"] and cert["preserved_r1_axioms"]==12,"R2_CERT")
        need(z.read("v665-r1.zip")== (T/"v665-r1.zip").read_bytes() and q("r1-failure-replay.json")==prior,"R1_NESTED_REPLAY")
        raw=z.read(pref+"candidate-source.lean")
        need(z.read(pref+"original-source.lean")==original and raw==repair_form(original.decode()).encode() and digest(raw)==R2_SOURCE_SHA and cert["source_blob"]==R2_BLOB and cert["source_sha256"]==R2_SOURCE_SHA,"R2_SOURCE")
        ds=inventory(raw.decode(),root)
        need(ds==q("inventory.json"),"R2_INVENTORY")
        mp=cert["mcp"]
        need(mp==q("mcp-source.json") and not mp["passed"] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=False,timed_out=False),"R2_MCP")
        structured(full)
        direct=[d["name"] for d in terminal if d["state"]=="diagnostic_observed"]
        blocked=[d["name"] for d in terminal if d["state"]=="blocked_observed"]
        clean={d["name"]:mp["axioms"][d["name"]] for d in terminal if d["state"]=="standard_axioms_observed"}
        need(len(terminal)==27 and [d["name"] for d in terminal]==[d["name"] for d in ds] and direct==["selectedV665PathNatural"] and len(blocked)==10 and len(clean)==16 and all(set(a)<=AX for a in clean.values()),"R2_SCOPE")
        diag=next(d for d in terminal if d["name"]==direct[0])["local_diagnostics"]
        need(len(diag)==2 and all("failed to synthesize" in d["message"] and "Trans Eq Eq" in d["message"] for d in diag),"R2_DIAGNOSTIC")
        need(all(clean[k]==v for k,v in prior["clean_axioms"].items()),"R2_RETAINS_R1")
        need(expected==q("inputs-before.json")==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[],"R2_STABILITY")
        need(q("parent-audit.json")["results"]==pa["results"],"R2_PARENT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["source_sha256"]==R2_SOURCE_SHA and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"R2_CODEAI")
        summary=dict(head=R2_HEAD,tree=R2_TREE,run=48663813929,job=149571490065,artifact=16464851871,zip_sha256=R2_DIG,crc_count=63,member_sha256={n:digest(z.read(n)) for n in ns},direct_diagnostics=direct,dependent_blocks=blocked,clean_axioms=clean,source_sha256=R2_SOURCE_SHA,obstruction=cert["obstruction"],prior_r1=prior)
    save(out/"r2-failure-replay.json",summary)
    write(out/"r2-source.lean",raw)
    return raw,full,terminal,summary

def repair_r3(original):
    start="  let A : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ F\n"
    end="\nabbrev SelectedV665Compatible"
    need(original.count(start)==1 and original.count(end)==1,"R3_PROOF_BOUNDARY")
    i=original.index(start);j=original.index(end,i)
    proof="""  let A : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ F
  let B : Kuu.Raw Edge ⥤ SelectedV625Global a b := selectedV664Project ⋙ G
  change A.map p ≫ η f = η e ≫ B.map p
  refine Paths.induction (V := Edge)
    (P := fun {x y} t => A.map t ≫ η y = η x ≫ B.map t) ?_ ?_ p
  · intro v
    let x := (Paths.of Edge).obj v
    change A.map (𝟙 x) ≫ η v = η v ≫ B.map (𝟙 x)
    have h₁ : A.map (𝟙 x) ≫ η v = 𝟙 (A.obj x) ≫ η v :=
      congrArg (fun k => k ≫ η v) (A.map_id x)
    have h₂ : 𝟙 (A.obj x) ≫ η v = η v := Category.id_comp _
    have h₃ : η v ≫ 𝟙 (B.obj x) = η v := Category.comp_id _
    have h₄ : η v ≫ B.map (𝟙 x) = η v ≫ 𝟙 (B.obj x) :=
      congrArg (fun k => η v ≫ k) (B.map_id x)
    exact Eq.trans h₁ (Eq.trans h₂ (Eq.symm (Eq.trans h₄ h₃)))
  · intro u v w prior step ih
    let t := (Paths.of Edge).map step
    change A.map prior ≫ η v = η u ≫ B.map prior at ih
    have ht : A.map t ≫ η w = η v ≫ B.map t := by
      funext q
      exact h ⟨v, w, step⟩ q
    change A.map (prior ≫ t) ≫ η w = η u ≫ B.map (prior ≫ t)
    have h₁ : A.map (prior ≫ t) ≫ η w = (A.map prior ≫ A.map t) ≫ η w :=
      congrArg (fun k => k ≫ η w) (A.map_comp prior t)
    have h₂ : (A.map prior ≫ A.map t) ≫ η w =
        A.map prior ≫ (A.map t ≫ η w) := Category.assoc _ _ _
    have h₃ : A.map prior ≫ (A.map t ≫ η w) =
        A.map prior ≫ (η v ≫ B.map t) :=
      congrArg (fun k => A.map prior ≫ k) ht
    have h₄ : (A.map prior ≫ η v) ≫ B.map t =
        A.map prior ≫ (η v ≫ B.map t) := Category.assoc _ _ _
    have h₅ : (A.map prior ≫ η v) ≫ B.map t =
        (η u ≫ B.map prior) ≫ B.map t :=
      congrArg (fun k => k ≫ B.map t) ih
    have h₆ : (η u ≫ B.map prior) ≫ B.map t =
        η u ≫ (B.map prior ≫ B.map t) := Category.assoc _ _ _
    have h₇ : η u ≫ B.map (prior ≫ t) =
        η u ≫ (B.map prior ≫ B.map t) :=
      congrArg (fun k => η u ≫ k) (B.map_comp prior t)
    exact Eq.trans h₁ (Eq.trans h₂ (Eq.trans h₃
      (Eq.trans (Eq.symm h₄) (Eq.trans h₅ (Eq.trans h₆ (Eq.symm h₇))))))
"""
    return original[:i]+proof+original[j:]

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==R2_HEAD and cmd(CUR,"git","rev-parse",R2_HEAD+"^")==R1_HEAD and cmd(CUR,"git","rev-parse",R2_HEAD+"^{tree}")==R2_TREE and cmd(CUR,"git","rev-parse",R1_HEAD+"^")==BASE and cmd(CUR,"git","rev-parse",R1_HEAD+"^{tree}")==R1_TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v665_r1_sandbox.py",".github/workflows/qi-v665-r1-sandbox.yml","scripts/qi_v665_r2_codeai_sandbox.py",".github/workflows/qi-v665-r2-sandbox.yml","scripts/qi_v665_r3_codeai_sandbox.py",".github/workflows/qi-v665-r3-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"original-source.lean",raw);save(out/"original-inventory.json",ds)
        full,terminal,failure,expected,pa=replay_failure(out,raw,ds)
        receipt["r1_reobserved"]=True
        r2raw,full2,terminal2,failure2=replay_r2(out,raw,failure,expected,pa,root)
        receipt["r2_reobserved"]=True
        current=parent(root,out);need(current==expected,"R1_EXACT_INPUTS")
        need(read(out/"parent-audit.json")["results"]==pa["results"],"R1_PARENT_AXES")
        save(out/"inputs-before.json",current)
        candidate=repair_r3(r2raw.decode())
        portfolio=admit_repair(out/"codeai",txt,full2,terminal2,failure2,candidate,root)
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
        retained2=sum(mp["axioms"].get(k)==v for k,v in failure2["clean_axioms"].items())
        receipt["preserved_r2_axioms"]=retained2
        eligible=mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw and retained==12 and retained2==16
        save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,preserved_r1_axioms=retained,preserved_r2_axioms=retained2,merge_authority=False))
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
        receipt["status"]="QI_V665_R3_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V665_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V665_R3_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
