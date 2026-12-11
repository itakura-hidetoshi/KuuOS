"""Qi v6.70 R2: exact R1 failure replay and native CodeAI typed eta repair, not independent authority."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from dataclasses import asdict
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
sys.path.insert(0,str(T/"qi-v664-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
import qi_v670_mcp_helper as h
BASE="454c9e92a1b80ee5d7326c056e654611e8daf8f7"
TREE="c2526cc954dcc262c6dd7128f98b9efff5fd9e0c"
MOD="KUOS.Architecture.QiC60StrictLocalGlobalIsomorphismV6_70"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV670."
PARENT="KUOS.Architecture.QiC60StrictLocalBicategoryDescentV6_69"
PNS="KUOS.Architecture.QiC60SharedEdgeV669."
h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
PHEAD="6cf3e3e51c09e6a5b4f958a8448dac5e8c582411"
PBLOB="a3c9542e4e5065e8842a2bd2bfec7c1b787119a1"
PSHA="23e452f08ec596b418a303d12081359eac00082a91f0bcf2ab3a0ba7018af94d"
POLE="e149592cba2d1863e3a8544f38f2f5c6034b5dff9592ed0e76d73b55f200bac3"
ARCHIVES=[
 ("v663-independent.zip",203475117,"2a2ffe9377927dbef070dd3fd6afa2bdfd1213d8240f8768de04c8b72f68f2df"),
 ("v656n-parent.zip",227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3"),
 ("v655h-parent.zip",146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2")]
def inventory(txt,root):
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV670\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names)) and names==re.findall(r"(?m)^#print axioms ([sS]electedV670\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT,"KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37"],"INVENTORY")
    return ds
def parent(root,out):
    import qi_v669_parent as old
    p=T/"v669-independent.zip"
    dig="5c49fba49a5ed69d7baa0caab879d12821b09b3d804177fc2ed7ed73c1f1ec0c"
    need(p.stat().st_size==72460911 and sha(p)==dig,"PARENT_ARCHIVE")
    rm=read(T/"v669-independent-run.json");am=read(T/"v669-independent-artifact.json")
    need(rm["id"]==48763876059 and rm["head_sha"]==PHEAD and rm["status"]=="completed" and rm["conclusion"]=="success","PARENT_RUN")
    need(am["id"]==16512372642 and am["workflow_run"]["id"]==48763876059 and am["workflow_run"]["head_sha"]==PHEAD and am["digest"]=="sha256:"+dig and am["size_in_bytes"]==72460911 and not am["expired"],"PARENT_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==144 and z.testzip() is None,"PARENT_CRC")
        pref="qi-v669/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        cert=q("independent.json")
        need(digest(b("independent.json"))=="c96ab5910f33358f242158adb8b10b72ea16743eb0728fd85c472bc9601f0d40","PARENT_CERT_HASH")
        need(cert["status"]=="QI_V669_R3_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["independent_ci"] and cert["input_stable"] and all(cert["independent_checks"].values()) and not cert["merge_authority"] and cert["failure_replayed"] and cert["r2_failure_replayed"] and cert["preserved_r1_axioms"]==cert["preserved_r2_axioms"]==16,"PARENT_CERT")
        ps=root/"formal"/module_path(PARENT,".lean")
        raw=b("candidate-source.lean");ole=b("import.olean")
        need(ps.read_bytes()==raw and blob(ps)==PBLOB and digest(raw)==PSHA and digest(ole)==POLE,"PARENT_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1015 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"];need(len(axes)==16 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(a)<=AX for a in axes.values()),"PARENT_AXES")
        prev=q("parent-audit.json");need(prev["declarations"]==387 and all(v["passed"] for v in prev["results"].values()),"ANCESTRAL_AXES")
        sb=z.read("v669-r3-sandbox.zip")
        need(digest(sb)=="f3003121d9d6bbc87d62e638083bb5b0e16caa12db950405fad67e43d6f18f7d" and sb==(T/"v669-r3-sandbox.zip").read_bytes(),"PARENT_SANDBOX")
        with zipfile.ZipFile(io.BytesIO(sb)) as zz:
            nn=zz.namelist();need(len(nn)==len(set(nn))==149 and zz.testzip() is None,"PARENT_SANDBOX_CRC")
            need(q("sandbox-archive-audit.json")["member_sha256"]=={n:digest(zz.read(n)) for n in nn},"PARENT_SANDBOX_MEMBERS")
            need(zz.read(pref+"candidate-source.lean")==raw and zz.read(pref+"import.olean")==ole,"PARENT_SOURCE_BYTES")
            for i,count,expected_digest in ((1,111,"0c70a3a6c7c363b0ded8518bddec7ac21213c85cb20b184cdb77b1a721ab8883"),(2,119,"12f202ffef62e745eb5b6141351acd6da8361b9c5189685961cbe862dec3198c")):
                name=f"v669-r{i}.zip";failure=zz.read(name);record=json.loads(zz.read(pref+f"r{i}-failure-replay.json"))
                need(digest(failure)==expected_digest and failure==(T/name).read_bytes(),"FAILURE_BYTES:"+name)
                with zipfile.ZipFile(io.BytesIO(failure)) as fz:
                    fn=fz.namelist();need(len(fn)==len(set(fn))==count and fz.testzip() is None and record["member_sha256"]=={n:digest(fz.read(n)) for n in fn},"FAILURE_CRC:"+name)
                    need(record["clean_axioms"]==axes,"FAILURE_AXES:"+name)
            need(zz.read("v668-independent.zip")== (T/"v668-independent.zip").read_bytes(),"PARENT_ANCESTOR_BYTES")
            work=out/"parent-exact-patch-replay";work.mkdir()
            target=work/"formal"/module_path(PARENT,".lean")
            write(target,zz.read(pref+"original-source.lean"))
            patch=work/"candidate.diff"
            write(patch,zz.read(pref+"codeai/retain-r2-simp-repair-and-use-sequential-tactics/candidate.diff"))
            need(sha(patch)=="426816dbc449c7359998863a9d5eba0430691ca5c0d02d8713fe716f0c297658","PARENT_PATCH_HASH")
            subprocess.run(["git","init","-q"],cwd=work,check=True)
            subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
            subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
            need(target.read_bytes()==raw and blob(target)==PBLOB,"PARENT_PATCH_REPLAY")
        save(out/"v669-parent-cert.json",cert)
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
    need(sum(len(x) for x in expected.values())==403,"PARENT_COUNT")
    pf=out/"parent-all.lean"
    pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+ns+n+"\n" for ns,aa in expected.items() for n in aa))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for ns,aa in expected.items():
        obs,issues=audit(log,ns,list(aa));result[ns]=dict(passed=rc==0 and obs==aa and good(issues),axioms=obs,issues=issues)
    save(out/"parent-audit.json",dict(declarations=403,seconds=seconds,results=result))
    need(not h.BAD.search(log) and all(v["passed"] for v in result.values()),"PARENT_AXES_REOBSERVATION")
    return current

R1_HEAD="92ee9f5c86302a01f8e5a063c267c05165c94ff0"
R1_TREE="80206912ba2d01789ecf346c9354670f708896e9"
R1_BRANCH="validation/qi-v670-r1-strict-local-global-isomorphism-20261211"
R1_SOURCE_SHA="e40795cdce014a4329ec2c17d7e5a0cb1ede99b9331c9bee11327da8c2dfe765"
R1_SOURCE_BLOB="7d2b79fd38276219b356f68d54dd0875a3d51f06"
R1_ARCHIVE_SHA="34d201a7cd17c246dbf0213049507f2a55b63283c3883255f399d49b49210c13"
R1_SIZE=73563859
R2_SOURCE_SHA="f85d4cb90dd5855317958c48a58a0a36b258184ba6071a638a042569e19aaaf9"
R2_SOURCE_BLOB="90228708170ca351e347b0f84bf4bc82aac04055"
R1_PATCH_SHA="c6acc1cba50c935b83b1e01203d70b7385b606904eb1a7ff0b86f3aad205e4e4"
R1_LABEL="exact-read-lift-strict-pseudofunctor-inverses"
R1_MEMBER_HASHES={
 "sandbox.json":"9d35b741b634917aee0688e34f53c14f068201378df72923514151861f28d739",
 "mcp-full.json":"f2faa7b892c7433635b064e15b81659438192f16f9769a242f891d560c33b628",
 "mcp-source.json":"c43d1982682321e3dfceaed17e7db0c4a0c1d03acfa41c8ad536e178b47f004b",
 "source-declaration-observations.json":"b7c391d111bf73a5fd724860e5ac1fc7f25efff8e25bd7434a611719e151121d",
 "inputs-before.json":"340a3a0042863da9e097256817fdeda29f7ff7c5819ae2d1670aa40bf8c78714",
 "parent-audit.json":"2ff3ac3d65b2efe834ca9a29f56402619c9122feb6bac8fb7d88b95570918aed",
 "candidate-source.lean":R1_SOURCE_SHA,
 "inventory.json":"4539edac3a0512c2876768287c7db9219101728b1df3daf28bf9364761c73453",
 "codeai/portfolio.json":"62d0872c6628b2eccba0bc28cd670e2b4aa17d8079f86251522babd7149940ed",
 "codeai/synthesis-receipt.json":"8ef828d785bb90f18637dd2bea08b2ce056242b0c53e510b27e897efe02cf9f1",
 "codeai/"+R1_LABEL+"/candidate.diff":R1_PATCH_SHA,
 "v669-parent-cert.json":"c96ab5910f33358f242158adb8b10b72ea16743eb0728fd85c472bc9601f0d40",
 "authored-proposal.lean":R1_SOURCE_SHA,
 "inputs-after-mcp.json":"340a3a0042863da9e097256817fdeda29f7ff7c5819ae2d1670aa40bf8c78714",
 "after-mcp-differences.json":"37517e5f3dc66819f61f5a7bb8ace1921282415f10551d2defa5c3eb0985b570"}
R1_DIAGNOSTICS=[
 (59,57,"unexpected token 'set_option'; expected 'lemma'"),
 (138,5,"Invalid target:\n  f\nhas type\n  X ⟶ Y\nbut is expected to have type\n  ?x ⟶ ?y")]
R1_FORBIDDEN=["selectedV670Lift_comp_read","selectedV670Isomorphism"]

def replay_r1(root,out,raw,ds):
    p=T/"v670-r1.zip"
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_ARCHIVE_SHA,"R1_ARCHIVE")
    rm=read(T/"v670-r1-run.json");am=read(T/"v670-r1-artifact.json")
    need(rm["id"]==48772551737 and rm["head_sha"]==R1_HEAD and rm["status"]=="completed" and rm["conclusion"]=="failure","R1_RUN")
    need(am["id"]==16517667450 and am["workflow_run"]["id"]==48772551737 and am["workflow_run"]["head_sha"]==R1_HEAD and am["digest"]=="sha256:"+R1_ARCHIVE_SHA and am["size_in_bytes"]==R1_SIZE and not am["expired"],"R1_META")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==128 and z.testzip() is None,"R1_CRC")
        pref="qi-v670/";b=lambda n:z.read(pref+n);q=lambda n:json.loads(b(n))
        need(all(digest(b(n))==v for n,v in R1_MEMBER_HASHES.items()),"R1_FIXED_MEMBERS")
        need(b("candidate-source.lean")==raw==b("authored-proposal.lean") and digest(raw)==R1_SOURCE_SHA and blob(CUR/SOURCE)==R1_SOURCE_BLOB and q("inventory.json")==ds,"R1_SOURCE")
        c=q("sandbox.json");mp=q("mcp-source.json");names=[d["name"] for d in ds]
        need(c["head"]==R1_HEAD and c["tree"]==R1_TREE and c["base"]==BASE and c["base_tree"]==TREE and c["run"]==48772551737 and c["status"]=="HOLD" and c["obstruction"]=="RuntimeError('SOURCE_MCP')" and c["codeai_admitted"] and not c["merge_authority"] and not c["independent_ci"] and "direct" not in c and "lake" not in c,"R1_TERMINAL")
        full=q("mcp-full.json");d=structured(full);observations=q("source-declaration-observations.json")
        need(c["mcp"]==mp and not mp["passed"] and mp["errors"]==[["full","MCP_DIAGNOSTICS_OR_AXIOMS"]] and mp["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]),"R1_MCP")
        need(not d["success"] and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"],"R1_RAW_MCP")
        diag=[(x["line"],x["column"],x["message"]) for x in d["items"] if x["severity"] in ("error","warning")]
        need(diag==R1_DIAGNOSTICS and all(x["severity"]=="error" for x in d["items"] if x["severity"] in ("error","warning")),"R1_DIAGNOSTICS")
        aa,issues=audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(aa==mp["axioms"] and set(aa)==set(names) and not issues["missing"] and not issues["extra"] and not issues["duplicate"] and set(issues["forbidden"])==set(R1_FORBIDDEN) and all(set(aa[n])-AX=={"sorryAx"} for n in R1_FORBIDDEN),"R1_AXIOMS")
        clean={n:v for n,v in aa.items() if set(v)<=AX};need(len(clean)==10,"R1_CLEAN_COUNT")
        state={x["name"]:x["state"] for x in observations}
        need([x["name"] for x in observations]==names and all(x["print_observed"] for x in observations) and state["selectedV670Lift_underlying"]==state["selectedV670Lift_comp_read"]=="diagnostic_observed" and state["selectedV670Isomorphism"]=="blocked_observed" and sum(v=="standard_axioms_observed" for v in state.values())==9,"R1_OBSERVATION_SCOPE")
        prior=q("inputs-before.json");pa=q("parent-audit.json")
        need(prior==q("inputs-after-mcp.json") and q("after-mcp-differences.json")==[] and len(prior["local"])==1016 and len(prior["external"])==121,"R1_INPUTS")
        need(pa["declarations"]==403 and all(x["passed"] for x in pa["results"].values()),"R1_PARENT")
        parent=z.read("v669-independent.zip")
        need(parent==(T/"v669-independent.zip").read_bytes() and digest(parent)=="5c49fba49a5ed69d7baa0caab879d12821b09b3d804177fc2ed7ed73c1f1ec0c","R1_PARENT_ARCHIVE")
        with zipfile.ZipFile(io.BytesIO(parent)) as pz:
            need(len(pz.namelist())==144 and pz.testzip() is None and pz.read("qi-v669/independent.json")==b("v669-parent-cert.json"),"R1_PARENT_CERT")
        port=q("codeai/portfolio.json");sr=q("codeai/synthesis-receipt.json")
        need(port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["proposal_id"]==R1_LABEL and port["candidates"][0]["source_sha256"]==R1_SOURCE_SHA and port["candidates"][0]["source_blob"]==R1_SOURCE_BLOB and port["candidates"][0]["diff_sha256"]==R1_PATCH_SHA and not port["merge_authority"] and not sr["merge_authority_granted"] and not sr["verification_authority_granted"],"R1_CODEAI")
        work=out/"r1-exact-patch-replay";work.mkdir();patch=work/"candidate.diff"
        write(patch,b("codeai/"+R1_LABEL+"/candidate.diff"))
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(patch)],cwd=work,check=True)
        subprocess.run(["git","apply",str(patch)],cwd=work,check=True)
        need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==R1_SOURCE_BLOB,"R1_EXACT_PATCH_REPLAY")
        report=dict(status="R1_EXACT_SOURCE_MCP_FAILURE_OBSERVED",source_sha256=R1_SOURCE_SHA,archive_sha256=R1_ARCHIVE_SHA,diagnostics=diag,clean_axioms=clean,forbidden_axioms=issues["forbidden"],states=state,crc_count=len(ns),parent_count=403,member_sha256={n:digest(z.read(n)) for n in ns},patch_replayed=True,merge_authority=False)
        save(out/"r1-failure-replay.json",report);save(out/"r1-mcp-full.json",full);save(out/"r1-source-observations.json",observations)
        return full,observations,report,prior,pa

def repair_form(original):
    lines=original.splitlines(keepends=True)
    need(len(lines)==177 and digest(original.encode())==R1_SOURCE_SHA,"R1_SOURCE_LINES")
    need(lines[57:60]==["/-- The inverse core retains exactly the actual local composition,\n","identity, whiskers and native coherence isomorphisms. -/\n","set_option backward.isDefEq.respectTransparency false in\n"],"R1_DOC_BOUNDARY")
    lines[57:60]=[lines[59],lines[57],lines[58]]
    need(lines[137]=="    cases f\n" and lines[138]=="    rfl\n","R1_TYPED_ETA_BOUNDARY")
    lines[137]="    change HEq (⟨f.receiver⟩ : SelectedV668LocalReceiver X.index Y.index) f\n"
    result="".join(lines)
    need(len(result.splitlines())==177 and digest(result.encode())==R2_SOURCE_SHA,"EXACT_REPAIR")
    return result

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


def admit_repair(out, original, candidate, root, full, terminal, failure, parent_audit, parent_inputs):
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    out.mkdir()
    head=R1_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60StrictLocalBicategoryDescentV6_69.lean","formal/KUOS/Architecture/QiC60StrictReceiverBicategoryDescentV6_68.lean","formal/KUOS/Architecture/QiC60StrictComparisonDescentV6_65.lean","formal/KUOS/Architecture/QiC60SharedEdgeStrictInverseV6_37.lean","formal/KUOS/Architecture/QiC60SharedEdgeStrictPseudofunctorIncidenceV6_27.lean")}
    need(repo[target]==original and digest(original.encode())==R1_SOURCE_SHA and not (root/SOURCE).exists() and digest(repo[str(Path("formal")/module_path(PARENT,".lean"))].encode())==PSHA,"EXACT_PARENT_AND_R1_SOURCE")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v670-r2-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r2",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["replay exact R1 actual MCP diagnostics and fixed artifact","move the local set_option before its doc comment and replace the failed cases f with explicitly typed structure eta","preserve all twelve declarations, both inverse laws and the ten previously standard axiom sets","retain warningAsError and linters; no weakening, no strictification","only fresh source MCP GREEN permits direct Lean and Lake"],assumptions=["R1 observed two exact errors, two declarations carrying sorryAx, ten standard axiom sets","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","parent 403 axiom sets unchanged","native associators and incompatibility obstruction retained"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R1_BRANCH,tree_digest=R1_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(failure),canonical_digest(parent_audit),canonical_digest(parent_inputs),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R1_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"doc-order-and-typed-structure-eta":candidate}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r2",intent_text="Replay the actual R1 source MCP diagnostics. Move only the diagnosed doc comment boundary and replace cases f with a typed HEq of the receiver constructor and f, then rfl. Preserve every declaration and theorem statement, both inverse laws and validators. Evidence: "+json.dumps(failure["diagnostics"],ensure_ascii=False),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":r1-source-mcp-diagnostics"],test_plan_ids=["exact-diff","statement-and-declaration-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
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
        allowed={"scripts/qi_v670_r2_codeai_sandbox.py",".github/workflows/qi-v670-r2-sandbox.yml"}
        need(set(cmd(CUR,"git","diff","--name-status",R1_HEAD,head).splitlines())=={"A\t"+x for x in allowed},"ADDITIVE_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt,root)
        names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==12 and len(th)==6,"DECLARATION_COUNT")
        write(out/"original-source.lean",raw)
        full,terminal,failure,prior,pa=replay_r1(root,out,raw,ds)
        receipt["failure_replayed"]=True
        current=parent(root,out);save(out/"inputs-before.json",current)
        need(current==prior and read(out/"parent-audit.json")["results"]==pa["results"],"R1_EXACT_INPUT_AND_PARENT")
        candidate=repair_form(txt)
        portfolio=admit_repair(out/"codeai",txt,candidate,root,full,terminal,failure,pa,current)
        need(len(portfolio)==1,"CODEAI_PORTFOLIO")
        label,materialized=portfolio[0]
        need(materialized.decode()==candidate and digest(materialized)==R2_SOURCE_SHA,"EXACT_REPAIR")
        raw=materialized;txt=raw.decode()
        need(inventory(txt,root)==ds,"DECLARATION_RETENTION")
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
        need(blob(out/"candidate-source.lean")==R2_SOURCE_BLOB,"EXACT_REPAIRED_BLOB")
        receipt.update(source_blob=R2_SOURCE_BLOB,source_sha256=digest(raw),declarations=len(ds),theorems=len(th),codeai_admitted=True,codeai_provider="bounded_authored_strategy_not_live_model",selected_candidate=label,original_source_sha256=R1_SOURCE_SHA)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        retained=sum(mp["axioms"].get(k)==v for k,v in failure["clean_axioms"].items())
        cleared=all(n in mp["axioms"] and set(mp["axioms"][n])<=AX for n in R1_FORBIDDEN)
        receipt["preserved_r1_axioms"]=retained;receipt["r1_forbidden_axioms_cleared"]=cleared
        eligible=mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw and retained==10 and cleared
        save(out/"repair-selection.json",dict(status="SOURCE_MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,preserved_r1_axioms=retained,r1_forbidden_axioms_cleared=cleared,merge_authority=False))
        need(eligible,"SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct
        if not direct["passed"]:print("QI_V670_DIRECT_FAILURE_LOG",log,flush=True)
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
        receipt["status"]="QI_V670_R2_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V670_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V670_R2_SANDBOX_GREEN" else 2
if __name__=="__main__":
    sys.exit(main())
