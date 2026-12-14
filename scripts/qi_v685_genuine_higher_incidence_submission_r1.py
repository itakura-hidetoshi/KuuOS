#!/usr/bin/env python3
"""Submit exact reviewed v6.85 material via actual CodeAI v0.11; audit one append-only patch.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import dataclasses,hashlib,importlib.util,json,os,re,subprocess,sys,time,zipfile
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
RECORDS="23a70345fbdf1aed9edffb13f63eb5caeb0b4249"
PACKET="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
MECH="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
PREFLIGHT="b5a3213ad6368b91b5b58805d2616d724bb2e4679d4be544f3e92512d821c6d5"
RECALL="3b6e51a5a0e3a0205ffae9648ecbc1fd3482368ef26a0a5cac5b576a91b43ce7"
PATH="formal/KUOS/Architecture/QiC60GenuineHigherIncidenceDescentV6_85.lean"
PINS={"gate":(49262898101,16740116105,404367,"a6100ef2a8d66e46cd530ad925420ed0ac0bb330468eee1f8a4c07d10b4fb3b9","23c4b476ef0e00a7f31ea6d67a912cb10bae5691",27),
"packet":(49247472995,16732770576,303871,"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","d7e3092e0b02e2b256c603ff3ab701c01629503d",54),
"recall":(49258095650,16736906822,583861,"9e623ec276f48b22d4dc7a3a8422910542078dde9068b6404f75a35cb8c16e51","67fb3c821ea67efc2e6f2115fdcdf0f5e7acae3f",135)}
MATERIAL={"assistant-material.lean.txt":("92acf7579fda0fcf8dcbe118e71f74ce763d23c1","fa5ca00e45bd40e947573e373f3fb648ec1ab71d5b18d80e0d24268e755ca03b"),
"self-obstruction-supplement.lean.txt":("d0e76f54cb04ea37558da976bfe28bb14f0fabeb","fb28698a5a466d41a376c7b5d92c89b5ad6a7b60db12785e2459102588de4e12")}
NO={k:False for k in ("research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified","global_strict_three_category_constructed","hyperdescent_proved")}
T=Path(os.environ["RUNNER_TEMP"]);IN=T/"qi-v685-submission-inputs";SYN=T/"qi-v685-actual-synthesis";OUT=T/"qi-v685-sandbox"
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(p,x):
    with Path(p).open("x",encoding="utf-8") as f:json.dump(x,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*a):return subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
def receipt(o,h):need(o["receipt_digest"]==h==dg({k:v for k,v in o.items() if k!="receipt_digest"}),"receipt "+h)
def sealed(o,k):need(o[k]==dg({a:b for a,b in o.items() if a!=k}),"sealed "+k);return o[k]
def load(n,p):
    s=importlib.util.spec_from_file_location(n,p);m=importlib.util.module_from_spec(s);sys.modules[n]=m;s.loader.exec_module(m);return m
def archive(label):
    run,aid,size,h,head,count=PINS[label]
    r=read(IN/(label+"-run.json"));a=read(IN/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","archive run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=IN/(label+".zip");need(p.stat().st_size==size and sha(p.read_bytes())==h,"ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"CRC "+label)
    mm={n:sha(z.read(n)) for n in ns}
    if label=="gate":need(dg(mm)=="a6ced1dbad31e84dcd464d577cd8752c7454ddee1b8520b7e62b2a99df63b17f","all preflight member hashes")
    save(SYN/(label+"-byte-audit.json"),{"artifact":aid,"zip_sha256":h,"member_sha256":mm})
    return z
def material(records):
    need(git(records,"rev-parse","HEAD")==RECORDS,"fixed material head")
    parts={}
    for n,(b,h) in MATERIAL.items():
        raw=(records/"research/qi/v685-r1"/("genuine-higher-incidence-"+n)).read_bytes()
        need(blob(raw)==b and sha(raw)==h,"exact material "+n);parts[n]=raw.decode()
    first=parts["assistant-material.lean.txt"]
    extra=parts["self-obstruction-supplement.lean.txt"]
    tail="\nend\nend KUOS.Architecture.QiC60SharedEdgeV685\n"
    need(first.endswith(tail) and first.count(tail)==1,"namespace boundary")
    # Only rearrange audit commands and append the exact reviewed supplement.
    # No theorem body or statement is rewritten.
    body=re.sub(r"(?m)^#print axioms [A-Za-z0-9_]+$\n?","",first[:-len(tail)])
    supp=re.sub(r"(?m)^#print axioms [A-Za-z0-9_]+$\n?","",extra)
    combined=body.rstrip()+"\n\n"+supp.rstrip()+"\n\n"
    names=re.findall(r"(?m)^(?:def|abbrev|structure|theorem|instance) ([sS]electedV685\w+)",combined)
    need(len(names)==len(set(names))==45,"all 45 named declarations")
    result=combined+"\n".join("#print axioms "+n for n in names)+"\n"+tail
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",result),"forbidden tokens")
    return result
def clean(root):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"fixed root")
    need(not git(root,"status","--porcelain","--untracked-files=no"),"clean tracked root")
def synth(root,harness,records):
    start=int(time.time());clean(root)
    need(read(IN/"main-ref.json")["object"]["sha"]==BASE and not (root/PATH).exists(),"live scope/fresh target")
    need(git(harness,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(harness,"rev-parse","HEAD^")=="23c4b476ef0e00a7f31ea6d67a912cb10bae5691","exact preflight parent")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal
    from runtime.kuuos_codeai_intent_repository_observation_envelope_v0_1 import build_codeai_intent_repository_observation_envelope
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import ProviderAdapter
    for f,h in [("runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py","8004bc7b94c654b6928a9ac1de45771cae5bd25c"),("runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py","6c3a1f70f587ad33dac8d5a24a833ad0411ad333")]:
        need(git(harness,"hash-object",f)==h,"unchanged mechanism "+f)
    load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_11",harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py")
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_11",harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py")
    need(gate.CERTIFIED_PACKET_DIGEST==PACKET,"fixed gate")
    with archive("gate") as z,archive("packet") as p,archive("recall") as r:
        J=lambda n:json.loads(z.read(n));R=lambda n:json.loads(r.read(n))
        pf=J("preflight-receipt.json");receipt(pf,PREFLIGHT)
        need(pf["status"]=="QI_V685_GENUINE_HIGHER_INCIDENCE_PREFLIGHT_GREEN_WITH_NO_DATA_HOLD" and pf["source_head"]==BASE and pf["source_tree"]==TREE and pf["review_head"]==RECORDS and pf["packet_digest"]==PACKET and pf["mechanism_receipt"]==MECH and pf["recall_receipt"]==RECALL and pf["material_sha256"]=={n:h for n,(b,h) in MATERIAL.items()} and not pf["provider_called"] and not pf["candidate_generated"],"fixed preflight and materials")
        rc=R("recall-receipt.json");receipt(rc,RECALL)
        mech=json.loads(p.read("qi-v684-packet-v011-independent/mechanism-independent-receipt.json"));receipt(mech,MECH)
        need(mech["packet_gate_independent_ci"] and mech["distinct_actual_runner"] and mech["source_head"]==BASE and mech["packet_digest"]==PACKET,"independent mechanism")
        packet=json.loads(p.read("qi-v684-packet-v011/current-kernel-packet-v0_11-r1.json"));need(dg(packet)==PACKET,"packet")
        obs=R("observation.json");need(obs==json.loads(p.read("qi-v684-packet-v011/observation.json")),"observation")
        subject=R("subject-receipt.json");legacy=subject["lexical_receipt"];literal=R("literal-receipt.json")
        raw=r.read("declaration-worklist.json");need(sha(raw)=="20f745f9f7f9cabd646b90e05efa2fce196ccb5d057ead6dc94a451fb7a5408e","worklist bytes")
        work=json.loads(raw);ids={v["id"] for v in work};need(len(ids)==len(work)==193,"worklist inventory")
        union=R("matched-kernel-union.json");matched={v["lexical_id"] for v in union["observations"]};unknown=set(union["unobserved_kernel_hit_ids"])
        need(len(matched)==16 and len(unknown)==177 and matched.isdisjoint(unknown) and matched|unknown==ids,"kernel partition")
        inv=R("source-inventory.json");need(len(inv)==len({x["path"] for x in inv})==89,"source inventory")
        files={}
        for x in inv:
            b=(root/x["path"]).read_bytes();need(b==r.read("review-sources/"+x["path"]) and sha(b)==x["sha256"] and blob(b)==x["blob"],"actual reviewed source "+x["path"]);files[x["path"]]=b.decode()
        exact=J("exact-review-join.json")
        need(len(exact["library"])==193 and len(exact["anchors"])==67 and len(exact["legacy"])==30 and len(exact["literal"])==35 and len(exact["kernel"])==16 and set(exact["unknown_kernel_ids"])==unknown and exact["material_sha256"]==pf["material_sha256"],"all comparisons")
        low=J("lower-gate-assessments.json")
        need(all(low[x]["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not low[x]["issues"] for x in ("subject","literal")),"lower gates")
        qs=J("query-gate-summary.json");need(len(qs)==15 and pf["positive_queries"]==12 and pf["no_data_queries"]==[2,7,8],"query inventory")
        seen=set();seen_obs=set();seen_unknown=set()
        for n,s in enumerate(qs):
            q=J("query-"+str(n)+".json");k=q["kernel_receipt"];rv=q["review"];rq=q["request"]
            need(s["index"]==n and k==R("kernel-"+str(n)+".json") and k["lexical_receipt"]==R("library-"+str(n)+".json") and rv["synthesis_request_binding"]==dg(rq),"exact query binding "+str(n))
            sealed(rq,"codeai_autonomous_structured_edit_synthesis_request_digest")
            need(q["kernel"]["status"]==s["kernel"] and q["library"]["status"]==s["library"] and q["kernel"]["issues"]==s["kernel_issues"] and q["library"]["issues"]==s["library_issues"],"actual gate record "+str(n))
            seen|={x["id"] for x in k["lexical_receipt"]["hits"]};seen_obs|={x["lexical_id"] for x in k["matched_observations"]};seen_unknown|=set(k["without_kernel_observation"])
            if n in (2,7,8):need(s["hits"]==0 and s["kernel"]==s["library"]=="HOLD_RESEARCH_RECALL","retain NO_DATA")
            else:need(s["kernel"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and s["library"]=="LIBRARY_REVIEW_HINT_ONLY" and not s["kernel_issues"] and not s["library_issues"],"positive group")
        need(seen==ids and seen_obs==matched and seen_unknown==unknown,"all 15 queries")
        primary=J("query-6.json");k=primary["kernel_receipt"];rv=primary["review"]
        need(len(rv["library_comparisons"])==107 and {x["id"] for x in rv["kernel_comparisons"]}==matched,"primary has every observed kernel comparison")
        save(SYN/"fixed-preflight-receipt.json",pf);save(SYN/"fixed-query-summary.json",qs);save(SYN/"full-review-join.json",exact);save(SYN/"fixed-lower-gate-assessments.json",low)
    source=material(records);source_hash=sha(source.encode())
    now=int(time.time());session="qi-v685-"+os.environ["GITHUB_RUN_ID"]+"-"+os.environ["GITHUB_RUN_ATTEMPT"]
    intent=primary["request"]["intent_text"]+"\nSubmit exactly the two reviewed material blobs with only audit-print relocation/expansion. Assembled source SHA256 "+source_hash+". This is a local assistant-authored proposal, not external model synthesis. All supplementary query results and unknown IDs remain bound by preflight "+PREFLIGHT+". No higher geometric filler or general hyperdescent."
    req0={a:b for a,b in primary["request"].items() if a!="codeai_autonomous_structured_edit_synthesis_request_digest"}
    req=seal(dict(req0,request_id=session,request_revision="r1",intent_text=intent,request_created_epoch=now),"codeai_autonomous_structured_edit_synthesis_request_digest")
    rv=dict(rv,synthesis_request_binding=dg(req))
    save(SYN/"actual-synthesis-request.json",req);save(SYN/"actual-synthesis-review.json",rv)
    e=read(root/"examples/codeai_intent_repository_observation_envelope_v0_1.json")
    ip=dict(e["intent_packet"],intent_id=session,intent_revision="r1",requirements=[rv["target"],rv["consumer"]],assumptions=[rv["assumptions"]],unresolved_questions=[],preserved_invariants=["genuine grammar","append-only","107 roots","no new logical assumptions"],forbidden_changes=["no canonical mutation","no protected PR change","no authority escalation"],success_criteria=["actual gated candidate material through v0.11","real direct Lean and Lean MCP before certification"],intent_created_epoch=now,prior_intent_digests=[])
    ip.pop("codeai_intent_packet_digest",None);ip=seal(ip,"codeai_intent_packet_digest")
    tool=(root/"lean-toolchain").read_text().strip();need("v4.30.0-rc2" in tool,"Lean pin")
    lock=(root/"lake-manifest.json").read_bytes();need(b"5450b53e5ddc75d46418fabb605edbf36bd0beb6" in lock,"mathlib pin")
    o=dict(e["repository_observation"],source_commit_sha=BASE,tree_digest=TREE,dependency_lock_digest=sha(lock),toolchain_digest=tool,observed_paths=sorted(files),unavailable_paths=[],declared_path_count=len(files),baseline_check_digests=[PREFLIGHT,RECALL,MECH,dg(qs),dg(low)],baseline_checks_complete=True,code_owner_scope_digest=sha((root/"AGENTS.md").read_bytes()),observation_started_epoch=start,observation_completed_epoch=now,session_id=session,nonce_digest=sha(session.encode()))
    o.pop("codeai_repository_observation_digest",None);o=seal(o,"codeai_repository_observation_digest")
    op=dict(e["observation_policy"],expected_source_commit_sha=BASE,supported_toolchain_digests=[tool],allow_partial_observation=False)
    op.pop("codeai_observation_policy_digest",None);op=seal(op,"codeai_observation_policy_digest")
    save(SYN/"source-observation-input.json",{"intent_packet":ip,"repository_observation":o,"observation_policy":op})
    ob=build_codeai_intent_repository_observation_envelope(intent_packet=ip,repository_observation=o,observation_policy=op)
    save(SYN/"source-observation-result.json",dataclasses.asdict(ob))
    src=ob.receipt;need(src and src["codeai_disposition"]=="intent_repository_observation_supported","source envelope")
    cp=read(root/"examples/codeai_candidate_patch_envelope_v0_1.json")["candidate_policy"]
    cp.update(expected_source_observation_receipt_digest=src["codeai_intent_repository_observation_receipt_digest"],expected_source_commit_sha=BASE,maximum_patch_bytes=100000,maximum_changed_paths=1,allowed_path_prefixes=[PATH],forbidden_path_prefixes=[],known_risk_labels=["lean-research-bridge"],handover_risk_labels=[],allow_evidence_degradation=False,evaluation_epoch=now)
    cp.pop("codeai_candidate_patch_policy_digest",None);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    sp=seal({"allowed_provider_ids":["assistant-authored"],"maximum_provider_calls":1,"maximum_raw_output_bytes":100000,"maximum_intent_bytes":1000000,"maximum_repository_snapshot_bytes":12000000,"maximum_proposals":1,"evaluation_epoch":now,"maximum_response_age":3600,"maximum_request_age":3600,"allowed_repository_path_prefixes":["formal"],"forbidden_repository_path_prefixes":[]},"codeai_autonomous_structured_edit_synthesis_policy_digest")
    save(SYN/"actual-policies.json",{"candidate_policy":cp,"synthesis_policy":sp})
    def adapter(prompt):
        save(SYN/"actual-provider-context.json",prompt)
        need(prompt["repository_files"]==files and prompt["intent_text"]==intent,"exact provider context")
        proposal={"proposal_id":session+"-assistant-r1","candidate_revision":"r1","edits":[{"path":PATH,"operation":"add","new_content":source}],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[]}
        response={"provider_response_id":session+"-local-response","producer_session_id":session+"-assistant-material","response_created_epoch":now,"raw_output":json.dumps(proposal,ensure_ascii=False),"claims_authority":False,"hides_uncertainty":False,"bypasses_governance":False,"evidence_missing":False}
        save(SYN/"actual-local-adapter-response.json",response);return response
    res=gate.build_current_kernel_research_synthesis(root=root,observation=obs,packet=packet,kernel_receipt=k,mathematical_review=rv,recall_receipt=legacy,subject_receipt=subject,source_observation_receipt=src,repository_files=files,synthesis_request=req,provider_adapters=[ProviderAdapter("qi-v685-local","assistant-authored","pre-authored-material",adapter)],synthesis_policy=sp,candidate_policy=cp)
    def plain(x):
        if dataclasses.is_dataclass(x):return plain(dataclasses.asdict(x))
        if isinstance(x,dict):return {k:plain(v) for k,v in x.items()}
        if isinstance(x,(list,tuple)):return [plain(v) for v in x]
        return x
    save(SYN/"actual-v011-result.json",plain(res));sy=res.get("synthesis")
    accepted=bool(res.get("provider_forwarded") and sy is not None and sy.status=="ready" and len(sy.candidates)==1)
    save(SYN/"candidate-boundary.json",{"status":"CANDIDATE_READY_FOR_SANDBOX" if accepted else "HOLD","assistant_material_sha256":source_hash,"local_adapter_invoked":(SYN/"actual-local-adapter-response.json").is_file(),"candidate_generated":accepted,"reviewed_library":193,"reviewed_anchors":67,"reviewed_source_hits":65,"reviewed_kernel":16,"unobserved_kernel":177,"no_data_queries":[2,7,8],**NO})
    need(accepted,"actual gated synthesis blocked")
    (SYN/"candidate-source.lean").write_bytes(source.encode());(SYN/"candidate.patch").write_bytes(sy.candidates[0].patch_artifact.encode());clean(root)
def accept(root,records):
    clean(root);source=material(records).encode();H=sha(source)
    bd=read(SYN/"candidate-boundary.json");res=read(SYN/"actual-v011-result.json")
    need(bd["status"]=="CANDIDATE_READY_FOR_SANDBOX" and bd["candidate_generated"] and bd["local_adapter_invoked"] and bd["assistant_material_sha256"]==H and not bd["external_model_called"] and not bd["proof_authority"],"actual boundary")
    receipt(read(SYN/"fixed-preflight-receipt.json"),PREFLIGHT)
    sy=res["synthesis"];need(res["provider_forwarded"] and res["status"]=="FORWARDED_TO_ORIGINAL_CODEAI" and sy["status"]=="ready" and len(sy["candidates"])==1,"actual candidate")
    c=sy["candidates"][0];cp=c["patch_candidate"];cr=c["candidate_receipt"];sr=sy["receipt"]
    C=sealed(cp,"codeai_candidate_patch_digest");CR=sealed(cr,"codeai_candidate_patch_receipt_digest");SR=sealed(sr,"codeai_autonomous_structured_edit_synthesis_receipt_digest");rq=read(SYN/"actual-synthesis-request.json");REQ=sealed(rq,"codeai_autonomous_structured_edit_synthesis_request_digest")
    need(sr["generated_candidate_digests"]==[C] and sr["synthesis_request_digest"]==REQ and sr["provider_call_count"]==1 and not sr["patch_applied"] and not sr["verification_authority_granted"] and read(SYN/"actual-synthesis-review.json")["synthesis_request_binding"]==dg(rq),"request ancestry")
    patch=(SYN/"candidate.patch").read_bytes();P=sha(patch)
    need(cp["source_commit_sha"]==BASE and cp["added_paths"]==cp["changed_paths"]==[PATH] and not cp["modified_paths"] and not cp["deleted_paths"] and cp["patch_artifact_digest"]==P and patch==c["patch_artifact"].encode() and cr["candidate_patch_digest"]==C and cr["candidate_patch_ready"] and not cr["execution_authority_granted"],"single accepted addition")
    edits=json.loads(read(SYN/"actual-local-adapter-response.json")["raw_output"])["edits"]
    need(len(edits)==1 and edits[0]["operation"]=="add" and edits[0]["path"]==PATH and edits[0]["new_content"].encode()==source==(SYN/"candidate-source.lean").read_bytes(),"exact source material")
    (OUT/"candidate-source.lean").write_bytes(source);(OUT/"candidate.patch").write_bytes(patch)
    for f in SYN.iterdir():
        if f.is_file() and f.name not in ("candidate.patch","candidate-source.lean"):(OUT/("synthesis-"+f.name)).write_bytes(f.read_bytes())
    save(OUT/"acceptance-receipt.json",{"status":"EXACT_CANDIDATE_ACCEPTED","source_head":BASE,"source_tree":TREE,"source_path":PATH,"source_sha256":H,"source_blob":blob(source),"patch_sha256":P,"candidate_digest":C,"candidate_receipt_digest":CR,"synthesis_receipt_digest":SR,"request_digest":REQ,"preflight_receipt_digest":PREFLIGHT,**NO})
def apply_or_post(root,mode):
    r=read(OUT/"acceptance-receipt.json");need(r["status"]=="EXACT_CANDIDATE_ACCEPTED" and r["source_head"]==BASE and r["source_tree"]==TREE,"acceptance")
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"fixed canonical")
    p=OUT/"candidate.patch";s=OUT/"candidate-source.lean";need(sha(p.read_bytes())==r["patch_sha256"] and sha(s.read_bytes())==r["source_sha256"] and blob(s.read_bytes())==r["source_blob"],"accepted bytes")
    def outside():return git(root,"ls-files","--others","--exclude-standard","--",".",":(exclude,top).lake/**")
    if mode=="apply":
        clean(root);need(not outside() and not (root/PATH).exists(),"fresh target and unchanged other paths")
        git(root,"apply","--check","--index",str(p));git(root,"apply","--index",str(p))
    need(git(root,"diff","--cached","--name-status","HEAD")=="A\t"+PATH and not git(root,"diff","--name-only") and not outside(),"exact single staged addition")
    need(git(root,"rev-parse",":"+PATH)==r["source_blob"] and (root/PATH).read_bytes()==s.read_bytes() and not (root/PATH).is_symlink(),"exact staged/worktree bytes")
    save(OUT/("patch-"+mode+"-receipt.json"),{"status":"EXACT_CANDIDATE_APPLIED" if mode=="apply" else "EXACT_CANDIDATE_RETAINED_AFTER_LEAN","source_head":BASE,"source_tree":TREE,"candidate_digest":r["candidate_digest"],"source_sha256":r["source_sha256"],"source_blob":r["source_blob"],"runner_index_only":True,"remote_canonical_changed":False,**NO})
if __name__=="__main__":
    mode=sys.argv[1];root=Path(sys.argv[2]).resolve()
    out=SYN if mode=="synth" else OUT;out.mkdir(parents=True,exist_ok=True)
    try:
        if mode=="synth":synth(root,Path(sys.argv[3]).resolve(),Path(sys.argv[4]).resolve())
        elif mode=="accept":accept(root,Path(sys.argv[3]).resolve())
        else:
            need(mode in ("apply","post"),"mode");apply_or_post(root,mode)
    except Exception as e:
        save(out/("failure-"+mode+".json"),{"status":"HOLD","obstruction":repr(e),**NO});raise
