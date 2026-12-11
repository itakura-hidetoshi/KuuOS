"""Qi v6.71 R1: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v672_mcp_helper as h
BASE="08b4c5571683797f03dce1097bb90db64507bb57"
TREE="49e5056a1262630660a8c390c2bdc53a88081dca"
MOD="KUOS.Architecture.QiC60StrictKuuExplicitHorizontalWitnessV6_72"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV672."
PARENT="KUOS.Architecture.QiC60StrictKuuEvidenceCoherentTransportV6_71"
PNS="KUOS.Architecture.QiC60SharedEdgeV671."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="74e3cf82dd171fef0b067c6eb8a51e98974416c2"
PBLOB="b104b00e1521fdf935327125eb56c17bfe3dd990"
PSHA="9eace8eda4f19610bdc8133931432180b3be58264dfc9747976f55c3733522d3"
POLE="92790e35bb2d7c89f60dc4ac60aaed62b7ed53a172a96aeb42ad100a7204edd5"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV672\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV672\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v671_parent as old
    p=T/"v671-independent.zip"
    dig="42a8d8b06936cdfc09ec1c59abc3cc3ad8d2dc4c5cdf06390456d2b9a6472469"
    sd="95a08088eac7838af6f4250f3e7e550110f32431e727a2274bc7b2c07a1822d9"
    fd="658313a7e7ede65ab5e0fa98ded0e132520e1dcf162ea459a6bbfccd4822733d"
    need(p.stat().st_size==81355044 and sha(p)==dig,"PARENT_ARCHIVE")
    def meta(label,rid,aid,head,size,dig,status):
        r=read(T/(label+"-run.json")); a=read(T/(label+"-artifact.json"))
        need(r["id"]==rid and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]==status,"RUN:"+label)
        need(a["id"]==aid and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==head and a["digest"]=="sha256:"+dig and a["size_in_bytes"]==size and not a["expired"],"META:"+label)
    meta("v671-independent",48801679161,16534665668,PHEAD,81355044,dig,"success")
    meta("v671-r2-sandbox",48797761715,16530406247,"8822024393b74acfa855876aed759faefc823c76",79613259,sd,"success")
    meta("v671-r1",48785405182,16523816820,"c8f351a3b9015d05620d701b3cba2b8b4f445a5d",77862227,fd,"failure")
    pref="qi-v671/"
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==181 and z.testzip() is None,"PARENT_CRC")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(digest(b("independent.json"))=="9cdf42ebd70bf9a5fb92f0eb5e1024eacc75cfc25ddbc81a386d9a594a1a36fd","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V671_R2_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and len(cert["independent_checks"])==8 and all(cert["independent_checks"].values()) and not cert["merge_authority"] and cert["failure_replayed"] and cert["r1_forbidden_axioms_cleared"] and cert["preserved_r1_axioms"]==28,"PARENT_CERT")
        runners=q("runner-binding.json")
        need(runners["distinct"] and runners["sandbox_runner"]==1000448349 and runners["independent_runner"]==1000448356 and runners["sandbox_runner"]!=runners["independent_runner"],"PARENT_RUNNERS")
        raw=b("candidate-source.lean");ole=b("import.olean")
        ps=root/"formal"/module_path(PARENT,".lean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE and digest(b("candidate.olean"))=="acf580d45c567fc5609be6b3aea0abba191ab2c1c187204ce42b79f145f2f7d8","PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1017 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==29 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        need(len(cert["mcp_import"]["theorems"])==14 and all(axes[n]==v for n,v in cert["mcp_import"]["theorems"].items()),"PARENT_INDIVIDUAL")
        prev=q("parent-audit.json");need(prev["declarations"]==415 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v671-r2-sandbox.zip");need(len(sb)==79613259 and digest(sb)==sd,"PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==183 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole and zz.read(pref+"candidate.olean")==b("candidate.olean"),"PARENT_SOURCE_BYTES")
            sc=json.loads(zz.read(pref+"sandbox.json"));need(sc["status"]=="QI_V671_R2_SANDBOX_GREEN" and sc["mcp"]["axioms"]==axes and sc["input_stable"],"PARENT_SANDBOX_RECEIPT")
            failure=zz.read("v671-r1.zip");record=json.loads(zz.read(pref+"r1-failure-replay.json"))
            need(len(failure)==77862227 and digest(failure)==fd and record==q("r1-failure-replay.json"),"FAILURE_BYTES")
            with zipfile.ZipFile(io.BytesIO(failure)) as fz:
                fn=fz.namelist();need(len(fn)==len(set(fn))==146 and fz.testzip() is None and record["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"FAILURE_CRC")
                need(len(record["clean_axioms"])==28 and all(axes[n]==v for n,v in record["clean_axioms"].items()) and set(record["forbidden_axioms"])=={"selectedV671Unique_iff"} and set(axes["selectedV671Unique_iff"])<=AX,"FAILURE_AXES")
                need(fz.read("v670-independent.zip")== (T/"v670-independent.zip").read_bytes(),"PARENT_ANCESTOR_BYTES")
            work=out/"parent-exact-patch-replay";work.mkdir()
            target=work/"formal"/module_path(PARENT,".lean")
            write(target,zz.read(pref+"original-source.lean"))
            patch=work/"candidate.diff";write(patch,zz.read(pref+"codeai/explicit-typed-iff-composition/candidate.diff"))
            need(sha(patch)=="3c3987a8b3e45aef1eaae56482a5ac0bef1ca125ab055bf615d442d146a2d290","PARENT_PATCH_HASH")
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need(target.read_bytes()==raw and blob(target)==PBLOB,"PARENT_PATCH_REPLAY")
        save(out/"v671-parent-cert.json",cert)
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
        write(dest,ole);need(sha(dest)==POLE,"PARENT_RESTORE");restored=True
    current,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta) and all(v["olean"] is not None for v in current["local"].values()),"PARENT_RECOVERY")
    save(out/"canonical-versus-historical-inputs.json",delta)
    save(out/"dependency-recovery.json",dict(parent_restored=restored,overwrites=0))
    expected=dict((k,v["axioms"]) for k,v in prev["results"].items());expected[PNS]=axes
    need(sum(len(x) for x in expected.values())==444,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=444,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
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
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in ("lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean","formal/KUOS/Architecture/QiC60StrictLocalGlobalIsomorphismV6_70.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeBicategoricalCoherenceV6_22.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60WeakIncidenceWitnessTransportV6_55W.lean","formal/Kuu/Strict.lean")}
    need(target not in repo and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_ABSENT_TARGET")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v672-r1-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r1",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["construct horizontal generator representatives from the actual input steps at every physical generator and flag","construct type-valued horizontal naturality squares using two middle-four witnesses and actual input pre/post/vcomp witnesses","prove descent agrees with existing v6.71 horizontal descent","construct middle-four five-cell between raw component composites and prove descended interchange","do not claim equality of naturality five-cell terms or geometric fillers","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["parent independent evidence and exact source bound to this proposal","representative choice is noncanonical","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","existing source and certified parent axioms unchanged"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch="main",tree_digest=TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=["main"],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"explicit-horizontal-input-witness":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_ADDITION",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-addition",request_revision="native-r1",intent_text="Explicit horizontal generator and square composition in strict Kuu using original NativeV621Four, NativeV621Five, physical SharedSite generators and all 360 flags. Whisker the actual input five-cell squares, connect with the existing middle-four witnesses, preserve descent, and construct the raw component interchange witness. No representative reselection or equality of five-cell terms.",candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":parent-axiom-observation"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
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
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==candidate,"EXACT_ADDITION");inventory(raw.decode(),root);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]










def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v672_r1_sandbox.py",".github/workflows/qi-v672-r1-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==9 and len(th)==5,"DECLARATION_COUNT")
        write(out/"authored-proposal.lean",raw)
        current=parent(root,out);save(out/"inputs-before.json",current)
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
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V672_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V672_R1_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V672_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V672_R1_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
