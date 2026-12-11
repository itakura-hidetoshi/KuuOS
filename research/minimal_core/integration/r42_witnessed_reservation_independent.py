"""Independent R42 witness-chain reconstruction and adversarial fixtures.
No current qualification, native reservation or external witness authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-witness-r42-48716315244-1"
PIN="4f5c6314e167c7fb844c77a30dae65bef6b42e61"
TESTED="17b7644c93c8c5c3ab68aad12aa5a4c2d69fc294"
BOOT="14f9de41-eb7e-4828-89df-b41433858005"
RUNNER="GitHub Actions 1000448127"
ZIP="09da7ca913ec0a8cd107c5087e1b6aab297e81ece6bdba28ad1e74b5b891f810"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,native_reservation=False,
    requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
    historical_resolution_not_current_qualification=True)
NAMES={"genesis":"MATCHED","normal":"MATCHED","prepared_no_append":"PREPARED_NO_APPEND","aborted":"MATCHED","prepared_exact_append":"PREPARED_EXACT_APPEND","recovered":"MATCHED","committed_lost_response":"MATCHED","clean":"MATCHED","torn":"PREPARED_TORN_APPEND"}
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"independent_non_authority")
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/("research/minimal_core/integration/"+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def chain(b,schema):
    need(b and b.endswith(b"\n"),"independent_chain_boundary")
    prev="0"*64;events=[]
    for i,line in enumerate(b.splitlines(keepends=True)):
        e=json.loads(line);base=dict(schema=schema,seq=i,prev=prev,payload=e["payload"])
        need(type(e["seq"]) is int and e==dict(**base,sha256=pin(base)) and raw(e)==line,"independent_chain")
        prev=e["sha256"];events.append(e)
    return events
def describe(b):
    e=chain(b,"r41-reservation-journal-v1")
    return dict(tip=e[-1]["sha256"],bytes=len(b),sha256=h(b),events=len(e))
def inspect(w,b,checkpoint,r,p,j):
    es=chain(w,"r42-witness-v1")
    need(checkpoint in [e["sha256"] for e in es],"independent_checkpoint")
    g=es[0]["payload"];need(g["kind"]=="genesis" and set(g)=={"kind","journal"},"independent_genesis")
    current=g["journal"];prefix=b[:current["bytes"]]
    need(describe(prefix)==current and current["events"]==1,"independent_genesis_binding")
    r.replay(p,j,prefix,current["tip"])
    pending=None;commits=aborts=0
    for e in es[1:]:
        v=e["payload"];k=v["kind"]
        if k=="prepare":
            need(pending is None and set(v)=={"kind","old","next","event_utf8"} and v["old"]==current,"independent_prepare")
            add=v["event_utf8"].encode("utf-8");need(add.endswith(b"\n") and len(add.splitlines())==1,"independent_event")
            target=prefix+add
            need(describe(target)==v["next"] and v["next"]["events"]==current["events"]+1,"independent_prepare_binding")
            r.replay(p,j,target,v["next"]["tip"])
            pending=(e["sha256"],v["next"],add)
        elif k in ("commit","recover_commit","abort"):
            need(pending is not None and v["prepare"]==pending[0] and set(v)=={"kind","prepare","journal"},"independent_resolution")
            if k=="abort":
                need(v["journal"]==current,"independent_abort");aborts+=1
            else:
                need(v["journal"]==pending[1],"independent_commit")
                prefix+=pending[2];current=pending[1];commits+=1
                need(b.startswith(prefix),"independent_prefix")
            pending=None
        else:raise ValueError("independent_kind")
    need(b.startswith(prefix),"independent_prefix")
    if pending is None:
        need(b==prefix,"independent_unwitnessed_suffix");status="MATCHED"
    else:
        target=prefix+pending[2]
        if b==prefix:status="PREPARED_NO_APPEND"
        elif b==target:status="PREPARED_EXACT_APPEND"
        elif target.startswith(b):status="PREPARED_TORN_APPEND"
        else:status="PREPARED_FOREIGN_APPEND"
    state=r.replay(p,j,prefix,current["tip"])["state"]
    return dict(status=status,witness_tip=es[-1]["sha256"],next_seq=len(es),committed=current,
        pending=None if pending is None else dict(record=pending[0],next=pending[1],event_utf8=pending[2].decode("utf-8")),
        commits=commits,aborts=aborts,historical_active=state["active"] is not None,historical_blocked=state["blocked"],**FLAGS)
def audit(repo,d):
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join")
    report=read(d/"r42-result.json");flags(report)
    need(report["status"]=="R42_R1_WITNESSED_RESERVATION_COMMIT_SANDBOX_PASS" and report["independent_runner_certified"] is False and report["fixture_only"] is True and report["independent_failure_domains"] is False and report["external_checkpoint_required"] is True and report["old_checkpoint_joint_rollback_not_detectable"] is True,"report_scope")
    boots=set();modes={};sem=[]
    for mode in ("normal","optimized"):
        q=d/("r42-"+mode);v=read(q/"result.json");flags(v);t=read(d/("r42-cgroup-"+mode+".json"));samples=read(q/"samples.json")
        cp=v["root_checkpoint"];latest=v["latest_clean_checkpoint"];s=v["scope"];a=v["anchor"];boots.add(s["boot_id"])
        need(s["boot_id"]==t["boot_id"]==a["start"]["boot_id"]==t["after"]["boot_id"] and s["cgroup"]==t["cgroup"] and s["inode"]==t["inode"] and all(s["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and a==t["anchor"],"meter_scope")
        need(t["drained"] is True and t["exit_code"]==0 and t["result"]=="OBSERVED_RESEARCH_ONLY" and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        cpu=t["cpu_delta"]["usage_usec"];elapsed=t["after"]["boot_after_ns"]-a["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        need(len(samples)==v["sample_count"]==10 and all(r.domain(x)==s and x["cpu"]["usage_usec"]<=t["end_cpu"]["usage_usec"] for x in samples),"samples")
        states={};data={}
        for n,status in NAMES.items():
            b=(q/(n+"-journal.jsonl")).read_bytes();w=(q/(n+"-witness.jsonl")).read_bytes();data[n]=(b,w)
            x=inspect(w,b,cp,r,p,j);need(x["status"]==status,"snapshot:"+n);states[n]=x
            # Every completed or proposed reservation transition is bound to a real captured sample.
            c=b[:x["committed"]["bytes"]]
            for e in chain(c,"r41-reservation-journal-v1"):
                need(e["payload"]["sample"] in samples,"sample_binding")
            if x["pending"]:
                e=json.loads(x["pending"]["event_utf8"]);need(e["payload"]["sample"] in samples,"pending_sample_binding")
        need(states["genesis"]["witness_tip"]==cp and states["clean"]["witness_tip"]==latest,"checkpoints")
        for earlier,later in zip(NAMES,list(NAMES)[1:]):
            need(data[later][0].startswith(data[earlier][0]) and data[later][1].startswith(data[earlier][1]),"append_only_snapshots")
        need(data["normal"][0]==data["prepared_no_append"][0]==data["aborted"][0] and data["prepared_exact_append"][0]==data["recovered"][0],"resolution_no_journal_rewrite")
        need(states["prepared_no_append"]["committed"]==states["aborted"]["committed"] and states["prepared_exact_append"]["pending"]["next"]==states["recovered"]["committed"],"resolution_binding")
        need(states["recovered"]["historical_active"] is True and states["clean"]["historical_active"] is False,"historical_active")
        b=(q/"journal"/"ledger.jsonl").read_bytes();w=(q/"witness"/"witness.jsonl").read_bytes()
        need((b,w)==data["torn"] and h(b)==v["journal_sha256"] and h(w)==v["witness_sha256"],"final_bytes")
        x=states["torn"];need(raw(x)==raw(v["final"]) and x["commits"]==6 and x["aborts"]==1 and x["historical_active"] is False and x["historical_blocked"] is False,"final")
        need(v["actual_sigkill"]==5 and len(v["refusals"])==8 and len(v["cases"])==5 and v["old_checkpoint_joint_rollback_not_detectable"] is True,"fixture_counts")
        sem.append((v["cases"],v["refusals"],{n:states[n]["status"] for n in NAMES}))
        modes[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,snapshots=9,commits=6,aborts=1,actual_sigkill=5,refusals=8,samples=10)
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    return dict(boot=next(iter(boots)),modes=modes)
def parent(repo,archive,out):
    d=repo/P;rp=d/"receipt.json";v=read(rp);flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="114effec39707c97bef4b882ae3dda646d675525","receipt_pin")
    need(v["status"]=="R42_R1_WITNESSED_RESERVATION_COMMIT_SANDBOX_PASS" and v["run_id"]=="48716315244" and v["runner"]==RUNNER and v["tested_head"]==TESTED and v["independent_runner_certified"] is False and len(v["files"])==51,"receipt_scope")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==51 and set(ns)==set(v["files"]) and z.testzip() is None,"archive_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"archive_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"exact:"+n)
    x=audit(repo,d);need(x["boot"]==BOOT,"parent_boot")
    put(out/"r42-independent-parent-audit.json",dict(members=51,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**x,authority=False,execution_permission=False))
def rechain(payloads):
    lines=[];prev="0"*64
    for i,v in enumerate(payloads):
        e=dict(schema="r42-witness-v1",seq=i,prev=prev,payload=v);prev=pin(e);lines.append(raw(dict(**e,sha256=prev)))
    return b"".join(lines),prev
def extra(repo,d):
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit")
    cases=[]
    for mode in ("normal","optimized"):
        q=d/("r42-"+mode);v=read(q/"result.json");cp=v["root_checkpoint"];latest=v["latest_clean_checkpoint"]
        b=(q/"clean-journal.jsonl").read_bytes();z=(q/"clean-witness.jsonl").read_bytes()
        base=[e["payload"] for e in chain(z,"r42-witness-v1")]
        def refused(name,zz,bb,checkpoint,reason):
            try:w.witness_state(r,p,j,zz,bb,checkpoint)
            except ValueError as exc:need(str(exc)==reason,"wrong_refusal:"+name+":"+str(exc));cases.append(dict(mode=mode,case=name,refusal=reason))
            else:raise ValueError("unexpected_accept:"+name)
        def altered(name,i,change,reason):
            x=copy.deepcopy(base);change(x[i]);zz,tip=rechain(x);need(zz!=z,"mutation")
            refused(name,zz,b,tip,reason)
        altered("wrong_prepare_old",1,lambda x:x["old"].__setitem__("sha256","0"*64),"HOLD:witness_prepare_order")
        altered("wrong_prepare_target",1,lambda x:x["next"].__setitem__("sha256","0"*64),"HOLD:prepared_binding")
        altered("wrong_commit_binding",2,lambda x:x["journal"].__setitem__("sha256","0"*64),"HOLD:commit_binding")
        altered("wrong_commit_prepare",2,lambda x:x.__setitem__("prepare","0"*64),"HOLD:witness_resolution_order")
        altered("wrong_abort_binding",6,lambda x:x["journal"].__setitem__("sha256","0"*64),"HOLD:abort_binding")
        xx=copy.deepcopy(base);xx.insert(2,copy.deepcopy(xx[1]));zz,tip=rechain(xx)
        refused("duplicate_prepare",zz,b,tip,"HOLD:witness_prepare_order")
        refused("unwitnessed_suffix",z,b+b"{}\n",latest,"HOLD:unwitnessed_suffix")
        refused("torn_witness",z[:-1],b,latest,"HOLD:witness_torn")
        gb=(q/"genesis-journal.jsonl").read_bytes();gz=(q/"genesis-witness.jsonl").read_bytes()
        refused("joint_rollback",gz,gb,latest,"HOLD:checkpoint_missing")
        refused("journal_only_rollback",z,gb,latest,"HOLD:committed_prefix_missing")
        other=d/("r42-"+("optimized" if mode=="normal" else "normal"))
        refused("foreign_journal",z,(other/"clean-journal.jsonl").read_bytes(),cp,"HOLD:committed_prefix_missing")
        # Pending foreign bytes are a distinct HOLD class, not a torn-prefix repair.
        pb=(q/"prepared_no_append-journal.jsonl").read_bytes();pz=(q/"prepared_no_append-witness.jsonl").read_bytes()
        foreign=w.witness_state(r,p,j,pz,pb+b"!\n",cp)
        need(foreign["status"]=="PREPARED_FOREIGN_APPEND","foreign_append");flags(foreign)
        cases.append(dict(mode=mode,case="foreign_pending_append",refusal="PREPARED_FOREIGN_APPEND"))
        # Actual resolution method refuses foreign bytes and leaves both files untouched.
        import tempfile
        with tempfile.TemporaryDirectory(dir=d) as td:
            jp=Path(td)/"journal";wp=Path(td)/"witness";jp.write_bytes(pb+b"!\n");wp.write_bytes(pz)
            def no_sample():raise ValueError("current_sample_forbidden")
            co=w.Witness(wp,r.Journal(jp,p,j,no_sample)).bind(r)
            before=(jp.read_bytes(),wp.read_bytes())
            try:co.resolve(cp,foreign["witness_tip"])
            except ValueError as exc:need(str(exc)=="HOLD:unresolvable","foreign_resolution")
            else:raise ValueError("foreign_resolved")
            need(before==(jp.read_bytes(),wp.read_bytes()),"foreign_rewritten")
            cases.append(dict(mode=mode,case="foreign_resolution",refusal="HOLD:unresolvable"))
    return dict(additional_cases=cases,fixture_only=True,external_checkpoint_not_certified=True,authority=False,execution_permission=False)
def finish(repo,d):
    parent=read(d/"r42-independent-parent-audit.json");v=audit(repo,d)
    need(parent["members"]==51 and parent["exact_git_bytes"] is True and v["boot"]!=BOOT and v["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and os.environ["RUNNER_NAME"]!=RUNNER,"fresh_runner")
    x=extra(repo,d);need(len(x["additional_cases"])==26,"extra_count");put(d/"r42-independent-extra.json",x)
    report=read(d/"r42-result.json");report.update(status="R42_R1_WITNESSED_RESERVATION_COMMIT_INDEPENDENT_PASS",independent_runner_certified=True,
        independent_boot=v["boot"],independent_runner=os.environ["RUNNER_NAME"],parent_sandbox_members=51,parent_sandbox_exact_git_bytes=True,
        independent_snapshot_reconstructions=18,additional_refusals=26,independent_mode_stats=v["modes"],extra_sha256=h(raw(x)))
    flags(report);put(d/"r42-independent-result.json",report);print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
