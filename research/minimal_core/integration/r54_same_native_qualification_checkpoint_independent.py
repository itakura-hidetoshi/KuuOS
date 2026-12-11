"""R54 independent reconstruction of post-invocation Native checkpoints.
Historical evidence remains distinct from live atomic checkpointing and authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r54-r1-48767719965-1"
PIN="fb1419b20d6bbb88fb6ff3d15ddb68d49dceeee1"
TESTED="08b9d0a56d2a311a8c5762cda74f8de513593636"
ZIP="06ac26952248dbde23c700db2d0adcc4b543437880277ebfc0ce116eb8bf6bb1"
BOOT="13fdab9b-7126-4b4d-9e5b-48fdc742d88f"
RUNNER="GitHub Actions 1000448274"
MODES=("normal","optimized")
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
REASONS=("EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED")
EXPECTED=(("stale_after_lost_ack","HOLD:r49_checkpoint_tip"),("qualification_only_prefix","HOLD:r49_prefix:qualification"),
          ("concurrent_stale_cas","HOLD:r49_checkpoint_tip"),("uncheckpointed_suffix","HOLD:r49_uncheckpointed_suffix"),
          ("local_pair_rollback","HOLD:r49_prefix:reservation"),("advance_rollback","HOLD:r49_prefix:reservation"),
          ("qualification_rollback","HOLD:r49_prefix:qualification"),("reservation_tamper","HOLD:r49_prefix:reservation"),
          ("qualification_tamper","HOLD:r49_prefix:qualification"),("missing_external_tip","HOLD:r49_checkpoint_tip"),
          ("foreign_mode_pair","HOLD:r49_prefix:reservation"),("root_rollback_retained_floor","HOLD:r49_checkpoint_tip"),
          ("torn_checkpoint","HOLD:r49_checkpoint_torn_or_domain"))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def desc(b):return dict(bytes=len(b),sha256=h(b))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def domain(s):return {n:s[n] for n in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def prefix(es,n):return b"".join(raw(e) for e in es[:n])
def source(repo,mode):
    old=mod(repo,"r54_same_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    d="r53-"+mode+"/"
    def exact(n):
        b=git(repo,"show",old.PIN+":"+old.P+"/"+n)
        need(b==(repo/old.P/n).read_bytes(),"fixed_source:"+n);return b
    rb=exact(d+"reservation.jsonl");qb=exact(d+"qualification.jsonl")
    rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
    xs=[json.loads(exact(d+"context-%d.json"%i)) for i in range(3)]
    meter=json.loads(exact("cgroup-"+mode+".json"));sv=json.loads(exact("supervisor-anchor-"+mode+".json"))
    sc=domain(rs[0]["payload"]["sample"])
    need(len(rs)==7 and len(qs)==8 and sc["boot_id"]==old.BOOT==meter["boot_id"] and sc["inode"]==meter["inode"] and sc["cgroup"]==meter["cgroup"] and rs[0]["payload"]["anchor"]==sv["anchor"] and meter["drained"] is True and meter["exit_code"]==0,"source_domain")
    need(all(x["scope"]==sc and x["owner_gate_retained"] is True and x["same_confirmed_native_worker"] is True and x["qualification"]=="HOLD" and x["authority"] is False and x["execution_permission"] is False for x in xs),"source_contexts")
    need([x["terminal"]["reason"] for x in xs]==list(REASONS) and xs[-1]["reservation_tip"]==rs[-1]["sha256"] and xs[-1]["qualification_tip"]==qs[-1]["sha256"],"source_tips")
    v=dict(schema="r54-native-checkpoint-source-binding-v1",source_commit=old.PIN,source_tested_commit=old.TESTED,source_run_id="48766436756",source_boot=old.BOOT,
        mode=mode,native_scope=sc,native_anchor_sha256=pin(sv["anchor"]),native_meter_sha256=pin(meter),
        context_sha256=[pin(x) for x in xs],source_plan_pins=[x["source_plan_pin"] for x in xs],
        reservation_root=rs[0]["sha256"],qualification_root=qs[0]["sha256"],reservation=desc(rb),qualification=desc(qb),
        source_worker_drained=True,source_is_historical=True,**old.flags(r53,pub,cust,g,q,k))
    return rs,qs,rb,qb,v,pin(v)
def audit(repo,d):
    old=mod(repo,"r54_same_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo);r48=mod(repo,"r48_persistent_qualification_independent")
    v=read(d/"r54-result.json");old.require_flags(r53,pub,cust,g,q,k,v)
    need(v["status"]=="R54_R1_SAME_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS" and v["independent_runner_certified"] is False and v["parent_r53_members"]==297 and v["parent_r49_members"]==38 and v["checkpoint_reconstructions"]==20 and v["refusal_count"]==26 and v["actual_service_sigkill"]==4 and v["actual_uid_denials"]==8 and v["actual_competing_writer_races"]==2 and v["source_native_boot"]==old.BOOT and v["source_native_worker_already_drained"] is True and v["current_native_worker_rerun"] is False,"report_scope")
    pa=read(d/"r54-parent-audit.json");old.require_flags(r53,pub,cust,g,q,k,pa)
    need(pa["r53_members"]==297 and pa["r49_members"]==38 and pa["exact_git_bytes"] is True and pa["parent_refusals_rederived"]==36 and pa["parent_additional_refusals_rederived"]==24 and pa["parent_checkpoint_refusals_rederived"]==34,"parent_scope")
    stats={};projection={};tests=[]
    for mode in MODES:
        rs,qs,rb,qb,binding,ident=source(repo,mode);x=d/("r54-"+mode);z=read(x/"result.json");old.require_flags(r53,pub,cust,g,q,k,z)
        cp=(x/"checkpoint.jsonl").read_bytes();events=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
        need(len(events)==len(z["transitions"])==10 and raw(binding)==(x/"source-binding.json").read_bytes() and z["store_id"]==z["source_binding_sha256"]==ident and h(cp)==z["checkpoint_sha256"],"source_binding")
        prev=None
        for i,(e,(n,m)) in enumerate(zip(events,STAGES)):
            b=prefix(rs,n);q0=prefix(qs,m);snap=ind.expected_snapshot(r48,g,ident,b,q0)
            need(raw(snap)==raw(e["payload"]),"checkpoint_snapshot")
            expected=dict(tip=e["sha256"],next_seq=i+1,latest=snap,history=events[:i+1])
            need(raw(expected)==raw(z["transitions"][i]),"transition_state")
            if prev is not None:
                for key,data in (("reservation",b),("qualification",q0)):
                    need(desc(data[:prev[key]["bytes"]])==prev[key] and snap[key+"_records"]>=prev[key+"_records"],"prefix_monotone")
                for key,value in prev["entries"].items():
                    need(key in snap["entries"] and snap["entries"][key]["window_sha256"]==value["window_sha256"],"entry_monotone")
                    if value["status"]=="TERMINAL":need(snap["entries"][key]==value,"terminal_monotone")
            prev=snap
        need(raw(expected)==raw(z["latest"]) and raw(prev)==raw(z["verified"]["snapshot"]) and z["verified"]["checkpoint_tip"]==events[-1]["sha256"] and sorted(y["reason"] for y in prev["entries"].values())==sorted(REASONS),"final_state")
        need(z["verified"]["qualification"]=="HOLD" and z["verified"]["authority"] is False and z["verified"]["execution_permission"] is False,"non_authority")
        need(z["actual_service_sigkill"]==2 and z["actual_uid_denials"]==4 and z["actual_two_process_cas"] is True and z["root_uid"]==0 and z["unprivileged_uid"]>0 and len(set(z["separate_service_pids"]))>=2 and z["root_joint_rollback_counterexample"] is True and z["retained_external_floor_refuses_rollback"] is True,"actual_trials")
        rolled=(x/"root-rollback.jsonl").read_bytes();torn=(x/"torn.jsonl").read_bytes()
        need(rolled==prefix(events,9) and torn==cp[:-1],"rollback_exact")
        def check(data=cp,b=rb,q0=qb,tip=events[-1]["sha256"],store_id=ident,exact=True):
            return k.audit(r,p,j,g,q,store_id,data,b,q0,tip,exact=exact)
        got=[]
        def refuse(name,fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));got.append(dict(case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def stage(i):
            n,m=STAGES[i];return prefix(rs,n),prefix(qs,m)
        b1,q1=stage(1);b2,q2=stage(2);b3,q3=stage(3);b4,q4=stage(4);b8,q8=stage(8)
        refuse(EXPECTED[0][0],lambda:check(prefix(events,3),b2,q2,events[1]["sha256"]),EXPECTED[0][1])
        refuse(EXPECTED[1][0],lambda:check(prefix(events,3),b1,q1,events[2]["sha256"]),EXPECTED[1][1])
        refuse(EXPECTED[2][0],lambda:check(prefix(events,4),b3,q3,events[2]["sha256"]),EXPECTED[2][1])
        refuse(EXPECTED[3][0],lambda:check(prefix(events,4),b4,q4,events[3]["sha256"]),EXPECTED[3][1])
        refuse(EXPECTED[4][0],lambda:check(b=b8,q0=q8),EXPECTED[4][1])
        refuse(EXPECTED[5][0],lambda:check(b=b8,q0=q8,exact=False),EXPECTED[5][1])
        refuse(EXPECTED[6][0],lambda:check(q0=q8),EXPECTED[6][1])
        refuse(EXPECTED[7][0],lambda:check(b=rb[:-2]+b"X\n"),EXPECTED[7][1])
        refuse(EXPECTED[8][0],lambda:check(q0=qb[:-2]+b"X\n"),EXPECTED[8][1])
        refuse(EXPECTED[9][0],lambda:check(tip=None),EXPECTED[9][1])
        _,_,fb,fq,_,_=source(repo,"optimized" if mode=="normal" else "normal")
        refuse(EXPECTED[10][0],lambda:check(b=fb,q0=fq),EXPECTED[10][1])
        refuse(EXPECTED[11][0],lambda:check(rolled,b8,q8),EXPECTED[11][1])
        refuse(EXPECTED[12][0],lambda:k.state(torn,ident),EXPECTED[12][1])
        s,snap=check(rolled,b8,q8,events[8]["sha256"])
        need(s["next_seq"]==9 and any(y["status"]=="OPEN_DIAGNOSTIC" for y in snap["entries"].values()),"joint_root_rollback_limit")
        need(got==z["refusals"]==[dict(case=a,refusal=b) for a,b in EXPECTED],"refusal_reconstruction")
        tests.extend(dict(mode=mode,**y) for y in got)
        mt=z["checkpoint_meter"];need(0<mt["cpu_usec"]<=180000000 and 0<mt["elapsed_ns"]<=240000000000 and mt["measurement"]=="supervisor_plus_waited_children_rusage","budget")
        stats[mode]=dict(checkpoint_records=10,refusals=13,actual_service_sigkill=2,actual_uid_denials=4,actual_competing_writer_races=1,cpu_usec=mt["cpu_usec"],elapsed_ns=mt["elapsed_ns"])
        projection[mode]=dict(store_id=ident,checkpoint_tip=events[-1]["sha256"],checkpoint_sha256=h(cp),source_binding_sha256=pin(binding),terminal_entries=prev["entries"])
    need(stats==v["mode_stats"] and {n:x["checkpoint_tip"] for n,x in projection.items()}==v["checkpoint_tips"] and len(tests)==26,"summary_binding")
    return dict(boot=v["checkpoint_runner_boot"],modes=stats,projection=projection,refusals=tests)
def parent(repo,archive,out):
    old=mod(repo,"r54_same_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(r53,pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="5b9441ff416bfa3004cbfe718591e895b0700cb8","receipt_pin")
    need(v["status"]=="R54_R1_SAME_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS" and v["run_id"]=="48767719965" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["checkpoint_runner_boot"]==BOOT and len(v["files"])==17,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==17 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    a=audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["mode_stats"],"parent_reconstruction")
    put(out/"r54-independent-parent-audit.json",dict(members=17,crc=True,exact_git_bytes=True,archive_sha256=ZIP,**a,**old.flags(r53,pub,cust,g,q,k)))
def extra(repo,d):
    old=mod(repo,"r54_same_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    i53=mod(repo,"r53_same_native_worker_qualification_independent");cases=[];limits=[]
    for mode in MODES:
        rs,qs,rb,qb,binding,ident=source(repo,mode);x=d/("r54-"+mode)
        cp=(x/"checkpoint.jsonl").read_bytes();es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1");tip=es[-1]["sha256"]
        def check(data=cp,b=rb,z=qb,t=tip,id0=ident):
            return k.audit(r,p,j,g,q,id0,data,b,z,t)
        def refuse(name,fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        refuse("missing_checkpoint_tip",lambda:check(t=None),"HOLD:r49_checkpoint_tip")
        refuse("stale_checkpoint_tip",lambda:check(t=es[8]["sha256"]),"HOLD:r49_checkpoint_tip")
        other=source(repo,"optimized" if mode=="normal" else "normal")[-1]
        refuse("foreign_native_source_binding",lambda:check(id0=other),"HOLD:r49_checkpoint_payload")
        prior=repo/i53.P/("r53-"+mode)
        pb=(prior/"reservation.jsonl").read_bytes();pz=(prior/"qualification.jsonl").read_bytes()
        refuse("actual_prior_native_reservation",lambda:check(b=pb),"HOLD:r49_prefix:reservation")
        refuse("actual_prior_native_qualification",lambda:check(z=pz),"HOLD:r49_prefix:qualification")
        refuse("actual_prior_native_pair",lambda:check(b=pb,z=pz),"HOLD:r49_prefix:reservation")
        oldkey=next(n for n,v in es[8]["payload"]["entries"].items() if v["reason"]=="EXPLICIT_REVOCATION")
        newkey=next(n for n,v in es[9]["payload"]["entries"].items() if v["reason"]=="RESERVATION_CLOSED")
        def forged(name,change,why):
            body=copy.deepcopy(es[-1]["payload"]);change(body);e=k.event(9,es[8]["sha256"],body)
            refuse(name,lambda:check(data=prefix(es,9)+raw(e),t=e["sha256"]),why)
        forged("rehash_terminal_reopen",lambda v:v["entries"][oldkey].update(status="OPEN_DIAGNOSTIC",reason=None),"HOLD:r49_terminal_regression")
        forged("rehash_terminal_delete",lambda v:v["entries"].pop(oldkey),"HOLD:r49_entry_regression")
        forged("rehash_terminal_window",lambda v:v["entries"][oldkey].update(window_sha256="0"*64),"HOLD:r49_entry_regression")
        forged("rehash_false_terminal_reason",lambda v:v["entries"][newkey].update(reason="EXPIRED"),"HOLD:r49_checkpoint_reconstruction")
        forged("rehash_foreign_reservation_root",lambda v:v.update(reservation_root="0"*64),"HOLD:r49_lineage")
        forged("rehash_false_qualification_tip",lambda v:v.update(qualification_tip="0"*64),"HOLD:r49_checkpoint_reconstruction")
        refuse("uncheckpointed_suffix",lambda:check(data=prefix(es,9),t=es[8]["sha256"]),"HOLD:r49_uncheckpointed_suffix")
        refuse("torn_checkpoint",lambda:check(data=cp[:-1]),"HOLD:r49_checkpoint_torn_or_domain")
        n,m=STAGES[8];b8=prefix(rs,n);q8=prefix(qs,m)
        refuse("retained_floor_blocks_joint_rollback",lambda:check(data=prefix(es,9),b=b8,z=q8),"HOLD:r49_checkpoint_tip")
        _,snap=check(data=prefix(es,9),b=b8,z=q8,t=es[8]["sha256"])
        need(any(x["status"]=="OPEN_DIAGNOSTIC" for x in snap["entries"].values()),"historical_rollback_limit")
        limits.append(dict(mode=mode,coordinated_root_rollback_with_rolled_floor_accepted_historical_only=True,authority=False,execution_permission=False))
    need(len(cases)==30 and len(limits)==2,"extra_domain")
    return dict(additional_refusals=cases,root_rollback_limitations=limits,actual_prior_native_journal_inputs=True,**old.flags(r53,pub,cust,g,q,k))
def finish(repo,d):
    old=mod(repo,"r54_same_native_qualification_checkpoint");r53,pub,cust,ind,r,p,j,g,q,k,c=old.modules(repo)
    a=audit(repo,d);prev=read(d/"r54-independent-parent-audit.json")
    need(prev["members"]==17 and prev["exact_git_bytes"] is True and a["boot"]!=BOOT and a["boot"]==cust.boot() and os.environ["RUNNER_NAME"]!=RUNNER and a["projection"]==prev["projection"],"independent_runner_projection")
    for mode in MODES:
        for n in ("checkpoint.jsonl","source-binding.json","root-rollback.jsonl","torn.jsonl"):
            need((d/("r54-"+mode)/n).read_bytes()==(repo/P/("r54-"+mode)/n).read_bytes()==git(repo,"show",PIN+":"+P+"/r54-"+mode+"/"+n),"independent_exact:"+n)
    x=extra(repo,d);put(d/"r54-independent-extra.json",x)
    v=read(d/"r54-result.json");v.update(status="R54_R1_SAME_NATIVE_QUALIFICATION_CHECKPOINT_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_runner=os.environ["RUNNER_NAME"],independent_boot=a["boot"],parent_sandbox_members=17,parent_sandbox_exact_git_bytes=True,
        independent_checkpoint_reconstructions=20,prior_refusals_rederived=26,additional_refusals=30,actual_prior_native_journal_inputs=True,
        independent_checkpoint_bytes_identical=True,independent_mode_stats=a["modes"],extra_sha256=pin(x))
    old.require_flags(r53,pub,cust,g,q,k,v);put(d/"r54-independent-result.json",v);print(raw(v).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
