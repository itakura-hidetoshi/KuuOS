#!/usr/bin/env python3
"""Separate-runner reproduction of v6.79 R2, and strictly separate AGENTS-only scope refresh.
No normalization of Lean type hashes, no admission, no candidate generation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import gzip, hashlib, json, os, subprocess, sys, zipfile
from pathlib import Path

BASE="4ba78915642c981052e4d092a2bbe0eb5f08cad0"
TREE="1e1b27a4f8c9247da373980b7b47c6919230492b"
NOW="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
NOW_TREE="066d0c86e6f54ee046e9eed844d64664b7b8c599"
AGENTS="0a4a117e2792eaaaf97268654f123617aba18da6"
CAT="ee4151b198a0575da85fa9cd11b15c5a55850ee5658f06e86f3d8e6243b0a1d2"
SANDBOX_RUN=49068043262
SANDBOX_JOB=150934884594
SANDBOX_HEAD="7f53982218685c73eaf1b000ec49ba4c0f609828"
ART=16657169577
SIZE=36408245
SHA="482ca8fc85398cdc0cc742a18b65c4e7fc883bc776d7ef12df6af0f5f1f506a4"
RECEIPT="a500420ae0d7aaca8549b2d75832845b56caa7ae3ebf574d0601518c7018bb66"
DIRECT="d4e7ab9d2a2a865feba5b6ac58a6a2e459bfff0c88b51daffeaae537c6875eb5"
MCP="cd9c51a237c13346ae22c4b5a3bedd8d74606a659174e0b477861ea5686da450"
SCRIPT_BLOB="6bf170484f63db645af72dc95300c06a483c6a68"
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v679-kernel-reobserve"
I=E/"independent-audit"
S=E/"current-scope"
P="qi-v679-kernel-reobserve/"
Z=T/"qi-v679-r2-sandbox.zip"
AX={"Classical.choice","Quot.sound","propext"}
def need(ok,why):
    if not ok: raise ValueError("HOLD: "+why)
def sha(raw):return hashlib.sha256(raw).hexdigest()
def jd(v):return sha(json.dumps(v,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(raw):return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
def file_sha(path):
    with path.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def read(path):return json.loads(path.read_text(encoding="utf-8"))
def write(path,obj):
    with path.open("x",encoding="utf-8") as f:
        json.dump(obj,f,sort_keys=True,ensure_ascii=False,separators=(",",":"));f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def api(path):return json.loads(subprocess.check_output(["gh","api","repos/itakura-hidetoshi/KuuOS/"+path],timeout=180))
def bind_run():
    run=read(I/"sandbox-run.json");job=read(I/"sandbox-job.json");art=read(I/"sandbox-artifact.json")
    current=read(I/"current-run.json");jobs=read(I/"current-jobs.json")
    run_id=int(os.environ["GITHUB_RUN_ID"]);attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    head=os.environ["GITHUB_SHA"]
    need(run["id"]==SANDBOX_RUN and run["head_sha"]==SANDBOX_HEAD and run["run_attempt"]==1
         and run["status"]=="completed" and run["conclusion"]=="success","fixed successful Sandbox")
    need(job["id"]==SANDBOX_JOB and job["run_id"]==SANDBOX_RUN and job["head_sha"]==SANDBOX_HEAD
         and job["run_attempt"]==1 and job["conclusion"]=="success","fixed successful Sandbox job")
    need(current["id"]==run_id and current["head_sha"]==head and current["run_attempt"]==attempt
         and run_id!=SANDBOX_RUN,"actual independent run")
    need(len(jobs["jobs"])==1,"independent job inventory")
    j=jobs["jobs"][0]
    need(j["name"]=="independent" and j["run_id"]==run_id and j["head_sha"]==head
         and j["run_attempt"]==attempt and j["status"]=="in_progress"
         and type(j["runner_id"]) is int and j["runner_id"]>0
         and type(job["runner_id"]) is int and job["runner_id"]>0
         and j["runner_id"]!=job["runner_id"],"distinct actual runner")
    need(art["id"]==ART and art["workflow_run"]["id"]==SANDBOX_RUN
         and art["workflow_run"]["head_sha"]==SANDBOX_HEAD and not art["expired"]
         and art["size_in_bytes"]==SIZE and art["digest"]=="sha256:"+SHA,"fixed artifact metadata")
    b={"sandbox_run":SANDBOX_RUN,"sandbox_job":SANDBOX_JOB,"sandbox_runner":job["runner_id"],
       "independent_run":run_id,"independent_job":j["id"],"independent_runner":j["runner_id"],
       "independent_attempt":attempt,"independent_head":head,"distinct":True}
    write(I/"runner-binding.json",b)
    return b

def audit_sandbox():
    need(Z.stat().st_size==SIZE and file_sha(Z)==SHA,"actual Sandbox ZIP bytes")
    with zipfile.ZipFile(Z) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==116 and z.testzip() is None,"all 116 Sandbox CRC")
        hashes={}
        for i in z.infolist():
            with z.open(i) as f:
                hashes[i.filename]={"bytes":i.file_size,"sha256":hashlib.file_digest(f,"sha256").hexdigest(),
                                    "crc32":format(i.CRC,"08x")}
        r=json.loads(z.read(P+"kernel-reobservation-receipt.json"))
        d=json.loads(z.read(P+"direct-observations-compact.json"));m=json.loads(z.read(P+"mcp-observations.json"))
        s=json.loads(z.read(P+"selection.json"));ob=json.loads(z.read(P+"observation.json"))
        need(r["status"]=="QI_V679_R2_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN"
             and r["receipt_digest"]==RECEIPT==jd({k:v for k,v in r.items() if k!="receipt_digest"})
             and r["source_head"]==BASE and r["source_tree"]==TREE and r["catalog_digest"]==CAT
             and jd(d)==DIRECT==r["direct_compact_digest"] and jd(m)==MCP==r["mcp_digest"]
             and r["selected_count"]==r["direct_count"]==r["real_mcp_count"]==29
             and r["previous_observations_reobserved"]==27 and r["new_leaf_observations"]==2
             and r["input_stable"] and r["original_historical_raw_type_sha256_equal"]
             and r["historical_scratch_bytes_equal"] and r["r1_failure_reassessed"]
             and r["historical_packets_unchanged"] and not r["normalized_hashes_used"]
             and all(r[k] is False for k in ("independent_ci","candidate_generated",
                 "research_admission_granted","proof_authority","novelty_certified","execution_authority",
                 "merge_authority","full_transitive_proof_dependencies_verified")),"Sandbox receipt")
        by={x["name"]:x for x in d}
        need(len(s)==len(d)==len(m)==len(by)==29 and len({x["name"] for x in m})==29
             and {x["name"] for x in s}==set(by)
             and all(by[x["name"]]["type_expr_sha256"]==x["type_expr_sha256_from_direct"]
                     and by[x["name"]]["axioms"]==x["axioms"] and set(x["axioms"])<=AX
                     and by[x["name"]]["blob"]==x["source_blob"] for x in m),"exact selected MCP bindings")
        need(z.read(P+"input-bindings.json")==z.read(P+"inputs-after.json"),"input stability bytes")
        recover=json.loads(z.read(P+"dependency-recovery.json"))
        need(len(recover["restored"])==74 and recover["overwrites"]==recover["rebuilds_invoked"]==0,
             "fixed 74 absent-only compiled restorations")
        for i in range(5):
            h=hashes[P+f"direct-{i}.log"]["sha256"]
            need(h in {x["compiler_log_sha256"] for x in d},"raw direct log binding")
        write(I/"sandbox-all-members.json",{"zip_sha256":SHA,"size":SIZE,"crc_count":116,
             "all_member_sha256":hashes,"receipt_digest":RECEIPT})
        write(I/"sandbox-receipt.json",r)
    return ob,s

def scope(root,current,ob,selection):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE
         and git(current,"rev-parse","HEAD")==NOW and git(current,"rev-parse","HEAD^{tree}")==NOW_TREE
         and not git(current,"status","--porcelain","--untracked-files=no"),"exact fixed roots")
    need(git(root,"diff","--name-status",BASE,NOW)=="M\tAGENTS.md","only AGENTS delta")
    need(read(E/"main-ref.json")["object"]["sha"]==NOW,"actual live main observation")
    commit=read(S/"commit.json"); tree=read(S/"tree.json")
    need(commit["sha"]==NOW and commit["tree"]["sha"]==NOW_TREE
         and tree["sha"]==NOW_TREE and not tree["truncated"],"GitHub current commit/tree")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog,tree_hash
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan,digest
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_4 import load_packet,join_kernel_memory as join4
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory as join5
    entries=[{k:x[k] for k in ("path","mode","sha")} for x in tree["tree"]]
    need(tree_hash(entries)==NOW_TREE and tree_hash(ob["root_entries"])==TREE,"tree bytes")
    before={x["path"]:x for x in ob["root_entries"]};after={x["path"]:x for x in entries}
    need(set(before)==set(after) and {k for k in before if before[k]!=after[k]}=={"AGENTS.md"}
         and after["AGENTS.md"]["sha"]==AGENTS==blob((current/"AGENTS.md").read_bytes()),
         "verified document-only root delta")
    fresh_obs={"repository":"itakura-hidetoshi/KuuOS","source_head":NOW,"source_tree":NOW_TREE,
               "scope":"canonical_main","truncated":False,"root_entries":entries}
    old=build_catalog(root,ob);new=build_catalog(current,fresh_obs)
    need(old["catalog_digest"]==CAT,"old catalog")
    exclude={"source_head_as_observed_by_caller","source_tree","catalog_digest"}
    need({k:v for k,v in old.items() if k not in exclude}=={k:v for k,v in new.items() if k not in exclude},
         "entire catalog content unchanged")
    write(S/"observation.json",fresh_obs)
    with gzip.open(S/"catalog.json.gz","xt",encoding="utf-8") as f:
        json.dump(new,f,sort_keys=True,ensure_ascii=False,separators=(",",":"))
    files={x["path"]:x for x in new["files"]}
    selected=[]
    for x in selection:
        f=files[x["path"]]
        q=search_catalog(new,x["name"].rsplit(".",1)[-1],terms=[x["name"].rsplit(".",1)[-1]],limit=500)
        h=[h for h in q["hits"] if h["id"]==x["lexical_id"]]
        need(f["blob"]==x["blob"] and len(h)==1 and q["status"]=="REVIEW_REQUIRED"
             and h[0]["signature_digest"]==x["signature_preview_digest"],"selected scope binding:"+x["name"])
        selected.append(dict(x,lexical_receipt_digest=q["receipt_digest"]))
    write(S/"selection.json",selected)
    p4=load_packet(current);p4b,p5=load_packets(current)
    need(p4==p4b and (p4,p5)==load_packets(root),"historical packets unchanged")
    query=None;results={}
    with zipfile.ZipFile(T/"qi-v679-kernel-refresh.zip") as z:
        need(file_sha(T/"qi-v679-kernel-refresh.zip")=="c23cefce6ceba28282133f8aded58366a0af68b803597b209f127df00dee190a",
             "fixed previous scope archive bytes")
        names=sorted(n for n in z.namelist() if n.startswith("recall-v03-") and n.endswith(".json"))
        need(len(names)==11,"all eleven previous queries")
        for n in names:
            previous=json.loads(z.read(n));query=previous["query"]
            replay=search_catalog(old,query,terms=previous["terms"],mode=previous["mode"],limit=previous["limit"])
            need(replay==previous,"previous receipt replay:"+n)
            lex=search_catalog(new,query,terms=previous["terms"],mode=previous["mode"],limit=previous["limit"])
            scope_fields={"source_head_as_observed_by_caller","source_tree","catalog_digest","receipt_digest"}
            need({k:v for k,v in lex.items() if k not in scope_fields}==
                 {k:v for k,v in previous.items() if k not in scope_fields},"query content changed:"+n)
            k4=join4(current,fresh_obs,new,lex,p4);k5=join5(current,fresh_obs,new,lex,p4,p5)
            write(S/n,lex);write(S/n.replace("v03","v04"),k4);write(S/n.replace("v03","v05"),k5)
            results[n]={"status":lex["status"],"total_hits":lex["total_hits"],"omitted_hits":lex["omitted_hits"],
                        "lexical_receipt_digest":lex["receipt_digest"],"v05_status":k5["status"]}
    need(query is not None,"query")
    v1=scan(current,NOW,["selectedV677Weight","selectedV678ZeroWeightEqToHom","selectedV678ZeroWeightStep",
                         "NativeV621Five","IsIso","eqToHom"])
    v2=recall_subject(current,NOW,query)
    write(S/"recall-v01.json",v1);write(S/"recall-v02.json",v2)
    need(not git(current,"status","--porcelain","--untracked-files=no"),"current tracked source unchanged")
    r={"status":"QI_V679_POST_AGENTS_SCOPE_REFRESH_REVIEW_REQUIRED","old_head":BASE,"old_tree":TREE,
       "source_head":NOW,"source_tree":NOW_TREE,"changed_root_entries":["AGENTS.md"],"old_catalog_digest":CAT,
       "catalog_digest":new["catalog_digest"],"lexical_content_equal":True,"selected_source_bindings":29,
       "lean_source_file_count":new["lean_source_file_count"],"named_declaration_preview_count":new["named_declaration_preview_count"],
       "parse_gap_count":new["parse_gap_count"],"queries":results,"v01_status":v1["status"],"v02_status":v2["status"],
       "fresh_kernel_reobservation":False,"research_admission_granted":False,"proof_authority":False,
       "novelty_certified":False,"candidate_generated":False,"merge_authority":False,
       "full_transitive_proof_dependencies_verified":False}
    r["receipt_digest"]=digest(r)
    write(S/"scope-refresh-receipt.json",r)
    print("QI_V679_POST_AGENTS_SCOPE_REFRESH",json.dumps(r,sort_keys=True),flush=True)

def prepare(root,current,proposal):
    bind_run()
    ob,selection=audit_sandbox()
    scope(root,current,ob,selection)
    original=proposal/"scripts/qi_v679_kernel_reobserve_r2.py"
    raw=original.read_bytes()
    need(blob(raw)==SCRIPT_BLOB,"fixed R2 script")
    old=b'    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main changed")'
    new=(b'    need(read(E/"main-ref.json")["object"]["sha"]=="'+NOW.encode()+b'","current live main changed")\n'
         b'    need(git("diff","--name-status",BASE,"'+NOW.encode()+b'")=="M\\tAGENTS.md","only AGENTS delta")\n'
         b'    need(read(E/"current-scope"/"scope-refresh-receipt.json")["lexical_content_equal"] is True,"separate current scope verification")')
    need(raw.count(old)==1,"single scope guard")
    patch=raw.replace(old,new)
    path=I/"fixed-sandbox-replay.py"
    with path.open("xb") as f:f.write(patch)
    write(I/"replay-source-binding.json",{"original_blob":SCRIPT_BLOB,"original_sha256":sha(raw),
         "replay_sha256":sha(patch),"changed_guard_only":True,"base":BASE,"live_main":NOW})
    compile(patch,str(path),"exec")

def compare():
    binding=read(I/"runner-binding.json");scope=read(S/"scope-refresh-receipt.json")
    audit=read(I/"sandbox-all-members.json")
    need(binding["distinct"] and audit["zip_sha256"]==SHA and scope["source_head"]==NOW
         and scope["receipt_digest"]==jd({k:v for k,v in scope.items() if k!="receipt_digest"}),"fixed audit and scope")
    r=read(E/"kernel-reobservation-receipt.json")
    need(r==read(I/"sandbox-receipt.json") and r["receipt_digest"]==RECEIPT,"all Sandbox receipt fields independently reproduced")
    names=["selection.json","historical-group-order.json","canonical-direct-options.json",
           "r1-failure-reassessment.json","direct-observations-compact.json","mcp-observations.json",
           "input-bindings.json","inputs-after.json","kernel-reobservation-receipt.json"]
    names += [f"{prefix}{i}{suffix}" for i in range(5)
              for prefix,suffix in (("LocalRecall_",".lean"),("ImportedRecall_",".lean"),("direct-",".log"))]
    matches={}
    for n in names:
        h=file_sha(E/n)
        need(h==audit["all_member_sha256"][P+n]["sha256"],"independent exact byte mismatch:"+n)
        matches[n]=h
    need(jd(read(E/"direct-observations-compact.json"))==DIRECT
         and jd(read(E/"mcp-observations.json"))==MCP,"independent row digest")
    receipt={"status":"QI_V679_R2_INDEPENDENT_KERNEL_GREEN","fixed_observed_head":BASE,"fixed_observed_tree":TREE,
             "fixed_catalog_digest":CAT,"current_scope_head":NOW,"current_scope_tree":NOW_TREE,
             "current_scope_catalog_digest":scope["catalog_digest"],"current_scope_receipt_digest":scope["receipt_digest"],
             "sandbox_artifact":ART,"sandbox_sha256":SHA,"sandbox_crc_count":116,
             "sandbox_receipt_digest":RECEIPT,"runner":binding,"selected_count":29,
             "direct_compact_digest":DIRECT,"mcp_digest":MCP,"exact_member_sha256":matches,
             "independent_ci":True,"original_type_hashes_equal":True,"normalized_hashes_used":False,
             "scope_change_document_only":True,"current_scope_lexical_content_equal":True,
             "current_scope_packet_constructed":False,"candidate_generated":False,"research_admission_granted":False,
             "proof_authority":False,"novelty_certified":False,"execution_authority":False,"merge_authority":False,
             "full_transitive_proof_dependencies_verified":False}
    receipt["receipt_digest"]=jd(receipt)
    write(I/"independent-comparison.json",receipt)
    print("QI_V679_INDEPENDENT",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    I.mkdir(exist_ok=True);S.mkdir(exist_ok=True)
    try:
        if sys.argv[1]=="prepare":prepare(*(Path(p).resolve() for p in sys.argv[2:5]))
        elif sys.argv[1]=="compare":compare()
        else:raise ValueError("invalid stage")
    except Exception as exc:
        write(I/(sys.argv[1]+"-failure.json"),{"status":"HOLD","obstruction":repr(exc),
              "independent_ci":False,"research_admission_granted":False,"proof_authority":False})
        raise
