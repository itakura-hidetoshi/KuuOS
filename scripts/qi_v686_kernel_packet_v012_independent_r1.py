#!/usr/bin/env python3
"""Independent replay of v0.12 R2 construction on a distinct actual runner.
Only the six deterministic outputs are compared byte for byte; live metadata
is checked by identity and scope. No Lean run, mathematical admission,
provider delegation, or authority is conferred by this mechanism receipt.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
import qi_v686_current_kernel_packet_v012_r2 as original

BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE="fa7121b00e960cc65cb8240ebe30a23e985cde9b"
PARENT="47b9de00fe6ab03f560d7571460b6057f2639eb9"
PACKET="5dd25e14bc69a9d7ef5cfe6b30c234c2d5d79f1e8ccfb6b5e3f9bdf0529db890"
CONSTRUCTION="3bed909ace4728904084dfa1730e4325a0ea99745b84835547d38d537a4c17dc"
REPAIR="ed838cccb9d9337b64d13bf926204b1399a99fa9a7647868b249d8ef51c0dc18"
RUN=49375688690
JOB=151960256259
RUNNER=1000449763
ARTIFACT=16802790433
ZIP_BYTES=134590
ZIP_SHA="a6f9860d88e5bf6924c5abef403135ba7b3051a303e0c108b4f5d92bc9f35d0a"
ZIP_MAP="0dc29f7beaf084c9bd82272e5bcc32118f5cc6b977b9451d0f14dfb1e8c7bc93"
PINNED={"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_12.py":"c228f4d69b3dd26c15aaf6b1027652b1ea28dae4","runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_12.py":"6a455b3273b63e02365609e09caa6676683ac03f","scripts/qi_v686_current_kernel_packet_v012_r2.py":"caccf055e4133a66ab5c506ed2924656628f5a8d",".github/workflows/qi-v686-kernel-packet-v012-r2.yml":"2a6e29f48faa5eca9c216b105d322c38ccbdf33e","scripts/qi_v686_higher_incidence_kernel_independent_r3a.py":"5c1ff460312189aaddf40d6fa1477119baf56e95","scripts/qi_v686_higher_incidence_kernel_independent_r3.py":"ddc0296f0ea2e36f39766d42c9bc88ba3869f2bf","scripts/qi_v686_higher_incidence_kernel_reobserve_r3.py":"f72f7a85541190d2a02a2895439212d836f81023"}
OUTPUTS={"current-kernel-packet-v0_12-r1.json":"5e498534a5edb29aa56f5cf51733e65804b9f727ee23ed23fa30093db0681ae7","archive-member-map-digests.json":"9626adacb12116b1d26229e8a4e766bbee0739cae4d8fea46b2de3f8af62cbe7","construction-receipt.json":"14f848f84120eb161d40fe50e9de4ca9397767ae332d6a15eba1053a5d29b39a","recall-results.json":"f19be84f62380f60ab20f8a924b16b361f26473863cf5e9bcd91e72b0c143295","refusals.json":"326a859971f486d77ff6874452008a23b5a7048ed99f2167a8f8e8a5f6929c61","unobserved-hold.json":"365ec32f49956ea3a0c40199c592399c69f5b6406f4dd00f1726e919d7601136"}
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete","external_model_called","live_provider_forwarded","new_lean_evaluation","original_independent_ci_success","general_normalization_allowed")}
def need(c,s):
    if not c: raise ValueError("HOLD: "+s)
def read(p): return json.loads(p.read_bytes())
def sha(b): return hashlib.sha256(b).hexdigest()
def dig(o): return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def save(out,n,o):
    with (out/n).open("x",encoding="utf-8") as f: json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(p,*a): return subprocess.check_output(["git","-C",str(p),*a],text=True).strip()
def check_sources(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed clean canonical source")
    need(git(proposal,"rev-parse","HEAD^")==PARENT,"exact original R2 parent")
    for p,h in PINNED.items():
        need(git(proposal,"rev-parse",PARENT+":"+p)==git(proposal,"hash-object",p)==h,"unchanged source "+p)
def original_archive(a,out):
    r=read(a/"original-run.json");jlist=read(a/"original-jobs.json")["jobs"];art=read(a/"original-artifact.json")
    need(r["id"]==RUN and r["head_sha"]==PARENT and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"actual original successful run")
    need(len(jlist)==1,"exact original job inventory");j=jlist[0]
    need(j["id"]==JOB and j["run_id"]==RUN and j["head_sha"]==PARENT and j["runner_id"]==RUNNER and j["runner_name"] and j["run_attempt"]==1 and j["status"]=="completed" and j["conclusion"]=="success","actual original runner")
    required={"Acquire five fixed actual evidence archives and run bindings","Reconstruct fixed packet, bind current sources and test candidate gate","Verify unchanged canonical main","Preserve construction or HOLD evidence"}
    need(required<={s["name"] for s in j["steps"]} and all(s["conclusion"]=="success" for s in j["steps"]),"all original stages")
    need(art["id"]==ARTIFACT and art["workflow_run"]["id"]==RUN and art["workflow_run"]["head_sha"]==PARENT and not art["expired"] and art["size_in_bytes"]==ZIP_BYTES and art["digest"]=="sha256:"+ZIP_SHA,"actual original artifact")
    zpath=a/"original.zip"
    with zpath.open("rb") as f: h=hashlib.file_digest(f,"sha256").hexdigest()
    need(zpath.stat().st_size==ZIP_BYTES and h==ZIP_SHA,"original ZIP bytes")
    with zipfile.ZipFile(zpath) as z:
        mm=original.membermap(z)
        need(len(mm)==21 and dig(mm)==ZIP_MAP,"all 21 original member SHA and CRC")
        for n,h in OUTPUTS.items(): need(mm["qi-v012-output/"+n]==h,"fixed original output "+n)
        raw={n:z.read("qi-v012-output/"+n) for n in OUTPUTS}
        need(json.loads(z.read("qi-v012-output/main-after.json"))["object"]["sha"]==BASE,"original live main")
    if (out/"original-21-member-map.json").exists():
        need(read(out/"original-21-member-map.json")==mm,"unchanged preflight member map")
    else: save(out,"original-21-member-map.json",mm)
    return j,raw
def verify(root,proposal,a,e,out,ind):
    check_sources(root,proposal)
    j,raw=original_archive(a,ind)
    r=read(a/"replay-run.json");jobs=read(a/"replay-jobs.json")["jobs"];head=git(proposal,"rev-parse","HEAD")
    need(r["id"]==int(os.environ["GITHUB_RUN_ID"]) and r["head_sha"]==head and r["run_attempt"]==1 and int(os.environ["GITHUB_RUN_ATTEMPT"])==1 and r["id"]!=RUN,"actual replay run")
    need(len(jobs)==1,"exact replay job inventory");own=jobs[0]
    prior_runners={original.RUNS[k][2] for k in original.RUNS if original.RUNS[k][2]}|{RUNNER}
    need(own["name"]=="independent" and own["run_id"]==r["id"] and own["head_sha"]==head and own["run_attempt"]==1 and own["runner_id"]>0 and own["runner_id"] not in prior_runners and own["runner_name"] and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"distinct actual runner after original completion")
    steps={s["name"]:s["conclusion"] for s in own["steps"]}
    for k in ("Acquire fixed original R2 receipt and runner","Acquire five fixed actual evidence archives and run bindings","Reconstruct fixed packet, bind current sources and test candidate gate","Verify unchanged canonical main"):
        need(steps.get(k)=="success","actual replay stage "+k)
    need(read(e/"main-before.json")["object"]["sha"]==BASE==read(out/"main-after.json")["object"]["sha"],"current source before and after")
    need(not (out/"failure.json").exists(),"no construction failure")
    for n,h in OUTPUTS.items():
        b=(out/n).read_bytes()
        need(b==raw[n] and sha(b)==h,"exact replay output "+n)
    p=read(out/"current-kernel-packet-v0_12-r1.json");c=read(out/"construction-receipt.json")
    need(dig(p)==PACKET==c["packet_digest"] and c["receipt_digest"]==CONSTRUCTION==dig({k:v for k,v in c.items() if k!="receipt_digest"}),"exact packet and original construction receipt")
    need(c["status"]=="QI_V686_V012_R2_CONSTRUCTION_CANDIDATE_GREEN" and c["observed_count"]==c["recall_count"]==90 and c["old_count"]==76 and c["new_count"]==14 and c["negative_count"]==14 and c["synthetic_duplicate_reuse_and_type_gate"] is True and c["synthetic_provider_boundary_HOLD"] is True and c["packet_gate_independent_ci"] is False,"construction tests and candidate boundary")
    need(p["comparison_repair_receipt"]["receipt_digest"]==REPAIR==c["comparison_repair_receipt_digest"] and p["original_independent_workflow_conclusion"]==c["original_independent_workflow_conclusion"]=="failure" and p["original_exact_byte_gate_passed"] is False and p["independent_ci_original_run"] is False and p["original_failure_preserved"] is True and p["general_normalization_allowed"] is False,"unchanged failure and narrow repair")
    need(all(c[k] is False and p[k] is False for k in original.NO),"original no authority")
    # The current input metadata is dynamic. Bind its identities separately, rather
    # than claiming its bytes equal the original archive's metadata.
    identities=[]
    for k,pin in original.PROV.items():
        rid,jid,runner,sha_head,conclusion=original.RUNS[k]
        v=read(e/(k+"-run.json"));ar=read(e/(k+"-artifact.json"))
        need(v["id"]==rid and v["head_sha"]==sha_head and v["conclusion"]==conclusion and v["run_attempt"]==1,"fresh run identity "+k)
        need(ar["id"]==pin["artifact"] and ar["workflow_run"]["id"]==rid and ar["workflow_run"]["head_sha"]==sha_head and ar["digest"]=="sha256:"+pin["sha256"] and not ar["expired"],"fresh artifact identity "+k)
        identities.extend([{"label":k,"kind":"run","id":rid,"head":sha_head,"conclusion":conclusion},{"label":k,"kind":"artifact","id":ar["id"],"sha256":pin["sha256"]}])
        if jid:
            jo=read(e/(k+"-job.json"))
            need(jo["id"]==jid and jo["runner_id"]==runner and jo["head_sha"]==sha_head and jo["conclusion"]==conclusion and jo["run_id"]==rid and jo["run_attempt"]==1,"fresh job identity "+k)
            identities.append({"label":k,"kind":"job","id":jid,"runner":runner})
    need(len(identities)==14,"five runs, five artifacts, four jobs")
    save(ind,"exact-output-comparison.json",{"matches":OUTPUTS,"count":len(OUTPUTS),"runtime_metadata_bytes_compared":False,"normalization_used":False})
    save(ind,"fresh-input-identities.json",identities)
    result={"status":"QI_V686_V012_R2_MECHANISM_DISTINCT_RUNNER_GREEN","source_head":BASE,"source_tree":TREE,"packet_digest":PACKET,"construction_receipt_digest":CONSTRUCTION,"comparison_repair_receipt_digest":REPAIR,"construction_run":RUN,"construction_job":JOB,"construction_runner":RUNNER,"construction_artifact":ARTIFACT,"construction_zip_sha256":ZIP_SHA,"construction_member_map_digest":ZIP_MAP,"replay_run":r["id"],"replay_job":own["id"],"replay_runner":own["runner_id"],"replay_head":head,"distinct_actual_runner":True,"observed_count":90,"recall_count":90,"negative_count":14,"exact_output_count":len(OUTPUTS),"exact_output_map_digest":dig(OUTPUTS),"input_identity_count":len(identities),"input_identity_digest":dig(identities),"packet_gate_independent_ci":True,"candidate_runtime_still_HOLD":True,"original_independent_workflow_conclusion":"failure",**NO}
    result["receipt_digest"]=dig(result);save(ind,"mechanism-independent-receipt.json",result)
    print(result["status"],result["receipt_digest"],flush=True)
if __name__=="__main__":
    root,proposal,a,e,out,ind=map(lambda x:Path(x).resolve(),sys.argv[1:7])
    try:
        if sys.argv[7]=="preflight":
            check_sources(root,proposal);original_archive(a,ind)
        elif sys.argv[7]=="compare":
            verify(root,proposal,a,e,out,ind)
        else: raise ValueError("unknown stage")
    except Exception as exc:
        save(ind,"independent-failure-"+sys.argv[7]+".json",dict(status="HOLD",obstruction=repr(exc),packet_gate_independent_ci=False,**NO));raise
