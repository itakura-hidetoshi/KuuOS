#!/usr/bin/env python3
"""Independent replay comparison, preserving R1 and historical packets."""
import hashlib, json, os, re, sys, zipfile
from pathlib import Path

T = Path(os.environ["RUNNER_TEMP"])
E = T / "qi-v678-independent"
F = T / "qi-v678-kernel-reobserve"
P = "qi-v678-kernel-reobserve/"
BASE = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
R1 = "a4af63427d4b11913dd71f6df826585c20a275c6"
OLD_RUN, OLD_JOB, OLD_RUNNER, OLD_ART = 49009061817, 150743521857, 1000449288, 16633151716
ZIP_SHA = "5761355588ea5938f1e172e1da40ffa59542e377b2984fb0f6c0af38e3a2d7c6"
DIRECT = "e42cdeab123870d6b369b935aeedb4503c119e59f2cd5e05d1bc1afee51c9df7"
PACKETS = {"v0.4":"bfcf9fde9a27fea2e1bad35c44cf46544ae92f42bf54bed7db3f267327b1d271",
           "v0.5":"23336f58b6613514063df5f1aad4e433fd9f98a461b2fae4152fd296054620ac"}
CATALOG = "3b509f5b9899abca8fd916bac900a5925b35d2439534e2c4379fbb48d579c5bf"
PAT = re.compile(rb'"compiler_log_sha256": "([0-9a-f]{64})"|"name": "([A-Za-z_][A-Za-z0-9_\x27.]*)"')

def need(ok, why):
    if not ok:
        raise ValueError(why)

def read(p):
    return json.loads(p.read_text(encoding="utf-8"))

