#!/usr/bin/env python3
"""Prove equality of retrieved lexical records after the AGENTS-only update.
Never promote the old kernel HOLD or grant mathematical candidate authority."""
import gzip, hashlib, json, os, sys, zipfile
from pathlib import Path
T = Path(os.environ["RUNNER_TEMP"])
F = T / "qi-v678-scope-refresh"
OLD_HEAD = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
OLD_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
HEAD = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
RUN, ART = 49004864921, 16629434559
SHA = "52165fb5714ce3a6bb2bdc2e172fa2121bab482d02a1c04f0284bf76e3eb2898"
QUERIES = ("observer","inverse-weight","isiso-weight","zero-weight","native-assoc",
           "native-unit","strict-inverse","strict-isomorphism")

def need(ok, why):
    if not ok: raise ValueError(why)

def jd(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()

def checked_digest(x,k):
    need(x[k]==jd({a:b for a,b in x.items() if a!=k}),"DIGEST:"+k)

def read(p):
    return json.loads(p.read_text(encoding="utf-8"))

def without(x,keys):
    return {k:v for k,v in x.items() if k not in keys}

def validate():
    rm,am=read(F/"old-recall-run.json"),read(F/"old-recall-artifact.json")
    need(rm["id"]==RUN and rm["head_sha"]=="e9f495fc30ebca95c171c7d80a0640e31392a0b3"
         and rm["status"]=="completed" and rm["conclusion"]=="success","OLD_RUN")
    need(am["id"]==ART and am["size_in_bytes"]==5201097 and am["digest"]=="sha256:"+SHA
         and am["workflow_run"]["id"]==RUN and am["workflow_run"]["head_sha"]==rm["head_sha"]
         and not am["expired"],"OLD_ART")
    p=T/"qi-v678-old-recall.zip"
    need(p.stat().st_size==5201097,"ZIP_SIZE")
    with p.open("rb") as f: need(hashlib.file_digest(f,"sha256").hexdigest()==SHA,"ZIP_SHA")
    with zipfile.ZipFile(p) as z:
        need(len(z.namelist())==len(set(z.namelist()))==29 and z.testzip() is None,"ZIP_CRC")
        o=lambda n: json.loads(z.read(n))
        old,new=o("observation.json"),read(F/"observation.json")
        need(old["source_head"]==OLD_HEAD and old["source_tree"]==OLD_TREE and
             new["source_head"]==HEAD and new["source_tree"]==TREE,"HEAD_TREE")
        need(without(old,{"source_head","source_tree","root_entries"})==
             without(new,{"source_head","source_tree","root_entries"}),"SCOPE")
        oe={x["path"]:x for x in old["root_entries"]}
        ne={x["path"]:x for x in new["root_entries"]}
        need(set(oe)==set(ne) and [k for k in oe if oe[k]!=ne[k]]==["AGENTS.md"],"ROOT_DELTA")
        need(oe["AGENTS.md"]["sha"]=="23fddd712fb23ef54b37da84c3ab28d97ce218c0"
             and ne["AGENTS.md"]["sha"]=="ebd3c63700bf9c1ba0dd05116e71a94b3371c0bb","AGENTS_BLOB")
        r0,r1=o("pre-generation-receipt.json"),read(F/"pre-generation-receipt.json")
        for rr,h,t in ((r0,OLD_HEAD,OLD_TREE),(r1,HEAD,TREE)):
            checked_digest(rr,"receipt_digest")
            need(rr["status"]=="ACTUAL_PRIOR_RECALL_EXECUTED_REVIEW_REQUIRED"
                 and rr["source_head"]==h and rr["source_tree"]==t and
                 all(rr[k] is False for k in ("candidate_generated","research_admission_granted",
                       "proof_authority","novelty_certified","merge_authority")),"RECALL_RECEIPT")
        need(r0["receipt_digest"]=="9b731877f4a291f707064b47b6d3d2d6507f9ef9a8ab4f3a26625f169e2c7646","OLD_RECEIPT")
        with z.open("catalog.json.gz") as f, gzip.GzipFile(fileobj=f) as g: c0=json.load(g)
        with gzip.open(F/"catalog.json.gz","rt",encoding="utf-8") as f: c1=json.load(f)
        for c,r,h,t in ((c0,r0,OLD_HEAD,OLD_TREE),(c1,r1,HEAD,TREE)):
            checked_digest(c,"catalog_digest")
            need(c["catalog_digest"]==r["catalog_digest"] and
                 c["source_head_as_observed_by_caller"]==h and c["source_tree"]==t,"CATALOG_BINDING")
        keys={"source_head_as_observed_by_caller","source_tree","catalog_digest"}
        need(without(c0,keys)==without(c1,keys),"CATALOG_CONTENT_CHANGED")
        need(c0["catalog_digest"]=="3b509f5b9899abca8fd916bac900a5925b35d2439534e2c4379fbb48d579c5bf","OLD_CATALOG")
        hits={}
        for q in QUERIES:
            n="recall-v03-"+q+".json"
            l0,l1=o(n),read(F/n)
            for l,c in ((l0,c0),(l1,c1)):
                checked_digest(l,"receipt_digest")
                need(l["catalog_digest"]==c["catalog_digest"],"LEXICAL_BINDING:"+q)
            need(without(l0,keys|{"receipt_digest"})==without(l1,keys|{"receipt_digest"}),"LEXICAL_CHANGED:"+q)
            need(r0["queries"][q]["v03_receipt_digest"]==l0["receipt_digest"] and
                 r1["queries"][q]["v03_receipt_digest"]==l1["receipt_digest"],"QUERY_BINDING:"+q)
            k=read(F/("recall-v05-"+q+".json"))
            checked_digest(k,"receipt_digest")
            need(k["status"]=="HOLD_REOBSERVE_KERNEL" and k["receipt_digest"]==r1["queries"][q]["v05_receipt_digest"]
                 and k["lexical_receipt"]==l1,"OLD_GATE_MUST_HOLD:"+q)
            hits[q]={"hits":l1["total_hits"],"omitted":l1["omitted_hits"],"status":l1["status"]}
        return {"status":"QI_V678_POST_AGENTS_LEXICAL_SCOPE_REFRESH_GREEN",
                "old_head":OLD_HEAD,"old_tree":OLD_TREE,"current_head":HEAD,"current_tree":TREE,
                "changed_root_entries":["AGENTS.md"],"old_recall_artifact":ART,"old_archive_sha256":SHA,
                "old_catalog_digest":c0["catalog_digest"],"current_catalog_digest":c1["catalog_digest"],
                "current_recall_receipt_digest":r1["receipt_digest"],
                "lean_source_file_count":c1["lean_source_file_count"],
                "named_declaration_preview_count":c1["named_declaration_preview_count"],
                "parse_gap_count":c1["parse_gap_count"],"queries":hits,
                "exact_lexical_content_equal":True,"old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
                "independent_kernel_certified":False,"new_scope_gate_constructed":False,
                "candidate_generated":False,"research_admission_granted":False,"proof_authority":False,
                "novelty_certified":False,"merge_authority":False}

def main():
    try: result=validate()
    except Exception as exc:
        result={"status":"HOLD","obstruction":repr(exc),"candidate_generated":False,
                "research_admission_granted":False,"proof_authority":False,"merge_authority":False}
    with (F/"scope-refresh-receipt.json").open("x",encoding="utf-8") as f:
        json.dump(result,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
    print("QI_V678_SCOPE_REFRESH",json.dumps(result,sort_keys=True),flush=True)
    return 0 if result["status"]=="QI_V678_POST_AGENTS_LEXICAL_SCOPE_REFRESH_GREEN" else 2

if __name__=="__main__": sys.exit(main())
