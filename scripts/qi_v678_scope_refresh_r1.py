#!/usr/bin/env python3
"""Actual pre-candidate recall, on the exact post-AGENTS canonical source.
No candidate generation, proof, novelty, or merge authority."""
import argparse, gzip, json, subprocess, sys
from pathlib import Path

def write(path, value):
    with path.open("x", encoding="utf-8") as stream:
        json.dump(value, stream, ensure_ascii=False, sort_keys=True, indent=2)
        stream.write("\n")

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--root",type=Path,required=True)
    ap.add_argument("--observation",type=Path,required=True)
    ap.add_argument("--out",type=Path,required=True)
    args=ap.parse_args()
    root=args.root.resolve(); out=args.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    obs=json.loads(args.observation.read_text())
    need=lambda b,m: None if b else (_ for _ in ()).throw(ValueError(m))
    git=lambda *a: subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
    need(obs["source_head"]=="dac30d758687068bb4b3816d3847077323d26aa1" and obs["source_tree"]=="57741fbcd5075cad151a5a8b3700e6e0305bccf0","fixed observation mismatch")
    need(git("rev-parse","HEAD")==obs["source_head"] and git("rev-parse","HEAD^{tree}")==obs["source_tree"],"checkout binding")
    need(not git("status","--porcelain"),"dirty canonical input")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan,digest
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_4 import load_packet,join_kernel_memory as join4
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory as join5
    query="C60 higher obstruction: invertibility of native five-cell associator and unitor arrows in the selected v6.75 quotient; zero versus positive descended weight; do not assume natural isomorphism"
    queries={
        "observer": ["selectedV677Weight","selectedV676RetainsLoop"],
        "inverse-weight": ["weight","inverse"],
        "isiso-weight": ["weight","isiso"],
        "zero-weight": ["weight","zero"],
        "native-assoc": ["NativeV621Five","vAssoc"],
        "native-unit": ["NativeV621Five","vLeft","vRight"],
        "strict-inverse": ["strict","inverse","quotient"],
        "strict-isomorphism": ["strict","isomorphism","quotient"],
    }
    write(out/"observation.json",obs)
    v1=scan(root,obs["source_head"],["selectedV677Weight","selectedV676RetainsLoop","NativeV621Five","vAssoc","vLeft","vRight","isIso"])
    write(out/"recall-v01.json",v1)
    v2=recall_subject(root,obs["source_head"],query)
    write(out/"recall-v02.json",v2)
    catalog=build_catalog(root,obs)
    with gzip.open(out/"catalog.json.gz","xt",encoding="utf-8") as f:
        json.dump(catalog,f,ensure_ascii=False,sort_keys=True,separators=(",",":"))
    p4=load_packet(root); p4b,p5=load_packets(root)
    need(p4==p4b,"historical packet binding")
    results={}
    for name,terms in queries.items():
        # Explicit retrieval bounds; truncation and misses remain visible.
        mode="any" if name in ("observer","native-unit") else "all"
        lex=search_catalog(catalog,query,terms=terms,mode=mode,limit=500)
        k4=join4(root,obs,catalog,lex,p4)
        k5=join5(root,obs,catalog,lex,p4,p5)
        write(out/("recall-v03-"+name+".json"),lex)
        write(out/("recall-v04-"+name+".json"),k4)
        write(out/("recall-v05-"+name+".json"),k5)
        results[name]={"v03_status":lex["status"],"hits":lex["total_hits"],"omitted":lex["omitted_hits"],
            "v04_status":k4["status"],"v04_scope_issues":k4["scope_issues"],
            "v05_status":k5["status"],"v05_scope_issues":k5["scope_issues"],
            "v05_matched":len(k5["matched_observations"]),"v05_stale":len(k5["stale_observations"]),
            "v03_receipt_digest":lex["receipt_digest"],"v04_receipt_digest":k4["receipt_digest"],
            "v05_receipt_digest":k5["receipt_digest"]}
    need(not git("status","--porcelain","--untracked-files=no"),"canonical tracked input changed")
    receipt={"status":"ACTUAL_PRIOR_RECALL_EXECUTED_REVIEW_REQUIRED",
        "source_head":obs["source_head"],"source_tree":obs["source_tree"],
        "query":query,"v01_status":v1["status"],"v01_receipt_digest":v1["receipt_digest"],
        "v02_status":v2["status"],"v02_receipt_digest":v2["receipt_digest"],
        "catalog_digest":catalog["catalog_digest"],"lean_source_file_count":catalog["lean_source_file_count"],
        "named_declaration_preview_count":catalog["named_declaration_preview_count"],
        "parse_gap_count":catalog["parse_gap_count"],"queries":results,
        "candidate_generated":False,"research_admission_granted":False,
        "proof_authority":False,"novelty_certified":False,"merge_authority":False}
    receipt["receipt_digest"]=digest(receipt)
    write(out/"pre-generation-receipt.json",receipt)
    print("QI_V678_ACTUAL_PRIOR_RECALL",json.dumps(receipt,ensure_ascii=False,sort_keys=True),flush=True)

if __name__=="__main__":
    main()
