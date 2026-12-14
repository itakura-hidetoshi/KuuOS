#!/usr/bin/env python3
"""Replay the exact v0.11 construction without a source or receipt-label repair.
No new proof or research admission. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v684-packet-v011"
A=T/"qi-v684-packet-v011-independent"
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
ORIG="fcff7997ac5972f4875f2016edca8e314b5055df"
ORIG_TREE="ebc332da6521ffd902ac82609395260f58afec9a"
ORIG_RUN=49245824365
ORIG_JOB=151503357487
ORIG_ARTIFACT=16732310257
ORIG_ZIP="8f8272296245254db54f363ba50743346fe7e9288fa79858d19bc24c5a1be3e2"
ORIG_MAP="4d5f1a628a630566697fbd9a9d46e080a9426e183d8e90b633478b2e98dd7aca"
ORIG_EXACT_MAP="adbb7202c41beed70e3dcaa496d71d81318bb8451f0d940dd5b946f146eba3c3"
ORIG_RECEIPT="9cc62e3128fbadd11e0f0ffb29fb4d7fe4adb738309cb686624bbaa1a4753454"
PACKET="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
PINNED={
"scripts/qi_v684_current_kernel_packet_v011_r1.py":"fa46ed9ded623ea110022e98f474c7014c965617",
"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py":"8004bc7b94c654b6928a9ac1de45771cae5bd25c",
"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py":"6c3a1f70f587ad33dac8d5a24a833ad0411ad333",
".github/workflows/qi-v684-kernel-packet-v011-r1.yml":"17ec14203ad95f10f3c1cbf3ce71d10e156ecd4a"}
ADDED={"scripts/qi_v684_kernel_packet_v011_independent_r1.py",".github/workflows/qi-v684-kernel-packet-v011-independent-r1.yml","research/qi/v684-r1/v011-construction-local-byte-audit.json"}
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete")}
API_FIELDS={"run":("id","head_sha","head_branch","run_attempt","status","conclusion","event","workflow_id"),"artifact":("id","name","size_in_bytes","digest","workflow_run"),"job":("id","run_id","head_sha","head_branch","run_attempt","status","conclusion","runner_id")}
def need(ok,why):
    if not ok: raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(Path(p).read_bytes())
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def save(n,o):
    with (A/n).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def main(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical root")
    head=git(proposal,"rev-parse","HEAD")
    need(head==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse",head+"^")==ORIG and git(proposal,"rev-parse",ORIG+"^{tree}")==ORIG_TREE,"replay parent")
    need(set(git(proposal,"diff","--name-status",ORIG,head).splitlines())=={"A\t"+p for p in ADDED},"append-only isolated delta")
    need(not git(proposal,"status","--porcelain","--untracked-files=no"),"proposal unchanged")
    for p,h in PINNED.items():need(git(proposal,"rev-parse",ORIG+":"+p)==h==git(proposal,"hash-object",p),"exact original source "+p)
    r=read(A/"original-run.json");a=read(A/"original-artifact.json");js=read(A/"original-jobs.json")["jobs"]
    need(r["id"]==ORIG_RUN and r["head_sha"]==ORIG and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"original run")
    need(len(js)==1,"original job inventory");j=js[0]
    need(j["id"]==ORIG_JOB and j["run_id"]==ORIG_RUN and j["head_sha"]==ORIG and j["run_attempt"]==1 and j["status"]=="completed" and j["conclusion"]=="success" and isinstance(j["runner_id"],int) and j["runner_id"]>0 and j["runner_name"] and all(x["conclusion"]=="success" for x in j["steps"]),"original actual runner")
    need(a["id"]==ORIG_ARTIFACT and a["workflow_run"]["id"]==ORIG_RUN and a["workflow_run"]["head_sha"]==ORIG and a["size_in_bytes"]==286956 and a["digest"]=="sha256:"+ORIG_ZIP and a["expired"] is False,"original artifact")
    rid=int(os.environ["GITHUB_RUN_ID"]);att=int(os.environ["GITHUB_RUN_ATTEMPT"])
    rr=read(A/"replay-run.json");ks=read(A/"replay-jobs.json")["jobs"]
    need(rr["id"]==rid!=ORIG_RUN and rr["head_sha"]==head and rr["run_attempt"]==att==1 and len(ks)==1,"replay run")
    k=ks[0]
    need(k["name"]=="independent" and k["run_id"]==rid and k["run_attempt"]==att and k["head_sha"]==head and k["id"]!=ORIG_JOB and isinstance(k["runner_id"],int) and k["runner_id"]>0 and k["runner_id"]!=j["runner_id"] and k["runner_name"] and k["runner_name"]!=j["runner_name"] and k["started_at"]>=j["completed_at"],"actual distinct runner")
    p=T/"qi-v684-v011-original.zip"
    need(p.stat().st_size==286956 and sha(p.read_bytes())==ORIG_ZIP,"original ZIP bytes")
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==44 and z.testzip() is None,"all CRC members")
        mm={n:sha(z.read(n)) for n in names}
        need(dg(mm)==ORIG_MAP,"original member map")
        need({p.relative_to(E).as_posix() for p in E.rglob("*") if p.is_file()}==set(names),"same output inventory")
        api=[n for n in names if n in ("main-ref.json","main-ref-after.json") or n.endswith(("-artifact.json","-run.json","-job.json"))]
        exact={n:mm[n] for n in sorted(set(names)-set(api))}
        need(len(api)==13 and len(exact)==31 and dg(exact)==ORIG_EXACT_MAP,"exact output inventory")
        stable={}
        for n in api:
            x=json.loads(z.read(n));y=read(E/n)
            if n in ("main-ref.json","main-ref-after.json"):
                need(x["ref"]==y["ref"]=="refs/heads/main" and x["object"]["sha"]==y["object"]["sha"]==BASE,"main identity "+n)
                stable[n]={"ref":x["ref"],"sha":BASE}
            else:
                kind=n.rsplit("-",1)[-1][:-5];fields=API_FIELDS[kind]
                need(all(x[f]==y[f] for f in fields),"API identity "+n)
                if kind=="artifact":need(x["expired"] is False and y["expired"] is False,"unexpired input")
                stable[n]={f:x[f] for f in fields}
        compared={};mismatches=[]
        for n,h in exact.items():
            b=(E/n).read_bytes()
            if sha(b)!=h or b!=z.read(n):mismatches.append({"member":n,"expected":h,"actual":sha(b)})
            else:compared[n]=h
        save("exact-replay-comparison.json",{"matches":compared,"mismatches":mismatches,"required_count":31,"normalization_used":False})
        need(not mismatches and len(compared)==31,"all 31 outputs exact including receipt")
        before=json.loads(z.read("packet-construction-receipt.json"));after=read(E/"packet-construction-receipt.json")
        need(before==after and after["receipt_digest"]==ORIG_RECEIPT==dg({q:v for q,v in after.items() if q!="receipt_digest"}) and after["status"]=="QI_V684_CURRENT_KERNEL_PACKET_V011_R1_GREEN","identical construction receipt")
        packet=read(E/"current-kernel-packet-v0_11-r1.json")
        need(dg(packet)==PACKET and len(packet["observations"])==76 and len(packet["prior_v010_names"])==68 and all(packet[q] is False for q in NO),"unchanged v0.11 packet")
        provider=read(E/"synthetic-provider-boundary.json")
        need(provider["synthetic_review_assertions"] is True and provider["external_model_called"] is False and provider["provider_calls"]==1 and provider["candidate_count"]==0 and provider["boundary_status"]=="HOLD" and after["refusal_count"]==11 and after["packet_gate_independent_ci"] is False and all(after[q] is False for q in NO),"no research authority")
        q=read(E/"subject-current-recall-5.json")
        need(q["lexical_receipt"]["status"]=="HOLD_NO_DATA" and q["status"]=="HOLD_LEXICAL_RECALL" and not q["matched_observations"] and not q["without_kernel_observation"],"preserve commutation-context NO_DATA")
        save("original-member-map.json",mm);save("exact-replay-map.json",compared);save("api-identity-comparison.json",stable)
    out=dict(status="QI_V684_V011_CONSTRUCTION_MECHANISM_INDEPENDENT_R1_GREEN",source_head=BASE,source_tree=TREE,packet_digest=PACKET,construction_run=ORIG_RUN,construction_job=ORIG_JOB,construction_runner=j["runner_id"],construction_head=ORIG,construction_artifact=ORIG_ARTIFACT,construction_receipt_digest=ORIG_RECEIPT,replay_run=rid,replay_job=k["id"],replay_runner=k["runner_id"],replay_head=head,distinct_actual_runner=True,exact_output_count=31,exact_output_sha256=compared,api_identity_count=13,api_identity_digest=dg(stable),receipt_exact_equal=True,source_repair_performed=False,selected_count=76,old_count=68,new_count=8,synthetic_provider_calls=1,external_model_called=False,packet_gate_independent_ci=True,**NO)
    out["receipt_digest"]=dg(out);save("mechanism-independent-receipt.json",out);print("QI_V684_V011_INDEPENDENT",out["receipt_digest"],flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:3]])
    except Exception as exc:
        save("failure.json",dict(status="HOLD",obstruction=repr(exc),packet_gate_independent_ci=False,**NO));raise
