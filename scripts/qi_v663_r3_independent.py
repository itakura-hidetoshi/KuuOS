#!/usr/bin/env python3
"""Qi v6.63 independent certification of the exact R3 archived source.
Fresh runner, fixed canonical dependencies, no candidate resynthesis.
The validation branch never grants merge authority."""
import argparse,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
T=Path(os.environ["RUNNER_TEMP"])
HIST=T/"v663-history"
sys.path.insert(0,str(HIST/"scripts"))
import qi_v663_r3_codeai_sandbox as h
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX
BASE=h.BASE
TREE=h.TREE
SOURCE=h.SOURCE
MOD=h.MOD
NS=h.NS
FORMAL="1ab6aaacb6145ef99becd271e32f03f69db52c6f"
FORMAL_TREE="4328b3891e0a42957e801ab729c6488215447d2e"
SB_HEAD="a69fbe78ccb1866f77d99f0a03986231712cf6ce"
SB_TREE="1ebaae87bb7258c3847ee537ddf77eb1257fee8c"
SB_RUN=48535017644
SB_JOB=149111959580
SB_ART=16403075878
SB_SIZE=202136729
SB_DIG="8a9a4b1436b99571665d8ece3aeb683cdd1644a738675e2a5615da3c7f73f275"
BLOB="742e9f71a83ca022b0567db0c89ac2fea9906640"
SRC_SHA="885cb9f68d950763e5e8cab6c46b0941f376d3d16f65340fc4ac02558c39ffce"
DIRECT="e255ec397db9f3af386980da68d5deeaf02e874450fdc29781f9939eb0aac31f"
IMPORT="a66afa8bf243ec2137a467a34a0dd6444e2a30adcea6bacd80b3b240f4805e10"
R3_SCRIPT="5f66e7d39ef9495dfe9566c6ebd8f3149a985f1b"
FIXED={
 "sandbox.json":"362058b55d6e89ac02da0516b6baebe7ec4623892c4340f6337586089cf78850",
 "candidate-source.lean":SRC_SHA,
 "original-source.lean":h.SOURCE_SHA,
 "mcp-full.json":"57042c4a15555c60b2030e7414d429d7d442a088a5f6e1008241e684f8479581",
 "mcp.json":"63052278a701359ed89d84ce73b4cf953b3d1a04f5bf2c10a310c372293147f5",
 "inventory.json":"897b5af43599a9b32eb3adf124ab0ff5df0f824df195b7c892d3273ebdb1317e",
 "declaration-observations.json":"c3ceac147a44f32111a36d1e1ba9e6595a1cd564d2084a67b8ce1db0f4f23c76",
 "inputs-before.json":"ea7bba20914ac0892d17cbdb04c824ce527141ae80bec9385fdaae126a2c3d76",
 "inputs-after-mcp.json":"ea7bba20914ac0892d17cbdb04c824ce527141ae80bec9385fdaae126a2c3d76",
 "inputs-after-direct.json":"ea7bba20914ac0892d17cbdb04c824ce527141ae80bec9385fdaae126a2c3d76",
 "parent-batch.json":"e74ede04042e7aa9488d7e0e9904e90ceadf6c5a3e6e6ea4c251769cfa9e94ee",
 "repair-selection.json":"cc5346ed5cd96c3d7aeda7132e9ff841735bc13be32515087aabf49b7bd37c40",
 "codeai/synthesis-receipt.json":"5aa79787c040e5a1e4dca04a8672394ce9e92cbc142e285a209d82040e56ec51",
 "codeai/explicit-physical-decidable-filter/candidate.diff":"a2589d739f1adab8945c8c1ad31687375bb0f73e7e80e8b7664055f16a539391",
 "candidate.olean":DIRECT,"import.olean":IMPORT,
 "r1-failure-replay.json":"0b4815e8f8ab6b385a7840335319269d26c899e37163660de881600d2cd0f7f4",
 "r2-failure-replay.json":"198457582f93216522ef05763ed808dd79e8b134e267bfd27c39c676a97b331b",
 "parent-archive.json":"73b0ecd6660a9abcf9b6363cb5be5f255238e3a1b89fde536dc94e5495c191f9"
}
def historical_binding():
    need(cmd(HIST,"git","rev-parse","HEAD")==SB_HEAD and cmd(HIST,"git","rev-parse","HEAD^{tree}")==SB_TREE,"R3_HISTORY")
    need(blob(HIST/"scripts/qi_v663_r3_codeai_sandbox.py")==R3_SCRIPT,"R3_HARNESS")
    need(blob(HIST/SOURCE)==h.BLOB and sha(HIST/SOURCE)==h.SOURCE_SHA,"ORIGINAL_HISTORY")

