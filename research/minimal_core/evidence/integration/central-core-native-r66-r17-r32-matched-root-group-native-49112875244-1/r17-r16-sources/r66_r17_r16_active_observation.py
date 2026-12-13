"""R16: optional active observations inside the real Native worker.
Original IPC, gates, mandatory checkpoints, resources and oracle are retained.
Finite likelihood/cost are hypotheses; no automatic learning activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,sys,threading,time
from pathlib import Path

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
MODEL=HERE.parent/"r66_r17_r15_active_experiment_model.py"
PIN="180d848f60aa26ac81f1ffda6cd7d06e597a856f"
PRIOR=(0.5,0.5)
LIKELIHOOD=((0.8,0.2),(0.2,0.8))
COST=2_000_000
SOFT=50_000_000
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
           current_main_certified=False,independent_runner_certified=False,
           performance_certified=False,future_only=True,active_now=False)

def need(ok,why):
    if not ok: raise ValueError("r66r17r16:"+why)
def raw(x):
    return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def sha(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def source(p,pin=None):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"source_path")
    b=p.read_bytes()
    need(pin is None or blob(b)==pin,"source_pin")
    return b
def model():
    b=source(MODEL,PIN); m={"__name__":"r16_exact_r15_model","__file__":str(MODEL)}
    exec(compile(b,str(MODEL),"exec",dont_inherit=True,optimize=sys.flags.optimize),m)
    return m

def plan(m,c):
    eligible=(c["prior_cpu_ns"]+COST<=SOFT and c["process_cpu_ns"]<135_000_000_000
              and not c["obstructed"] and c["ipc_failed"][c["channel"]]==0)
    info=m["information_metrics"](PRIOR,LIKELIHOOD,(0.5,0.5))
    stop=m["information_metrics"](PRIOR,((1.,),(1.,)),(1.,))
    utility=info["expected_information_gain_nats"]-0.05*COST/SOFT
    return dict(phase="plan",context=c,metrics=info,no_change_metrics=stop,
        prior=list(PRIOR),likelihood=[list(r) for r in LIKELIHOOD],
        predicted_optional_cpu_ns=COST,soft_cap_ns=SOFT,utility_nats=utility,
        eligible=eligible,selected="OBSERVE_RESTORE_SHARE" if eligible and utility>0 else "NO_CHANGE",
        objective="EIG_minus_predicted_local_cost",model_calibrated=False,
        whole_cycle_budget_certified=False,current_cycle_learning_applied=False,**FLAGS)

def posterior(m,p,o):
    if p["selected"]=="NO_CHANGE":
        need(o is None,"no_change");return None
    need(type(o) is dict,"observation")
    cpu,r=o["process_cpu_ns"],o["archive_total_cpu_ns"]
    need(type(cpu) is int and cpu>0 and type(r) is int and r>=0,"counter")
    if r>cpu:return dict(status="MODEL_MISMATCH",posterior=None,future_candidate_only=True)
    j=int(r*5>=cpu)
    q,mass=m["bayes_update"](PRIOR,[row[j] for row in LIKELIHOOD])
    return dict(status="FUTURE_CANDIDATE_ONLY",outcome_bin=j,predictive_mass=mass,
                posterior=list(q),realized_KL_nats=m["kl_divergence"](q,PRIOR),
                future_candidate_only=True,current_cycle_learning_applied=False)

class ActiveObservation:
    def __init__(self,config,identity):
        self.c,self.identity=config,identity
        self.owner=(os.getpid(),threading.get_ident())
        need(self.owner==(identity["pid"],identity["thread_id"])
             and config["fixed_execution_root"]==ROOT
             and config["fixed_execution_tree"]==TREE,"owner_root")
        self.pin=blob(source(HERE));self.m=None;self.spent=0;self.done=set();self.failed=False
        self.path=Path(config["out"])/("r66-r17-r16-active-"+config["mode"]+"-"+str(identity["pid"])+".jsonl")
        need(not self.path.exists(),"fresh_sidecar")
    def write(self,x):
        b=raw(x);exists=self.path.exists()
        need(len(b)<=65536 and (not exists or (self.path.is_file() and not self.path.is_symlink()
             and self.path.stat().st_size+len(b)<=65536)),"journal_bound")
        with self.path.open("ab" if exists else "xb",buffering=0) as f:
            need(f.write(b)==len(b),"write");os.fsync(f.fileno())
    def after_send(self,cp,channel):
        if self.failed or channel in self.done:return
        self.done.add(channel);start=time.process_time_ns();c=None
        try:
            need((os.getpid(),threading.get_ident())==self.owner and channel in ("admin","read")
                 and cp.original_entry_started and cp.ipc_forwarded[channel]==1,"original_return")
            source(HERE,self.pin);source(MODEL,PIN)
            if self.m is None:self.m=model()
            c=dict(identity=self.identity,kind=self.c["kind"],mode=self.c["mode"],trial=self.c["trial"],
                   channel=channel,root=ROOT,tree=TREE,launch_sha256=sha(raw(self.c)),
                   child_plan_sha256=self.c["plan_sha256"],controller_blob=self.pin,model_blob=PIN,
                   ipc_forwarded=dict(cp.ipc_forwarded),ipc_failed=dict(cp.ipc_failed),
                   original_send_returned=True,obstructed=cp.obstruction is not None,
                   process_cpu_ns=start,prior_cpu_ns=self.spent)
            p=plan(self.m,c);p["plan_sha256"]=sha(raw(p));self.write(p)
            o=None
            if p["selected"]=="OBSERVE_RESTORE_SHARE":
                need((os.getpid(),threading.get_ident())==self.owner
                     and cp.ipc_forwarded[channel]==1,"recheck")
                r=cp.archive.report()
                o=dict(process_cpu_ns=time.process_time_ns(),archive_total_cpu_ns=r["total_cpu_ns"],
                       archive_calls=r["calls"])
            self.write(dict(phase="outcome",context=c,plan_sha256=p["plan_sha256"],observation=o,
                            future_candidate=posterior(self.m,p,o),
                            measured_optional_cpu_ns_before_write=time.process_time_ns()-start,
                            mandatory_observation_unchanged=True,**FLAGS))
        except Exception as e:
            self.failed=True
            try:self.write(dict(phase="obstruction",context=c,error=type(e).__name__+":"+str(e)[:500],**FLAGS))
            except Exception:pass
        finally:self.spent+=time.process_time_ns()-start

def verify(m,p,o):
    need(p["phase"]=="plan" and o["phase"]=="outcome" and p["context"]==o["context"],"pair")
    q=dict(p);s=q.pop("plan_sha256")
    need(s==sha(raw(q))==o["plan_sha256"] and raw(q)==raw(plan(m,p["context"])),"plan")
    need(o["future_candidate"]==posterior(m,p,o["observation"]),"posterior")
    need(all(row[k]==v for row in (p,o) for k,v in FLAGS.items())
         and o["mandatory_observation_unchanged"] is True,"scope")
    need(type(o["measured_optional_cpu_ns_before_write"]) is int
         and o["measured_optional_cpu_ns_before_write"]>=0,"CPU")
    return p["selected"]

def selftest():
    m=model();c=dict(prior_cpu_ns=0,process_cpu_ns=100,obstructed=False,
                    ipc_failed={"admin":0},channel="admin")
    p=plan(m,c);p["plan_sha256"]=sha(raw(p))
    o=dict(process_cpu_ns=100,archive_total_cpu_ns=30,archive_calls=1)
    r=dict(phase="outcome",context=c,plan_sha256=p["plan_sha256"],observation=o,
           future_candidate=posterior(m,p,o),measured_optional_cpu_ns_before_write=1,
           mandatory_observation_unchanged=True,**FLAGS)
    need(verify(m,p,r)=="OBSERVE_RESTORE_SHARE","positive")
    need(plan(m,dict(c,obstructed=True))["selected"]=="NO_CHANGE","refusal")
    r["future_candidate"]["posterior"]=[1.,0.]
    try:verify(m,p,r)
    except ValueError:pass
    else:raise ValueError("forged_posterior_accepted")
    return dict(status="PASS",synthetic_only=True,native_execution_performed=False,**FLAGS)

def audit(out,control):
    m=model();findings=[]
    for arm,d in (("candidate",out),("control",control)):
        for side in sorted(d.glob("reexecution/replay/*/r66-r17-r16-active-*.jsonl")):
            data=side.read_bytes()
            need(0<len(data)<=65536 and data.endswith(b"\n"),"sidecar")
            rows=[json.loads(l) for l in data.splitlines()]
            need(0<len(rows)<=4 and len(rows)%2==0,"complete_pairs")
            channels=set()
            for i in range(0,len(rows),2):
                p,o=rows[i:i+2];sel=verify(m,p,o);c=p["context"];ch=c["channel"];ident=c["identity"]
                need(c["trial"]==arm and ch not in channels and c["original_send_returned"] is True
                     and c["ipc_forwarded"][ch]==1 and c["controller_blob"]==blob(source(HERE))
                     and c["model_blob"]==PIN and c["root"]==ROOT and c["tree"]==TREE,"binding")
                channels.add(ch)
                pref=side.parent/("r66-r17-child-"+c["mode"]+"-"+str(ident["pid"])+".jsonl")
                b=pref.read_bytes();pr=[json.loads(l) for l in b.splitlines()]
                need(bool(pr) and all(r["identity"]==ident and r["mode"]==c["mode"]
                     and r["kind"]==c["kind"] and r["trial"]==arm
                     and r["plan_sha256"]==c["child_plan_sha256"] for r in pr),"prefix_join")
                need(any(r["event"]==ch+"_before_send" for r in pr),"before_send")
                after=any(r["ipc_forwarded"][ch]>=1 for r in pr)
                findings.append(dict(path=str(side.relative_to(d)),arm=arm,mode=c["mode"],kind=c["kind"],
                    channel=ch,sidecar_sha256=sha(data),original_prefix_sha256=sha(b),
                    original_forwarding_later_observed=after,selected=sel,
                    future_candidate=o["future_candidate"],
                    measured_optional_cpu_ns_before_write=o["measured_optional_cpu_ns_before_write"]))
    modes={r["mode"] for r in findings if r["original_forwarding_later_observed"]
           and r["selected"]=="OBSERVE_RESTORE_SHARE"}
    result=dict(status="LIVE_ACTIVE_OBSERVATION_PREFIX_PASS" if modes=={"normal","optimized"}
                else "NO_DATA_OR_INCOMPLETE_LIVE_PREFIX",findings=findings,
                actual_optional_observation_modes=sorted(modes),
                full_native_oracle_completed_here=False,**FLAGS)
    with (out/"r66-r17-r16-active-audit.json").open("xb") as f:f.write(raw(result))
    need(modes=={"normal","optimized"},"both_modes_required")
    return result

if __name__=="__main__":
    if sys.argv[1:]==["selftest"]:print(raw(selftest()).decode(),end="")
    elif len(sys.argv)==4 and sys.argv[1]=="audit":
        print(raw(audit(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve())).decode(),end="")
    else:raise ValueError("command")
