"""R85E full historical R84 offline paired replay. Hidetoshi Itakura, Apache-2.0."""
import hashlib, importlib.util, json, os, subprocess, sys, time
from pathlib import Path

HERE=Path(__file__).resolve()
ROOT=HERE.parents[3]
ROLES=("sandbox","independent")
ARMS=("original","candidate")
CAND="research/minimal_core/integration/r85d_candidate.py"
PIN="422102830ddded920d45dd13baca79b0af1c28e3"
REF="research/minimal_core/evidence/integration/central-core-native-r66-r17-r85b1-frozen-replay-profile-49514206311-1/r84-full-0.json"
PRIOR="research/minimal_core/evidence/integration/central-core-native-r66-r17-r85d-trial-49519039453-1-final-audit/receipt.json"

def need(ok,msg):
    if not ok:raise ValueError("R85E "+msg)

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def pinned(rel,pin):
    b=(ROOT/rel).read_bytes()
    need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==pin,rel)
    return b

def harness():
    rel="research/minimal_core/integration/r66_r17_r85b1_frozen_replay_profile.py"
    pinned(rel,"1507fae746f498dd49d7849994ac6d35af829993")
    spec=importlib.util.spec_from_file_location("frozen",ROOT/rel)
    h=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(h)
    return h

def run(arm,path):
    need(arm in ARMS,"arm")
    h=harness()
    if arm=="candidate":
        h.SOURCES["R84"]=(CAND,PIN,h.SOURCES["R84"][2])
    h.worker("R84","full",path)

def exact(x):
    q={k:x[k] for k in ("status","kind","runtime","histories","events","history_sha256","subset_sha256",
        "mode_counts","mode_costs","mode_work_proxy","initial_cache","final_cache","full_aggregate_matched",
        "profiled","authority","adoption","external_observation","full_native_cycle_executed")}
    q["scenarios"]=[{k:y[k] for k in ("index","scenario_id","histories","events","work_proxy",
        "history_sha256","cache_before","cache_after")} for y in x["scenarios"]]
    return q

def check(out,role):
    need(role in ROLES,"role")
    prior=json.loads(pinned(PRIOR,"9098bb047341705e6b502f1249ef7fc52d907f47"))
    need(prior["status"]=="R85D_TRIAL_PASS" and prior["independent_runner_certified"] is True,"R85D")
    expected=exact(json.loads(pinned(REF,"2b908bd472a86071d69509576bce7cbb6faac6a0")))
    need((expected["histories"],expected["events"],len(expected["scenarios"]))==(13824,373248,24),"coverage")
    results={}
    for arm in ARMS:
        p=out/f"{role}.{arm}.json"
        x=json.loads(p.read_bytes())
        need(exact(x)==expected,"semantic or cache mismatch "+arm)
        cpu=x["phase_totals"]["runtime"]["cpu_ns"]
        sc=[v["runtime"]["cpu_ns"] for v in x["scenarios"]]
        need(min(sc)>0 and sum(sc)==cpu and x["peak_rss_kib"]>0,"metrics")
        results[arm]=dict(sha256=sha(p),cpu_ns=cpu,wall_ns=x["phase_totals"]["runtime"]["wall_ns"],
                          peak_rss_kib=x["peak_rss_kib"],scenario_cpu_ns=sc)
    a,b=[results[k] for k in ARMS]
    fast=sum(y<x for x,y in zip(a["scenario_cpu_ns"],b["scenario_cpu_ns"],strict=True))
    met=(100*b["cpu_ns"]<=95*a["cpu_ns"] and fast>=20 and 10*b["peak_rss_kib"]<=11*a["peak_rss_kib"])
    return expected,dict(role=role,results=results,faster=fast,criterion_met=met,
                         gain=1-b["cpu_ns"]/a["cpu_ns"],rss_ratio=b["peak_rss_kib"]/a["peak_rss_kib"])

def suite(out,role):
    h=harness()
    for arm in (ARMS if role=="sandbox" else ARMS[::-1]):
        print("Start",role,arm,flush=True)
        subprocess.run([sys.executable,"-I","-B",str(HERE),arm,str(out/f"{role}.{arm}.json")],
                       check=True,timeout=660)
    e,r=check(out,role)
    h.put(out/(role+".json"),e)
    h.put(out/(role+".metrics.json"),r)
    print(json.dumps(r),flush=True)

def audit(out):
    records=[]
    for role in ROLES:
        e,r=check(out,role)
        need(e==json.loads((out/(role+".json")).read_bytes()) and
             r==json.loads((out/(role+".metrics.json")).read_bytes()),"cross audit")
        records.append(r)
    harness().put(out/"qualification.json",dict(semantic_match=True,paired_runners=records,
        history_sha256=e["history_sha256"],histories_per_arm=e["histories"],events_per_arm=e["events"],
        decision="OFFLINE_CRITERIA_MET" if all(r["criterion_met"] for r in records) else "NO_CHANGE",
        full_native_cycle=False,authority=False,adoption=False))

if __name__=="__main__":
    op,path=sys.argv[1:]
    if op=="audit":audit(Path(path))
    elif op in ROLES:suite(Path(path),op)
    else:run(op,Path(path))
