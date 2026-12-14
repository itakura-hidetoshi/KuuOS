#!/usr/bin/env python3
"""Reconstruct the exact provisional v0.12 packet from the five pinned archives.
No new Lean evaluation, no relabelled failed workflow, no live provider calls.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,gzip,hashlib,json,subprocess,sys,zipfile
from pathlib import Path
from contextlib import ExitStack
import qi_v686_higher_incidence_kernel_independent_r3a as r3a

BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE="fa7121b00e960cc65cb8240ebe30a23e985cde9b"
CATALOG="e3f1dcd2124d0090ce8afb13ae7dd184e2a5de02d955d659b4df0fc4d0bbceaa"
PIN="5dd25e14bc69a9d7ef5cfe6b30c234c2d5d79f1e8ccfb6b5e3f9bdf0529db890"
PRED="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
MECH="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
REPAIR="ed838cccb9d9337b64d13bf926204b1399a99fa9a7647868b249d8ef51c0dc18"
DIRECT="efe00c5893e828eef97140aea7683f62788215cb96cf82c2e225571301a2652c"
MCP="2a6a1fbedac93d2f1fb111ea5d4983342ba7bfdbd5b34c1d2edb782511e58c9f"
PROV={"catalog":{"artifact":16749057627,"members":6,"sha256":"c9af843018d515805275d36a7e8f736f09680753686af7c569e816fef92f935e","zip_bytes":5100203},"comparison_audit":{"artifact":16799695490,"members":10,"sha256":"f14c3cb6e15c90d3648c82c62db47382a3fee1a820468ac0bffd5796073e920a","zip_bytes":92992},"independent_evaluation":{"artifact":16784587794,"members":512,"sha256":"dc2fc6ebef04365c46bf55cb6fc4f1c61e16a553016d60722caa33eb9a8f4cb8","zip_bytes":63376706},"predecessor_mechanism":{"artifact":16732770576,"members":54,"sha256":"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","zip_bytes":303871},"sandbox":{"artifact":16762845087,"members":509,"sha256":"555cc6fa4b2eae71f2e789a7033738571b42b52569c1e6373ee8bd96596e41da","zip_bytes":63332294}}
RUNS={"sandbox":[49297420724,151680432738,1000449750,"7406218bd5438f25445cb099754282b5cb86183f","success"],"independent_evaluation":[49333811204,151809959462,1000449752,"59387dde103f054bb4111314139c09eaf581eec1","failure"],"comparison_audit":[49370554520,151941877075,1000449758,"7ce9479de630c8a20dfe29917912c7fcc27e2990","success"],"predecessor_mechanism":[49247472995,151508893766,1000449655,"d7e3092e0b02e2b256c603ff3ab701c01629503d","success"],"catalog":[49282708583,0,0,"2e2c66b6c31128f6a2e9d1270bd50645545c120a","success"]}
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete","external_model_called")}
def need(c,s):
    if not c: raise ValueError("HOLD: "+s)
def sha(b): return hashlib.sha256(b).hexdigest()
def dig(o): return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p): return json.loads(p.read_bytes())
def J(z,n): return json.loads(z.read(n))
def save(out,n,o):
    with (out/n).open("x",encoding="utf-8") as f: json.dump(o,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def gh(root,*args): return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def fh(p):
    with p.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()
def membermap(z):
    ns=z.namelist();need(len(ns)==len(set(ns)),"duplicate ZIP members")
    result={}
    for n in ns:
        with z.open(n) as f: result[n]=hashlib.file_digest(f,"sha256").hexdigest()
    return result
def rec(r,pin):
    need(r["receipt_digest"]==pin==dig({k:v for k,v in r.items() if k!="receipt_digest"}),"fixed receipt "+pin)
def construct(inp,out):
    with ExitStack() as stack:
        z={};mm={}
        for k,p in PROV.items():
            rid,jid,runner,head,conclusion=RUNS[k]
            rr=read(inp/(k+"-run.json"));aa=read(inp/(k+"-artifact.json"));path=inp/(k+".zip")
            need(rr["id"]==rid and rr["head_sha"]==head and rr["conclusion"]==conclusion and rr["status"]=="completed" and rr["run_attempt"]==1,"run "+k)
            need(aa["id"]==p["artifact"] and aa["workflow_run"]["id"]==rid and aa["workflow_run"]["head_sha"]==head and aa["expired"] is False and aa["size_in_bytes"]==p["zip_bytes"] and aa["digest"]=="sha256:"+p["sha256"],"artifact "+k)
            if jid:
                j=read(inp/(k+"-job.json"))
                need(j["id"]==jid and j["run_id"]==rid and j["runner_id"]==runner and j["head_sha"]==head and j["conclusion"]==conclusion and j["run_attempt"]==1,"job "+k)
                need(all(x["conclusion"]==("failure" if k=="independent_evaluation" and x["name"]=="Compare all 498 exact fresh observations and native leaf" else "success") for x in j["steps"]),"exact job stages "+k)
            need(path.stat().st_size==p["zip_bytes"] and fh(path)==p["sha256"],"ZIP bytes "+k)
            z[k]=stack.enter_context(zipfile.ZipFile(path));mm[k]=membermap(z[k]);need(len(mm[k])==p["members"],"ZIP inventory "+k)
        s,i,a,o,c=(z[k] for k in ("sandbox","independent_evaluation","comparison_audit","predecessor_mechanism","catalog"))
        r=J(a,"independent-comparison-repair-receipt.json");rec(r,REPAIR)
        w=J(a,"diagnostic-permutation-witness.json")
        exact=J(a,"exact-497-member-map.json")
        need(dig(mm["comparison_audit"])=="4e9ad016269fb22ad9608b690e4ec48ae9c1aaec97d280790a85940738a3a3fc","R3A inventory")
        need(mm["sandbox"]==J(a,"sandbox-member-map.json") and mm["independent_evaluation"]==J(a,"independent-member-map.json"),"full original member maps")
        need(len(exact)==497 and dig(exact)==r["exact_raw_member_map_digest"] and all(mm["sandbox"][n]==h==mm["independent_evaluation"][n] for n,h in exact.items()),"497 exact raw members")
        name=w["member"];need(name=="mcp-diagnostics-21.json" and name not in exact,"sole exception")
        need({n for n in mm["sandbox"] if mm["sandbox"][n]!=mm["independent_evaluation"][n]}=={name},"sole raw difference")
        left,right=s.read(name),i.read(name)
        need(left==a.read("sandbox-mcp-diagnostics-21.raw.json") and right==a.read("independent-mcp-diagnostics-21.raw.json") and sha(left)==w["sandbox_raw_sha256"] and sha(right)==w["independent_raw_sha256"] and left!=right,"raw pair")
        need(r3a.permute(left,w["independent_order"])==right and r3a.permute(right,w["sandbox_order"])==left and dig(w)==r["permutation_witness_digest"],"bidirectional fixed permutation")
        need(i.read("independent-post-failure.json")==a.read("original-independent-post-failure.json") and i.read("independent-exact-comparison.json")==a.read("original-independent-exact-comparison.json"),"original failed comparison retained")
        sr=J(s,"reobservation-receipt.json");rec(sr,r["sandbox_receipt_digest"])
        need(s.read("reobservation-receipt.json")==i.read("reobservation-receipt.json") and sr["direct_count"]==sr["real_mcp_count"]==90,"original direct and MCP observations")
        old=J(o,"qi-v684-packet-v011/current-kernel-packet-v0_11-r1.json")
        m=J(o,"qi-v684-packet-v011-independent/mechanism-independent-receipt.json");rec(m,MECH)
        need(dig(old)==PRED==m["packet_digest"] and m["packet_gate_independent_ci"] is True and m["exact_output_count"]==31,"v0.11 actual independent mechanism")
        obs=J(c,"observation.json");catalog=json.loads(gzip.decompress(c.read("catalog.json.gz")))
        need(obs==J(i,"observation.json") and catalog["catalog_digest"]==CATALOG,"exact current catalog")
        rows=J(i,"direct-observations-compact.json");mcp=J(i,"mcp-observations.json");sel=J(i,"selection.json")
        need(dig(rows)==DIRECT==r["direct_digest"] and dig(mcp)==MCP==r["mcp_digest"] and len(rows)==len(mcp)==len(sel)==90,"current observations")
        by={x["name"]:x for x in rows};older={x["name"]:x for x in old["observations"]}
        need(len(by)==90 and len(older)==76 and set(older)<=set(by) and set(by)=={x["name"] for x in mcp}=={x["name"] for x in sel},"76+14 inventory")
        for n,v in older.items():
            need(all(v[k]==by[n][k] for k in set(v)&set(by[n])),"old observation drift "+n)
        for x in mcp:
            d=by[x["name"]];need(d["blob"]==x["source_blob"] and d["type_expr_sha256"]==x["type_expr_sha256_from_direct"] and d["axioms"]==x["axioms"] and set(d["axioms"])<={"Classical.choice","Quot.sound","propext"},"direct/MCP "+x["name"])
        for x in sel: need(all(by[x["name"]][k]==v for k,v in x.items()),"selection")
        for x in rows:
            x["historical"]=older.get(x["name"],{}).get("historical",False)
            x["observed_lexical_receipt_digest"]=x.pop("lexical_receipt_digest")
            x["current_lexical_receipt_digest"]=x["observed_lexical_receipt_digest"]
            names=[n for n,h in exact.items() if n.startswith("direct-") and n.endswith(".log") and h==x["compiler_log_sha256"]]
            need(len(names)==1,"exact raw log")
            x["full_type_repr_location"]={"artifact":PROV["independent_evaluation"]["artifact"],"member":names[0],"member_sha256":x["compiler_log_sha256"],"record_name":x["name"]}
        p=dict(schema="kuuos.codeai.current_kernel_observation.v0.12.preflight-candidate.v1",status="LOCAL_PACKET_DATA_CANDIDATE_UNCERTIFIED",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,source_subtrees=catalog["source_subtrees"],pins=catalog["pins"],historical_packet_digests=old["historical_packet_digests"],old_v05_gate_status="HOLD_REOBSERVE_KERNEL",artifact_bytes_verified=True,independent_observations_agree_with_pinned_repair=True,predecessor_packet_digest=PRED,prior_v011_mechanism_receipt=MECH,prior_v011_names=sorted(older),observed_kernel_head=BASE,observed_kernel_tree=TREE,comparison_repair_receipt=r,scope_change_document_only=False,exact_member_sha256=exact,artifact_provenance=PROV,direct_digest=DIRECT,mcp_digest=MCP,observations=rows,comparison_audit_succeeded=True,permutation_witness=w,original_independent_workflow_conclusion="failure",original_exact_byte_gate_passed=False,original_failure_preserved=True,independent_ci_original_run=False,independent_evaluation_replay_succeeded=True,general_normalization_allowed=False,packet_gate_independent_ci=False,**NO)
        need(dig(p)==PIN,"independent provisional packet reconstruction pin")
        save(out,"current-kernel-packet-v0_12-r1.json",p)
        save(out,"archive-member-map-digests.json",{k:dig(v) for k,v in mm.items()})
        return p,obs,catalog
def exercise(root,proposal,p,obs,catalog,out):
    sys.path.insert(0,str(proposal))
    from runtime import kuuos_codeai_prior_proof_kernel_memory_v0_12 as lookup
    from runtime import kuuos_codeai_prior_proof_kernel_research_gate_v0_12 as gate
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    need(gh(root,"rev-parse","HEAD")==BASE and gh(root,"rev-parse","HEAD^{tree}")==TREE,"canonical checkout")
    need(build_catalog(root,obs)==catalog,"rebuild actual complete current source catalog")
    bound=lookup.bind_packet(root,obs,catalog,p,expected_packet_digest=PIN)
    need(len(bound)==90,"90 exact source bindings")
    old=set(p["prior_v011_names"]);results=[]
    for row in p["observations"]:
        short=row["name"].rsplit(".",1)[-1]
        q=search_catalog(catalog,short,terms=[short],limit=500)
        result=lookup.join_verified(catalog,q,bound,PIN)
        need(any(v["lexical_id"]==row["lexical_id"] for v in result["matched_observations"]),"exact recall "+short)
        need(len(result["matched_observations"])+len(result["without_kernel_observation"])==len(q["hits"]),"unknown partition")
        results.append({"name":row["name"],"new":row["name"] not in old,"receipt_digest":result["receipt_digest"]})
    need(sum(r["new"] for r in results)==14,"new 14 recalls")
    refusals=[]
    def reject(name,fn):
        try: fn()
        except (ValueError,KeyError,TypeError) as exc: refusals.append({"case":name,"reason":str(exc)})
        else: raise ValueError("negative accepted "+name)
    for name,mut in [
        ("changed_root",lambda v:v.update(source_head="0"*40)),
        ("missing_theorem",lambda v:v["observations"].pop()),
        ("forged_success",lambda v:v.update(independent_ci_original_run=True)),
        ("general_normalization",lambda v:v.update(general_normalization_allowed=True)),
        ("altered_witness",lambda v:v["permutation_witness"].update(independent_order=list(range(9)))),
        ("false_authority",lambda v:v.update(proof_authority=True)),
        ("type_tamper",lambda v:v["observations"][0].update(type_expr_sha256="0"*64))]:
        bad=copy.deepcopy(p);mut(bad)
        reject(name,lambda bad=bad:lookup.bind_packet(root,obs,catalog,bad,expected_packet_digest=PIN))
        reject(name+"_caller_repin",lambda bad=bad:lookup.bind_packet(root,obs,catalog,bad,expected_packet_digest=dig(bad)))
    zero=search_catalog(catalog,"__kuuos_no_such_declaration_v012_r2__",terms=["__kuuos_no_such_declaration_v012_r2__"],limit=100)
    need(lookup.join_verified(catalog,zero,bound,PIN)["status"]=="HOLD_LEXICAL_RECALL","zero hit HOLD")
    # Unknown lexical hits remain explicitly unobserved. Never upgrade them to kernel facts.
    unknown=None
    seen_names={x["name"].rsplit(".",1)[-1] for x in p["observations"]}
    for f in catalog["files"]:
        for d in f["declarations"]:
            short=d["name_lexical"]
            if d["id"] in bound or short in seen_names or not short: continue
            q=search_catalog(catalog,short,terms=[short],limit=100)
            if q["status"]!="REVIEW_REQUIRED": continue
            u=lookup.join_verified(catalog,q,bound,PIN)
            if u["without_kernel_observation"] and not u["matched_observations"]:
                unknown=u;break
        if unknown is not None: break
    need(unknown is not None and unknown["status"]=="NO_DATA_KERNEL_LEXICAL_REVIEW_ONLY","explicit unobserved recall")
    unknown_gate=gate.assess_current_kernel_research(root,obs,p,unknown,{},synthesis_request={},repository_files={})
    need(unknown_gate["status"]=="HOLD_RESEARCH_RECALL" and "unobserved_current_kernel_scope_HOLD" in unknown_gate["issues"],"unknown remains HOLD")
    save(out,"unobserved-hold.json",unknown_gate)
    # Find an exact single-result observed declaration. Use a synthetic review only.
    chosen=None
    for row in p["observations"]:
        short=row["name"].rsplit(".",1)[-1];q=search_catalog(catalog,short,terms=[short],limit=500)
        rr=lookup.join_verified(catalog,q,bound,PIN)
        if len(rr["matched_observations"])==1 and not rr["without_kernel_observation"]:
            chosen=(row,rr);break
    need(chosen is not None,"unambiguous synthetic review fixture")
    row,rr=chosen;h=rr["matched_observations"][0];identity=h["lexical_id"]
    files={row["path"]:(root/row["path"]).read_text(encoding="utf-8")}
    request={"intent_text":gate.current_kernel_context_text(rr)}
    review={"request":"new","kernel_receipt_digest":rr["receipt_digest"],"packet_digest":PIN,"library_receipt_digest":rr["lexical_receipt"]["receipt_digest"],"library_comparisons":[{"id":identity,"relation":"equivalent"}],"kernel_comparisons":[{"id":identity,"relation":"equivalent","observation_digest":h["observation_digest"],"type_expr_sha256":row["type_expr_sha256"],"type_assumptions_comparison":"synthetic fixture only","type_conclusion_comparison":"synthetic fixture only","proof_reference_review":"synthetic fixture only"}],"unobserved_kernel_hit_ids":[],"synthesis_request_binding":dig(request)}
    # Use a relation from the original fixed gate vocabulary, not a made-up duplicate marker.
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import DUPLICATE
    relation=sorted(DUPLICATE)[0]
    review["library_comparisons"][0]["relation"]=review["kernel_comparisons"][0]["relation"]=relation
    def assess(): return gate.assess_current_kernel_research(root,obs,p,rr,review,synthesis_request=request,repository_files=files)
    need(assess()["status"]=="HOLD_DUPLICATE_REUSE_REQUIRED","duplicate must HOLD")
    review["request"]="reuse";need(assess()["status"]=="REUSE_EXISTING","exact reuse")
    review["request"]="bridge";review["library_comparisons"][0]["relation"]=review["kernel_comparisons"][0]["relation"]="prerequisite"
    need(assess()["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY","review hint")
    res=gate.build_current_kernel_research_synthesis(root=root,observation=obs,packet=p,kernel_receipt=rr,mathematical_review=review,recall_receipt={},synthesis_request=request,repository_files=files)
    need(res["status"]=="HOLD_PACKET_MECHANISM_UNCERTIFIED" and res["provider_forwarded"] is False and res["synthesis"] is None,"no provider before independent mechanism")
    review["kernel_comparisons"][0]["type_expr_sha256"]="0"*64;need(assess()["status"]=="HOLD_RESEARCH_RECALL","wrong type HOLD")
    save(out,"recall-results.json",results);save(out,"refusals.json",refusals)
    receipt={"status":"QI_V686_V012_R2_CONSTRUCTION_CANDIDATE_GREEN","source_head":BASE,"source_tree":TREE,"packet_digest":PIN,"comparison_repair_receipt_digest":REPAIR,"observed_count":90,"old_count":76,"new_count":14,"recall_count":len(results),"negative_count":len(refusals),"synthetic_duplicate_reuse_and_type_gate":True,"synthetic_provider_boundary_HOLD":True,"original_independent_workflow_conclusion":"failure","packet_gate_independent_ci":False,**NO}
    receipt["receipt_digest"]=dig(receipt);save(out,"construction-receipt.json",receipt)
    print(receipt["status"],receipt["receipt_digest"],flush=True)
if __name__=="__main__":
    root,proposal,inp,out=map(lambda x:Path(x).resolve(),sys.argv[1:5])
    try:
        p,o,c=construct(inp,out);exercise(root,proposal,p,o,c,out)
    except Exception as exc:
        save(out,"failure.json",dict(status="HOLD",obstruction=repr(exc),**NO));raise
