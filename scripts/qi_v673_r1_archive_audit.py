"""Post-certification byte audit. No Lean regeneration or merge authority."""
import hashlib, json, os, re, shutil, subprocess, tempfile, zipfile
from pathlib import Path

REPO="itakura-hidetoshi/KuuOS"
BASE="1ed442fbe647f3b99f1e81e2ded643d5a92f710e"
BASE_TREE="620c7e78b0e7650a23121411b39b963593bc7934"
HEAD="c8d5fbdeb75025ffda11e35ca47c2406066a5935"
TREE="22ee56bc1a4eb24d6ca539a16b75c980c592076e"
SB="16a92ebbbfee67cb344295ea12b2ac8e113ce108"
SB_TREE="2851a8109a3268e1932af5dacc509a9e14c1227e"
RUN,JOB,RUNNER,ART,SIZE=48902541964,150396987057,1000448638,16585192408,958263461
DIG="f4a2b7be793d5c8e62765b3e2291627a122f6844c9768648d1f08d132b6d569e"
SB_RUN,SB_JOB,SB_RUNNER,SB_ART,SB_SIZE=48898010529,150381487547,1000448629,16582820308,479127353
SB_DIG="ce511f28e2272de5de8a3df954906ad5b8708c35beec827b448ac3d5b6366263"
SOURCE=Path("formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean")
SRC="8bad7b679f179f54f14070c9c0e5bed32c9b0ab389b96ab2f925dc54587952ff"
BLOB="c2c9082b26e4c03fecc1acb1f362b5d81fa14d5f"
DIRECT="6071af6397b07bf34f7e08128e511b0046dfdc3707d666ea16b1591e5fd47214"
IMPORT="34ab0656ee577e0c84afa9baa203fa86dbd61d177bc2498b6defdef874ba7063"
PATCH="f30b0a2ec1c8d7549849e1420a06d43781e86b47a74934699f9192bbdde88655"
PATCH_PATH="qi-v673/codeai/aligned-interchange-witness-paths/candidate.diff"
PREFIX="qi-v673/"
AX={"Classical.choice","Quot.sound","propext"}
OUT=Path(os.environ["RUNNER_TEMP"])/"qi-v673-archive-audit"
OUT.mkdir(exist_ok=False)
def need(x, label):
    if not x: raise RuntimeError(label)
def save(n,obj):
    (OUT/n).write_text(json.dumps(obj,sort_keys=True,ensure_ascii=False,indent=2)+"\n")
def hashbytes(b): return hashlib.sha256(b).hexdigest()
def hashfile(p):
    with p.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()
def git(*args,cwd=None): return subprocess.check_output(["git",*args],cwd=cwd,text=True).strip()
def gh_json(path):
    return json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/{path}"]))
