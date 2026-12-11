"""R58: bounded, freshly issued Native research mission contract lifecycle.
The fixed R36 archive is not renewed or rewritten. The CI issuer is not a human
or production issuer; a valid mission contract is not an execution capability.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,select,signal,socket,struct,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r57-r1-independent-48776555309-1/"
PIN="34a1e41ab9447bbe24a77500f44befe8b5767ec2"
TESTED="ebf8be6f75694c8d76eb73ad7cb98bc566006772"
ZIP="aa889bdfa54f17db8ebe2d5fd38d8fe1a22d910cd0d9f9cc8976eeb1ffcb30b0"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
BOOT="91f41853-d6c3-4fb6-b513-9f51372939be"
RUNNER="GitHub Actions 1000448309"
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
MAX=8500000
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def modules(repo):return mod(repo,"r54_same_native_qualification_checkpoint").modules(repo)
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)
ISSUER="R58_FIXED_CI_RESEARCH_ISSUER"
ROLE="r58_research_issuer"
ROOT_SHA="dae017a705a8edb3587db5dca916a91a24714855"
NATIVE_PINS={
    "kuuos_mission_contract_types_v0_20.py":"08546c89faf223abc0d21f0504c02ab2fc481a47",
    "kuuos_mission_lifecycle_v0_20.py":"0f6c2da1fca670a12c6e675fa8ac16f238a92bf6",
    "kuuos_mission_state_v0_20.py":"36eef4bbdd71a2d29e90cfc75f1a9bf914e962a5",
    "kuuos_autonomous_mission_cycle_native_integration_v0_22_r36.py":"954bc972495037bc6f3918747954933c979465da"}
def runtime(root):
    for n,x in NATIVE_PINS.items():
        b=(root/"runtime"/n).read_bytes()
        need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==x,"HOLD:r58_native_blob:"+n)
    # Same fixed bootstrap as R38/R53, before importing the R36 dependency graph.
    # R1 added only the repository root, omitting the certified r52/r10/r33_r3
    # module search roots used by the Native integration.
    common=root/"research/minimal_core/r52/common_service.py"
    b=common.read_bytes()
    need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()=="9a216e8f28d2151c8b9d5dca890e29ade78d952a","HOLD:r58_common_service_blob")
    sys.path.insert(0,str(root));sys.path.insert(0,str(root/DIR))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    need(Path(p35.__file__).resolve()==(root/DIR/"probe_certified_native_segment_store_v9_r21_r35.py").resolve(),"HOLD:r58_bootstrap_origin")
    p35.setup(root)
    import common_service
    need(Path(common_service.__file__).resolve()==common.resolve(),"HOLD:r58_common_service_origin")
    from runtime import kuuos_mission_contract_types_v0_20 as t
    from runtime import kuuos_mission_state_v0_20 as m
    from runtime import kuuos_mission_lifecycle_v0_20 as l
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as n
    for v in (t,m,l,n):need(Path(v.__file__).resolve().is_relative_to(root.resolve()),"HOLD:r58_native_import")
    return t,m,l,n
def parent(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="2759c2991271d53d19be8bab054b146374ba59b6","r58_parent_receipt")
    need(v["status"]=="R57_R1_LIVE_NATIVE_QUALIFICATION_CHECKPOINT_INDEPENDENT_PASS" and v["run_id"]=="48776555309" and v["tested_head"]==TESTED and v["independent_boot"]==BOOT and v["runner"]==RUNNER and v["independent_runner_certified"] is True and v["independent_checkpoints"]==v["independent_live_verifications"]==20 and v["independent_native_contexts"]==6 and v["independent_request_hashes"]==46 and v["additional_fixture_refusals"]==20 and v["authority"] is False and v["execution_permission"] is False,"r58_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and h(archive.read_bytes())==ZIP,"r58_parent_archive")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==326 and set(ns)==set(v["files"]) and z.testzip() is None,"r58_parent_members")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"r58_parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r58_parent_bytes:"+n)
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    i=mod(repo,"r57_live_native_qualification_checkpoint_independent");a=i.live_audit(repo,d,TESTED)
    need(a==v["independent_audit"] and a["mode_stats"]==v["mode_stats"],"r58_parent_independent_reconstruction")
    put(out/"r58-parent-audit.json",dict(members=326,crc=True,archive_sha256=ZIP,exact_git_bytes=True,independent_checkpoint_reconstructions=20,independent_request_hashes=46,authority=False,execution_permission=False))
def stamp():
    a=now();w=time.time_ns()//1000000;b=now()
    need(a<=b,"HOLD:r58_local_clock_regression")
    return dict(boot_id=boot(),boot_before_ns=a,boot_after_ns=b,wall_ms=w)
def policy(scope,anchor,head,mode):
    return dict(schema="r58-fixed-research-issuer-policy-v1",issuer=ISSUER,role=ROLE,head=head,mode=mode,scope=scope,
        anchor_sha256=pin(anchor),publication_floor=FLOOR,contract_domain=["native_research_non_effect"],requested_capabilities=[],
        max_renewals=1,max_invocation_wall_ms=240000,wall_deadline_ms=anchor["start"]["wall_ns"]//1000000+240000,
        governance_scope="fixed_ci_research_only",historical_archive_mutation=False,production_issuer_authenticated=False,
        authority=False,execution_permission=False)
def make_contract(t,m,pol,kind,at,expiry):
    identity="r58-"+kind+"-"+pin(pol)
    c=t.build_mission_contract(mission_id=identity,lineage_id=identity,revision=0,parent_contract_digest="",issuer_id=ISSUER,issuer_role=ROLE,
        governance_root_digest=pin(pol),purpose="Observe and validate bounded Native research contract conditions without effects",
        success_criteria=["contract_and_receipts_validate"],failure_criteria=["source_or_scope_binding_failed"],invariants=["append_only","lower_authority_preserved"],
        prohibited_outcomes=["host_invoke","external_effect","memory_overwrite","production_promotion"],
        resource_envelope=t.build_resource_envelope(max_total_cost=1,max_cycle_cost=1,max_cycles_before_renewal=1,max_active_goals=1,max_goal_count=1,cost_unit="research_contract_only"),
        authority_scope=t.build_authority_scope(domain_scope=pol["contract_domain"],requested_capabilities=[]),
        renewal_policy=t.build_renewal_policy(max_renewals=1 if kind=="primary" else 0,renewal_window_ms=240000,authorized_roles=[ROLE],allow_resource_increase=False),
        override_policy=t.build_override_policy({ROLE:["renew","terminate"]}),
        evidence_policy=t.build_evidence_policy(completion_roles=[ROLE],failure_roles=[ROLE],invariant_roles=[ROLE]),
        goal_policy=t.build_goal_policy(),created_at_ms=at,valid_from_ms=at,expires_at_ms=expiry)
    return c,m.build_initial_mission_state(c,now_ms=at)
def contract_check(t,m,pol,c,s):
    need(not t.validate_mission_contract(c) and not m.validate_mission_state(s,c),"HOLD:r58_native_validation")
    need(c["issuer_id"]==ISSUER and c["issuer_role"]==ROLE and c["governance_root_digest"]==pin(pol),"HOLD:r58_issuer")
    need(c["authority_scope"]["domain_scope"]==pol["contract_domain"] and c["authority_scope"]["requested_capabilities"]==[] and all(x is False for n,x in c["authority_scope"].items() if n.endswith("_granted")) and c["non_authority"]==t.NON_AUTHORITY_FLAGS,"HOLD:r58_scope_authority")
    need(c["expires_at_ms"]<=pol["wall_deadline_ms"] and s["used_cost"]==0 and s["completed_cycles"]==0,"HOLD:r58_envelope")
def receipt_check(mods,ev,reply,pol,previous,stage,local):
    t,m,l,n=mods
    body={k:v for k,v in ev.items() if k!="sha256"}
    need(ev["sha256"]==pin(body) and ev["prev"]==previous and ev["index"]==stage,"HOLD:r58_chain")
    need(ev["policy"]==pol and ev["checkpoint_tip"]==reply["checkpoint_tip"] and ev["context"]==reply["context"] and ev["store_id"]==reply["store_id"] and reply["first"]["scope"]==reply["last"]["scope"]==pol["scope"],"HOLD:r58_receipt_binding")
    need(ev["authority"] is False and ev["execution_permission"] is False and ev["production_contract_renewed"] is False,"HOLD:r58_nonpromotion")
    c=ev["contract"];s=ev["state"];contract_check(t,m,pol,c,s)
    at=ev["observed"];need(at["boot_id"]==local["boot_id"]==pol["scope"]["boot_id"] and reply["first"]["observed_ns"]<=at["boot_before_ns"]<=at["boot_after_ns"]<=local["boot_before_ns"]<=local["boot_after_ns"] and at["wall_ms"]<=local["wall_ms"],"HOLD:r58_live_clock_binding")
    win=n.clock_window(c,local["wall_ms"])
    need(ev["clock_window"]==n.clock_window(c,at["wall_ms"]) and win=="IN_WINDOW","HOLD:r58_contract_window")
    good=s["lifecycle_state"]=="active"
    need(good==(stage!=9) and ev["contract_condition_met"] is good,"HOLD:r58_lifecycle")
    if ev["expiry_probe"] is not None:
        x=ev["expiry_probe"];contract_check(t,m,pol,x["contract"],x["state"])
        need(n.clock_window(x["contract"],x["observed"]["wall_ms"])==x["clock_window"],"HOLD:r58_probe_window")
    return dict(contract_condition_met=good,local_clock_window=win,local_clock=local,contract_digest=c["mission_contract_digest"],
        lifecycle_state=s["lifecycle_state"],authority=False,execution_permission=False,production_clock_validated=False)
class Series:
    def __init__(self,root,private,anchor,mode,head):
        self.mods=runtime(root);self.private=private;self.anchor=anchor;self.mode=mode;self.head=head
        self.c=self.s=self.probe=self.ps=self.pol=None;self.last=None;self.tip="0"*64;self.index=0
    def record(self,reply):
        t,m,l,n=self.mods;stage=self.index;need(reply["records"]==stage+1 and stage<10,"HOLD:r58_stage")
        scope=reply["first"]["scope"];pol=policy(scope,self.anchor,self.head,self.mode)
        need(self.pol is None or self.pol==pol,"HOLD:r58_invocation_scope");self.pol=pol
        pre=stamp();at=pre["wall_ms"]
        need(pre["boot_id"]==scope["boot_id"] and (self.last is None or (self.last["wall_ms"]<=at and self.last["boot_after_ns"]<=pre["boot_before_ns"])),"HOLD:r58_clock_regression")
        cmd=decision=None;action="observe";probe_event=None;refusals=[]
        def reject(name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_refusal:"+name+":"+str(e));refusals.append(dict(case=name,reason=reason))
            else:raise ValueError("unexpected_accept:"+name)
        if stage==0:
            self.c,self.s=make_contract(t,m,pol,"primary",at,min(at+120000,pol["wall_deadline_ms"]));action="issue"
        elif stage==2:
            action="renew"
            oldc,olds=self.c,self.s
            expiry=min(at+180000,pol["wall_deadline_ms"])
            need(n.clock_window(oldc,at)=="IN_WINDOW" and olds["lifecycle_state"]=="active" and expiry>oldc["expires_at_ms"],"HOLD:r58_renewal_window")
            cmd=m.build_mission_command(contract=oldc,state=olds,actor_id=ISSUER,actor_role=ROLE,command="renew",
                reason="fixed scoped research lifecycle transition",issued_at_ms=at,payload=dict(policy_sha256=pin(pol),checkpoint_tip=reply["checkpoint_tip"],requested_expiry_ms=expiry))
            def renew(command,envelope=None):
                need(command["actor_id"]==ISSUER and command["actor_role"]==ROLE and command["payload"]==cmd["payload"] and command["issued_at_ms"]==at,"HOLD:r58_renewal_issuer")
                return l.build_successor_mission_contract(parent_contract=oldc,parent_state=olds,renewal_command=command,created_at_ms=at,valid_from_ms=at,expires_at_ms=expiry,resource_envelope=envelope)
            wrong=copy.deepcopy(cmd);wrong["actor_id"]="untrusted-worker";wrong["mission_command_digest"]=t.command_digest(wrong)
            reject("forged_actor_with_valid_digest",lambda:renew(wrong),"HOLD:r58_renewal_issuer")
            wrong=copy.deepcopy(cmd);wrong["source_state_digest"]="0"*64;wrong["mission_command_digest"]=t.command_digest(wrong)
            reject("stale_state",lambda:renew(wrong),"command_source_state_stale")
            increased=dict(oldc["resource_envelope"],max_total_cost=2.0)
            reject("resource_increase",lambda:renew(cmd,increased),"renewal_resource_increase_forbidden:max_total_cost")
            self.c=renew(cmd);self.s=l.build_successor_mission_state(parent_state=olds,successor_contract=self.c,now_ms=at)
            need(self.c["revision"]==1 and self.c["parent_contract_digest"]==oldc["mission_contract_digest"] and self.s["predecessor_state_digest"]==olds["mission_state_digest"],"HOLD:r58_revision_lineage")
            need(all(self.c[x]==oldc[x] for x in ("mission_id","lineage_id","governance_root_digest","authority_scope","resource_envelope","renewal_policy","override_policy","non_authority","boundary")),"HOLD:r58_renewal_scope")
        elif stage==5:
            self.probe,self.ps=make_contract(t,m,pol,"expiry-probe",at,min(at+100,pol["wall_deadline_ms"]))
            probe_event=dict(action="issue",contract=self.probe,state=self.ps,observed=pre,clock_window=n.clock_window(self.probe,at),decision=None)
            need(probe_event["clock_window"]=="IN_WINDOW","HOLD:r58_probe_issue")
        elif stage==6:
            need(self.probe is not None and n.clock_window(self.probe,at)=="EXPIRED","HOLD:r58_probe_not_expired")
            pd=l.evaluate_mission_lifecycle(contract=self.probe,state=self.ps,now_ms=at)
            need(pd["decision"]=="renewal_required" and pd["reason"]=="mission_contract_expired","HOLD:r58_native_expiry")
            self.ps=l.apply_mission_decision(contract=self.probe,state=self.ps,decision=pd)["result_state"]
            probe_event=dict(action="expire",contract=self.probe,state=self.ps,observed=pre,clock_window="EXPIRED",decision=pd)
        elif stage==9:
            action="revoke"
            cmd=m.build_mission_command(contract=self.c,state=self.s,actor_id=ISSUER,actor_role=ROLE,command="terminate",reason="fixed research invocation closure",issued_at_ms=at,payload=dict(policy_sha256=pin(pol),checkpoint_tip=reply["checkpoint_tip"]))
            decision=l.evaluate_mission_lifecycle(contract=self.c,state=self.s,now_ms=at,command=cmd)
            need(decision["next_state"]=="terminated" and decision["reason"]=="explicit_command:terminate","HOLD:r58_termination")
            self.s=l.apply_mission_decision(contract=self.c,state=self.s,decision=decision)["result_state"]
        contract_check(t,m,pol,self.c,self.s)
        win=n.clock_window(self.c,at);need(win=="IN_WINDOW" and (self.s["lifecycle_state"]=="active")== (stage!=9),"HOLD:r58_active_window")
        ev=dict(schema="r58-native-research-contract-event-v1",index=stage,prev=self.tip,action=action,policy=pol,checkpoint_tip=reply["checkpoint_tip"],context=reply["context"],store_id=reply["store_id"],
            observed=pre,contract=self.c,state=self.s,command=cmd,decision=decision,expiry_probe=probe_event,clock_window=win,contract_condition_met=stage!=9,
            refusals=refusals,authority=False,execution_permission=False,production_contract_renewed=False)
        ev=dict(**ev,sha256=pin(ev))
        with (self.private/"r58-contracts.jsonl").open("ab") as f:f.write(raw(ev));f.flush();os.fsync(f.fileno())
        self.tip=ev["sha256"];self.index+=1;self.last=pre
        return ev
def credentials(conn):return struct.unpack("3i",conn.getsockopt(socket.SOL_SOCKET,socket.SO_PEERCRED,struct.calcsize("3i")))
def receive(conn):
    with conn.makefile("rb") as f:b=f.readline(MAX+1)
    need(0<len(b)<=MAX and b.endswith(b"\n"),"HOLD:r57_message_domain")
    x=json.loads(b);need(type(x) is dict and raw(x)==b,"HOLD:r57_message_encoding");return x
def request(label,v,service_pid):
    with socket.socket(socket.AF_UNIX,socket.SOCK_STREAM) as conn:
        conn.settimeout(20);conn.connect("\0"+label)
        pid,uid,gid=credentials(conn);need(uid==0 and pid==service_pid,"HOLD:r57_service_identity")
        conn.sendall(raw(v));conn.shutdown(socket.SHUT_WR);return receive(conn)
def identity(j,scope,pid,uid,supervisor):
    need(type(scope) is dict and set(scope)=={"boot_id","cgroup","inode","root_identity","worker_identity"} and scope["boot_id"]==boot(),"HOLD:r57_scope")
    root=scope["root_identity"];worker=scope["worker_identity"]
    need(root["pid"]==pid and root!=worker and type(worker["pid"]) is int and worker["pid"]>0,"HOLD:r57_peer_binding")
    status=(Path("/proc")/str(pid)/"status").read_text().splitlines()
    need("PPid:\t"+str(supervisor) in status and "NoNewPrivs:\t1" in status,"HOLD:r57_peer_parent")
    need(re.fullmatch("kuuos-r37-[0-9a-f]{32}",scope["cgroup"]) is not None,"HOLD:r57_group")
    group=Path("/sys/fs/cgroup")/scope["cgroup"];st=group.stat();procs=group/"cgroup.procs"
    need(st.st_ino==scope["inode"] and st.st_uid==0 and not st.st_mode&0o022 and procs.stat().st_uid==0 and not procs.stat().st_mode&0o022,"HOLD:r57_group_identity")
    members={int(x) for x in procs.read_text().split()}
    need(j.ident(pid)==root and j.ident(worker["pid"])==worker and root["cgroup"]==worker["cgroup"]=="0::/"+scope["cgroup"] and {pid,worker["pid"]}<=members,"HOLD:r57_live_identity")
    for x in (pid,worker["pid"]):
        fd=os.pidfd_open(x)
        try:
            poll=select.poll();poll.register(fd,select.POLLIN);need(not poll.poll(0),"HOLD:r57_worker_dead")
        finally:os.close(fd)
    return dict(scope=scope,peer_pid=pid,peer_uid=uid,service_pid=os.getpid(),observed_ns=now())
def service(repo,root,private,label,uid,supervisor,anchor,mode,head,ready):
    series=Series(root,private,anchor,mode,head)
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    path=private/"checkpoint.jsonl";log=private/"service.jsonl";store=None;binding=None;seq=0
    def handle(v,pid,who):
        nonlocal store,binding
        need(who==uid and set(v)=={"op","scope","expected","reservation","qualification","context"},"HOLD:r57_request_domain")
        scope=v["scope"];lo=identity(j,scope,pid,who,supervisor)
        b=bytes.fromhex(v["reservation"]);z=bytes.fromhex(v["qualification"])
        need(0<len(b)<=k.MAX and 0<len(z)<=k.MAX,"HOLD:r57_pair_size")
        rs=json.loads(b.splitlines()[0]);need(rs["payload"]["anchor"]==anchor and r.domain(rs["payload"]["sample"])==scope,"HOLD:r57_genesis_scope")
        ctx=v["context"];need(type(ctx) is dict and set(ctx)=={"source_plan_pin","native_observation_pin","native_scope_pin"} and all(k.hexpin(x) for x in ctx.values()),"HOLD:r57_context")
        bd=dict(schema="r57-live-store-v1",mode=mode,head=head,publication_floor=FLOOR,scope=scope,anchor_sha256=pin(anchor))
        need(binding is None or binding==bd,"HOLD:r57_store_binding")
        ident=pin(bd);op=v["op"]
        if op=="commit":
            if store is None:
                need(v["expected"] is None,"HOLD:r57_genesis_tip")
                candidate=k.store(c,r,p,j,g,q,path,ident);st=candidate.init(b,z);store=candidate;binding=bd;put(private/"binding.json",bd)
            else:st=store.advance(v["expected"],b,z)
            verified=store.verify(st["tip"],b,z)
        elif op=="verify":
            need(store is not None,"HOLD:r57_uninitialized")
            verified=store.verify(v["expected"],b,z);st=store.read()
        else:raise ValueError("HOLD:r57_operation")
        hi=identity(j,scope,pid,who,supervisor)
        need(lo["observed_ns"]<=hi["observed_ns"],"HOLD:r57_clock_order")
        return dict(ok=True,op=op,checkpoint_tip=st["tip"],records=st["next_seq"],snapshot=verified["snapshot"],first=lo,last=hi,context=ctx,store_id=ident,authority=False,execution_permission=False)
    with socket.socket(socket.AF_UNIX,socket.SOCK_STREAM) as server:
        server.bind("\0"+label);server.listen(4);server.settimeout(250);os.write(ready,b"R");os.close(ready)
        while True:
            conn,_=server.accept()
            with conn:
                conn.settimeout(20);pid,who,_=credentials(conn);v=receive(conn)
                if v=={"op":"stop"} and who==0 and pid==supervisor:
                    conn.sendall(raw(dict(ok=True,records=seq)));break
                try:
                    reply=handle(v,pid,who)
                    if reply["ok"] and reply["op"]=="verify":
                        reply["r58_contract_receipt"]=series.record(reply)
                        identity(j,v["scope"],pid,who,supervisor)
                except (ValueError,OSError,KeyError,IndexError,TypeError) as e:reply=dict(ok=False,reason=str(e),authority=False,execution_permission=False)
                row=dict(seq=seq,request_sha256=pin(v),peer_pid=pid,peer_uid=who,reply=reply)
                with log.open("ab") as f:f.write(raw(row));f.flush();os.fsync(f.fileno())
                seq+=1;conn.sendall(raw(reply))
def observed(repo,out,mode,original,uid,gid,args,cwd,home,limits):
    need(os.geteuid()==0,"r57_supervisor_uid")
    anchor=json.loads(args[-1])
    label="kuuos-r57-"+uuid.uuid4().hex;private=Path(tempfile.mkdtemp(prefix="kuuos-r57-"));private.chmod(0o700)
    start=now();own=time.process_time_ns();rr,rw=os.pipe();supervisor=os.getpid()
    child=os.fork()
    if child==0:
        os.close(rr)
        try:service(repo,Path(cwd),private,label,uid,supervisor,anchor,mode,os.environ["GITHUB_SHA"],rw)
        except BaseException as exc:print("R58 R2 service:",repr(exc),file=sys.stderr,flush=True);os._exit(1)
        os._exit(0)
    os.close(rw);stopped=False;d=None
    try:
        need(select.select([rr],[],[],10)[0] and os.read(rr,1)==b"R","r57_service_ready")
        os.close(rr);rr=None
        args.extend([label,str(child),str(private/"checkpoint.jsonl"),os.environ["GITHUB_SHA"]])
        d=original(uid,gid,args,cwd,home,limits)
        end=request(label,{"op":"stop"},child);need(end["ok"] is True,"r57_service_stop");stopped=True
    finally:
        if rr is not None:os.close(rr)
        if not stopped:
            try:os.kill(child,signal.SIGKILL)
            except ProcessLookupError:pass
        _,service_status,usage=os.wait4(child,0)
        target=out/("r57-service-"+mode);target.mkdir()
        for file in ("checkpoint.jsonl","binding.json","service.jsonl","r58-contracts.jsonl"):
            src=private/file
            if src.is_file():
                dest=target/file
                with dest.open("xb") as f:f.write(src.read_bytes())
                os.chown(dest,uid,gid)
        service_cpu=int((usage.ru_utime+usage.ru_stime)*1000000)
        own_cpu=(time.process_time_ns()-own+999)//1000;elapsed=now()-start
        total=None if d is None else d["cpu_delta"]["usage_usec"]+service_cpu+own_cpu
        put(target/"meter.json",dict(service_pid=child,service_exit=os.waitstatus_to_exitcode(service_status),service_cpu_usec=service_cpu,supervisor_cpu_usec=own_cpu,
            native_cpu_usec=None if d is None else d["cpu_delta"]["usage_usec"],total_cpu_usec=total,elapsed_ns=elapsed,service_outside_native_cgroup=True,authority=False,execution_permission=False))
        os.chown(target/"meter.json",uid,gid);os.chown(target,uid,gid)
    need(stopped and os.waitstatus_to_exitcode(service_status)==0 and total is not None and 0<total<=limits["cpu_usec"] and 0<elapsed<=limits["wall_ns"],"r57_total_budget_or_service")
    return d
def measure(repo,root,out,uid,gid,mode,home,py):
    old=mod(repo,"r53_same_native_worker_qualification");loader=old.module
    def load(path,name):
        m=loader(path,name)
        if name=="r40_fixed_meter":
            original=m.observation
            m.observation=lambda *a:observed(repo,out,mode,original,*a)
        return m
    old.module=load;old.__file__=__file__
    old.measure(repo,root,out,uid,gid,mode,home,py)
def worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head):
    old=mod(repo,"r57_live_native_qualification_checkpoint");mods=runtime(root);anchor=json.loads(anchor_json)
    request0=old.request;index=0;prev="0"*64;prior=None
    def wrapped(label0,v,pid):
        nonlocal index,prev,prior
        reply=request0(label0,v,pid)
        if not reply["ok"] or reply["op"]!="verify":
            need("r58_contract_receipt" not in reply,"HOLD:r58_unexpected_receipt")
            return reply
        ev=reply["r58_contract_receipt"];pol=policy(v["scope"],anchor,head,mode);local=stamp()
        checked=receipt_check(mods,ev,reply,pol,prev,index,local)
        faults=[]
        def refuse(name,fn,reason):
            try:fn()
            except ValueError as e:need(str(e)==reason,"wrong_use_refusal:"+name+":"+str(e));faults.append(dict(case=name,reason=reason))
            else:raise ValueError("unexpected_use_accept:"+name)
        if index==0:
            path=str(Path(protected_path).parent/"r58-contracts.jsonl")
            for fn in (lambda:open(path,"rb"),lambda:open(path,"ab"),lambda:os.unlink(path)):
                try:fn()
                except PermissionError:faults.append(dict(case="private_contract_uid_denial",reason="PermissionError"))
                else:raise ValueError("r58_private_contract_access")
        if index==2:
            # Real prior receipt cannot be reused for the new checkpoint.
            refuse("old_receipt",lambda:receipt_check(mods,prior,reply,pol,prior["prev"],prior["index"],local),"HOLD:r58_receipt_binding")
            x=copy.deepcopy(ev);x["execution_permission"]=True;x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
            refuse("authority_promotion",lambda:receipt_check(mods,x,reply,pol,prev,index,local),"HOLD:r58_nonpromotion")
            x=copy.deepcopy(ev);x["contract"]["issuer_id"]="forged";x["contract"]["mission_contract_digest"]=mods[0].contract_digest(x["contract"])
            x["state"]["contract_digest"]=x["contract"]["mission_contract_digest"];x["state"]["mission_state_digest"]=mods[0].state_digest(x["state"]);x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
            refuse("issuer_substitution",lambda:receipt_check(mods,x,reply,pol,prev,index,local),"HOLD:r58_issuer")
        put(out/("r53-"+mode)/("r58-use-%02d.json"%index),dict(index=index,receipt_sha256=ev["sha256"],checkpoint_tip=reply["checkpoint_tip"],result=checked,refusals=faults))
        prev=ev["sha256"];index+=1;prior=ev
        return reply
    old.request=wrapped
    old.worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head)
    need(index==10,"HOLD:r58_use_count")
def audit_mode(repo,root,out,mode):
    mods=runtime(root);t,m,l,n=mods;d=out/("r53-"+mode);sv=out/("r57-service-"+mode)
    anchor=read(out/("supervisor-anchor-"+mode+".json"))["anchor"];bd=read(sv/"binding.json")
    pol=policy(bd["scope"],anchor,bd["head"],mode)
    data=(sv/"r58-contracts.jsonl").read_bytes();es=[json.loads(x) for x in data.splitlines()]
    need(len(es)==10 and data==b"".join(raw(e) for e in es),"r58_contract_domain")
    prev="0"*64;prior=None;probe=None;issues=renewals=revocations=expiries=0;positive=0;refusal_count=0
    for i,e in enumerate(es):
        row=read(d/("checkpoint-%02d.json"%i));use=read(d/("r58-use-%02d.json"%i));reply=row["verify"]
        need(e==reply["r58_contract_receipt"] and use["receipt_sha256"]==e["sha256"] and use["checkpoint_tip"]==reply["checkpoint_tip"] and use["index"]==i,"r58_exact_worker_receipt")
        local=use["result"]["local_clock"];checked=receipt_check(mods,e,reply,pol,prev,i,local)
        need(checked==use["result"] and local["boot_after_ns"]<=row["last"]["boot_before_ns"],"r58_local_use_reconstruction")
        c,s=e["contract"],e["state"];at=e["observed"]["wall_ms"]
        if i==0:
            a,b=make_contract(t,m,pol,"primary",at,min(at+120000,pol["wall_deadline_ms"]))
            need(c==a and s==b and e["action"]=="issue" and e["command"] is None,"r58_issue_reconstruction");issues+=1
        elif i==2:
            oc,os0=prior["contract"],prior["state"];cmd=e["command"];expiry=min(at+180000,pol["wall_deadline_ms"])
            want=m.build_mission_command(contract=oc,state=os0,actor_id=ISSUER,actor_role=ROLE,command="renew",reason="fixed scoped research lifecycle transition",issued_at_ms=at,payload=dict(policy_sha256=pin(pol),checkpoint_tip=e["checkpoint_tip"],requested_expiry_ms=expiry))
            a=l.build_successor_mission_contract(parent_contract=oc,parent_state=os0,renewal_command=want,created_at_ms=at,valid_from_ms=at,expires_at_ms=expiry)
            b=l.build_successor_mission_state(parent_state=os0,successor_contract=a,now_ms=at)
            need(c==a and s==b and cmd==want and e["action"]=="renew" and c["parent_contract_digest"]==oc["mission_contract_digest"] and s["predecessor_state_digest"]==os0["mission_state_digest"],"r58_renewal_reconstruction")
            need([x["case"] for x in e["refusals"]]==["forged_actor_with_valid_digest","stale_state","resource_increase"] and [x["case"] for x in use["refusals"]]==["old_receipt","authority_promotion","issuer_substitution"],"r58_renewal_refusals");renewals+=1;refusal_count+=6
        elif i==9:
            cmd=m.build_mission_command(contract=prior["contract"],state=prior["state"],actor_id=ISSUER,actor_role=ROLE,command="terminate",reason="fixed research invocation closure",issued_at_ms=at,payload=dict(policy_sha256=pin(pol),checkpoint_tip=e["checkpoint_tip"]))
            decision=l.evaluate_mission_lifecycle(contract=prior["contract"],state=prior["state"],now_ms=at,command=cmd)
            b=l.apply_mission_decision(contract=prior["contract"],state=prior["state"],decision=decision)["result_state"]
            need(c==prior["contract"] and s==b and cmd==e["command"] and decision==e["decision"] and e["action"]=="revoke" and s["lifecycle_state"]=="terminated" and not checked["contract_condition_met"],"r58_revocation_reconstruction");revocations+=1
        else:need(c==prior["contract"] and s==prior["state"] and e["action"]=="observe" and e["command"] is None and e["decision"] is None,"r58_state_retention")
        if i==5:
            probe=e["expiry_probe"];a,b=make_contract(t,m,pol,"expiry-probe",at,min(at+100,pol["wall_deadline_ms"]))
            need(probe["contract"]==a and probe["state"]==b and probe["clock_window"]=="IN_WINDOW" and probe["action"]=="issue","r58_expiry_probe_issue")
        elif i==6:
            x=e["expiry_probe"];decision=l.evaluate_mission_lifecycle(contract=probe["contract"],state=probe["state"],now_ms=at)
            b=l.apply_mission_decision(contract=probe["contract"],state=probe["state"],decision=decision)["result_state"]
            need(x["contract"]==probe["contract"] and x["decision"]==decision and x["state"]==b and x["clock_window"]=="EXPIRED" and b["lifecycle_state"]=="renewal_required","r58_expiry_reconstruction");expiries+=1
        else:need(e["expiry_probe"] is None,"r58_probe_domain")
        if i==0:need(use["refusals"]==[dict(case="private_contract_uid_denial",reason="PermissionError")]*3,"r58_uid_denials");refusal_count+=3
        elif i!=2:need(use["refusals"]==[] and e["refusals"]==[],"r58_refusal_domain")
        positive+=int(checked["contract_condition_met"]);prev=e["sha256"];prior=e
    need((issues,renewals,revocations,expiries,positive,refusal_count)==(1,1,1,1,9,9),"r58_positive_domain")
    return dict(issues=issues,renewals=renewals,revocations=revocations,expiries=expiries,positive_contract_observations=positive,refusals=refusal_count,receipt_tip=prev,contract_chain_sha256=h(data),scope=bd["scope"],final_lifecycle_state="terminated")
def finish(repo,root,out):
    pa=read(out/"r58-parent-audit.json");need(pa["members"]==326 and pa["exact_git_bytes"] is True,"r58_parent_audit")
    obstruction=read(out/"r58-r1-obstruction.json")
    need(obstruction["members"]==31 and obstruction["exact_git_bytes"] is True and obstruction["native_contract_evaluation_not_reached"] is True,"r58_r2_obstruction")
    for mode in ("normal","optimized"):
        b=read(out/("r58-r2-bootstrap-"+mode+".json"))
        need(b["mode"]==mode and b["boot_id"]==boot() and b["isolated"] is True and b["fixed_bootstrap"] is True and b["common_service"]=="research/minimal_core/r52/common_service.py","r58_r2_bootstrap_evidence")
    native=read(out/"r57-independent-result.json")
    need(native["independent_runner_certified"] is True and native["independent_checkpoints"]==20,"r58_native_checkpoint_base")
    stats={m:audit_mode(repo,root,out,m) for m in ("normal","optimized")}
    need(stats["normal"]["scope"]!=stats["optimized"]["scope"],"r58_distinct_scopes")
    put(out/"r58-result.json",dict(status="R58_R2_BOUNDED_NATIVE_RESEARCH_CONTRACT_SANDBOX_PASS",independent_runner_certified=False,
        source_main=ROOT_SHA,fresh_boot=boot(),mode_stats=stats,native_checkpoint_mode_stats=native["mode_stats"],
        r1_obstruction_revalidated=True,fixed_native_bootstrap_verified=True,genuine_native_contract_api=True,local_live_contract_condition_constructed=True,positive_contract_observations=18,
        actual_issues=2,actual_renewals=2,actual_revocations=2,actual_expiry_observations=2,refusal_checks=18,
        research_issuer_uid_separated=True,research_issuer_policy_bound=True,production_issuer_authenticated=False,
        historical_native_contract_unchanged=True,production_contract_renewed=False,production_clock_validated=False,
        production_resource_policy="HOLD",current_native_execution_eligibility="HOLD",authority=False,execution_permission=False,native_reservation=False,
        new_lineage_no_historical_authority_transfer=True,contract_validity_not_effect_authority=True))

R1_COMMIT="bc0cc292941d1597e0ec25a0083882cd0c03f591"
R1_TESTED="15cb0fa76ec1d5157cbb1cd8f14be079bc8c0838"
R1_PATH="research/minimal_core/evidence/integration/central-core-native-r21-r58-r1-48778889328-1/"
R1_ZIP="4f0e7938b4a46de3c70592e06b03ef62566dd740e74ffae8035613a9a0268cac"
def prior_failure(repo,archive,out):
    d=repo/R1_PATH;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="b08f26f7ba3d66dbdb243692cb9b883de64aaa52","r58_r1_receipt")
    need(v["status"]=="R58_R1_SANDBOX_HOLD" and v["run_id"]=="48778889328" and v["tested_head"]==R1_TESTED and v["runner"]=="GitHub Actions 1000448315" and v["independent_runner_certified"] is False and v["authority"] is False and v["execution_permission"] is False,"r58_r1_obstruction_scope")
    need(h(archive.read_bytes())==R1_ZIP,"r58_r1_archive")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==31 and set(ns)==set(v["files"]) and z.testzip() is None,"r58_r1_members")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"r58_r1_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",R1_COMMIT+":"+R1_PATH+n),"r58_r1_bytes:"+n)
        needle=b'ModuleNotFoundError("No module named \'common_service\'")'
        for mode in ("normal","optimized"):
            log=z.read(mode+".log")
            meter=json.loads(z.read("r57-service-"+mode+"/meter.json"))
            need(needle in log and b"ValueError: r57_service_ready" in log and meter["service_exit"]==1 and meter["native_cpu_usec"] is None and meter["total_cpu_usec"] is None,"r58_r1_startup_failure:"+mode)
        need(z.read("normal.log")==z.read("optimized.log") and z.read("mode-exit-codes.txt")==b"normal=1 optimized=1 cpu=0 wall=0 nonzero=0\n","r58_r1_failure_domain")
        need(not any("r58-contracts.jsonl" in n or "r58-use-" in n or n=="r58-result.json" for n in ns),"r58_r1_no_positive_claim")
    git(repo,"merge-base","--is-ancestor",R1_COMMIT,os.environ["GITHUB_SHA"])
    put(out/"r58-r1-obstruction.json",dict(members=31,crc=True,archive_sha256=R1_ZIP,exact_git_bytes=True,failed_modes=["normal","optimized"],obstruction="ModuleNotFoundError: common_service",secondary="r57_service_ready",native_contract_evaluation_not_reached=True,authority=False,execution_permission=False))
def bootstrap(root,out,mode):
    need(mode in ("normal","optimized") and bool(sys.flags.optimize)==(mode=="optimized"),"r58_r2_bootstrap_mode")
    mods=runtime(root)
    import common_service
    row=dict(mode=mode,boot_id=boot(),isolated=sys.flags.isolated==1,modules=[Path(x.__file__).resolve().relative_to(root.resolve()).as_posix() for x in mods],
        common_service=Path(common_service.__file__).resolve().relative_to(root.resolve()).as_posix(),fixed_bootstrap=True,authority=False,execution_permission=False)
    need(row["isolated"] and row["common_service"]=="research/minimal_core/r52/common_service.py" and len(row["modules"])==4,"r58_r2_bootstrap")
    put(out/("r58-r2-bootstrap-"+mode+".json"),row)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="prior-failure":prior_failure(*map(Path,sys.argv[2:]))
    elif op=="bootstrap":bootstrap(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4])
    elif op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
