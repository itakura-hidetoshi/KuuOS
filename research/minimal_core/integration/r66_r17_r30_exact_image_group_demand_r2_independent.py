"""R30 R2 separate-runner diagnostic verification (not whole-cycle admission).
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib, importlib.util, json, os, sys, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
PARENT="c67c7a719999799d6e202d1b59d1637700cfa205"
PTREE="92772e159ecc6d9b296f182164ed9a0558059306"
TESTED="e5024c67d019253b110de81adeb15dedbd873ddf"
SOURCE="r66_r17_r30_exact_image_group_demand_r2.py"
SOURCE_BLOB="31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r30-exact-image-group-demand-r2-49106701624-1"
ZIP="69d29187a913f0de42f8aa6bee5e0887ed84888b96ae76bd3df925cbf78c78c1"
RECEIPT="54201ca97c07a4202bed0a85ed1128bcd6cf7c59"
RESULT="478c750f38ec0af6f8bf57010be15707540552fa"
OLD_RUNNER="GitHub Actions 1000449465"
OLD_BOOT="ee5c1729-b1df-4918-9ff9-d591147a82e1"
MODES=("normal","optimized")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
 current_main_certified=False,native_whole_cycle_executed=False,performance_certified=False,
 current_reads_skipped=False,qualification_results_cached=False,active_now=False,future_only=True,
 adoption=False)
def need(ok,reason):
    if not ok:raise ValueError("R30 independent:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def candidate():
    p=HERE.with_name(SOURCE);need(blob(p.read_bytes())==SOURCE_BLOB,"candidate_bytes")
    s=importlib.util.spec_from_file_location("r30_independent_candidate",p)
    m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def identity():
    runner=os.environ["RUNNER_NAME"];b=boot()
    need(runner!=OLD_RUNNER and b!=OLD_BOOT and bool(b),"distinct_runner_boot")
    return dict(runner=runner,boot=b,old_runner=OLD_RUNNER,old_boot=OLD_BOOT)
def summarize(read,member_names,result,expected_boot):
    need(result["status"]=="R30_DIAGNOSTIC_COMPLETE" and result["next_trial_candidate"]=="exact_image_group"
         and result["all_paired_semantic_bytes_equal"] is True and result["adoption"] is False
         and all(result[k]==v for k,v in FLAGS.items()),"diagnostic_selection")
    pairs={}
    for mode in MODES:
        # Check fresh differential tests and real accounting, not only the saved summary.
        q=json.loads(read("selftest-"+mode+".json"))
        need(q["valid"]==5 and q["refusals"]==8 and q["stats"]["stats"]["root_hits"]==3,"selftest")
        need(len(result["pairs"][mode])==2,"pair_domain")
        for i,row in enumerate(result["pairs"][mode],1):
            pair={}
            for trial in ("control","candidate"):
                prefix=f"pair{i}-{trial}/{mode}/"
                rr=json.loads(read(prefix+"r30-worker.json"));m=json.loads(read(prefix+"meter.json"))
                w=json.loads(read(prefix+"worker-report.json"));s=row[trial]
                need(rr["actual_nested_R6_source_bound"] is True and rr["original_R36_oracle"] is True
                     and rr["mode"]==mode and rr["trial"]==trial and w["status"]=="PASS"
                     and rr["aliases"]==s["aliases"] and w["shared"]==s["shared"],"worker_binding")
                need(m["boot_id"]==expected_boot and m["refusal"] is None and m["drained"] is True
                     and m["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000)
                     and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"]==s["cpu_usec"]
                     and m["monitor_cpu_usec"]<=5000000 and s["cpu_usec"]<=180000000,"meter_binding")
                aliases=rr["aliases"];need(len(aliases)==2 and aliases[0]["module"]=="research.minimal_core.r23.memory_image"
                    and aliases[1]["module"]=="memory_image" and aliases[1]["stats"]["calls"]==25,"alias_domain")
                a=aliases[0]["stats"];need(a["calls"]==2280 and sum(x["calls"] for x in aliases[0]["origins"])==2280,"call_count")
                need(all(x["errors"]==0 for al in aliases for x in al["origins"]),"call_error")
                if trial=="candidate":
                    need((a["root_hits"],a["root_misses"],a["image_hits"],a["original_rechecks"],a["peak_entries"])==(2238,42,2274,18,48)
                         and a["peak_bytes"]<=8*1024*1024 and a["key_bytes"]==342958020 and a["key_cpu_ns"]>0
                         and rr["shared_reservation"]==dict(bytes=36*1024*1024,entries=384)
                         and w["shared"]["misses"]==2206 and w["shared"]["evictions"]==1822,"candidate_reuse")
                else:need(a.get("root_hits",0)==0 and w["shared"]["misses"]==69418
                     and w["shared"]["evictions"]==68970,"control")
                live=prefix+"live-"+mode+"/"
                semantic={n[len(live):]:sha(read(n)) for n in member_names if n.startswith(live)
                          and Path(n).name!="resource-measurements.json"}
                need("independent-result.json" in semantic and
                     sha(json.dumps(semantic,**KW).encode())==s["semantic_sha256"],"semantic_bytes")
                pair[trial]=dict(semantic=semantic,cpu=s["cpu_usec"],stats=a,
                                 origins=[[x["path"],x["function"],x["line"],x["calls"],x["output_bytes"],x["root_hits"]] for x in aliases[0]["origins"]])
            a,b=pair["control"],pair["candidate"]
            gain=1-b["cpu"]/a["cpu"]
            need(a["semantic"]==b["semantic"] and row["root_hits"]==2238 and gain==row["gain"]
                 and row["pass_margin"] is True and b["cpu"]*100<=a["cpu"]*95,"pair_margin")
            pairs[f"{mode}-{i}"]=dict(control_cpu=a["cpu"],candidate_cpu=b["cpu"],gain=gain,
                 semantic_sha256=row["candidate"]["semantic_sha256"],
                 candidate_counts={k:b["stats"][k] for k in ("calls","root_hits","root_misses","image_hits","original_rechecks","peak_entries","peak_bytes","key_bytes")},
                 candidate_key_cpu_ns=b["stats"]["key_cpu_ns"],origins=b["origins"],semantic_members=len(b["semantic"]))
    return pairs
def audit(repo,archive,out):
    c=candidate();p=c.prior();ident=identity()
    need(p.rev(repo,PARENT+"^{tree}")==PTREE and p.rev(repo,PARENT+"^")==TESTED,"parent")
    need(p.rev(repo,TESTED+":"+str(HERE.relative_to(repo).parent/SOURCE))==SOURCE_BLOB,"original_source")
    need(sha(archive.read_bytes())==ZIP,"zip_digest")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==918 and z.testzip() is None,"zip_domain")
        r=z.read("receipt.json");q=json.loads(r);b=z.read("result.json");result=json.loads(b)
        need(blob(r)==RECEIPT and blob(b)==RESULT and q["status"]=="R30_DIAGNOSTIC_COMPLETE"
             and q["tested_head"]==TESTED and q["observed_main"]==MAIN and q["runner"]==OLD_RUNNER
             and q["fixed_execution_root"]==ROOT and q["fixed_execution_tree"]==TREE and q["result"]==result
             and all(v=="success" for v in q["steps"].values()) and set(q["files"])==set(names)-{"receipt.json"},"receipt")
        files={}
        for row in p.git(repo,"ls-tree","-r","-z",PARENT,"--",E).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(n.startswith(E+"/") and kind=="blob","git_domain")
            n=n[len(E)+1:];need(n in names and n not in files,"git_names")
            raw=z.read(n);need(blob(raw)==oid and p.git(repo,"cat-file","blob",oid)==raw
                     and (n=="receipt.json" or sha(raw)==q["files"][n]),"exact:"+n)
            files[n]=(mode,raw)
        need(set(files)==set(names) and sum(any(x.startswith(".") for x in n.split("/")) for n in names)==72,"full_domain")
        t=p.tree_id(files);need(t==p.rev(repo,PARENT+":"+E),"subtree")
        pairs=summarize(z.read,names,result,OLD_BOOT)
    p.put(out/"sandbox-audit.json",dict(status="PASS",members=918,hidden=72,tree=t,zip_sha256=ZIP,
          result_blob=RESULT,receipt_blob=RECEIPT,identity=ident,pairs=pairs,
          all_git_zip_bytes_equal=True,independent_runner_certified=False,**FLAGS))
def verify(out):
    c=candidate();p=c.prior();a=p.read(out/"sandbox-audit.json");ident=identity()
    need(a["identity"]==ident and a["status"]=="PASS","audit_binding")
    result=p.read(out/"result.json")
    fs={q.relative_to(out).as_posix():q for q in out.rglob("*") if q.is_file()}
    pairs=summarize(lambda n:fs[n].read_bytes(),list(fs),result,ident["boot"])
    need(set(pairs)==set(a["pairs"]),"paired_domain")
    for k,x in pairs.items():
        y=a["pairs"][k]
        for n in ("semantic_sha256","candidate_counts","origins","semantic_members"):
            need(x[n]==y[n],"independent_exact:"+k+":"+n)
    p.put(out/"independent-result.json",dict(status="R30_R2_INDEPENDENT_DIAGNOSTIC_PASS",
          identity=ident,pairs=pairs,sandbox_audit_sha256=sha((out/"sandbox-audit.json").read_bytes()),
          retained_candidate_blob=SOURCE_BLOB,rerun_result_sha256=sha((out/"result.json").read_bytes()),
          independent_runner_certified=True,independent_parent_subpath_performance_reproduced=True,
          whole_cycle_performance="NO_DATA",**FLAGS))
if __name__=="__main__":
    if sys.argv[1]=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif sys.argv[1]=="verify":verify(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