def bind(head,run,job,runner,artifact,size,dig):
    r=gh_json(f"actions/runs/{run}")
    a=gh_json(f"actions/artifacts/{artifact}")
    js=gh_json(f"actions/runs/{run}/attempts/1/jobs?per_page=100")["jobs"]
    found=[j for j in js if j["id"]==job]
    need(r["id"]==run and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","RUN_BIND")
    need(len(found)==1 and found[0]["head_sha"]==head and found[0]["runner_id"]==runner and found[0]["conclusion"]=="success","RUNNER_BIND")
    need(a["id"]==artifact and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+dig and not a["expired"],"ARTIFACT_BIND")
    return {"run":r,"artifact":a,"job":found[0]}
def manifest(z):
    infos=z.infolist()
    need(len(infos)==len({i.filename for i in infos}),"DUPLICATE_MEMBER")
    # Reading every member to EOF verifies CRC and yields its actual SHA-256.
    result={}
    for i in infos:
        with z.open(i) as f:
            h=hashlib.sha256();count=0
            while True:
                b=f.read(8*1024*1024)
                if not b: break
                h.update(b);count+=len(b)
        need(count==i.file_size,"MEMBER_SIZE:"+i.filename)
        result[i.filename]=h.hexdigest()
    return result
def q(z,n): return json.loads(z.read(PREFIX+n))
def stage(z,c):
    for n in ("direct","lake","mcp","mcp_import"):
        f="mcp-import" if n=="mcp_import" else n
        need(q(z,f+".json")==c[n] and c[n]["passed"],"STAGE:"+n)
    axes=c["mcp"]["axioms"]
    need(len(axes)==7 and axes==c["direct"]["axioms"]==c["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()),"AXIOMS")
    need(len(c["mcp"]["theorems"])==2 and c["mcp"]["theorems"]==c["mcp_import"]["theorems"] and all(axes[n]==v for n,v in c["mcp"]["theorems"].items()),"THEOREMS")
    need(c["input_stable"] and not c["mcp"]["errors"] and not c["mcp_import"]["errors"] and c["mcp"]["full_coverage"]==dict(failed_dependencies=[],partial=False,success=True,timed_out=False),"MCP")
    for n in ("direct","lake"):
        need(c[n]["issues"]==dict(duplicate=[],extra=[],forbidden={},missing=[]),"DIAGNOSTICS:"+n)
    need(c["direct"]["exit_code"]==c["lake"]["build_exit"]==c["lake"]["import_exit"]==0 and not c["lake"]["inherited_rebuilds"],"EXIT")
    inp=q(z,"inputs-before.json")
    need(inp==q(z,"inputs-after-mcp.json")==q(z,"inputs-after-direct.json") and len(inp["local"])==1019 and len(inp["external"])==121,"INPUTS")
    need(q(z,"after-mcp-differences.json")==q(z,"after-direct-differences.json")==[],"INPUT_DELTA")
    pa=q(z,"parent-audit.json")
    need(pa["declarations"]==453 and sum(len(v["axioms"]) for v in pa["results"].values())==453 and all(v["passed"] and all(set(a)<=AX for a in v["axioms"].values()) for v in pa["results"].values()),"PARENT_AXIOMS")
    for n in ("direct.log","lake-build.log","lake-import.log"):
        need(not re.search(r"(?m)^.*(?:error:|warning:|sorryAx)",z.read(PREFIX+n).decode()),"LEAN_DIAGNOSTICS:"+n)
    return axes,inp,pa
receipt=dict(status="HOLD",independent_head=HEAD,independent_tree=TREE,base=BASE,base_tree=BASE_TREE,independent_run=RUN,independent_artifact=ART,archive_sha256=DIG,sandbox_run=SB_RUN,sandbox_artifact=SB_ART,sandbox_archive_sha256=SB_DIG,source_blob=BLOB,source_sha256=SRC,merge_authority=False,lean_reexecuted=False)
try:
    need(os.environ["GITHUB_REPOSITORY"]==REPO and git("rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git("rev-parse","HEAD~1")==HEAD,"AUDIT_HEAD")
    need(git("rev-parse",HEAD+"^{tree}")==TREE and git("rev-parse",HEAD+"^")==SB and git("rev-parse",SB+"^{tree}")==SB_TREE and git("rev-parse",SB+"^")==BASE and git("rev-parse",BASE+"^{tree}")==BASE_TREE,"ANCESTRY")
    need(set(git("diff","--name-status",HEAD,"HEAD").splitlines())=={"A\tscripts/qi_v673_r1_archive_audit.py","A\t.github/workflows/qi-v673-r1-archive-audit.yml"},"AUDIT_SCOPE")
    need(git("hash-object",str(SOURCE))==BLOB and hashfile(SOURCE)==SRC,"SOURCE_BIND")
    i=bind(HEAD,RUN,JOB,RUNNER,ART,SIZE,DIG);s=bind(SB,SB_RUN,SB_JOB,SB_RUNNER,SB_ART,SB_SIZE,SB_DIG)
    need(RUNNER!=SB_RUNNER,"RUNNER_INDEPENDENCE")
    save("github-binding.json",{"independent":i,"sandbox":s})
    p=Path(os.environ["RUNNER_TEMP"])/"v673-independent-audit-source.zip"
    with p.open("wb") as f:
        subprocess.run(["gh","api",f"repos/{REPO}/actions/artifacts/{ART}/zip"],stdout=f,check=True)
    need(p.stat().st_size==SIZE and hashfile(p)==DIG,"OUTER_ZIP_HASH")
    with zipfile.ZipFile(p) as z:
        m=manifest(z)
        save("independent-members.json",m)
        c=q(z,"independent.json")
        need(c["status"]=="QI_V673_R1_INDEPENDENT_LEAN_GREEN" and c["head"]==HEAD and c["tree"]==TREE and c["base"]==BASE and c["base_tree"]==BASE_TREE and c["run"]==RUN and c["source_blob"]==BLOB and c["source_sha256"]==SRC and c["independent_ci"] and not c["merge_authority"] and not c["candidate_regenerated"] and c["codeai_admitted"] and not c["codeai_reexecuted"],"INDEPENDENT_RECEIPT")
        checks=c["independent_checks"]
        need(len(checks)==8 and all(v is True for v in checks.values()) and checks==q(z,"independent-checks.json"),"INDEPENDENT_CHECKS")
        need(c["runner"]==q(z,"runner-binding.json") and c["runner"]["independent_runner"]==RUNNER and c["runner"]["sandbox_runner"]==SB_RUNNER and c["runner"]["distinct"],"RUNNER_RECEIPT")
        axes,inp,pa=stage(z,c)
        raw=z.read(PREFIX+"candidate-source.lean")
        need(raw==SOURCE.read_bytes() and m[PREFIX+"candidate-source.lean"]==SRC and m[PREFIX+"candidate.olean"]==DIRECT and m[PREFIX+"import.olean"]==IMPORT,"INDEPENDENT_BYTES")
        sp=Path(os.environ["RUNNER_TEMP"])/"v673-sandbox-audit-source.zip"
        with z.open("v673-r1-sandbox.zip") as src,sp.open("wb") as dst: shutil.copyfileobj(src,dst,8*1024*1024)
        need(sp.stat().st_size==SB_SIZE and hashfile(sp)==SB_DIG,"SANDBOX_ZIP_HASH")
        with zipfile.ZipFile(sp) as sz:
            sm=manifest(sz)
            save("sandbox-members.json",sm)
            sa=q(z,"sandbox-archive-audit.json")
            need(len(sm)==200 and sa["sha256"]==SB_DIG and sa["artifact"]==SB_ART and sa["member_sha256"]==sm and sa["crc_count"]==200,"SANDBOX_ARCHIVE_BIND")
            sc=q(sz,"sandbox.json")
            need(sc["status"]=="QI_V673_R1_SANDBOX_GREEN" and sc["head"]==SB and sc["tree"]==SB_TREE and sc["base"]==BASE and sc["base_tree"]==BASE_TREE and sc["run"]==SB_RUN and sc["source_blob"]==BLOB and sc["source_sha256"]==SRC and not sc["independent_ci"] and not sc["merge_authority"],"SANDBOX_RECEIPT")
            sa2,si,spa=stage(sz,sc)
            need(sa2==axes and si==inp and spa["results"]==pa["results"],"CROSS_RUN_AUDIT")
            need(sz.read(PREFIX+"candidate-source.lean")==raw and sm[PREFIX+"candidate.olean"]==DIRECT and sm[PREFIX+"import.olean"]==IMPORT,"CROSS_RUN_OLEAN_BYTES")
            need(sm[PATCH_PATH]==PATCH,"PATCH_HASH")
            patch=sz.read(PATCH_PATH)
            with tempfile.TemporaryDirectory() as work:
                w=Path(work); (w/"patch.diff").write_bytes(patch)
                git("init","-q",cwd=w);git("apply","--check","patch.diff",cwd=w);git("apply","patch.diff",cwd=w)
                need((w/SOURCE).read_bytes()==raw and git("hash-object",str(SOURCE),cwd=w)==BLOB,"PATCH_REPLAY")
            need(sa["prior_failure_sha256"]=="658313a7e7ede65ab5e0fa98ded0e132520e1dcf162ea459a6bbfccd4822733d" and c["historical_parent_failure_replayed"],"FAILURE_LINEAGE")
            for n in ("independent.json","independent-checks.json","runner-binding.json","binary-observations.json","exact-patch-replay.json","sandbox-archive-audit.json","inventory.json","parent-audit.json","mcp.json","mcp-import.json","direct.json","lake.json","inputs-before.json"):
                (OUT/n).write_bytes(z.read(PREFIX+n))
            (OUT/"sandbox.json").write_bytes(sz.read(PREFIX+"sandbox.json"))
            (OUT/"candidate-source.lean").write_bytes(raw)
            (OUT/"candidate.diff").write_bytes(patch)
        receipt.update(status="QI_V673_R1_ARCHIVE_AUDIT_GREEN",independent_crc_count=len(m),sandbox_crc_count=len(sm),independent_receipt_sha256=m[PREFIX+"independent.json"],patch_sha256=PATCH,patch_replayed=True,axioms=axes,parent_declarations=453,local_inputs=1019,external_inputs=121,independent_checks=checks,direct_olean_sha256=DIRECT,import_olean_sha256=IMPORT,source_and_olean_bytes_equal=True,audit_head=os.environ["GITHUB_SHA"],audit_run=int(os.environ["GITHUB_RUN_ID"]))
except Exception as exc:
    receipt["obstruction"]=repr(exc)
finally:
    save("audit-receipt.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
raise SystemExit(0 if receipt["status"]=="QI_V673_R1_ARCHIVE_AUDIT_GREEN" else 2)
