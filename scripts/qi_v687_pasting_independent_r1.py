#!/usr/bin/env python3
"""Independent proof replay of exact v6.87 R2A candidate. Preserve raw mismatches.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ORIGINAL="acac001a6da4f22b2578b4c787dc0b3612686f03"
TREE="b0fa67e12d9832a1b3aa3281e747244469fb1f2c"
ZIP="e8052c6f5a996dee185537aecd1457f32eea541bc5e4a395019edff004cb99cd"
MAP="f43258e3dbf141a044a2285be2d9189c05aa0998636b9b3d340e0a8dae539a63"
RECEIPT="9432848f4dc066067fe9872c6101e74b883a9e6e96692595193feb78c5f8e35a"
PARENT="36f74777c10794b5bed030a6d20cde4e371d10d074c26c4ddb331ff63af17898"
REPAIR="03c5e4f5fb5b1107a55096e3ca46662107845a0c9a920f2ab71ba92ee84c30d2"
REOBS="8d91754de607eb3bc7dfd6497ff5fac497cc06de0e917c18bbe7ca6d3728e5ae"
OUTPUTS={"candidate-receipt.json":"deaf742a47ddb6c1ae470fb124623db38ed05306f78f2ae5d3a3c98824ee6b99","candidate-source.lean":"c83ecbd6ff60ed397924a5c6171647c66f45939481eca2e6dab02a74e0c953b1","candidate.olean":"4c2b916da36c11c2a6aff03dac6b94abbbbf0ad8a1b5c495611ef0d23dca0a67","direct-axioms.json":"220e04863b18864dd515309eede408414d30b8efa2e0117537a03647be87085d","direct-lean.log":"296c499d0f83c55e6795b388f884eeda61e50d5ee922eb403c7f8b9cb1cd1fd7","mcp-diagnostics.json":"a7ecd1780588683eff8557a5ca71c3109671c10a3393e78a1ce3ddeb9a3e5781","mcp-verify-selectedV687CyclePaste.json":"788c01aa31bf021b52eed93dc2ff0a920a228fda9169c6de3c609d8adb6233a2","mcp-verify-selectedV687CycleHom.json":"5a2a3dac19b3399ffa2424953ab3834eee3778ed6a81da5d3a3930d8a98116a9","mcp-verify-selectedV687GlobalNoLeftUnit.json":"8828d7698f8deb26aa0fb0acd561f41607ea5a18cbcd0f3794c6f1119ae764a4","mcp-verify-selectedV687GlobalNoRightUnit.json":"90054e7eb944fd4abea780313111ccdd18ff14800c495f562f069ad06a52b210","mcp-verify-selectedV687NoLeftUnitHom.json":"d2bbcde120a819c29ded831d34f1006aedb7b7cd93e5c5284ae0184f2148e82d","mcp-verify-selectedV687NoRightUnitHom.json":"e0e8a1df9abc667932653704a732d84199957f984aeadc14431a32be21dd0136","mcp-verify-selectedV687PasteRaw.json":"a25999b7c93d247db4410ced13b642b7eb7fcaa19debee7e32c49c5443ce0166","mcp-verify-selectedV687PasteSquareWeight.json":"9255cd6275c74b0854d694ced17101e3cdaf30fe308e4341cd9eee766ffc5864","parent-member-map.json":"eb4039f00a17ba1ecfdeb5d8dade28f3c3354235558cd72783b4a07e34cb359a","parent-receipt.json":"15933f32d08af9d5b05d9e0d584eb03dc4b77bfc6235a9ab488b929f9315d6a9","r1-failure-reassessment.json":"8f2cfec7ac0a9303cf02d705bcf0c1e4f757364129b9e46ea8de138d2f62b50b","r1-original-direct-lean.log":"0f58848c1bfca4d8d594f9ce0348791493df93c5ab68fd2a9627848342c741e4","selected-inputs-after.json":"4d43c445b50b11c8310b4f1797e036a16000d54f9f7ed3e29465abb77a27deec","selected-inputs-before.json":"4d43c445b50b11c8310b4f1797e036a16000d54f9f7ed3e29465abb77a27deec","r1-original-failure.json":"40704028b2d82d3b6bd0f03b471122c46cd89f9f372581e2a38f55ac90401a21"}
NO={k:False for k in ("external_model_called","research_admission_granted","merge_authority","proof_authority","global_strict_three_category_constructed","unconditional_paste_compatibility_proved","hyperdescent_proved")}
def need(x,s):
    if not x:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,o):
    with p.open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a],text=True).strip()
def receipt(r,pin):
    need(r["receipt_digest"]==pin==dig({k:v for k,v in r.items() if k!="receipt_digest"}),"sealed receipt "+pin)
def archive(h,a,out):
    need(git(h,"rev-parse","HEAD")==ORIGINAL and git(h,"rev-parse","HEAD^{tree}")==TREE and not git(h,"status","--porcelain","--untracked-files=no"),"exact unchanged R2A harness")
    for p,b in {"research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt":"963c3b0f87959d087d86fd41c9d4af5d24eb9340","scripts/qi_v687_genuine_higher_hom_pasting_r2.py":"dc398a3fde599430a3c98bd77b8853ee06d5581d","scripts/qi_v687_pasting_r1_failure_reassessment_r2.py":"89c9dc1ae9b39c00040687bec2e6d463202747f6"}.items():
        need(git(h,"hash-object",p)==git(h,"rev-parse",ORIGINAL+":"+p)==b,"exact evaluator or candidate "+p)
    r=read(a/"original-run.json");jobs=read(a/"original-jobs.json")["jobs"];art=read(a/"original-artifact.json")
    need(r["id"]==49401416810 and r["head_sha"]==ORIGINAL and r["conclusion"]=="success" and r["status"]=="completed" and r["run_attempt"]==1,"original run")
    need(len(jobs)==1,"original job inventory")
    j=jobs[0]
    need(j["id"]==152051970723 and j["run_id"]==r["id"] and j["runner_id"]==1000449771 and j["head_sha"]==ORIGINAL and j["conclusion"]=="success" and j["run_attempt"]==1 and all(s["conclusion"]=="success" for s in j["steps"]),"original actual runner")
    p=a/"original.zip"
    with p.open("rb") as f:hsh=hashlib.file_digest(f,"sha256").hexdigest()
    need(art["id"]==16814654673 and art["workflow_run"]["id"]==r["id"] and art["workflow_run"]["head_sha"]==ORIGINAL and art["digest"]=="sha256:"+ZIP and hsh==ZIP and p.stat().st_size==art["size_in_bytes"]==63492754 and not art["expired"],"original actual ZIP")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();mm={}
        for n in names:
            with z.open(n) as f:mm[n]=hashlib.file_digest(f,"sha256").hexdigest()
        need(len(names)==len(mm)==537 and dig(mm)==MAP,"all 537 original member CRC and SHA")
        need(len(OUTPUTS)==21 and dig(OUTPUTS)=="4a6ce369f44dc8f87334499141e53c957f83271a27980d650771f9f44e6e1979" and all(mm["qi-v687-output/"+n]==v for n,v in OUTPUTS.items()),"exact original deterministic outputs")
        source=z.read("qi-v687-output/candidate-source.lean")
        need(source==(h/"research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt").read_bytes(),"original source actual bytes")
        for n,pin in [("qi-v687-output/candidate-receipt.json",RECEIPT),("qi-v687-output/r1-failure-reassessment.json",REPAIR),("qi-v687-output/parent-receipt.json",PARENT),("qi-v686-reobserve/reobservation-receipt.json",REOBS)]:
            receipt(json.loads(z.read(n)),pin)
        need(json.loads(z.read("qi-v686-reobserve/main-ref-after.json"))["object"]["sha"]==BASE,"original live main")
        if not (out/"original-537-member-map.json").exists():save(out/"original-537-member-map.json",mm)
        else:need(read(out/"original-537-member-map.json")==mm,"same preflight archive")
        return j,{n:z.read("qi-v687-output/"+n) for n in OUTPUTS}
def verify(h,a,prior,candidate,out):
    j,raw=archive(h,a,out)
    r=read(a/"replay-run.json");jobs=read(a/"replay-jobs.json")["jobs"]
    need(r["id"]==int(os.environ["GITHUB_RUN_ID"])!=49401416810 and r["head_sha"]==os.environ["GITHUB_SHA"] and r["run_attempt"]==1 and len(jobs)==1,"actual current workflow")
    own=jobs[0]
    need(own["run_id"]==r["id"] and own["head_sha"]==r["head_sha"] and own["name"]=="independent" and own["runner_id"]>0 and own["runner_id"] not in (1000449766,1000449771,1000449763,1000449764,1000449750,1000449752,1000449758) and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"actual distinct runner")
    steps={s["name"]:s["conclusion"] for s in own["steps"]}
    for n in ("Acquire and audit fixed successful R2A archive","Reassess exact R1 failure and one localized proof repair","Exact source recall and actual 90-theorem Lean MCP reobservation","Evaluate actual new higher Hom paste and unit obstruction in Lean and MCP","Reobserve canonical main before publication"):
        need(steps.get(n)=="success","actual independent stage "+n)
    need(not (candidate/"failure.json").exists() and not (candidate/"r1-audit-failure.json").exists(),"no replay failure")
    receipt(read(prior/"reobservation-receipt.json"),REOBS)
    need(read(prior/"main-ref-after.json")["object"]["sha"]==BASE,"live main")
    actual={n:sha((candidate/n).read_bytes()) for n in OUTPUTS}
    mismatches=[{"member":n,"expected":v,"actual":actual[n]} for n,v in OUTPUTS.items() if (candidate/n).read_bytes()!=raw[n]]
    save(out/"exact-output-comparison.json",{"required":21,"matches":{n:actual[n] for n in actual if actual[n]==OUTPUTS[n]},"mismatches":mismatches,"excluded_runtime_member":"mcp-init.json","normalization_used":False})
    need(not mismatches and actual==OUTPUTS,"exact replay output mismatch")
    c=read(candidate/"candidate-receipt.json");receipt(c,RECEIPT)
    need(c["status"]=="QI_V687_R2_PASTING_AND_UNIT_OBSTRUCTION_SANDBOX_GREEN" and c["all_declarations"]==14 and c["individual_theorems"]==8 and c["no_errors_warnings"] is True and c["conditional_compose_only"] is True and c["specific_paste_unit_obstruction"] is True and c["r1_failure_reobserved"] is True and c["statement_changes"]==0 and c["selected_inputs_unchanged"] is True,"exact actual proof scope")
    need(len(c["axioms"])==14 and all(set(v)=={"Classical.choice","Quot.sound","propext"} for v in c["axioms"].values()) and c["independent_ci"] is False and all(c[k] is False for k in NO),"axioms and authority boundary")
    init=read(candidate/"mcp-init.json");need(init["result"]["serverInfo"]["version"]=="0.30.0","fresh runtime identity")
    result={"status":"QI_V687_R2A_INDEPENDENT_GREEN","source_head":BASE,"sandbox_run":49401416810,"sandbox_job":j["id"],"sandbox_runner":j["runner_id"],"sandbox_artifact":16814654673,"sandbox_member_count":537,"sandbox_member_map_digest":MAP,"sandbox_receipt_digest":RECEIPT,"replay_run":r["id"],"replay_job":own["id"],"replay_runner":own["runner_id"],"replay_head":r["head_sha"],"distinct_actual_runner":True,"exact_output_count":21,"exact_output_map_digest":dig(actual),"all_axiom_declarations":14,"individual_theorems":8,"parent_reobserved_count":90,"r1_failure_reobserved":True,"candidate_source_sha256":actual["candidate-source.lean"],"candidate_olean_sha256":actual["candidate.olean"],"conditional_compose_only":True,"specific_paste_unit_obstruction":True,"independent_ci":True,**NO}
    result["receipt_digest"]=dig(result);save(out/"independent-receipt.json",result);print(result["status"],result["receipt_digest"],flush=True)
if __name__=="__main__":
    h,a,prior,candidate,out=map(lambda p:Path(p).resolve(),sys.argv[1:6])
    try:
        if sys.argv[6]=="preflight":archive(h,a,out)
        elif sys.argv[6]=="compare":verify(h,a,prior,candidate,out)
        else:raise ValueError("unknown stage")
    except Exception as exc:save(out/("independent-failure-"+sys.argv[6]+".json"),dict(status="HOLD",obstruction=repr(exc),independent_ci=False,**NO));raise
