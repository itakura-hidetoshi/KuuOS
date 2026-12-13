"""R39 independent reobservation of the fixed parent-subpath candidate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No whole-cycle, global resident-accounting, authority or adoption claim.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
SOURCE="r66_r17_r39_unified_root_exact_digest.py"
PIN="6355c6c6ea8f43207c8ae9288b566e4ed2b3edde"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r39-unified-root-exact-digest-49168847111-1"
COMMIT="bc7a2d679f7f41b714dbf9fd265bf8402fa039e8"
TREE="0b0a07c4cd0362ac79be0de690192d979877cc12"
ZIP="74ffd3ac1ce9675e51fc253b373a7bc11c4f800c76480b20b912e78628e48857"
OLD_RUNNER="GitHub Actions 1000449510"
OLD_BOOT="7509d4ab-0134-450b-ac61-bde8bf6f9b7e"
MODES=("normal","optimized")
ARMS=("baseline","candidate")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,performance_certified=False,native_whole_cycle_executed=False,
 current_reads_skipped=False,qualification_results_cached=False,active_now=False,future_only=True)
def need(ok,why):
    if not ok:raise ValueError("R39 independent:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with p.open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(p.read_bytes())
def candidate():
    p=HERE.with_name(SOURCE);need(blob(p.read_bytes())==PIN,"candidate_pin")
    spec=importlib.util.spec_from_file_location("r39_independent_candidate",p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def identity():
    r=os.environ["RUNNER_NAME"];b=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(bool(r) and bool(b) and r!=OLD_RUNNER and b!=OLD_BOOT,"independent_runner_boot")
    return dict(runner=r,boot=b,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT)
def summarize(readbytes,names,result,boot,ref):
    need(result["status"]=="R39_UNIFIED_ROOT_DIAGNOSTIC_COMPLETE"
         and result["all_106_semantic_members_exact"] is True and result["all_original_R36_oracles_passed"] is True
         and result["existing_R6_private_cache_full_resident_accounting"]=="NO_DATA"
         and result["full_cycle_comparison"]=="NO_DATA"
         and all(result[k]==v for k,v in FLAGS.items()),"result_scope")
    tests={}
    for mode in MODES:
        q=json.loads(readbytes("selftest-"+mode+".json"))
        need(q["status"]=="PASS" and all(q[k] is True for k in
             ("changed_equal_length","mutable_original","foreign_original","wrong_digest_refused")),"selftest")
        tests[mode]=q
    pairs={};groups=set()
    for mode in MODES:
        need(len(result["pairs"][mode])==2,"pair_domain")
        expected=ref[mode+"-1"]
        for i,x in enumerate(result["pairs"][mode],1):
            pair={}
            for arm in ARMS:
                pre=f"pair{i}-{arm}/{mode}/"
                q=json.loads(readbytes(pre+"r39-digest.json"))
                rr=json.loads(readbytes(pre+"r30-worker.json"))
                w=json.loads(readbytes(pre+"worker-report.json"))
                m=json.loads(readbytes(pre+"meter.json"))
                row=x[arm]
                need(q["status"]==w["status"]=="PASS" and q["mode"]==rr["mode"]==m["mode"]==mode
                     and q["arm"]==m["arm"]==arm and rr["original_R36_oracle"] is True
                     and rr["actual_nested_R6_source_bound"] is True
                     and q["digest"]==row["digest"] and w["shared"]==row["shared"],"worker_binding")
                need(m["boot_id"]==boot and m["cgroup"] not in groups and m["descendants_observed"]>0
                     and m["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000)
                     and m["refusal"] is None and m["drained"] is True and m["exit_code"]==0
                     and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"]==row["cpu_usec"]
                     and 0<m["monitor_cpu_usec"]<=5000000 and m["total_observed_cpu_usec"]<=180000000
                     and m["elapsed_ns"]<=240000000000,"meter_binding")
                groups.add(m["cgroup"])
                aliases=rr["aliases"];a=aliases[0]["stats"]
                need(len(aliases)==2 and aliases[1]["stats"]["calls"]==25
                     and {k:a[k] for k in expected["candidate_counts"]}==expected["candidate_counts"],"group_counts")
                origins=[[v["path"],v["function"],v["line"],v["calls"],v["output_bytes"],v["root_hits"]] for v in aliases[0]["origins"]]
                need(origins==expected["origins"],"group_origin")
                old=[v["archive"] for v in w["R6_records"] if v["audit_passed"] is True]
                need(len(old)==1 and {k:old[0][k] for k in ("sha","gitblob","r22_sha")}==row["R6_private_digest_stats"],"private_digest")
                s=w["shared"]
                if arm=="candidate":
                    t=q["digest"];z=t["stats"]
                    need(t["status"]=="EXACT_UNIFIED_ROOT_DIGEST_OBSERVED" and z==dict(calls=13560,hit_bytes=7326867093,
                         hits=9038,input_bytes=7331394800,misses=2,original_calls=4593,rechecks=71,size_bypass=4520)
                         and t["peak_bytes"]==1622391 and t["peak_entries"]==2 and t["guard_bypass"]==0
                         and t["outside_calls_original"]==58760 and t["cycle_policy_not_cached"] is True
                         and t["all_other_sha_calls_original"] is True and t["original_alias_restored"] is True
                         and t["full_byte_equality"] is True and t["digest_only_key"] is False
                         and rr["shared_reservation"]==dict(bytes=32*1024*1024,entries=352)
                         and (s["hits"],s["misses"],s["evictions"])==(587104,2407,2055),"digest_exact")
                else:
                    need(q["digest"] is None and rr["shared_reservation"]==dict(bytes=36*1024*1024,entries=384)
                         and (s["hits"],s["misses"],s["evictions"])==(587305,2206,1822),"baseline_exact")
                live=pre+"live-"+mode+"/"
                semantic={n[len(live):]:sha(readbytes(n)) for n in names
                          if n.startswith(live) and Path(n).name!="resource-measurements.json"}
                need(len(semantic)==106 and "independent-result.json" in semantic
                     and sha(json.dumps(semantic,**KW).encode())==row["semantic_sha256"]==expected["semantic_sha256"],"semantic_files")
                pair[arm]=dict(cpu_usec=row["cpu_usec"],semantic=semantic,
                    digest=q["digest"],shared=s,private_digest=row["R6_private_digest_stats"],
                    group_counts={k:a[k] for k in expected["candidate_counts"]},origins=origins)
            a,b=pair["baseline"],pair["candidate"];gain=1-b["cpu_usec"]/a["cpu_usec"]
            ok=b["cpu_usec"]*100<=a["cpu_usec"]*95
            need(a["semantic"]==b["semantic"] and x["gain"]==gain and x["pass_margin"] is ok,"paired_rederive")
            pairs[f"{mode}-{i}"]=dict(baseline_cpu_usec=a["cpu_usec"],candidate_cpu_usec=b["cpu_usec"],
                  gain=gain,pass_margin=ok,semantic_sha256=expected["semantic_sha256"],semantic_members=106,
                  baseline_shared=a["shared"],candidate_shared=b["shared"],digest=b["digest"],
                  baseline_private_digest=a["private_digest"],candidate_private_digest=b["private_digest"],
                  group_counts=b["group_counts"],origins=b["origins"])
    need(len(groups)==8,"eight_distinct_groups")
    ok=all(x["pass_margin"] for x in pairs.values())
    need(result["next_trial_candidate"]==("unified_root_exact_digest" if ok else "NO_CHANGE"),"selection_rederived")
    return dict(pairs=pairs,selftests=tests,all_margins=ok)
def audit(repo,archive,out):
    ident=identity();q=candidate()
    q.r37().final(repo,archive,COMMIT,E,TREE,ZIP,out/"r39-sandbox-zip-audit.json")
    need(read(out/"r39-sandbox-zip-audit.json")["exact_member_count"]==927,"ZIP_count")
    d=repo/(E+"-final-audit");rb=(d/"receipt.json").read_bytes();r=json.loads(rb)
    need(blob(rb)=="5ef8c0d0532116a9606a5977693396b729a16f38"
         and r["status"]=="R39_DIGEST_EVIDENCE_REPAIR_PASS" and r["unified_root_diagnostic_certified"] is True
         and r["runner"]==OLD_RUNNER and r["tested_head"]=="ff63b123a0c78766b91947c735971353facd3fde"
         and r["native_whole_cycle_executed"] is False and r["independent_runner_certified"] is False
         and r["evidence_commit"]==COMMIT and r["evidence_tree"]==TREE and r["artifact_digest"]==ZIP
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"final_receipt")
    with zipfile.ZipFile(archive) as z:
        pre=z.read("receipt.json");p=json.loads(pre)
        need(blob(pre)=="1e0f6ed900a2431fddce66202c9ec837aa87dbd3" and p["status"]=="R39_DIGEST_PREUPLOAD_REAUDIT_PASS"
             and p["runner"]==OLD_RUNNER and all(v=="success" for v in p["steps"].values()),"preupload")
        b=z.read("result.json");x=json.loads(b);prior=z.read("r39-prior.json")
        need(blob(b)=="2f1054df9b6deb63282bf3c3d62db426e21e1ab9"
             and blob(prior)=="2645af56e0741e29b134ad9aed43d3a346b83e70"
             and blob(z.read(SOURCE))==PIN,"result_and_candidate")
        s=summarize(z.read,z.namelist(),x,OLD_BOOT,json.loads(prior)["R30_reference"])
    need(s["all_margins"],"sandbox_gate")
    put(out/"r39-sandbox-audit.json",dict(status="PASS",identity=ident,all_927_members_exact=True,
        source_blob=PIN,old_result_blob=blob(b),old_receipt_blob=blob(rb),observations=s,**FLAGS))
def verify(out):
    a=read(out/"r39-sandbox-audit.json");ident=identity()
    need(a["status"]=="PASS" and a["identity"]==ident,"current_audit_binding")
    ref=read(out/"r39-prior.json")["R30_reference"]
    b=read(out/"result.json")
    files={p.relative_to(out).as_posix():p for p in out.rglob("*") if p.is_file()}
    s=summarize(lambda n:files[n].read_bytes(),list(files),b,ident["boot"],ref)
    old=a["observations"];need(s["selftests"]==old["selftests"],"selftest_reproduction")
    need(set(s["pairs"])==set(old["pairs"]),"pair_domain")
    compare=("semantic_sha256","semantic_members","baseline_shared","candidate_shared","digest",
             "baseline_private_digest","candidate_private_digest","group_counts","origins")
    for k,v in s["pairs"].items():
        for n in compare:need(v[n]==old["pairs"][k][n],"exact_reproduction:"+k+":"+n)
    ok=s["all_margins"]
    put(out/"independent-result.json",dict(status="R39_INDEPENDENT_DIAGNOSTIC_PASS" if ok else "R39_INDEPENDENT_MARGIN_NOT_REPRODUCED",
        identity=ident,independent_parent_subpath_performance_reproduced=ok,independent_runner_reobserved=True,
        exact_semantics_reproduced=True,exact_scope_counters_reproduced=True,
        independent_runner_certified=False, # Final ZIP receipt is the later binding, not this pre-upload result.
        observations=s,sandbox_audit_sha256=sha((out/"r39-sandbox-audit.json").read_bytes()),
        rerun_result_sha256=sha((out/"result.json").read_bytes()),
        source_blob=PIN,existing_R6_private_cache_full_resident_accounting="NO_DATA",
        whole_cycle_performance="NO_DATA",**FLAGS))
    need(ok,"independent_margin_not_reproduced")
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="verify":verify(Path(a[0]).resolve())
    else:raise ValueError("command")
