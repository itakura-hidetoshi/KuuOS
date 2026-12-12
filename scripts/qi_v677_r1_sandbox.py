"""Qi v6.77 R1: actual quotient-arrow contextual observation transport."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v677_mcp_helper as h
import qi_v676_parent as p676
BASE="0f1bc92f4460aec84d1265eb9a298633069d36a9"
TREE="d1f9303f564da69af3b3d9681952a47230fe4779"
MOD="KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV677."
PARENT="KUOS.Architecture.QiC60StrictKuuHigherBifunctorObstructionV6_76"
PNS="KUOS.Architecture.QiC60SharedEdgeV676."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="d1ad03ffef980b16b53a4b069935fa00056e2952"
PBLOB="972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
PSHA="62efe56a05825fd33914d7f2c57be058ee58f993fb204fcc4b077bffd0789a2d"
POLE="170a3a646605cec8573a9c63faa533577c229e0117854a439dc98ac59cf921b3"
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV677\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV677\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT],"INVENTORY")
    return ds


def parent(root,out):
    archive=T/"v676-independent.zip"
    dg="8b2cd53f22cff364539d888ae588be5700cb6ab948fd4513fe03b1505e99884f"
    rm=read(T/"v676-independent-run.json");am=read(T/"v676-independent-artifact.json")
    need(rm["id"]==48962531673 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16612471927 and am["workflow_run"]["id"]==48962531673 and am["workflow_run"]["head_sha"]==PHEAD and am["size_in_bytes"]==166219457 and am["digest"]=="sha256:"+dg and not am["expired"],"PARENT_ART")
    need(archive.stat().st_size==166219457 and sha(archive)==dg,"PARENT_BYTES")
    pref="qi-v676/"
    with zipfile.ZipFile(archive) as z:
        nn=z.namelist();need(len(nn)==len(set(nn))==306 and z.testzip() is None,"PARENT_CRC")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(cert["status"]=="QI_V676_R6_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==48962531673 and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and not cert["merge_authority"],"PARENT_CERT")
        need(len(cert["independent_checks"])==10 and all(cert["independent_checks"].values()),"PARENT_CHECKS")
        rr=q("runner-binding.json");need(rr["distinct"] and rr["sandbox_runner"]==1000449169 and rr["independent_runner"]==1000449174,"PARENT_RUNNERS")
        raw=b("candidate-source.lean");ole=b("import.olean")
        ps=root/"formal"/module_path(PARENT,".lean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==21 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()),"PARENT_AXES")
        need(len(cert["mcp"]["theorems"])==16 and all(axes[n]==v for n,v in cert["mcp"]["theorems"].items()),"PARENT_INDIVIDUAL")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_FULL_MCP")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1022 and len(want["external"])==121,"PARENT_INPUTS")
        pa=q("parent-audit.json");need(pa["declarations"]==519 and all(v["passed"] for v in pa["results"].values()),"PARENT_ANCESTRY")
        nested=z.read("v676-r6-sandbox.zip")
        need(digest(nested)=="e7b1b07ba215152654f9641cf92f541a9a560347a06ba78a0b767e0711e9876b","PARENT_SANDBOX_HASH")
        with zipfile.ZipFile(io.BytesIO(nested)) as zz:
            need(len(zz.namelist())==len(set(zz.namelist()))==311 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole and zz.read(pref+"candidate.olean")==b("candidate.olean"),"PARENT_SANDBOX_BYTES")
            patchraw=zz.read(pref+"codeai/native-five-bifunctor-and-obstruction/candidate.diff")
            need(digest(patchraw)=="cc12afcd0f710d07a1ca925add94f3bf4d4b2c30fb1e8f6db336ce7e1ca0289a","PARENT_PATCH")
            work=out/"parent-patch-replay";work.mkdir()
            patch=work/"candidate.diff";write(patch,patchraw)
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need((work/"formal"/module_path(PARENT,".lean")).read_bytes()==raw,"PARENT_PATCH_REPLAY")
            sc=json.loads(zz.read(pref+"sandbox.json"))
            need(cert["historical_replays"]=={str(i):True for i in range(1,6)},"PARENT_REPLAY_RECEIPT")
            files={1:"v676-failure-replay/r1-failure-replay.json",2:"v676-r2-failure-replay/r2-failure-replay.json",3:"v676-r3-failure-replay/r3-failure-replay.json",4:"v676-r4-failure-replay/r4-failure-replay.json",5:"v676-r5-failure-replay/r5-failure-replay.json"}
            hist={}
            for i,p in files.items():
                replay=q(p)
                need(replay==json.loads(zz.read(pref+p))==sc[f"r{i}_failure_replay"],"HISTORICAL_REPLAY:"+str(i))
                arc=T/f"v676-r{i}-failure.zip"
                ar=read(T/f"v676-r{i}-failure-artifact.json")
                runmeta=read(T/f"v676-r{i}-failure-run.json")
                need(sha(arc)==replay["archive_sha256"] and ar["digest"]=="sha256:"+replay["archive_sha256"] and ar["size_in_bytes"]==arc.stat().st_size and ar["workflow_run"]["id"]==runmeta["id"] and runmeta["conclusion"]=="failure","FAILURE_ARCHIVE:"+str(i))
                with zipfile.ZipFile(arc) as fz:
                    need(len(fz.namelist())==len(set(fz.namelist())) and fz.testzip() is None,"FAILURE_CRC:"+str(i))
                    fc=json.loads(fz.read(pref+"sandbox.json"))
                    need(fc["head"]==replay["old_head"] and fc["status"]=="HOLD" and fc["run"]==runmeta["id"],"FAILURE_BINDING:"+str(i))
                    clean=replay.get("clean_axioms",{})
                    need(all(axes[n]==v for n,v in clean.items()),"FAILURE_CLEAN_AXIOMS:"+str(i))
                    hist[str(i)]=dict(sha256=sha(arc),crc_count=len(fz.namelist()),replay=replay,old_status=fc["status"])
            need([len(hist[str(i)]["replay"].get("clean_axioms",{})) for i in range(1,6)]==[4,0,5,21,21],"FAILURE_PROGRESSION")
            need(hist["2"]["replay"]["old_obstruction_reproduced"] and hist["2"]["replay"]["actual"]==hist["2"]["replay"]["corrected_expected"],"HISTORICAL_HASH_OBSTRUCTION")
            save(out/"v676-failure-archive-audit.json",hist)
        save(out/"v676-parent-cert.json",cert)
        save(out/"parent-archive-audit.json",dict(archive_sha256=dg,crc_count=306,nested_crc_count=311,patch_replayed=True,member_sha256={n:digest(z.read(n)) for n in nn}))
    inherited=out/"ancestor-recovery";inherited.mkdir()
    p676.CUR=CUR
    current=p676.parent(root,inherited)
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
    need(sum(len(x["axioms"]) for x in results.values())==540,"PARENT_COUNT")
    save(out/"parent-audit.json",dict(declarations=540,seconds=seconds,results=results))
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
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in ("lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean","formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean","formal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean","formal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean","formal/KUOS/Architecture/QiC60StrictLocalGlobalIsomorphismV6_70.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeBicategoricalCoherenceV6_22.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60WeakIncidenceWitnessTransportV6_55W.lean","formal/Kuu/Strict.lean","formal/Kuu/Presentation.lean")}
    need(target not in repo and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_ABSENT_TARGET")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v677-r1-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r1",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["use actual native four-cell endpoints and five-cell generators in Kuu.Presentation","use the already certified context-closed quotient without enlarging relations","extend descended weight to all quotient arrows and prove transport under the four existing contexts","prove additive weight for the actual product functor and preservation of observer-separated pairs","no geometric six-cell or unrestricted higher coherence","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["parent independent evidence and exact source bound to this proposal","representative choice is noncanonical","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","existing source and certified parent axioms unchanged"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch="main",tree_digest=TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=["main"],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"native-five-contextual-obstruction-transport":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_ADDITION",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-addition",request_revision="native-r1",intent_text="Extend the v6.76 descended observer to all quotient arrows, prove four context invariances, product additivity and observer-qualified separation. No new relations or general faithfulness.",candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":parent-axiom-observation"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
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
        allowed={str(SOURCE),"scripts/qi_v677_r1_sandbox.py",".github/workflows/qi-v677-r1-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==12 and len(th)==11,"DECLARATION_COUNT")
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
        need(all(set(a)<=AX for a in mp["axioms"].values()),"STANDARD_AXIOMS")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V677_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V677_R1_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V677_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V677_R1_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
