#!/usr/bin/env python3
"""Admit one derived strict-Kuu theorem through the fixed reviewed CodeAI route.
Restore only missing certified dependencies. Full real source MCP, direct Lean,
Lake, import MCP and 554 inherited axiom sets are mandatory. No merge authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations
import copy, hashlib, importlib.util, json, os, re, subprocess, sys, tempfile, time, uuid, zipfile
from dataclasses import asdict
from pathlib import Path

BASE="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
TREE="066d0c86e6f54ee046e9eed844d64664b7b8c599"
CACHE_BASE="4ba78915642c981052e4d092a2bbe0eb5f08cad0"
PREFLIGHT_HEAD="04dd7fbaa8581fec14b2fa9dfadd475d3474e2a0"
PACKET="bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
CAT="df616864dbcb941e3d81c18d1574a226a6b1fc089670cd9f742bb9823b17ff44"
PREFLIGHT_RECEIPT="7a84859a8002c83a227150e9e99fb5e82f71f309e9d0ed9042b8d9c3cffc3ffa"
GATE_RECEIPT="838468d2da5129d39055933e3d6ceab19d7fc7a3d93f0864b8506995c3e70a2a"
INPUTS_SHA="52e09350dc85fe694c540c52087ac82d594c5be862e83457705d0751e121669a"
ENLARGED_SHA="cf3d73966023a59f0014e7f8f63cb0c56e5700b357bbb5014362ff9caf04278a"
PARENT="KUOS.Architecture.QiC60StrictKuuHigherInvertibilityObstructionV6_78"
PNS="KUOS.Architecture.QiC60SharedEdgeV678."
PARENT_SHA="b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
PARENT_BLOB="06faea4dacd4f35b34f03eab377892f483ed316d"
PARENT_OLEAN="f0a08066a1020626618ac96bef77e7303af6ff4d84590bde841ebfcf813ba7df"
MOD="KUOS.Architecture.QiC60StrictKuuHigherInvertibilityClassificationV6_79"
NS="KUOS.Architecture.QiC60SharedEdgeV679."
NAME="selectedV679IsIso_iff_weight_zero"
SOURCE=Path("formal")/Path(MOD.replace(".","/")+".lean")
PAYLOAD=Path("research/qi/v679-r1/candidate-source.lean")
TARGET=str(SOURCE)
R1_HEAD="c68cc5743eddf8ee787b7188a35828de8512bdea"
R1_TREE="81038bb4b915297c5bfe928b29a638acbb9dd9b1"
R1_SCRIPT_BLOB="c5e594736bf729e84b1671f7de151436b3cdde22"
R1_CANDIDATE_SHA="6f9637d283e3743765fa34516f86debb27d399a3c3e9a7983768dcc311d35b1c"
R1_CANDIDATE_BLOB="7ecd62c4413a89221421c155524fdcff2638a59c"
R1_RECEIPT_SHA="72f587a8ec0b8bd588d726a6fb99a2396220d417036032fea0ef6eb54359c957"
R1_ARCHIVE_PREFIX="qi-v679-candidate-sandbox-r1/"
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v679-candidate-inputs-r2"
OUT=T/"qi-v679-candidate-sandbox-r2"
H=T/"qi-v679-fixed-helpers"
P="qi-v678-candidate-independent-r2/"
A="actual-preflight/"
AX={"Classical.choice","Quot.sound","propext"}
NO_AUTHORITY={k:False for k in ("proof_authority","novelty_certified","execution_authority",
   "merge_authority","full_transitive_proof_dependencies_verified")}
PINS={
 "failed-sandbox":dict(run=49077015231,job=150963234023,runner=1000449392,head=R1_HEAD,artifact=16660079780,size=138825,sha256="edd5cafbe37074c1bfde1e239cdb11c2d73fbca473d7221c9577c8953a74d811",count=26,conclusion="failure"),
 "preflight":dict(run=49074840839,job=150956346439,runner=1000449390,head=PREFLIGHT_HEAD,
   artifact=16660455273,size=443352,sha256="f51e83e423eeacb9f9b89edfd113ca5769f622dd2a7b47a24e07d46b8d27cc23",count=70,conclusion="success"),
 "parent":dict(run=49057498156,job=150901041110,runner=1000449330,head="2829dfce01bd848a87e6a074e582905d90ff0a8c",
   artifact=16653051402,size=21447071,sha256="5050a3725ebb9d104db5d299b548077dac4e5c13739aa2f589ee15bbce4de7a4",count=224,conclusion="success"),
 "failed-preflight":dict(run=49074013628,job=150953786415,runner=1000449387,head="537955c4a3ad2cc4d7834220773b53aa3829d0c9",
   artifact=16659587389,size=336869,sha256="5fc0edd403bcb961de58d06587104e1fafda8051893c96944713132cb9bc85fe",count=47,conclusion="failure")
}

def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def jd(x):return sha(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_text(encoding="utf-8"))
def save(p,x):
    p.parent.mkdir(parents=True,exist_ok=True)
    with p.open("x",encoding="utf-8") as f:
        json.dump(x,f,sort_keys=True,ensure_ascii=False,separators=(",",":"));f.write("\n")
def write(p,b):
    p.parent.mkdir(parents=True,exist_ok=True)
    with p.open("xb") as f:f.write(b)
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def archive(label):
    pin=PINS[label]
    r,j,a=(read(E/(label+"-"+n+".json")) for n in ("run","job","artifact"))
    need(r["id"]==pin["run"] and r["head_sha"]==pin["head"] and r["run_attempt"]==1
         and r["status"]=="completed" and r["conclusion"]==pin["conclusion"],"fixed run:"+label)
    need(j["id"]==pin["job"] and j["run_id"]==pin["run"] and j["head_sha"]==pin["head"]
         and j["run_attempt"]==1 and j["runner_id"]==pin["runner"] and j["conclusion"]==pin["conclusion"],
         "fixed actual runner:"+label)
    need(a["id"]==pin["artifact"] and a["workflow_run"]["id"]==pin["run"]
         and a["workflow_run"]["head_sha"]==pin["head"] and not a["expired"]
         and a["size_in_bytes"]==pin["size"] and a["digest"]=="sha256:"+pin["sha256"],"artifact:"+label)
    raw=(E/(label+".zip")).read_bytes()
    need(len(raw)==pin["size"] and sha(raw)==pin["sha256"],"actual ZIP:"+label)
    with zipfile.ZipFile(E/(label+".zip")) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==pin["count"] and z.testzip() is None
             and all(not Path(n).is_absolute() and ".." not in Path(n).parts and "\\" not in n for n in names),
             "all CRC and safe members:"+label)
        members={n:z.read(n) for n in names}
    audit=dict(pin,all_crc_verified=True,member_sha256={n:sha(b) for n,b in members.items()})
    save(OUT/(label+"-archive-audit.json"),audit)
    return members,audit

def current_binding(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE
         and git(root,"diff","--name-status",CACHE_BASE,BASE)=="M\tAGENTS.md"
         and not git(root,"status","--porcelain","--untracked-files=no")
         and not (root/SOURCE).exists(),"fixed canonical scope")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"actual live main")
    pr=read(E/"protected-pr.json")
    need(pr["number"]==1558 and pr["state"]=="open" and pr["draft"] and
         pr["head"]["sha"]=="3a09839782ea82661ddbf8e13a0fd08e893079b4","protected PR")
    need(git(proposal,"rev-parse","HEAD")==os.environ["GITHUB_SHA"]
         and git(proposal,"rev-parse",PREFLIGHT_HEAD+"^{tree}")=="906859c27a0cd8d4c94a2fed2b931a91b4bf5b43",
         "fixed proposal ancestry")
    need(git(proposal,"rev-parse",R1_HEAD+"^{tree}")==R1_TREE,"fixed failed candidate proposal")
    changes=git(proposal,"diff","--name-status",PREFLIGHT_HEAD,"HEAD").splitlines()
    expected={"A\t"+str(PAYLOAD),"A\tscripts/qi_v679_candidate_sandbox_r1.py",
              "A\t.github/workflows/qi-v679-candidate-sandbox-r1.yml",
              "A\tresearch/qi/v679-r1/candidate-plan.json",
              "A\tscripts/qi_v679_candidate_sandbox_r2.py","A\t.github/workflows/qi-v679-candidate-sandbox-r2.yml",
              "A\tresearch/qi/v679-r2-sandbox-repair.json"}
    need(set(changes)==expected,"exact additive proposal scope")
    r=read(E/"current-run.json");jobs=read(E/"current-jobs.json")
    need(r["id"]==int(os.environ["GITHUB_RUN_ID"]) and r["head_sha"]==os.environ["GITHUB_SHA"]
         and r["run_attempt"]==int(os.environ["GITHUB_RUN_ATTEMPT"]) and r["status"]=="in_progress"
         and len(jobs["jobs"])==1,"actual sandbox run")
    j=jobs["jobs"][0]
    need(j["name"]=="sandbox" and j["run_id"]==r["id"] and j["head_sha"]==r["head_sha"]
         and j["run_attempt"]==r["run_attempt"] and j["status"]=="in_progress" and j["runner_id"]>0,
         "actual sandbox job")
    result=dict(run=r["id"],job=j["id"],runner=j["runner_id"],head=r["head_sha"],attempt=r["run_attempt"])
    save(OUT/"runner-binding.json",result)
    return result

def validate_preflight(m,failure):
    J=lambda n:json.loads(m[n])
    p=J(A+"actual-preflight-receipt.json");ir=J("independent-review/independent-gate-receipt.json")
    need(p["status"]=="QI_V679_ACTUAL_DERIVED_BRIDGE_PREFLIGHT_R2_PASSED_PROVIDER_DEFERRED"
         and p["receipt_digest"]==PREFLIGHT_RECEIPT==jd({k:v for k,v in p.items() if k!="receipt_digest"})
         and p["source_head"]==BASE and p["source_tree"]==TREE and p["catalog_digest"]==CAT
         and p["packet_digest"]==PACKET and p["all_prior_review_gates_satisfied"] and p["target_bound_review_hint"]
         and p["mathematical_review_bytes_unchanged"] and p["actual_missing_consumer_refusal_reproduced"]
         and p["broad_unique_declarations_reviewed"]==164 and p["subject_anchor_reviews"]==67
         and p["legacy_source_file_reviews"]==30 and p["matched_kernel_reviews"]==13
         and p["target_count"]==1 and p["candidate_count"]==0 and p["provider_generation_deferred"]
         and not p["candidate_generated"] and not p["research_admission_granted"]
         and not p["synthetic_mathematical_review"] and all(p[k] is False for k in NO_AUTHORITY),"prior actual bridge review")
    need(ir["status"]=="QI_V679_V07_PACKET_GATE_INDEPENDENT_GREEN" and ir["packet_gate_independent_ci"]
         and ir["receipt_digest"]==GATE_RECEIPT==jd({k:v for k,v in ir.items() if k!="receipt_digest"})
         and p["independent_packet_gate_receipt_digest"]==GATE_RECEIPT and ir["refusal_count"]==28
         and ir["selected_count"]==29 and ir["runner"]["distinct"],"independent gate")
    old=json.loads(failure[A+"review-failure.json"])
    reg=J(A+"missing-consumer-regression.json")
    need(old["status"]=="HOLD" and "reviewed_target_or_delta_not_in_synthesis_intent" in old["obstruction"]
         and reg["status"]=="ACTUAL_ORIGINAL_REFUSAL_REPRODUCED" and reg["provider_calls"]==0
         and reg["failed_r1_receipt_sha256"]==sha(failure[A+"review-failure.json"])
         and m[A+"current-broad-mathematical-review.json"]==failure[A+"current-broad-mathematical-review.json"],
         "preserved R1 failure and unchanged review bytes")
    need(jd(J(A+"actual-bound-review.json"))==p["review_digest"]
         and jd(J(A+"provider-context-manifest.json"))==p["context_manifest_digest"]
         and jd(J(A+"synthesis-request.json"))==p["synthesis_request_digest"]
         and jd(J("current-kernel-packet-v0_7-r1.json"))==PACKET,"actual old request and evidence")
    return p

def reassess_failed_sandbox(root,proposal,raw,m):
    """Audit R1 pre-Lean failure; execute the exact declaration scan regression."""
    fraw=m[R1_ARCHIVE_PREFIX+"sandbox.json"]
    f=json.loads(fraw)
    need(sha(fraw)==R1_RECEIPT_SHA and f["status"]=="HOLD"
         and f["obstruction"]=="TypeError(\"'NoneType' object is not subscriptable\")"
         and f["runner"]==dict(attempt=1,head=R1_HEAD,job=150963234023,run=49077015231,runner=1000449392)
         and f["source_head"]==BASE and f["source_tree"]==TREE
         and f["preflight_receipt_digest"]==PREFLIGHT_RECEIPT
         and f["source_sha256"]==R1_CANDIDATE_SHA and f["source_blob"]==R1_CANDIDATE_BLOB
         and not f["codeai_admitted"] and not f["proof_certified"] and not f["independent_ci"]
         and all(f[k] is False for k in NO_AUTHORITY),"fixed pre-admission failure")
    need(raw==m[R1_ARCHIVE_PREFIX+"authored-proposal.lean"]
         and sha(raw)==R1_CANDIDATE_SHA and blob(raw)==R1_CANDIDATE_BLOB
         and not any(n.startswith(R1_ARCHIVE_PREFIX+prefix) for n in m
                     for prefix in ("codeai/","mcp","candidate.olean","direct.log","candidate-source.lean")),
         "unchanged mathematical candidate; Lean not evaluated in R1")
    old=(proposal/"scripts/qi_v679_candidate_sandbox_r1.py").read_bytes()
    new=(proposal/"scripts/qi_v679_candidate_sandbox_r2.py").read_bytes()
    bad='[m.groups()[:2] for line in masked.splitlines() if (m:=DECL.match(line))]'
    good='[declaration_match.groups()[:2] for line in masked.splitlines() if (declaration_match:=DECL.match(line))]'
    need(blob(old)==R1_SCRIPT_BLOB and old.count(bad.encode())==1 and new.count(good.encode())==2,
         "exact old declaration expression and new distinct binding")
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_mcp_fullsource_v1 import DECL
    masked=without_comments_strings(raw.decode("utf-8"))
    sentinel={"source-observation-policy.json":b"archived immutable review evidence"}
    env={"masked":masked,"DECL":DECL,"m":sentinel}
    olddecl=eval(compile(bad,"r1-declaration-scan","eval"),env)
    need(olddecl==[("theorem",NAME)] and env["m"] is None,"actual R1 archive variable clobbered")
    try:
        env["m"]["source-observation-policy.json"]
    except TypeError as exc:
        need(repr(exc)==f["obstruction"],"exact R1 TypeError reproduced")
    else:raise ValueError("HOLD: R1 error not reproduced")
    env={"masked":masked,"DECL":DECL,"m":sentinel}
    newdecl=eval(compile(good,"r2-declaration-scan","eval"),env)
    need(newdecl==olddecl and env["m"] is sentinel
         and env["m"]["source-observation-policy.json"]==sentinel["source-observation-policy.json"],
         "corrected declaration scan preserves archive binding")
    report=dict(status="R1_ARCHIVE_BINDING_COLLISION_REPRODUCED_AND_REPAIRED",
         failed_run=49077015231,failed_artifact=16660079780,failed_receipt_sha256=R1_RECEIPT_SHA,
         failed_script_blob=R1_SCRIPT_BLOB,corrected_script_blob=blob(new),
         candidate_source_sha256=sha(raw),candidate_source_blob=blob(raw),
         declaration_inventory_unchanged=True,old_archive_clobber_reproduced=True,
         corrected_archive_identity_preserved=True,old_candidate_admitted=False,
         old_lean_evaluated=False,mathematical_source_unchanged=True,**NO_AUTHORITY)
    save(OUT/"r1-failure-reassessment.json",report)
    print("QI_V679_R1_FAILURE_REASSESSMENT",json.dumps(report,sort_keys=True),flush=True)
    return report

def admit(root,proposal,raw,m,p,audits):
    J=lambda n:json.loads(m[n])
    oldreview=J(A+"actual-bound-review.json")
    oldintent=J(A+"intent-packet.json")
    oldobs=J(A+"source-observation-input.json")
    oldreq=J(A+"synthesis-request.json")
    manifest=J(A+"provider-context-manifest.json")
    subject=J(A+"actual-subject-recall.json")
    observation=J("observation.json")
    packet=J("current-kernel-packet-v0_7-r1.json")
    observer=J("current-recall-observer.json")
    files={}
    need(len(manifest["paths"])==91,"all exact reviewed source context")
    for path,binding in manifest["paths"].items():
        f=root/path
        need(not Path(path).is_absolute() and ".." not in Path(path).parts and f.is_file()
             and not f.is_symlink() and f.resolve().is_relative_to(root),"actual reviewed context path")
        b=f.read_bytes()
        need(len(b)==binding["bytes"] and sha(b)==binding["sha256"] and blob(b)==binding["blob"],
             "reviewed source bytes:"+path)
        files[path]=b.decode("utf-8")
    need(jd(files)==manifest["repository_snapshot_digest"] and TARGET not in files,"exact original context")
    lookup_path=proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_7.py"
    gate_path=proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_7.py"
    need(blob(lookup_path.read_bytes())=="8c1547646863be4fb45fa0f383c3fdf7d9a2099c"
         and blob(gate_path.read_bytes())=="87469a9f1cc58b14111f805bcda63fbdb929d6a7","fixed v0.7 source")
    sys.path.insert(0,str(root));sys.dont_write_bytecode=True
    load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_7",lookup_path)
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_7",gate_path)
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as envelope
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal,SOURCE_RECEIPT_DIGEST_FIELD,POLICY_DIGEST_FIELD as CANDIDATE_POLICY
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import ProviderAdapter,REQUEST_DIGEST_FIELD,POLICY_DIGEST_FIELD as SYNTHESIS_POLICY,BOUNDARY_CANDIDATE
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_mcp_fullsource_v1 import DECL
    content=raw.decode("utf-8");masked=without_comments_strings(content)
    need(content.endswith("\n") and "\r" not in content and "\0" not in content and len(raw)<262144,"bounded candidate")
    need(not re.search(r"\b(sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",masked),"forbidden proof tokens")
    need([declaration_match.groups()[:2] for line in masked.splitlines() if (declaration_match:=DECL.match(line))]==[("theorem",NAME)]
         and re.findall(r"(?m)^namespace (\S+)",masked)==[NS[:-1]]
         and re.findall(r"(?m)^import (\S+)",masked)==[PARENT]
         and re.findall(r"(?m)^#print axioms (\S+)",masked)==[NAME],"one exact target declaration")
    need(oldreview["request"]=="bridge" and oldreview["target"]==p["target"],"one derived bridge")
    now=int(time.time());session="qi-v679-candidate-r2-"+os.environ["GITHUB_RUN_ID"]+"-"+uuid.uuid4().hex
    intent=seal(dict(intent_id="qi-v679-isiso-weight-candidate",source_actor_id=oldintent["source_actor_id"],
      source_channel="User-authorized continuing strict Kuu research; authored single derived Lean candidate",
      intent_revision="r2",requirements=[p["target"],"One additive theorem, reuse v6.77/v6.78"],
      assumptions=list(oldintent["assumptions"]),unresolved_questions=[],
      preserved_invariants=list(oldintent["preserved_invariants"]),
      forbidden_changes=["Modify protected PR #1558 or historical evidence","Enlarge the native quotient or identify positive-weight arrows",
       "Weaken assumptions or introduce sorry/admit/axiom/native_decide","Treat candidate admission as proof or merge authority"],
      success_criteria=["Original CodeAI admits exactly one ADD patch","Real full-source Lean MCP, direct Lean, Lake and imported theorem axiom agreement",
         "All 554 inherited declaration axiom sets unchanged"],
      authority_owner_id=oldintent["authority_owner_id"],intent_created_epoch=now,
      prior_intent_digests=[oldintent[envelope.INTENT_DIGEST_FIELD]],intent_provenance_confirmed=True),
      envelope.INTENT_DIGEST_FIELD)
    src=copy.deepcopy(oldobs)
    src.update(observation_started_epoch=now,observation_completed_epoch=now,session_id=session,
        nonce_digest=sha(os.urandom(32)),prior_session_ids=[oldobs["session_id"]],
        prior_nonce_digests=[oldobs["nonce_digest"]],
        prior_observation_digests=[oldobs[envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD]],
        baseline_check_digests=[jd(audits),CAT,PREFLIGHT_RECEIPT,GATE_RECEIPT,jd(oldreview)],
        observation_collected_by_kernel=False)
    for key in envelope._MUTATION_FIELDS+envelope._AUTHORITY_FIELDS:src[key]=False
    src=seal(src,envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    policy=seal(J(A+"source-observation-policy.json"),envelope.POLICY_DIGEST_FIELD)
    observed=envelope.build_codeai_intent_repository_observation_envelope(intent_packet=intent,
       repository_observation=src,observation_policy=policy)
    need(observed.status=="ready" and not observed.issues and observed.receipt
         and observed.receipt["codeai_disposition"]=="intent_repository_observation_supported","fresh original source envelope")
    review=copy.deepcopy(oldreview)
    text="\n".join([review["target"],review["assumptions"],review["delta"],review["consumer"],
        "Fresh authored derived-bridge candidate, not external model generation or a novelty claim.",
        "Prior successful DEFER preflight: "+PREFLIGHT_RECEIPT,"Exact candidate SHA-256: "+sha(raw),
        "R1 pre-admission variable collision repaired; same authored bytes; archived failure receipt: "+R1_RECEIPT_SHA,
        "One ADD file. Reuse selectedV677WeightComp, selectedV677WeightId, selectedV678ZeroWeightEqToHom.",
        gate.current_kernel_context_text(observer)])
    request=seal(dict(oldreq,request_id=session,request_revision="r2",intent_text=text,
        request_created_epoch=now,unresolved_candidate_questions=[],prior_producer_session_ids=[oldobs["session_id"]],
        test_plan_ids=["full-real-Lean-MCP","direct-Lean-Lake-and-554-parent-axioms","distinct-runner-independent-CI"]),
        REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"]=jd(request)
    cp=J(A+"candidate-policy.json")
    cp.update(expected_source_observation_receipt_digest=observed.receipt[SOURCE_RECEIPT_DIGEST_FIELD],evaluation_epoch=now)
    cp=seal(cp,CANDIDATE_POLICY)
    need(cp["allowed_path_prefixes"]==[TARGET] and cp["maximum_changed_paths"]==1
         and not cp["allow_deletions"] and not cp["allow_evidence_degradation"],"unchanged single-file policy")
    sp=J(A+"synthesis-policy.json")
    sp.update(allowed_provider_ids=["local_model"],maximum_raw_output_bytes=1048576,evaluation_epoch=now)
    sp=seal(sp,SYNTHESIS_POLICY)
    proposal_obj=dict(proposal_id="qi-v679-isiso-weight-r2",candidate_revision="r2",
        edits=[dict(path=TARGET,operation="add",new_content=content)],risk_labels=["formal_proof"],
        unresolved_candidate_questions=[])
    prepared=dict(provider_response_id=session+"-authored",producer_session_id=session,response_created_epoch=now,
        raw_output=json.dumps(proposal_obj,sort_keys=True,ensure_ascii=False,separators=(",",":")),
        claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    calls=[]
    def provider(prompt):
        need(prompt["intent_text"]==text and prompt["repository_files"]==files,"exact reviewed provider context")
        calls.append(dict(callback_invoked_epoch=int(time.time()),prompt_digest=jd(prompt),prepared_response_digest=jd(prepared)))
        return prepared
    res=gate.build_current_kernel_research_synthesis(root=root,observation=observation,packet=packet,
        kernel_receipt=observer,mathematical_review=review,recall_receipt=subject["lexical_receipt"],subject_receipt=subject,
        source_observation_receipt=observed.receipt,repository_files=files,synthesis_request=request,
        provider_adapters=[ProviderAdapter("qi-v679-authored-r2","local_model","authored-derived-bridge",provider)],
        synthesis_policy=sp,candidate_policy=cp)
    for n,v in (("generation-intent",intent),("generation-source-input",src),("generation-source-policy",policy),
        ("generation-source-receipt",observed.receipt),("generation-mathematical-review",review),
        ("generation-request",request),("generation-candidate-policy",cp),("generation-synthesis-policy",sp),
        ("authored-response",prepared),("provider-callback-trace",calls),("current-kernel-review",res["kernel_review"])):
        save(OUT/"codeai"/(n+".json"),v)
    need(res["status"]=="FORWARDED_TO_ORIGINAL_CODEAI" and res["provider_forwarded"],"original research route:"+repr(res))
    syn=res["synthesis"]
    need(syn.status=="ready" and not syn.issues and len(calls)==len(syn.attempts)==len(syn.candidates)==1
         and syn.attempts[0].boundary_status==BOUNDARY_CANDIDATE,"actual CodeAI admission:"+repr(syn))
    admitted=syn.candidates[0]
    need(admitted.candidate_receipt["codeai_disposition"]=="candidate_patch_supported"
         and admitted.patch_candidate["changed_paths"]==admitted.patch_candidate["added_paths"]==[TARGET]
         and admitted.patch_candidate["modified_paths"]==admitted.patch_candidate["deleted_paths"]==[],
         "exact single ADD")
    patch=OUT/"codeai/candidate.patch";write(patch,admitted.patch_artifact.encode())
    with tempfile.TemporaryDirectory(prefix="qi-v679-patch-",dir=OUT.parent) as d:
        work=Path(d)
        subprocess.run(["git","-C",d,"init","-q"],check=True)
        subprocess.run(["git","-C",d,"apply","--check",str(patch)],check=True)
        subprocess.run(["git","-C",d,"apply",str(patch)],check=True)
        touched=[f.relative_to(work).as_posix() for f in work.rglob("*") if f.is_file() and ".git" not in f.relative_to(work).parts]
        need(touched==[TARGET] and (work/SOURCE).read_bytes()==raw,"actual patch bytes")
    need(not (root/SOURCE).exists() and not git(root,"status","--porcelain","--untracked-files=no"),"canonical unchanged")
    write(OUT/"codeai/admitted-candidate.lean",raw)
    save(OUT/"codeai/codeai-synthesis-receipt.json",syn.receipt)
    save(OUT/"codeai/codeai-admitted-candidate.json",asdict(admitted))
    result=dict(status="QI_V679_ISISO_R2_CODEAI_ADMITTED_NOT_CERTIFIED",source_head=BASE,source_tree=TREE,
        candidate_path=TARGET,source_sha256=sha(raw),source_blob=blob(raw),patch_sha256=sha(patch.read_bytes()),
        preflight_receipt_digest=PREFLIGHT_RECEIPT,packet_digest=PACKET,provider_calls=1,
        external_model_called=False,candidate_generated=True,research_candidate_admission=True,
        proof_certified=False,saved_patch_reapplied_exactly=True,canonical_source_unchanged=True,
        generation_request_digest=jd(request),generation_intent_digest=intent[envelope.INTENT_DIGEST_FIELD],**NO_AUTHORITY)
    save(OUT/"codeai/candidate-admission-receipt.json",result)
    print("QI_V679_ADMISSION",json.dumps(result,sort_keys=True),flush=True)
    return result

def evaluate(root,raw,m,receipt):
    sys.path.insert(0,str(H))
    from qi_v657_r4_codeai_sandbox import snapshot,module_path,run,audit,good
    import qi_v679_mcp_helper as h
    h.MOD=MOD;h.SOURCE=SOURCE;h.NS=NS
    J=lambda n:json.loads(m[P+n])
    cert=J("independent.json")
    need(cert["status"]=="QI_V678_ZERO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN" and cert["independent_ci"]
         and cert["input_stable"] and all(cert["independent_checks"].values())
         and cert["source_sha256"]==PARENT_SHA and cert["source_blob"]==PARENT_BLOB,
         "exact certified parent")
    rawmap=m[P+"inputs-before.json"]
    need(sha(rawmap)==INPUTS_SHA and rawmap==m[P+"inputs-after-direct.json"]==m[P+"inputs-after-mcp.json"],
         "fixed parent input stability")
    want=json.loads(rawmap)
    need({k:len(v) for k,v in want.items()}==dict(local=1024,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),
         "fixed 1024-module input inventory")
    parent_source=root/"formal"/module_path(PARENT,".lean")
    need(parent_source.read_bytes()==m[P+"candidate-source.lean"] and sha(parent_source.read_bytes())==PARENT_SHA
         and blob(parent_source.read_bytes())==PARENT_BLOB and sha(m[P+"import.olean"])==PARENT_OLEAN and PARENT not in want["local"],
         "fixed merged parent leaf")
    want["local"][PARENT]=dict(source=PARENT_SHA,olean=PARENT_OLEAN)
    need(sha((json.dumps(want,sort_keys=True,ensure_ascii=False,separators=(",",":"))+"\n").encode())==ENLARGED_SHA,
         "exact 1025-module input map from independent kernel evidence")
    before,delta=snapshot(root,want)
    save(OUT/"inputs-before-recovery.json",before);save(OUT/"differences-before-recovery.json",delta)
    need(all(d["group"]=="local" and d["expected"]["source"]==d["actual"]["source"]
             and d["actual"]["olean"] is None for d in delta),"only absent local compiled inputs")
    prefix=P+"dependency-capsule/"
    need(len([n for n in m if n.startswith(prefix) and n.endswith(".olean")])==73,"fixed flat capsules")
    restored={}
    for d in delta:
        mod=d["key"];member=P+"import.olean" if mod==PARENT else prefix+str(module_path(mod))
        need(member in m and sha(m[member])==want["local"][mod]["olean"],"exact absent capsule:"+mod)
        target=root/".lake/build/lib/lean"/module_path(mod)
        need(not target.exists() and not target.is_symlink(),"never overwrite")
        write(target,m[member]);write(OUT/"dependency-capsule"/module_path(mod),m[member])
        restored[mod]=dict(member=member,sha256=sha(m[member]),source_sha256=want["local"][mod]["source"])
    current,delta=snapshot(root,want)
    need(current==want and not delta,"all actual fixed input bytes")
    save(OUT/"dependency-recovery.json",dict(restored=restored,overwrites=0,rebuilds_invoked=0))
    save(OUT/"inputs-before.json",current)
    pa=J("parent-audit.json");axes={ns:r["axioms"] for ns,r in pa["results"].items()}
    need(pa["passed"] and pa["declarations"]==552 and all(r["passed"] for r in pa["results"].values()),"inherited parent audit")
    axes[PNS]=cert["mcp"]["axioms"]
    need(axes[PNS]==cert["direct"]["axioms"]==cert["lake"]["axioms"]
         and sum(map(len,axes.values()))==554 and all(set(a)<=AX for v in axes.values() for a in v.values()),"554 exact expected axiom sets")
    probe=OUT/"parent-all.lean"
    write(probe,("import "+PARENT+"\nset_option warningAsError true\n"+
       "".join("#print axioms "+ns+n+"\n" for ns,v in axes.items() for n in v)).encode())
    rc,log,sec=run(root,["lake","env","lean",str(probe)],OUT/"parent-all.log")
    reports={}
    for ns,expected in axes.items():
        aa,issues=audit(log,ns,list(expected))
        reports[ns]=dict(axioms=aa,issues=issues,passed=rc==0 and aa==expected and good(issues) and not h.BAD.search(log))
    save(OUT/"parent-audit.json",dict(declarations=554,seconds=sec,results=reports,passed=all(x["passed"] for x in reports.values())))
    need(all(x["passed"] for x in reports.values()),"554 inherited axiom sets unchanged")
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"new leaf absent")
    write(root/SOURCE,raw);write(OUT/"candidate-source.lean",raw)
    ds=[dict(kind="theorem",name=NAME,line=raw.decode().splitlines().index(next(l for l in raw.decode().splitlines() if l.startswith("theorem "+NAME)))+1)]
    save(OUT/"inventory.json",ds)
    mp=h.evaluate_mcp(root,ds,raw.decode(),OUT);receipt["mcp"]=mp
    mid,delta=snapshot(root,current)
    save(OUT/"inputs-after-mcp.json",mid);save(OUT/"after-mcp-differences.json",delta)
    expected=mp["axioms"]
    need(mp["passed"] and set(expected)=={NAME} and set(expected[NAME])<=AX and mid==current and not delta
         and (root/SOURCE).read_bytes()==raw,"full real source MCP")
    direct_olean=OUT/"candidate.olean"
    rc,log,sec=run(root,["lake","env","lean","-o",str(direct_olean),str(SOURCE)],OUT/"direct.log")
    aa,issues=audit(log,NS,[NAME])
    direct=dict(passed=rc==0 and aa==expected and good(issues) and not h.BAD.search(log) and direct_olean.is_file(),
        axioms=aa,issues=issues,seconds=sec,exit_code=rc,olean_sha256=sha(direct_olean.read_bytes()) if direct_olean.exists() else None)
    save(OUT/"direct.json",direct);receipt["direct"]=direct
    need(direct["passed"],"direct Lean")
    rc,log,sec=run(root,["lake","build","+"+MOD],OUT/"lake-build.log")
    probe=OUT/"import-audit.lean";write(probe,("import "+MOD+"\nset_option warningAsError true\n#print axioms "+NS+NAME+"\n").encode())
    ir,il,isec=run(root,["lake","env","lean",str(probe)],OUT/"lake-import.log")
    aa,issues=audit(il,NS,[NAME])
    built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
    inherited=sorted(set(built)&set(current["local"]))
    olean=root/".lake/build/lib/lean"/module_path(MOD)
    lake=dict(passed=rc==ir==0 and aa==expected and good(issues) and not h.BAD.search(log+"\n"+il)
          and olean.is_file() and MOD in built and not inherited,axioms=aa,issues=issues,seconds=sec+isec,
          inherited_rebuilds=inherited,olean_sha256=sha(olean.read_bytes()) if olean.exists() else None)
    save(OUT/"lake.json",lake);receipt["lake"]=lake
    need(lake["passed"],"fresh Lake leaf and import audit")
    write(OUT/"import.olean",olean.read_bytes())
    individual=h.evaluate_import_mcp(root,ds,OUT,mp,olean,raw);receipt["mcp_import"]=individual
    final,delta=snapshot(root,current)
    save(OUT/"inputs-after-direct.json",final);save(OUT/"after-direct-differences.json",delta)
    need(individual["passed"] and individual["theorems"]==expected and final==current and not delta
         and (root/SOURCE).read_bytes()==raw and not git(root,"status","--porcelain","--untracked-files=no"),
         "individual import MCP and unchanged parent inputs")
    receipt.update(input_stable=True,parent_declarations=554,declarations=1,theorems=1,
                   restored_absent_only=len(restored),lean_errors=0,lean_warnings=0,sorryAx=0,
                   status="QI_V679_ISISO_WEIGHT_R2_SANDBOX_GREEN")
    print("QI_V679_SANDBOX",json.dumps(receipt,sort_keys=True),flush=True)

def main(root,proposal):
    OUT.mkdir(parents=True,exist_ok=False)
    receipt=dict(status="HOLD",source_head=BASE,source_tree=TREE,independent_ci=False,
        codeai_admitted=False,proof_certified=False,**NO_AUTHORITY)
    try:
        receipt["runner"]=current_binding(root,proposal)
        m,a=archive("preflight");parent,pa=archive("parent");failure,fa=archive("failed-preflight")
        failed,failed_audit=archive("failed-sandbox")
        p=validate_preflight(m,failure)
        raw=(proposal/PAYLOAD).read_bytes()
        plan=read(proposal/"research/qi/v679-r1/candidate-plan.json")
        need(plan["target"]==p["target"] and plan["preflight_receipt_digest"]==PREFLIGHT_RECEIPT
             and plan["source_head"]==BASE and plan["candidate_path"]==TARGET,"exact authored plan")
        write(OUT/"authored-proposal.lean",raw)
        receipt.update(source_sha256=sha(raw),source_blob=blob(raw),preflight_receipt_digest=PREFLIGHT_RECEIPT)
        repair=reassess_failed_sandbox(root,proposal,raw,failed)
        receipt["r1_failure_reassessed"]=True
        receipt["candidate_bytes_unchanged"]=True
        receipt["admission"]=admit(root,proposal,raw,m,p,dict(preflight=a,parent=pa,failed_preflight=fa,failed_sandbox=failed_audit,r1_repair=repair))
        receipt["codeai_admitted"]=True
        evaluate(root,raw,parent,receipt)
    except Exception as exc:
        receipt["obstruction"]=repr(exc);print("QI_V679_HOLD",repr(exc),flush=True)
        raise
    finally:
        save(OUT/"sandbox.json",receipt)
if __name__=="__main__":
    main(*(Path(p).resolve() for p in sys.argv[1:3]))
