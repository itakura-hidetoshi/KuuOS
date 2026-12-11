"""R59: join live local clock, resource and scoped research operation authority.
The protected supervisor policy admits only one fixed read-only operation.
A positive observation is not a bearer token; R60 must requalify at use.
No production authority, external clock authority, or arbitrary dispatch.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,select,signal,socket,struct,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r58-r2-independent-48781647828-1/"
PIN="787f983217ad2c927d7f36381788bdac41938d5f"
TESTED="ff90ad7428caef0aa8dfba579a778872bc8d203c"
ZIP="1ab55da9f82e5bc8281f5769e476ced83335c2633ab052cb4083da189c8c70fa"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
BOOT="6344876b-3e7c-475a-89db-9be68d38998e"
RUNNER="GitHub Actions 1000448323"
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
POLICY_PATH=DIR+"r59_scoped_research_operation_policy.json"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
POLICY=dict(schema="r59-fixed-scoped-research-operation-policy-v1",operation=OP,object="same_invocation_root_owned_checkpoint",
    permitted_checkpoint_records=9,issuer="R59_FIXED_CI_SUPERVISOR",principal="same_confirmed_unprivileged_native_root",
    cpu_demand_usec=100000,elapsed_demand_ns=100000000,clock_guard_ns=100000000,supervisor_cpu_reserve_usec=5000000,
    service_cpu_limit_usec=10000000,authority_scope="local_non_effect_read_only_research",qualification_is_not_bearer_token=True,recheck_at_use=True,
    external_effects_allowed=False,arbitrary_path_allowed=False,network_allowed=False,shell_allowed=False,production_authority=False,execution_permission=False)
def base(repo):return mod(repo,"r58_bounded_native_research_contract_r2")
def fixed_policy(repo):
    b=(repo/POLICY_PATH).read_bytes()
    need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==POLICY_BLOB and b==raw(POLICY),"HOLD:r59_policy_pin")
    return dict(POLICY)
def parent_bytes(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="f167b38b3bbdf9ce41f450250e1e368bddcec90f","r59_parent_receipt")
    need(v["status"]=="R58_R2_BOUNDED_NATIVE_RESEARCH_CONTRACT_INDEPENDENT_PASS" and v["run_id"]=="48781647828" and v["tested_head"]==TESTED and v["independent_boot"]==BOOT and v["runner"]==RUNNER and v["independent_runner_certified"] is True and v["independent_contract_receipts"]==20 and v["independent_positive_contract_observations"]==18 and v["additional_fixture_refusals"]==20 and v["prior_refusal_records_revalidated"]==18 and v["authority"] is False and v["execution_permission"] is False,"r59_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and h(archive.read_bytes())==ZIP,"r59_parent_archive")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==356 and set(names)==set(v["files"]) and z.testzip() is None,"r59_parent_members")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"r59_parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r59_parent_bytes:"+n)
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    fixed_policy(repo)
    put(out/"r59-parent-bytes.json",dict(members=356,crc=True,archive_sha256=ZIP,exact_git_bytes=True,authority=False,execution_permission=False))
def parent_audit(repo,root,out):
    a=mod(repo,"r58_bounded_native_research_contract_independent").audit(repo,root,repo/P,TESTED);v=read(repo/P/"receipt.json")
    b=read(out/"r59-parent-bytes.json")
    need(a==v["independent_audit"] and a["boot"]==BOOT and b["members"]==356 and b["exact_git_bytes"] is True,"r59_parent_reconstruction")
    put(out/"r59-parent-audit.json",dict(**b,contract_receipts=20,positive_contract_observations=18,prior_refusals=18,additional_fixture_refusals=20,policy_blob=POLICY_BLOB))
def deps(repo,root):
    b=base(repo);native=b.runtime(root)
    return b,native,mod(repo,"r38_native_clock_window"),modules(repo)
def subject(pol,head,mode,v,reply,peer,issuer_pid):
    return dict(schema="r59-scoped-operation-subject-v1",policy_blob=POLICY_BLOB,policy_sha256=pin(pol),
        issuer=pol["issuer"],operation=pol["operation"],object=pol["object"],head=head,mode=mode,scope=v["scope"],
        peer_pid=peer["peer_pid"],peer_uid=peer["peer_uid"],service_pid=issuer_pid,
        context=v["context"],store_id=reply["store_id"],checkpoint_tip=reply["checkpoint_tip"],
        request_sha256=pin(v),contract_receipt_sha256=reply["r58_contract_receipt"]["sha256"],authority_scope=pol["authority_scope"])
def service_sample(j,scope,pid,uid,supervisor):
    lo=now();first=identity(j,scope,pid,uid,supervisor)
    group=Path("/sys/fs/cgroup")/scope["cgroup"];v={}
    for line in (group/"cpu.stat").read_text().splitlines():
        k,n=line.split();need(k not in v and n.isdecimal(),"HOLD:r59_cpu_stat");v[k]=int(n)
    last=identity(j,scope,pid,uid,supervisor);hi=now()
    need(first["scope"]==last["scope"]==scope,"HOLD:r59_service_scope")
    s=dict(schema="r39-live-cgroup-prefix-v1",**scope,boot_before_ns=lo,boot_after_ns=hi,
        cpu={k:v[k] for k in ("usage_usec","user_usec","system_usec")},root_owned_group=True,terminal_receipt=False)
    j.check_sample(s);return s
def evaluate(ds,pol,anchor,head,mode,v,reply,auth,a,z,s,service_cpu,operation,expected):
    b,native,clock,core=ds;old,pub,cust,ind,r,p,j,g,q,k,c=core;t,m,l,n=native
    need(raw(pol)==raw(POLICY),"HOLD:r59_policy_pin")
    need(operation==pol["operation"],"HOLD:r59_operation")
    need(reply["op"]=="verify" and reply["ok"] is True and v["op"]=="verify" and expected==v["expected"]==reply["checkpoint_tip"],"HOLD:r59_checkpoint_tip")
    scope=v["scope"];e=reply["r58_contract_receipt"]
    need(type(auth["peer_uid"]) is int and auth["peer_uid"]>0 and auth["peer_pid"]==scope["root_identity"]["pid"] and auth["service_pid"]==reply["first"]["service_pid"]==reply["last"]["service_pid"] and auth["service_pid"] not in (scope["root_identity"]["pid"],scope["worker_identity"]["pid"]),"HOLD:r59_principal")
    peer=dict(peer_pid=auth["peer_pid"],peer_uid=auth["peer_uid"])
    need(auth==subject(pol,head,mode,v,reply,peer,auth["service_pid"]) and reply["first"]["scope"]==reply["last"]["scope"]==scope and reply["first"]["peer_pid"]==reply["last"]["peer_pid"]==auth["peer_pid"] and reply["first"]["peer_uid"]==reply["last"]["peer_uid"]==auth["peer_uid"],"HOLD:r59_subject")
    need(e["sha256"]==pin({n:x for n,x in e.items() if n!="sha256"}) and e["checkpoint_tip"]==expected and e["context"]==v["context"]==reply["context"] and e["policy"]==b.policy(scope,anchor,head,mode) and e["store_id"]==reply["store_id"] and e["index"]+1==reply["records"],"HOLD:r59_contract_binding")
    need(e["authority"] is False and e["execution_permission"] is False and e["production_contract_renewed"] is False,"HOLD:r59_nonpromotion")
    contract=e["contract"];state=e["state"];b.contract_check(t,m,e["policy"],contract,state)
    rb=bytes.fromhex(v["reservation"]);qb=bytes.fromhex(v["qualification"])
    snap=k.snapshot(r,p,j,g,q,reply["store_id"],rb,qb)
    need(snap==reply["snapshot"] and snap["store_id"]==auth["store_id"],"HOLD:r59_pair_binding")
    rec=r.replay(p,j,rb,snap["reservation_tip"]);src=q.source(r,p,j,rb,snap["reservation_tip"]);qs=q.replay(r,p,j,g,src,qb,snap["qualification_tip"])
    need(rec["state"]["scope"]==scope and rec["state"]["anchor"]==anchor,"HOLD:r59_journal_scope")
    j.check_sample(s);need(r.domain(s)==scope,"HOLD:r59_sample_scope")
    need(reply["last"]["observed_ns"]<=e["observed"]["boot_before_ns"]<=e["observed"]["boot_after_ns"]<=a["boot_before_ns"]<=a["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"]<=z["boot_before_ns"],"HOLD:r59_sample_interval")
    clock.compare(anchor["start"],a);delta=clock.compare(a,z)
    need(a["boot_id"]==z["boot_id"]==scope["boot_id"] and type(service_cpu) is int and service_cpu>=0,"HOLD:r59_clock_scope")
    demand=p.demand(pol["cpu_demand_usec"],pol["elapsed_demand_ns"])
    resource=p.evaluate(p.policy_bytes(),anchor,s,demand);active=rec["state"]["active"]
    reasons=[];diag=None;resid=None
    if reply["records"]!=pol["permitted_checkpoint_records"]:reasons.append("OPERATION_STAGE_NOT_PERMITTED")
    if state["lifecycle_state"]!="active" or e["contract_condition_met"] is not True:reasons.append("CONTRACT_INACTIVE")
    windows=[clock.classify(contract,x) for x in (a,z)]
    if windows!=["IN_WINDOW","IN_WINDOW"] or z["wall_ns"]+clock.GUARD_NS+pol["elapsed_demand_ns"]>=contract["expires_at_ms"]*clock.NS:reasons.append("CLOCK_WINDOW_NOT_GUARDED")
    if active is None:reasons.append("NO_OPEN_RESERVATION")
    else:
        resid=active["id"];entry=qs["state"]["entries"].get(resid)
        if entry is None or entry["status"]!="OPEN_DIAGNOSTIC":reasons.append("DIAGNOSTIC_NOT_OPEN")
        else:
            try:diag=g.evaluate(r,p,j,rec,entry["window"],s)
            except g.Hold as exc:
                need(str(exc) in ("HOLD:r47_window_expired","HOLD:r47_reservation_exhausted","HOLD:r47_resource_headroom"),"r59_unexpected_diagnostic:"+str(exc))
                reasons.append(str(exc))
            if diag is not None and (diag["accounting"]["unused"]["cpu_usec"]<pol["cpu_demand_usec"] or diag["accounting"]["unused"]["elapsed_ns"]<pol["elapsed_demand_ns"] or s["boot_after_ns"]+pol["elapsed_demand_ns"]>=entry["window"]["expires_ns"]):
                reasons.append("RESERVATION_INSUFFICIENT_FOR_OPERATION")
    total_cpu_upper=s["cpu"]["usage_usec"]+pol["service_cpu_limit_usec"]+pol["supervisor_cpu_reserve_usec"]+pol["cpu_demand_usec"]+p.CPU_FLOOR
    if resource["numerical_headroom_observed"] is not True or total_cpu_upper>p.CPU or service_cpu>pol["service_cpu_limit_usec"]:reasons.append("RESOURCE_POLICY_INSUFFICIENT")
    return dict(schema="r59-joined-research-operation-qualification-v1",subject=auth,contract_digest=contract["mission_contract_digest"],
        contract_state_digest=state["mission_state_digest"],reservation_id=resid,qualification_tip=snap["qualification_tip"],reservation_tip=snap["reservation_tip"],
        clock_first=a,clock_last=z,clock_windows=windows,clock_delta=delta,resource_sample=s,resource=resource,diagnostic=diag,
        service_cpu_usec=service_cpu,prospective_cpu_with_reserved_overheads_usec=total_cpu_upper,
        scoped_research_operation_eligible=not reasons,status="ELIGIBLE_FIXED_LOCAL_READ_AT_SAMPLE" if not reasons else "HOLD",obstructions=reasons,
        actual_read_operation_executed=False,qualification_is_not_bearer_token=True,requires_fresh_qualification_at_use=True,
        local_clock_guard_only=True,external_time_authority_verified=False,production_clock_validated=False,production_resource_policy="HOLD",
        production_contract_renewed=False,production_issuer_authenticated=False,current_native_execution_eligibility="HOLD",authority=False,execution_permission=False)
def observe_gate(ds,pol,anchor,head,mode,v,reply,pid,uid,supervisor):
    j=ds[3][6];clock=ds[2]
    peer=identity(j,v["scope"],pid,uid,supervisor);auth=subject(pol,head,mode,v,reply,peer,os.getpid())
    a=clock.sample();s=service_sample(j,v["scope"],pid,uid,supervisor);z=clock.sample()
    x=evaluate(ds,pol,anchor,head,mode,v,reply,auth,a,z,s,time.process_time_ns()//1000,OP,v["expected"])
    need(x["scoped_research_operation_eligible"]==(reply["records"]==9),"r59_positive_stage:"+str(x["obstructions"]))
    return x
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
    ds=deps(repo,root);series=ds[0].Series(root,private,anchor,mode,head);pol=fixed_policy(repo)
    old,pub,cust,ind,r,p,j,g,q,k,c=ds[3]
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
                        reply["r59_qualification"]=observe_gate(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor)
                        with (private/"r59-qualification.jsonl").open("ab") as f:f.write(raw(reply["r59_qualification"]));f.flush();os.fsync(f.fileno())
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
        except BaseException as exc:print("R59 service:",repr(exc),file=sys.stderr,flush=True);os._exit(1)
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
        for file in ("checkpoint.jsonl","binding.json","service.jsonl","r58-contracts.jsonl","r59-qualification.jsonl"):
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
    old=mod(repo,"r57_live_native_qualification_checkpoint");ds=deps(repo,root);b,mods,clock,core=ds;pol59=fixed_policy(repo);anchor=json.loads(anchor_json);j=core[6]
    request0=old.request;index=0;prev="0"*64;prior=None
    def wrapped(label0,v,pid):
        nonlocal index,prev,prior
        reply=request0(label0,v,pid)
        if not reply["ok"] or reply["op"]!="verify":
            need("r58_contract_receipt" not in reply,"HOLD:r58_unexpected_receipt")
            return reply
        ev=reply["r58_contract_receipt"];pol=b.policy(v["scope"],anchor,head,mode);local=b.stamp()
        checked=b.receipt_check(mods,ev,reply,pol,prev,index,local)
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
            refuse("old_receipt",lambda:b.receipt_check(mods,prior,reply,pol,prior["prev"],prior["index"],local),"HOLD:r58_receipt_binding")
            x=copy.deepcopy(ev);x["execution_permission"]=True;x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
            refuse("authority_promotion",lambda:b.receipt_check(mods,x,reply,pol,prev,index,local),"HOLD:r58_nonpromotion")
            x=copy.deepcopy(ev);x["contract"]["issuer_id"]="forged";x["contract"]["mission_contract_digest"]=mods[0].contract_digest(x["contract"])
            x["state"]["contract_digest"]=x["contract"]["mission_contract_digest"];x["state"]["mission_state_digest"]=mods[0].state_digest(x["state"]);x["sha256"]=pin({k:v for k,v in x.items() if k!="sha256"})
            refuse("issuer_substitution",lambda:b.receipt_check(mods,x,reply,pol,prev,index,local),"HOLD:r58_issuer")
        put(out/("r53-"+mode)/("r58-use-%02d.json"%index),dict(index=index,receipt_sha256=ev["sha256"],checkpoint_tip=reply["checkpoint_tip"],result=checked,refusals=faults))
        observed=reply["r59_qualification"];auth=observed["subject"]
        need(auth["peer_pid"]==os.getpid() and auth["peer_uid"]==os.geteuid() and auth["service_pid"]==int(service_pid),"HOLD:r59_worker_principal")
        exact=evaluate(ds,pol59,anchor,head,mode,v,reply,auth,observed["clock_first"],observed["clock_last"],observed["resource_sample"],observed["service_cpu_usec"],OP,v["expected"])
        need(exact==observed,"HOLD:r59_service_reconstruction")
        a=clock.sample();sample=j.sample(v["scope"]["worker_identity"]["pid"]);z=clock.sample()
        need(observed["clock_last"]["boot_after_ns"]<=a["boot_before_ns"] and observed["resource_sample"]["boot_after_ns"]<=sample["boot_before_ns"] and all(observed["resource_sample"]["cpu"][k]<=sample["cpu"][k] for k in sample["cpu"]),"HOLD:r59_fresh_use")
        current=evaluate(ds,pol59,anchor,head,mode,v,reply,auth,a,z,sample,observed["service_cpu_usec"],OP,v["expected"])
        need(current["scoped_research_operation_eligible"]==observed["scoped_research_operation_eligible"]==(index==8),"r59_current_positive_stage")
        cases=[]
        def reject(name,fn,reason):
            try:fn()
            except ValueError as exc:need(str(exc)==reason,"wrong_r59_refusal:"+name+":"+str(exc));cases.append(dict(case=name,reason=reason))
            else:raise ValueError("unexpected_r59_accept:"+name)
        def test(pol0=pol59,v0=v,auth0=auth,a0=a,z0=z,s0=sample,op=OP,tip=v["expected"],cpu=observed["service_cpu_usec"]):
            return evaluate(ds,pol0,anchor,head,mode,v0,reply,auth0,a0,z0,s0,cpu,op,tip)
        if index==8:
            reject("arbitrary_operation",lambda:test(op="ARBITRARY_READ"),"HOLD:r59_operation")
            reject("policy_substitution",lambda:test(pol0=dict(pol59,network_allowed=True)),"HOLD:r59_policy_pin")
            reject("stale_checkpoint",lambda:test(tip="0"*64),"HOLD:r59_checkpoint_tip")
            reject("foreign_principal",lambda:test(auth0=dict(auth,peer_uid=0)),"HOLD:r59_principal")
            reject("foreign_scope",lambda:test(s0=dict(sample,boot_id="0"*36)),"HOLD:r59_sample_scope")
            reject("stale_clock",lambda:test(a0=observed["clock_first"],s0=sample,z0=observed["clock_last"]),"HOLD:r59_sample_interval")
            x=test(cpu=pol59["service_cpu_limit_usec"]+1)
            need(x["scoped_research_operation_eligible"] is False and "RESOURCE_POLICY_INSUFFICIENT" in x["obstructions"],"r59_overhead_refusal")
            cases.append(dict(case="service_budget_exceeded",reason="RESOURCE_POLICY_INSUFFICIENT"))
            x=copy.deepcopy(sample);x["cpu"]["usage_usec"]=180000000
            y=test(s0=x);need(y["scoped_research_operation_eligible"] is False and "RESOURCE_POLICY_INSUFFICIENT" in y["obstructions"],"r59_cpu_refusal")
            cases.append(dict(case="cpu_exhausted",reason="RESOURCE_POLICY_INSUFFICIENT"))
        put(out/("r53-"+mode)/("r59-use-%02d.json"%index),dict(index=index,service_qualification_sha256=pin(observed),current=current,refusals=cases,fixture_refusals_only=True))
        prev=ev["sha256"];index+=1;prior=ev
        return reply
    old.request=wrapped
    old.worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head)
    need(index==10,"HOLD:r58_use_count")
def finish(repo,root,out):
    pa=read(out/"r59-parent-audit.json");need(pa["members"]==356 and pa["exact_git_bytes"] is True and pa["policy_blob"]==POLICY_BLOB,"r59_parent")
    prior=read(out/"r58-independent-result.json");need(prior["independent_runner_certified"] is True and prior["independent_contract_receipts"]==20,"r59_native_base")
    ds=deps(repo,root);pol=fixed_policy(repo);stats={};head=os.environ["GITHUB_SHA"]
    old,pub,cust,ind,r,p,j,g,q,k,c=ds[3]
    for mode in ("normal","optimized"):
        d=out/("r53-"+mode);sv=out/("r57-service-"+mode);anchor=read(out/("supervisor-anchor-"+mode+".json"))["anchor"];bd=read(sv/"binding.json")
        need(bd["head"]==head and bd["mode"]==mode and bd["scope"]["boot_id"]==boot()!=BOOT,"r59_live_binding")
        data=(sv/"r59-qualification.jsonl").read_bytes();records=[json.loads(x) for x in data.splitlines()]
        need(len(records)==10 and data==b"".join(raw(x) for x in records),"r59_chain_domain")
        rb=(d/"reservation.jsonl").read_bytes().splitlines(keepends=True);qb=(d/"qualification.jsonl").read_bytes().splitlines(keepends=True)
        meter=read(sv/"meter.json");positive=0;faults=0;statuses=[];last=None
        for i,(nr,nq) in enumerate(STAGES):
            row=read(d/("checkpoint-%02d.json"%i));reply=row["verify"];u=read(d/("r59-use-%02d.json"%i))
            v=dict(op="verify",scope=bd["scope"],expected=reply["checkpoint_tip"],reservation=b"".join(rb[:nr]).hex(),qualification=b"".join(qb[:nq]).hex(),context=row["context"])
            obs=reply["r59_qualification"];cur=u["current"];need(obs==records[i] and u["index"]==i and u["service_qualification_sha256"]==pin(obs),"r59_exact_receipts")
            for x in (obs,cur):
                need(x["subject"]==obs["subject"] and x["subject"]["service_pid"]==meter["service_pid"] and x["subject"]["peer_pid"]==bd["scope"]["root_identity"]["pid"],"r59_subject_join")
                replay=evaluate(ds,pol,anchor,head,mode,v,reply,x["subject"],x["clock_first"],x["clock_last"],x["resource_sample"],x["service_cpu_usec"],OP,v["expected"])
                need(replay==x and row["first"]["boot_after_ns"]<=x["clock_first"]["boot_before_ns"] and x["clock_last"]["boot_after_ns"]<=row["last"]["boot_before_ns"],"r59_reconstruction_interval")
            need(obs["clock_last"]["boot_after_ns"]<=cur["clock_first"]["boot_before_ns"] and all(obs["resource_sample"]["cpu"][k]<=cur["resource_sample"]["cpu"][k] for k in cur["resource_sample"]["cpu"]),"r59_reobserved")
            need(last is None or last["clock_last"]["boot_after_ns"]<=obs["clock_first"]["boot_before_ns"],"r59_monotone")
            need(obs["scoped_research_operation_eligible"]==cur["scoped_research_operation_eligible"]==(i==8),"r59_positive_domain")
            if i==9:need("CONTRACT_INACTIVE" in cur["obstructions"] and "NO_OPEN_RESERVATION" in cur["obstructions"],"r59_revoked")
            if i==8:need([x["case"] for x in u["refusals"]]==["arbitrary_operation","policy_substitution","stale_checkpoint","foreign_principal","foreign_scope","stale_clock","service_budget_exceeded","cpu_exhausted"],"r59_refusal_domain")
            else:need(u["refusals"]==[],"r59_unexpected_refusals")
            faults+=len(u["refusals"]);positive+=int(cur["scoped_research_operation_eligible"]);statuses.append(cur["status"]);last=cur
        need(positive==1 and faults==8 and 0<meter["service_cpu_usec"]<=pol["service_cpu_limit_usec"] and 0<meter["supervisor_cpu_usec"]<=pol["supervisor_cpu_reserve_usec"] and 0<meter["total_cpu_usec"]<=p.CPU and meter["elapsed_ns"]<=p.WALL,"r59_budget_and_domain")
        stats[mode]=dict(scope=bd["scope"],service_observations=10,worker_reobservations=10,eligible_observations=positive,fixture_refusals=faults,statuses=statuses,
            qualification_chain_sha256=h(data),total_cpu_usec=meter["total_cpu_usec"],elapsed_ns=meter["elapsed_ns"],service_cpu_usec=meter["service_cpu_usec"],supervisor_cpu_usec=meter["supervisor_cpu_usec"])
    put(out/"r59-result.json",dict(status="R59_R1_SCOPED_RESEARCH_OPERATION_QUALIFICATION_SANDBOX_PASS",independent_runner_certified=False,
        fresh_boot=boot(),policy_blob=POLICY_BLOB,policy_sha256=pin(pol),mode_stats=stats,
        service_observations=20,worker_reobservations=20,eligible_fixed_local_read_observations=2,fixture_refusals=16,
        scoped_research_authority_policy_bound=True,live_clock_resource_contract_joined=True,read_operation=OP,actual_read_operation_executed=False,
        requalification_required_at_use=True,local_clock_guard_only=True,external_time_authority_verified=False,production_clock_validated=False,
        production_resource_policy="HOLD",production_contract_renewed=False,production_issuer_authenticated=False,current_native_execution_eligibility="HOLD",
        authority=False,execution_permission=False,native_reservation=False,production_activation=False))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent-bytes":parent_bytes(*map(Path,sys.argv[2:]))
    elif op=="parent-audit":parent_audit(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
