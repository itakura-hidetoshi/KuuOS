"""R57: durable pair checkpoint and use-time verification during a Native invocation.
Research-only; atomicity of checkpoint append, not cross-file transaction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,re,select,signal,socket,struct,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r56-r1-independent-48773257440-1/"
PIN="dfdc0a4fdf116ab515627e33816d5dc376b7935d"
TESTED="5ca69a986e814ff65974457991823e2652477943"
ZIP="9376e2961b3834485988a8c41111f60caaceddf733b2033227f8bfc04b701c1d"
FLOOR="1d2b90ee42a141e85d7256e8ea620bd10da609e35bcf75c62bdbb505ae58ed0c"
BOOT="9894016e-65e8-4489-9170-7f23e04a2c77"
RUNNER="GitHub Actions 1000448303"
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
def parent(repo,archive,out):
    d=repo/P;v=read(d/"receipt.json")
    need(git(repo,"hash-object",str(d/"receipt.json")).decode().strip()=="afa18b0c59fad38ed1a6d61e195e369dfc31def6","r57_parent_receipt")
    need(v["status"]=="R56_R1_SAME_NATIVE_QUALIFICATION_PUBLICATION_INDEPENDENT_PASS" and v["run_id"]=="48773257440" and v["tested_head"]==TESTED and v["independent_boot"]==BOOT and v["independent_runner"]==RUNNER and v["independent_runner_certified"] is True and v["parent_refusals_rederived"]==66 and v["prior_refusals_rederived"]==v["additional_refusals"]==16 and v["independent_native_context_bindings"]==6 and v["independent_publications_reconstructed"]==2 and v["publication_floor"]==FLOOR and v["authority"] is False and v["execution_permission"] is False,"r57_parent_scope")
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and h(archive.read_bytes())==ZIP,"r57_parent_archive")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==7 and set(ns)==set(v["files"]) and z.testzip() is None,"r57_parent_members")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+n),"r57_parent_bytes:"+n)
    git(repo,"merge-base","--is-ancestor",PIN,os.environ["GITHUB_SHA"])
    i=mod(repo,"r56_same_native_qualification_publication_independent")
    fixed=i.binding(repo);need(i.namespace(repo,os.environ["GITHUB_SHA"],fixed)==fixed,"r57_publication_retention")
    put(out/"r57-parent-audit.json",dict(members=7,crc=True,archive_sha256=ZIP,exact_git_bytes=True,publication_floor=FLOOR,previous_refusals=98,authority=False,execution_permission=False))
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
def service(repo,private,label,uid,supervisor,anchor,mode,head,ready):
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
                try:reply=handle(v,pid,who)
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
        try:service(repo,private,label,uid,supervisor,anchor,mode,os.environ["GITHUB_SHA"],rw)
        except BaseException as exc:print("R57 service:",repr(exc),file=sys.stderr,flush=True);os._exit(1)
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
        for file in ("checkpoint.jsonl","binding.json","service.jsonl"):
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
    old=mod(repo,"r53_same_native_worker_qualification");base=old.Session;service_pid=int(service_pid)
    class LiveSession(base):
        def __init__(self,*a):
            super().__init__(*a);self.cp=None;self.rows=[];self.previous=None;self.ctx=None
            oc=self.qual.create;oq=self.qual.apply;orr=self.res.apply
            def qc(*a):
                v=oc(*a);self.checkpoint();return v
            def qa(*a):
                v=oq(*a);self.checkpoint();return v
            def ra(*a):
                v=orr(*a)
                if self.qual.path.is_file():self.checkpoint()
                return v
            self.qual.create=qc;self.qual.apply=qa;self.res.apply=ra
        def observe(self,owner,w,obs,meas):
            self.ctx=dict(source_plan_pin=obs["source_plan_pin"],native_observation_pin=pin(obs),native_scope_pin=obs["scope_pin"])
            return super().observe(owner,w,obs,meas)
        def checkpoint(self):
            b=self.res.path.read_bytes();z=self.qual.path.read_bytes();stage=(len(b.splitlines()),len(z.splitlines()))
            if stage not in STAGES:return
            need(stage==STAGES[len(self.rows)],"HOLD:r57_stage_order")
            first=self.sample();scope=self.r.domain(first)
            bd=dict(schema="r57-live-store-v1",mode=mode,head=head,publication_floor=FLOOR,scope=scope,anchor_sha256=pin(self.anchor))
            ident=pin(bd)
            def call(op,expected,rb=b,qb=z,sc=scope):
                return request(label,dict(op=op,scope=sc,expected=expected,reservation=rb.hex(),qualification=qb.hex(),context=self.ctx),service_pid)
            v=call("commit",self.cp);need(v["ok"] is True,"r57_checkpoint:"+str(v));self.cp=v["checkpoint_tip"]
            u=call("verify",self.cp);need(u["ok"] is True,"r57_verify:"+str(u))
            need(v["store_id"]==u["store_id"]==ident and v["checkpoint_tip"]==u["checkpoint_tip"] and v["snapshot"]==u["snapshot"] and v["records"]==u["records"]==len(self.rows)+1,"HOLD:r57_receipt_binding")
            need(all(x["first"]["scope"]==x["last"]["scope"]==scope and x["first"]["service_pid"]==service_pid and x["context"]==self.ctx and x["authority"] is False and x["execution_permission"] is False for x in (v,u)),"HOLD:r57_service_scope")
            faults=[]
            def reject(case,op,expected,rb=b,qb=z,sc=scope,reason=None):
                x=call(op,expected,rb,qb,sc)
                need(x["ok"] is False and x["reason"]==reason,"wrong_refusal:"+case+":"+str(x));faults.append(dict(case=case,reason=reason))
            if len(self.rows)==1:
                reject("stale_checkpoint","verify",self.rows[0]["commit"]["checkpoint_tip"],reason="HOLD:r49_checkpoint_tip")
                reject("old_pair","verify",self.cp,*self.previous,reason="HOLD:r49_prefix:reservation")
                reject("foreign_boot","verify",self.cp,sc=dict(scope,boot_id="0"*36),reason="HOLD:r57_scope")
                for fn in (lambda:open(protected_path,"rb"),lambda:open(protected_path,"ab"),lambda:os.unlink(protected_path)):
                    try:fn()
                    except PermissionError:faults.append(dict(case="private_uid_denial",reason="PermissionError"))
                    else:raise ValueError("r57_private_access")
            last=self.sample()
            need(first["boot_after_ns"]<=v["first"]["observed_ns"]<=v["last"]["observed_ns"]<=u["first"]["observed_ns"]<=u["last"]["observed_ns"]<=last["boot_before_ns"],"r57_live_bracket")
            row=dict(stage=list(stage),context=self.ctx,first=first,last=last,commit=v,verify=u,refusals=faults)
            self.rows.append(row);self.previous=(b,z)
            put(self.out/("checkpoint-%02d.json"%(len(self.rows)-1)),row)
        def finish(self):
            super().finish();need(len(self.rows)==10,"r57_checkpoint_count")
    old.Session=LiveSession
    old.worker(repo,root,out,mode,anchor_json)
def finish(repo,out):
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    pa=read(out/"r57-parent-audit.json");need(pa["exact_git_bytes"] is True and pa["publication_floor"]==FLOOR,"r57_parent")
    prev=read(out/"r53-result.json");need(prev["status"]=="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_SANDBOX_PASS","r57_native_parent")
    stats={}
    for mode in ("normal","optimized"):
        d=out/("r53-"+mode);sv=out/("r57-service-"+mode);meter=read(sv/"meter.json");bd=read(sv/"binding.json")
        need(bd["mode"]==mode and bd["head"]==os.environ["GITHUB_SHA"] and bd["publication_floor"]==FLOOR and bd["scope"]["boot_id"]==boot()!=BOOT,"r57_binding")
        ident=pin(bd);rb=(d/"reservation.jsonl").read_bytes();qb=(d/"qualification.jsonl").read_bytes()
        cp=(sv/"checkpoint.jsonl").read_bytes();events=k.state(cp,ident)["history"]
        need(len(events)==10,"r57_checkpoint_chain")
        records=[json.loads(x) for x in (sv/"service.jsonl").read_bytes().splitlines()]
        need(len(records)==23 and [x["seq"] for x in records]==list(range(23)),"r57_service_record_domain")
        successful=[x["reply"] for x in records if x["reply"]["ok"] is True]
        refused=[x["reply"]["reason"] for x in records if x["reply"]["ok"] is False]
        need(len(successful)==20 and refused==["HOLD:r49_checkpoint_tip","HOLD:r49_prefix:reservation","HOLD:r57_scope"],"r57_service_refusals")
        contexts=[read(d/("context-%d.json"%i)) for i in range(3)]
        prior=None
        for i,(n,z) in enumerate(STAGES):
            x=read(d/("checkpoint-%02d.json"%i));e=events[i];a,b=successful[2*i:2*i+2]
            br=b"".join(rb.splitlines(keepends=True)[:n]);bq=b"".join(qb.splitlines(keepends=True)[:z])
            need(x["stage"]==[n,z] and x["commit"]==a and x["verify"]==b and a["op"]=="commit" and b["op"]=="verify" and a["records"]==b["records"]==i+1 and a["checkpoint_tip"]==b["checkpoint_tip"]==e["sha256"] and a["snapshot"]==b["snapshot"]==e["payload"],"r57_exact_service_join")
            need(k.snapshot(r,p,j,g,q,ident,br,bq)==e["payload"],"r57_reconstruction")
            ctx=next(t for t in contexts if t["source_plan_pin"]==x["context"]["source_plan_pin"])
            need(ctx["native_observation_pin"]==x["context"]["native_observation_pin"] and ctx["native_scope_pin"]==x["context"]["native_scope_pin"] and ctx["scope"]==bd["scope"] and ctx["first"]["boot_after_ns"]<=x["first"]["boot_before_ns"] and x["last"]["boot_after_ns"]<=ctx["last"]["boot_before_ns"],"r57_native_gate_bracket")
            need(r.domain(x["first"])==r.domain(x["last"])==bd["scope"] and x["first"]["boot_after_ns"]<=a["first"]["observed_ns"]<=a["last"]["observed_ns"]<=b["first"]["observed_ns"]<=b["last"]["observed_ns"]<=x["last"]["boot_before_ns"],"r57_live_interval")
            need(all(v["first"]["service_pid"]==v["last"]["service_pid"]==meter["service_pid"] and v["first"]["peer_pid"]==v["last"]["peer_pid"]==bd["scope"]["root_identity"]["pid"] for v in (a,b)),"r57_service_identity")
            need(len(x["refusals"])==(6 if i==1 else 0),"r57_refusal_evidence")
            if prior is not None:need(e["prev"]==prior,"r57_chain")
            prior=e["sha256"]
        _,snap=k.audit(r,p,j,g,q,ident,cp,rb,qb,prior)
        need(len(snap["entries"])==3 and {x["reason"] for x in snap["entries"].values()}=={"EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED"},"r57_terminal")
        need(0<meter["total_cpu_usec"]<=180000000 and 0<meter["elapsed_ns"]<=240000000000 and meter["service_exit"]==0 and meter["native_cpu_usec"]==prev["mode_stats"][mode]["cpu_usec"],"r57_budget")
        stats[mode]=dict(checkpoints=10,live_verifications=10,service_refusals=3,private_uid_denials=3,cpu_usec=meter["total_cpu_usec"],elapsed_ns=meter["elapsed_ns"],store_id=ident,tip=prior,checkpoint_sha256=h(cp),native_scope=bd["scope"])
    need(stats["normal"]["store_id"]!=stats["optimized"]["store_id"],"r57_distinct_invocations")
    put(out/"r57-result.json",dict(status="R57_R1_LIVE_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS",independent_runner_certified=False,mode_stats=stats,
        live_atomic_checkpoint_constructed=True,checkpoint_atomic_append_fsync=True,atomic_cross_file_transaction=False,current_native_qualification_constructed=False,
        production_checkpoint_authority_certified=False,current_native_execution_eligibility="HOLD",authority=False,execution_permission=False,native_reservation=False,
        publication_floor=FLOOR,live_checkpoints=20,live_verifications=20,actual_service_refusals=6,actual_private_uid_denials=6,
        same_owner_gate_and_native_scope=True,production_contract_renewed=False,production_clock_validated=False,production_resource_policy="HOLD",fresh_boot=boot()))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),*sys.argv[5:])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