def prepare():
    historical_binding()
    p=T/"v663-r3.zip";need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"R3_TRANSPORT")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==91 and z.testzip() is None,"R3_TRANSPORT_CRC")
        for n in ("v663-r2.zip","v663-r2-run.json","v663-r2-jobs.json","v663-r2-artifact.json","v663-r2-job.log"):
            dest=T/n;need(not dest.exists(),"R3_TRANSPORT_FRESH:"+n)
            with z.open(n) as f,dest.open("xb") as g:shutil.copyfileobj(f,g,1024*1024)
    h.prepare_r2_parent()

def runner_binding(out,head):
    r=read(T/"v663-r3-run.json");a=read(T/"v663-r3-artifact.json")
    j=next(v for v in read(T/"v663-r3-jobs.json")["jobs"] if v["id"]==SB_JOB)
    need(r["id"]==SB_RUN and r["head_sha"]==SB_HEAD and r["status"]=="completed" and r["conclusion"]=="success","R3_RUN")
    need(j["head_sha"]==SB_HEAD and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"] if 1<=v["number"]<=12),"R3_JOB")
    need(a["id"]==SB_ART and a["workflow_run"]["head_sha"]==SB_HEAD and a["workflow_run"]["id"]==SB_RUN and a["size_in_bytes"]==SB_SIZE and a["digest"]=="sha256:"+SB_DIG and not a["expired"],"R3_ART")
    cur=read(T/"v663-independent-jobs.json")["jobs"]
    runid=int(os.environ["GITHUB_RUN_ID"]); job=next(v for v in cur if v["name"]=="independent" and v["head_sha"]==head)
    need(job["run_id"]==runid and runid!=SB_RUN and job["id"]!=SB_JOB and job["status"]=="in_progress","INDEPENDENT_JOB")
    need(isinstance(j["runner_id"],int) and j["runner_id"]>0 and isinstance(job["runner_id"],int) and job["runner_id"]>0 and j["runner_id"]!=job["runner_id"],"DISTINCT_RUNNER")
    result=dict(sandbox_run=SB_RUN,sandbox_job=SB_JOB,sandbox_runner=j["runner_id"],independent_run=runid,independent_job=job["id"],independent_runner=job["runner_id"],distinct=True)
    save(out/"runner-binding.json",result);print("QI_V663_DISTINCT_RUNNER",json.dumps(result),flush=True)
    return result

def archive(out,raw,ds,head):
    rb=runner_binding(out,head)
    p=T/"v663-r3.zip";need(p.stat().st_size==SB_SIZE and sha(p)==SB_DIG,"R3_BYTES")
    pref="qi-v663/";label="explicit-physical-decidable-filter"
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==91 and z.testzip() is None,"R3_CRC")
        q=lambda n:json.loads(z.read(pref+n))
        need(all(digest(z.read(pref+n))==v for n,v in FIXED.items()),"R3_FIXED_MEMBERS")
        cert=q("sandbox.json");mp=q("mcp.json");axes=mp["axioms"];th=[d["name"] for d in ds if d["kind"]=="theorem"];names=[d["name"] for d in ds]
        need(cert["status"]=="QI_V663_R3_SANDBOX_GREEN" and cert["head"]==SB_HEAD and cert["tree"]==SB_TREE and cert["run"]==SB_RUN and cert["base"]==BASE and cert["base_tree"]==TREE and cert["source_blob"]==BLOB and cert["source_sha256"]==SRC_SHA and cert["declarations"]==44 and cert["theorems"]==22 and cert["input_stable"] and cert["codeai_admitted"] and cert["preserved_r2_axioms"]==41 and not cert["candidate_regenerated"] and not cert["independent_ci"] and not cert["merge_authority"],"R3_CERT")
        need(raw==z.read(pref+"candidate-source.lean")==z.read(pref+"codeai/"+label+"/candidate-source.lean")==z.read(pref+"codeai/isolated-"+label+"/"+str(SOURCE)) and digest(raw)==SRC_SHA and ds==q("inventory.json"),"R3_EXACT_SOURCE")
        original=z.read(pref+"original-source.lean");need(original==(HIST/SOURCE).read_bytes() and digest(original)==h.SOURCE_SHA,"R3_ORIGINAL")
        need(cert["mcp"]==mp and mp["passed"] and cert["direct"]["passed"] and cert["lake"]["passed"] and cert["mcp_import"]["passed"] and mp["errors"]==[] and set(axes)==set(names) and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()) and set(mp["theorems"])==set(th),"R3_AXES")
        full=structured(q("mcp-full.json"));aa,issues=audit("\n".join(x["message"] for x in full["items"]),NS,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in full["items"]),"R3_FULL_MCP")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"));need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==mp["theorems"][n],"R3_INDIVIDUAL:"+n)
        ob=q("declaration-observations.json");need(len(ob)==44 and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in ob),"R3_OBSERVED")
        ins=q("inputs-before.json");need(ins==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and q("after-mcp-differences.json")==q("after-direct-differences.json")==[] and len(ins["local"])==1009 and len(ins["external"])==121,"R3_INPUTS")
        need(q("parent-batch.json")["passed"] and q("parent-batch.json")["results"]==cert["parent_audit"] and q("parent-batch.json")["declarations"]==232,"R3_PARENT_BATCH")
        need(cert["direct"]["olean_sha256"]==DIRECT and cert["lake"]["olean_sha256"]==IMPORT and cert["lake"]["inherited_rebuilds"]==[],"R3_OLEAN")
        native=q("codeai/synthesis-receipt.json");need(all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"R3_CODEAI_AUTHORITY")
        sel=q("repair-selection.json");port=q("codeai/portfolio.json")
        need(sel["status"]=="SOURCE_MCP_GREEN" and sel["selected"]==label and sel["preserved_r2_axioms"]==41 and not sel["merge_authority"] and port["status"]=="ADMITTED_NOT_CERTIFIED" and len(port["candidates"])==1 and port["candidates"][0]["source_blob"]==BLOB and port["candidates"][0]["source_sha256"]==SRC_SHA,"R3_SELECTION")
        need(digest(z.read("v663-r2.zip"))==h.R2_DIG,"R3_R2_NESTED")
        r1cert=q("r1-failure-replay.json");r2cert=q("r2-failure-replay.json");parentcert=q("parent-archive.json")
        need(cert["r1_failure_replay"]==r1cert and cert["r2_failure_replay"]==r2cert and all(axes[k]==v for k,v in r2cert["preserved_axioms"].items()),"R3_HISTORY_CERT")
        patch=z.read(pref+"codeai/"+label+"/candidate.diff")
        hashes={n:digest(z.read(n)) for n in ns}
    work=out/"archived-patch-replay";work.mkdir();write(work/SOURCE,original)
    diff=out/"archived-codeai.diff";write(diff,patch)
    subprocess.run(["git","init","-q"],cwd=work,check=True)
    subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
    subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
    need((work/SOURCE).read_bytes()==raw and blob(work/SOURCE)==BLOB,"ARCHIVED_PATCH_EXACT")
    save(out/"sandbox-archive-audit.json",dict(status="EXACT_R3_SANDBOX_GREEN_REOBSERVED",head=SB_HEAD,tree=SB_TREE,run=SB_RUN,job=SB_JOB,artifact=SB_ART,sha256=SB_DIG,member_sha256=hashes,crc_count=91,source_blob=BLOB,source_sha256=SRC_SHA,axioms=axes,structured_mcp_count=23,runner=rb,archived_patch_replayed=True,codeai_reexecuted=False))
    return cert,ins,original,r1cert,r2cert,parentcert

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,formal_head=FORMAL,formal_tree=FORMAL_TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=SRC_SHA,independent_ci=False,merge_authority=False,candidate_regenerated=False,codeai_reexecuted=False)
    try:
        historical_binding()
        need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==FORMAL and cmd(CUR,"git","rev-parse","HEAD^^")==BASE and cmd(CUR,"git","rev-parse",FORMAL+"^{tree}")==FORMAL_TREE,"INDEPENDENT_PARENT")
        need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_BINDING")
        need(cmd(CUR,"git","diff","--name-status",BASE,FORMAL)=="A\t"+str(SOURCE),"FORMAL_SCOPE")
        need(set(cmd(CUR,"git","diff","--name-status",FORMAL,head).splitlines())=={"A\tscripts/qi_v663_r3_independent.py","A\t.github/workflows/qi-v663-r3-independent.yml"},"VALIDATION_SCOPE")
        raw=(CUR/SOURCE).read_bytes();txt=raw.decode();need(blob(CUR/SOURCE)==BLOB and digest(raw)==SRC_SHA,"FIXED_SOURCE")
        ds=h.inventory(txt);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
        write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds);receipt.update(declarations=len(ds),theorems=len(th))
        sb,expected,original,r1cert,r2cert,parentcert=archive(out,raw,ds,head)
        receipt["runner"]=read(out/"runner-binding.json")
        origds=h.inventory(original.decode())
        r1=h.replay_r1(out,original,origds);need(r1==r1cert,"R1_REPLAY_MATCH")
        r2,_,_=h.replay_r2(out,original,origds,r1);need(r2==r2cert,"R2_REPLAY_MATCH")
        want,axes,r1archive=h.parent_archive(root,out);need(read(out/"parent-archive.json")==parentcert,"R3_PARENT_ARCHIVE_MATCH")
        h.restore_missing(root,out,want,r1archive)
        current,delta=snapshot(root,want)
        need(current==expected and len(current["local"])==1009 and len(current["external"])==121,"EXACT_R3_INPUTS")
        save(out/"inputs-before.json",current);save(out/"canonical-versus-historical-inputs.json",delta)
        parent=h.parent_batch(root,out,axes);need(parent==sb["parent_audit"],"INDEPENDENT_PARENT_AXES")
        receipt["parent_audit"]=parent;receipt.update(r1_reobserved=True,r2_reobserved=True,r3_reobserved=True,preserved_r2_axioms=41,codeai_admitted=True)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
        write(root/SOURCE,raw)
        mp=h.evaluate_mcp(root,ds,txt,out);receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and mp["axioms"]==sb["mcp"]["axioms"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"INDEPENDENT_SOURCE_MCP")
        dst=out/"candidate.olean";rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct;need(direct["passed"],"INDEPENDENT_DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(want["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and not h.BAD.search(log+"\n"+il) and ole.is_file() and MOD in built and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"INDEPENDENT_LAKE")
        individual=h.evaluate_import_mcp(root,ds,out,mp,ole,raw);receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"];mp["errors"]+=individual["errors"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th) and mp["theorems"]==sb["mcp"]["theorems"]
        save(out/"mcp.json",mp)
        obs=read(out/"source-declaration-observations.json")
        for row in obs:row["individual"]=mp["theorems"].get(row["name"])
        save(out/"declaration-observations.json",obs)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        need(receipt["input_stable"] and mp["passed"],"INDEPENDENT_FINAL")
        checks=dict(direct_olean_equal=direct["olean_sha256"]==DIRECT,import_olean_equal=la["olean_sha256"]==IMPORT,axioms_equal=mp["axioms"]==sb["mcp"]["axioms"]==direct["axioms"]==la["axioms"],individual_axioms_equal=mp["theorems"]==sb["mcp"]["theorems"],prior_failure_replays=True)
        receipt["independent_checks"]=checks;save(out/"independent-checks.json",checks)
        need(checks["axioms_equal"] and checks["individual_axioms_equal"],"INDEPENDENT_AXES")
        receipt["status"]="QI_V663_R3_INDEPENDENT_LEAN_GREEN";receipt["independent_ci"]=True
    except Exception as e:
        receipt["obstruction"]=repr(e);print("QI_V663_INDEPENDENT_HOLD",repr(e),flush=True)
    finally:
        save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V663_R3_INDEPENDENT_LEAN_GREEN" else 2

if __name__=="__main__":
    if sys.argv[1:]==["--prepare-r3-parent"]:prepare()
    else:sys.exit(main())
