#!/usr/bin/env python3
"""Qi v6.27 R2: exact two-declaration repair with retained full R1 evidence.
Retain the prior independent archive and replay its full R1 failure lineage.
A combined diagnostic probe is never a certified substitute for the two files.
"""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v626_r2_sandbox as r

BASE="4a6dcdfbc520ee37b3dc280f39f40ea2092cd427"
TREE="6aa91cdc8d6b443e16bbf78c97a437af90ba8504"
PARENT=r.SOURCE.removeprefix("formal/").removesuffix(".lean").replace("/",".")
CACHE=json.loads(os.environ["QI_V627_CACHE_EXPECTED"])
NS="KUOS.Architecture.QiC60SharedEdgeV627."
EXTRA="Mathlib.CategoryTheory.Bicategory.Functor.StrictPseudofunctor"
EXTRA_BLOB="0625457abc5a96fe313d43b18f4f941b9bf198ff"
PARENT_ARCHIVE={"run_id":47466734664,"job_id":145505285516,"artifact_id":15909448693,"artifact_digest":"41ce322b9cb173722c7620aa3a92b5b5507485270c00aac9a1f6928408b1e5c9","artifact_size":944022041,"head":"cc7cfcf5e27934f4231b895fc19f0fccadd49ad8","tree":"5e43166f4290413efffe5ae761c1470cffc9f32a"}
SANDBOX={"run_id":47456026552,"job_id":145469588308,"artifact_id":15905770219,"artifact_digest":"8986b0a44db88083ab34857d58bce78d17e6c0bb1fcbe1300fdb5785cc3a6ca6","artifact_size":942866279,"head":"25cdd4bc3e11d296344d8881a5ac65f49059da3b","tree":"a7414b2a50b44caf4c877c8803c0af2e42b850fc"}
PARENT_OLEAN="e743c39e088c63e707409b6f689ed3aae3ce6905468bdafe7819b9f284c7f7ea"
FILES=[
 ("formal/KUOS/Architecture/QiC60SharedEdgeBicategoryIncidenceV6_27.lean","078d4cbb7ec2ac77f1c56c535d75f3668e49707b","87b57ab5645e2dcfde3d345a688cc1f4e7957c988cf6229f10c3302ed11759fd",217,29,23),
 ("formal/KUOS/Architecture/QiC60SharedEdgeStrictPseudofunctorIncidenceV6_27.lean","8858751e10a33654dac67221e83d85c887d37a9b","24747622a1c57f61aaeea6b1ef32a2e35bd24369b7ab2ab7785110075b4b1c5b",173,12,9)]
R1={"run_id":47470983349,"job_id":145519199728,"artifact_id":15911632925,"artifact_digest":"53bca8c8a3d5b9b88df51623a94b9900140ead938bca4d286a28c8e5b75f1171","artifact_size":945093686,"head":"824c5cbb4599bf0897a7e9e23560878c6932115b","tree":"e40fa7b1717eb4836801496ad9d1ab579b5151ec"}
R1_SECOND_BLOB="eeef6a96ec162ef7fbc0f9adfbc0424b5353a9fd"
R1_SECOND_SHA="c62cb04c6a5f3c2d121153a48f2d110d992f9c6450376d2831546b389bee9395"
need,save,sha=r.need,r.save,r.sha
SEVERITY=r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b"
def module(path):
    return path.removeprefix("formal/").removesuffix(".lean").replace("/",".")
