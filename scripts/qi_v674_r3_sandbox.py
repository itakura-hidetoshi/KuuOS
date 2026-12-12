"""Qi v6.74 R3: exact fixed-parent candidate evaluation, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v674_mcp_helper as h
BASE="546d6cc832838db839c3ef01889830eed5ae16c3"
TREE="068eb0b68c210a78edd7519141cbf81f4ccbbdb1"
MOD="KUOS.Architecture.QiC60StrictKuuHigherReplacementDescentV6_74"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV674."
PARENT="KUOS.Architecture.QiC60StrictKuuHigherWitnessPathCoherenceV6_73"
PNS="KUOS.Architecture.QiC60SharedEdgeV673."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="c8d5fbdeb75025ffda11e35ca47c2406066a5935"
PBLOB="c2c9082b26e4c03fecc1acb1f362b5d81fa14d5f"
PSHA="8bad7b679f179f54f14070c9c0e5bed32c9b0ab389b96ab2f925dc54587952ff"
POLE="34ab0656ee577e0c84afa9baa203fa86dbd61d177bc2498b6defdef874ba7063"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV674\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV674\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT,"Kuu.Strict","Mathlib.CategoryTheory.SingleObj"],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v673_parent as old
    p=T/"v673-independent.zip";ap=T/"v673-archive-audit.zip"
    dig="f4a2b7be793d5c8e62765b3e2291627a122f6844c9768648d1f08d132b6d569e"
    sd="ce511f28e2272de5de8a3df954906ad5b8708c35beec827b448ac3d5b6366263"
    ad="2f80e8d96d3b406dfba3b9d957d7472bacc1207d08e954f3b227bed44effa3da"
    def meta(label,rid,aid,head,size,dig):
        r=read(T/(label+"-run.json"));a=read(T/(label+"-artifact.json"))
        need(r["id"]==rid and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","RUN:"+label)
        need(a["id"]==aid and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==head and a["digest"]=="sha256:"+dig and a["size_in_bytes"]==size and not a["expired"],"META:"+label)
    meta("v673-independent",48902541964,16585192408,PHEAD,958263461,dig)
    meta("v673-r1-sandbox",48898010529,16582820308,"16a92ebbbfee67cb344295ea12b2ac8e113ce108",479127353,sd)
    meta("v673-archive-audit",48905967758,16585799785,"d6eff678adb42381a5b289b04b8b62787996322a",180048,ad)
    need(p.stat().st_size==958263461 and sha(p)==dig and ap.stat().st_size==180048 and sha(ap)==ad,"PARENT_ARCHIVES")
    def manifest(z):
        ns=z.namelist();need(len(ns)==len(set(ns)),"DUPLICATES")
        mm={}
        for n in ns:
            with z.open(n) as f: mm[n]=hashlib.file_digest(f,"sha256").hexdigest()
        return mm
    with zipfile.ZipFile(ap) as az:
        need(len(az.namelist())==len(set(az.namelist()))==20 and az.testzip() is None,"AUDIT_CRC")
        ar=json.loads(az.read("audit-receipt.json"))
        need(digest(az.read("audit-receipt.json"))=="f3d7855475d1fbeca520ac3f97d4609ca165f16d6de6307064c6d3ec32745d75" and ar["status"]=="QI_V673_R1_ARCHIVE_AUDIT_GREEN" and ar["archive_sha256"]==dig and ar["sandbox_archive_sha256"]==sd and ar["source_blob"]==PBLOB and ar["source_sha256"]==PSHA and ar["patch_replayed"] and ar["independent_crc_count"]==199 and ar["sandbox_crc_count"]==200 and not ar["merge_authority"],"PARENT_AUDIT_RECEIPT")
        im=json.loads(az.read("independent-members.json"));sm=json.loads(az.read("sandbox-members.json"))
        fixed=az.read("independent.json");save(out/"v673-parent-archive-audit.json",ar)
    pref="qi-v673/"
    with zipfile.ZipFile(p) as z:
        mm=manifest(z);need(len(mm)==199 and mm==im,"INDEPENDENT_MEMBERS")
        b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(b("independent.json")==fixed and digest(fixed)=="551f5a143c06b8d6cc12fcf2d8d4e8254ca1beafad78f495b60cedb4b54a9784","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V673_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and len(cert["independent_checks"])==8 and all(cert["independent_checks"].values()) and not cert["merge_authority"] and cert["historical_parent_failure_replayed"],"PARENT_CERT")
        runners=q("runner-binding.json");need(runners["distinct"] and runners["sandbox_runner"]==1000448629 and runners["independent_runner"]==1000448638,"PARENT_RUNNERS")
        raw=b("candidate-source.lean");ole=b("import.olean")
        ps=root/"formal"/module_path(PARENT,".lean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE and digest(b("candidate.olean"))=="6071af6397b07bf34f7e08128e511b0046dfdc3707d666ea16b1591e5fd47214","PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1019 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==7 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        need(len(cert["mcp_import"]["theorems"])==2 and all(axes[n]==v for n,v in cert["mcp_import"]["theorems"].items()),"PARENT_INDIVIDUAL")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_FULL_MCP")
        prev=q("parent-audit.json");need(prev["declarations"]==453 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=T/"v673-inner-sandbox.zip"
        with z.open("v673-r1-sandbox.zip") as src,sb.open("xb") as dst: shutil.copyfileobj(src,dst,8*1024*1024)
        need(sb.stat().st_size==479127353 and sha(sb)==sd,"PARENT_SANDBOX")
        with zipfile.ZipFile(sb) as zz:
            nn=manifest(zz);need(len(nn)==200 and nn==sm and q("sandbox-archive-audit.json")["member_sha256"]==nn,"PARENT_SANDBOX_MEMBERS")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole and zz.read(pref+"candidate.olean")==b("candidate.olean"),"PARENT_SOURCE_BYTES")
            sc=json.loads(zz.read(pref+"sandbox.json"));need(sc["status"]=="QI_V673_R1_SANDBOX_GREEN" and sc["mcp"]["axioms"]==axes and sc["input_stable"],"PARENT_SANDBOX_RECEIPT")
            need(nn["v672-independent.zip"]==sha(T/"v672-independent.zip"),"PARENT_ANCESTOR_BYTES")
            work=out/"parent-exact-patch-replay";work.mkdir()
            target=work/"formal"/module_path(PARENT,".lean")
            patch=work/"candidate.diff";write(patch,zz.read(pref+"codeai/aligned-interchange-witness-paths/candidate.diff"))
            need(sha(patch)=="f30b0a2ec1c8d7549849e1420a06d43781e86b47a74934699f9192bbdde88655","PARENT_PATCH_HASH")
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need(target.read_bytes()==raw and blob(target)==PBLOB,"PARENT_PATCH_REPLAY")
        save(out/"v673-parent-cert.json",cert)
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
    need(sum(len(x) for x in expected.values())==460,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=460,seconds=seconds,results=result))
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
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in ("lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean","formal/KUOS/Architecture/QiC60StrictKuuExplicitHorizontalWitnessV6_72.lean","formal/KUOS/Architecture/QiC60StrictKuuEvidenceCoherentTransportV6_71.lean","formal/KUOS/Architecture/QiC60StrictLocalGlobalIsomorphismV6_70.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean","formal/KUOS/Architecture/QiC60SharedEdgeNativeBicategoricalCoherenceV6_22.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60StrictHorizontalComparisonDescentV6_66.lean","formal/KUOS/Architecture/QiC60WeakIncidenceWitnessTransportV6_55W.lean","formal/Kuu/Strict.lean","formal/Kuu/Presentation.lean")}
    need(target not in repo and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_ABSENT_TARGET")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v674-r1-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r3",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["use actual native four-cell endpoints and five-cell generators in Kuu.Presentation","declare only sequential identity and composition laws","prove exact replacement and unique observer descent","derive a sequential weight observer and test the real v6.73 interchange pair remains distinct","no geometric six-cell or unrestricted higher interchange claim","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["parent independent evidence and exact source bound to this proposal","representative choice is noncanonical","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","existing source and certified parent axioms unchanged"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch="main",tree_digest=TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=["main"],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"native-five-sequential-strict-presentation":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_ADDITION",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-addition",request_revision="native-r3",intent_text="Construct the actual native five-cell sequential Kuu presentation, exact quotient, strict associativity, and universal observer descent. Prove the v6.73 aligned C60 paths remain distinct using an observer sound for the two structural relations, not defining replacement by that observer. No extra higher relation.",candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":parent-axiom-observation"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r3",edits=[dict(path=target,operation="add",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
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










def replay_r1(root,out,txt,ds,current,parent_audit):
    p=T/"v674-r1-failure.zip"
    d="33bf2b151f38977202d20fa46f995ba29e2e41e8ba9c0187c01d6c71c2897107"
    need(p.stat().st_size==1887428 and sha(p)==d,"R1_ARCHIVE_HASH")
    r=read(T/"v674-r1-failure-run.json");a=read(T/"v674-r1-failure-artifact.json")
    need(r["id"]==48911542958 and r["head_sha"]=="8ea1afe0ee6d3f9e37dbdb3c764e422c80b1b272" and r["status"]=="completed" and r["conclusion"]=="failure","R1_RUN")
    need(a["id"]==16590481288 and a["workflow_run"]["id"]==48911542958 and a["workflow_run"]["head_sha"]==r["head_sha"] and a["size_in_bytes"]==1887428 and a["digest"]=="sha256:"+d and not a["expired"],"R1_ARTIFACT")
    prefix="qi-v674/"
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==199 and z.testzip() is None,"R1_CRC")
        b=lambda n:z.read(prefix+n);q=lambda n:json.loads(b(n))
        fixed={
            "sandbox.json":"dca0f8bcee7de31e7168db474bdacf76ec43cb2177a72831075f4dc893a7a624",
            "mcp-full.json":"695576023a1c64a98d929ee119c23be152f75e201bf9daf832dbd696e46f6414",
            "candidate-source.lean":"021060af06128b406c5d9b5ecbd82bad9a7d42061543af3496b4f0683a1f8ce9",
            "source-declaration-observations.json":"7419248951c73ebf44d41b086f7ade8d21e59d7ef1d981d3533376cbc21d0b5b",
            "inventory.json":"2b121ed08a519f1dbe52d12346226e7b1aeac1e0a2a2df50b2390b741a2def4f",
            "parent-audit.json":"dbe80dc4bd70094e2a01beb8bf76990daa6bb41842f606a6c964be822685ee0f",
            "inputs-before.json":"f26e2127e847f65260949aed67524f7a5eefb9c7818c96be0e788d658fd1e011",
            "codeai/native-five-sequential-strict-presentation/candidate.diff":"2ae2fb9fd9fdc0c64614fca95c3a3c0571700b5d6af01fb541d29ff50cf630c3"}
        need(all(digest(b(n))==v for n,v in fixed.items()),"R1_FIXED_MEMBERS")
        cert=q("sandbox.json");need(cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('SOURCE_MCP')" and cert["head"]==r["head_sha"] and cert["tree"]=="ed1ba528cc9e2bf338dbdfdac36c5bc2e40d899a" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["source_blob"]=="76fb6fffc382a53cf487ff2751b24e1386397e08" and cert["source_sha256"]==fixed["candidate-source.lean"] and cert["codeai_admitted"] and not cert["mcp"]["passed"] and "direct" not in cert and not cert["merge_authority"],"R1_CERT")
        old=b("candidate-source.lean");need(old==b("authored-proposal.lean") and old==subprocess.check_output(["git","show",r["head_sha"]+":"+str(SOURCE)],cwd=CUR),"R1_SOURCE")
        oldline="  have k := congrArg (fun z => (selectedV674WeightObserver f g).map z) h\n"
        replacement="  have k := congrArg (fun z => (selectedV674WeightObserver f g).map z) h\n  change (selectedV674WeightObserver f g).map (selectedV674Step u) =\n    (selectedV674WeightObserver f g).map (selectedV674Step v) at k\n"
        need(old.decode().count(oldline)==1 and old.decode().replace(oldline,replacement)==txt,"EXACT_LOCAL_REPAIR")
        oldds=q("inventory.json");need([(x["name"],x["kind"]) for x in oldds]==[(x["name"],x["kind"]) for x in ds],"DECLARATION_RETENTION")
        need(q("inputs-before.json")==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and q("inputs-before.json")==current,"R1_INPUT_STABILITY")
        need(q("parent-audit.json")["results"]==parent_audit["results"] and parent_audit["declarations"]==460,"R1_PARENT")
        axes=cert["mcp"]["axioms"];full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,[v["name"] for v in ds])
        need(aa==axes and len(axes)==22 and not full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[],"R1_FULL_MCP")
        err=[v for v in full["items"] if v["severity"] in ("error","warning")]
        need(len(err)==1 and err[0]["severity"]=="error" and err[0]["line"]==174 and "Tactic `rewrite` failed" in err[0]["message"] and "selectedV674WeightObserver" in err[0]["message"],"R1_DIAGNOSTIC")
        forbidden={n:v for n,v in axes.items() if not set(v)<=AX}
        need(set(forbidden)=={"selectedV674Weight_sound","selectedV674InterchangeStillDistinct"} and all(set(v)-AX=={"sorryAx"} for v in forbidden.values()),"R1_AXIOM_OBSTRUCTION")
        clean={n:v for n,v in axes.items() if set(v)<=AX}
        need(len(clean)==20,"R1_CLEAN_COUNT")
        term=q("source-declaration-observations.json")
        need(len(term)==22 and {v["name"]:v["state"] for v in term if v["state"]!="standard_axioms_observed"}=={"selectedV674Weight_sound":"diagnostic_observed","selectedV674InterchangeStillDistinct":"blocked_observed"},"R1_TERMINAL")
        work=out/"r1-exact-patch-replay";work.mkdir()
        target=work/SOURCE;patch=work/"candidate.diff";write(patch,b("codeai/native-five-sequential-strict-presentation/candidate.diff"))
        subprocess.run(["git","init","-q"],cwd=work,check=True);subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True);subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need(target.read_bytes()==old and blob(target)==cert["source_blob"],"R1_PATCH_REPLAY")
        save(out/"r1-failure-replay.json",dict(archive_sha256=d,artifact=16590481288,head=r["head_sha"],crc_count=199,member_sha256={n:digest(z.read(n)) for n in ns},diagnostics=err,clean_axioms=clean,forbidden_axioms=forbidden,exact_source_repair=True,patch_replayed=True,statement_retention=True))
        save(out/"r1-failure-cert.json",cert)
        return clean

def replay_r2(root,out,txt,ds,current,parent_audit):
    p=T/"v674-r2-failure.zip"
    d="bd16442c3d7739b5029c0429e93dc0faf8780ab51fc6d551d9c2a9484d4aa000"
    need(p.stat().st_size==3652654 and sha(p)==d,"R2_ARCHIVE_HASH")
    r=read(T/"v674-r2-failure-run.json");a=read(T/"v674-r2-failure-artifact.json")
    need(r["id"]==48914229437 and r["head_sha"]=="b238f59d1ac285ccbe08500c1ca1ca4b3fa4b6a0" and r["status"]=="completed" and r["conclusion"]=="failure","R2_RUN")
    need(a["id"]==16589639110 and a["workflow_run"]["id"]==48914229437 and a["workflow_run"]["head_sha"]==r["head_sha"] and a["size_in_bytes"]==3652654 and a["digest"]=="sha256:"+d and not a["expired"],"R2_ARTIFACT")
    prefix="qi-v674/"
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==208 and z.testzip() is None,"R2_CRC")
        b=lambda n:z.read(prefix+n);q=lambda n:json.loads(b(n))
        fixed={
            "sandbox.json":"670ed0e3d874ea01f2029e43396e2cf42175b628e45196c1642e3db8995611ff",
            "direct.json":"c8ac520c00cdf6bb96a2a3dc7c848e353e3a7644fe68dfebfd461476c1913ba9",
            "direct.log":"dda26fc4f2944472901de0a9dd3902bbf179bb1538e8c523d6393f91944126ec",
            "mcp-full.json":"242da5209c2a744af86a9e6a4493f4980f0b1d06290d8895ceafbc62aa748fe3",
            "candidate-source.lean":"5bf2b7aea326a0ba972239d758c38109c82b30cd5829487a9eba746d7b1a6961",
            "source-declaration-observations.json":"5927ccc4f08c2226e854a834987a0ce4b4c21511d8018435b4779e08954093f8",
            "inventory.json":"33a89f4d002fed88dfca9741eef7b1dbaec5edd877f79f614cded3f6f90ed1c4",
            "parent-audit.json":"fa5f8466c4602a3f72165090f3f39101219f2f0d41d0821f8466027a879160da",
            "inputs-before.json":"f26e2127e847f65260949aed67524f7a5eefb9c7818c96be0e788d658fd1e011",
            "inputs-after-mcp.json":"f26e2127e847f65260949aed67524f7a5eefb9c7818c96be0e788d658fd1e011",
            "r1-failure-replay.json":"cc8820666846138f938aafbc75c48bce4d2fae45cbf31db67a8561876d688026",
            "r1-failure-cert.json":"dca0f8bcee7de31e7168db474bdacf76ec43cb2177a72831075f4dc893a7a624",
            "codeai/portfolio.json":"ebd777589afbc8e00ad55213266892e30099bd0875771da0e84c6da56acc0e7e",
            "codeai/synthesis-receipt.json":"8aa5a413dc57ebe0f1b0347f387bcaf9cbcbc530f6cda7ff9ad10306f490ea02",
            "codeai/native-five-sequential-strict-presentation/candidate.diff":"9883cb3719f6cb90559ab8ddb08571b071bc676ea0a290353b4a033797599890"}
        need(all(digest(b(n))==v for n,v in fixed.items()),"R2_FIXED_MEMBERS")
        cert=q("sandbox.json");need(cert["status"]=="HOLD" and cert["obstruction"]=="RuntimeError('DIRECT')" and cert["head"]==r["head_sha"] and cert["tree"]=="95828f84739671e3260c02f3f760816ae59c20b2" and cert["base"]==BASE and cert["base_tree"]==TREE and cert["source_blob"]=="cc99f2842065cd2be94736399e29797334aa33cf" and cert["source_sha256"]==fixed["candidate-source.lean"] and cert["codeai_admitted"] and cert["mcp"]["passed"] and cert["r1_failure_replayed"] and cert["preserved_r1_clean_axioms"]==20 and cert["r1_forbidden_axioms_cleared"] and not cert["merge_authority"],"R2_CERT")
        old=b("candidate-source.lean");need(old==b("authored-proposal.lean") and old==subprocess.check_output(["git","show",r["head_sha"]+":"+str(SOURCE)],cwd=CUR),"R2_SOURCE")
        oldline="      simp only [Functor.map_comp, selectedV674RawWeight_arrow] <;> rfl\n"
        replacement="      simp only [Functor.map_comp, selectedV674RawWeight_arrow]; rfl\n"
        need(old.decode().count(oldline)==1 and old.decode().replace(oldline,replacement)==txt,"R2_EXACT_LINTER_REPAIR")
        need(q("inventory.json")==ds,"R2_DECLARATION_RETENTION")
        need(q("inputs-before.json")==q("inputs-after-mcp.json")==current and q("after-mcp-differences.json")==[],"R2_INPUT_STABILITY")
        need(q("parent-audit.json")["results"]==parent_audit["results"] and parent_audit["declarations"]==460,"R2_PARENT")
        axes=cert["mcp"]["axioms"];full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,[v["name"] for v in ds])
        need(aa==axes and len(axes)==22 and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and not [v for v in full["items"] if v["severity"] in ("error","warning")],"R2_FULL_MCP")
        need(all(set(v)<=AX for v in axes.values()) and not cert["mcp"]["errors"],"R2_AXIOMS")
        term=q("source-declaration-observations.json");need(len(term)==22 and all(v["state"]=="standard_axioms_observed" and not v["local_diagnostics"] for v in term),"R2_TERMINAL")
        direct=q("direct.json");log=b("direct.log").decode()
        da,di=audit(log,NS,[v["name"] for v in ds])
        need(direct==cert["direct"] and direct["exit_code"]==1 and not direct["passed"] and direct["olean_sha256"] is None and direct["axioms"]==axes==da and good(di),"R2_DIRECT")
        diagnostic=[l for l in log.splitlines() if "error:" in l or "warning:" in l]
        need(len(diagnostic)==1 and diagnostic[0].endswith("153:64: error: Used `tac1 <;> tac2` where `(tac1; tac2)` would suffice") and "linter.unnecessarySeqFocus" in log,"R2_LINTER")
        need(z.read("v674-r1-failure.zip")== (T/"v674-r1-failure.zip").read_bytes(),"R1_NESTED_BYTES")
        r1_clean=replay_r1(root,out,old.decode(),ds,current,parent_audit)
        need(q("r1-failure-replay.json")==read(out/"r1-failure-replay.json") and q("r1-failure-cert.json")==read(out/"r1-failure-cert.json"),"R1_REPLAY_MATCH")
        need(all(axes[n]==v for n,v in r1_clean.items()),"R2_R1_CLEAN")
        work=out/"r2-exact-patch-replay";work.mkdir()
        target=work/SOURCE;patch=work/"candidate.diff";write(patch,b("codeai/native-five-sequential-strict-presentation/candidate.diff"))
        subprocess.run(["git","init","-q"],cwd=work,check=True);subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True);subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need(target.read_bytes()==old and blob(target)==cert["source_blob"],"R2_PATCH_REPLAY")
        save(out/"r2-failure-replay.json",dict(archive_sha256=d,artifact=16589639110,head=r["head_sha"],crc_count=208,member_sha256={n:digest(z.read(n)) for n in ns},diagnostics=diagnostic,clean_axioms=axes,exact_source_repair=True,patch_replayed=True,statement_retention=True,r1_replayed=True))
        save(out/"r2-failure-cert.json",cert)
        return r1_clean,axes

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),independent_ci=False,merge_authority=False,candidate_origin="native_codeai_bounded_authored_strategy")
    try:
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD~1")==BASE and cmd(CUR,"git","rev-parse",BASE+"^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BIND")
        allowed={str(SOURCE),"scripts/qi_v674_r3_sandbox.py",".github/workflows/qi-v674-r3-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==22 and len(th)==10,"DECLARATION_COUNT")
        write(out/"authored-proposal.lean",raw)
        current=parent(root,out);save(out/"inputs-before.json",current)
        r1_clean,r2_axes=replay_r2(root,out,txt,ds,current,read(out/"parent-audit.json"))
        receipt["r1_failure_replayed"]=True
        receipt["r2_failure_replayed"]=True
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
        need(all(mp["axioms"][n]==a for n,a in r1_clean.items()) and all(set(a)<=AX for a in mp["axioms"].values()),"R1_CLEAN_RETAINED_AND_OBSTRUCTION_CLEARED")
        need(mp["axioms"]==r2_axes,"R2_ALL_AXIOMS_RETAINED")
        receipt["preserved_r2_axioms"]=len(r2_axes)
        receipt["preserved_r1_clean_axioms"]=len(r1_clean)
        receipt["r1_forbidden_axioms_cleared"]=True
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V674_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V674_R3_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V674_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V674_R3_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
