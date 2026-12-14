"""R43 independent sibling-union and scoped policy oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Separate replay from fresh worker execution and statistical calibration.
"""
import hashlib,importlib.util,itertools,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
BASE="dce47eaa8f6389be2f55f031c185887887db6ec2f5bf2602b7494292893f8db4"
UNION="05fd2130f8ab05768b5448e0f1d7d47d89d000cc09b689167580badd3284e0b2"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
OLD_RUNNER="GitHub Actions 1000449571"
OLD_HEAD="9bb020c433d56a95cfe964921a065578c8b69ef2"
PINS=((1746338,503,"60fdcfd0cf66610840363c2a60ba6b6ef22e30875e0effe6f0fdf97ba3cea0dc",49181261237,"0287d2380fdde1dbffbb9ed471bce11b8ef3e6bf","dc99217e9c91317596c3a9b690e12f3b47683a64","f3b2e2942dd0d31d11d8945d0493126f0c373be5","OBSERVED_MAIN_GATE_FAILED","R42_PREUPLOAD_FAILURE"),(1754459,509,"c7da97a1be3e1522f7746737f2084d92a62f1ae9123eb6be4747bc5b757ae4c9",49182646781,"9260e8d9114ff5eb5e13b4058e18ccbb068f58e6","9fd888f41fb079e2c6d1e4ac8118a2df313cd330","bf25d7e4cb1c887878069214f0fcdd22441dd165","SANDBOX_PASS","R42_R2_PREUPLOAD_PASS"),(1766182,514,"31a83737770f848237bdc68079f28c201e2538980bd14956827491a310d447ed",49184573833,"d60d8f5126b7f743e800c3550c4599fc30d8b5e4","9d87ec202959e88ea3f217b81d25b764cb8dc3f5","45872c66b34c259531347d5d10f08b1d7a0bf6ae","INDEPENDENT_PASS","R42_R2_INDEPENDENT_PREUPLOAD_PASS"))
def need(ok,label):
    if not ok:raise ValueError("R43-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def archive(path,size,count,h):
    need(path.stat().st_size==size and sha(path.read_bytes())==h,"zip_digest")
    z=zipfile.ZipFile(path);names=z.namelist()
    need(len(names)==len(set(names))==count and z.testzip() is None,"zip_domain")
    rec=json.loads(z.read("receipt.json"))
    need(set(rec["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==v for n,v in rec["files"].items()),"receipt_hashes")
    return z
def load_oracle():
    p=HERE.with_name("r66_r17_r42_r2_context_execution_independent.py")
    need(blob(p.read_bytes())=="e2d1576646c4972a83770fb987dbde023c3262cd","oracle_pin")
    s=importlib.util.spec_from_file_location("r43_independent_scoped_oracle",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def derive_base(rows):
    need(len(rows)==len({r["boot"] for r in rows})==len({r["evidence_sha256"] for r in rows})==4,"base_unique")
    nodes=[];prev="0"*64;last=-1
    for r in rows:
        need(r["semantic_exact"] is True and r["resource_checks_passed"] is True and r["cycle"]<r["eligible_from"] and last<=r["eligible_from"]<=2,"base_scope")
        last=r["eligible_from"];n=dict(parent=prev,row_digest=dig(r),eligible_from=last);prev=dig(n);nodes.append(dict(n,head=prev))
    need(prev==BASE,"base_head")
    return dict(cycle=2,chain=nodes,head=prev,rows=4,runner_clusters=4)
def derive_union(rows,entries):
    seen_boot={r["boot"] for r in rows};seen_hash={r["evidence_sha256"] for r in rows};seen_run=set();seen_head=set()
    nodes=[];prev=BASE
    for b in sorted(entries,key=lambda e:e["certificate"]["run_id"]):
        row=b["row"];cert=b["certificate"];bn=b["branch_node"]
        need(row["boot"] not in seen_boot and row["evidence_sha256"] not in seen_hash and cert["run_id"] not in seen_run and bn["head"] not in seen_head,"duplicates")
        seen_boot.add(row["boot"]);seen_hash.add(row["evidence_sha256"]);seen_run.add(cert["run_id"]);seen_head.add(bn["head"])
        need(row["cycle"]==3 and row["eligible_from"]==4 and row["full_coverage"] is False and row["profile"]=="COMPACT_TRIAL" and row["mode"]=="normal","scope")
        node=dict(parent=BASE,row_digest=dig(row),eligible_from=4,scope="MODE_ONLY")
        need(bn==dict(node,head=dig(node)) and cert["branch_head"]==bn["head"] and cert["observation_sha256"]==row["evidence_sha256"],"branch")
        node=dict(previous_union_head=prev,original_branch_parent=BASE,original_branch_head=bn["head"],entry_digest=dig(b),run_id=cert["run_id"],admission="MODEL_EVIDENCE_ONLY",certificate_state=cert["state"])
        prev=dig(node);nodes.append(dict(node,head=prev))
    return nodes,prev,len(seen_boot)
def run(z1,z2,z3,z4,out):
    oracle=load_oracle()
    with archive(z4,49851,29,"c39c912eaaecb845a34c46caedd40a6f30e59ed752d1970a518d175046aae737") as z:
        rec=json.loads(z.read("receipt.json"))
        need(rec["status"]=="R43_PREUPLOAD_PASS" and rec["run_id"]=="49186826475" and rec["tested_head"]==OLD_HEAD and rec["runner"]==OLD_RUNNER and rec["observed_main"]==MAIN and rec["steps"]==dict(BIND="success",REPLAY="success"),"sandbox_receipt")
        need(blob(z.read("receipt.json"))=="207a8aea8c2d5b1bda3e5b70c3e7d3fe477c170b","receipt_pin")
        need(z.read("r43-input.json")== (out/"r43-input.json").read_bytes(),"input_byte_identity")
        b=z.read("normal.json")
        need(b==z.read("optimized.json")== (out/"normal.json").read_bytes()==(out/"optimized.json").read_bytes(),"four_results_equal")
    x=json.loads(b);inp=read(out/"r43-input.json");packet=inp["packet"];rows=packet["rows"];cp=x["checkpoint"];policy=x["policy"]
    need(x["status"]=="R43_BRANCH_MEMORY_REPLAY_PASS" and x["new_worker_trials"]==0 and x["archived_failed_observation_retained"] is True and cp["sequential_native_cycles_executed"] is False,"replay_scope")
    entries=[];summaries=[]
    for path,pin in zip((z1,z2,z3),PINS,strict=True):
        size,count,h,run_id,head,tree,receipt_blob,state,status=pin
        with archive(path,size,count,h) as z:
            receipt=json.loads(z.read("receipt.json"))
            need(receipt["status"]==status and receipt["run_id"]==str(run_id) and receipt["tested_head"]==head and receipt["observed_main"]==MAIN and all(v=="success" for v in receipt["steps"].values()),"R42_receipt")
            v=oracle.evaluate(z.read,z.namelist());res=json.loads(z.read("result.json"));p=json.loads(z.read("r42-input.json"))
            need(all(p[k]==packet[k] for k in packet) and v["history"]==rows and v["runner"]==receipt["runner"],"base_binding")
            row=res["future_plan"]["scoped_row"];bn=res["future_plan"]["journal_extension"];ok=state!="OBSERVED_MAIN_GATE_FAILED"
            if ok:need(receipt["main_gate_matches"] is True,"main_pass")
            else:need(receipt["observed_main"]!="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8","main_failure")
            cert=dict(state=state,run_id=run_id,tested_head=head,zip_sha256=h,evidence_tree=tree,receipt_blob=receipt_blob,runner=v["runner"],boot=v["boot"],observation_sha256=v["observation_sha256"],branch_head=v["journal_head"],raw_semantics_reaudited=True,numeric_oracle_reaudited=True,ci_conclusion="success" if ok else "failure",main_gate_matches=ok)
            entries.append(dict(row=row,branch_node=bn,certificate=cert));summaries.append(v)
    need(entries==inp["branches"]==cp["branches"] and summaries==inp["prior_summaries"],"independent_branch_extraction")
    need([s["pass_count"] for s in summaries]==[1,2,2],"counterevidence")
    base=derive_base(rows);nodes,head,unique=derive_union(rows,entries)
    need(head==UNION and unique==7 and cp["cycle"]==4 and cp["base_journal"]==base and cp["base_packet_digest"]==dig(packet) and cp["nodes"]==nodes and cp["union_head"]==head and cp["unique_runner_clusters"]==unique and cp["sibling_observations"]==3,"checkpoint")
    need(x["restore_heads"]==[BASE]+[n["head"] for n in nodes],"restore_heads")
    for n in range(4):
        a,h,k=derive_union(rows,entries[:n]);need(a==nodes[:n] and h==x["restore_heads"][n] and k==4+n,"restore_prefix")
    for perm in itertools.permutations(entries):need(derive_union(rows,perm)==(nodes,head,unique),"union_permutation")
    try:derive_union(rows,entries+[entries[0]])
    except ValueError:pass
    else:need(False,"duplicate")
    need(x["refusals"]==dict(bad_restore=True,dropped_prefix=True,duplicate=True,false_certificate=True,future=True,wrong_branch=True),"refusals")
    need(policy["status"]=="R43_BRANCH_MEMORY_PROJECTED" and policy["cycle"]==4 and policy["union_head"]==head and policy["view_selection_agrees"] is True and policy["global_action"]=="NO_CHANGE" and policy["global_performance_gate_observed"] is False and policy["model_calibrated"] is False and policy["conditional_runner_independence_assumed_not_certified"] is True,"policy")
    views=policy["views"];need(len(views)==2,"views")
    projections=[]
    for v,(label,allobs) in zip(views,(("ALL_AUDITED_OBSERVATIONS",True),("R42_FINAL_PASS_ONLY",False)),strict=True):
        local=rows+[b["row"] for b in entries if allobs or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        need(v["view"]==label and v["base_rows"]==4 and v["admitted_R42_rows"]==len(local)-4,"admission")
        selected=oracle.choices(v,local)
        need(selected["action"]=="REQUEST_MODE_DIAGNOSTIC" and selected["profile"]=="COMPACT_TRIAL" and selected["mode"]=="normal","choice")
        for a,b in zip(inp["original_base_contexts"],v["contexts"],strict=True):
            need((a["profile"],a["mode"],a["rho"])==(b["profile"],b["mode"],b["rho"]),"context_order")
            if (a["profile"],a["mode"])!=("COMPACT_TRIAL","normal"):need(a==b,"unobserved_context")
        projections.append(dict(view=label,selected=selected,admitted_R42_rows=len(local)-4,contexts_checked=12))
    need(policy["selected"]==views[0]["selected"],"selection_binding")
    for a in (x,cp,policy,*views):oracle.flags(a)
    runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(runner!=OLD_RUNNER and runner not in {v["runner"] for v in summaries} and bool(boot) and boot not in {r["boot"] for r in rows}|{v["boot"] for v in summaries},"distinct_runner")
    jobs=read(out/"sandbox-jobs.json")["jobs"]
    need(any(j["id"]==151312364497 and j["runner_id"]==1000449571 and j["runner_name"]==OLD_RUNNER and j["conclusion"]=="success" for j in jobs),"sandbox_runner_api")
    result=dict(status="R43_INDEPENDENT_BRANCH_MEMORY_PASS",union_head=head,unique_runner_clusters=unique,sibling_observations=3,semantic_members_reaudited=1272,contexts_checked=24,unchanged_contexts=18,restore_prefixes_checked=4,permutations_checked=6,projections=projections,original_failure_retained=True,old_new_normal_optimized_byte_identical=True,sandbox_runner=OLD_RUNNER,sandbox_boot="NO_DATA",current_runner=runner,current_boot=boot,runner_name_distinct=True,sandbox_boot_comparison="NO_DATA",global_action="NO_CHANGE",new_worker_trials=0,sequential_native_cycles_executed=False,model_calibrated=False,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",performance_certified=False,authority=False,adoption=False,production_activation=False)
    with (out/"independent-result.json").open("x") as f:json.dump(result,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
if __name__=="__main__":run(*(Path(x) for x in sys.argv[1:]))
