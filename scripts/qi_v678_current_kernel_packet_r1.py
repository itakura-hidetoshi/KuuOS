#!/usr/bin/env python3
"""Construct a new packet from completed, byte-audited independent evidence.
The historical packets are immutable. No provider call or mathematical candidate.
"""
import collections, copy, gzip, hashlib, importlib.util, json, os, subprocess, sys, zipfile
from pathlib import Path
T=Path(os.environ["RUNNER_TEMP"])
OUT=T/"qi-v678-current-kernel-packet"
P="qi-v678-kernel-reobserve/"
BASE="dac30d758687068bb4b3816d3847077323d26aa1"
TREE="57741fbcd5075cad151a5a8b3700e6e0305bccf0"
OLD="6ba7288aae9eec6727efaa905d28cbab7125fe8a"
OLDTREE="f0baa0e62b510d38c47a91c415c259fd613aab38"
FILES={
 "sandbox":(49009061817,150743521857,1000449288,"a4af63427d4b11913dd71f6df826585c20a275c6",16633151716,109448344,"5761355588ea5938f1e172e1da40ffa59542e377b2984fb0f6c0af38e3a2d7c6",328),
 "independent":(49040625243,150845896348,1000449300,"0cd834447fa36debc5353cbd92064f5bfff9fa52",16646111095,109456271,"92c2599e97f16cb55eec1e3d5c6a6fbbf3ed1b7e32bec5b0addb138f111e63d6",334),
 "refresh":(49041780839,150849666245,1000449303,"047641fe7aed267d6df796eadc8408fc47fbeef2",16644504861,5204513,"1b9e09d9f849f14b1801c76e9462a8c0a893288a57a2575b93df214dfcc0488e",32)}
DIRECT="458f2763dfb778bdfd96941a96b2554ca35e5d940c94bd1e7b598ae93ad86747"
OLD_DIRECT="4a4566d472ac1d74df88bdcef634057ced4e51eb40fba213c4ebc18977d730c8"
MCP="ecbf0e839a5497a88eeb7d73944006b078879d4198b81eae9783c9c6bb111539"

def need(ok,why):
    if not ok: raise ValueError(why)

