#!/usr/bin/env python3
"""v6.63 R1 fixed-source sandbox. The canonical project cache is restored
at the exact v6.62 merge; parent archive lineage is verified without
rerunning old failed candidates. Full source MCP precedes direct Lean,
Lake and import-bound individual MCP. No merge authority."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, time, zipfile
from pathlib import Path
from copy import deepcopy
CUR=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v663-fixed-helpers"))
from qi_v657_r4_codeai_sandbox import need,read,save,sha,blob,cmd,run,audit,structured,normalized,good,module_path,snapshot,digest,write,AX

BASE="122bd7399e3993fac2f002666929a901edfa50fc"
TREE="af5ae020c2d29dbdedcefa5aea12f8f130444849"
MOD="KUOS.Architecture.QiC60VertexFaceCornerCoherenceV6_63"
SOURCE=Path("formal")/module_path(MOD,".lean")
NS="KUOS.Architecture.QiC60SharedEdgeV663."
BLOB="da39b74b3552403e667a1cc9504563424f5b284f"
PMOD="KUOS.Architecture.QiC60ExpandedFaceBoundaryV6_62"
PNS="KUOS.Architecture.QiC60SharedEdgeV662."
PBLOB="d9d7df140c4ef65e9490039a726eb3177811f5fe"
PSHA="a75c8945932bf27c61b8f7a121522b9a241eb0328855f8ba7c7be1ed3a352247"
PHEAD="90e1a7dd1de36ef978495e1d6f898e118869480c"
PRUN=48518331536
PJOB=149054177506
PART=16391956902
PSIZE=199918996
PDIG="e563d27a1259d0752c3612cbeff903bcb00d5dd952fd0d7691bdd8a41f001fcf"
PCERT="41b6212e3fa4cf50e511f1bcea3c92414578b83a88ac9f5af91586e25f87f045"
POLEAN="f95d8e5b0dd3a579a236c317aafd87d9f9fbc0db8020ee02cfe6582faf1efb7d"
PDIRECT="75e5034607dc0e3b008d544a492ef06820c29598204a30138343f87202165849"
BAD=re.compile(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)")
PARENTS=[
    ("N","KUOS.Architecture.QiC60NativeWitnessedHigherTransportV6_56N","KUOS.Architecture.QiC60SharedEdgeV656N.",38),
    ("H","KUOS.Architecture.QiC60SharedEdgeRawRecoveryBoundaryV6_55H","KUOS.Architecture.QiC60SharedEdgeV655H.",27),
    ("V657","KUOS.Architecture.QiC60NativeRootedPathCoherenceV6_57","KUOS.Architecture.QiC60SharedEdgeV657.",18),
    ("V658","KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58","KUOS.Architecture.QiC60SharedEdgeV658.",19),
    ("V659","KUOS.Architecture.QiC60SiteAnchorHolonomyV6_59","KUOS.Architecture.QiC60SharedEdgeV659.",20),
    ("V660","KUOS.Architecture.QiC60RootedTreeHolonomyV6_60","KUOS.Architecture.QiC60SharedEdgeV660.",41),
    ("V661","KUOS.Architecture.QiC60PhysicalFaceHolonomyV6_61","KUOS.Architecture.QiC60SharedEdgeV661.",30),
    ("V662",PMOD,PNS,39),
]
R1_HEAD="908e890970c591807b83cba9078ea16eb386ccff"
R1_TREE="fdef0ef44e120bb8e7f6c02527b534b66fab1121"
R1_RUN=48529878591
R1_JOB=149094206416
R1_ART=16399085554
R1_SIZE=199965296
R1_DIG="feefef23796368d4f08297e9599f1f35da11bd91820cc65e561f42fab4dd975d"
R1_HARNESS="edc1b9b9d1f68cbfb353749f0ad57ffc6c431023"
SOURCE_SHA="1705902b00e9af0a480d1e1eac2955ff2dfd45998a4bab937f238e287205d652"
BAD_DIG="d14c4cd08f5b660f09ed9c883c010707f2af239011ddb605ccc6aa8"
FIXED_DIG="d14c4cd08f5b660f09ed9c8837a4f2c883c010707f2af239011ddb605ccc6aa8"

def replay_r1(out,raw,ds):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v663-r1.zip"
    r=read(t/"v663-r1-run.json");a=read(t/"v663-r1-artifact.json")
    j=next(v for v in read(t/"v663-r1-jobs.json")["jobs"] if v["id"]==R1_JOB)
    need(r["id"]==R1_RUN and r["head_sha"]==R1_HEAD and r["status"]=="completed" and r["conclusion"]=="failure","R1_RUN")
    need(j["head_sha"]==R1_HEAD and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R1_JOB")
    need(a["id"]==R1_ART and a["workflow_run"]["head_sha"]==R1_HEAD and a["workflow_run"]["id"]==R1_RUN and a["size_in_bytes"]==R1_SIZE and a["digest"]=="sha256:"+R1_DIG and not a["expired"],"R1_ART")
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_DIG,"R1_BYTES")
    old=CUR/"scripts/qi_v663_r1_sandbox.py"
    need(blob(old)==R1_HARNESS and re.fullmatch(r"[0-9a-f]{64}",BAD_DIG) is None and re.fullmatch(r"[0-9a-f]{64}",FIXED_DIG) is not None,"R1_HARNESS_BIND")
    need(old.read_text().count(BAD_DIG)==1 and BAD_DIG not in FIXED_DIG and FIXED_DIG in Path(__file__).read_text(),"EXACT_DIGEST_REPAIR")
    log=(t/"v663-r1-job.log").read_text(errors="replace")
    need("QI_V663_HOLD RuntimeError(\'NESTED_BYTES:v662-r3.zip\')" in log,"R1_RAW_LOG")
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==17 and z.testzip() is None,"R1_CRC")
        cert=json.loads(z.read("qi-v663/sandbox.json"))
        need(cert["status"]=="HOLD" and cert["head"]==R1_HEAD and cert["tree"]==R1_TREE and cert["run"]==R1_RUN and cert["source_blob"]==BLOB and cert["source_sha256"]==SOURCE_SHA and cert["obstruction"]=="RuntimeError('NESTED_BYTES:v662-r3.zip')" and not cert["merge_authority"] and not cert["independent_ci"] and "mcp" not in cert,"R1_CERT")
        need(raw==z.read("qi-v663/candidate-source.lean") and digest(raw)==SOURCE_SHA and ds==json.loads(z.read("qi-v663/inventory.json")) and len(ds)==44,"R1_UNCHANGED_CANDIDATE")
        need(not any(n.startswith("qi-v663/mcp") or n.endswith(".olean") for n in ns),"R1_PRE_LEAN_SCOPE")
        need("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED" in z.read("qi-v663-cache.log").decode(),"R1_CACHE_OBSERVED")
        nested=z.read("v662-independent.zip")
        need(len(nested)==PSIZE and digest(nested)==PDIG,"R1_EXACT_PARENT")
        for name in ("v662-fastb.zip","v662-fast1.zip","v662-r6.zip","v662-r5.zip","v662-r4.zip","v662-r3.zip"):
            with zipfile.ZipFile(io.BytesIO(nested)) as q:nested=q.read(name)
        need(len(nested)==193743802 and digest(nested)==FIXED_DIG and digest(nested)!=BAD_DIG,"R1_REPRODUCED_AND_REPAIRED")
        r3=read(t/"v662-r3-artifact.json")
        need(r3["id"]==16382145474 and r3["workflow_run"]["id"]==48501047123 and r3["size_in_bytes"]==len(nested) and r3["digest"]=="sha256:"+digest(nested),"R3_API_BYTES_MATCH")
        hashes={n:digest(z.read(n)) for n in ns}
    result=dict(status="R1_PREFLIGHT_FAILURE_REOBSERVED",run=R1_RUN,job=R1_JOB,artifact=R1_ART,head=R1_HEAD,zip_sha256=R1_DIG,raw_log_sha256=sha(t/"v663-r1-job.log"),member_sha256=hashes,old_expected=BAD_DIG,actual=FIXED_DIG,corrected_expected=FIXED_DIG,source_unchanged=True,source_sha256=SOURCE_SHA,lean_unobserved=44,old_mcp_executed=False,merge_authority=False)
    save(out/"r1-failure-replay.json",result)
    save(out/"r1-declaration-observations.json",[dict(d,state="unobserved",reason="pre_Lean_harness_digest_mismatch") for d in ds])
    print("QI_V663_R1_REPLAY",json.dumps(result,sort_keys=True),flush=True)
    return result

def prepare_r1_parent():
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v663-r1.zip"
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_DIG,"R1_TRANSPORT")
    with zipfile.ZipFile(p) as z:
        need(len(z.namelist())==17 and z.testzip() is None,"R1_TRANSPORT_CRC")
        for n in ("v662-independent.zip","v662-independent-artifact.json","v662-independent-jobs.json","v662-independent-run.json"):
            dest=t/n
            need(not dest.exists(),"R1_TRANSPORT_FRESH:"+n)
            with z.open(n) as f,dest.open("xb") as g:shutil.copyfileobj(f,g,1024*1024)
    need((t/"v662-independent.zip").stat().st_size==PSIZE and sha(t/"v662-independent.zip")==PDIG,"R1_PARENT_TRANSPORT")
    print("QI_V663_PARENT_REHYDRATED",PDIG,flush=True)

def inventory(txt):
    sys.path.insert(0,str(CUR))
    # The canonical helper is on the fixed checkout; current branch is additive.
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|instance|inductive) ([sS]electedV663\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==44 and sum(d["kind"]=="theorem" for d in ds)==22 and names==re.findall(r"(?m)^#print axioms ([sS]electedV663\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"INVENTORY")
    return ds

def parent_archive(root,out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v662-independent.zip"
    r=read(t/"v662-independent-run.json");a=read(t/"v662-independent-artifact.json")
    j=next(v for v in read(t/"v662-independent-jobs.json")["jobs"] if v["id"]==PJOB)
    need(r["id"]==PRUN and r["head_sha"]==PHEAD and r["status"]=="completed" and r["conclusion"]=="success","PARENT_RUN")
    need(j["head_sha"]==PHEAD and j["conclusion"]=="success" and j["runner_id"]==1000447676,"PARENT_JOB")
    need(a["id"]==PART and a["workflow_run"]["id"]==PRUN and a["workflow_run"]["head_sha"]==PHEAD and a["size_in_bytes"]==PSIZE and a["digest"]=="sha256:"+PDIG and not a["expired"],"PARENT_ART")
    need(p.stat().st_size==PSIZE and sha(p)==PDIG,"PARENT_BYTES")
    pref="qi-v662/"
    lineage=[
      ("v662-fastb.zip",197475327,"8a00d6ea79de0fb4f2bae208bd462d1a2a04fac602d122cce59fb60074c8483e"),
      ("v662-fast1.zip",197413613,"df0b6d926b402f337768f21193b87885d0325b0de8be9c22cb0a493ef1c651e2"),
      ("v662-r6.zip",197307654,"c8de041c10ffdf74984778175846495a89c331731b3cae38d5f6651bf4217a44"),
      ("v662-r5.zip",195165731,"454283f7ce7a00d17d0660045121e086ee154307783e32b86e64bc08a3c6408d"),
      ("v662-r4.zip",194438206,"be9e83746b0dadaa2f360b2384f973e1b4cd600d4e30313849cac9ec4b6af4ab"),
      ("v662-r3.zip",193743802,"d14c4cd08f5b660f09ed9c8837a4f2c883c010707f2af239011ddb605ccc6aa8"),
      ("v662-r2.zip",192232529,"60a7cb76d2d8b67b90db9350c16fec5e4e3b3f41e46cf13e03ebccd6b6d46764"),
      ("v662-r1.zip",192115557,"3ec33b229d6d25d535aa13857d02314a7f5478f43071f7baca8e2227151922d0")]
    with zipfile.ZipFile(p) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==196 and z.testzip() is None,"PARENT_CRC")
        def q(n):return json.loads(z.read(pref+n))
        cert=q("independent.json")
        need(digest(z.read(pref+"independent.json"))==PCERT and cert["status"]=="QI_V662_R6_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["run"]==PRUN and cert["source_blob"]==PBLOB and cert["source_sha256"]==PSHA and cert["input_stable"] and cert["independent_ci"] and not cert["merge_authority"],"PARENT_CERT")
        need(cert["mcp"]["passed"] and cert["direct"]["passed"] and cert["lake"]["passed"],"PARENT_PHASES")
        need(cert["independent_checks"]["direct_olean_equal"] and cert["independent_checks"]["import_olean_equal"] and cert["independent_checks"]["prior_failure_replays"],"PARENT_INDEPENDENT")
        need(digest(z.read(pref+"candidate-source.lean"))==PSHA and digest(z.read(pref+"candidate.olean"))==PDIRECT and digest(z.read(pref+"import.olean"))==POLEAN,"PARENT_SOURCE_OLEAN")
        ps=root/"formal"/module_path(PMOD,".lean")
        need(blob(ps)==PBLOB and sha(ps)==PSHA and ps.read_bytes()==z.read(pref+"candidate-source.lean"),"PARENT_CANONICAL_SOURCE")
        want=q("inputs-before.json")
        need(want==q("inputs-after-mcp.json")==q("inputs-after-direct.json") and len(want["local"])==1008 and len(want["external"])==121,"PARENT_INPUTS")
        axes=cert["mcp"]["axioms"]
        need(len(axes)==39 and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and all(set(v)<=AX for v in axes.values()),"PARENT_AXES")
        full=structured(q("mcp-full.json"))
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),PNS,list(axes))
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(v["severity"] not in ("error","warning") for v in full["items"]),"PARENT_FULL_MCP")
        th=[d["name"] for d in q("inventory.json") if d["kind"]=="theorem"]
        need(len(th)==17,"PARENT_THEOREMS")
        for i,n in enumerate(th):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[n]==cert["mcp"]["theorems"][n],"PARENT_THEOREM:"+n)
        pa=q("parent-audit.json");need(pa==cert["parent_audit"] and all(v["passed"] for v in pa.values()),"PARENT_ANCESTRAL_AXES")
        allaxes={k:v["axioms"] for k,v in pa.items()};allaxes["V662"]=axes
        need(sum(map(len,allaxes.values()))==232,"PARENT_AXIS_COUNT")
        member_hashes={n:digest(z.read(n)) for n in ns}
        # Verify the complete exact nested failure lineage, reusing the already
        # independently certified payloads. Do not reexecute old failures.
        nested=z.read(lineage[0][0])
        fast1meta=json.loads(z.read("v662-fast1-artifact.json")) if "v662-fast1-artifact.json" in ns else None
    receipts=[]
    for ix,(name,size,hexdigest) in enumerate(lineage):
        if name=="v662-fast1.zip":
            need(fast1meta is not None,"FAST1_METADATA")
            need(fast1meta["size_in_bytes"]==size and fast1meta["digest"]=="sha256:"+hexdigest,"FAST1_FIXED_META")
        need(len(nested)==size and digest(nested)==hexdigest,"NESTED_BYTES:"+name)
        with zipfile.ZipFile(io.BytesIO(nested)) as nz:
            ns=nz.namelist();need(len(ns)==len(set(ns)) and nz.testzip() is None,"NESTED_CRC:"+name)
            receipts.append(dict(name=name,sha256=hexdigest,size=size,members=len(ns)))
            if ix+1<len(lineage):
                if ix==0:
                    meta=json.loads(nz.read("v662-fast1-artifact.json"))
                    if fast1meta is None:fast1meta=meta
                    else:need(meta==fast1meta,"FAST1_META_MATCH")
                nested=nz.read(lineage[ix+1][0])
    save(out/"parent-archive.json",dict(run=PRUN,job=PJOB,artifact=PART,head=PHEAD,zip_sha256=PDIG,member_sha256=member_hashes,crc_count=196,structured_mcp=18,ancestral_axioms=193,parent_axioms=39,nested_failure_lineage=receipts,old_candidate_reexecuted=False,authority=False))
    want=deepcopy(want);want["local"][PMOD]=dict(source=PSHA,olean=POLEAN)
    return want,allaxes,nested

def restore_missing(root,out,want,r1archive):
    """Rehydrate only absent olean payloads. Every payload is bound to the
    exact parent's input digest; present project files are never replaced."""
    pre,delta=snapshot(root,want)
    need(all(d["group"]=="local" and d["actual"]["source"]==d["expected"]["source"] for d in delta),"PRE_RESTORE_SOURCE_OR_EXTERNAL")
    missing={m for m,v in pre["local"].items() if v["olean"] is None}
    original=sorted(missing);restored={}
    base=(root/".lake/build/lib/lean").resolve();t=Path(os.environ["RUNNER_TEMP"])
    def admit(z,m,n,origin):
        if m not in missing:return
        raw=z.read(n)
        need(digest(raw)==want["local"][m]["olean"],"CAPSULE_HASH:"+m)
        dest=base/module_path(m)
        need(not dest.exists() and not dest.is_symlink(),"NO_OVERWRITE:"+m)
        write(dest,raw);need(sha(dest)==want["local"][m]["olean"],"RESTORE_HASH:"+m)
        missing.remove(m);restored[m]=dict(archive=origin,member=n,sha256=sha(dest),bytes=len(raw))
    def mod_import(z,m,origin):
        if m not in missing:return
        ns=[n for n in z.namelist() if n.endswith("/import.olean") and n.count("/")==1]
        need(len(ns)==1,"IMPORT_MEMBER:"+origin)
        admit(z,m,ns[0],origin)
    def child(z,name,expected):
        data=z.read(name);need(digest(data)==expected,"CAPSULE_ARCHIVE:"+name)
        return data
    with zipfile.ZipFile(t/"v662-independent.zip") as z:
        mod_import(z,PMOD,"v662-independent.zip")
    chain=[
      ("v661-parent.zip","b178919a5eeb9093f7e671588cc9cf2ebee7fa04daf27cee86d240d4a5b876ed",PARENTS[6][1]),
      ("v661-r2.zip","63995b48a983c8d06d07a239be81c78e49126f0e9d8fe1f9cf452d041ea11735",None),
      ("v661-r1.zip","a0c5cf7aa292a37f604fafb720767f49e37336de91536e3083a9634c87abcba5",None),
      ("v660-parent.zip","c0849dc1b0d8eda63850aaef7a7d6e92d2581ed2cb46f81e97ea6a6f76bf5373",PARENTS[5][1]),
      ("v660-r1.zip","3a59401641119723ee72eebcca9dcbd934bad1fb5ca04c0a92bcc2c93112f42c",None),
      ("v659-parent.zip","a24966203f38452e1c09a08d3f9d88d066bdd3d4ef209cb072b01661aa10d459",PARENTS[4][1])]
    z=zipfile.ZipFile(io.BytesIO(r1archive))
    try:
        for name,h,m in chain:
            data=child(z,name,h);z.close();z=zipfile.ZipFile(io.BytesIO(data))
            if m:mod_import(z,m,name)
        for name,h,m in [
          ("v658-parent.zip","825ebd26bf21efdb159a543c32abc68bb4f924c3f86d0ff696fcba16ff390458",PARENTS[3][1]),
          ("v657-parent.zip","35720458a8be5d02cf3fb0a1af73c8402d3306212f51ebed72a51643dec10272",PARENTS[2][1])]:
            if m in missing:
                with zipfile.ZipFile(io.BytesIO(child(z,name,h))) as q:mod_import(q,m,name)
    finally:z.close()
    if missing:
        p=t/"v655h-parent.zip";need(p.stat().st_size==146303158 and sha(p)=="5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2","H_ROOT_ZIP")
        with zipfile.ZipFile(p) as z:
            need(z.testzip() is None,"H_ROOT_CRC");admit(z,PARENTS[1][1],"qi-v655-H/import.olean",p.name)
        p=t/"v656n-parent.zip";need(p.stat().st_size==227138240 and sha(p)=="e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3","N_ROOT_ZIP")
        z=zipfile.ZipFile(p)
        try:
            need(z.testzip() is None,"N_ROOT_CRC");admit(z,PARENTS[0][1],"qi-v656n/import.olean",p.name)
            oldchain=[
              ("v656n-r3-original.zip","1291b3f4d6e5531d3b873d4191fe44deb723b50c139e1e07e1a58c7e2922a233",98,None),
              ("v656n-r2-original.zip","afb2ab084e6d495b69b0d0e9f89000aa4bcc05c48ff28c9052beb9f94264697a",62,None),
              ("v656n-r1-original.zip","41a08477e196216f49762b288bde2953e7d1d8a807d97f669b66ee4d61094ed0",61,None),
              ("v656-r2-original.zip","c42c80b99c72827fa7c77d0f21cf49d95ebab4c876e83aac2fe2fc9031b54802",69,None),
              ("v656-r1-original.zip","e9235ea695f2f4eb25c8c03ee686bea00a12c4ffc348877a2a531e6b3c48956b",57,None),
              ("v656-w-independent.zip","78a906a2e0ce8b3f1c3ed1f4adf1cf0a20974262d5a751682ff32d6da6baf447",105,("KUOS.Architecture.QiC60WeakIncidenceWitnessTransportV6_55W","qi-v655-W/import.olean")),
              ("v655-r4-original.zip","899874ccd0111e08c2430b997c642fedbc1b0bed4f8b7b85e73eb892e3fd2412",115,None),
              ("v655-r3-original.zip","9de670e5e6e5d1ccf9f5227d087e23d6984f11afd5e3c2d556986a1156d4fa96",103,None),
              ("v655-r2-original.zip","720babbdf4b8927f31d99d6ffdb0756fa0585dcf0ece332a2c40d9fc19561724",91,None),
              ("v655-r1-original.zip","b1a1d03688548e1f4d7b70b496576d1a22840d585895d3a728efd6fd55052ad3",52,None),
              ("v654-parent-independent.zip","0b16f845e878c83897fac620876cb5bd1b489b2d013a8d18d54c988a15750f47",72,("KUOS.Architecture.QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53","qi-v653-independent/import.olean")),
              ("v653-r1-sandbox-original.zip","861bfea35ee62be891e14ee2de47929cd152183b4fd9c4b12a5689d1506f0848",64,None),
              ("v653-parent-independent.zip","96e33388afbb5b450ecfe64473860ba28472ea9648f399e9d7a391577e597adb",72,("KUOS.Architecture.QiC60SharedEdgeNonStrictIsomorphismV6_52","qi-v652-independent/import.olean")),
              ("v652-sandbox-original.zip","e6c18811507ca411f24665900414a7cd2bb5894d2dc968d3d0175684fbc374ad",64,None),
              ("qi-v651-independent-original.zip","398ba68347ca969e5078eb92bb6f43a5426c687936e38e0b27b2872b24f3b583",54,("KUOS.Architecture.QiC60SharedEdgeNonStrictLocalizationV6_51","qi-v651-independent/import.olean")),
              ("qi-v651-r4-original.zip","cb9da60d751b16c8be11c7d76cb5779a6f495db5aa7eb1223367ccedae732717",115,None)]
            for name,h,count,pair in oldchain:
                if not missing:break
                data=child(z,name,h);z.close();z=zipfile.ZipFile(io.BytesIO(data))
                need(len(z.namelist())==count and z.testzip() is None,"OLDER_CAPSULE_CRC:"+name)
                if pair:admit(z,pair[0],pair[1],name)
            if missing:
                for n in z.namelist():
                    if n.startswith("qi-v651/dependency-capsule/") and n.endswith(".olean"):
                        m=n.removeprefix("qi-v651/dependency-capsule/").removesuffix(".olean").replace("/",".")
                        admit(z,m,n,"qi-v651-r4-original.zip")
        finally:z.close()
    save(out/"missing-dependency-recovery.json",dict(initial_absent=original,restored=restored,still_missing=sorted(missing),overwrites=0,rebuilds_invoked=0))
    need(not missing,"UNRECOVERED_DEPENDENCIES:"+repr(sorted(missing)))

