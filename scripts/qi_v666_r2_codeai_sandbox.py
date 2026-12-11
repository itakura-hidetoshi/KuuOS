"""Qi v6.66 R2: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, sys, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v666_mcp_helper as h
BASE="b11fe75cb8a3c39c51d60c36183832f61335695e"
TREE="ce9f42d31dd9f1bff9fc9494f89ce2fa366a3e02"
MOD="KUOS.Architecture.QiC60StrictHorizontalComparisonDescentV6_66"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV666."
PARENT="KUOS.Architecture.QiC60StrictComparisonDescentV6_65"
PNS="KUOS.Architecture.QiC60SharedEdgeV665."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="ccb47ce94c5abd93936ac65fb33a273723553b19"
PBLOB="56cd567b1b2cbc23323d194f78cbf593cff3b7fc"
PSHA="42dcfa49c32b3cefa68688ce225d8b3f7c1a2648f176e077ba63a805fb3b0f9d"
POLE="b28c2afa2da956075b12576db5dbe59f92d5e35689cba2539cc131f76f40fdb8"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive) ([sS]electedV666\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV666\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v665_parent as old
    h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
    p=T/"v665-independent.zip"
    dig="635d996d188370cc6a017706865c209085c95379a7cd7407f0c368d99e488c0a"
    need(p.stat().st_size==5820875 and sha(p)==dig,"PARENT_ARCHIVE")
    rm=read(T/"v665-independent-run.json");am=read(T/"v665-independent-artifact.json")
    need(rm["id"]==48673547127 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16467904005 and am["workflow_run"]["id"]==48673547127 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==5820875 and not am["expired"],"PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==93 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v665/";q=lambda n:json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))=="6a8ea008a2281fba2fb9c6d715cce9c3f53f21dc4226785d11ffee6dd325cfd2","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V665_R3_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"],"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=z.read(pref+"candidate-source.lean");ole=z.read(pref+"import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1011 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==27 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==294 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v665-sandbox.zip")
        need(digest(sb)=="86cbcd6f53ae1b478bf1a7ed38bfe206f082f5dfdc40414da9a3a0d1d7c665d9","PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==96 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            for k,count,hashval in (("r1",44,"082a91916b72b6693d996cdd95d365ee79a89054a078896dd18425c69fda0c4b"),("r2",63,"a34ee6394d28b8c75026abeb110af642aabeb3f3e8f43fa492970b9636beb182")):
                rr=zz.read("v665-"+k+".zip")
                need(digest(rr)==hashval,"PARENT_FAILURE_SHA:"+k)
                with zipfile.ZipFile(io.BytesIO(rr)) as fz:
                    need(len(fz.namelist())==len(set(fz.namelist()))==count and fz.testzip() is None,"PARENT_FAILURE_CRC:"+k)
        save(out/"v665-parent-cert.json",cert)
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
    need(sum(len(x) for x in expected.values())==321,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=321,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current
import subprocess,time
from dataclasses import asdict
R1C_HEAD="965848d166e74b236ffc77a410d3073cd20d2aba"
R1C_TREE="1d442a1a2a3151810200818605ca508f4d7ffaac"
R1C_BRANCH="validation/qi-v666-r1c-fixed-ancestry-20261211"
SOURCE_SHA="2e3ade8e1b73524a99a15062d9623da5703160c51e72fe0526f3724bdbe834cf"
ORIGINAL_BLOB="cd78eae3b563e81a4605781b7153989843cd7cc4"
HISTORY=(
    ("r1","0d0f9e6f4bf4635896e366fcb1472821b07f22ce",48686715261,149651281868,16474927059,390570,"3bb0f114fbf12eea13b0802912e7408f1963c879b958c853b4d6940125a07996","Restore exact v6.65 canonical cache from the fixed publisher"),
    ("r1b","e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389",48686898821,149651921020,16474818167,393922,"d3e89ba0f6a5b525f967731274a324394c80c0d99ad7aa4a821cfedff3bef618","Strict comparison descent source MCP direct Lean Lake import MCP"),
    ("r1c","965848d166e74b236ffc77a410d3073cd20d2aba",48687089092,149652579607,16475512452,713878,"be170fde4bf8faa5210923e109b2ebc55f11a604598d6c882c8955b6a1f9ca07","Strict comparison descent source MCP direct Lean Lake import MCP"))
DIRECT=["selectedV666GlobalHorizontal","selectedV666Global_interchange","selectedV666Local_interchange"]
CLEAN=["selectedV666Pair","selectedV666Receiver","selectedV666Components","selectedV666Unique_iff","selectedV666Obstruction","selectedV666StrictInterchange","selectedV666StrictLeftUnit","selectedV666StrictRightUnit","selectedV666StrictAssoc"]

def replay_failure(out,raw,ds):
    summaries=[]
    for label,head,rid,jid,aid,size,dig,failed in HISTORY:
        tag="v666-"+label;p=T/(tag+".zip")
        need(p.stat().st_size==size and sha(p)==dig,"FAILURE_ZIP:"+label)
        rm=read(T/(tag+"-run.json"));am=read(T/(tag+"-artifact.json"))
        need(rm["id"]==rid and rm["head_sha"]==head and rm["status"]=="completed" and rm["conclusion"]=="failure","FAILURE_RUN:"+label)
        need(am["id"]==aid and am["workflow_run"]["id"]==rid and am["workflow_run"]["head_sha"]==head and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==size and not am["expired"],"FAILURE_META:"+label)
        jobs=read(T/(tag+"-jobs.json"))["jobs"]
        job=next(j for j in jobs if j["id"]==jid)
        need(job["head_sha"]==head and job["conclusion"]=="failure" and any(s["name"]==failed and s["conclusion"]=="failure" for s in job["steps"]) and any(s["name"]=="Preserve success and failure evidence" and s["conclusion"]=="success" for s in job["steps"]),"FAILURE_JOB:"+label)
        with zipfile.ZipFile(p) as z:
            ns=z.namelist();need(len(ns)>0 and len(ns)==len(set(ns)) and z.testzip() is None,"FAILURE_CRC:"+label)
            summaries.append(dict(label=label,head=head,run=rid,job=jid,artifact=aid,zip_sha256=dig,crc_count=len(ns),member_sha256={n:digest(z.read(n)) for n in ns},failed_step=failed))
            if label=="r1b":
                cert=json.loads(z.read("qi-v666/sandbox.json"))
                need(cert["head"]==head and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('BIND')" and not cert["merge_authority"],"R1B_OBSTRUCTION")
            if label=="r1c":
                pref="qi-v666/";q=lambda n:json.loads(z.read(pref+n))
                cert=q("sandbox.json");mp=q("mcp-source.json");full=q("mcp-full.json");terminal=q("source-declaration-observations.json")
                need(cert["head"]==R1C_HEAD and cert["tree"]==R1C_TREE and cert["base"]==BASE and cert["base_tree"]==TREE and cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and cert["source_blob"]==ORIGINAL_BLOB and cert["source_sha256"]==SOURCE_SHA and not cert["independent_ci"] and not cert["merge_authority"],"R1C_CERT")
                need(raw==z.read(pref+"candidate-source.lean") and digest(raw)==SOURCE_SHA and q("inventory.json")==ds and len(ds)==21,"R1C_SOURCE")
                need(cert["mcp"]==mp and not mp["passed"] and mp["full_coverage"]==dict(failed_dependencies=[],partial=False,success=False,timed_out=False),"R1C_MCP")
                observed=structured(full)
                aa,issues=audit("\n".join(v["message"] for v in observed["items"]),NS,[d["name"] for d in ds])
                need(aa==mp["axioms"] and observed["partial"] is False and observed["timed_out"] is False and observed["failed_dependencies"]==[],"R1C_RAW_MCP")
                need(len(terminal)==21 and [d["name"] for d in terminal]==[d["name"] for d in ds] and all(d["print_observed"] for d in terminal),"R1C_TERMINAL")
                direct=[d["name"] for d in terminal if d["state"]=="diagnostic_observed"]
                blocked=[d["name"] for d in terminal if d["state"]=="blocked_observed"]
                clean={d["name"]:mp["axioms"][d["name"]] for d in terminal if d["state"]=="standard_axioms_observed"}
                need(direct==DIRECT and list(clean)==CLEAN and len(blocked)==9 and all(set(a)<=AX for a in clean.values()),"R1C_FAILURE_SCOPE")
                diagnostics={d["name"]:d["local_diagnostics"] for d in terminal if d["name"] in DIRECT}
                need(all(len(v)==1 for v in diagnostics.values()) and "Prod.ext" in diagnostics[DIRECT[0]][0]["message"] and all("Application type mismatch" in diagnostics[n][0]["message"] for n in DIRECT[1:]),"R1C_EXACT_DIAGNOSTICS")
                expected=q("inputs-before.json");pa=q("parent-audit.json")
                need(expected==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and len(expected["local"])==1012 and len(expected["external"])==121,"R1C_INPUT_STABLE")
                need(pa["declarations"]==321 and all(v["passed"] for v in pa["results"].values()),"R1C_PARENT_AUDIT")
    summary=dict(history=summaries,direct_diagnostics=diagnostics,dependent_blocks=blocked,clean_axioms=clean,source_sha256=SOURCE_SHA,obstruction=cert["obstruction"])
    save(out/"failure-replay.json",summary)
    return full,terminal,summary,expected,pa

def repair_form(original):
    pairs=[["    let T := selectedV625Horizontal a b c\n    have hn :\n        ((F.map f, H.map f) :\n          (F.obj X, H.obj X) ⟶ (F.obj Y, H.obj Y)) ≫\n          (α.app Y, β.app Y) =\n        (α.app X, β.app X) ≫ (G.map f, I.map f) :=\n      Prod.ext (α.naturality f) (β.naturality f)\n    change T.map (F.map f, H.map f) ≫ T.map (α.app Y, β.app Y) =\n      T.map (α.app X, β.app X) ≫ T.map (G.map f, I.map f)\n    exact Eq.trans (T.map_comp _ _).symm\n      (Eq.trans (congrArg (fun k => T.map k) hn) (T.map_comp _ _))","    let T := selectedV625Horizontal a b c\n    let p : (F.obj X, H.obj X) ⟶ (F.obj Y, H.obj Y) := (F.map f, H.map f)\n    let q : (F.obj Y, H.obj Y) ⟶ (G.obj Y, I.obj Y) := (α.app Y, β.app Y)\n    let r : (F.obj X, H.obj X) ⟶ (G.obj X, I.obj X) := (α.app X, β.app X)\n    let s : (G.obj X, I.obj X) ⟶ (G.obj Y, I.obj Y) := (G.map f, I.map f)\n    have hn : p ≫ q = r ≫ s := by\n      change ((F.map f ≫ α.app Y, H.map f ≫ β.app Y) :\n        (F.obj X ⟶ G.obj Y) × (H.obj X ⟶ I.obj Y)) =\n        (α.app X ≫ G.map f, β.app X ≫ I.map f)\n      exact Prod.ext (α.naturality f) (β.naturality f)\n    change T.map p ≫ T.map q = T.map r ≫ T.map s\n    have hl := T.map_comp (X := (F.obj X, H.obj X))\n      (Y := (F.obj Y, H.obj Y)) (Z := (G.obj Y, I.obj Y)) p q\n    have hr := T.map_comp (X := (F.obj X, H.obj X))\n      (Y := (G.obj X, I.obj X)) (Z := (G.obj Y, I.obj Y)) r s\n    exact Eq.trans hl.symm\n      (Eq.trans (congrArg (fun k : (F.obj X, H.obj X) ⟶\n        (G.obj Y, I.obj Y) => T.map k) hn) hr)"],["  exact (selectedV625Horizontal a b c).map_comp\n    (α.app X, β.app X) (α'.app X, β'.app X)","  exact (selectedV625Horizontal a b c).map_comp\n    (X := (F.obj X, H.obj X)) (Y := (G.obj X, I.obj X))\n    (Z := (K.obj X, L.obj X)) (α.app X, β.app X) (α'.app X, β'.app X)"],["  exact (selectedV625Horizontal a b c).map_comp\n    (α.val e, β.val e) (α'.val e, β'.val e)","  exact (selectedV625Horizontal a b c).map_comp\n    (X := (F.obj (selectedV664Project.obj e), H.obj (selectedV664Project.obj e)))\n    (Y := (G.obj (selectedV664Project.obj e), I.obj (selectedV664Project.obj e)))\n    (Z := (K.obj (selectedV664Project.obj e), L.obj (selectedV664Project.obj e)))\n    (α.val e, β.val e) (α'.val e, β'.val e)"]]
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
    head=R1C_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/Kuu/Strict.lean","formal/KUOS/Architecture/QiC60SharedEdgeStrictIncidenceLimitV6_25.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean")}
    need(repo[target]==original and digest(original.encode())==SOURCE_SHA,"R1C_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v666-r2-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r2",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["retain R1, R1B, R1C failed runs, complete archives and actual R1C terminal observations","repair only the three directly diagnosed proof bodies: explicit product-category morphism boundaries and typed map_comp arguments; preserve all theorem statements","only actual source MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked original; preserve all 21 declarations and theorem statements and all nine unaffected R1C axiom sets"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1C_BRANCH,tree_digest=R1C_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(failure),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1C_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"typed-product-boundary-naturality":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r2",intent_text="Actual full R1C MCP observed 21 declarations: three direct product-boundary errors, nine dependent blocks, nine clean axiom sets. Supply explicitly typed product morphisms and explicit X Y Z arguments to the existing horizontal bifunctor map_comp. Preserve the mathematical statements and all clean axiom sets. Evidence: "+json.dumps(failure,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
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
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==R1C_HEAD and cmd(CUR,"git","rev-parse","HEAD~2")=="e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389" and cmd(CUR,"git","rev-parse","HEAD~3")=="0d0f9e6f4bf4635896e366fcb1472821b07f22ce" and cmd(CUR,"git","rev-parse","HEAD~4")==BASE and cmd(CUR,"git","rev-parse",R1C_HEAD+"^{tree}")==R1C_TREE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(CUR,"git","rev-parse","e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389^{tree}")=="8becb4ba9e8effb71e0ac54b191c86f2def0291b" and cmd(CUR,"git","rev-parse","0d0f9e6f4bf4635896e366fcb1472821b07f22ce^{tree}")=="b7950cfdc6abdbf834e392ad7d89182d76f77a4d" and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v666_r1_sandbox.py",".github/workflows/qi-v666-r1-sandbox.yml","scripts/qi_v666_r1b_sandbox.py",".github/workflows/qi-v666-r1b-sandbox.yml","scripts/qi_v666_r1c_sandbox.py",".github/workflows/qi-v666-r1c-sandbox.yml","scripts/qi_v666_r2_codeai_sandbox.py",".github/workflows/qi-v666-r2-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        need(blob(CUR/SOURCE)=="cd78eae3b563e81a4605781b7153989843cd7cc4","UNCHANGED_LEAN_SOURCE")
        need(cmd(CUR,"git","rev-parse","HEAD~1")==R1C_HEAD,"R2_PARENT")
        p=read(T/"v665-cache-artifact.json")
        need(p["id"]==16474601037 and p["digest"]=="sha256:25afc31c00ce6fc8ba5bebd8d5f4cc3f5b0c46d513982e711e3d4f9bb5ed12ea" and p["size_in_bytes"]==940783259,"CACHE_FIXED")
        save(out/"cache-transport-observation.json",dict(prior_run=48686715261,prior_head="0d0f9e6f4bf4635896e366fcb1472821b07f22ce",publisher_run=48685768576,cache_artifact=16474601037,diagnostics_artifact=16472479553,source_unchanged=True,prior_run_terminal_claim=False,r1b_run=48686898821,r1b_head="e7c17bb778796e7dcacfb7d9cfc24e7fbf26b389",ancestry_method="fixed_sha_and_explicit_tilde_distance"))
        original=(CUR/SOURCE).read_bytes();txt=original.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"original-source.lean",original);save(out/"original-inventory.json",ds)
        full,terminal,failure,expected,pa=replay_failure(out,original,ds)
        receipt["failure_replayed"]=True
        current=parent(root,out);need(current==expected,"R1C_EXACT_INPUTS")
        need(read(out/"parent-audit.json")["results"]==pa["results"],"R1C_PARENT_AXES")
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
        receipt["preserved_r1c_axioms"]=retained
        eligible=mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw and retained==9
        save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,preserved_r1c_axioms=retained,merge_authority=False))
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
        receipt["status"]="QI_V666_R2_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V666_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V666_R2_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
