#!/usr/bin/env python3
"""Fresh independent v6.53 Lean evaluation on a distinct runner.
Keep the fixed R1 source, verify the entire R1 archive, reuse only
certified inherited dependencies, and compare all structured MCP
responses and independent direct/Lake outputs. No merge authority."""
from qi_v653_r1_sandbox import *
import qi_v653_r1_sandbox as sb

HEAD="c6df77b48388551970a83be19ab4ab1033ed5d87"
RTREE="f4f4e0eb8547be8e645a5da9ba58a2cf13a30157"
RUN=48172299476
JOB=147853148258
ART=16224096852
SIZE=21502237
DIGEST="861bfea35ee62be891e14ee2de47929cd152183b4fd9c4b12a5689d1506f0848"
SRC="87d78b16b6aecf1b6ac9658a7aea3082f67bb213b607492c40c2a34c29f1d4d8"
DIRECT="0a3abcb3abc513481766b77776ca95cff5264d427746dc5633a686d8e6e9b864"
IMPORT="0029e493c2917432aadb73051cc653c150c09d3834dabcdb510efa4769312bab"
INPUTS="b32c3df62ba757fff20f158f3cc4bb04c8d030d18af8562e5ee051bec66be9ef"
FILES={"scripts/qi_v653_r1_independent.py",".github/workflows/qi-v653-r1-independent.yml"}
PREFIX="qi-v653/"

def archive():
    return Path(os.environ["RUNNER_TEMP"])/"v653-r1-sandbox-original.zip"

def bind_independent(root,cur,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==HEAD and cmd(cur,"git","rev-parse",HEAD+"^{tree}")==RTREE,"INDEPENDENT_HEAD")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",HEAD,h).splitlines())=={"A\t"+p for p in FILES},"APPEND_ONLY")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,h).splitlines())=={"A\t"+p for p in sb.ALLOWED|FILES},"FORMAL_SCOPE")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==BASE2,"CANONICAL")
    need(cmd(root,"git","diff","--no-renames","--name-status",BASE1,BASE)=="A\t"+str(prev.SOURCE),"CERTIFIED_ADDITIVE_PARENT")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    need(blob(cur/SOURCE)==BLOB and sha(cur/SOURCE)==SRC and blob(root/prev.SOURCE)==prev.BLOB and sha(root/prev.SOURCE)==ind.SOURCE,"SOURCE_BYTES")
    need(blob(cur/"scripts/qi_v653_r1_sandbox.py")=="d42e1fb7bf3e91cc806dd4b9f1897f21cdd21729","R1_HARNESS")
    helper=Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"
    need(blob(helper/"qi_v652_r1_sandbox.py")=="43f99b9725b584ec7bd90ad139275e73a41e1bcc" and blob(helper/"qi_v652_r1_independent.py")=="844384f30087f85b9cc945bc2d337adb7685fbe2","FIXED_HELPERS")
    need(not (root/SOURCE).exists(),"FRESH_SOURCE")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,source_sha256=SRC,sandbox_head=HEAD,sandbox_tree=RTREE,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))
    t=Path(os.environ["RUNNER_TEMP"])
    r=read(t/"v653-sandbox-run.json");a=read(t/"v653-sandbox-artifact.json");jobs=read(t/"v653-sandbox-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"SANDBOX_RUN")
    need(a["id"]==ART and a["size_in_bytes"]==SIZE and a["digest"]=="sha256:"+DIGEST and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD and not a["expired"],"SANDBOX_ARTIFACT")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"SANDBOX_JOB")
    nr=read(t/"v653-independent-run.json");nj=read(t/"v653-independent-jobs.json")["jobs"]
    need(nr["id"]==int(os.environ["GITHUB_RUN_ID"]) and nr["id"]!=RUN and nr["head_sha"]==h and len(nj)==1 and nj[0]["id"]!=JOB and nj[0]["head_sha"]==h,"NEW_JOB")
    old=jobs[0]["runner_name"];new=nj[0]["runner_name"]
    need(old and new and old!=new and new==os.environ["RUNNER_NAME"],"DISTINCT_RUNNER")
    save(out/"runner-binding.json",dict(old_run=RUN,old_job=JOB,old_runner=old,run=nr["id"],job=nj[0]["id"],runner=new,head=h))