def parent_batch(root,out,axes):
    pf=out/"parent-all.lean"
    pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+ns+n+"\n" for label,_,ns,count in PARENTS for n in axes[label]))
    rc,log,seconds=run(root,["lake","env","lean",str(pf)],out/"parent-all.log")
    result={}
    for label,_,ns,count in PARENTS:
        aa,issues=audit(log,ns,list(axes[label]))
        result[label]=dict(passed=rc==0 and not BAD.search(log) and len(aa)==count and aa==axes[label] and good(issues),axioms=aa,issues=issues)
    save(out/"parent-batch.json",dict(passed=all(v["passed"] for v in result.values()),declarations=232,processes=1,seconds=seconds,results=result))
    need(all(v["passed"] for v in result.values()),"PARENT_BATCH")
    return result

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV663\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v663-R2-sandbox-source","version":"1"}})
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
    save(out/"source-declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp-source.json",result)
    print("QI_V663_MCP_SOURCE_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result


def evaluate_import_mcp(root,ds,out,mp,olean,source_raw):
    """After the independent full-source MCP and fresh Lake build, verify
    each theorem in a tiny import-only document. This avoids re-elaborating
    the 631-line theorem module in the serial scratch pool repeatedly.
    Each actual MCP response must match the full-source axiom inventory."""
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    th=[d["name"] for d in ds if d["kind"]=="theorem"]
    rel=Path("formal/QiV663IndependentImportAudit.lean")
    stub=("import "+MOD+"\nset_option warningAsError true\n").encode()
    write(root/rel,stub);write(out/"mcp-import-source.lean",stub)
    before=sha(olean);start=time.monotonic();client=None;per={};errors=[];times={}
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v663-R2-sandbox-import","version":"1"}})
        save(out/"mcp-import-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_IMPORT_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_IMPORT_TOOLS")
        diag=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(rel),"start_line":1,"end_line":2,"timeout_s":2400}})
        save(out/"mcp-import-diagnostics.json",diag)
        v=structured(diag)
        need(v["success"] and not v["partial"] and not v["timed_out"] and v["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in v["items"]),"MCP_IMPORT_DIAGNOSTICS")
        for i,n in enumerate(th):
            st=time.monotonic()
            try:
                fn=f"mcp-theorem-{i:02d}.json"
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(rel),"theorem_name":NS+n,"scan_source":False}})
                save(out/fn,raw)
                d=structured(raw);v=normalized(d["axioms"])
                need(d["warnings"]==[] and v==mp["axioms"][n] and set(v)<=AX,"MCP_IMPORT_INDIVIDUAL:"+n)
                per[n]=v
            except Exception as e:errors.append([n,str(e)])
            times[n]=time.monotonic()-st
    except Exception as e:errors.append(["client",str(e)])
    finally:
        if client:
            try:client.close()
            except Exception as e:errors.append(["close",str(e)])
    elapsed=time.monotonic()-start
    stable=before==sha(olean) and (root/rel).read_bytes()==stub and (root/SOURCE).read_bytes()==source_raw
    result=dict(passed=not errors and stable and set(per)==set(th),theorems=per,errors=errors,seconds=elapsed,per_theorem_seconds=times,import_olean_sha256=before,source_sha256=digest(source_raw),stub_sha256=digest(stub),stable=stable,mode="fresh_sandbox_olean_import")
    save(out/"mcp-import.json",result)
    print("QI_V663_IMPORT_MCP_TIMINGS",json.dumps(result,sort_keys=True),flush=True)
    return result



