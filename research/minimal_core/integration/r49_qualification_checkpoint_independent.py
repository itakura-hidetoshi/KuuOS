"""R49 R2 independent pair checkpoint reconstruction and negative tests.
No live qualification, no external execution authority, no provider rollback claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r49-r2-48754020285-1"
PIN="5a19b185c21caa7f8589b24599bddaf9b8b1d7c0"
TESTED="76c735e5d69e6faa17947a6e3ab669b4e0c01764"
BOOT="118916dc-0927-4033-a6c4-5ee54d07828e"
RUNNER="GitHub Actions 1000448241"
ZIP="5550eb0d959faa38afd8c625bad59180f9d04e79043e7ba7d7cccaa77da56fc9"
STAGES=((1,1),(2,3),(2,4),(4,5),(4,6),(9,10))
REFUSALS=["HOLD:r49_checkpoint_tip","HOLD:r49_prefix:qualification","HOLD:r49_checkpoint_tip","HOLD:r49_uncheckpointed_suffix","HOLD:r49_prefix:qualification","HOLD:r49_prefix:qualification","HOLD:r49_prefix:reservation","HOLD:r49_prefix:reservation","HOLD:r49_prefix:qualification","HOLD:r49_checkpoint_tip","HOLD:r49_checkpoint_torn_or_domain"]
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def modules(repo):
    return tuple(mod(repo,n) for n in ("r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join","r47_scoped_condition_gate","r48_persistent_qualification","r49_qualification_checkpoint_store"))
def flags(g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in k.flags(g,q).items()),"non_authority")
    need(x["authority"] is False and x["execution_permission"] is False and x["current_native_execution_eligibility"]=="HOLD" and x["host_wide_rollback_protection"] is False,"explicit_scope")
def desc(b):return dict(bytes=len(b),sha256=h(b))
def chain(data,schema):
    need(data and data.endswith(b"\n"),"record_boundary")
    out=[];prev="0"*64
    for n,line in enumerate(data.splitlines(keepends=True)):
        e=json.loads(line);body=dict(schema=schema,seq=n,prev=prev,payload=e["payload"])
        need(type(e["seq"]) is int and raw(e)==line==raw(dict(**body,sha256=pin(body))),"independent_chain")
        out.append(e);prev=e["sha256"]
    return out
def pair(b,z,i):
    n,m=STAGES[i];return b"".join(b.splitlines(keepends=True)[:n]),b"".join(z.splitlines(keepends=True)[:m])
def expected_snapshot(old,g,ident,b,z):
    rs=chain(b,"r41-reservation-journal-v1");qs=chain(z,"r48-diagnostic-qualification-journal-v1")
    a=rs[0]["payload"]["anchor"];scope=old.domain(rs[0]["payload"]["sample"])
    need(qs[0]["payload"]==dict(kind="genesis",reservation_root=rs[0]["sha256"]),"roots")
    origins={e["payload"]["result"]["id"]:e for e in rs[1:] if e["payload"]["op"]["kind"]=="reserve"}
    tips={e["sha256"]:i for i,e in enumerate(rs)}
    entries={};prev_seq=0
    for e in qs[1:]:
        v=e["payload"];op=v["op"];i=op["id"];result=v["result"]
        need(result["authority"] is False and result["execution_permission"] is False and result["qualification"]=="HOLD" and v["reservation_tip"] in tips and tips[v["reservation_tip"]]>=prev_seq,"qualification_binding")
        prev_seq=tips[v["reservation_tip"]]
        if op["kind"]=="issue":
            need(i not in entries and i in origins,"unique_issue")
            win=old.window(g,scope,a,origins[i],op["window_ns"])["sha256"]
        else:
            need(i in entries and entries[i]["status"]=="OPEN_DIAGNOSTIC","absorbing_terminal")
            win=entries[i]["window_sha256"]
        need(result["reservation_id"]==i and result["window_sha256"]==win and result["reservation_tip"]==v["reservation_tip"],"entry_binding")
        entries[i]=dict(window_sha256=win,status=result["persistent_status"],reason=result["reason"])
    return dict(store_id=ident,reservation_root=rs[0]["sha256"],qualification_root=qs[0]["sha256"],
        reservation_tip=rs[-1]["sha256"],qualification_tip=qs[-1]["sha256"],reservation=desc(b),qualification=desc(z),
        reservation_records=len(rs),qualification_records=len(qs),entries=entries)
def audit(repo,d):
    r,p,j,g,q,k=modules(repo);old=mod(repo,"r48_persistent_qualification_independent");fresh=old.audit(repo,d)
    v=read(d/"r49-result.json");flags(g,q,k,v)
    need(v["status"]=="R49_R2_QUALIFICATION_PAIR_CHECKPOINT_SANDBOX_PASS" and v["r1_failure_rederived"] is True and v["r1_failure_members"]==22 and v["parent_members_rehashed"]==25 and v["independent_runner_certified"] is False,"summary")
    prior=read(d/"r49-r1-obstruction.json");need(prior["members"]==22 and prior["exact_git_bytes"] is True and prior["prior_run_remains_failed"] is True and prior["reconstructed_first_failures"]==2 and prior["core_store_unchanged"] is True,"r1_obstruction")
    for x in prior["reports"]:need(x["first_failing_checkpoint"]==4 and x["separate_reservation_first_checkpoint"]==5 and x["actual_rederived"]=="HOLD:r49_prefix:qualification" and x["separate_reservation_refusal"]=="HOLD:r49_prefix:reservation" and x["private_r1_checkpoint_exact_bytes_available"] is False,"r1_refusal")
    stats={}
    for mode in ("normal","optimized"):
        x=d/("r49-"+mode);f=d/("r48-"+mode);v0=read(x/"result.json");flags(g,q,k,v0)
        b=(f/"reservation.jsonl").read_bytes();z=(f/"qualification.jsonl").read_bytes();cp=(x/"checkpoint.jsonl").read_bytes()
        events=chain(cp,"r49-qualification-pair-checkpoint-v1");ident=v0["store_id"]
        need(len(events)==6 and h(cp)==v0["checkpoint_sha256"] and len(v0["transitions"])==6,"checkpoint_domain")
        previous=None
        for n,e in enumerate(events):
            bb,zz=pair(b,z,n);expected=expected_snapshot(old,g,ident,bb,zz)
            need(raw(expected)==raw(e["payload"]),"independent_checkpoint:"+str(n))
            s=dict(tip=e["sha256"],next_seq=n+1,latest=expected,history=events[:n+1])
            need(raw(s)==raw(v0["transitions"][n]),"checkpoint_state")
            if previous is not None:
                for f0 in ("reservation","qualification"):
                    data=bb if f0=="reservation" else zz
                    need(desc(data[:previous[f0]["bytes"]])==previous[f0] and expected[f0+"_records"]>=previous[f0+"_records"],"byte_prefix")
                for i,en in previous["entries"].items():
                    need(i in expected["entries"] and expected["entries"][i]["window_sha256"]==en["window_sha256"],"entry_monotone")
                    if en["status"]=="TERMINAL":need(expected["entries"][i]==en,"terminal_monotone")
            previous=expected
        need(raw(s)==raw(v0["latest"]) and raw(previous)==raw(v0["verified"]["snapshot"]) and v0["verified"]["checkpoint_tip"]==events[-1]["sha256"] and v0["verified"]["qualification"]=="HOLD","final_binding")
        flags(g,q,k,v0["verified"])
        need(sorted(e["reason"] for e in previous["entries"].values())==["EXHAUSTED","EXPIRED","EXPLICIT_REVOCATION","RESERVATION_CLOSED"],"terminal_domain")
        need(v0["refusals"]==REFUSALS and v0["actual_service_sigkill"]==2 and v0["actual_uid_denials"]==4 and v0["root_uid"]==0 and v0["unprivileged_uid"]>0 and len(set(v0["separate_service_pids"]))>=2 and v0["root_joint_rollback_counterexample"] is True and v0["retained_external_floor_refuses_rollback"] is True,"case_domain")
        need((x/"root-rollback.jsonl").read_bytes()==b"".join(raw(e) for e in events[:4]) and (x/"torn.jsonl").read_bytes()==cp[:-1],"retained_rollback_bytes")
        m=read(d/("r49-combined-"+mode+".json"));need(0<m["cpu_usec"]<=180000000 and 0<m["elapsed_ns"]<=240000000000 and m["measurement"]=="supervisor_plus_waited_children_rusage","budget")
        stats[mode]=dict(checkpoint_records=6,refusals=11,actual_uid_denials=4,actual_service_sigkill=2,combined_cpu_usec=m["cpu_usec"],combined_elapsed_ns=m["elapsed_ns"],fresh_r48_cpu_usec=fresh["modes"][mode]["cpu_usec"])
    need(stats==v["mode_stats"],"summary_stats")
    return dict(boot=fresh["boot"],modes=stats)
def parent(repo,archive,out):
    r,p,j,g,q,k=modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);flags(g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="a2f9d9217089069bce755bbfa3d13b70ddf5e3b2","receipt_pin")
    need(v["status"]=="R49_R2_QUALIFICATION_PAIR_CHECKPOINT_SANDBOX_PASS" and v["run_id"]=="48754020285" and v["tested_head"]==TESTED and v["runner"]==RUNNER and len(v["files"])==35,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==35 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r49-independent-parent-audit.json",dict(members=35,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**a,**k.flags(g,q)))
def extra(repo,d):
    r,p,j,g,q,k=modules(repo);cases=[];limits=[]
    for mode in ("normal","optimized"):
        x=d/("r49-"+mode);f=d/("r48-"+mode);v=read(x/"result.json");ident=v["store_id"]
        b=(f/"reservation.jsonl").read_bytes();z=(f/"qualification.jsonl").read_bytes();cp=(x/"checkpoint.jsonl").read_bytes()
        es=chain(cp,"r49-qualification-pair-checkpoint-v1");tip=es[-1]["sha256"]
        def refused(name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def audit0(data=cp,bb=b,zz=z,expected=tip,store_id=ident):
            return k.audit(r,p,j,g,q,store_id,data,bb,zz,expected)
        refused("missing_external_floor",lambda:audit0(expected=None),"HOLD:r49_checkpoint_tip")
        refused("stale_external_floor",lambda:audit0(expected=es[3]["sha256"]),"HOLD:r49_checkpoint_tip")
        refused("foreign_store",lambda:audit0(store_id="0"*64),"HOLD:r49_checkpoint_payload")
        b3,z3=pair(b,z,3);b4,z4=pair(b,z,4)
        refused("qualification_only_rollback",lambda:audit0(zz=z3),"HOLD:r49_prefix:qualification")
        refused("reservation_only_rollback",lambda:audit0(bb=b4),"HOLD:r49_prefix:reservation")
        refused("coordinated_local_rollback",lambda:audit0(bb=b3,zz=z3),"HOLD:r49_prefix:qualification")
        refused("same_length_reservation_tamper",lambda:audit0(bb=b[:-2]+b"X\n"),"HOLD:r49_prefix:reservation")
        refused("same_length_qualification_tamper",lambda:audit0(zz=z[:-2]+b"X\n"),"HOLD:r49_prefix:qualification")
        refused("actual_torn_checkpoint",lambda:audit0(data=(x/"torn.jsonl").read_bytes()),"HOLD:r49_checkpoint_torn_or_domain")
        rolled=(x/"root-rollback.jsonl").read_bytes()
        refused("root_rollback_retained_floor",lambda:audit0(data=rolled,bb=b3,zz=z3),"HOLD:r49_checkpoint_tip")
        st,snap=audit0(data=rolled,bb=b3,zz=z3,expected=es[3]["sha256"])
        need(st["next_seq"]==4 and any(y["status"]=="OPEN_DIAGNOSTIC" for y in snap["entries"].values()),"root_rollback_limit")
        limits.append(dict(mode=mode,root_checkpoint_and_both_logs_rollback_accepted_with_rolled_floor=True,historical_only=True,authority=False,execution_permission=False))
        # Rehash a forged checkpoint, even allowing the caller to propose its
        # new tip. Semantic invariants and exact underlying bytes still bind.
        pref=b"".join(raw(e) for e in es[:-1])
        def forged(name,change,why):
            payload=copy.deepcopy(es[-1]["payload"]);change(payload)
            e=k.event(5,es[4]["sha256"],payload)
            refused(name,lambda:audit0(data=pref+raw(e),expected=e["sha256"]),why)
        i=next(i for i,y in es[4]["payload"]["entries"].items() if y["reason"]=="EXPLICIT_REVOCATION")
        j0=next(i for i,y in es[5]["payload"]["entries"].items() if y["reason"]=="EXHAUSTED")
        forged("rehash_terminal_reopen",lambda v:v["entries"][i].update(status="OPEN_DIAGNOSTIC",reason=None),"HOLD:r49_terminal_regression")
        forged("rehash_delete_terminal",lambda v:v["entries"].pop(i),"HOLD:r49_entry_regression")
        forged("rehash_change_window",lambda v:v["entries"][i].update(window_sha256="0"*64),"HOLD:r49_entry_regression")
        forged("rehash_false_new_terminal_reason",lambda v:v["entries"][j0].update(reason="EXPIRED"),"HOLD:r49_checkpoint_reconstruction")
        forged("rehash_new_tip",lambda v:v.update(qualification_tip="0"*64),"HOLD:r49_checkpoint_reconstruction")
        forged("rehash_foreign_root",lambda v:v.update(reservation_root="0"*64),"HOLD:r49_lineage")
        short=b"".join(raw(e) for e in es[:4])
        refused("uncheckpointed_suffix",lambda:audit0(data=short,expected=es[3]["sha256"]),"HOLD:r49_uncheckpointed_suffix")
    need(len(cases)==34 and len(limits)==2,"extra_case_domain")
    return dict(additional_refusals=cases,root_rollback_limitations=limits,**k.flags(g,q))
def finish(repo,d):
    r,p,j,g,q,k=modules(repo);v0=read(d/"r49-independent-parent-audit.json");a=audit(repo,d)
    need(v0["members"]==35 and v0["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    x=extra(repo,d);put(d/"r49-independent-extra.json",x)
    v=read(d/"r49-result.json");v.update(status="R49_R2_QUALIFICATION_PAIR_CHECKPOINT_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=35,parent_sandbox_exact_git_bytes=True,
        independent_checkpoint_reconstructions=12,additional_refusals=34,root_joint_rollback_counterexamples=2,independent_mode_stats=a["modes"],extra_sha256=pin(x))
    flags(g,q,k,v);put(d/"r49-independent-result.json",v);print(raw(v).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