def inventory(text,version):
    return [{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V"+str(version)+r"\w+)",text)]
def check_run(c,e,path,expected_parent,step):
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"ARCHIVE_IDENTITY")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==path,"RUN_SCOPE")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [p["sha"] for p in gc["parents"]]==[expected_parent],"TREE_SCOPE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"JOB_COUNT")
    j=jobs["jobs"][0]
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="success","JOB_SCOPE")
    steps={s["name"]:s["conclusion"] for s in j["steps"]}
    need(all(steps[k]=="success" for k in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache",step,"Retain evidence including all failures")),"JOB_STEPS")
    return jobs
def copy_member(z,member,dest,e):
    need(z.getinfo(member).file_size==e["artifact_size"],"NESTED_SIZE")
    with z.open(member) as f,dest.open("xb") as g:
        for chunk in iter(lambda:f.read(1024*1024),b""):g.write(chunk)
    need(sha(dest)==e["artifact_digest"],"NESTED_BYTES")
def replay(root,out,c):
    old=(root/r.SOURCE).read_bytes()
    need(r.blob(old)==r.BLOB and hashlib.sha256(old).hexdigest()==r.SOURCE_SHA,"PARENT_SOURCE")
    decls=inventory(old.decode(),626); names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==29 and len(thms)==17,"PARENT_INVENTORY")
    save(out/"parent-independent-job.json",check_run(c,PARENT_ARCHIVE,".github/workflows/qi-v626-r2-independent.yml",SANDBOX["head"],"Fresh independent Lean and replay exact actual MCP evidence"))
    save(out/"parent-sandbox-job.json",check_run(c,SANDBOX,".github/workflows/qi-v626-r2-sandbox.yml",r.BASE,"Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"))
    archive=out/"v626-independent-retained.zip"
    c.download_zip(PARENT_ARCHIVE,archive)
    need(archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v626-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        p=rd("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_ARCHIVE["head"] and p["status"]=="QI_V626_R2_INDEPENDENT_LEAN_GREEN" and p["validation_head"]==PARENT_ARCHIVE["head"] and p["canonical_head"]==r.BASE and p["canonical_tree"]==r.TREE and p["source_blob"]==r.BLOB and p["source_sha256"]==r.SOURCE_SHA and p["source_line_count"]==348 and p["sandbox_head"]==SANDBOX["head"] and p["sandbox_tree"]==SANDBOX["tree"] and p["sandbox_artifact_sha256"]==SANDBOX["artifact_digest"],"PARENT_RECEIPT")
        need(p["direct_audit_count"]==29 and p["replayed_actual_mcp_audit_count"]==17 and p["fresh_mcp_calls"]==0 and p["fresh_independent_direct"] is True and p["input_stable"] is True and p["olean_bytes_equal"] is True and p["parent_audit_count"]==19 and p["parent_dependency_matches"]==970 and p["local_dependency_count"]==971 and p["error_warning_sorryAx"]==[0,0,0] and p["merge_authority"] is False,"PARENT_SCOPE")
        need(p["r1_archive_bytes_verified"] is True and p["r1_axioms_preserved"] is True and p["parent_archive_bytes_verified"] is True and p["parent_nested_failure_replayed"] is True and p["v626_r1_failure"]==r.R1 and p["parent_independent_evidence"]==r.PARENT_ARCHIVE and p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","PARENT_LINEAGE")
        need(rd("inventory.json")==decls,"PARENT_DECLARATIONS")
        direct=z.read("validation/direct.log").decode()
        rows,issues=r.audit(direct,r.NS,names)
        need(not issues and not re.search(SEVERITY,direct) and set(rows)==set(names) and rows==p["axioms"],"PARENT_DIRECT")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==p["olean_sha256"]==PARENT_OLEAN,"PARENT_OLEAN")
        inputs=rd("inputs-before.json")
        need(inputs==rd("inputs-after.json") and inputs["source_sha256"]==inputs["candidate_sha256"]==r.SOURCE_SHA and len(inputs["local_dependencies"])==971 and inputs["extra_import_oleans"]==r.INHERITED_OLEANS,"PARENT_INPUTS")
        sb=tmp/"sandbox-retained.zip"
        copy_member(z,"validation/sandbox-retained.zip",sb,SANDBOX)
        with zipfile.ZipFile(sb) as q:
            need(len(q.namelist())==len(set(q.namelist())),"PARENT_SANDBOX_DUPLICATE")
            def sr(n):return json.loads(q.read("validation/"+n))
            s=sr("sandbox.json")
            need(q.read("research-head.txt").decode().strip()==SANDBOX["head"] and s["status"]=="QI_V626_R2_SANDBOX_GREEN" and s["validation_head"]==SANDBOX["head"] and s["canonical_head"]==r.BASE and s["canonical_tree"]==r.TREE and s["source_blob"]==r.BLOB and s["source_sha256"]==r.SOURCE_SHA and s["direct_ok"] is True and s["input_stable"] is True and s["mcp_errors"]==[] and s["canonical_cache"]==r.CACHE,"PARENT_SANDBOX")
            need(sr("inventory.json")==decls and sr("inputs-before.json")==sr("inputs-after-direct.json")==sr("inputs-after-mcp.json")==inputs,"PARENT_SANDBOX_INPUTS")
            dl=q.read("validation/direct.log").decode()
            oldrows,errs=r.audit(dl,r.NS,names)
            need(not errs and not re.search(SEVERITY,dl) and oldrows==rows and sr("direct.json")["axioms"]==rows and hashlib.sha256(q.read("validation/candidate.olean")).hexdigest()==PARENT_OLEAN,"PARENT_SANDBOX_DIRECT")
            need(sr("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"PARENT_MCP_VERSION")
            for severity in ("error","warning"):
                d=r.structured(sr("mcp-diagnostics-"+severity+".json"))
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"PARENT_MCP_DIAGNOSTIC")
            mp={}
            for i,n in enumerate(thms):
                d=r.structured(sr(f"mcp-verify-{i:02d}.json")); ax=r.normalized(d.get("axioms"))
                need(d.get("warnings")==[] and ax==rows[n],"PARENT_MCP:"+n);mp[n]=ax
            need(mp==s["mcp_axioms"]==p["mcp_axioms"],"PARENT_MCP_RECEIPT")
            fail=tmp/"v626-r1-failure-retained.zip"
            copy_member(q,"validation/v626-r1-failure-retained.zip",fail,r.R1)
            original=c.download_zip
            def retained(e,dest):
                need(e==r.R1 and dest==fail and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_R1")
            c.download_zip=retained
            try:
                ancestor,ancinputs,r1inputs,r1rows,r1mp=r.replay_r1(root,tmp,old,decls)
            finally:
                c.download_zip=original
            need(all(rows.get(n)==v for n,v in r1rows.items()) and all(mp.get(n)==v for n,v in r1mp.items()),"PARENT_R1_PRESERVATION")
            need({k:v for k,v in inputs.items() if k not in ("source_sha256","candidate_sha256")}=={k:v for k,v in r1inputs.items() if k not in ("source_sha256","candidate_sha256")},"PARENT_R1_INPUTS")
            for k in ("r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
                need(json.loads((tmp/k).read_text())==sr(k)==rd(k),"PARENT_REPLAY:"+k)
    save(out/"parent-independent-replay.json",p)
    save(out/"parent-inputs.json",inputs)
    print("QI_V627_PARENT_REPLAY",len(rows),len(mp),len(inputs["local_dependencies"]),flush=True)
    return p,inputs

def differences(a,b,prefix=""):
    if isinstance(a,dict) and isinstance(b,dict):
        return [d for k in sorted(set(a)|set(b)) for d in differences(a.get(k),b.get(k),prefix+"/"+k)]
    return [] if a==b else [{"path":prefix,"before":a,"after":b}]

def replay_failed_r1(root,candidate,out,c):
    import base64
    a=c.api("actions/artifacts/"+str(R1["artifact_id"]))
    run=c.api("actions/runs/"+str(R1["run_id"]))
    w=a["workflow_run"]
    need(a["id"]==R1["artifact_id"] and a["digest"]=="sha256:"+R1["artifact_digest"] and a["size_in_bytes"]==R1["artifact_size"] and a["expired"] is False,"R1_ARCHIVE")
    need(w["id"]==R1["run_id"] and w["head_sha"]==R1["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARTIFACT_SCOPE")
    need(run["head_sha"]==R1["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v627-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+R1["head"])
    need(gc["tree"]["sha"]==R1["tree"] and [v["sha"] for v in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(R1["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOBS")
    job=jobs["jobs"][0];steps={v["name"]:v["conclusion"] for v in job["steps"]}
    need(job["id"]==R1["job_id"] and job["head_sha"]==R1["head"] and job["conclusion"]=="failure" and steps["Evaluate both exact modules with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success","R1_JOB")
    save(out/"v627-r1-job.json",jobs)
    oldsrc=[]
    for i,(f,b,h,*_) in enumerate(FILES):
        b,h=(b,h) if i==0 else (R1_SECOND_BLOB,R1_SECOND_SHA)
        source=c.api("git/blobs/"+b)
        raw=base64.b64decode(source["content"])
        need(source["sha"]==b and r.blob(raw)==b and hashlib.sha256(raw).hexdigest()==h,"R1_SOURCE_BYTES")
        oldsrc.append(raw.decode())
        (out/f"r1-source-{i}.lean").write_bytes(raw)
    need((candidate/FILES[0][0]).read_bytes()==oldsrc[0].encode(),"R1_FIRST_SOURCE_UNCHANGED")
    new=(candidate/FILES[1][0]).read_text()
    def shell(txt):
        # All text outside the two proof bodies is held literally fixed.
        a,tail=txt.split("              have hc : ",1)
        _,tail=tail.split("              subst gId\n",1)
        b,tail=tail.split("    map₂_whisker_left := by\n",1)
        _,d=tail.split("  }\n",1)
        return a+b+d
    need(shell(new)==shell(oldsrc[1]),"R2_ONLY_TWO_PROOF_BODIES")
    archive=out/"v627-r1-failure-retained.zip";c.download_zip(R1,archive)
    need(archive.stat().st_size==R1["artifact_size"] and sha(archive)==R1["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE_MEMBERS")
        def rd(n):return json.loads(z.read("validation/"+n))
        p=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==R1["head"] and p["status"]=="HOLD" and p["canonical_head"]==BASE and p["canonical_tree"]==TREE and p["validation_head"]==R1["head"] and p["canonical_cache"]==CACHE and p["direct_axiom_count"]==29 and p["mcp_theorem_count"]==23 and p["input_stable"] is False and p["mcp_errors"]==[] and p["diagnostic_probe_only"] is False and p["parent_independent_evidence"]==PARENT_ARCHIVE,"R1_RECEIPT")
        oldrows=[];oldmp=[]
        for i,txt in enumerate(oldsrc):
            ds=inventory(txt,627);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
            need(rd(f"inventory-{i}.json")==ds,"R1_INVENTORY")
            folder=f"module-{i}/";dr=rd(folder+"direct.json");mr=rd(folder+"mcp.json")
            need(dr==p["direct"][i] and mr==p["mcp"][i],"R1_MODULE_RECEIPT")
            log=z.read("validation/"+folder+"direct.log").decode()
            rows,issues=r.audit(log,NS,names)
            need(rows==dr["axioms"] and issues==dr["issues"] and dr["missing"]==sorted(set(names)-set(rows)),"R1_DIRECT_REPLAY")
            need((i==0 and dr["passed"] is True and dr["exit_code"]==0 and len(rows)==29 and not issues and not re.search(SEVERITY,log)) or (i==1 and dr["passed"] is False and dr["exit_code"]!=0 and not rows and len(issues)==12 and set(issues)=={n+":AXIOM_OUTSIDE_STANDARD" for n in names}),"R1_DIRECT_SCOPE")
            if i==0:
                need(hashlib.sha256(z.read("validation/"+folder+"candidate.olean")).hexdigest()==dr["olean_sha256"],"R1_FIRST_OLEAN")
            for sev in ("error","warning"):
                d=r.structured(rd(folder+"mcp-diagnostics-"+sev+".json"))
                need(d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("success")== (i==0),"R1_FULL_DIAGNOSTICS")
            mp={}
            for j,n in enumerate(thms):
                d=r.structured(rd(folder+f"mcp-verify-{j:02d}.json"))
                if i==0:
                    ax=r.normalized(d.get("axioms"));need(ax==rows[n] and d.get("warnings")==[],"R1_MCP_AXIOMS");mp[n]=ax
                else:
                    need("sorryAx" in d.get("axioms",[]),"R1_FAILED_MCP_AXIOMS:"+n)
            need(mp==mr["axioms"],"R1_MCP_REPLAY")
            states=rd(folder+"declaration-observations.json")
            need([v["name"] for v in states]==names and all(not x["partial"] and not x["timed_out"] for v in states for x in v["mcp_diagnostic_coverage"].values()),"R1_WHOLE_SOURCE")
            oldrows.append(rows);oldmp.append(mp)
        before=rd("inputs-before.json");direct=rd("inputs-after-direct.json");after=rd("inputs-after-mcp.json")
        delta={"before_to_direct":differences(before,direct),"direct_to_mcp":differences(direct,after),"historical_combined_input_stable":False,"candidate_olean_hash_after_mcp_not_separately_retained":True}
        save(out/"r1-input-stability-differences.json",delta)
        print("QI_V627_R1_INPUT_DRIFT",json.dumps(delta,sort_keys=True),flush=True)
        need(len(before["local_dependencies"])==972 and before["sources"]=={FILES[0][0]:FILES[0][2],FILES[1][0]:R1_SECOND_SHA},"R1_INPUT_SCOPE")
        parent=out/"v626-independent-retained.zip"
        copy_member(z,"validation/v626-independent-retained.zip",parent,PARENT_ARCHIVE)
    save(out/"r1-replay.json",{"evidence":R1,"full_source_diagnostics":True,"direct_axioms":oldrows,"mcp_axioms":oldmp,"unchanged_first_module":True,"two_proof_bodies_only":True,"archive_bytes_verified":True,"source_bytes_verified":True,"input_drift":delta})
    print("QI_V627_R1_REPLAY",29,23,41,32,flush=True)
    return before,oldrows,oldmp

def build_import(root,f,dest,decls,rows):
    # The Lake import artifact, including its trace, is distinct from
    # the standalone direct proof artifact. Never import a failed build.
    mod=module(f)
    ole=root/".lake/build/lib/lean"/(mod.replace(".","/")+".olean")
    start=time.monotonic()
    logpath=dest/"lake-import.log"
    with logpath.open("x") as stream:
        try:
            proc=subprocess.run(["lake","-KLeanArgs=-DwarningAsError=true","-KLeanArgs=-DsorryAsError=true","build",mod],cwd=root,stdout=stream,stderr=subprocess.STDOUT,timeout=900)
            rc=proc.returncode
        except subprocess.TimeoutExpired:rc=124
    log=logpath.read_text(errors="replace");print(log,flush=True)
    ok=rc==0 and ole.is_file() and not re.search(SEVERITY,log)
    imported={};issues=[]
    if ok:
        names=[d["name"] for d in decls]
        test=dest/"import-audit.lean"
        test.write_text("import "+mod+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        irc,ilog,_=r.direct(root,test,dest/"import-audit.log")
        imported,issues=r.audit(ilog,NS,names)
        ok=irc==0 and not issues and not re.search(SEVERITY,ilog) and imported==rows
    result={"passed":bool(ok),"exit_code":rc,"seconds":time.monotonic()-start,"module":mod,"axioms":imported,"issues":issues,"olean_sha256":sha(ole) if ole.is_file() else None}
    save(dest/"lake-import.json",result)
    if not ok and ole.is_file():ole.unlink()
    return result

def direct_eval(root,src,decls,dest,olean):
    dest.mkdir(exist_ok=False)
    names=[d["name"] for d in decls]
    rc,log,dt=r.direct(root,src,dest/"direct.log",olean)
    rows,issues=r.audit(log,NS,names)
    ok=rc==0 and olean.is_file() and set(rows)==set(names) and not issues and not re.search(SEVERITY,log)
    result={"passed":bool(ok),"exit_code":rc,"seconds":dt,"axioms":rows,"issues":issues,"missing":sorted(set(names)-set(rows)),"olean_sha256":sha(olean) if olean.is_file() else None}
    save(dest/"direct.json",result)
    return result

def mcp_eval(root,src,decls,dest,dr,client):
    mp={};errors=[];diags={}
    for severity in ("error","warning"):
        try:
            ans=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":src,"timeout_s":180,"severity":severity}})
            save(dest/("mcp-diagnostics-"+severity+".json"),ans)
            d=r.structured(ans);diags[severity]=d
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"DIAGNOSTICS_"+severity)
        except Exception as e:errors.append([severity,str(e)])
    thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    for i,n in enumerate(thms):
        try:
            ans=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":src,"theorem_name":NS+n,"scan_source":False}})
            save(dest/f"mcp-verify-{i:02d}.json",ans)
            d=r.structured(ans);ax=r.normalized(d.get("axioms"))
            need(d.get("warnings")==[],"MCP_WARNINGS")
            mp[n]=ax
            need(dr["axioms"].get(n)==ax,"DIRECT_MCP_AXIOM_MISMATCH")
        except Exception as e:errors.append([n,str(e)])
    coverage={k:{"success":v.get("success"),"partial":v.get("partial"),"timed_out":v.get("timed_out"),"failed_dependencies":v.get("failed_dependencies")} for k,v in diags.items()}
    states=[dict(d,direct="standard_axioms_observed" if d["name"] in dr["axioms"] else "blocked_or_unobserved",mcp=("standard_axioms_observed" if d["name"] in mp else "blocked_or_unobserved") if d["kind"]=="theorem" else "not_individually_queried",mcp_diagnostic_coverage=coverage) for d in decls]
    save(dest/"declaration-observations.json",states)
    print("QI_V627_DECLARATION_OBSERVATIONS",src,json.dumps(states,ensure_ascii=False,sort_keys=True),flush=True)
    result={"axioms":mp,"errors":errors,"coverage":coverage,"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result)
    return result

def main():
    p=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):p.add_argument("--"+k,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_DRIFT")
    need(r.cmd(root,"git","show","-s","--format=%P",BASE).split()==[r.BASE,"7608fcfb123d2b463fbf6b48b76bd4f0d00bedaa"],"CANONICAL_PARENTS")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PINS")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CANONICAL_CACHE")
    extra_src=root/".lake/packages/mathlib"/(EXTRA.replace(".","/")+".lean")
    need(r.blob(extra_src.read_bytes())==EXTRA_BLOB,"STRICT_PSEUDOFUNCTOR_SOURCE")
    r1before,r1rows,r1mp=replay_failed_r1(root,candidate,out,c)
    retained_parent=out/"v626-independent-retained.zip"
    original=c.download_zip
    def use_retained(e,dest):
        need(e==PARENT_ARCHIVE and dest==retained_parent and dest.is_file() and sha(dest)==e["artifact_digest"],"R1_NESTED_PARENT_BYTES")
    c.download_zip=use_retained
    try:
        parent,old_inputs=replay(root,out,c)
    finally:
        c.download_zip=original
    retained_parent.unlink()
    # Reuse the fixed predecessor's exact import parser and limited recovery,
    # changing its input constants only AFTER historical replay is finished.
    parent_path=r.SOURCE
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=r.BLOB;r.PARENT_SOURCE_SHA=r.SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old_inputs["local_dependencies"]
    need(len(paths)==972 and set(paths)-set(olddeps)=={PARENT},"DEPENDENCY_CLOSURE")
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_DRIFT")
    need(set(external)==set(old_inputs["external_imports"])|{EXTRA},"EXTERNAL_IMPORT_DRIFT")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    import_paths={m:Path(plan["external_paths"][m]) for m in r.INHERITED_IMPORTS+[EXTRA]}
    need(all(sha(import_paths[k])==v for k,v in r.INHERITED_OLEANS.items()),"INHERITED_OLEAN_DRIFT")
    pa=out/"parent-audit.lean";parent_names=list(parent["axioms"])
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+r.NS+n+"\n" for n in parent_names))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    rows,issues=r.audit(log,r.NS,parent_names)
    need(rc==0 and not issues and not re.search(SEVERITY,log) and rows==parent["axioms"],"PARENT_AUDIT")
    save(out/"parent.json",{"axioms":rows,"seconds":dt,"lake_olean_sha256":sha(paths[PARENT][1]),"standalone_olean_sha256":PARENT_OLEAN})
    decls=[];sources=[]
    for i,(f,b,h,lines,nd,nt) in enumerate(FILES):
        raw=(candidate/f).read_bytes();txt=raw.decode()
        need(r.blob(raw)==b and hashlib.sha256(raw).hexdigest()==h and len(txt.splitlines())==lines,"CANDIDATE_IDENTITY:"+f)
        need(re.findall(r"(?m)^import (\S+)\s*$",txt)==([PARENT] if i==0 else [module(FILES[0][0]),EXTRA]),"CANDIDATE_IMPORTS")
        need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
        ds=inventory(txt,627);names=[d["name"] for d in ds]
        need(len(ds)==len(set(names))==nd and sum(d["kind"]=="theorem" for d in ds)==nt and names==re.findall(r"(?m)^#print axioms (selectedV627\w+)\s*$",txt),"CANDIDATE_INVENTORY")
        target=root/f;need(not target.exists(),"OVERWRITE_FORBIDDEN")
        with target.open("xb") as g:g.write(raw)
        decls.append(ds);sources.append(txt)
        save(out/f"inventory-{i}.json",ds)
    def snapshot():
        return {"sources":{f:sha(root/f) for f,*_ in FILES},"pins":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in import_paths.items()},"external_imports":sorted(external)}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old_inputs["pin_sha256"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1before.items() if k!="sources"},"R1_R2_INHERITED_INPUT_DRIFT")
    ds=[];dests=[];oles=[];ole_hashes=[];imports=[]
    for i,(f,*_) in enumerate(FILES):
        dest=out/f"module-{i}"
        ole=root/".lake/build/lib/lean"/(module(f).replace(".","/")+".olean")
        need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE");ole.parent.mkdir(parents=True,exist_ok=True)
        d=direct_eval(root,root/f,decls[i],dest,dest/"candidate.olean")
        imported=build_import(root,f,dest,decls[i],d["axioms"]) if d["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
        ds.append(d);imports.append(imported);dests.append(dest);oles.append(ole);ole_hashes.append(sha(ole) if ole.is_file() else None)
    save(out/"inputs-after-direct.json",snapshot())
    probe=None
    if not ds[0]["passed"] or not imports[0]["passed"]:
        # Preserve downstream diagnostics even if the exact module import failed.
        # The probe moves only the extra import; its results have no certification authority.
        probe="formal/KUOS/Architecture/QiC60SharedEdgeV627DiagnosticProbe.lean"
        target=root/probe;need(not target.exists(),"PROBE_OVERWRITE")
        combined=sources[0].replace("import "+PARENT+"\n","import "+PARENT+"\nimport "+EXTRA+"\n",1)+"\n"+sources[1].split("\n",2)[2]
        with target.open("x") as g:g.write(combined)
        pd=inventory(combined,627);save(out/"diagnostic-probe-inventory.json",pd)
        (out/"diagnostic-probe.lean").write_text(combined)
        dprobe=direct_eval(root,target,pd,out/"diagnostic-probe",out/"diagnostic-probe.olean")
    start=time.monotonic();ms=[];merrors=[];probe_result=None;client=None
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v627-R2","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        for i,(f,*_) in enumerate(FILES):
            ms.append(mcp_eval(root,f,decls[i],dests[i],ds[i],client))
        if probe is not None:
            probe_result=mcp_eval(root,probe,pd,out/"diagnostic-probe",dprobe,client)
    except Exception as e:merrors.append(str(e))
    finally:
        if client is not None:
            try:client.close()
            except Exception as e:merrors.append(str(e))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    after_direct=json.loads((out/"inputs-after-direct.json").read_text())
    after_oles=[sha(x) if x.is_file() else None for x in oles]
    drift={"before_to_direct":differences(before,after_direct),"direct_to_mcp":differences(after_direct,after),"import_oleans_before_mcp":ole_hashes,"import_oleans_after_mcp":after_oles}
    save(out/"input-stability-differences.json",drift)
    print("QI_V627_R2_INPUT_DRIFT",json.dumps(drift,sort_keys=True),flush=True)
    stable=before==after_direct==after and ole_hashes==after_oles
    preserved=all(ds[i]["axioms"].get(k)==v for i,a in enumerate(r1rows) for k,v in a.items()) and len(ms)==2 and all(ms[i]["axioms"].get(k)==v for i,a in enumerate(r1mp) for k,v in a.items())
    ok=all(d["passed"] for d in ds) and all(d["passed"] for d in imports) and len(ms)==2 and all(m["passed"] for m in ms) and not merrors and stable and preserved
    receipt={"status":"QI_V627_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"candidate_files":[{"path":f,"blob":b,"sha256":h,"lines":l,"declarations":nd,"theorems":nt} for f,b,h,l,nd,nt in FILES],"direct":ds,"mcp":ms,"mcp_seconds":time.monotonic()-start,"mcp_errors":merrors,"direct_axiom_count":sum(len(d["axioms"]) for d in ds),"mcp_theorem_count":sum(len(m["axioms"]) for m in ms),"input_stable":stable,"parent_independent_evidence":PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"parent_audit_count":len(rows),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"extra_import":EXTRA,"extra_import_blob":EXTRA_BLOB,"external_oleans":before["external_oleans"],"canonical_cache":CACHE,"diagnostic_probe_only":probe is not None,"diagnostic_probe_mcp":probe_result,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"EXACT_REINDEXING_AND_STRICT_PSEUDOFUNCTOR_GENUINE_C60_INCIDENCE","independent_ci":False,"merge_authority":False}
    receipt.update({"v627_r1_failure":R1,"r1_archive_bytes_verified":True,"r1_axioms_preserved":preserved,"r1_full_source_diagnostics":True,"lake_imports":imports,"input_drift":drift})
    for k in ("parent_failure_lineage","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):receipt[k]=parent[k]
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