def main():
    ap=argparse.ArgumentParser();ap.add_argument("--root",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);args=ap.parse_args()
    root=args.root.resolve();out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
    head=cmd(CUR,"git","rev-parse","HEAD");tree=cmd(CUR,"git","rev-parse","HEAD^{tree}")
    need(head==os.environ["GITHUB_SHA"] and cmd(CUR,"git","rev-parse","HEAD^")==R1_HEAD and cmd(CUR,"git","rev-parse","HEAD^^")==BASE,"CANDIDATE_PARENT")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_BINDING")
    diff=cmd(CUR,"git","diff","--name-status",BASE,head)
    allowed={str(SOURCE),"scripts/qi_v663_r1_sandbox.py",".github/workflows/qi-v663-r1-sandbox.yml","scripts/qi_v663_r2_sandbox.py",".github/workflows/qi-v663-r2-sandbox.yml"}
    need(set(diff.splitlines())=={"A\t"+v for v in allowed},"ADDITIVE_SCOPE")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();need(blob(CUR/SOURCE)==BLOB,"FIXED_CANDIDATE")
    ds=inventory(txt);names=[d["name"] for d in ds];th=[d["name"] for d in ds if d["kind"]=="theorem"]
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    receipt=dict(status="HOLD",head=head,tree=tree,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=BLOB,source_sha256=digest(raw),declarations=len(ds),theorems=len(th),independent_ci=False,merge_authority=False,candidate_origin="conversation_constructed_finite_schedule_and_proof",candidate_regenerated=False)
    try:
        receipt["r1_failure_replay"]=replay_r1(out,raw,ds)
        want,axes,r1archive=parent_archive(root,out)
        restore_missing(root,out,want,r1archive)
        # Current certified canonical overlay can have different compiler-mode
        # olean bytes. Never overwrite them using the historical parent ZIP.
        current,delta=snapshot(root,want)
        need(len(current["local"])==1009 and len(current["external"])==121,"INPUT_SCOPE")
        need(all(v["source"] is not None and v["olean"] is not None for v in current["local"].values()) and all(v is not None for v in current["external"].values()),"INPUT_COMPLETENESS")
        need(all(row["group"]=="local" and row["actual"]["source"]==row["expected"]["source"] for row in delta),"SOURCE_EXTERNAL_PIN_MATCH")
        save(out/"canonical-versus-historical-inputs.json",delta)
        save(out/"inputs-before.json",current)
        receipt["parent_audit"]=parent_batch(root,out,axes)
        need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
        write(root/SOURCE,raw)
        mp=evaluate_mcp(root,ds,txt,out)
        receipt["mcp"]=mp
        mid,md=snapshot(root,current);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
        need(mp["passed"] and not md and mid==current and (root/SOURCE).read_bytes()==raw,"SOURCE_MCP_OR_INPUT_STABILITY")
        dst=out/"candidate.olean"
        rc,log,seconds=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and not BAD.search(log) and dst.is_file(),axioms=aa,issues=issues,seconds=seconds,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        save(out/"direct.json",direct);receipt["direct"]=direct;need(direct["passed"],"DIRECT")
        rc,log,seconds=run(root,["lake","build","+"+MOD],out/"lake-build.log")
        pf=out/"import-audit.lean";pf.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
        ir,il,ss=run(root,["lake","env","lean",str(pf)],out/"lake-import.log")
        aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
        inherited=sorted(set(built)&set(want["local"]));ole=root/".lake/build/lib/lean"/module_path(MOD)
        la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and not BAD.search(log+"\n"+il) and ole.is_file() and MOD in built and not inherited,axioms=aa,issues=issues,seconds=seconds+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
        save(out/"lake.json",la);receipt["lake"]=la
        if ole.is_file():shutil.copyfile(ole,out/"import.olean")
        need(la["passed"],"LAKE")
        individual=evaluate_import_mcp(root,ds,out,mp,ole,raw)
        receipt["mcp_import"]=individual
        mp["theorems"]=individual["theorems"];mp["errors"]+=individual["errors"];mp["passed"]=individual["passed"] and set(mp["theorems"])==set(th)
        save(out/"mcp.json",mp)
        obs=read(out/"source-declaration-observations.json")
        for row in obs:row["individual"]=mp["theorems"].get(row["name"])
        save(out/"declaration-observations.json",obs)
        final,fd=snapshot(root,current);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
        receipt["input_stable"]=not fd and final==current and (root/SOURCE).read_bytes()==raw
        need(receipt["input_stable"] and mp["passed"],"INDIVIDUAL_MCP_OR_INPUT_STABILITY")
        receipt["status"]="QI_V663_R2_SANDBOX_GREEN"
    except Exception as e:
        receipt["obstruction"]=repr(e)
        print("QI_V663_HOLD",repr(e),flush=True)
    finally:
        save(out/"sandbox.json",receipt)
        print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V663_R2_SANDBOX_GREEN" else 2

if __name__=="__main__":
    if sys.argv[1:]==["--prepare-r1-parent"]:prepare_r1_parent()
    else:sys.exit(main())
