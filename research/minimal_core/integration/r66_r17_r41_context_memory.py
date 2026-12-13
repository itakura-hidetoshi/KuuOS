"""Bind R41 replay to both exact R40 runner ZIPs, without new worker trials.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,subprocess,sys,zipfile
from pathlib import Path
REPO=Path(__file__).resolve().parents[3]
D="research/minimal_core/evidence/integration/"
PREFIX="central-core-native-r66-r17-r40-active-self-organization"
PINS=(
 (PREFIX+"-49172918151-1","a589ba195a3886c828ef4822c10163edc869ae78","1fcf5197e7ae012bb1b0d6808c77ba7199908151","aa0739fbfe81ebb095750ef8541f68fcbd4f6128513c28d9fbde07dc198b9863",3395870,945,"49172918151","16701153001","c9340bdf6495e9bed2025ac95abdc33fa7de6ab5","R40_ACTIVE_EVIDENCE_REPAIR_PASS"),
 (PREFIX+"-independent-49177393111-1","ac6ee99ac8fcdad344c4ec2bcce1794c07185fbf","707a211fa132c16d50525c11ef2caed0cfde868c","f35181090f9b62c65d16fd506311dedb6c6c3ea0c28d87c78af84b70ada14a1a",3404948,950,"49177393111","16702089298","31f2753b0fee63dbac1715fa7742a757a55c7933","R40_INDEPENDENT_EVIDENCE_PASS"))
def need(ok,why):
    if not ok:raise ValueError("R41-bind:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def git(*args):return subprocess.check_output(["git","-C",str(REPO),*args])
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def audit(path,pin,verify):
    folder,commit,tree,digest,size,count,run,artifact,head,status=pin
    need(path.stat().st_size==size and sha(path.read_bytes())==digest,"archive")
    need(git("rev-parse",commit+":"+D+folder).decode().strip()==tree,"tree")
    entries={}
    for e in git("ls-tree","-r","-z",tree).split(b"\0"):
        if not e:continue
        meta,n=e.split(b"\t",1);mode,typ,h=meta.decode().split()
        need(mode=="100644" and typ=="blob","git_entry");entries[n.decode()]=h
    fr=json.loads(git("show","315f9520d72560c416d26d0c231586eeb3f9dee9:"+D+folder+"-final-audit/receipt.json"))
    need(fr["status"]==status and fr["run_id"]==run and fr["artifact_id"]==artifact and fr["artifact_digest"]==digest and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["tested_head"]==head and all(x=="success" for x in fr["steps"].values()),"final_receipt")
    with zipfile.ZipFile(path) as z:
        names=z.namelist();need(len(names)==len(set(names))==count and set(names)==set(entries) and z.testzip() is None,"members")
        need(all(blob(z.read(n))==h for n,h in entries.items()),"git_bytes")
        receipt=json.loads(z.read("receipt.json"))
        need(set(receipt["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==h for n,h in receipt["files"].items()),"receipt_bytes")
        need(receipt["run_id"]==run and receipt["tested_head"]==head and receipt["runner"]==fr["runner"] and all(v=="success" for v in receipt["steps"].values()),"run_binding")
        check=verify.evaluate(z.read)
        ev=json.loads(z.read("r40-evidence.json"));res=json.loads(z.read("result.json"));obs=json.loads(z.read("actual-observation.json"))
        need(check["completion_status"]=="NO_CHANGE" and check["pass_count"]==3 and check["boot"]==ev["current_identity"]["boot"],"historical_observation")
        return ev,res["completion"]["observation"],obs,dict(run=run,artifact=artifact,tree=tree,zip_sha256=digest,members=count,runner=check["runner"],boot=check["boot"],numeric_oracle=True)
def write(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def main(z1,z2,out):
    c=load("runtime/kuuos_native_active_self_organization_context_v0_2.py",None,"r41_context")
    v=load("research/minimal_core/integration/r66_r17_r40_native_active_self_organization_independent.py","cb22e7bb754e0d891c70fccd463fa3e9bbe34de9","r41_r40_verifier")
    m=load("research/minimal_core/integration/r66_r17_r15_active_experiment_model.py","180d848f60aa26ac81f1ffda6cd7d06e597a856f","r41_model")
    a,b=[audit(z,p,v) for z,p in zip((z1,z2),PINS,strict=True)]
    need(a[0]["history"]==b[0]["history"] and a[3]["boot"]!=b[3]["boot"] and a[3]["runner"]!=b[3]["runner"],"runner_scope")
    hist=a[0]["history"];rows=hist+[a[1],b[1]]
    demand_rows=[y["candidate"]["digest"] for x in (a,b) for y in x[2]["pairs"].values()]
    sig=[{k:d["stats"][k] for k in ("calls","hits","original_calls","input_bytes","misses","rechecks")} for d in demand_rows]
    need(all(s==sig[0] for s in sig),"workload_signature")
    demand=dict(root=c.ROOT,signature=c.digest(sig[0]),peak_bytes=max(d["peak_bytes"] for d in demand_rows),peak_entries=max(d["peak_entries"] for d in demand_rows),cycle=1,origin="AUDITED_R40")
    old=c.journal(hist,1);first=c.journal(hist+[a[1]],2,old);p=c.plan(rows,2,m,demand,first)
    need(p["journal"]["rows"]==4 and p["journal"]["runner_clusters"]==4 and p["compact_runner_all_pass"]==[False,False] and p["global_action"]=="NO_CHANGE","observed_plan")
    compact=[x for x in p["contexts"] if x["profile"]=="COMPACT_TRIAL" and x["rho"]==.25]
    need(len(compact)==2 and compact[0]["runner_pass_counts"]==[2,1] and compact[1]["runner_pass_counts"]==[1,2] and abs(compact[0]["belief"][0]-compact[1]["belief"][0])<1e-12,"no_spurious_mode_effect")
    need(c.demand_gate(demand,demand,2)["action"]=="NO_CHANGE","unchanged")
    synth=dict(demand,signature="f"*64,peak_bytes=2*c.MIB+1,peak_entries=3,cycle=2,origin="SYNTHETIC_ONLY")
    reentry=c.demand_gate(demand,synth,3)
    need(reentry["action"]=="REQUEST_CONTEXT_OBSERVATION" and reentry["proposed_allocation"]["digest_mib"]==3 and reentry["synthetic_only"] is True and reentry["execution_permission"] is False,"reentry")
    hold=c.demand_gate(demand,dict(synth,peak_entries=33),3);need(hold["action"]=="HOLD_OUTSIDE_DOMAIN","cap")
    refusals={}
    for label,fn in (("duplicate",lambda:c.journal(rows+[a[1]],2)),("future",lambda:c.journal(rows,1)),("rewrite",lambda:c.journal([hist[1],hist[0]]+rows[2:],2,old)),("same_cycle_demand",lambda:c.demand_gate(demand,synth,2))):
        try:fn()
        except ValueError:refusals[label]=True
        else:need(False,label)
    write(out,dict(status="R41_CONTEXT_MEMORY_REPLAY_PASS",audits=[a[3],b[3]],plan=p,synthetic_reentry=reentry,synthetic_outside_domain=hold,refusals=refusals,new_worker_trials=0,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**c.FLAGS))
if __name__=="__main__":
    main(*(Path(x) for x in sys.argv[1:]))
