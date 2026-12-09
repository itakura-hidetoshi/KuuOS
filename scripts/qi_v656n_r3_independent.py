#!/usr/bin/env python3
"""v6.56N R3 independent verification: exact certified source pin; replay N3/N2/N1 and historical X evidence; distinct runner; no candidate regeneration or canonical mutation."""
from copy import deepcopy
from dataclasses import asdict
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, zipfile
from pathlib import Path
import qi_v656x_r2_codeai_import as hist
CUR=hist.CUR
sb=hist.sb
need,read,save,sha,cmd,blob=hist.need,hist.read,hist.save,hist.sha,hist.cmd,hist.blob
audit,good,structured,normalized=hist.audit,hist.good,hist.structured,hist.normalized
run,digest,module_path,snapshot=hist.run,hist.digest,hist.module_path,hist.snapshot
obs,synth,seal,canonical_digest=hist.obs,hist.synth,hist.seal,hist.canonical_digest
SOURCE_RECEIPT_DIGEST_FIELD=hist.SOURCE_RECEIPT_DIGEST_FIELD
CANDIDATE_DIGEST_FIELD=hist.CANDIDATE_DIGEST_FIELD
write,fixture=hist.write,hist.fixture
NATIVE,AX=hist.NATIVE,hist.AX
BASE,TREE=hist.BASE,hist.TREE
PARENT,PNS=hist.PARENT,hist.PNS
R2_HEAD="a0801eef2db93adaa6a0e76c5bff63892a67f648"
R2_TREE="07ca2ba6ffad49bdf5c5c361991a958ae8070ed1"
R2_BRANCH="validation/qi-v656x-r2-codeai-historical-import-20261209"
R2_RUN=48283269626
R2_JOB=148231168690
R2_ART=16272239145
R2_SIZE=221641998
R2_SHA="c42c80b99c72827fa7c77d0f21cf49d95ebab4c876e83aac2fe2fc9031b54802"
R2_MEMBER_HASHES={"binding.json":"e5863157074b908ced50b696ba3bca812cba92ac2af7ff3fac67bc48022b1623","sandbox.json":"45e2f9e008ac1d95c8918a023be5e6df8f413308e82f11d559bc60d95f977ab3","r1-archive-audit.json":"43768074e649efee76aae9c4ec61688a765e62ac88bc3a453db946e11fe15358","codeai/synthesis-receipt.json":"f1f33193e04eda85cb6842fc155416a555d31ecf315ec13e2208f30019f09fce","extended-inputs-before.json":"e227268e9bb8a3a639d01039adab1f927cb7fd10b1829a5a649ad33c0368f85c","attempts/explicit-historical-v5-278-import/mcp-full.json":"d6f0d478e0b9bc4084985f434c3b6756d9c1f019dfddf31e3beda30b4482c7d4","attempts/explicit-historical-v5-278-import/declaration-observations.json":"668ff79763e78b07d596c1564131d07ec8006cafd6be15dd57b7008c4a589afb","attempts/explicit-historical-v5-278-import/mcp.json":"0e0e559faba0da7b19a3a553eae3501eeeee51e9ae94c3548a94dc6044a08fa0","attempts/explicit-historical-v5-278-import/candidate-source.lean":"2da4fe56f9a1447d59f8da3b02f3e2413d7c7d429a888c3c2c9d0c5fdac2b9e9"}
FORBIDDEN_INHERITED={"pentagonalSlotIndex_bijective._native.native_decide.ax_1_1",*("pentagonalSlotIndex_next._native.native_decide.ax_1_"+str(i) for i in range(1,6))}
SOURCE=Path("formal/KUOS/Architecture/QiC60NativeWitnessedHigherTransportV6_56N.lean")
MOD="KUOS.Architecture.QiC60NativeWitnessedHigherTransportV6_56N"
NS="KUOS.Architecture.QiC60SharedEdgeV656N."
SCRIPTPATH="scripts/qi_v656n_r3_independent.py"
WF=".github/workflows/qi-v656n-r3-independent.yml"
SPEC=("QiC60NativeWitnessedHigherTransportV6_56N","236abe2018fd7a16bc3726980bff771458d49606",None,346,38,14,[PARENT,"Kuu.F112.Overlap"])

def inventory(txt,spec):return hist.inventory(txt,spec)

