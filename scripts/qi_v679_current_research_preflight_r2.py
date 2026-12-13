#!/usr/bin/env python3
"""Actual current-scope derived invertibility bridge review after independent packet replay.
No new candidate is authored here. Historical source reviews are retained and re-bound;
the two merged declarations are separately compared. The provider returns DEFER only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations
import hashlib, importlib.util, json, os, subprocess, sys, time, uuid, zipfile
from pathlib import Path

BASE="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
TREE="066d0c86e6f54ee046e9eed844d64664b7b8c599"
CAT="df616864dbcb941e3d81c18d1574a226a6b1fc089670cd9f742bb9823b17ff44"
PACKET_DIGEST="bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
MATH_SHA="2ed4d8972c9a77df8143306c1a9ced4dfe46df940d808a58f448978b27dd75ec"
SUBJECT_SHA="73580a4e608dc443f808f0e1063bfd16755212dbe66f1e2406abcd026775b0e5"
LOOKUP_BLOB="8c1547646863be4fb45fa0f383c3fdf7d9a2099c"
WRAPPER_BLOB="87469a9f1cc58b14111f805bcda63fbdb929d6a7"
REPLAY_BLOB="4b0bbb3878087f047047dc81532dbe8dce2ceb4a"
PUBLISHED=dict(run=49073375448,job=150951800794,head="8c2f76164670cd16414856cc5674607233879095",
               artifact=16658399141,size=152703,sha256="ed482436203d2a286089cf9414fb8e0a9a1fbb47ef4681fd2f3c9c43011f7608",crc_count=30)
PREVIOUS=dict(run=49051155452,job=150880299734,head="75e4a7dd0cd2d4f9e6d5a9a86651ba34ed3ae13e",
               artifact=16648534826,size=107893,sha256="6e17dcb8b194a16e8a53233ab219b609bf0ea2e69e9ec02d91dfb7dbea2f13d0",crc_count=28)
FAILED_R1=dict(run=49074013628,job=150953786415,head="537955c4a3ad2cc4d7834220773b53aa3829d0c9",
    artifact=16659587389,size=336869,sha256="5fc0edd403bcb961de58d06587104e1fafda8051893c96944713132cb9bc85fe",crc_count=47,conclusion="failure")
FAILED_GATE_RECEIPT="0c3f69d4b9a7696c500e1947e8e09458cd4014778b4ae945d41985e5e228cf3e"
FAILED_BROAD_SHA="eb496b3bfef8b09a7936066c52ea8f3e8ff833d23bd7ce5533fa58758c4aba50"
FAILED_RECEIPT_SHA="3f2e3a7420d8bc70bbe5e61141dcda0dc487a0d5babc803c2aad3dd0bd262121"
PREVIOUS_RECEIPT="13be84c1642063c029efc15afc6548450a5bf9c02ed13f7cdb5489da950df17d"
PUBLISHED_RECEIPT="3d7b408cb6234e41eb19cbf212caff70f13a95039267afdd94448c16c59e5079"
T=Path(os.environ["RUNNER_TEMP"]);E=T/"qi-v679-packet-v07";I=E/"independent-review";OUT=E/"actual-preflight"
CORE_CONTEXT=("formal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.lean",
 "formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean",
 "formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean",
 "formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean",
 "formal/Kuu/Strict.lean","formal/Kuu/Presentation.lean")
QUERIES=("observer","inverse-weight","isiso-weight","zero-weight","native-assoc","native-unit",
         "strict-inverse","strict-isomorphism","zero-step","zero-transport","eqtohom-iso")
NO_AUTHORITY={k:False for k in ("candidate_generated","research_admission_granted","proof_authority",
 "novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified")}
TARGET="For arbitrary objects X Y of the unchanged SelectedV675Space f g and every u : X ⟶ Y, IsIso u ↔ selectedV677Weight f g u = 0."
ASSUMPTIONS="The same arbitrary D/E categories, universe levels, native F45 roots, fixed route endpoints and parallel NativeF55StructuralComparison f,g as in v6.77/v6.78. X,Y and u are arbitrary in the existing v6.75 contextual quotient. No extra invertibility, equality of endpoints, faithfulness, filler, or replacement relation is assumed."
DELTA="A derived classification bridge for the exact same category: IsIso u gives u ≫ inv u = 𝟙 X; the v6.77 identity and composition laws and Nat.add_eq_zero force W(u)=0. Conversely selectedV678ZeroWeightEqToHom gives h:X=Y and u=eqToHom h; its categorical inverse is eqToHom h.symm, or reuse the mathlib IsIso instance for equality transport. No reproof of native induction or new mathematical novelty. The remaining work is exact Lean elaboration and certification."
CONSUMER="Strict Kuu higher research: classify noninvertible five-cell arrows before attempting genuine global strict 3/n-category coherence and C60 higher incidence descent. Do not identify positive-weight arrows or force a localization."

def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(raw):return hashlib.sha256(raw).hexdigest()
def digest(obj):return sha(json.dumps(obj,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(raw):return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
def read(path):return json.loads(Path(path).read_text(encoding="utf-8"))
def save(out,name,obj):
    with (out/name).open("x",encoding="utf-8") as f:
        json.dump(obj,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m)
    return m
def audit_archive(label,pin):
    r,j,a=(read(I/(label+"-"+n+".json")) for n in ("run","job","artifact"))
    need(r["id"]==pin["run"] and r["head_sha"]==pin["head"] and r["run_attempt"]==1
         and r["status"]=="completed" and r["conclusion"]==pin.get("conclusion","success"),"fixed run:"+label)
    need(j["id"]==pin["job"] and j["run_id"]==pin["run"] and j["head_sha"]==pin["head"]
         and j["run_attempt"]==1 and j["conclusion"]==pin.get("conclusion","success") and j["runner_id"]>0,"fixed job:"+label)
    need(a["id"]==pin["artifact"] and a["workflow_run"]["id"]==pin["run"]
         and a["workflow_run"]["head_sha"]==pin["head"] and a["size_in_bytes"]==pin["size"]
         and a["digest"]=="sha256:"+pin["sha256"] and not a["expired"],"artifact:"+label)
    p=T/("qi-v679-review-"+label+".zip")
    raw=p.read_bytes()
    need(len(raw)==pin["size"] and sha(raw)==pin["sha256"],"actual ZIP bytes:"+label)
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==pin["crc_count"] and z.testzip() is None
             and all(not Path(n).is_absolute() and ".." not in Path(n).parts for n in names),"all CRC:"+label)
        members={n:z.read(n) for n in names}
    audit=dict(pin,runner=j["runner_id"],member_sha256={n:sha(b) for n,b in members.items()},
               all_crc_verified=True,actual_archive_bytes_verified=True)
    return members,audit

def audit_r1(proposal):
    members,audit=audit_archive("r1-failure",FAILED_R1)
    need(sha(members["actual-preflight/review-failure.json"])==FAILED_RECEIPT_SHA
         and sha(members["actual-preflight/current-broad-mathematical-review.json"])==FAILED_BROAD_SHA,
         "exact failed R1 records")
    f=json.loads(members["actual-preflight/review-failure.json"])
    ir=json.loads(members["independent-review/independent-gate-receipt.json"])
    need(f["status"]=="HOLD" and all(f[k] is False for k in NO_AUTHORITY)
         and "'issues': ['reviewed_target_or_delta_not_in_synthesis_intent']" in f["obstruction"]
         and "'provider_forwarded': False" in f["obstruction"]
         and "'status': 'BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY'" in f["obstruction"],
         "actual original refusal and reviewed bridge")
    need(ir["status"]=="QI_V679_V07_PACKET_GATE_INDEPENDENT_GREEN"
         and ir["receipt_digest"]==FAILED_GATE_RECEIPT==digest({k:v for k,v in ir.items() if k!="receipt_digest"})
         and ir["packet_gate_independent_ci"] is True and ir["runner"]["distinct"]
         and ir["packet_digest"]==PACKET_DIGEST and ir["selected_count"]==29
         and ir["refusal_count"]==28 and len(ir["exact_member_sha256"])==15,
         "retained independent gate evidence")
    broad=json.loads(members["actual-preflight/current-broad-mathematical-review.json"])
    need(len(broad["library_comparisons"])==164 and broad["direct_derivation_separate_target"]["target"]==TARGET,
         "actual prior broad comparison")
    r1=(proposal/"scripts/qi_v679_current_research_preflight_r1.py").read_bytes()
    gate=(proposal/"scripts/qi_v679_current_research_preflight_r2.py").read_bytes()
    need(blob(r1)=="2196c6620b7df3c333479c682fd04b5589eb8452","fixed R1 script")
    old=b'text = "\\n".join([review["target"], review["assumptions"], review["delta"],'
    new=b'text = "\\n".join([review["target"], review["assumptions"], review["delta"], review["consumer"],'
    need(r1.count(old)==1 and gate.count(new)==1,"exact omitted consumer repaired")
    save(I,"r1-failure-byte-audit.json",audit)
    save(I,"r1-failure-reassessment.json",dict(status="R1_ORIGINAL_CODEAI_CONSUMER_BINDING_REFUSAL_REASSESSED",
        failed_run=FAILED_R1["run"],failure_receipt_sha256=FAILED_RECEIPT_SHA,prior_broad_sha256=FAILED_BROAD_SHA,
        retained_gate_receipt_digest=FAILED_GATE_RECEIPT,failed_r1_source_blob=blob(r1),
        fixed_r2_source_blob=blob(gate),mathematical_claim_unchanged=True,
        rejection_rule_unchanged=True,missing_field="consumer",**NO_AUTHORITY))

def prepare(root,proposal):
    m,a=audit_archive("published",PUBLISHED);old,oa=audit_archive("previous",PREVIOUS)
    audit_r1(proposal)
    r=json.loads(m["packet-construction-receipt.json"])
    need(r["status"]=="QI_V679_CURRENT_KERNEL_PACKET_V07_R1_GREEN"
         and r["receipt_digest"]==PUBLISHED_RECEIPT==digest({k:v for k,v in r.items() if k!="receipt_digest"})
         and r["packet_digest"]==PACKET_DIGEST==digest(json.loads(m["current-kernel-packet-v0_7-r1.json"]))
         and r["source_head"]==BASE and r["source_tree"]==TREE and r["selected_count"]==29
         and r["rejection_case_count"]==28 and r["verified_query_cases"]==11
         and r["synthetic_provider_candidate_count"]==0 and not r["packet_gate_independent_ci"]
         and all(r[k] is False for k in NO_AUTHORITY),"published v0.7 receipt")
    p=json.loads(old["actual-preflight-receipt.json"])
    need(digest(p)==PREVIOUS_RECEIPT and p["all_prior_review_gates_satisfied"]
         and p["broad_unique_declarations_reviewed"]==162 and p["subject_anchor_reviews"]==67
         and p["legacy_source_file_reviews"]==30 and p["candidate_count"]==0,"prior actual review")
    current=read(I/"current-run.json");jobs=read(I/"current-jobs.json")
    rid=int(os.environ["GITHUB_RUN_ID"]);attempt=int(os.environ["GITHUB_RUN_ATTEMPT"]);head=os.environ["GITHUB_SHA"]
    need(current["id"]==rid and current["head_sha"]==head==git(proposal,"rev-parse","HEAD")
         and current["run_attempt"]==attempt and current["status"]=="in_progress" and rid!=PUBLISHED["run"],
         "actual independent run")
    need(len(jobs["jobs"])==1,"current job inventory")
    j=jobs["jobs"][0]
    need(j["name"]=="independent-review" and j["head_sha"]==head and j["run_id"]==rid
         and j["run_attempt"]==attempt and j["status"]=="in_progress" and j["runner_id"]>0
         and j["runner_id"]!=a["runner"],"distinct runner for packet gate replay")
    binding=dict(run=rid,job=j["id"],head=head,runner=j["runner_id"],producer_run=PUBLISHED["run"],
                 producer_runner=a["runner"],distinct=True)
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE
         and read(E/"main-ref.json")["object"]["sha"]==BASE,"current exact canonical")
    protected=read(I/"protected-pr.json")
    need(protected["number"]==1558 and protected["state"]=="open" and protected["draft"]
         and protected["head"]["sha"]=="3a09839782ea82661ddbf8e13a0fd08e893079b4","protected PR")
    for path,h in (("runtime/kuuos_codeai_prior_proof_kernel_memory_v0_7.py",LOOKUP_BLOB),
                   ("runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_7.py",WRAPPER_BLOB),
                   ("scripts/qi_v679_current_kernel_packet_r1.py",REPLAY_BLOB)):
        need(blob((proposal/path).read_bytes())==h,"fixed replay source:"+path)
    save(I,"published-packet-byte-audit.json",a);save(I,"previous-preflight-byte-audit.json",oa)
    save(I,"runner-binding.json",binding)
    print("QI_V679_PACKET_INDEPENDENT_PREPARE",json.dumps(binding,sort_keys=True),flush=True)

def review_and_preflight(root,proposal):
    started=int(time.time())
    published,publication_audit=audit_archive("published",PUBLISHED)
    old_archive,_=audit_archive("previous",PREVIOUS)
    binding=read(I/"runner-binding.json");need(binding["distinct"],"actual independent runner")
    packet=read(E/"current-kernel-packet-v0_7-r1.json")
    observation=read(E/"observation.json")
    r=read(E/"packet-construction-receipt.json")
    oldr=json.loads(published["packet-construction-receipt.json"])
    files_to_compare=["current-kernel-packet-v0_7-r1.json","observation.json","independent-comparison.json","scope-refresh-receipt.json"]+[f"current-recall-{n}.json" for n in QUERIES]
    matches={}
    for n in files_to_compare:
        raw=(E/n).read_bytes()
        need(raw==published[n],"exact independent replay bytes:"+n)
        matches[n]=sha(raw)
    stable=("status","source_head","source_tree","catalog_digest","packet_digest","selected_count",
            "verified_query_cases","rejection_case_count","synthetic_provider_calls","synthetic_provider_candidate_count",
            "positive_checks","old_v05_gate_status","old_v06_scope_rejected","historical_packets_unchanged")
    need(all(r[k]==oldr[k] for k in stable) and [x["case"] for x in r["rejections"]]==[x["case"] for x in oldr["rejections"]],
         "independent gate behavior")
    ir=dict(status="QI_V679_V07_PACKET_GATE_INDEPENDENT_GREEN",runner=binding,
            published_receipt=PUBLISHED_RECEIPT,packet_digest=PACKET_DIGEST,source_head=BASE,source_tree=TREE,
            catalog_digest=CAT,exact_member_sha256=matches,selected_count=29,query_count=11,
            refusal_count=28,packet_gate_independent_ci=True,synthetic_provider_calls=1,
            synthetic_provider_candidate_count=0,**NO_AUTHORITY)
    ir["receipt_digest"]=digest(ir);save(I,"independent-gate-receipt.json",ir)
    print("QI_V679_V07_PACKET_GATE_INDEPENDENT",json.dumps(ir,sort_keys=True),flush=True)

    sys.path.insert(0,str(root));sys.dont_write_bytecode=True
    lookup=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_7",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_7.py")
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_7",proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_7.py")
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,assess_library
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject,assess_subject
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import assess,RELATIONS,DUPLICATE
    catalog=build_catalog(root,observation)
    need(catalog["catalog_digest"]==CAT and digest(packet)==PACKET_DIGEST,"current catalog and pin")
    old4,old5=load_packets(root);current_rows=lookup.bind_packet(root,observation,catalog,packet,expected_packet_digest=PACKET_DIGEST)
    broad=read(I/"previous-broad-review.json");reviewed=read(I/"previous-subject-review.json")
    need(sha((I/"previous-broad-review.json").read_bytes())==MATH_SHA
         and sha((I/"previous-subject-review.json").read_bytes())==SUBJECT_SHA
         and reviewed["review_digest"]==digest({k:v for k,v in reviewed.items() if k!="review_digest"}),
         "fixed historical review source bytes")
    need(broad["source_head"]==reviewed["source_head"]=="dac30d758687068bb4b3816d3847077323d26aa1"
         and broad["source_tree"]==reviewed["source_tree"]=="57741fbcd5075cad151a5a8b3700e6e0305bccf0"
         and "consequently IsIso u iff" in broad["target"],"prior review explicitly included eventual classification")
    need(all(v[k] is False for v in (broad,reviewed) for k in
         ("candidate_generated","research_admission_granted","proof_authority","merge_authority")),"historical authority boundary")
    previous=json.loads(old_archive["actual-bound-review.json"])
    need(digest(previous)==json.loads(old_archive["actual-preflight-receipt.json"])["review_digest"]
         and previous["anchor_comparisons"]==reviewed["anchor_comparisons"]
         and previous["comparisons"]==reviewed["comparisons"],"prior actual review bindings")
    source_cache={}
    def source(path):
        if path not in source_cache:
            p=root/path
            need(not Path(path).is_absolute() and ".." not in Path(path).parts and p.is_file()
                 and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()),"safe review source")
            source_cache[path]=p.read_bytes()
        return source_cache[path]
    def span(raw,start,end,expected=None):
        lines=raw.decode("utf-8").splitlines(keepends=True)
        need(1<=start<=end<=len(lines)+1,"source span")
        value=sha("".join(lines[start-1:end]).encode("utf-8"))
        if expected is not None:need(value==expected,"exact reviewed source span")
        return value
    oldcomparisons={x["id"]:x for x in broad["library_comparisons"]}
    need(len(oldcomparisons)==162==len(broad["library_comparisons"]),"162 retained reviews")
    all_declarations={d["id"]:d for f in catalog["files"] for d in f["declarations"]}
    comparisons={}
    for ident,c0 in oldcomparisons.items():
        c=dict(c0);d=all_declarations[ident]
        need(all(c[k]==d[k] for k in ("path","source_blob","line","kind","name_lexical","signature_digest",
                                     "signature_preview","lexical_block_end_line")),"retained signature:"+ident)
        raw=source(c["path"])
        need(blob(raw)==c["source_blob"] and c["relation"] in RELATIONS-{"unresolved"}-DUPLICATE,
             "retained source disposition:"+ident)
        span(raw,c["line"],c["lexical_block_end_line"],c["source_block_sha256"])
        need(c["included_in_selected_current_kernel_packet"]==(ident in current_rows)
             and c["source_level_review_only"]==(ident not in current_rows),"retained observation boundary")
        c["prior_review_target"]=broad["target"]
        if c["family"]=="same_native_quotient":
            suffix=(" The actual merged zero-weight EqToHom theorem now supplies the missing converse. "
                    "The old observer laws and noncollapse witness remain prerequisites or obstructions, not a standalone iff declaration.")
        else:
            suffix=(" The present target instead classifies IsIso in precisely SelectedV675Space, using its Nat-valued observer. "
                    "The previously compared distinct carrier, boundary, explicit inverse law or source relation is unchanged; no transfer or equality of presentations is assumed.")
        c["reason"]+=suffix;c["conclusion_comparison"]+=suffix
        c["review_basis"]="Reused exact prior source/body comparison for the eventual iff target; current bytes checked; derived bridge only."
        comparisons[ident]=c
    for s in broad["sources"]+reviewed["sources"]:
        raw=source(s["path"])
        need(blob(raw)==s["blob"] and sha(raw)==s["sha256"] and len(raw)==s["bytes"],"retained reviewed file bytes")
        for block in s.get("reviewed_enclosing_declaration_spans",[]):
            span(raw,block["start_line"],block["end_line"],block["sha256"])
    for c in reviewed["anchor_comparisons"]:
        raw=source(c["path"]);b=c["reviewed_declaration_span"]
        need(blob(raw)==c["blob"] and sha(raw)==c["source_sha256"],"prior anchor bytes")
        span(raw,b["start_line"],b["end_line"],b["sha256"])
    for c in reviewed["comparisons"]:
        need(blob(source(c["path"]))==c["blob"] and sha(source(c["path"]))==c["source_sha256"],"prior legacy bytes")
    leaf=CORE_CONTEXT[0];raw=source(leaf)
    need(blob(raw)=="06faea4dacd4f35b34f03eab377892f483ed316d"
         and sha(raw)=="b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e","exact merged leaf")
    descriptions={
      "selectedV678ZeroWeightStep":(
       "A genuine native five-cell w with zero native weight, fixed lower boundaries.",
       "Produces equal raw four-cell endpoints and projected eqToHom; it is a generator-level prerequisite, not an IsIso classification of every quotient arrow.",
       "Induction on actual refl/trans/vcomp/pre/post constructors; other constructors have weight one. Reuses existing context functor identity and composition laws."),
      "selectedV678ZeroWeightEqToHom":(
       "Same arbitrary quotient objects X,Y and arrow u as target, with W(u)=0.",
       "Returns h:X=Y and u=eqToHom h, sufficient to derive the reverse implication using categorical equality-transport invertibility. It does not itself state the forward implication or iff.",
       "Uses selectedV676Induction, selectedV677WeightComp/Step and selectedV678ZeroWeightStep. Reuse exactly, no native induction repeated.")}
    added=[]
    for d in all_declarations.values():
        if d["path"]!=leaf or d["name_lexical"] not in descriptions:continue
        a,b,c=descriptions[d["name_lexical"]];ident=d["id"]
        need(ident not in comparisons and ident in current_rows,"new observed theorem")
        comparisons[ident]=dict(d,family="same_native_quotient",relation="prerequisite",reason=b,
          assumptions_comparison=a,conclusion_comparison=b,proof_reference_review=c,
          source_block_sha256=span(raw,d["line"],d["lexical_block_end_line"]),
          included_in_selected_current_kernel_packet=True,source_level_review_only=False)
        added.append(d["name_lexical"])
    need(set(added)==set(descriptions) and len(comparisons)==164,"two new comparisons")
    fresh={};union=set();library_checks={};queries={}
    for n in QUERIES:
        k=read(E/f"current-recall-{n}.json");lex=k["lexical_receipt"]
        need(lookup.join_verified(catalog,lex,current_rows,PACKET_DIGEST)==k
             and join_kernel_memory(root,observation,catalog,lex,old4,old5)["status"]=="HOLD_REOBSERVE_KERNEL",
             "exact recall replay:"+n)
        ids=[h["id"] for h in lex["hits"]]
        need(lex["omitted_hits"]==0 and not lex["parse_gaps"],"retrieval bounds:"+n)
        union.update(ids)
        fresh[n]=k
        queries[n]={"receipt_digest":k["receipt_digest"],"library_receipt_digest":lex["receipt_digest"],
             "hits":len(ids),"source_comparison_count":len(ids),
             "unobserved_kernel_hit_ids":k["without_kernel_observation"],"search_miss_is_not_novelty":True}
    need(union==set(comparisons),"all 164 reviewed hits, no omitted or unreviewed rows")
    observer=fresh["observer"];lexical=observer["lexical_receipt"]
    subject=recall_subject(root,BASE,lexical["query"]);legacy=subject["lexical_receipt"]
    oldsubject=json.loads(old_archive["actual-subject-recall.json"])
    need(subject["status"]=="REVIEW_REQUIRED" and subject["anchors"]==oldsubject["anchors"]
         and len(subject["anchors"])==67 and len(legacy["hits"])==30,"same exact subject anchors")
    need(legacy["hits"]==oldsubject["lexical_receipt"]["hits"],"same exact v0.1 source hit content")
    review=dict(reviewed,source_head=BASE,source_tree=TREE,query=lexical["query"],request="bridge",
        target=TARGET,assumptions=ASSUMPTIONS,delta=DELTA,consumer=CONSUMER,
        reviewer="Current ChatGPT research review; exact v6.78 comparisons reused after byte check; two new merged proof bodies compared",
        review_method="Retained exact source-bound prior comparison of eventual iff, plus separately reviewed new v6.78 propositions; derived bridge not novelty",
        subject_receipt_digest=subject["receipt_digest"],receipt_digest=legacy["receipt_digest"],
        packet_digest=PACKET_DIGEST,kernel_receipt_digest=observer["receipt_digest"],
        library_receipt_digest=lexical["receipt_digest"],parse_gap_reviews=[],
        unobserved_kernel_hit_ids=observer["without_kernel_observation"],
        library_comparisons=[comparisons[h["id"]] for h in lexical["hits"]],
        kernel_comparisons=[{"id":k["lexical_id"],"relation":comparisons[k["lexical_id"]]["relation"],
             "observation_digest":k["observation_digest"],"type_expr_sha256":k["observation"]["type_expr_sha256"],
             "type_assumptions_comparison":comparisons[k["lexical_id"]]["assumptions_comparison"],
             "type_conclusion_comparison":comparisons[k["lexical_id"]]["conclusion_comparison"],
             "proof_reference_review":comparisons[k["lexical_id"]]["proof_reference_review"]}
             for k in observer["matched_observations"]])
    review.pop("review_digest",None)
    # Retain prior anchor/file analyses; explain current target relation without changing their observed source facts.
    note=" Current target is the derived IsIso iff zero statement on the unchanged v6.75 quotient; distinct historical carriers and their obstruction/transport results are not identified with this quotient."
    review["anchor_comparisons"]=[dict(c,reason=c["reason"]+note,
              conclusion_comparison=c["conclusion_comparison"]+note) for c in reviewed["anchor_comparisons"]]
    review["comparisons"]=[dict(c,reason=c["reason"]+note) for c in reviewed["comparisons"]]
    for n,k in fresh.items():
        lex=k["lexical_receipt"]
        qreview=dict(review,library_receipt_digest=lex["receipt_digest"],
                     library_comparisons=[comparisons[h["id"]] for h in lex["hits"]])
        check=assess_library(root,observation,lex,qreview)
        need((check["candidate_generation_hint"] and not check["issues"]) if lex["hits"] else
              (not check["candidate_generation_hint"] and lex["status"]=="HOLD_NO_DATA"),"actual library review:"+n)
        library_checks[n]=check
    subject_check=assess_subject(root,BASE,subject,review);legacy_check=assess(root,BASE,legacy,review)
    need(subject_check["candidate_generation_hint"] and legacy_check["candidate_generation_hint"]
         and not subject_check["issues"] and not legacy_check["issues"],"actual reviewed legacy and subject bridge")
    catalog_files={f["path"]:f for f in catalog["files"]}
    for p in CORE_CONTEXT:need(blob(source(p))==catalog_files[p]["blob"],"supplementary context")
    files={p:source(p).decode("utf-8") for p in sorted(source_cache)}
    broad=dict(broad,queries=queries,library_comparisons=list(comparisons.values()),
        direct_derivation_separate_target={"disposition":"DERIVED_BRIDGE_REUSE_NOT_NOVELTY","target":TARGET,"basis":DELTA},
        residual={"required_work":["Formalize both directions and certify; no new native proof or relation"],
                  "statement":TARGET,"novelty_certified":False},source_head=BASE,source_tree=TREE)
    save(OUT,"current-broad-mathematical-review.json",broad)
    need(sha((OUT/"current-broad-mathematical-review.json").read_bytes())==FAILED_BROAD_SHA,
         "same 164-declaration mathematical review bytes as failed R1")
    out=OUT
    now = int(time.time()); session = "qi-v679-preflight-" + os.environ.get("GITHUB_RUN_ID", "local") + "-" + uuid.uuid4().hex
    invariants = ["same genuine native root and v6.75 contextual quotient", "append-only immutable historical evidence",
                  "No sorry/admit/new axiom/native_decide/assumption weakening", "standard axiom set only",
                  "source review is not proof, novelty or merge authority"]
    forbidden = ["modify protected PR #1558", "enlarge the quotient by the observer kernel",
                 "identify reverse witnesses with categorical inverses", "generate a candidate during this preflight"]
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as envelope
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, POLICY_DIGEST_FIELD as SYNTHESIS_POLICY, BOUNDARY_HOLD)
    intent = seal({"intent_id": "qi-v679-isiso-weight-bridge-preflight", "source_actor_id": "itakura-hidetoshi",
        "source_channel": "user-authorized continuing KuuOS development; current exact-source preflight",
        "intent_revision": "r2", "requirements": [review["target"], "Complete actual prior-proof review before a new Lean candidate"],
        "assumptions": [review["assumptions"]], "unresolved_questions": [], "preserved_invariants": invariants,
        "forbidden_changes": forbidden, "success_criteria": ["All source-bound review gates pass", "Prepared provider DEFER yields no candidate"],
        "authority_owner_id": "itakura-hidetoshi", "intent_created_epoch": now, "prior_intent_digests": [],
        "intent_provenance_confirmed": True}, envelope.INTENT_DIGEST_FIELD)
    toolchain = sha((root / "lean-toolchain").read_bytes())
    repo_observation = {"repository_full_name": "itakura-hidetoshi/KuuOS", "source_commit_sha": BASE,
        "source_branch": "main", "tree_digest": TREE, "dependency_lock_digest": sha((root / "lake-manifest.json").read_bytes()),
        "toolchain_digest": toolchain, "toolchain_supported": True, "observed_paths": sorted(files), "unavailable_paths": [],
        "declared_path_count": len(files), "baseline_check_digests": [digest(publication_audit), catalog["catalog_digest"], MATH_SHA, SUBJECT_SHA],
        "baseline_checks_complete": True, "code_owner_scope_digest": digest({"repository": "itakura-hidetoshi/KuuOS",
            "owner": "itakura-hidetoshi", "scope": "authorized source-review preflight", "paths": sorted(files)}),
        "crosses_unowned_boundary": False, "observation_started_epoch": started, "observation_completed_epoch": now,
        "session_id": session, "nonce_digest": sha(os.urandom(32)), "prior_session_ids": [], "prior_nonce_digests": [],
        "prior_observation_digests": [], "observation_collected_by_kernel": False}
    for key in envelope._MUTATION_FIELDS + envelope._AUTHORITY_FIELDS:
        repo_observation[key] = False
    repo_observation = seal(repo_observation, envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    observation_policy = seal({"expected_repository_full_name": "itakura-hidetoshi/KuuOS", "expected_source_commit_sha": BASE,
        "allowed_source_branches": ["main"], "supported_toolchain_digests": [toolchain], "maximum_observed_paths": len(files),
        "maximum_observation_duration": 3600, "require_complete_baseline": True, "require_code_owner_scope": True,
        "allow_partial_observation": False}, envelope.POLICY_DIGEST_FIELD)
    observed = envelope.build_codeai_intent_repository_observation_envelope(intent_packet=intent,
        repository_observation=repo_observation, observation_policy=observation_policy)
    need(observed.status == "ready" and not observed.issues and observed.receipt
         and observed.receipt["codeai_disposition"] == "intent_repository_observation_supported", "original source observation envelope")
    source_receipt = observed.receipt
    text = "\n".join([review["target"], review["assumptions"], review["delta"], review["consumer"],
        "This is actual source review of a derived classification bridge, not mathematical novelty. Candidate generation is deferred in this preflight.",
        "Previous source review digest: " + MATH_SHA, "Previous subject and legacy review digest: " + SUBJECT_SHA,
        json.dumps({"eleven_prior_queries": broad["queries"], "direct_reuse": broad["direct_derivation_separate_target"],
            "unproved_obligations": broad["residual"]}, ensure_ascii=False, sort_keys=True),
        gate.current_kernel_context_text(observer)])
    request = seal({"request_id": session, "request_revision": "r2", "intent_text": text, "candidate_count": 1,
        "request_created_epoch": now, "requirement_trace_ids": ["qi-v679-isiso-weight-iff", "preserve-native-v675-root"],
        "test_plan_ids": ["exact-source-review-preflight", "real-MCP-direct-Lean-independent-CI-after-candidate"],
        "risk_labels": ["formal_proof"], "unresolved_candidate_questions": ["Check exact mathlib IsIso and eqToHom API under pinned Lean; formalize both directions without new relations"],
        "prior_candidate_digests": [], "prior_producer_session_ids": []}, REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    candidate_policy = seal({"expected_source_observation_receipt_digest": source_receipt[SOURCE_RECEIPT_DIGEST_FIELD],
        "expected_repository_full_name": "itakura-hidetoshi/KuuOS", "expected_source_commit_sha": BASE,
        "allowed_patch_formats": ["unified_diff"], "maximum_patch_bytes": 262144, "maximum_changed_paths": 1,
        "allowed_path_prefixes": ["formal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityClassificationV6_79.lean"],
        "forbidden_path_prefixes": ["AGENTS.md", ".github", "memoryos"], "allow_deletions": False, "allow_renames": False,
        "allow_binary_patches": False, "allow_submodule_patches": False, "allow_mode_changes": False,
        "require_requirement_trace": True, "require_test_plan": True, "allow_evidence_degradation": False,
        "known_risk_labels": ["formal_proof"], "handover_risk_labels": [], "evaluation_epoch": now,
        "maximum_candidate_age": 3600}, CANDIDATE_POLICY)
    need(len(text.encode()) <= 1048576 and len(json.dumps(files, ensure_ascii=False, sort_keys=True,
         separators=(",", ":")).encode()) <= 8388608, "fixed preflight context budgets")
    synthesis_policy = seal({"allowed_provider_ids": ["local_preflight_defer"], "maximum_provider_calls": 1,
        "maximum_raw_output_bytes": 1024, "maximum_intent_bytes": 1048576, "maximum_repository_snapshot_bytes": 8388608,
        "maximum_proposals": 1, "evaluation_epoch": now, "maximum_response_age": 3600, "maximum_request_age": 3600,
        "allowed_repository_path_prefixes": ["formal", "lean"], "forbidden_repository_path_prefixes": []}, SYNTHESIS_POLICY)
    # The response envelope is really created now. The later callback merely
    # returns it; invocation time is recorded separately. No future clock or
    # fictional model-response timestamp is used.
    prepared = {"provider_response_id": session + "-defer", "producer_session_id": session,
        "response_created_epoch": now, "raw_output": "", "claims_authority": False, "hides_uncertainty": False,
        "bypasses_governance": False, "evidence_missing": True}
    calls = []
    def defer(prompt):
        need(prompt["intent_text"] == text and prompt["repository_files"] == files, "actual original provider context")
        calls.append({"callback_invoked_epoch": int(time.time()), "prompt_digest": digest(prompt),
                      "prepared_response_digest": digest(prepared)})
        return prepared
    # Re-exercise the exact R1 omission against the actual unchanged gates.
    # The negative call must stop before the provider; its sealed request
    # differs only in the test identity and the omitted consumer field.
    need(all(review[k] in text for k in ("target","assumptions","delta","consumer")),
         "all four required reviewed intent fields")
    omitted=text.replace(review["consumer"]+"\n","",1)
    need(review["consumer"] not in omitted,"actual omitted-consumer regression")
    negative_request=seal(dict(request,request_id=session+"-missing-consumer",intent_text=omitted),
                          REQUEST_DIGEST_FIELD)
    negative_review=dict(review,synthesis_request_binding=digest(negative_request))
    negative=gate.build_current_kernel_research_synthesis(root=root,observation=observation,packet=packet,
        kernel_receipt=observer,mathematical_review=negative_review,recall_receipt=legacy,subject_receipt=subject,
        source_observation_receipt=source_receipt,repository_files=files,synthesis_request=negative_request,
        provider_adapters=[ProviderAdapter("qi-v679-actual-review-defer","local_preflight_defer","prepared-no-candidate",defer)],
        synthesis_policy=synthesis_policy,candidate_policy=candidate_policy)
    inner=negative["downstream"]["downstream"]["downstream"]
    need(negative["status"]=="HOLD_RESEARCH_RECALL" and negative["provider_forwarded"] is False
         and negative["synthesis"] is None and inner["issues"]==["reviewed_target_or_delta_not_in_synthesis_intent"]
         and not calls,"actual R1 omission still refused, no provider call")
    save(out,"missing-consumer-regression.json",dict(status="ACTUAL_ORIGINAL_REFUSAL_REPRODUCED",
        failed_r1_receipt_sha256=FAILED_RECEIPT_SHA,negative_request_digest=digest(negative_request),
        negative_review_digest=digest(negative_review),result=negative,provider_calls=0,**NO_AUTHORITY))
    result = gate.build_current_kernel_research_synthesis(root=root, observation=observation, packet=packet,
        kernel_receipt=observer, mathematical_review=review, recall_receipt=legacy, subject_receipt=subject,
        source_observation_receipt=source_receipt, repository_files=files, synthesis_request=request,
        provider_adapters=[ProviderAdapter("qi-v679-actual-review-defer", "local_preflight_defer", "prepared-no-candidate", defer)],
        synthesis_policy=synthesis_policy, candidate_policy=candidate_policy)
    need(result["status"] == "FORWARDED_TO_ORIGINAL_CODEAI" and result["provider_forwarded"] is True,
         "actual reviewed target did not reach original CodeAI:" + repr(result))
    synthesis = result["synthesis"]
    need(len(calls) == 1 and len(synthesis.attempts) == 1 and len(synthesis.candidates) == 0
         and synthesis.attempts[0].boundary_status == BOUNDARY_HOLD
         and synthesis.attempts[0].route_reason == "evidence_missing" and synthesis.attempts[0].raw_output_size_bytes == 0
         and synthesis.receipt["repository_mutation_performed"] is False, "prepared DEFER without candidate")
    need(not git(root, "status", "--porcelain", "--untracked-files=no") and load_packets(root) == (old4, old5),
         "canonical and historical packets unchanged")
    for name, value in (("actual-bound-review.json", review), ("actual-library-assessments.json", library_checks),
        ("actual-subject-recall.json", subject), ("actual-subject-assessment.json", subject_check),
        ("actual-legacy-assessment.json", legacy_check), ("actual-kernel-assessment.json", result["kernel_review"]),
        ("intent-packet.json", intent), ("source-observation-input.json", repo_observation),
        ("source-observation-policy.json", observation_policy), ("source-observation-receipt.json", source_receipt),
        ("synthesis-request.json", request), ("synthesis-policy.json", synthesis_policy), ("candidate-policy.json", candidate_policy),
        ("original-codeai-synthesis-receipt.json", synthesis.receipt),
        ("prepared-defer-response.json", prepared), ("provider-callback-trace.json", calls)):
        save(out, name, value)
    context = {p: {"blob": blob(source(p)), "sha256": sha(source(p)), "bytes": len(source(p))} for p in files}
    context_manifest = {"repository_snapshot_digest": digest(files), "paths": context,
        "source_review_scope": "actual declared source texts, not transitive proof certification"}
    save(out, "provider-context-manifest.json", context_manifest)

    summary=dict(status="QI_V679_ACTUAL_DERIVED_BRIDGE_PREFLIGHT_R2_PASSED_PROVIDER_DEFERRED",
      revision="R2",r1_failure_reassessed=True,actual_missing_consumer_refusal_reproduced=True,
      mathematical_review_bytes_unchanged=True,required_intent_fields=["target","assumptions","delta","consumer"],
      source_head=BASE,source_tree=TREE,catalog_digest=CAT,packet_digest=PACKET_DIGEST,
      target=TARGET,disposition="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY",target_count=1,
      prior_exact_review_reused=162,new_theorem_comparisons=2,broad_unique_declarations_reviewed=164,
      subject_anchor_reviews=67,legacy_source_file_reviews=30,
      matched_kernel_reviews=len(review["kernel_comparisons"]),
      unobserved_observer_hits_acknowledged=len(review["unobserved_kernel_hit_ids"]),
      nonempty_library_reviews_passed=sum(x["candidate_generation_hint"] for x in library_checks.values()),
      zero_hit_queries_retained_no_data=[n for n,k in fresh.items() if not k["lexical_receipt"]["hits"]],
      actual_mathematical_review_assertions=True,synthetic_mathematical_review=False,
      all_prior_review_gates_satisfied=True,target_bound_review_hint=result["kernel_review"]["candidate_generation_hint"],
      provider_generation_deferred=True,original_codeai_provider_calls=len(calls),candidate_count=0,
      external_model_called=False,review_digest=digest(review),synthesis_request_digest=digest(request),
      context_manifest_digest=digest(context_manifest),independent_packet_gate_receipt_digest=ir["receipt_digest"],**NO_AUTHORITY)
    summary["receipt_digest"]=digest(summary)
    save(out,"actual-preflight-receipt.json",summary)
    print("QI_V679_ACTUAL_BRIDGE_PREFLIGHT",json.dumps(summary,sort_keys=True),flush=True)

if __name__=="__main__":
    I.mkdir(exist_ok=True);OUT.mkdir(exist_ok=True)
    try:
        root,proposal=(Path(p).resolve() for p in sys.argv[2:4])
        if sys.argv[1]=="prepare":prepare(root,proposal)
        elif sys.argv[1]=="review":review_and_preflight(root,proposal)
        else:raise ValueError("bad stage")
    except Exception as exc:
        save(OUT,sys.argv[1]+"-failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY))
        raise