def jd(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()

def read(p): return json.loads(p.read_text(encoding="utf-8"))

def save(n,obj):
    with (OUT/n).open("x",encoding="utf-8") as f:
        json.dump(obj,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")

def member_sha(z,n):
    with z.open(n) as f: return hashlib.file_digest(f,"sha256").hexdigest()

def archive(label):
    run,job,runner,head,art,size,sha,count=FILES[label]
    rm,jm,am=(read(OUT/(label+"-"+n+".json")) for n in ("run","jobs","artifact"))
    need(rm["id"]==run and rm["head_sha"]==head and rm["run_attempt"]==1
         and rm["status"]=="completed" and rm["conclusion"]=="success","RUN:"+label)
    j=jm["jobs"]
    need(len(j)==1 and j[0]["id"]==job and j[0]["runner_id"]==runner
         and j[0]["head_sha"]==head and j[0]["run_id"]==run and j[0]["run_attempt"]==1
         and j[0]["conclusion"]=="success","JOB:"+label)
    need(am["id"]==art and am["size_in_bytes"]==size and am["digest"]=="sha256:"+sha
         and am["workflow_run"]["id"]==run and am["workflow_run"]["head_sha"]==head
         and not am["expired"],"ARTIFACT:"+label)
    p=T/("qi-v678-"+label+".zip")
    need(p.stat().st_size==size,"SIZE:"+label)
    with p.open("rb") as f: need(hashlib.file_digest(f,"sha256").hexdigest()==sha,"SHA:"+label)
    z=zipfile.ZipFile(p)
    need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"CRC:"+label)
    return z

def compact(f):
    """Only omit the full repr string in the derivative. Complete raw bytes
    remain fixed and are compared separately; type hash is from actual Lean."""
    start=b'"type_expr_repr": "'; end=b'", "type_expr_sha256": "'
    buf=b"";out=bytearray();dropping=False;n=0
    while chunk:=f.read(1024*1024):
        buf+=chunk
        while True:
            mark=end if dropping else start
            i=buf.find(mark)
            if i<0:
                k=max(0,len(buf)-len(mark)+1)
                if not dropping:out.extend(buf[:k])
                buf=buf[k:];break
            if dropping:
                out.extend(end);buf=buf[i+len(end):];dropping=False
            else:
                out.extend(buf[:i+len(start)]);buf=buf[i+len(start):];dropping=True;n+=1
            need(len(out)<16*1024*1024,"COMPACT_LIMIT")
    need(not dropping and n==27,"TYPE_REPR_INVENTORY")
    out.extend(buf);rows=json.loads(out)
    need(len(rows)==27 and all(r.pop("type_expr_repr")=="" for r in rows),"COMPACT_ROWS")
    return rows

def main():
    root=Path(sys.argv[1]).resolve();proposal=Path(sys.argv[2]).resolve()
    git=lambda *a:subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
    need(git("rev-parse","HEAD")==BASE and git("rev-parse","HEAD^{tree}")==TREE
         and not git("status","--porcelain"),"CANONICAL")
    need(git("diff","--name-only",OLD,BASE)=="AGENTS.md","DOCUMENTATION_ONLY_DELTA")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory,PACKET_DIGESTS
    spec=importlib.util.spec_from_file_location("current_kernel_gate",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_6.py")
    gate=importlib.util.module_from_spec(spec);spec.loader.exec_module(gate)
    with archive("sandbox") as a,archive("independent") as b,archive("refresh") as c:
        r0=json.loads(a.read(P+"kernel-reobservation-receipt.json"))
        r1=json.loads(b.read(P+"kernel-reobservation-receipt.json"))
        for rr,label in ((r0,"sandbox"),(r1,"independent")):
            need(rr["status"]=="QI_V678_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN"
                 and rr["run"]==FILES[label][0] and rr["source_head"]==OLD and rr["source_tree"]==OLDTREE
                 and rr["direct_digest"]==OLD_DIRECT and rr["mcp_digest"]==MCP
                 and rr["observations"]==rr["real_mcp_count"]==rr["source_local_direct_count"]==27
                 and rr["historical_packet_digests"]==PACKET_DIGESTS and rr["historical_packets_unchanged"]
                 and rr["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL"
                 and all(rr[k] is False for k in ("independent_ci","candidate_generated","proof_authority",
                     "new_scope_gate_constructed","novelty_certified","merge_authority",
                     "research_admission_granted","full_transitive_proof_dependencies_verified")),"OBS_RECEIPT:"+label)
        ir=json.loads(b.read("qi-v678-independent/independent-comparison.json"))
        need(ir["status"]=="QI_V678_INDEPENDENT_OBSERVATIONS_AGREE_PENDING_PUBLICATION"
             and ir["independent_observations_agree"] is True and ir["selected_count"]==27
             and ir["runner"]["independent_runner"]==FILES["independent"][2]
             and ir["runner"]["sandbox_runner"]==FILES["sandbox"][2]
             and ir["runner"]["distinct"] is True and ir["fresh_direct_digest"]==ir["sandbox_direct_digest"]==OLD_DIRECT
             and ir["mcp_digest"]==MCP and ir["source_head"]==OLD and ir["source_tree"]==OLDTREE,
             "INDEPENDENT_COMPARISON")
        hashes={}
        for n in ["direct-observations.json","mcp-observations.json","selection.json",
                  "input-bindings.json","canonical-direct-options.json"]+[
                  f"direct-{i}.log" for i in range(4)]+[
                  f"{stem}_{i}.lean" for stem in ("LocalRecall","ImportedRecall") for i in range(4)]:
            h=member_sha(a,P+n);need(h==member_sha(b,P+n),"EXACT_MEMBER:"+n);hashes[n]=h
        need(hashes["direct-observations.json"]==DIRECT,"FIXED_DIRECT_BYTES")
        m=json.loads(b.read(P+"mcp-observations.json"));need(jd(m)==MCP and len(m)==27,"MCP_DIGEST")
        by={x["name"]:x for x in m}
        with b.open(P+"direct-observations.json") as f:rows=compact(f)
        select={v["name"]:v for v in json.loads(b.read(P+"selection.json"))}
        need(len(select)==len(by)==27 and set(select)==set(by)=={v["name"] for v in rows},"SAME_SELECTION")
        obs=json.loads(c.read("observation.json"))
        scope=json.loads(c.read("scope-refresh-receipt.json"))
        need(scope["status"]=="QI_V678_POST_AGENTS_LEXICAL_SCOPE_REFRESH_GREEN"
             and scope["exact_lexical_content_equal"] is True and scope["current_head"]==BASE
             and scope["current_tree"]==TREE and scope["current_catalog_digest"]==gate.CATALOG
             and scope["changed_root_entries"]==["AGENTS.md"]
             and scope["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL","REFRESH_RECEIPT")
        cat=build_catalog(root,obs)
        with c.open("catalog.json.gz") as f,gzip.GzipFile(fileobj=f) as g: oldcat=json.load(g)
        need(cat==oldcat and cat["catalog_digest"]==gate.CATALOG,"CURRENT_CATALOG_REPLAY")
        paths=sorted({v["path"] for v in rows})
        for row in rows:
            name=row["name"];q=by[name]
            need(all(row[k]==v for k,v in select[name].items()) and q["source_blob"]==row["blob"]
                 and q["type_expr_sha256_from_direct"]==row["type_expr_sha256"]
                 and q["axioms"]==row["axioms"],"OBS_BIND:"+name)
            i=paths.index(row["path"])
            need(row["compiler_log_sha256"]==hashes[f"direct-{i}.log"]
                 and row["scratch_source_sha256"]==hashes[f"LocalRecall_{i}.lean"],"LOG_AND_SOURCE_BIND")
            row["historical_lexical_receipt_digest"]=row.pop("lexical_receipt_digest")
            short=name.rsplit(".",1)[-1]
            lex=search_catalog(cat,short,terms=[short],limit=500)
            row["current_lexical_receipt_digest"]=lex["receipt_digest"]
            row["full_type_repr_location"]={"artifact_id":FILES["independent"][4],
                "member":P+"direct-observations.json","member_sha256":DIRECT,"name":name}
        packet={"schema":gate.SCHEMA,"source_head":BASE,"source_tree":TREE,
                "observed_kernel_head":OLD,"observed_kernel_tree":OLDTREE,"catalog_digest":gate.CATALOG,
                "source_subtrees":cat["source_subtrees"],"pins":cat["pins"],
                "historical_packet_digests":PACKET_DIGESTS,"old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
                "independent_observations_agree":True,"artifact_bytes_verified":True,
                "artifact_provenance":{k:dict(run=v[0],job=v[1],runner=v[2],head=v[3],artifact=v[4],
                    size=v[5],sha256=v[6],crc_count=v[7]) for k,v in FILES.items()},
                "exact_member_sha256":hashes,"independent_comparison_digest":jd(ir),
                "scope_refresh_digest":jd(scope),"direct_digest":OLD_DIRECT,"mcp_digest":MCP,
                "observations":rows,**{k:False for k in gate.NO_AUTHORITY}}
        pin=jd(packet);save("current-kernel-packet-v0_6-r1.json",packet)
        verified=gate.bind_packet(root,obs,cat,packet,expected_packet_digest=pin)
        need(len(verified)==27,"PACKET_BIND")
        p4,p5=load_packets(root)
        cases={}
        for n in ("observer","inverse-weight","isiso-weight","zero-weight","native-assoc","native-unit","strict-inverse","strict-isomorphism"):
            lex=json.loads(c.read("recall-v03-"+n+".json"))
            h=join_kernel_memory(root,obs,cat,lex,p4,p5)
            need(h["status"]=="HOLD_REOBSERVE_KERNEL","OLD_HOLD")
            fresh=gate.join_verified(cat,lex,verified,pin)
            need(len(fresh["matched_observations"])+len(fresh["without_kernel_observation"])==len(lex["hits"])
                 and fresh["research_admission_granted"] is False,"HIT_PARTITION")
            cases[n]={"status":fresh["status"],"matched":len(fresh["matched_observations"]),
                      "unobserved":len(fresh["without_kernel_observation"]),"old_status":h["status"],
                      "receipt_digest":fresh["receipt_digest"]}
            save("current-recall-"+n+".json",fresh)
        # Rehashed mutation must fail against external pin; old packet, scope
        # and authority checks cannot be replaced by a caller's assertion.
        rejected=[]
        for field,value in (("source_tree","0"*40),("source_head","0"*40),("proof_authority",True),
                            ("research_admission_granted",True),("observations",rows[:-1])):
            bad={**packet,field:value}
            try: gate.bind_packet(root,obs,cat,bad,expected_packet_digest=pin)
            except ValueError: rejected.append(field)
            else: raise ValueError("MUTATION_ACCEPTED:"+field)
        need(len(rejected)==5,"NEGATIVE_TESTS")
        need(not git("status","--porcelain","--untracked-files=no"),"TRACKED_SOURCE_DRIFT")
        receipt={"status":"QI_V678_CURRENT_SCOPE_PACKET_R1_GREEN","packet_digest":pin,
                 "source_head":BASE,"source_tree":TREE,"kernel_observed_head":OLD,
                 "selected_count":27,"historical_count":13,"current_count":14,
                 "queries":cases,"negative_tests":rejected,"old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
                 "current_packet_constructed":True,"current_recall_route_tested":True,
                 "independent_packet_gate_ci":False,**{k:False for k in gate.NO_AUTHORITY}}
        save("packet-construction-receipt.json",receipt)
        print("QI_V678_CURRENT_PACKET",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    try: main()
    except Exception as exc:
        save("packet-failure.json",{"status":"HOLD","obstruction":repr(exc),
                                   "candidate_generated":False,"research_admission_granted":False})
        raise