def digest(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()

def comparable(f):
    """Hash every byte except run-specific log hashes, checked separately."""
    h = hashlib.sha256()
    carry = b""
    logs, names = [], []
    def consume(buf, limit):
        pos = 0
        for m in PAT.finditer(buf):
            if m.start() >= limit:
                break
            h.update(buf[pos:m.start()])
            if m.group(1):
                logs.append(m.group(1).decode())
                h.update(b'"compiler_log_sha256": "' + b"0"*64 + b'"')
            else:
                names.append(m.group(2).decode())
                h.update(m.group(0))
            pos = m.end()
        end = max(pos,limit)
        h.update(buf[pos:end])
        return buf[end:]
    while block := f.read(4*1024*1024):
        buf = carry+block
        carry = consume(buf,max(0,len(buf)-512))
    consume(carry,len(carry))
    return h.hexdigest(),logs,names

def run_binding():
    old, oj, art = (read(E/n) for n in ("sandbox-run.json","sandbox-jobs.json","sandbox-artifact.json"))
    fresh, jobs = (read(E/n) for n in ("independent-run.json","independent-jobs.json"))
    rid, attempt = int(os.environ["GITHUB_RUN_ID"]), int(os.environ["GITHUB_RUN_ATTEMPT"])
    head = os.environ["GITHUB_SHA"]
    need(old["id"]==OLD_RUN and old["head_sha"]==R1 and old["run_attempt"]==1
         and old["status"]=="completed" and old["conclusion"]=="success","FIXED_SANDBOX_RUN")
    oj = oj["jobs"]
    need(len(oj)==1 and oj[0]["id"]==OLD_JOB and oj[0]["runner_id"]==OLD_RUNNER
         and oj[0]["run_id"]==OLD_RUN and oj[0]["head_sha"]==R1
         and oj[0]["conclusion"]=="success","FIXED_SANDBOX_JOB")
    need(art["id"]==OLD_ART and art["size_in_bytes"]==109448344
         and art["digest"]=="sha256:"+ZIP_SHA and not art["expired"]
         and art["workflow_run"]["id"]==OLD_RUN and art["workflow_run"]["head_sha"]==R1,
         "FIXED_SANDBOX_ARTIFACT")
    need(rid!=OLD_RUN and fresh["id"]==rid and fresh["head_sha"]==head
         and fresh["run_attempt"]==attempt
         and fresh["head_branch"]=="validation/qi-v678-kernel-independent-r1-20261213","FRESH_RUN")
    j = [j for j in jobs["jobs"] if j["name"]=="independent"]
    need(len(j)==1 and j[0]["run_id"]==rid and j[0]["head_sha"]==head
         and j[0]["run_attempt"]==attempt and j[0]["id"]!=OLD_JOB
         and j[0]["runner_id"]>0 and j[0]["runner_id"]!=OLD_RUNNER,"SEPARATE_RUNNER")
    return dict(sandbox_run=OLD_RUN,sandbox_job=OLD_JOB,sandbox_runner=OLD_RUNNER,
                independent_run=rid,independent_attempt=attempt,independent_job=j[0]["id"],
                independent_runner=j[0]["runner_id"],independent_head=head,distinct=True)

def check_receipt(r,run):
    need(r["status"]=="QI_V678_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN"
         and r["run"]==run and r["source_head"]==BASE and r["source_tree"]==TREE
         and r["source_catalog_digest"]==CATALOG and r["historical_packet_digests"]==PACKETS
         and r["historical_packets_unchanged"] is True and r["historical_rows_reobserved"]==13
         and r["current_rows_reobserved"]==14 and r["observations"]==27
         and r["source_local_direct_count"]==27 and r["real_mcp_count"]==27
         and r["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL","OBSERVATION_RECEIPT")
    for k in ("independent_ci","candidate_generated","new_scope_gate_constructed",
              "research_admission_granted","proof_authority","novelty_certified",
              "merge_authority","full_transitive_proof_dependencies_verified"):
        need(r[k] is False,"UNEXPECTED_AUTHORITY:"+k)

def validate():
    bind = run_binding()
    zpath = T/"qi-v678-fixed-sandbox.zip"
    need(zpath.stat().st_size==109448344,"ZIP_SIZE")
    with zpath.open("rb") as f:
        need(hashlib.file_digest(f,"sha256").hexdigest()==ZIP_SHA,"ZIP_SHA")
    with zipfile.ZipFile(zpath) as z:
        need(len(z.namelist())==len(set(z.namelist()))==328 and z.testzip() is None,"ZIP_CRC")
        old = lambda n: json.loads(z.read(P+n))
        r0, r1 = old("kernel-reobservation-receipt.json"), read(F/"kernel-reobservation-receipt.json")
        check_receipt(r0,OLD_RUN)
        check_receipt(r1,bind["independent_run"])
        need(r0["direct_digest"]=="4a4566d472ac1d74df88bdcef634057ced4e51eb40fba213c4ebc18977d730c8"
             and r0["mcp_digest"]=="ecbf0e839a5497a88eeb7d73944006b078879d4198b81eae9783c9c6bb111539",
             "FIXED_DIGEST")
        for n in ["selection.json","canonical-direct-options.json","input-bindings.json",
                  "prior-recall-audit.json","v677-parent-certificate.json"]+[
                      f"{stem}_{i}.lean" for stem in ("LocalRecall","ImportedRecall") for i in range(4)]:
            need(z.read(P+n)==(F/n).read_bytes(),"FIXED_INPUT_MISMATCH:"+n)
        selection = old("selection.json")
        by = {s["name"]:s["path"] for s in selection}
        need(len(selection)==len(by)==27,"SELECTION")
        paths = sorted(set(by.values()))
        need(len(paths)==4,"GROUP_COUNT")
        with z.open(P+"direct-observations.json") as f:
            a,al,an = comparable(f)
        with (F/"direct-observations.json").open("rb") as f:
            b,bl,bn = comparable(f)
        need(a==DIRECT==b and an==bn==sorted(by) and len(al)==len(bl)==27,"DIRECT_MISMATCH")
        oh,nh = {},{}
        for i,path in enumerate(paths):
            n = f"direct-{i}.log"
            with z.open(P+n) as f:
                oh[path] = hashlib.file_digest(f,"sha256").hexdigest()
            with (F/n).open("rb") as f:
                nh[path] = hashlib.file_digest(f,"sha256").hexdigest()
        need(al==[oh[by[n]] for n in an] and bl==[nh[by[n]] for n in bn],"LOG_BINDING")
        om,nm = old("mcp-observations.json"),read(F/"mcp-observations.json")
        need(om==nm and len(nm)==27 and sorted(x["name"] for x in nm)==sorted(by)
             and digest(om)==r0["mcp_digest"] and digest(nm)==r1["mcp_digest"],"MCP_MISMATCH")
        need(all(set(x["axioms"])<={"Classical.choice","Quot.sound","propext"} for x in nm),"AXIOMS")
        for i in range(4):
            need((F/f"mcp-diagnostics-{i}.json").is_file(),"MCP_DIAGNOSTIC_MISSING")
        need(len(list(F.glob("mcp-hover-*-*.json")))==27
             and len(list(F.glob("mcp-verify-*-*.json")))==27,"MCP_RAW_INVENTORY")
        need(read(F/"mcp-init.json")["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        return dict(status="QI_V678_INDEPENDENT_OBSERVATIONS_AGREE_PENDING_PUBLICATION",
                    runner=bind,source_head=BASE,source_tree=TREE,sandbox_zip_sha256=ZIP_SHA,
                    sandbox_artifact=OLD_ART,sandbox_crc_count=328,selected_count=27,
                    historical_count=13,current_count=14,direct_comparable_digest=a,
                    sandbox_direct_digest=r0["direct_digest"],fresh_direct_digest=r1["direct_digest"],
                    sandbox_log_hashes=oh,fresh_log_hashes=nh,mcp_digest=r1["mcp_digest"],
                    historical_packet_digests=PACKETS,old_v05_gate_status="HOLD_REOBSERVE_KERNEL",
                    independent_observations_agree=True,publication_verified=False,
                    candidate_generated=False,new_scope_gate_constructed=False,
                    research_admission_granted=False,proof_authority=False,novelty_certified=False,
                    merge_authority=False,full_transitive_proof_dependencies_verified=False)

def main():
    E.mkdir(parents=True,exist_ok=True)
    out = E/"independent-comparison.json"
    need(not out.exists(),"NO_OVERWRITE")
    try:
        result = validate()
    except Exception as exc:
        result = dict(status="HOLD",obstruction=repr(exc),publication_verified=False,
                      independent_observations_agree=False,research_admission_granted=False,
                      proof_authority=False,merge_authority=False,candidate_generated=False)
    with out.open("x",encoding="utf-8") as f:
        json.dump(result,f,sort_keys=True,ensure_ascii=False,indent=2)
        f.write("\n")
    print("QI_V678_INDEPENDENT",json.dumps(result,sort_keys=True),flush=True)
    return 0 if result.get("independent_observations_agree") is True else 2

if __name__=="__main__":
    sys.exit(main())
