"""R33 independent historical replay certification, not live Native adoption.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib, json, os, statistics, sys, zipfile
from pathlib import Path

R2DIR="research/minimal_core/evidence/integration/central-core-native-r66-r17-r33-artifact-reaudit-r2-49117004128-1"
R2RUN=49117004128
R2ART=16677895188
R2SHA="2e36d9521b7acf98699dfd30810a7860ad00835da6c9cff6f70deadd0649bf15"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
MODES=("normal","optimized")
PHASES=("train","heldout")
ORDERS=("observed","reversed")
COUNTS=dict(replay_rows=64,authenticate=768,step=768,seal=3136)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
           adoption=False,performance_certified=False,native_whole_cycle_executed=False,
           current_main_certified=False,active_now=False,future_only=True,
           current_reads_skipped=False,qualification_results_cached=False)
def need(ok,why):
    if not ok:raise ValueError("R33Independent:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
        f.flush();os.fsync(f.fileno())
def bind(repo,run,out):
    p=Path(repo)/ (R2DIR+"-final-audit")
    raw=(p/"receipt.json").read_bytes()
    need(blob(raw)=="df9ff6fe3673a55fc03b234c1d775b23ebc253fa","R2_final_receipt")
    q=json.loads(raw)
    need(q["status"]=="R33_R2_EVIDENCE_REPAIR_PASS" and q["original_conclusion"]=="failure"
         and q["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success")
         and q["artifact_id"]==str(R2ART) and q["artifact_digest"]==R2SHA
         and q["runner"]=="GitHub Actions 1000449482" and q["performance_remeasured"] is False,
         "R2_receipt_scope")
    need(set(q["files"])=={x.name for x in p.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((p/n).read_bytes())==v for n,v in q["files"].items()),"R2_final_receipt_files")
    j=read(run)
    need(j["id"]==R2RUN and j["status"]=="completed" and j["conclusion"]=="success"
         and j["head_sha"]=="d06ee1764fb964861a01b4f6096a067049c67988" and j["run_attempt"]==1,
         "R2_CI")
    name=os.environ["RUNNER_NAME"]
    need(name and name not in ("GitHub Actions 1000449481",q["runner"]),"separate_runner")
    put(out,dict(status="R33_INDEPENDENT_RUNNER_BOUND",runner=name,
                 prior_runners=["GitHub Actions 1000449481",q["runner"]],
                 boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
                 python=sys.version,run_id=os.environ["GITHUB_RUN_ID"],
                 tested_head=os.environ["GITHUB_SHA"],R2_final_receipt_blob=blob(raw),**FLAGS))
def compare(oldzip,evidence):
    d=Path(evidence);summary={};matches=0;semantic={}
    with zipfile.ZipFile(oldzip) as old:
        # Re-run of original R32 audit is deterministic, not a re-executed cycle.
        need(json.loads(old.read("r32-audit.json"))==read(d/"r32-audit.json"),"R32_reaudit_exact")
        for mode in MODES:
            name="measure-"+mode+".json"
            a=json.loads(old.read(name));b=read(d/name)
            need({k:v for k,v in a.items() if k!="reports"}=={k:v for k,v in b.items() if k!="reports"}
                 and b["mode"]==mode and b["fixed_root"]==ROOT and b["fixed_tree"]==TREE
                 and b["status"]=="R33_HISTORICAL_SIGNED_JSON_DIAGNOSTIC_PASS"
                 and b["cache_cap_bytes"]==4194304 and b["cache_entries"]==32
                 and all(b[k] is v for k,v in FLAGS.items()),"mode_and_scope_"+mode)
            need(set(a["reports"])==set(b["reports"])==set(PHASES),"phase_domain")
            for phase in PHASES:
                x,y=a["reports"][phase],b["reports"][phase]
                need(x["inputs"]==y["inputs"] and x["faults"]==y["faults"]==
                     dict(signed_refusals=4,invalid_refusals=5,post_fault_replay_exact=True),"inputs_faults")
                need(y["inputs"]["original_signed_replay_exact"] is True
                     and y["inputs"]["measured_acceptance_disjoint"] is True,"signed_and_heldout")
                def indexed(q):
                    z={(v["order"],v["round"]):v for v in q["pairs"]}
                    need(len(q["pairs"])==len(z)==8 and set(z)=={(o,i) for o in ORDERS for i in range(4)},"pair_domain")
                    return z
                ai,bi=indexed(x),indexed(y)
                for order in ORDERS:
                    key=mode+"-"+phase+"-"+order; rows=[]
                    for i in range(4):
                        u,v=ai[order,i],bi[order,i]
                        expected=["control","candidate"] if i%2==0 else ["candidate","control"]
                        need(u["arm_order"]==v["arm_order"]==expected,"arm_order")
                        for arm in expected:
                            h,j=u[arm],v[arm]
                            need(h["digest"]==j["digest"] and h["original_counts"]==j["original_counts"]==COUNTS,
                                 "exact_outputs_calls_"+key)
                            need(j["replay_cpu_ns"]>0 and j["total_cpu_ns"]>=j["replay_cpu_ns"],"cpu_domain")
                            s,t=h["stats"],j["stats"]
                            deterministic=lambda a:{k:v for k,v in a.items() if k not in ("key_cpu_ns","peak_bytes")}
                            need(deterministic(s)==deterministic(t),"cache_counters_"+key)
                            if arm=="candidate":
                                need(t["calls"]==3136 and t["hits"]==704 and t["rechecks"]==6
                                     and t["peak_entries"]<=32 and 0<t["peak_bytes"]<=4194304,"cache_budget")
                            else:need(t==dict(calls=3136,original_only=3136),"control")
                            matches+=1
                        need(v["control"]["digest"]==v["candidate"]["digest"],"paired_outputs")
                        rows.append(v)
                    med={arm:{k:statistics.median(row[arm][k] for row in rows)
                              for k in ("replay_cpu_ns","total_cpu_ns")} for arm in ("control","candidate")}
                    c,e=med["control"],med["candidate"]
                    passed=e["replay_cpu_ns"]*100<=c["replay_cpu_ns"]*95 and e["total_cpu_ns"]<=c["total_cpu_ns"]
                    summary[key]=dict(medians=med,gain=1-e["replay_cpu_ns"]/c["replay_cpu_ns"],pass_margin=passed)
                    semantic[key]=[row["candidate"]["digest"] for row in rows]
    for p in PHASES:
        for o in ORDERS:
            need(semantic["normal-"+p+"-"+o]==semantic["optimized-"+p+"-"+o],"cross_mode_digest")
    ok=len(summary)==8 and matches==64 and all(v["pass_margin"] for v in summary.values())
    put(d/"independent-result.json",dict(status="R33_INDEPENDENT_HISTORICAL_REPLAY_PASS" if ok else "R33_INDEPENDENT_PERFORMANCE_OBSTRUCTION",
        summary=summary,exact_arm_comparisons=matches,R32_failure_audit_reproduced=True,
        historical_replay_performance_reproduced=ok,original_call_counts=COUNTS,
        independent_runner_bound=True,independent_runner_certified=False,
        original_failure_retained=True,performance_scope="fixed historical signed fixtures only",
        full_native_cycle="NO_DATA",**FLAGS))
    need(ok,"original_performance_gate")
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op=="bind":bind(*args)
    elif op=="compare":compare(*args)
    else:raise ValueError("command")
