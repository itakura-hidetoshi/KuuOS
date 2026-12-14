"""R43: exact archive audit, sibling union, checkpoint restore and policy projection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
PREFIX="research/minimal_core/evidence/integration/central-core-native-r66-r17-r42-"
PINS=(
 ("context-execution-49181261237-1","bc86c40afc0d8878bb6bdbd2620809ef5cdcc027","dc99217e9c91317596c3a9b690e12f3b47683a64","f3b2e2942dd0d31d11d8945d0493126f0c373be5","60fdcfd0cf66610840363c2a60ba6b6ef22e30875e0effe6f0fdf97ba3cea0dc",1746338,503,49181261237,16704093638,"0287d2380fdde1dbffbb9ed471bce11b8ef3e6bf","R42_CONTEXT_EXECUTION_SANDBOX_FAILURE","OBSERVED_MAIN_GATE_FAILED"),
 ("r2-context-execution-49182646781-1","1ebc2f8153442b84fced8e5b7b8610ebfb78c8d3","9fd888f41fb079e2c6d1e4ac8118a2df313cd330","bf25d7e4cb1c887878069214f0fcdd22441dd165","c7da97a1be3e1522f7746737f2084d92a62f1ae9123eb6be4747bc5b757ae4c9",1754459,509,49182646781,16704274891,"9260e8d9114ff5eb5e13b4058e18ccbb068f58e6","R42_R2_CONTEXT_EXECUTION_SANDBOX_PASS","SANDBOX_PASS"),
 ("r2-context-execution-independent-49184573833-1","d0d0dac35120b7551fbb72d1614cd628f7c20ec5","9d87ec202959e88ea3f217b81d25b764cb8dc3f5","45872c66b34c259531347d5d10f08b1d7a0bf6ae","31a83737770f848237bdc68079f28c201e2538980bd14956827491a310d447ed",1766182,514,49184573833,16705792888,"d60d8f5126b7f743e800c3550c4599fc30d8b5e4","R42_R2_CONTEXT_EXECUTION_INDEPENDENT_PASS","INDEPENDENT_PASS"))
def need(ok,label):
    if not ok:raise ValueError("R43-bind:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source")
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def components():
    return (load("runtime/kuuos_native_active_self_organization_branch_memory_v0_4.py",None,"r43_core"),load("runtime/kuuos_native_active_self_organization_context_v0_2.py","0d1f97f441b7c9b7378a573d4d3f0530276b93d4","r43_r41"),load("runtime/kuuos_native_active_self_organization_context_execution_v0_3.py","547ae44fcb5b53a9e6cba2e039113b8b65b20cf7","r43_r42"),load("research/minimal_core/integration/r66_r17_r15_active_experiment_model.py","180d848f60aa26ac81f1ffda6cd7d06e597a856f","r43_model"))
def bind(z1,z2,z3,z4,z5,z6,z7,out):
    c,old,r42,m=components()
    q=load("research/minimal_core/integration/r66_r17_r42_context_execution.py","4f7d707b9b73043e383a50d75873dff5e63a93f4","r43_r42_integration")
    v=load("research/minimal_core/integration/r66_r17_r42_r2_context_execution_independent.py","e2d1576646c4972a83770fb987dbde023c3262cd","r43_oracle")
    q.audit(z1,z2,z3,z4,out)
    packet=read(out/"r42-input.json");bplan=r42.base_plan(packet,old,m)
    entries=[];summaries=[]
    for path,pin in zip((z5,z6,z7),PINS,strict=True):
        suffix,commit,tree,rb,h,size,count,run,artifact,head,status,state=pin
        folder=PREFIX+suffix;frp=REPO/(folder+"-final-audit/receipt.json");fr=read(frp);ok=state!="OBSERVED_MAIN_GATE_FAILED"
        need(path.stat().st_size==size and sha(path.read_bytes())==h and blob(frp.read_bytes())==rb,"archive")
        q.r40().r39().r37().final(REPO,path,commit,folder,tree,h,out/(str(run)+"-zip-audit.json"))
        need(fr["status"]==status and fr["tested_head"]==head and fr["run_id"]==str(run) and fr["artifact_id"]==str(artifact) and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["independent_runner_certified"] is (state=="INDEPENDENT_PASS"),"certificate")
        need(fr["steps"]==dict(FINALZIP="success",PERSIST="success" if ok else "failure",UPLOAD="success") and fr["observed_main"]=="d6ce707c07ccf580c707a6ee61e4d4de82386a1d","final_steps")
        jobs=read(out/(str(run)+"-run.json"))
        need(jobs["id"]==run and jobs["head_sha"]==head and jobs["status"]=="completed" and jobs["conclusion"]==("success" if ok else "failure"),"run_api")
        with zipfile.ZipFile(path) as z:
            names=z.namelist();rc=json.loads(z.read("receipt.json"))
            need(len(names)==len(set(names))==count and z.testzip() is None and set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in rc["files"].items()),"receipt_bytes")
            need(rc["tested_head"]==head and rc["run_id"]==str(run) and rc["runner"]==fr["runner"] and all(x=="success" for x in rc["steps"].values()),"worker_steps")
            if ok:need(rc["main_gate_matches"] is True and fr["main_gate_matches"] is True,"main_gate")
            else:need(rc["status"]=="R42_PREUPLOAD_FAILURE" and rc["observed_main"]!="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8","main_obstruction")
            x=v.evaluate(z.read,names);old_packet=json.loads(z.read("r42-input.json"));res=json.loads(z.read("result.json"))
            need(all(old_packet[k]==packet[k] for k in ("root","rows","demand","base_journal_head","base_plan_digest")) and x["history"]==packet["rows"] and x["raw_workers"]==4 and x["semantic_members"]==424 and x["runner"]==fr["runner"],"same_base")
            if state=="INDEPENDENT_PASS":
                ir=json.loads(z.read("independent-result.json"))
                need(ir["status"]=="R42_R2_INDEPENDENT_SCOPED_EXECUTION_PASS" and ir["fresh"]==x and ir["r1"]==summaries[0] and ir["sandbox"]==summaries[1],"independent_receipt")
            summaries.append(x);row=res["future_plan"]["scoped_row"];node=res["future_plan"]["journal_extension"]
            cert=dict(state=state,run_id=run,tested_head=head,zip_sha256=h,evidence_tree=tree,receipt_blob=rb,runner=x["runner"],boot=x["boot"],observation_sha256=x["observation_sha256"],branch_head=x["journal_head"],raw_semantics_reaudited=True,numeric_oracle_reaudited=True,ci_conclusion=jobs["conclusion"],main_gate_matches=ok)
            entries.append(dict(row=row,branch_node=node,certificate=cert))
    need([x["pass_count"] for x in summaries]==[1,2,2] and len({x["boot"] for x in summaries})==3,"contrast")
    need(packet["current_identity"]["boot"] not in {x["boot"] for x in summaries} and packet["current_identity"]["runner"] not in {x["runner"] for x in summaries},"fresh_replay")
    # The current runner identity is not a training observation.
    clean={k:packet[k] for k in ("root","rows","demand","base_journal_head","base_plan_digest")}
    put(out/"r43-input.json",dict(packet=clean,branches=entries,prior_summaries=summaries,original_base_contexts=bplan["contexts"]))
def replay(inp,out):
    c,old,r42,m=components();x=read(inp);packet=x["packet"];entries=x["branches"]
    zero=c.checkpoint(packet,[],4,old)
    one=c.checkpoint(packet,entries[:1],4,old,json.loads(c.raw(zero)))
    two=c.checkpoint(packet,entries[:2],4,old,json.loads(c.raw(one)))
    final=c.checkpoint(packet,entries,4,old,json.loads(c.raw(two)))
    need(final==c.checkpoint(packet,list(reversed(entries)),4,old) and final["unique_runner_clusters"]==7,"canonical_union")
    p=c.project(packet,final,old,r42,m)
    need(p["view_selection_agrees"] is True and p["selected"]["profile"]=="COMPACT_TRIAL" and p["selected"]["mode"]=="normal" and p["global_action"]=="NO_CHANGE","policy")
    need([v["admitted_R42_rows"] for v in p["views"]]==[3,2],"sensitivity_admission")
    for view in p["views"]:
        for a,b in zip(x["original_base_contexts"],view["contexts"],strict=True):
            if (a["profile"],a["mode"])!=("COMPACT_TRIAL","normal"):need(a==b,"unobserved_context")
    refusals={}
    bad=json.loads(c.raw(two));bad["union_head"]="0"*64
    bad_branch=json.loads(c.raw(entries[0]));bad_branch["branch_node"]["parent"]="0"*64
    wrong_cert=json.loads(c.raw(entries[0]));wrong_cert["certificate"]["state"]="SANDBOX_PASS"
    for label,f in (("duplicate",lambda:c.checkpoint(packet,entries+[entries[0]],4,old)),("future",lambda:c.checkpoint(packet,entries,3,old)),("bad_restore",lambda:c.checkpoint(packet,entries,4,old,bad)),("dropped_prefix",lambda:c.checkpoint(packet,entries[1:],4,old,two)),("wrong_branch",lambda:c.checkpoint(packet,[bad_branch],4,old)),("false_certificate",lambda:c.checkpoint(packet,[wrong_cert],4,old))):
        try:f()
        except ValueError:refusals[label]=True
        else:need(False,label)
    put(out,dict(status="R43_BRANCH_MEMORY_REPLAY_PASS",checkpoint=final,restore_heads=[zero["union_head"],one["union_head"],two["union_head"],final["union_head"]],policy=p,refusals=refusals,archived_failed_observation_retained=True,new_worker_trials=0,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**c.FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="replay":replay(*(Path(x).resolve() for x in a))
    else:raise ValueError("command")