def replay_r2(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656-r2-original.zip";pref="qi-v656x/"
    r=read(t/"v656-r2-run.json");a=read(t/"v656-r2-artifact.json")
    j=next(x for x in read(t/"v656-r2-jobs.json")["jobs"] if x["id"]==R2_JOB)
    need(r["id"]==R2_RUN and r["head_sha"]==R2_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R2_RUN")
    need(a["id"]==R2_ART and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2_HEAD and a["size_in_bytes"]==R2_SIZE and a["digest"]=="sha256:"+R2_SHA and not a["expired"],"R2_ART")
    need(j["head_sha"]==R2_HEAD and j["conclusion"]=="failure","R2_JOB")
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_SHA,"R2_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==69 and z.testzip() is None,"R2_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in R2_MEMBER_HASHES.items()),"R2_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        d="attempts/explicit-historical-v5-278-import/"
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json")
        need(b["head"]==R2_HEAD and b["tree"]==R2_TREE and b["base"]==BASE and b["run"]==R2_RUN and b["source_blob"]==hist.SPEC[1] and z.read(pref+"original-source.lean")==original,"R2_BINDING")
        need(cert["status"]=="HOLD" and cert["head"]==R2_HEAD and cert["stage"]=="actual_mcp" and cert["direct"] is None and cert["lake"] is None and not cert["merge_authority"] and not cert["independent_ci"],"R2_SCOPE")
        need(cert["attempts"]==sel["attempts"] and len(sel["attempts"])==1 and sel["selected"] is None and sel["attempts"][0]["stable_inputs"] and sel["attempts"][0]["preserved_r1_axiom_sets"],"R2_ATTEMPT")
        source=z.read(pref+d+"candidate-source.lean")
        need(source==hist.repaired_form(original.decode()).encode()==z.read(pref+"codeai/explicit-historical-v5-278-import/candidate-source.lean"),"R2_EXACT_IMPORT")
        term=q(d+"declaration-observations.json");full=structured(q(d+"mcp-full.json"));m=q(d+"mcp.json")
        ds=hist.inventory(source.decode(),hist.REPAIRED_SPEC);names=[x["name"] for x in ds]
        need([x["name"] for x in term]==names and len(term)==24 and all(x["print_observed"] for x in term),"R2_TERMINAL")
        need(not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()),"R2_COVERAGE")
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),hist.NS,names)
        need(aa==m["axioms"] and not issues["missing"] and not issues["extra"] and not issues["duplicate"],"R2_RAW_AXES")
        clean={n:v for n,v in aa.items() if set(v)<=AX}
        affected={n:v for n,v in aa.items() if set(v)-AX}
        need(set(clean)==hist.R1_GOOD and len(affected)==18 and all(FORBIDDEN_INHERITED<=set(v) and set(v)<=AX|FORBIDDEN_INHERITED|{"sorryAx"} for v in affected.values()),"R2_INHERITED_AXES")
        bad={x["name"] for x in term if x["local_diagnostics"]}
        need(bad=={"selectedV656XNativeSites_exact","selectedV656XAppendFive"} and {n for n,v in affected.items() if "sorryAx" in v}==bad,"R2_DIRECT_ERRORS")
        for i,x in enumerate(v for v in term if v["kind"]=="theorem"):
            if x["individual"] is not None:
                v=structured(q(d+f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==clean[x["name"]],"R2_CLEAN_THEOREM")
        need(q("extended-inputs-before.json")==q(d+"inputs-after-mcp.json") and q(d+"after-mcp-differences.json")==[],"R2_STABLE_EXTENDED")
        need(hashes["v656-r1-original.zip"]==hist.R1_SHA,"R1_NESTED")
        for n in ("v656-r1-original.zip","v656-r1-run.json","v656-r1-jobs.json","v656-r1-artifact.json"):write(t/n,z.read(n))
        save(out/"r2-archive-audit.json",dict(status="EXACT_R2_HISTORICAL_AXIOM_OBSTRUCTION",run=R2_RUN,job=R2_JOB,artifact=R2_ART,sha256=R2_SHA,member_sha256=hashes,terminal=term,forbidden_inherited=sorted(FORBIDDEN_INHERITED),affected=affected,clean=clean,direct_errors=sorted(bad)))
        return full,term,clean,q("inputs-before.json")


N1_HEAD="3acfae68ba777558dca7797a7c458fa12edceeef"
N1_TREE="62e84055e4ce5abb4add216c60eeccce0902354b"
N1_BRANCH="validation/qi-v656n-r1-native-overlap-20261209"
N1_RUN=48287467712
N1_JOB=148245888561
N1_ART=16276130846
N1_SIZE=222655252
N1_SHA="41a08477e196216f49762b288bde2953e7d1d8a807d97f669b66ee4d61094ed0"
N1_SRC="9763d9766643de0f1dca77578e92c2080700e7f88e4d67368442dec3e2755822"
N1_FIXED={
 "binding.json":"e03b94eb1278028068535f149349cdf67f0e9b57843408bd6b6fa97308ef34e5",
 "sandbox.json":"25718920485f85e8367a4d197649d5ea714b09feaab10fea3ade71770157c9ba",
 "repair-selection.json":"4f53c6d3bd090f28299557e6f4e9561b8a57f4042ff6c34f0204a9f3dd6e68db",
 "codeai/synthesis-receipt.json":"4e19b8ad09d652fbe7eb4e6c35d425e658b34cf6c5fecbe6e83ccac4284b5153",
 "codeai/portfolio.json":"45d4f1b8b96a3e9b8aa3d99f59a05e893680bc2fc5815d0908956372c6e5305a",
 "original-source.lean":N1_SRC,
 "attempts/native-existing-overlap-alternative/candidate-source.lean":N1_SRC,
 "attempts/native-existing-overlap-alternative/declaration-observations.json":"dc5c7f232bbc31e1c0004b44e90f490d441cc4cbfd0d75b965ab1930430b52ae",
 "attempts/native-existing-overlap-alternative/mcp-full.json":"f6f7dd0f177960fa301229a4c0e5aec4e7104791e4782deeadc7d1093a16e2d9",
 "attempts/native-existing-overlap-alternative/mcp.json":"312147e95e36f96904052ff2febec718edd606841d77763f1904eab49add1f7a",
 "inputs-before.json":"89f163438386336eb68bbc09cfe866c0c71f0ae1ed3327569d0684119fd2ea4e"}
N1_BAD={"selectedV656NOldSites_roundtrip","selectedV656NPhysicalPath"}
EDITS=json.loads("[[\"  generalize he : selectedV656NSites p = xs\\n\",\"  unfold selectedV656NOldSites\\n  generalize he : selectedV656NSites p = xs\\n\"],[\"    Zigzag (Site.edge e) (Site.edge f) :=\\n\",\"    Kuu.F112.Physical.Zigzag (Site.edge e) (Site.edge f) :=\\n\"]]")
def repaired_form(original):
    t=original
    for a,b in EDITS:
        need(t.count(a)==1,"EXACT_REPAIR_ANCHOR")
        t=t.replace(a,b,1)
    need(len(t.splitlines())==347,"EXACT_REPAIR_LINES")
    need([(x["kind"],x["name"]) for x in inventory(t,SPEC)]==[(x["kind"],x["name"]) for x in inventory(original,SPEC)],"EXACT_DECLARATION_RETENTION")
    return t

def replay_n1(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656n-r1-original.zip";pref="qi-v656n/"
    r=read(t/"v656n-r1-run.json");a=read(t/"v656n-r1-artifact.json")
    j=next(x for x in read(t/"v656n-r1-jobs.json")["jobs"] if x["id"]==N1_JOB)
    need(r["id"]==N1_RUN and r["head_sha"]==N1_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"N1_RUN")
    need(a["id"]==N1_ART and a["workflow_run"]["id"]==N1_RUN and a["workflow_run"]["head_sha"]==N1_HEAD and a["size_in_bytes"]==N1_SIZE and a["digest"]=="sha256:"+N1_SHA and not a["expired"],"N1_ART")
    need(j["head_sha"]==N1_HEAD and j["conclusion"]=="failure" and any(x["name"]=="Preserve every observation including failure without duplicating the dependency capsule" and x["conclusion"]=="success" for x in j["steps"]),"N1_JOB")
    need(p.stat().st_size==N1_SIZE and sha(p)==N1_SHA,"N1_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==61 and z.testzip() is None,"N1_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in N1_FIXED.items()),"N1_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        d="attempts/native-existing-overlap-alternative/"
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json")
        need(b["head"]==N1_HEAD and b["tree"]==N1_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==N1_RUN and b["source_blob"]==SPEC[1] and b["source_sha256"]==N1_SRC and b["historical_x_source_blob"]==hist.SPEC[1],"N1_BINDING")
        need(z.read(pref+"original-source.lean")==z.read(pref+d+"candidate-source.lean")==original and digest(original)==N1_SRC and original==z.read(pref+"codeai/native-existing-overlap-alternative/candidate-source.lean"),"N1_SOURCE")
        need(cert["status"]=="HOLD" and cert["head"]==N1_HEAD and cert["stage"]=="actual_mcp" and cert["direct"] is None and cert["lake"] is None and cert["historical_X"]=="HOLD" and not cert["merge_authority"] and not cert["independent_ci"] and cert["stable_inputs"] and cert["preserved_corresponding_axiom_sets"],"N1_SCOPE")
        need(sel["status"]=="HOLD" and sel["selected"] is None and not sel["mcp_passed"] and sel["stable_inputs"] and sel["preserved_corresponding_axiom_sets"],"N1_SELECTION")
        native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(native["generated_candidate_count"]==1 and not native["candidate_selected"] and not native["merge_authority_granted"] and portfolio["status"]=="ADMITTED_NOT_CERTIFIED" and len(portfolio["candidates"])==1 and portfolio["candidates"][0]["source_blob"]==SPEC[1] and portfolio["candidates"][0]["source_sha256"]==N1_SRC and portfolio["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"N1_CODEAI_ADD")
        ds=inventory(original.decode(),SPEC);names=[x["name"] for x in ds]
        term=q(d+"declaration-observations.json");full=structured(q(d+"mcp-full.json"));m=q(d+"mcp.json")
        need(q(d+"inventory.json")==ds and [x["name"] for x in term]==names and len(term)==38 and all(x["print_observed"] for x in term),"N1_TERMINAL")
        need(cert["mcp"]==m and not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()),"N1_COVERAGE")
        diag=[x for x in full["items"] if x["severity"] in ("error","warning")]
        need(len(diag)==2 and sorted(x["line"] for x in diag)==[100,109] and all(x["severity"]=="error" for x in diag),"N1_EXACT_DIAGNOSTICS")
        need(any(x["line"]==100 and "'change' tactic failed" in x["message"] and "selectedV656NOldSites p" in x["message"] for x in diag) and any(x["line"]==109 and "Ambiguous term" in x["message"] and "Kuu.F112.Physical.Zigzag" in x["message"] and "CategoryTheory.Zigzag" in x["message"] for x in diag),"N1_REPAIR_JUSTIFICATION")
        need({x["name"] for x in term if x["state"]=="diagnostic_observed"}==N1_BAD and sum(x["state"]=="standard_axioms_observed" for x in term)==36,"N1_STATES")
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),NS,names)
        need(aa==m["axioms"] and len(aa)==38 and not issues["missing"] and not issues["duplicate"] and not issues["extra"],"N1_RAW_AXES")
        prior={n:v for n,v in aa.items() if n not in N1_BAD}
        need(len(prior)==36 and all(set(v)<=AX for v in prior.values()) and all(set(aa[n])-AX=={"sorryAx"} for n in N1_BAD),"N1_AXES_BOUNDARY")
        th=[x for x in term if x["kind"]=="theorem"]
        for i,x in enumerate(th):
            if x["individual"] is not None:
                v=structured(q(d+f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==m["theorems"][x["name"]]==prior[x["name"]],"N1_THEOREM")
        need(len(th)==14 and len(m["theorems"])==13,"N1_INDIVIDUAL_COUNT")
        inp=q("inputs-before.json")
        need(inp==q(d+"inputs-after-mcp.json") and q(d+"after-mcp-differences.json")==[] and len(inp["local"])==1001,"N1_INPUT_STABLE")
        need(hashes["v656-r2-original.zip"]==R2_SHA,"N1_NESTED_R2")
        for n in ("v656-r2-original.zip","v656-r2-run.json","v656-r2-jobs.json","v656-r2-artifact.json"):write(t/n,z.read(n))
        save(out/"n1-archive-audit.json",dict(status="EXACT_N1_FULL_MCP_REOBSERVED",head=N1_HEAD,tree=N1_TREE,run=N1_RUN,job=N1_JOB,artifact=N1_ART,sha256=N1_SHA,member_sha256=hashes,terminal=term,diagnostics=diag,preserved_axioms=prior,source_sha256=N1_SRC))
        return full,term,prior,inp


N2_HEAD="0f2f41a4ccf822ab70fc617a117acefe01cf465f"
N2_TREE="24f1d507b5b33a75601a94fd37d20397b4f01b91"
N2_BRANCH="validation/qi-v656n-r2-codeai-roundtrip-20261209"
N2_RUN=48289963178
N2_JOB=148254518377
N2_ART=16276926397
N2_SIZE=223669538
N2_SHA="afb2ab084e6d495b69b0d0e9f89000aa4bcc05c48ff28c9052beb9f94264697a"
N2_SOURCE="1942c549241dcd263544a46452e248e02974a1c8c4c3f9bcfff20db629ef1c0f"
N2_BLOB="8a82a54f5857df675400e83cf5b3076008e52f4f"
N2_FIXED={
 "binding.json":"cc1d18abcd0390de6e9ec71170ed735553a7c3ac66ba88da7a54e84fb9ce3106",
 "sandbox.json":"c75970f41d734024e2347970281f39fc3a28a53e336e044388787b5f3eb1ced1",
 "repair-selection.json":"4f53c6d3bd090f28299557e6f4e9561b8a57f4042ff6c34f0204a9f3dd6e68db",
 "codeai/synthesis-receipt.json":"2cf6650ed00a3581500c9f58eef581f3274f9c54e7bea545fda5e59aada9d895",
 "codeai/portfolio.json":"3625a5e504a9aeefa984a737eec002c55599f80ef913dc1b65a17d6d6dee167a",
 "n1-archive-audit.json":"15e45d9bfce41b9876574c2cbf57fac99ae3077441862386c527726ea8e8eab5",
 "original-source.lean":N1_SRC,
 "attempts/explicit-unfold-and-native-zigzag/candidate-source.lean":N2_SOURCE,
 "attempts/explicit-unfold-and-native-zigzag/declaration-observations.json":"f3ece389765588b54d9159511ae4314061c64aaa7715d06033a0e51698e6636b",
 "attempts/explicit-unfold-and-native-zigzag/mcp-full.json":"45e3df29d8396e4ffc71f7d7901d9cb809394026cc05ec06046069d60276c8c1",
 "attempts/explicit-unfold-and-native-zigzag/mcp.json":"ac994de88a3f7adb3feec3c6b4cb164e20487c1a3b18c8a9ebaf332529947ccb",
 "inputs-before.json":"89f163438386336eb68bbc09cfe866c0c71f0ae1ed3327569d0684119fd2ea4e"}
N2_TERMINAL=json.loads("[{\"kind\":\"theorem\",\"name\":\"selectedV656NStar_iff\",\"line\":37,\"end_line\":43,\"print_line\":308,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"abbrev\",\"name\":\"SelectedV656NOldOverlap\",\"line\":44,\"end_line\":47,\"print_line\":309,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NToOld\",\"line\":48,\"end_line\":52,\"print_line\":310,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NFromOld\",\"line\":53,\"end_line\":62,\"print_line\":311,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NShared_ext\",\"line\":63,\"end_line\":69,\"print_line\":312,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV656NOverlapEquiv\",\"line\":70,\"end_line\":75,\"print_line\":313,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NNoDirect\",\"line\":76,\"end_line\":80,\"print_line\":314,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV656NSites\",\"line\":81,\"end_line\":85,\"print_line\":315,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NSites_comp\",\"line\":86,\"end_line\":93,\"print_line\":316,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV656NOldSites\",\"line\":94,\"end_line\":96,\"print_line\":317,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NOldSites_roundtrip\",\"line\":97,\"end_line\":108,\"print_line\":318,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"unsolved goals\\ncase cons\\ne f : Edge\\np : Quiver.Path e f\\ns : Site\\ntail : List Site\\nih :\\n  selectedV656NSites p = tail → List.map (⇑selectedV608SiteEquiv.symm) (List.map (⇑selectedV608SiteEquiv) tail) = tail\\nhe : selectedV656NSites p = s :: tail\\n⊢ selectedV656NSites p = tail\",\"line\":104,\"column\":20,\"lean_tags\":[\"unsolvedGoals\"]}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NPhysicalPath\",\"line\":109,\"end_line\":114,\"print_line\":319,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NViaSite\",\"line\":115,\"end_line\":121,\"print_line\":320,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NSwap\",\"line\":122,\"end_line\":124,\"print_line\":321,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NReverse\",\"line\":125,\"end_line\":132,\"print_line\":322,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NDartSlot\",\"line\":133,\"end_line\":135,\"print_line\":323,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV656NAnchor\",\"line\":136,\"end_line\":137,\"print_line\":324,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NWithinPentagon\",\"line\":138,\"end_line\":143,\"print_line\":325,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NDartToAnchor\",\"line\":144,\"end_line\":158,\"print_line\":326,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NAcross\",\"line\":159,\"end_line\":165,\"print_line\":327,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NFromNorth\",\"line\":166,\"end_line\":176,\"print_line\":328,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NToEdge\",\"line\":177,\"end_line\":185,\"print_line\":329,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NBetween\",\"line\":186,\"end_line\":188,\"print_line\":330,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NAllEdgesConnected\",\"line\":189,\"end_line\":196,\"print_line\":331,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"abbrev\",\"name\":\"SelectedV656NStepData\",\"line\":197,\"end_line\":199,\"print_line\":332,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NPathFour\",\"line\":200,\"end_line\":206,\"print_line\":333,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NAppendFive\",\"line\":207,\"end_line\":222,\"print_line\":334,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NReanchor\",\"line\":223,\"end_line\":228,\"print_line\":335,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NReanchorRoundTrip\",\"line\":229,\"end_line\":242,\"print_line\":336,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV656NAtRoot\",\"line\":243,\"end_line\":248,\"print_line\":337,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NAtRoot_common\",\"line\":249,\"end_line\":256,\"print_line\":338,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV656NRootedRecovery\",\"line\":257,\"end_line\":264,\"print_line\":339,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV656NCommonWord\",\"line\":265,\"end_line\":268,\"print_line\":340,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV656NRealizeWord\",\"line\":269,\"end_line\":273,\"print_line\":341,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV656NFormalWord\",\"line\":274,\"end_line\":282,\"print_line\":342,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV656NJointWord\",\"line\":283,\"end_line\":290,\"print_line\":343,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV656NCrossWord\",\"line\":291,\"end_line\":299,\"print_line\":344,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV656NCrossObstruction\",\"line\":300,\"end_line\":307,\"print_line\":345,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]}]")
N2_BAD="selectedV656NOldSites_roundtrip"
def replay_n2(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656n-r2-original.zip";pref="qi-v656n/"
    r=read(t/"v656n-r2-run.json");a=read(t/"v656n-r2-artifact.json")
    j=next(x for x in read(t/"v656n-r2-jobs.json")["jobs"] if x["id"]==N2_JOB)
    need(r["id"]==N2_RUN and r["head_sha"]==N2_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"N2_RUN")
    need(a["id"]==N2_ART and a["workflow_run"]["id"]==N2_RUN and a["workflow_run"]["head_sha"]==N2_HEAD and a["size_in_bytes"]==N2_SIZE and a["digest"]=="sha256:"+N2_SHA and not a["expired"],"N2_ART")
    need(j["head_sha"]==N2_HEAD and j["conclusion"]=="failure" and any(x["name"]=="Preserve every observation including failure without duplicating the dependency capsule" and x["conclusion"]=="success" for x in j["steps"]),"N2_JOB")
    need(p.stat().st_size==N2_SIZE and sha(p)==N2_SHA,"N2_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==62 and z.testzip() is None,"N2_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in N2_FIXED.items()),"N2_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        d="attempts/explicit-unfold-and-native-zigzag/"
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json")
        need(b["head"]==N2_HEAD and b["tree"]==N2_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==N2_RUN and b["source_blob"]==SPEC[1] and b["source_sha256"]==N1_SRC and b["historical_x_source_blob"]==hist.SPEC[1],"N2_BINDING")
        need(z.read(pref+"original-source.lean")==original,"N2_ORIGINAL")
        src=z.read(pref+d+"candidate-source.lean")
        need(digest(src)==N2_SOURCE and hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==N2_BLOB and src==repaired_form(original.decode()).encode()==z.read(pref+"codeai/explicit-unfold-and-native-zigzag/candidate-source.lean"),"N2_SELECTED_BYTES")
        need(cert["status"]=="HOLD" and cert["head"]==N2_HEAD and cert["stage"]=="actual_mcp" and cert["direct"] is None and cert["lake"] is None and cert["historical_X"]=="HOLD" and not cert["independent_ci"] and not cert["merge_authority"] and cert["stable_inputs"] and cert["preserved_corresponding_axiom_sets"],"N2_SCOPE")
        need(sel["status"]=="HOLD" and sel["selected"] is None and not sel["mcp_passed"] and sel["stable_inputs"] and sel["preserved_corresponding_axiom_sets"],"N2_SELECTION")
        native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(native["generated_candidate_count"]==1 and not native["candidate_selected"] and not native["merge_authority_granted"] and len(portfolio["candidates"])==1 and portfolio["candidates"][0]["source_blob"]==N2_BLOB and portfolio["candidates"][0]["source_sha256"]==N2_SOURCE and portfolio["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"N2_CODEAI")
        ds=inventory(src.decode(),SPEC);names=[x["name"] for x in ds]
        term=q(d+"declaration-observations.json");full=structured(q(d+"mcp-full.json"));m=q(d+"mcp.json")
        need(q(d+"inventory.json")==ds and term==N2_TERMINAL and [x["name"] for x in term]==names and len(term)==38 and all(x["print_observed"] for x in term),"N2_TERMINAL")
        need(cert["mcp"]==m and not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()),"N2_COVERAGE")
        diag=[x for x in full["items"] if x["severity"] in ("error","warning")]
        need(len(diag)==1 and diag[0]["line"]==104 and diag[0]["severity"]=="error" and "unsolved goals" in diag[0]["message"] and "selectedV656NSites p = tail" in diag[0]["message"],"N2_EXACT_DIAGNOSTIC")
        need({x["name"] for x in term if x["state"]=="diagnostic_observed"}=={N2_BAD} and sum(x["state"]=="standard_axioms_observed" for x in term)==37,"N2_STATES")
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),NS,names)
        need(aa==m["axioms"] and len(aa)==38 and not issues["missing"] and not issues["duplicate"] and not issues["extra"],"N2_RAW_AXES")
        prior={n:v for n,v in aa.items() if n!=N2_BAD}
        need(len(prior)==37 and all(set(v)<=AX for v in prior.values()) and set(aa[N2_BAD])-AX=={"sorryAx"},"N2_AXES")
        th=[x for x in term if x["kind"]=="theorem"]
        for i,x in enumerate(th):
            if x["individual"] is not None:
                v=structured(q(d+f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==m["theorems"][x["name"]]==prior[x["name"]],"N2_THEOREM")
        need(len(th)==14 and len(m["theorems"])==13,"N2_INDIVIDUAL")
        inp=q("inputs-before.json");need(inp==q(d+"inputs-after-mcp.json") and q(d+"after-mcp-differences.json")==[] and len(inp["local"])==1001,"N2_INPUTS")
        need(hashes["v656n-r1-original.zip"]==N1_SHA,"N2_NESTED_N1")
        for n in ("v656n-r1-original.zip","v656n-r1-run.json","v656n-r1-jobs.json","v656n-r1-artifact.json"):write(t/n,z.read(n))
        save(out/"n2-archive-audit.json",dict(status="EXACT_N2_FULL_TERMINAL_REOBSERVED",head=N2_HEAD,tree=N2_TREE,run=N2_RUN,job=N2_JOB,artifact=N2_ART,sha256=N2_SHA,member_sha256=hashes,terminal=term,diagnostics=diag,preserved_axioms=prior,source_sha256=N2_SOURCE))
        return full,term,prior,inp
N3_OLD="  unfold selectedV656NOldSites\n  generalize he : selectedV656NSites p = xs\n  change (xs.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = xs\n  induction xs with\n  | nil => rfl\n  | cons s tail ih =>\n      change selectedV608SiteEquiv.symm (selectedV608SiteEquiv s) ::\n        (tail.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = s :: tail\n      rw [Equiv.symm_apply_apply, ih]\n"
N3_NEW="  have hlist : ∀ xs : List Site,\n      (xs.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = xs := by\n    intro xs\n    induction xs with\n    | nil => rfl\n    | cons s tail ih =>\n        change selectedV608SiteEquiv.symm (selectedV608SiteEquiv s) ::\n          (tail.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = s :: tail\n        rw [Equiv.symm_apply_apply, ih]\n  exact hlist (selectedV656NSites p)\n"
def n3_form(original):
    t=repaired_form(original)
    need(digest(t.encode())==N2_SOURCE and t.count(N3_OLD)==1,"N3_EXACT_R2_BODY")
    x=t.replace(N3_OLD,N3_NEW,1)
    need(len(x.splitlines())==348 and [(v["kind"],v["name"]) for v in inventory(x,SPEC)]==[(v["kind"],v["name"]) for v in inventory(original,SPEC)],"N3_RETAINED_DECLARATIONS")
    return x

def admit_repair(out, original, full, terminal, spec):
    out.mkdir()
    head=N2_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,str(hist.SOURCE),"lean-toolchain","lake-manifest.json","formal/Kuu/F112/Overlap.lean","formal/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.lean")}
    need(repo[target]==original and repo[str(hist.SOURCE)]==(CUR/hist.SOURCE).read_text(),"N1_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v656-"+spec[0]+"-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r3",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete N R2 actual terminal evaluation and preserve N R1 and historical X obstruction","repair only the remaining N R2 dependent list induction goal; keep the accepted native Zigzag qualification","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategies are not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked X/N originals; retain R2 source outside one theorem proof; preserve all 37 clean axiom sets"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=N2_BRANCH,tree_digest=N2_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[N2_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"independent-list-induction":n3_form(original)}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r3",intent_text="N R2 evaluated all 38 declarations, 37 clean. The remaining list induction depends on the original path equation. Prove the list roundtrip independently of the path, then instantiate it. Preserve R2 outside this proof and historical X HOLD. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r3",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+tag,producer_session_id=label+"-session-"+tag,response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:provider(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and res.receipt is not None and len(res.candidates)==len(strategies),"NATIVE_SYNTHESIS")
    need(all(res.receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"AUTHORITY")
    save(out/"synthesis-receipt.json",res.receipt)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["added_paths"]==[] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==n3_form(original),"EXACT_CUMULATIVE_REPAIR");inventory(raw.decode(),spec);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV656\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v656N-R3-independent","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":2400}})
            save(out/"mcp-full.json",raw)
            d=structured(raw)
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            items=d["items"]
            axioms,issues=audit("\n".join(x["message"] for x in items),NS,names)
            need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_INCOMPLETE")
            need(all(any(n in x["message"] and x["line"]==prints[n] for x in items) for n in names),"MCP_UNOBSERVED")
            need(d["success"] is True and good(issues) and all(x["severity"] not in ("error","warning") for x in items),"MCP_DIAGNOSTICS_OR_AXIOMS")
        except Exception as e: errors.append(["full",str(e)])
        for i,n in enumerate(thms):
            try:
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(SOURCE),"theorem_name":NS+n,"scan_source":False}})
                save(out/f"mcp-theorem-{i:02d}.json",raw)
                d=structured(raw)
                v=normalized(d["axioms"])
                need(d["warnings"]==[] and n in axioms and v==axioms[n] and set(v)<=AX,"MCP_INDIVIDUAL")
                per[n]=v
            except Exception as e: errors.append([n,str(e)])
    except Exception as e: errors.append(["client",str(e)])
    finally:
        if client:
            try: client.close()
            except Exception as e: errors.append(["close",str(e)])
    obs=[]
    for i,d in enumerate(ds):
        n=d["name"]; end=ds[i+1]["line"]-1 if i+1<len(ds) else min(prints.values())-1
        diag=[x for x in items if d["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        seen=any(n in x["message"] and x["line"]==prints[n] for x in items)
        obs.append(dict(d,end_line=end,print_line=prints[n],print_observed=seen,local_diagnostics=diag,
                        state="standard_axioms_observed" if seen and n in axioms and set(axioms[n])<=AX and not diag else
                        ("diagnostic_observed" if diag else ("blocked_observed" if seen else "unobserved")),
                        individual=per.get(n)))
    save(out/"declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names) and set(per)==set(thms),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp.json",result)
    print("QI_V656N_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result




N3_HEAD="fd1f9004f1ce32ac62e129d1b09e3ddd564c5729"
N3_TREE="84b12a4e7b6c4ded50f5e63077239d774700d22b"
N3_RUN=48292453001
N3_JOB=148263168214
N3_ART=16277183366
N3_SIZE=225414354
N3_SHA="1291b3f4d6e5531d3b873d4191fe44deb723b50c139e1e07e1a58c7e2922a233"
N3_SOURCE="4b3230b9bcfef353ba8e70714db7866aea5afc184c6e1b5664100394949e53c7"
N3_BLOB="4320455bc8b7b8ed028ac5bb54dc7c680b1e6f8a"
PIN=Path("research/evidence/qi-v656n-r3/selected-source.lean.txt")
N3_FIXED={
 "sandbox.json":"effc543f2bd11700ed1198dd325bfd48d4bc8d39928ef422f4310f9d97237218",
 "binding.json":"f08b51cef2b30c11ec5b7fe3ad0f5427da8dd085449c9317717b0b26a458d246",
 "candidate-source.lean":N3_SOURCE,
 "candidate.olean":"b1f1788883683e2b8e13739e1a196289f49325a144cc7b03c9f3f7eeac275ab6",
 "import.olean":"3936d5f8f8b4cbe9124fac11b4d31eddbc1ac0dc0ec9d66f5408c6f0854c1403",
 "mcp-full.json":"26b69a0cf4eb44ee22ad1e346dd35ebfb295a4476e74d04c18b537412615001b",
 "declaration-observations.json":"bc8175575d737c98c83b8cd27e476dc88523cdf38266f47e8ad107c0ecaf9e48",
 "inputs-before.json":"89f163438386336eb68bbc09cfe866c0c71f0ae1ed3327569d0684119fd2ea4e",
 "codeai/synthesis-receipt.json":"89da4de316413c8c0a7bae791c9db0ab02e8a1430d83c39c40b8e6d1b72c682e",
 "n2-archive-audit.json":"57deeba28b2c78a9d0f46b7d552027bf1688e632ac927e511cfcca88d9cfd8a2",
 "direct.log":"3c00a61d867b1c1abb510cfda0e6c38c9882b3c23926f0dcbc97e3bfb45dd0ea",
 "lake-import.log":"3c00a61d867b1c1abb510cfda0e6c38c9882b3c23926f0dcbc97e3bfb45dd0ea"}

def replay_n3_green(out,original):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v656n-r3-original.zip";pref="qi-v656n/"
    r=read(t/"v656n-r3-run.json");a=read(t/"v656n-r3-artifact.json")
    jobs=read(t/"v656n-r3-jobs.json")["jobs"];j=next(x for x in jobs if x["id"]==N3_JOB)
    need(r["id"]==N3_RUN and r["head_sha"]==N3_HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"N3_RUN")
    need(a["id"]==N3_ART and a["workflow_run"]["id"]==N3_RUN and a["workflow_run"]["head_sha"]==N3_HEAD and a["size_in_bytes"]==N3_SIZE and a["digest"]=="sha256:"+N3_SHA and not a["expired"],"N3_ART")
    need(j["head_sha"]==N3_HEAD and j["conclusion"]=="success" and all(x["conclusion"]=="success" for x in j["steps"]),"N3_JOB")
    cj=next(x for x in read(t/"v656n-current-jobs.json")["jobs"] if x["name"]=="sandbox" and x["head_sha"]==os.environ["GITHUB_SHA"])
    need(j["runner_id"] and cj["runner_id"] and j["runner_id"]!=cj["runner_id"] and j["runner_name"]!=cj["runner_name"] and j["id"]!=cj["id"],"DISTINCT_RUNNER")
    rb=dict(old_run=N3_RUN,old_job=N3_JOB,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=cj["id"],runner_id=cj["runner_id"],runner=cj["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"runner-binding.json",rb)
    need(p.stat().st_size==N3_SIZE and sha(p)==N3_SHA,"N3_BYTES")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==98 and z.testzip() is None,"N3_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[pref+n]==v for n,v in N3_FIXED.items()),"N3_FIXED_MEMBERS")
        def q(n):return json.loads(z.read(pref+n))
        label="independent-list-induction";d="attempts/"+label+"/"
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json")
        need(b["head"]==N3_HEAD and b["tree"]==N3_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==N3_RUN and b["source_blob"]==SPEC[1] and b["historical_x_source_blob"]==hist.SPEC[1] and z.read(pref+"original-source.lean")==original,"N3_BINDING")
        need(cert["status"]=="QI_V656N_R3_SANDBOX_GREEN" and cert["head"]==N3_HEAD and cert["run"]==N3_RUN and cert["input_stable"] and cert["n1_reobserved"] and cert["n2_reobserved"] and cert["r1_r2_reobserved"] and cert["historical_X"]=="HOLD" and cert["all_edges_native_paths"]=="PROVED" and cert["arbitrary_F47_lift"]=="NOT_CLAIMED" and not cert["independent_ci"] and not cert["merge_authority"],"N3_SCOPE")
        src=z.read(pref+"candidate-source.lean")
        need(src==(CUR/PIN).read_bytes()==z.read(pref+d+"candidate-source.lean")==z.read(pref+"codeai/"+label+"/candidate-source.lean")==n3_form(original.decode()).encode(),"N3_EXACT_SOURCE")
        need(digest(src)==N3_SOURCE==cert["source_sha256"] and hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==N3_BLOB==cert["source_blob"] and blob(CUR/PIN)==N3_BLOB and len(src.splitlines())==348,"N3_SOURCE_PIN")
        need(sel["status"]=="MCP_GREEN" and sel["selected"]==cert["selected"]==label and sel["mcp_passed"] and sel["stable_inputs"] and sel["preserved_corresponding_axiom_sets"] and not sel["merge_authority"],"N3_SELECTION")
        native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(native["generated_candidate_count"]==1 and not native["candidate_selected"] and not native["merge_authority_granted"] and len(portfolio["candidates"])==1 and portfolio["candidates"][0]["source_blob"]==N3_BLOB and portfolio["candidates"][0]["source_sha256"]==N3_SOURCE and portfolio["candidates"][0]["candidate_digest"] in native["generated_candidate_digests"],"N3_CODEAI")
        ds=inventory(src.decode(),SPEC);names=[v["name"] for v in ds];th=[v["name"] for v in ds if v["kind"]=="theorem"]
        term=q("declaration-observations.json");full=structured(q("mcp-full.json"));m=q("mcp.json")
        need(len(names)==38 and len(th)==14 and q("inventory.json")==ds==q(d+"inventory.json") and term==q(d+"declaration-observations.json") and [v["name"] for v in term]==names and all(v["print_observed"] and v["state"]=="standard_axioms_observed" and not v["local_diagnostics"] for v in term),"N3_TERMINAL")
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"] and good(issues) and len(aa)==38 and all(set(v)<=AX for v in aa.values()) and all(aa[n]==v for n,v in q("n2-archive-audit.json")["preserved_axioms"].items()),"N3_AXIOMS")
        need(m["passed"] and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and all(full[k]==v for k,v in m["full_coverage"].items()) and all(v["severity"] not in ("error","warning") for v in full["items"]) and cert["mcp"]==m and full==structured(q(d+"mcp-full.json")),"N3_MCP")
        prior_structured={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json";v=structured(q(fn))
            need(v["warnings"]==[] and normalized(v["axioms"])==aa[n]==m["theorems"][n] and v==structured(q(d+fn)),"N3_THEOREM:"+n)
            prior_structured[fn]=v
        need(len(prior_structured)==15,"N3_STRUCTURED_COUNT")
        inp=q("inputs-before.json")
        need(inp==q("inputs-after-mcp.json")==q("inputs-after-direct.json")==q(d+"inputs-after-mcp.json") and len(inp["local"])==1001 and all(q(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json",d+"after-mcp-differences.json")),"N3_INPUTS")
        dr=q("direct.json");la=q("lake.json");pa=q("parent-audit.json")
        need(dr["passed"] and dr["exit_code"]==0 and la["passed"] and la["inherited_rebuilds"]==[] and pa["passed"] and cert["direct"]==dr and cert["lake"]==la and cert["parent_audit"]==pa and len(pa["axioms"])==47 and good(dr["issues"]) and good(la["issues"]) and good(pa["issues"]),"N3_DIRECT_LAKE_PARENT")
        for n in ("direct.log","lake-import.log"):
            log=z.read(pref+n).decode();xa,xe=audit(log,NS,names)
            need(xa==aa==dr["axioms"]==la["axioms"] and good(xe) and not re.search(r"(?m)^.*(?:error|warning):",log),"N3_LOG:"+n)
        need(hashes[pref+"candidate.olean"]==dr["olean_sha256"] and hashes[pref+"import.olean"]==la["olean_sha256"],"N3_OLEAN")
        need(hashes["v656n-r2-original.zip"]==N2_SHA,"N3_NESTED_N2")
        for n in ("v656n-r2-original.zip","v656n-r2-run.json","v656n-r2-jobs.json","v656n-r2-artifact.json"):write(t/n,z.read(n))
        save(out/"n3-archive-audit.json",dict(status="EXACT_N3_SANDBOX_GREEN_REOBSERVED",head=N3_HEAD,tree=N3_TREE,run=N3_RUN,job=N3_JOB,artifact=N3_ART,sha256=N3_SHA,member_sha256=hashes,source_blob=N3_BLOB,source_sha256=N3_SOURCE,axioms=aa,structured_mcp_count=len(prior_structured),runner=rb))
        return src,aa,inp,cert,prior_structured

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==N3_HEAD,"NEW_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",N3_HEAD,head).splitlines())=={"A\t"+p for p in (SCRIPTPATH,WF,str(PIN))},"APPEND_ONLY")
    need(blob(CUR/hist.SOURCE)==hist.SPEC[1] and blob(CUR/SOURCE)==SPEC[1],"OLD_NEW_SOURCE")
    need(blob(CUR/"scripts/qi_v656x_r2_codeai_import.py")=="06f6711eabca93eb8b1918cb43177a4ca2d98340","FIXED_R2_CODE")
    need(blob(root/"formal/Kuu/F112/Overlap.lean")=="d8dfd87c5003c80999af0f5f3634c284bbcb30b6","EXACT_NATIVE_OVERLAP")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();need(len(txt.splitlines())==SPEC[3],"SOURCE_LINES")
    ds=inventory(txt,SPEC);write(out/"original-source.lean",raw)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=SPEC[1],source_sha256=digest(raw),historical_x_source_blob=hist.SPEC[1],merge_authority=False))
    prior_src,n3axes,n3inputs,n3cert,old_structured=replay_n3_green(out,raw)
    n2full,n2term,n2axes,n2inputs=replay_n2(out,raw)
    need(n3inputs==n2inputs and all(n3axes.get(n)==v for n,v in n2axes.items()),"N3_PRESERVED_N2")
    nfull,nterm,naxes,ninputs=replay_n1(out,raw)
    need(n2inputs==ninputs and all(n2axes.get(n)==v for n,v in naxes.items()),"N2_PRESERVED_N1")
    orig=(CUR/hist.SOURCE).read_bytes()
    full,term,clean,prior_inputs=replay_r2(out,orig)
    _,_,r1_axes,r1_inputs=hist.r1_archive(out,orig)
    need(clean==r1_axes and prior_inputs==r1_inputs,"R1_R2_CLEAN_SCOPE")
    need(ninputs==prior_inputs and all(naxes.get(n.replace("V656X","V656N"))==v for n,v in clean.items()),"N1_PARENT_AND_AXES")
    queue=[("exact-n3-certified-source",prior_src)]
    need(prior_src==(CUR/PIN).read_bytes() and digest(prior_src)==N3_SOURCE,"FIXED_INDEPENDENT_SOURCE")
    want,cap,_,_=sb.parent_evidence(root,out)
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    want,cap,pnames,pax=hist.w_parent(root,out,want,cap)
    before=sb.restore_dependencies(root,out,want,cap)
    need(before==prior_inputs and "Kuu.F112.Overlap" in want["local"] and len(want["local"])==1001,"EXACT_NATIVE_CLOSURE")
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    label,raw=queue[0];d=out/"attempts"/label;d.mkdir(parents=True)
    ds=inventory(raw.decode(),SPEC)
    write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds);write(target,raw)
    mp=evaluate_mcp(root,ds,raw.decode(),d)
    mid,md=snapshot(root,want);save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
    stable=not md and mid==before and sha(target)==digest(raw)
    retained=mp["axioms"]==n3axes
    eligible=bool(mp["passed"] and stable and retained)
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,mcp_passed=mp["passed"],stable_inputs=stable,preserved_corresponding_axiom_sets=retained,merge_authority=False))
    if not eligible:
        save(out/"sandbox.json",dict(status="HOLD",head=head,stage="actual_mcp",mcp=mp,stable_inputs=stable,preserved_corresponding_axiom_sets=retained,direct=None,lake=None,historical_X="HOLD",independent_ci=False,merge_authority=False));return 2
    for f in d.iterdir():
        if f.is_file():write(out/f.name,f.read_bytes())
    names=[d["name"] for d in ds]
    pf=out/"parent-audit.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
    rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
    aa,ee=audit(log,PNS,pnames)
    pa=dict(passed=rc==0 and aa==pax and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,seconds=sec);save(out/"parent-audit.json",pa)
    direct=lake=None
    if pa["passed"]:
        dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
        aa,ee=audit(log,NS,names)
        direct=dict(passed=rc==0 and good(ee) and aa==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
        if direct["passed"]:
            rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,ee=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
            lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(ee) and aa==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=aa,issues=ee,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
            save(out/"lake.json",lake)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=stable and not fd and final==before and sha(target)==digest(raw)
    ok=bool(eligible and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    independent_checks=None
    if ok:
        need(raw==prior_src and mp["axioms"]==n3cert["mcp"]["axioms"] and mp["theorems"]==n3cert["mcp"]["theorems"] and pa["axioms"]==n3cert["parent_audit"]["axioms"],"INDEPENDENT_EXACT_AXES")
        checks={n:structured(read(out/n))==v for n,v in old_structured.items()}
        need(all(checks.values()) and len(checks)==15,"INDEPENDENT_STRUCTURED_MCP")
        independent_checks=dict(structured_mcp_comparisons=len(checks),direct_olean_equal=direct["olean_sha256"]==n3cert["direct"]["olean_sha256"],import_olean_equal=lake["olean_sha256"]==n3cert["lake"]["olean_sha256"],old_direct_olean=n3cert["direct"]["olean_sha256"],old_import_olean=n3cert["lake"]["olean_sha256"],runner=read(out/"runner-binding.json"))
    receipt=dict(n3_reobserved=True,n3_run=N3_RUN,n3_artifact=N3_ART,n3_source_pin=str(PIN),independent_checks=independent_checks,status="QI_V656N_R3_INDEPENDENT_LEAN_GREEN" if ok else "HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(target),source_sha256=digest(raw),selected=label,source_lines=len(raw.decode().splitlines()),declarations=len(names),theorems=SPEC[5],mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,r1_r2_reobserved=True,n1_reobserved=True,n1_run=N1_RUN,n1_artifact=N1_ART,preserved_n1_axiom_sets=len(naxes),n2_reobserved=True,n2_run=N2_RUN,n2_artifact=N2_ART,preserved_n2_axiom_sets=len(n2axes),historical_X="HOLD",independent_ci=bool(ok and independent_checks),merge_authority=False,all_edges_native_paths="PROVED" if ok else "NOT_CERTIFIED",higher_transport="SUPPLIED_TYPED_WITNESSES_ONLY",arbitrary_F47_lift="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt)
    if ok:save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