def verify_archive(cur,out):
    t=Path(os.environ["RUNNER_TEMP"]);p=archive()
    need(p.stat().st_size==SIZE and sha(p)==DIGEST,"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==64 and z.testzip() is None,"R1_ZIP")
        hashes={n:digest(z.read(n)) for n in names}
        def j(n):return json.loads(z.read(PREFIX+n))
        fixed={"sandbox.json":"7abf99cc6ee3fd325819a54e1cee94a81673cca39555a39f9610a13d4b4869f0","binding.json":"ca1b77a9732a3cf8a96f2772c5104253e28dd6f458e517c1b7e4053d43e6b371","candidate-source.lean":SRC,"candidate.olean":DIRECT,"import.olean":IMPORT,"inventory.json":"9a27b51f01d5d953eee852096741f0de634a3b2f0dea08fee62f7ebca1ad8dda","parent-evidence.json":"a9d2a06d31e26db44da92bfbf6d95bdb16edb104663627fcde1361f7d5a42c3b","capsule-reuse.json":"2410e217b2a416a6ced30b24bf2c0cf0cc1e3962cbcb2249ccbf3dc75c2f3af8","dependency-closure.json":"df6f7d6f68e2b75e4cb9c0d7be5f63ac61b7592346421935c5297c731cd1aeed","declaration-observations.json":"a54cab5eeb930660971dccec95b0b5fab2c3946944bd06d9d5f2fc2f3ab2f66f","mcp-full.json":"73bb80d2755908d721f6eb20410b48f2cf80b9214f7091b09b289e608fc1d4b7","mcp.json":"413d07e98125a83d91bdd204ebff4a7a3d49b7a95e6d69d54d01122358346d8e","direct.json":"2ab571b659f987edb8a67e73a6e7f89ad206b4ec06cc2af876e5598cfbd2bddb","lake.json":"1e9c729b4f1b2d64ff5598f1c769f1b87f0da4cff73c32a49de5bf0c85f2adff","parent-audit.json":"6e34c59c70a2d5d8353d04fdf2fcc4df8c608c02fd9af1ccbb183c5e066de724"}
        for n in ("expected-inputs.json","inputs-before.json","inputs-after-mcp.json","inputs-after-direct.json"):fixed[n]=INPUTS
        need(all(hashes[PREFIX+n]==v for n,v in fixed.items()),"R1_FIXED_MEMBERS")
        b=j("binding.json");s=j("sandbox.json");inv=j("inventory.json")
        need(b["head"]==HEAD and b["tree"]==RTREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==RUN and b["source_blob"]==BLOB and b["source_sha256"]==SRC,"R1_BINDING")
        need(s["status"]=="QI_V653_R1_SANDBOX_GREEN" and s["head"]==HEAD and s["run"]==RUN and s["source_blob"]==BLOB and s["source_sha256"]==SRC and s["source_lines"]==512 and s["declarations"]==50 and s["theorems"]==23 and s["input_stable"] is True and s["independent_ci"] is False and s["merge_authority"] is False and s["arbitrary_exact_compatible_local_hom_descent"]=="PROVED" and all(s[k]=="NOT_CLAIMED" for k in ("arbitrary_weak_transition_objects","weak_bilimit","hyperdescent")),"R1_SCOPE")
        need(z.read(PREFIX+"candidate-source.lean")== (cur/SOURCE).read_bytes(),"R1_SOURCE")
        ns=[d["name"] for d in inv];th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(len(ns)==len(set(ns))==50 and len(th)==23,"R1_INVENTORY")
        m=j("mcp.json");d=j("direct.json");l=j("lake.json");pa=j("parent-audit.json");pe=j("parent-evidence.json")
        need(s["mcp"]==m and s["direct"]==d and s["lake"]==l and s["parent_audit"]==pa and all(v["passed"] for v in (m,d,l,pa)) and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and d["exit_code"]==l["build_exit"]==l["import_exit"]==0 and d["olean_sha256"]==DIRECT and l["olean_sha256"]==IMPORT and l["inherited_rebuilds"]==[],"R1_REPORTS")
        full=structured(j("mcp-full.json"));axes,issues=audit("\n".join(i["message"] for i in full["items"]),NS,ns)
        need(full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(i["severity"] not in ("error","warning") for i in full["items"]) and good(issues) and axes==m["axioms"]==d["axioms"]==l["axioms"] and all(set(a)==AX for a in axes.values()),"R1_RAW_MCP")
        obs=j("declaration-observations.json")
        need(len(obs)==50 and [x["name"] for x in obs]==ns and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in obs),"R1_OBSERVATIONS")
        for i,n in enumerate(th):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==m["theorems"][n]==axes[n],"R1_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            log=z.read(PREFIX+n).decode();aa,ee=audit(log,NS,ns)
            need(aa==axes and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"R1_RAW_LOG:"+n)
        log=z.read(PREFIX+"parent-direct.log").decode();aa,ee=audit(log,PNS,list(pe["axioms"]))
        need(aa==pa["axioms"]==pe["axioms"] and len(aa)==30 and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"R1_PARENT_AXIOMS")
        need(not re.search(r"(?m)^.*(?:error|warning):",z.read(PREFIX+"lake-build.log").decode()),"R1_BUILD_LOG")
        inp=j("inputs-before.json")
        need(inp==j("expected-inputs.json")==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")) and {k:len(v) for k,v in inp.items()}==dict(local=999,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"R1_INPUTS")
        raw=z.read("v653-parent-independent.zip")
        need(raw==(t/"v653-parent-independent.zip").read_bytes() and digest(raw)==PDIGEST and len(raw)==PSIZE,"R1_NESTED_PARENT")
        with zipfile.ZipFile(io.BytesIO(raw)) as pz:
            need(len(pz.namelist())==len(set(pz.namelist()))==72 and pz.testzip() is None and {n:digest(pz.read(n)) for n in pz.namelist()}==pe["member_hashes"],"R1_PARENT_MEMBERS")
        save(out/"r1-archive-audit.json",dict(status="R1_ARCHIVE_EXACT",run=RUN,head=HEAD,tree=RTREE,artifact=ART,sha256=DIGEST,bytes=SIZE,members=64,member_sha256=hashes,axioms=axes,structured_mcp_records=24))
        return dict(old=s,inventory=inv,axes=axes,inputs=inp,graph=j("dependency-closure.json"),parent=pe,capsule=j("capsule-reuse.json"))

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    cur=Path.cwd().resolve();root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    bind_independent(root,cur,out)
    v=verify_archive(cur,out)
    want,capsule,pnames,pax=parent_evidence(root,out)
    current_parent=read(out/"parent-evidence.json")
    need({k:a for k,a in current_parent.items() if k!="seconds"}=={k:a for k,a in v["parent"].items() if k!="seconds"},"PARENT_REOBSERVATION")
    need(want==v["inputs"] and len(capsule)==48 and sum(map(len,capsule.values()))==30240800,"CAPSULE_SCOPE")
    need(set(capsule)==set(v["capsule"]["restored"]) and all(dict(bytes=len(raw),sha256=digest(raw))==v["capsule"]["restored"][m] for m,raw in capsule.items()),"CAPSULE_BYTES")
    graph=graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(graph==v["graph"],"EXACT_CLOSURE")
    before=restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV653\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==512 and len(names)==len(set(names))==50 and sum(d["kind"]=="theorem" for d in ds)==23 and names==re.findall(r"(?m)^#print axioms ([sS]electedV653\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"CANDIDATE_INVENTORY")
    need(ds==v["inventory"],"R1_INVENTORY_EQUAL")
    save(out/"inventory.json",ds)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,want);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    comparisons={}
    with zipfile.ZipFile(archive()) as z:
        for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(23))):
            comparisons[n]=(out/n).is_file() and structured(json.loads(z.read(PREFIX+n)))==structured(read(out/n))
    save(out/"mcp-comparison.json",comparisons)
    need(mp["passed"] and mp["axioms"]==v["axes"] and mp["theorems"]==v["old"]["mcp"]["theorems"] and not md and mid==before and len(comparisons)==24 and all(comparisons.values()),"FRESH_MCP_OR_INPUTS")
    pa=direct=lake=None
    if mp["passed"] and not md and mid==before:
        pf=out/"parent-audit.lean";pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
        rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
        a,e=audit(log,PNS,pnames)
        pa=dict(passed=rc==0 and a==pax and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,seconds=sec);save(out/"parent-audit.json",pa)
        if pa["passed"]:
            dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
            a,e=audit(log,NS,names)
            direct=dict(passed=rc==0 and good(e) and a==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
            if direct["passed"]:
                rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
                ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
                ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
                a,e=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
                lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(e) and a==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
                save(out/"lake.json",lake)
                if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=not md and not fd and before==mid==final and sha(target)==sha(cur/SOURCE)
    ok=bool(mp["passed"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V653_R1_INDEPENDENT_LEAN_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,base_tree=TREE,source_blob=BLOB,source_sha256=sha(cur/SOURCE),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=512,declarations=50,theorems=23,mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=999 if stable else None,parent_independent_reobserved=True,independent_ci=ok,merge_authority=False,arbitrary_exact_compatible_local_hom_descent="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_transition_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    receipt.update(tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),runner=read(out/"runner-binding.json"),sandbox_head=HEAD,sandbox_tree=RTREE,sandbox_run=RUN,sandbox_job=JOB,sandbox_artifact=ART,sandbox_sha256=DIGEST,structured_mcp_comparisons=sum(comparisons.values()),dependency_capsule_verified=len(capsule),dependency_capsule_restored=len(read(out/"capsule-reuse.json")["restored"]),direct_olean_equal=bool(direct and direct["passed"] and sha(out/"candidate.olean")==DIRECT),import_olean_equal=bool(lake and lake["passed"] and sha(out/"import.olean")==IMPORT),error_warning_sorryAx=[0,0,0] if ok else None)
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
