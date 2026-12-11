"""R60: at-use scoped local checkpoint digest execution and reobservation.
Only the fixed R59 read operation is dispatched, by the protected CI service.
No arbitrary path, shell, network, production grant, or cross-host exactly-once claim.
An append-only consumed intent prevents retries within the live service.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,select,signal,socket,struct,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r59-r1-independent-48785309017-1/"
PIN="b5fc0bf6fefdeea1392202ac487a7a77161932c1"
TESTED="ab0fd38979c4506b1af4768e180b89b3081e1cb6"
ZIP="f9f6bb5c57e28212ae251050bac18de6a8fd82720667993887b5a4ae2f77da6e"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
BOOT="3042d6aa-b19c-4ec0-a8b4-a2aae00536e9"
RUNNER="GitHub Actions 1000448347"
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
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="42b770e4a940dc39b36ed22f103fad0463a9254f","r60_parent_receipt")
    need(v["status"]=="R59_R1_SCOPED_RESEARCH_OPERATION_QUALIFICATION_INDEPENDENT_PASS" and v["run_id"]=="48785309017" and v["tested_head"]==TESTED and v["independent_boot"]==BOOT and v["runner"]==RUNNER and v["independent_runner_certified"] is True and v["independent_service_observations"]==v["independent_worker_reobservations"]==20 and v["independent_eligible_fixed_local_read_observations"]==2 and v["prior_refusals_rederived"]==16 and v["additional_fixture_refusals"]==20 and v["actual_read_operation_executed"] is False and v["authority"] is False and v["execution_permission"] is False,"r60_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and h(archive.read_bytes())==ZIP,"r60_parent_archive")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==384 and set(names)==set(v["files"]) and z.testzip() is None,"r60_parent_members")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"r60_parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r60_parent_bytes:"+n)
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    fixed_policy(repo)
    put(out/"r60-parent-bytes.json",dict(members=384,crc=True,archive_sha256=ZIP,exact_git_bytes=True,authority=False,execution_permission=False))
def parent_audit(repo,root,out):
    a=mod(repo,"r59_scoped_research_operation_qualification_independent").audit(repo,root,repo/P,TESTED);v=read(repo/P/"receipt.json");b=read(out/"r60-parent-bytes.json")
    need(a==v["independent_audit"] and a["boot"]==BOOT and b["members"]==384 and b["exact_git_bytes"] is True,"r60_parent_reconstruction")
    put(out/"r60-parent-audit.json",dict(**b,eligible_observations=2,service_observations=20,worker_reobservations=20,prior_refusals=16,additional_fixture_refusals=20,policy_blob=POLICY_BLOB))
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
def execution_request(reply):
    return dict(op="r60_execute",operation=OP,expected=reply["checkpoint_tip"],store_id=reply["store_id"],
        context=reply["context"],observation_sha256=pin(reply["r59_qualification"]))
def descriptor(fd,path):
    import stat
    a=os.fstat(fd);b=path.stat(follow_symlinks=False)
    need(stat.S_ISREG(a.st_mode) and a.st_uid==0 and stat.S_IMODE(a.st_mode)==0o600 and a.st_nlink==1 and (a.st_dev,a.st_ino)==(b.st_dev,b.st_ino),"HOLD:r60_object_identity")
    return dict(device=a.st_dev,inode=a.st_ino,bytes=a.st_size,uid=a.st_uid,mode=stat.S_IMODE(a.st_mode),mtime_ns=a.st_mtime_ns)
def read_digest(fd,maximum):
    # This is the actual fixed read operation; no supplied pathname or callback.
    os.lseek(fd,0,os.SEEK_SET);sha=hashlib.sha256();count=0
    while True:
        b=os.read(fd,65536)
        if not b:break
        count+=len(b);need(count<=maximum,"HOLD:r60_read_size")
        sha.update(b)
    return dict(bytes=count,sha256=sha.hexdigest())
def fresh(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor):
    j=ds[3][6];clock=ds[2]
    peer=identity(j,v["scope"],pid,who,supervisor);auth=subject(pol,head,mode,v,reply,peer,os.getpid())
    a=clock.sample();s=service_sample(j,v["scope"],pid,who,supervisor);z=clock.sample()
    return evaluate(ds,pol,anchor,head,mode,v,reply,auth,a,z,s,time.process_time_ns()//1000,OP,v["expected"])
def append_event(path,kind,payload):
    old=path.read_bytes() if path.exists() else b""
    es=[json.loads(x) for x in old.splitlines()]
    need(old==b"".join(raw(x) for x in es) and len(es)<20,"HOLD:r60_intent_log")
    e=dict(schema="r60-execution-journal-v1",seq=len(es),prev=es[-1]["sha256"] if es else "0"*64,kind=kind,payload=payload)
    e=dict(**e,sha256=pin(e));flags=os.O_WRONLY|os.O_APPEND|os.O_NOFOLLOW|os.O_CLOEXEC
    if not es:flags|=os.O_CREAT|os.O_EXCL
    fd=os.open(path,flags,0o600)
    try:
        need(os.fstat(fd).st_uid==0,"HOLD:r60_intent_uid")
        b=raw(e)
        while b:
            n=os.write(fd,b);need(n>0,"HOLD:r60_intent_write");b=b[n:]
        os.fsync(fd)
    finally:os.close(fd)
    if not es:
        fd=os.open(path.parent,os.O_RDONLY|os.O_DIRECTORY)
        try:os.fsync(fd)
        finally:os.close(fd)
    return e
def dispatch(ds,pol,anchor,head,mode,req,latest,store,private,pid,who,supervisor,uid):
    need(who==uid and type(req) is dict and set(req)=={"op","operation","expected","store_id","context","observation_sha256"},"HOLD:r60_request_domain")
    need(req["op"]=="r60_execute" and req["operation"]==OP,"HOLD:r60_operation")
    need(latest is not None and store is not None,"HOLD:r60_no_current_observation")
    v,reply=latest;scope=v["scope"];j=ds[3][6]
    need(pid==scope["root_identity"]["pid"],"HOLD:r60_principal")
    identity(j,scope,pid,who,supervisor)
    need(req==execution_request(reply),"HOLD:r60_request_binding")
    need(reply["r59_qualification"]["scoped_research_operation_eligible"] is True and reply["records"]==pol["permitted_checkpoint_records"],"HOLD:r60_not_eligible")
    journal=private/"r60-execution.jsonl"
    need(not journal.exists(),"HOLD:r60_consumed_intent")
    old,pub,cust,ind,r,p,j,g,q,k,c=ds[3];clock=ds[2]
    rb=bytes.fromhex(v["reservation"]);qb=bytes.fromhex(v["qualification"])
    fd=store._open(readonly=True)
    try:
        meta=descriptor(fd,store.path);baseline=store._read(fd)
        st,snap=k.audit(r,p,j,g,q,store.id,baseline,rb,qb,req["expected"])
        need(st["next_seq"]==9 and st["latest"]==snap==reply["snapshot"] and meta["bytes"]==len(baseline),"HOLD:r60_current_object")
        initial=fresh(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor)
        need(initial["scoped_research_operation_eligible"],"HOLD:r60_initial_requalification")
        intent=append_event(journal,"INTENT_CONSUMED",dict(request_sha256=pin(req),subject=initial["subject"],initial_qualification_sha256=pin(initial),
            checkpoint_tip=req["expected"],store_id=store.id,object=meta,operation=OP,authority_scope=pol["authority_scope"]))
        # Once intent is persisted, never retry a failed or uncertain read.
        try:
            pre=fresh(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor)
            need(pre["scoped_research_operation_eligible"] and pre["subject"]==initial["subject"],"HOLD:r60_at_use_requalification")
            first=clock.sample();cpu0=time.process_time_ns()
            result=read_digest(fd,k.MAX)
            cpu1=time.process_time_ns();last=clock.sample()
            used_cpu=(cpu1-cpu0+999)//1000;used_elapsed=last["boot_after_ns"]-first["boot_before_ns"]
            need(0<=used_cpu<=pol["cpu_demand_usec"] and 0<=used_elapsed<=pol["elapsed_demand_ns"],"HOLD:r60_operation_budget")
            need(result==dict(bytes=len(baseline),sha256=h(baseline)) and descriptor(fd,store.path)==meta,"HOLD:r60_read_object_changed")
            post=fresh(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor)
            need(post["scoped_research_operation_eligible"] and post["subject"]==pre["subject"],"HOLD:r60_post_requalification")
            need(initial["clock_last"]["boot_after_ns"]<=pre["clock_first"]["boot_before_ns"] and pre["clock_last"]["boot_after_ns"]<=first["boot_before_ns"]<=last["boot_after_ns"]<=post["clock_first"]["boot_before_ns"],"HOLD:r60_dispatch_interval")
            clock.compare(pre["clock_last"],first);clock.compare(first,last);clock.compare(last,post["clock_first"])
            contract=reply["r58_contract_receipt"]["contract"]
            need(clock.classify(contract,first)==clock.classify(contract,last)=="IN_WINDOW","HOLD:r60_dispatch_clock")
            need(all(pre["resource_sample"]["cpu"][n]<=post["resource_sample"]["cpu"][n] for n in pre["resource_sample"]["cpu"]),"HOLD:r60_counter_regression")
            need(store._read(fd)==baseline and descriptor(fd,store.path)==meta,"HOLD:r60_after_bytes")
            payload=dict(request_sha256=pin(req),intent_sha256=intent["sha256"],operation=OP,subject=pre["subject"],object=meta,checkpoint_tip=req["expected"],
                result=result,initial=initial,pre=pre,post=post,read_first=first,read_last=last,operation_cpu_usec=used_cpu,operation_elapsed_ns=used_elapsed,
                actual_read_operation_executed=True,scoped_research_operation_completed=True,raw_bytes_returned=False,checkpoint_unchanged=True,
                authority=False,execution_permission=False,production_activation=False)
            done=append_event(journal,"COMPLETED",payload)
            return dict(ok=True,status="COMPLETED_FIXED_LOCAL_READ",intent=intent,execution=done,authority=False,execution_permission=False)
        except BaseException as exc:
            append_event(journal,"OBSTRUCTION_AFTER_CONSUMED_INTENT",dict(intent_sha256=intent["sha256"],reason=str(exc),retry_permitted=False,operation_completion_unconfirmed=True))
            raise
    finally:os.close(fd)
def service(repo,root,private,label,uid,supervisor,anchor,mode,head,ready):
    ds=deps(repo,root);series=ds[0].Series(root,private,anchor,mode,head);pol=fixed_policy(repo)
    old,pub,cust,ind,r,p,j,g,q,k,c=ds[3]
    path=private/"checkpoint.jsonl";log=private/"service.jsonl";store=None;binding=None;seq=0;latest=None;exec_seq=0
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
                if v.get("op")=="r60_execute":
                    try:ans=dispatch(ds,pol,anchor,head,mode,v,latest,store,private,pid,who,supervisor,uid)
                    except (ValueError,OSError,KeyError,IndexError,TypeError) as exc:ans=dict(ok=False,reason=str(exc),authority=False,execution_permission=False)
                    record=dict(seq=exec_seq,request=v,request_sha256=pin(v),peer_pid=pid,peer_uid=who,reply=ans)
                    with (private/"r60-requests.jsonl").open("ab") as f:f.write(raw(record));f.flush();os.fsync(f.fileno())
                    exec_seq+=1;conn.sendall(raw(ans));continue
                try:
                    reply=handle(v,pid,who)
                    if reply["ok"] and reply["op"]=="commit":latest=None
                    if reply["ok"] and reply["op"]=="verify":
                        reply["r58_contract_receipt"]=series.record(reply)
                        reply["r59_qualification"]=observe_gate(ds,pol,anchor,head,mode,v,reply,pid,who,supervisor)
                        with (private/"r59-qualification.jsonl").open("ab") as f:f.write(raw(reply["r59_qualification"]));f.flush();os.fsync(f.fileno())
                        identity(j,v["scope"],pid,who,supervisor)
                        latest=(v,reply)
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
        except BaseException as exc:print("R60 service:",repr(exc),file=sys.stderr,flush=True);os._exit(1)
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
        for file in ("checkpoint.jsonl","binding.json","service.jsonl","r58-contracts.jsonl","r59-qualification.jsonl","r60-execution.jsonl","r60-requests.jsonl"):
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
    request0=old.request;index=0;prev="0"*64;prior=None;used_request=None
    def wrapped(label0,v,pid):
        nonlocal index,prev,prior,used_request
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
        req=execution_request(reply);attempts=[]
        def send(case,v,reason=None):
            ans=request0(label0,v,pid)
            if reason is None:need(ans["ok"] is True and ans["status"]=="COMPLETED_FIXED_LOCAL_READ","HOLD:r60_dispatch_refused:"+str(ans))
            else:need(ans==dict(ok=False,reason=reason,authority=False,execution_permission=False),"HOLD:r60_wrong_refusal:"+case+":"+str(ans))
            attempts.append(dict(case=case,request=v,reply=ans))
            return ans
        if index==0:send("early_stage",req,"HOLD:r60_not_eligible")
        elif index==8:
            need(current["scoped_research_operation_eligible"] is True,"HOLD:r60_worker_not_qualified")
            send("arbitrary_operation",dict(req,operation="ARBITRARY_READ"),"HOLD:r60_operation")
            send("caller_path",dict(req,path="/not-an-authorized-object"),"HOLD:r60_request_domain")
            send("stale_checkpoint",dict(req,expected="0"*64),"HOLD:r60_request_binding")
            send("wrong_observation",dict(req,observation_sha256="0"*64),"HOLD:r60_request_binding")
            ans=send("execute",req);used_request=req
            payload=ans["execution"]["payload"]
            need(payload["request_sha256"]==pin(req) and payload["subject"]==auth and payload["actual_read_operation_executed"] is True and payload["authority"] is False and payload["execution_permission"] is False,"HOLD:r60_execution_binding")
            aa=clock.sample();ss=j.sample(v["scope"]["worker_identity"]["pid"]);zz=clock.sample()
            after=evaluate(ds,pol59,anchor,head,mode,v,reply,auth,aa,zz,ss,payload["post"]["service_cpu_usec"],OP,v["expected"])
            need(after["scoped_research_operation_eligible"] and payload["post"]["clock_last"]["boot_after_ns"]<=aa["boot_before_ns"] and all(payload["post"]["resource_sample"]["cpu"][k]<=ss["cpu"][k] for k in ss["cpu"]),"HOLD:r60_worker_post")
            send("duplicate_execution",req,"HOLD:r60_consumed_intent")
            put(out/("r53-"+mode)/"r60-execution-use.json",dict(request=req,reply=ans,worker_post=after,attempts=attempts))
        elif index==9:
            send("revoked_contract",req,"HOLD:r60_not_eligible")
            need(used_request is not None,"HOLD:r60_missing_execution")
            send("old_completed_request",used_request,"HOLD:r60_request_binding")
        if index in (0,9):put(out/("r53-"+mode)/("r60-refusal-%02d.json"%index),attempts)
        prev=ev["sha256"];index+=1;prior=ev
        return reply
    old.request=wrapped
    old.worker(repo,root,out,mode,anchor_json,label,service_pid,protected_path,head)
    need(index==10,"HOLD:r58_use_count")
def verify_mode(repo,root,out,head,mode):
    ds=deps(repo,root);pol=fixed_policy(repo);clock=ds[2];_,pub,cust,ind,r,p,j,g,q,k,c=ds[3]
    wd=out/("r53-"+mode);sd=out/("r57-service-"+mode);bd=read(sd/"binding.json");anchor=read(out/("supervisor-anchor-"+mode+".json"))["anchor"]
    data=(sd/"r60-execution.jsonl").read_bytes();es=[json.loads(x) for x in data.splitlines()]
    need(len(es)==2 and data==b"".join(raw(x) for x in es),"r60_execution_domain")
    prev="0"*64
    for i,e in enumerate(es):
        need(e["schema"]=="r60-execution-journal-v1" and e["seq"]==i and e["prev"]==prev and e["sha256"]==pin({k:v for k,v in e.items() if k!="sha256"}),"r60_execution_chain");prev=e["sha256"]
    intent,done=es;need(intent["kind"]=="INTENT_CONSUMED" and done["kind"]=="COMPLETED","r60_completion")
    x=done["payload"];use=read(wd/"r60-execution-use.json");req=use["request"];ans=use["reply"]
    row=read(wd/"checkpoint-08.json");reply=row["verify"];obs=reply["r59_qualification"];auth=obs["subject"]
    need(req==execution_request(reply) and ans==dict(ok=True,status="COMPLETED_FIXED_LOCAL_READ",intent=intent,execution=done,authority=False,execution_permission=False),"r60_exact_receipt")
    rb=(wd/"reservation.jsonl").read_bytes().splitlines(keepends=True);qb=(wd/"qualification.jsonl").read_bytes().splitlines(keepends=True);nr,nq=STAGES[8]
    v=dict(op="verify",scope=bd["scope"],expected=reply["checkpoint_tip"],reservation=b"".join(rb[:nr]).hex(),qualification=b"".join(qb[:nq]).hex(),context=row["context"])
    need(intent["payload"]==dict(request_sha256=pin(req),subject=auth,initial_qualification_sha256=pin(x["initial"]),checkpoint_tip=req["expected"],store_id=req["store_id"],object=x["object"],operation=OP,authority_scope=pol["authority_scope"]),"r60_intent_binding")
    need(x["request_sha256"]==pin(req) and x["intent_sha256"]==intent["sha256"] and x["operation"]==OP and x["subject"]==auth and x["checkpoint_tip"]==req["expected"] and x["actual_read_operation_executed"] is True and x["scoped_research_operation_completed"] is True and x["raw_bytes_returned"] is False and x["checkpoint_unchanged"] is True and x["authority"] is False and x["execution_permission"] is False and x["production_activation"] is False,"r60_result_binding")
    full=(sd/"checkpoint.jsonl").read_bytes().splitlines(keepends=True);need(len(full)==10,"r60_final_checkpoint_count")
    prefix=b"".join(full[:9]);st,snap=k.audit(r,p,j,g,q,req["store_id"],prefix,bytes.fromhex(v["reservation"]),bytes.fromhex(v["qualification"]),req["expected"])
    need(st["latest"]==snap==reply["snapshot"] and st["next_seq"]==9 and x["result"]==dict(bytes=len(prefix),sha256=h(prefix)) and x["object"]["bytes"]==len(prefix) and x["object"]["uid"]==0 and x["object"]["mode"]==0o600 and x["object"]["inode"]>0,"r60_exact_read_bytes")
    gates=[x["initial"],x["pre"],x["post"],use["worker_post"]]
    previous=read(wd/"r59-use-08.json")["current"]
    meter=read(sd/"meter.json")
    for y in gates:
        rebuilt=evaluate(ds,pol,anchor,head,mode,v,reply,y["subject"],y["clock_first"],y["clock_last"],y["resource_sample"],y["service_cpu_usec"],OP,v["expected"])
        need(rebuilt==y and y["subject"]==auth and y["scoped_research_operation_eligible"] is True and y["service_cpu_usec"]<=meter["service_cpu_usec"],"r60_gate_reconstruction")
        need(previous["clock_last"]["boot_after_ns"]<=y["clock_first"]["boot_before_ns"] and all(previous["resource_sample"]["cpu"][n]<=y["resource_sample"]["cpu"][n] for n in previous["resource_sample"]["cpu"]),"r60_gate_monotone");previous=y
    first,last=x["read_first"],x["read_last"]
    need(row["first"]["boot_after_ns"]<=gates[0]["clock_first"]["boot_before_ns"] and gates[1]["clock_last"]["boot_after_ns"]<=first["boot_before_ns"]<=last["boot_after_ns"]<=gates[2]["clock_first"]["boot_before_ns"] and gates[3]["clock_last"]["boot_after_ns"]<=row["last"]["boot_before_ns"],"r60_read_interval")
    clock.compare(gates[1]["clock_last"],first);clock.compare(first,last);clock.compare(last,gates[2]["clock_first"])
    contract=reply["r58_contract_receipt"]["contract"];need(clock.classify(contract,first)==clock.classify(contract,last)=="IN_WINDOW","r60_clock")
    need(type(x["operation_cpu_usec"]) is int and 0<=x["operation_cpu_usec"]<=pol["cpu_demand_usec"] and x["operation_elapsed_ns"]==last["boot_after_ns"]-first["boot_before_ns"] and 0<=x["operation_elapsed_ns"]<=pol["elapsed_demand_ns"],"r60_operation_budget")
    expected=[("early_stage","HOLD:r60_not_eligible"),("arbitrary_operation","HOLD:r60_operation"),("caller_path","HOLD:r60_request_domain"),("stale_checkpoint","HOLD:r60_request_binding"),("wrong_observation","HOLD:r60_request_binding"),("execute",None),("duplicate_execution","HOLD:r60_consumed_intent"),("revoked_contract","HOLD:r60_not_eligible"),("old_completed_request","HOLD:r60_request_binding")]
    attempts=read(wd/"r60-refusal-00.json")+use["attempts"]+read(wd/"r60-refusal-09.json")
    log=(sd/"r60-requests.jsonl").read_bytes();logs=[json.loads(l) for l in log.splitlines()]
    need(len(attempts)==len(logs)==len(expected)==9 and log==b"".join(raw(l) for l in logs),"r60_request_log_domain")
    for i,((name,reason),a,l) in enumerate(zip(expected,attempts,logs)):
        need(a["case"]==name and l==dict(seq=i,request=a["request"],request_sha256=pin(a["request"]),peer_pid=bd["scope"]["root_identity"]["pid"],peer_uid=auth["peer_uid"],reply=a["reply"]),"r60_request_exact")
        need(a["reply"]== (ans if reason is None else dict(ok=False,reason=reason,authority=False,execution_permission=False)),"r60_request_outcome")
    need(attempts[0]["request"]==execution_request(read(wd/"checkpoint-00.json")["verify"]) and attempts[7]["request"]==execution_request(read(wd/"checkpoint-09.json")["verify"]) and attempts[5]["request"]==attempts[6]["request"]==attempts[8]["request"]==req,"r60_replay_inputs")
    need(attempts[1]["request"]==dict(req,operation="ARBITRARY_READ") and attempts[2]["request"]==dict(req,path="/not-an-authorized-object") and attempts[3]["request"]==dict(req,expected="0"*64) and attempts[4]["request"]==dict(req,observation_sha256="0"*64),"r60_negative_inputs")
    end=read(wd/"r59-use-09.json")["current"];need(end["scoped_research_operation_eligible"] is False and "CONTRACT_INACTIVE" in end["obstructions"] and "NO_OPEN_RESERVATION" in end["obstructions"],"r60_terminal_reobservation")
    need(0<meter["total_cpu_usec"]<=p.CPU and 0<meter["elapsed_ns"]<=p.WALL and meter["service_cpu_usec"]<=pol["service_cpu_limit_usec"] and meter["supervisor_cpu_usec"]<=pol["supervisor_cpu_reserve_usec"],"r60_total_budget")
    return dict(scope=bd["scope"],operation=OP,actual_read_operations=1,completed_operations=1,actual_protocol_refusals=8,execution_receipt_sha256=done["sha256"],intent_sha256=intent["sha256"],result=x["result"],
        execution_journal_sha256=h(data),request_log_sha256=h(log),operation_cpu_usec=x["operation_cpu_usec"],operation_elapsed_ns=x["operation_elapsed_ns"],total_cpu_usec=meter["total_cpu_usec"],elapsed_ns=meter["elapsed_ns"],
        service_cpu_usec=meter["service_cpu_usec"],supervisor_cpu_usec=meter["supervisor_cpu_usec"],post_requalification=True,terminal_ineligible=True)
def finish(repo,root,out):
    pa=read(out/"r60-parent-audit.json");need(pa["members"]==384 and pa["exact_git_bytes"] is True and pa["policy_blob"]==POLICY_BLOB,"r60_parent")
    prior=read(out/"r59-independent-result.json");need(prior["independent_runner_certified"] is True and prior["independent_eligible_fixed_local_read_observations"]==2,"r60_r59_base")
    head=os.environ["GITHUB_SHA"];stats={m:verify_mode(repo,root,out,head,m) for m in ("normal","optimized")}
    need(all(x["scope"]["boot_id"]==boot()!=BOOT for x in stats.values()) and stats["normal"]["scope"]!=stats["optimized"]["scope"],"r60_fresh_scope")
    put(out/"r60-result.json",dict(status="R60_R1_SCOPED_NATIVE_READ_EXECUTION_SANDBOX_PASS",independent_runner_certified=False,
        fresh_boot=boot(),policy_blob=POLICY_BLOB,policy_sha256=pin(fixed_policy(repo)),mode_stats=stats,actual_read_operations=2,completed_operations=2,
        actual_protocol_refusals=16,consumed_intents=2,completed_receipts=2,worker_post_reobservations=2,
        scoped_research_operation_execution_constructed=True,actual_read_operation_executed=True,read_operation=OP,dispatch_fixed_object_only=True,
        requalification_at_use=True,post_execution_requalification=True,checkpoint_unchanged=True,raw_bytes_returned=False,
        no_retry_after_consumed_intent=True,live_service_single_invocation_only=True,global_exactly_once_proved=False,crash_recovery_qualification_certified=False,
        current_native_execution_eligibility="HOLD",production_activation=False,authority=False,execution_permission=False,external_time_authority_verified=False,
        production_clock_validated=False,production_resource_policy="HOLD",production_contract_renewed=False,production_issuer_authenticated=False,native_reservation=False))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent-bytes":parent_bytes(*map(Path,sys.argv[2:]))
    elif op=="parent-audit":parent_audit(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
