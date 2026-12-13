"""R41 independent rational-odds and direct information oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Replay only: no new Native worker, calibration, or authority claim.
"""
import hashlib,json,math,os,sys,zipfile
from fractions import Fraction as F
from pathlib import Path
OLD_RUNNER="GitHub Actions 1000449540"
OLD_RUN="49179359968"
OLD_HEAD="9865eebe8c15ded44ac7ec3d090d5c2db5feea1b"
PINS=((3395870,945,"aa0739fbfe81ebb095750ef8541f68fcbd4f6128513c28d9fbde07dc198b9863"),(3404948,950,"f35181090f9b62c65d16fd506311dedb6c6c3ea0c28d87c78af84b70ada14a1a"),(17328,10,"cc9e31c0462a9d75ed7e192226465f5361089d8eb401385957d6ee90702bc008"))
FALSE=("authority","execution_permission","production_activation","adoption","performance_certified","native_whole_cycle_executed","active_now")
def need(ok,label):
    if not ok:raise ValueError("R41-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def j(z,n):return json.loads(z.read(n))
def near(a,b):
    need(math.isfinite(a) and math.isfinite(b) and abs(a-b)<=1e-12,"numeric_difference")
def flags(x):
    need(all(x[k] is False for k in FALSE) and x["future_only"] is True,"authority_boundary")
def archive(path,pin):
    size,n,h=pin
    need(path.stat().st_size==size and sha(path.read_bytes())==h,"zip_digest")
    z=zipfile.ZipFile(path);names=z.namelist()
    need(len(names)==len(set(names))==n and z.testzip() is None,"zip_members")
    rec=j(z,"receipt.json")
    need(set(rec["files"])==set(names)-{"receipt.json"} and all(sha(z.read(k))==v for k,v in rec["files"].items()),"receipt_hashes")
    return z
def likelihood(p,rho,k):
    if k==0:return (1-p)*(1-p+rho*p)
    if k==2:return p*(p+rho*(1-p))
    need(k==1,"count")
    return 2*(1-rho)*p*(1-p)
def H(t):
    return -sum(x*math.log(x) for x in (t,1-t) if x)
def check(z1,z2,z3,out):
    with archive(z1,PINS[0]) as a,archive(z2,PINS[1]) as b,archive(z3,PINS[2]) as c:
        receipt=j(c,"receipt.json")
        need(receipt["tested_head"]==OLD_HEAD and receipt["run_id"]==OLD_RUN and receipt["runner"]==OLD_RUNNER and receipt["status"]=="R41_PREUPLOAD_PASS","sandbox_binding")
        expected=c.read("normal.json")
        need(expected==c.read("optimized.json")== (out/"normal.json").read_bytes()==(out/"optimized.json").read_bytes(),"four_result_byte_identity")
        x=json.loads(expected);p=x["plan"]
        flags(x);flags(p)
        need(x["status"]=="R41_CONTEXT_MEMORY_REPLAY_PASS" and x["new_worker_trials"]==0 and x["full_native_cycle"]==x["full_resident_accounting"]=="NO_DATA" and p["model_calibrated"] is False,"scope")
        ea,eb=[j(z,"r40-evidence.json") for z in (a,b)]
        need(ea["history"]==eb["history"],"shared_history")
        rows=ea["history"]+[j(z,"result.json")["completion"]["observation"] for z in (a,b)]
        need(len(rows)==len({v["boot"] for v in rows})==len({v["evidence_sha256"] for v in rows})==4,"clusters")
        prev="0"*64;chain=[];last=-1
        for row in rows:
            need(row["semantic_exact"] is True and row["resource_checks_passed"] is True and last<=row["eligible_from"]<=2 and row["cycle"]<row["eligible_from"],"row")
            need(set(row["pairs"])=={m+"-"+str(i) for m in ("normal","optimized") for i in (1,2)},"pairs")
            for y in row["pairs"].values():
                u,v=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
                need(type(u) is int and type(v) is int and 0<u<=180000000 and 0<v<=180000000 and y["pass_margin"] is (100*v<=95*u),"margin")
            last=row["eligible_from"];key=dict(parent=prev,row_digest=dig(row),eligible_from=last);prev=dig(key);chain.append(dict(key,head=prev))
        need(p["journal"]==dict(cycle=2,chain=chain,head=prev,rows=4,runner_clusters=4),"journal")
        ds=[v["candidate"]["digest"] for z in (a,b) for v in j(z,"actual-observation.json")["pairs"].values()]
        sig=[{k:d["stats"][k] for k in ("calls","hits","original_calls","input_bytes","misses","rechecks")} for d in ds]
        need(len(ds)==8 and all(t==sig[0] for t in sig),"demand_signature")
        peak=max(d["peak_bytes"] for d in ds);entries=max(d["peak_entries"] for d in ds)
        need(p["demand"]==dict(cycle=1,origin="AUDITED_R40",peak_bytes=peak,peak_entries=entries,root="78697db8eae1471c7291e5d3c8d204175c529a73",signature=dig(sig[0])),"demand")
        seen=set();oracle=[]
        for v in p["contexts"]:
            flags(v)
            profile,mode,rho=v["profile"],v["mode"],F(str(v["rho"]))
            key=(profile,mode,rho)
            need(key not in seen and profile in ("R39_WIDE","COMPACT_TRIAL") and mode in ("normal","optimized") and rho in (F(0),F(1,4),F(1,2)),"context_key")
            seen.add(key);subset=[row for row in rows if row["profile"]==profile];odds=F(1);counts=[];costs=[]
            need(len(subset)==2,"cluster_count")
            for row in subset:
                pair=[row["pairs"][mode+"-"+str(i)] for i in (1,2)]
                k=sum(100*y["candidate_cpu_usec"]<=95*y["baseline_cpu_usec"] for y in pair)
                counts.append(k);costs.append(sum(y["candidate_cpu_usec"]+y["baseline_cpu_usec"] for y in pair))
                odds*=likelihood(F(4,5),rho,k)/likelihood(F(1,5),rho,k)
            q=float(odds/(1+odds));p1=float(likelihood(F(4,5),rho,2));p0=float(likelihood(F(1,5),rho,2))
            s=q*p1+(1-q)*p0;ambiguity=q*H(p1)+(1-q)*H(p0);mi=H(s)-ambiguity
            ce=-s*math.log(.65)-(1-s)*math.log(.10);risk=ce-H(s);g=ce-mi
            m,n=(4,32) if profile=="R39_WIDE" else ((peak+1048575)//1048576,entries)
            al=dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n)
            cost=round(sum(costs)/len(costs));penalty=.05*cost/720000000+.05*(m/64+n/512)
            scores=dict(NO_CHANGE=-math.log(.25),REQUEST_MODE_DIAGNOSTIC=g+penalty)
            choice=min(scores,key=lambda k:(scores[k],k))
            need(v["runner_pass_counts"]==counts and v["allocation"]==al and v["predicted_cpu_usec"]==cost and v["model_calibrated"] is False and v["selected"]==choice=="REQUEST_MODE_DIAGNOSTIC","context")
            near(v["belief"][0],q);near(v["belief"][1],1-q);near(v["pass_two_prediction"],s);near(v["cost_penalty"],penalty)
            for k,w in scores.items():near(v["scores"][k],w)
            mt=v["metrics"]
            for k,w in dict(ambiguity_nats=ambiguity,outcome_risk_nats=risk,expected_information_gain_nats=mi,mutual_information_nats=mi,entropy_difference_nats=mi,preference_cross_entropy_nats=ce,efe_risk_plus_ambiguity_nats=risk+ambiguity,efe_cross_entropy_minus_information_nats=g,posterior_entropy_nats=H(q),expected_posterior_entropy_nats=H(q)-mi).items():near(mt[k],w)
            need(mt["identities_verified"] is True and mt["information_gain_subtracted_twice"] is False,"information_identity")
            oracle.append(dict(profile=profile,mode=mode,rho=float(rho),counts=counts,belief=[q,1-q],scores=scores,selection=choice))
        need(len(seen)==12,"coverage")
        allpass=[all(v["pass_margin"] for v in row["pairs"].values()) for row in rows if row["profile"]=="COMPACT_TRIAL"]
        need(allpass==p["compact_runner_all_pass"]==[False,False] and p["global_performance_gate_observed"] is False and p["global_action"]=="NO_CHANGE" and p["local_requests_are_diagnostic_only"] is True,"global_hold")
        for k in ("synthetic_reentry","synthetic_outside_domain"):flags(x[k]);need(x[k]["synthetic_only"] is True,"synthetic_scope")
        need(x["synthetic_reentry"]["action"]=="REQUEST_CONTEXT_OBSERVATION" and x["synthetic_reentry"]["proposed_allocation"]==dict(digest_mib=3,digest_entries=3,shared_mib=33,shared_entries=381) and x["synthetic_outside_domain"]["action"]=="HOLD_OUTSIDE_DOMAIN" and x["synthetic_outside_domain"]["proposed_allocation"] is None,"reentry")
        need(x["refusals"]==dict(duplicate=True,future=True,rewrite=True,same_cycle_demand=True),"refusals")
        runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
        need(bool(boot) and boot not in {r["boot"] for r in rows} and runner!=OLD_RUNNER and runner not in {ea["current_identity"]["runner"],eb["current_identity"]["runner"]},"runner")
        jobs=json.loads((out/"sandbox-jobs.json").read_bytes())["jobs"]
        need(any(y["id"]==151288291639 and y["runner_id"]==1000449540 and y["runner_name"]==OLD_RUNNER and y["conclusion"]=="success" for y in jobs),"sandbox_runner_api")
        # R41 Sandbox did not record its boot; do not infer boot inequality.
        result=dict(status="R41_INDEPENDENT_REPLAY_PASS",sandbox_runner=OLD_RUNNER,sandbox_boot="NO_DATA",current_runner=runner,current_boot=boot,runner_name_distinct=True,boot_distinct_from_R40_history=True,sandbox_boot_comparison="NO_DATA",context_oracles=oracle,contexts_checked=12,journal_head=prev,old_new_normal_optimized_byte_identical=True,global_action="NO_CHANGE",synthetic_reentry_only=True,new_worker_trials=0,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",performance_certified=False,authority=False,adoption=False,production_activation=False)
        with (out/"independent-result.json").open("x") as f:json.dump(result,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
if __name__=="__main__":check(*(Path(x) for x in sys.argv[1:]))
