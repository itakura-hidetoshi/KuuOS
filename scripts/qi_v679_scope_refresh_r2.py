#!/usr/bin/env python3
"""Post-merge scope refresh: preserve previous evidence, never confer admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import gzip, hashlib, importlib.util, json, os, subprocess, sys, zipfile
from pathlib import Path
from contextlib import ExitStack

BASE = "4ba78915642c981052e4d092a2bbe0eb5f08cad0"
TREE = "1e1b27a4f8c9247da373980b7b47c6919230492b"
OLD = "dac30d758687068bb4b3816d3847077323d26aa1"
OLD_TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
OLD_CAT = "36889e6dccc3482a56861fc3c9569566661ebfa8039d67d1faa3d82e4b4e10f0"
PACKET = "2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
LEAF = "formal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.lean"
BLOB = "06faea4dacd4f35b34f03eab377892f483ed316d"
LEAF_SHA = "b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
NAMES = ("selectedV678ZeroWeightStep", "selectedV678ZeroWeightEqToHom")
PINS = [["refresh",49041780839,16644504861,5204513,"1b9e09d9f849f14b1801c76e9462a8c0a893288a57a2575b93df214dfcc0488e","047641fe7aed267d6df796eadc8408fc47fbeef2"],["packet",49047260475,16647926737,111889,"4bed862e52643d55470fdfde40a1859520a3ff1f86d6b7c7fbc65da4982dc3ed","0108034e650cd4a172f5653cd5f06519ec71c24f"],["gate",49049792262,16649011058,114316,"7331b9061f33c5208185f4dbdff1cb7cce051786b8db1b536a55696484fb1eaa","a0c3ee00403f10c9b9e1834cd6ddbfbb116f04bf"],["preflight",49051155452,16648534826,107893,"6e17dcb8b194a16e8a53233ab219b609bf0ea2e69e9ec02d91dfb7dbea2f13d0","75e4a7dd0cd2d4f9e6d5a9a86651ba34ed3ae13e"],["independent",49057498156,16653051402,21447071,"5050a3725ebb9d104db5d299b548077dac4e5c13739aa2f589ee15bbce4de7a4","2829dfce01bd848a87e6a074e582905d90ff0a8c"],["publication",49061336577,16653977805,1286480,"2eeb0a3c829afb5e5f2760b9ca00a75ff9c59ab20bd27def77b796c71750b8b5","bc4ed6bad4dadeb10ab700ce22647fb128c209d5"]]
T = Path(os.environ["RUNNER_TEMP"])
E = T/"qi-v679-scope-refresh"

def need(value, reason):
    if not value:
        raise ValueError("HOLD: " + reason)

def read(p):
    return json.loads(p.read_text(encoding="utf-8"))

def save(name, obj):
    with (E/name).open("x", encoding="utf-8") as f:
        json.dump(obj, f, sort_keys=True, ensure_ascii=False, indent=2)
        f.write("\n")

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def archive(stack, row):
    label, run, art, size, dg, head = row
    rm, am = (read(E/(label+"-"+x+".json")) for x in ("run","artifact"))
    need(rm["id"]==run and rm["head_sha"]==head and rm["status"]=="completed"
         and rm["conclusion"]=="success", "producer:"+label)
    need(am["id"]==art and am["size_in_bytes"]==size and am["digest"]=="sha256:"+dg
         and am["workflow_run"]["id"]==run and am["workflow_run"]["head_sha"]==head
         and not am["expired"], "artifact metadata:"+label)
    p = T/("qi-v679-"+label+".zip")
    with p.open("rb") as f:
        actual = hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and actual==dg,"archive bytes:"+label)
    z = stack.enter_context(zipfile.ZipFile(p))
    names = z.namelist()
    need(len(names)==len(set(names)) and z.testzip() is None,"archive CRC:"+label)
    return z, {"run":run,"artifact":art,"sha256":actual,"size":size,"crc_count":len(names),
               "member_names":names}

def main():
    root, prior = (Path(p).resolve() for p in sys.argv[1:3])
    git=lambda *a: subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
    need(git("rev-parse","HEAD")==BASE and git("rev-parse","HEAD^{tree}")==TREE
         and not git("status","--porcelain"),"exact clean checkout")
    need(git("diff","--name-status",OLD,BASE)=="A\t"+LEAF,"single additive leaf")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan,digest,git_blob
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog,tree_hash
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_4 import load_packet,join_kernel_memory as join4
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory as join5,PACKET_DIGESTS
    main_ref=read(E/"main-ref.json")
    commit=read(E/"canonical-commit.json")
    rawtree=read(E/"canonical-tree.json")
    need(main_ref["object"]["sha"]==BASE and commit["sha"]==BASE and commit["tree"]["sha"]==TREE
         and rawtree["sha"]==TREE and rawtree["truncated"] is False,"GitHub-observed scope")
    entries=[{k:x[k] for k in ("path","mode","sha")} for x in rawtree["tree"]]
    need(tree_hash(entries)==TREE,"root tree bytes")
    obs=dict(repository="itakura-hidetoshi/KuuOS",source_head=BASE,source_tree=TREE,
             scope="canonical_main",truncated=False,root_entries=entries)
    save("observation.json",obs)
    with ExitStack() as stack:
        arcs={}; audits={}
        for pin in PINS:
            arcs[pin[0]],audits[pin[0]]=archive(stack,pin)
        save("archive-audits.json",audits)
        a=arcs["refresh"]
        oldobs=json.loads(a.read("observation.json"))
        oldcat=json.loads(gzip.decompress(a.read("catalog.json.gz")))
        need(oldobs["source_head"]==OLD and oldobs["source_tree"]==OLD_TREE
             and tree_hash(oldobs["root_entries"])==OLD_TREE
             and oldcat["catalog_digest"]==OLD_CAT
             and digest({k:v for k,v in oldcat.items() if k!="catalog_digest"})==OLD_CAT,
             "prior catalog")
        before={x["path"]:x for x in oldobs["root_entries"]}
        after={x["path"]:x for x in entries}
        need(set(before)==set(after) and {k for k in before if before[k]!=after[k]}=={"formal"},
             "exact root delta")
        cat=build_catalog(root,obs)
        oldfiles={x["path"]:x for x in oldcat["files"]}
        files={x["path"]:x for x in cat["files"]}
        need(set(files)-set(oldfiles)=={LEAF} and set(oldfiles)<=set(files)
             and all(files[k]==v for k,v in oldfiles.items()),"all old lexical entries retained")
        raw=(root/LEAF).read_bytes()
        leaf=files[LEAF]
        need(git_blob(raw)==BLOB==leaf["blob"] and sha(raw)==LEAF_SHA,"new leaf source")
        names={d["name_lexical"] for d in leaf["declarations"] if d["kind"]=="theorem"}
        need(names==set(NAMES),"two new theorems")
        ind=arcs["independent"]
        prefix="qi-v678-candidate-independent-r2/"
        originals=[prefix+n for n in ("candidate-source.lean","authored-proposal.lean","codeai/admitted-candidate.lean")]
        need(all(n in ind.namelist() and ind.read(n)==raw for n in originals),
             "independent artifact contains exact merged source")
        # Historical failed R1 candidates are preserved, not mistaken for R2.
        failed=[n for n in ind.namelist() if n.rsplit("/",1)[-1]=="candidate-source.lean" and n not in originals]
        need(len(failed)==2 and all(sha(ind.read(n))=="63c0516574eac4041196b9f51a1bb5076d5ea20930a13bcc3f8ef3b1789311cd" for n in failed),
             "preserved historical R1 source distinction")
        cert=json.loads(ind.read(prefix+"independent.json"))
        need(cert["status"]=="QI_V678_ZERO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN" and cert["independent_ci"] is True
             and cert["source_sha256"]==LEAF_SHA and cert["source_blob"]==BLOB,
             "exact independent R2 receipt")
        save("source-role-binding.json",{"certified_members":originals,"historical_failed_members":failed,
             "certified_source_sha256":LEAF_SHA,"historical_failed_source_sha256":"63c0516574eac4041196b9f51a1bb5076d5ea20930a13bcc3f8ef3b1789311cd",
             "previous_refresh_failure_run":49063477220,"previous_refresh_failure_artifact":16655131484})
        need(audits["independent"]["crc_count"]==224,"independent CRC inventory")
        pk=json.loads(arcs["packet"].read("current-kernel-packet-v0_6-r1.json"))
        need(digest(pk)==PACKET and pk["source_head"]==OLD and pk["source_tree"]==OLD_TREE
             and pk["catalog_digest"]==OLD_CAT and len(pk["observations"])==27
             and pk["historical_packet_digests"]==PACKET_DIGESTS,"fixed predecessor packet")
        p4=load_packet(root)
        p4b,p5=load_packets(root)
        need(p4==p4b,"immutable historical packets")
        # Old packet rows remain useful historical provenance, not fresh current kernel evidence.
        retained=[]
        for row in pk["observations"]:
            f=files[row["path"]]
            d=[x for x in f["declarations"] if x["id"]==row["lexical_id"]]
            need(len(d)==1 and f["blob"]==row["blob"]
                 and d[0]["signature_digest"]==row["signature_preview_digest"]
                 and sha((root/row["path"]).read_bytes())==row["original_source_sha256"],
                 "prior observation source drift:"+row["name"])
            retained.append(row["name"])
        spec=importlib.util.spec_from_file_location("old_v06",
                prior/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_6.py")
        gate=importlib.util.module_from_spec(spec);spec.loader.exec_module(gate)
        try:
            gate.bind_packet(root,obs,cat,pk,expected_packet_digest=PACKET)
        except ValueError as exc:
            need("exact current source scope" in str(exc),"wrong old-gate rejection")
            rejection=str(exc)
        else:
            raise ValueError("stale v0.6 packet unexpectedly accepted")
        with gzip.open(E/"catalog.json.gz","xt",encoding="utf-8") as f:
            json.dump(cat,f,sort_keys=True,ensure_ascii=False,separators=(",",":"))
        query=("C60 higher invertibility in the unchanged selected v6.75 quotient: "
               "classify IsIso u iff selectedV677Weight f g u = 0; reuse the v6.78 "
               "zero-weight identity-transport theorem; review obstruction and exact scope.")
        v1=scan(root,BASE,["selectedV677Weight","selectedV678ZeroWeightEqToHom",
                           "selectedV678ZeroWeightStep","NativeV621Five","IsIso","eqToHom"])
        v2=recall_subject(root,BASE,query)
        save("recall-v01.json",v1);save("recall-v02.json",v2)
        queries={"observer":["selectedV677Weight","selectedV676RetainsLoop"],
                 "inverse-weight":["weight","inverse"],"isiso-weight":["weight","isiso"],
                 "zero-weight":["weight","zero"],"native-assoc":["NativeV621Five","vAssoc"],
                 "native-unit":["NativeV621Five","vLeft","vRight"],
                 "strict-inverse":["strict","inverse","quotient"],
                 "strict-isomorphism":["strict","isomorphism","quotient"],
                 "zero-transport":["selectedV678ZeroWeightEqToHom"],
                 "zero-step":["selectedV678ZeroWeightStep"],
                 "eqtohom-iso":["eqToHom","IsIso"]}
        results={}
        oldids={x["lexical_id"] for x in pk["observations"]}
        for label,terms in queries.items():
            mode="any" if label in ("observer","native-unit") else "all"
            lex=search_catalog(cat,query,terms=terms,mode=mode,limit=500)
            k4=join4(root,obs,cat,lex,p4);k5=join5(root,obs,cat,lex,p4,p5)
            hits=lex["hits"]
            old=([x["id"] for x in json.loads(a.read("recall-v03-"+label+".json"))["hits"]]
                 if label in tuple(queries)[:8] else [])
            save("recall-v03-"+label+".json",lex)
            save("recall-v04-"+label+".json",k4)
            save("recall-v05-"+label+".json",k5)
            results[label]={"status":lex["status"],"total_hits":lex["total_hits"],
                "omitted_hits":lex["omitted_hits"],"retained_prior_packet_hits":
                [h["id"] for h in hits if h["id"] in oldids],
                "new_leaf_hits":[h["id"] for h in hits if h["path"]==LEAF],
                "prior_query_hits_missing_from_returned_page":sorted(set(old)-{h["id"] for h in hits}),
                "v05_status":k5["status"],"receipt_digest":lex["receipt_digest"]}
            if label in ("zero-transport","zero-step"):
                expected=NAMES[1] if label=="zero-transport" else NAMES[0]
                need(lex["status"]=="REVIEW_REQUIRED" and
                     len([h for h in hits if h["path"]==LEAF and h["name_lexical"]==expected])==1,
                     "new theorem exact recall")
        need(not git("status","--porcelain","--untracked-files=no"),"canonical tracked drift")
        receipt={"status":"QI_V679_SCOPE_REFRESH_R2_REVIEW_REQUIRED",
            "source_head":BASE,"source_tree":TREE,"previous_head":OLD,
            "catalog_digest":cat["catalog_digest"],"prior_packet_digest":PACKET,
            "old_scope_rejection":rejection,"historical_rows_source_bound":retained,
            "additional_theorems":sorted(names),"new_leaf_source_sha256":LEAF_SHA,
            "previous_lexical_files":len(oldfiles),"current_lexical_files":len(files),
            "previous_named_declarations":oldcat["named_declaration_preview_count"],
            "current_named_declarations":cat["named_declaration_preview_count"],
            "parse_gap_count":cat["parse_gap_count"],"queries":results,
            "v01_status":v1["status"],"v02_status":v2["status"],
            "required_next":"Fresh selected kernel observations or separately certified exact dependency transport; mathematical review of residual IsIso iff zero; no candidate yet.",
            "fresh_kernel_reobservation":False,"independent_current_scope_gate":False,
            "candidate_generated":False,"research_admission_granted":False,
            "proof_authority":False,"novelty_certified":False,"execution_authority":False,
            "merge_authority":False,"full_transitive_proof_dependencies_verified":False}
        receipt["receipt_digest"]=digest(receipt)
        save("scope-refresh-receipt.json",receipt)
        print("QI_V679_SCOPE_REFRESH",json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)

if __name__=="__main__":
    try:
        main()
    except Exception as exc:
        save("failure.json",{"status":"HOLD","obstruction":repr(exc),
            "candidate_generated":False,"research_admission_granted":False})
        raise
