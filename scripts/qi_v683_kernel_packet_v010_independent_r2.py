#!/usr/bin/env python3
"""Independent replay of R1 with one explicitly audited status-label correction.
No changes to packet data or research gates. No new proof or research admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v683-packet-v010"
A=T/"qi-v683-packet-v010-independent"
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
ORIG="452ea931ec0110a4fdd34b6536d601db084d7b37"
ORIG_TREE="49a8a5e5ec7e23a869bdcf6c21e13fcbec05b8db"
ORIG_RUN=49195851992
ORIG_JOB=151341501625
ORIG_RUNNER=1000449582
ORIG_ARTIFACT=16710038545
ORIG_ZIP="9ddfbeb0f307fa6d7ff73f96369d7c9721be19c37c6c2f5dac9839a53fe3675a"
ORIG_MAP="183f0eb9646ee3989427ac3ee65c7bb628806e7304eedfd5117bca3799276cb5"
ORIG_EXACT_MAP="c365d6d8189c6be1e13dddc2fba4e61b645cf1b304466fcb732ad4cda44d0204"
ORIG_RECEIPT="8d0e012a58847580e3d766759baea8d4682d8d07505d579ca95052b91904be1d"
REPAIRED_RECEIPT="c23fbf1f27052ed06039bf1e5392c88451e466ed3812b9346468f663952e62ef"
PACKET="eb3374fb8c1f924a5964151e1050ac6e2d7484f079a7c9cd13eeb7779092bac7"
OLD="QI_V683_CURRENT_KERNEL_PACKET_V09_R1_GREEN"
NEW="QI_V683_CURRENT_KERNEL_PACKET_V010_R2_GREEN"
SCRIPT1="scripts/qi_v683_current_kernel_packet_v010_r1.py"
SCRIPT2="scripts/qi_v683_current_kernel_packet_v010_r2.py"
SELF="scripts/qi_v683_kernel_packet_v010_independent_r2.py"
WORKFLOW=".github/workflows/qi-v683-kernel-packet-v010-independent-r2.yml"
API_FIELDS={
    "run":("id","head_sha","head_branch","run_attempt","status","conclusion","event","workflow_id"),
    "artifact":("id","name","size_in_bytes","digest","workflow_run"),
    "job":("id","run_id","head_sha","head_branch","run_attempt","status","conclusion","runner_id"),
}
NO_AUTHORITY={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete")}
def need(ok,why):
    if not ok: raise ValueError("HOLD: "+why)
def dg(o):return hashlib.sha256(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def save(name,o):
    with (A/name).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def verify_receipt(r,pin):
    need(r["receipt_digest"]==pin==dg({k:v for k,v in r.items() if k!="receipt_digest"}),"receipt digest")
def main(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical root")
    head=git(proposal,"rev-parse","HEAD")
    need(head==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse",head+"^")==ORIG and git(proposal,"rev-parse",ORIG+"^{tree}")==ORIG_TREE,"replay parent and tree")
    diff=git(proposal,"diff","--name-status",ORIG,head).splitlines()
    need(set(diff)=={"A\t"+p for p in (SCRIPT2,SELF,WORKFLOW)},"append-only isolated delta")
    original=(proposal/SCRIPT1).read_bytes()
    repaired=(proposal/SCRIPT2).read_bytes()
    need(git(proposal,"hash-object",SCRIPT1)=="f9b53e1a3cd64db4ecf789cebc399b98f23d8507" and original.count(OLD.encode())==1 and original.replace(OLD.encode(),NEW.encode())==repaired,"only status label correction")
    need(not git(proposal,"status","--porcelain","--untracked-files=no"),"proposal source unchanged")
    orig_run=read(A/"original-run.json")
    art=read(A/"original-artifact.json")
    orig_jobs=read(A/"original-jobs.json")["jobs"]
    original_jobs=[j for j in orig_jobs if j["id"]==ORIG_JOB]
    need(len(orig_jobs)==len(original_jobs)==1,"original job inventory")
    j=original_jobs[0]
    need(orig_run["id"]==ORIG_RUN and orig_run["head_sha"]==ORIG and orig_run["status"]=="completed" and orig_run["conclusion"]=="success" and orig_run["run_attempt"]==1,"original construction run")
    need(j["run_id"]==ORIG_RUN and j["run_attempt"]==1 and j["head_sha"]==ORIG and j["runner_id"]==ORIG_RUNNER and j["status"]=="completed" and j["conclusion"]=="success","original actual runner")
    need(art["id"]==ORIG_ARTIFACT and art["workflow_run"]["id"]==ORIG_RUN and art["workflow_run"]["head_sha"]==ORIG and art["size_in_bytes"]==284580 and art["digest"]=="sha256:"+ORIG_ZIP and art["expired"] is False,"original artifact identity")
    replay_run_id=int(os.environ["GITHUB_RUN_ID"]); attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    rr=read(A/"replay-run.json")
    jobs=read(A/"replay-jobs.json")["jobs"]
    need(rr["id"]==replay_run_id!=ORIG_RUN and rr["head_sha"]==head and rr["run_attempt"]==attempt==1,"replay run")
    need(len(jobs)==1,"replay job inventory")
    k=jobs[0]
    need(k["run_id"]==replay_run_id and k["run_attempt"]==attempt and k["head_sha"]==head and k["id"]!=ORIG_JOB and isinstance(k["runner_id"],int) and k["runner_id"]>0 and k["runner_id"]!=ORIG_RUNNER,"distinct actual runner")
    path=T/"qi-v683-v010-original.zip"
    need(path.stat().st_size==284580 and sha(path.read_bytes())==ORIG_ZIP,"original raw ZIP")
    with zipfile.ZipFile(path) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==45 and z.testzip() is None,"all 45 CRC members")
        original_map={n:sha(z.read(n)) for n in sorted(names)}
        need(dg(original_map)==ORIG_MAP,"original member-map digest")
        need({p.relative_to(E).as_posix() for p in E.rglob("*") if p.is_file()}==set(names),"same output inventory")
        api=[n for n in names if n=="main-ref.json" or n.endswith(("-artifact.json","-run.json","-job.json"))]
        exact={n:original_map[n] for n in sorted(set(names)-set(api))}
        need(len(api)==12 and len(exact)==33 and dg(exact)==ORIG_EXACT_MAP,"fixed exact output inventory")
        stable={}
        for n in api:
            x=json.loads(z.read(n));y=read(E/n)
            if n=="main-ref.json":
                need(x["object"]["sha"]==y["object"]["sha"]==BASE and x["ref"]==y["ref"]=="refs/heads/main","live main identity")
                stable[n]={"ref":x["ref"],"sha":BASE}
            else:
                kind=n.rsplit("-",1)[-1][:-5]
                fields=API_FIELDS[kind]
                need(all(x[f]==y[f] for f in fields),"API identity "+n)
                if kind=="artifact":need(x["expired"] is False and y["expired"] is False,"unexpired input")
                stable[n]={f:x[f] for f in fields}
        compared={}
        for n,h in exact.items():
            if n=="packet-construction-receipt.json":continue
            b=(E/n).read_bytes()
            need(sha(b)==h and b==z.read(n),"exact replay "+n)
            compared[n]=h
        need(len(compared)==32,"32 unmodified exact outputs")
        before=json.loads(z.read("packet-construction-receipt.json"))
        after=read(E/"packet-construction-receipt.json")
        verify_receipt(before,ORIG_RECEIPT);verify_receipt(after,REPAIRED_RECEIPT)
        need(before["status"]==OLD and after["status"]==NEW and {k:v for k,v in before.items() if k not in ("status","receipt_digest")}=={k:v for k,v in after.items() if k not in ("status","receipt_digest")},"only declared status/receipt digest delta")
        packet=read(E/"current-kernel-packet-v0_10-r1.json")
        need(dg(packet)==PACKET and len(packet["observations"])==68 and len(packet["prior_v09_names"])==52 and all(packet[q] is False for q in NO_AUTHORITY),"unchanged v0.10 packet")
        provider=read(E/"synthetic-provider-boundary.json")
        need(provider["synthetic_review_assertions"] is True and provider["external_model_called"] is False and provider["provider_calls"]==1 and provider["candidate_count"]==0 and provider["boundary_status"]=="HOLD" and after["refusal_count"]==11 and after["packet_gate_independent_ci"] is False and all(after[q] is False for q in NO_AUTHORITY),"research gate no authority")
        save("original-member-map.json",original_map)
        save("exact-replay-map.json",compared)
        save("api-identity-comparison.json",stable)
        save("explicit-label-correction.json",{"old_status":OLD,"new_status":NEW,"old_receipt_digest":ORIG_RECEIPT,"new_receipt_digest":REPAIRED_RECEIPT,"other_fields_equal":True,"old_raw_receipt_sha256":exact["packet-construction-receipt.json"],"new_raw_receipt_sha256":sha((E/"packet-construction-receipt.json").read_bytes()),"old_source_sha256":sha(original),"new_source_sha256":sha(repaired)})
    out=dict(status="QI_V683_V010_CONSTRUCTION_MECHANISM_INDEPENDENT_R2_GREEN",source_head=BASE,source_tree=TREE,packet_digest=PACKET,construction_run=ORIG_RUN,construction_job=ORIG_JOB,construction_runner=ORIG_RUNNER,construction_head=ORIG,construction_artifact=ORIG_ARTIFACT,original_construction_receipt_digest=ORIG_RECEIPT,repaired_construction_receipt_digest=REPAIRED_RECEIPT,replay_run=replay_run_id,replay_job=k["id"],replay_runner=k["runner_id"],replay_head=head,distinct_actual_runner=True,exact_output_count=32,exact_output_sha256=compared,api_identity_count=12,api_identity_digest=dg(stable),receipt_label_only_delta=True,selected_count=68,old_count=52,new_count=16,synthetic_provider_calls=1,external_model_called=False,packet_gate_independent_ci=True,**NO_AUTHORITY)
    out["receipt_digest"]=dg(out);save("mechanism-independent-receipt.json",out);print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:3]])
    except Exception as exc:
        save("failure.json",dict(status="HOLD",obstruction=repr(exc),packet_gate_independent_ci=False,**NO_AUTHORITY));raise
