#!/usr/bin/env python3
"""Fixed-parent genuine higher witness paste and unit obstruction sandbox.
Assistant-supplied research material; no live CodeAI provider admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,re,subprocess,sys,zipfile
from pathlib import Path
BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
PACKET="5dd25e14bc69a9d7ef5cfe6b30c234c2d5d79f1e8ccfb6b5e3f9bdf0529db890"
MECH="36f74777c10794b5bed030a6d20cde4e371d10d074c26c4ddb331ff63af17898"
NATIVE="b155be0ed1acb35def4cdc986f6b1d8e3dd738976aa27039478f52a990b9a6ab"
NS="KUOS.Architecture.QiC60SharedEdgeV687."
NAMES=["selectedV687Paste","selectedV687PasteRaw","selectedV687PasteSquareWeight","selectedV687Cycle","selectedV687CycleHom","selectedV687CyclePaste","selectedV687NoLeftUnitHom","selectedV687NoRightUnitHom","selectedV687Component","SelectedV687PasteCompatible","selectedV687Compose","selectedV687GlobalPaste","selectedV687GlobalNoLeftUnit","selectedV687GlobalNoRightUnit"]
THEOREMS=["selectedV687PasteRaw","selectedV687PasteSquareWeight","selectedV687CycleHom","selectedV687CyclePaste","selectedV687NoLeftUnitHom","selectedV687NoRightUnitHom","selectedV687GlobalNoLeftUnit","selectedV687GlobalNoRightUnit"]
NO={k:False for k in ("external_model_called","research_admission_granted","proof_authority","merge_authority","independent_ci","global_strict_three_category_constructed","unconditional_paste_compatibility_proved","hyperdescent_proved")}
def need(c,s):
    if not c:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,x):
    with p.open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def fh(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def parent_evidence(a,out):
    r=read(a/"run.json");j=read(a/"jobs.json")["jobs"];art=read(a/"artifact.json");path=a/"v012.zip"
    need(r["id"]==49383612636 and r["head_sha"]=="89cac12cfcfa93d339c490efc163e7d50b266dbb" and r["conclusion"]=="success" and r["run_attempt"]==1,"actual independent mechanism run")
    need(len(j)==1 and j[0]["id"]==151988604459 and j[0]["runner_id"]==1000449764 and j[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in j[0]["steps"]),"actual independent runner")
    need(art["id"]==16805038622 and art["workflow_run"]["id"]==49383612636 and art["digest"]=="sha256:1bb762b2866991b0769f72f2840e34c4442314f1e8c75520f141a0c92c77c312" and not art["expired"] and path.stat().st_size==144468 and fh(path)==art["digest"][7:],"actual parent ZIP")
    with zipfile.ZipFile(path) as z:
        ns=z.namelist();mm={}
        for n in ns:
            with z.open(n) as f:mm[n]=hashlib.file_digest(f,"sha256").hexdigest()
        need(len(ns)==len(mm)==30 and dig(mm)=="d2a2cb66acce12fb9ea73ad6cfccfd8de4a4042f1bb6e484ab553cb28f543941","parent ZIP map")
        mr=json.loads(z.read("qi-v012-independent/mechanism-independent-receipt.json"))
        packet=json.loads(z.read("qi-v012-output/current-kernel-packet-v0_12-r1.json"))
        need(mr["receipt_digest"]==MECH==dig({k:v for k,v in mr.items() if k!="receipt_digest"}) and mr["packet_gate_independent_ci"] is True and mr["candidate_runtime_still_HOLD"] is True and mr["original_independent_workflow_conclusion"]=="failure","mechanism receipt")
        need(dig(packet)==PACKET==mr["packet_digest"] and len(packet["observations"])==90 and packet["source_head"]==BASE,"parent packet")
        save(out/"parent-receipt.json",mr);save(out/"parent-member-map.json",mm)
def main(root,harness,inputs,prior,out):
    need(git(root,"rev-parse","HEAD")==BASE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical clean")
    parent_evidence(inputs,out)
    need((out/"r1-failure-reassessment.json").is_file(),"fixed prior failure reassessed")
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,DISABLED_DURING_PROBE,call_tool,tool_map
    import qi_v686_higher_incidence_kernel_reobserve_r3 as r3
    r=read(prior/"reobservation-receipt.json")
    need(r["receipt_digest"]==dig({k:v for k,v in r.items() if k!="receipt_digest"}) and r["selected_count"]==90 and r["native_leaf_sha256"]==NATIVE and r["source_head"]==BASE,"fresh parent preparation")
    before=read(prior/"selected-inputs-after.json")
    def selected():
        return {p:{"source_sha256":fh(root/p),"module":v["module"],"olean_sha256":fh(root/".lake/build/lib/lean"/(v["module"].replace(".","/")+".olean"))} for p,v in before.items()}
    need(selected()==before,"selected inputs at candidate start")
    save(out/"selected-inputs-before.json",before)
    source=(harness/"research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt").read_bytes()
    need(git(harness,"hash-object","research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt")==git(harness,"rev-parse","HEAD:research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt"),"exact candidate source")
    need(not re.search(rb"\b(?:sorry|admit|native_decide|axiom)\b",re.sub(rb"/-.*?-/",b"",source,flags=re.S)),"forbidden candidate construct")
    scratch=root/"artifacts/qi-v687-pasting-r2";scratch.mkdir(parents=True,exist_ok=False)
    target=scratch/"Candidate.lean";target.write_bytes(source)
    (out/"candidate-source.lean").write_bytes(source)
    log=out/"direct-lean.log"
    with log.open("xb") as f:
        p=subprocess.run(["lake","env","lean","-DwarningAsError=true","-o",str(out/"candidate.olean"),str(target.relative_to(root))],cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=1800)
    raw=log.read_text()
    need(p.returncode==0 and not re.search(r"(?m)^.*(?:error:|warning:)",raw),"actual direct Lean candidate")
    axes={}
    for n in NAMES:
        m=re.findall(r"'"+re.escape(NS+n)+r"' depends on axioms: \[([^\]]*)\]",raw)
        no=re.findall(r"'"+re.escape(NS+n)+r"' does not depend on any axioms",raw)
        need(len(m)+len(no)==1,"direct axiom declaration "+n)
        a=[] if no else [s.strip() for s in m[0].split(",") if s.strip()]
        need(set(a)<={"Classical.choice","Quot.sound","propext"},"axiom set "+n)
        axes[n]=sorted(a)
    save(out/"direct-axioms.json",axes)
    need(selected()==before,"no selected input changes after direct Lean")
    c=MCPClient(["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"],cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
    try:
        init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v687-pasting","version":"1"}});save(out/"mcp-init.json",init);need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP pin")
        c.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(c.request("tools/list"))),"MCP tools")
        rel=str(target.relative_to(root));resp=call_tool(c,"lean_diagnostic_messages",{"file_path":rel,"timeout_s":2400});save(out/"mcp-diagnostics.json",resp);d=r3.structured(resp)
        need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(i["severity"] not in ("error","warning") for i in d["items"]),"actual complete MCP diagnostics")
        for n in THEOREMS:
            v=call_tool(c,"lean_verify",{"file_path":rel,"theorem_name":NS+n,"scan_source":False});save(out/("mcp-verify-"+n+".json"),v);vv=r3.structured(v)
            need(r3.axes(vv["axioms"])==axes[n] and vv["warnings"]==[],"actual MCP theorem "+n)
    finally:c.close()
    need(selected()==before and not git(root,"status","--porcelain","--untracked-files=no"),"unchanged selected and tracked inputs")
    save(out/"selected-inputs-after.json",selected())
    rr={"r1_failure_reobserved":True,"r1_member_map_digest":"7faa41ed9ae8d73b73794ab4450a3fbaf6f00a5f6933a4be3f61e19ff987a079","localized_proof_repairs":1,"statement_changes":0,"status":"QI_V687_R2_PASTING_AND_UNIT_OBSTRUCTION_SANDBOX_GREEN","source_head":BASE,"parent_packet_digest":PACKET,"parent_mechanism_receipt_digest":MECH,"candidate_source_sha256":sha(source),"candidate_olean_sha256":fh(out/"candidate.olean"),"all_declarations":len(NAMES),"individual_theorems":len(THEOREMS),"axioms":axes,"no_errors_warnings":True,"selected_inputs_unchanged":True,"conditional_compose_only":True,"specific_paste_unit_obstruction":True,**NO}
    rr["receipt_digest"]=dig(rr);save(out/"candidate-receipt.json",rr);print(rr["status"],rr["receipt_digest"],flush=True)
if __name__=="__main__":
    root,harness,inputs,prior,out=map(lambda x:Path(x).resolve(),sys.argv[1:6])
    try:main(root,harness,inputs,prior,out)
    except Exception as exc:
        save(out/"failure.json",{"status":"HOLD","obstruction":repr(exc),**NO});raise
