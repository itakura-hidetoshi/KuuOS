"""K14 continuous observation-plan route. No mission admission or effect route."""
import json
import os
import runpy
import signal
import sqlite3
import subprocess
import sys
import time
from collections import Counter
from functools import lru_cache
from hashlib import sha256
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
os.chdir(ROOT)
sys.path.insert(0,str(ROOT))
S = runpy.run_path(str(HERE/"shadow.py"))
R40 = runpy.run_path(str(S["D"]/"r40_scoped_resource_policy.py"))
native, core, Bank = S["native"], S["core"], S["Bank"]
pin, mix = S["digest"], S["mix"]
N = 4096
WINDOW = 64
REF = sys.argv[1] == "reference"
DB = Path("continuity.db")
BOOT = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
GROUP = Path("/sys/fs/cgroup") / Path(Path("/proc/self/cgroup").read_text().strip().split("::")[1]).relative_to("/")
SEED = int(os.environ["K14_SEED"])
STRIDE = int(os.environ["K14_STRIDE"])
SCOPE = pin([os.environ["K14_SCOPE"],SEED,STRIDE])
RUN = Path(os.environ["K14_WORK"]).resolve()
os.chdir(RUN)
R65 = json.loads((ROOT/"docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json").read_text())
CPU = R65["whole_cycle_cpu_limit_usec"]
WALL = R65["whole_cycle_wall_limit_ns"]


def need(ok, why):
    if not ok:
        raise ValueError(why)


def sample(anchor, demand):
    lo = time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    usage = dict(line.split() for line in (GROUP/"cpu.stat").read_text().splitlines())
    hi = time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    here = GROUP.stat()
    need(here.st_uid == 0 and here.st_ino == anchor["inode"] and
         os.getpid() in map(int,(GROUP/"cgroup.procs").read_text().split()),"cgroup")
    obs = dict(schema="r39-live-cgroup-prefix-v1",terminal_receipt=False,
               root_owned_group=True,boot_id=BOOT,boot_before_ns=lo,boot_after_ns=hi,
               cpu={k:int(usage[k]) for k in R40["KEYS"]})
    return R40["evaluate"](R40["policy_bytes"](),anchor["clock"],obs,demand)


def qualify(anchor, tip, i, peak):
    need(anchor["scope"]==SCOPE and anchor["boot"]==BOOT,"scope")
    need((i,tip)==(anchor["next"],anchor["tip"]),"stale")
    need(not Path("revoked").exists(),"revoked")
    # Actual trailing high-water costs with R65 supervisor and service reserves.
    c = max(1,peak[0]*2) + R65["whole_cycle_supervisor_limit_usec"] + R65["whole_cycle_service_limit_usec"]
    w = max(1,peak[1]*2)
    need(c<=CPU and w<=WALL,"demand")
    meter = sample(anchor,R40["demand"](c,w))
    need(meter["numerical_headroom_observed"],"capacity")
    return meter


def plan(gains, losses, missed, fit):
    # A new policy is proposed for the next block, never for the current pair.
    if not fit:
        return 0
    if gains > losses:
        return 8
    if missed > 0 and gains == losses:
        return 4
    return 1


@lru_cache(maxsize=1)
def world(j):
    kind = ("return","grid","irregular","chords","return","irregular","grid","return")[j//32]
    lib = S["lib"]
    c60 = lib["k"]["graph"](REF)
    graph = (S["old"]["new_graph"](c60,SEED,kind) if kind in ("return","chords")
             else lib["skeleton"](c60,SEED,kind))
    return lib["world"](graph,210000+SEED,j,kind,REF)


def pair(i):
    groups = world(i//16)
    h = mix(SEED,i,937)
    g = groups[h%len(groups)]
    u = (h>>4)%len(g)
    return g[u],g[(u+1+(h>>12)%(len(g)-1))%len(g)],mix(SEED,i,71)%32!=0


def start():
    return dict(index=0,tip=pin([SCOPE,"start"]),bank=Bank("dual").pack().hex(),
                baseline=[],belief=S["initial"],rate=1,score=[0,0,0],peak=[0,0])


def cycle(state,meter,bank,off):
    i = state["index"]
    phase = "plan"
    events = []
    def step(target,payload):
        nonlocal phase
        phase = native.next_phase(native.OBSERVATION,phase)
        need(phase==target and phase!="act","route")
        events.append([phase,pin([events[-1][1] if events else state["tip"],i,payload])])
    x,y,ok = pair(i)
    diff = x^y if ok else set()
    hits = [({q for q in w if (q in x)!=(q in y)} if REF and ok else diff.intersection(w))
            for w in (off,bank.words)]
    use = ok and (mix(713,i,517)%8 < state["rate"])
    chosen = hits[int(use)]
    evidence = [i,ok,sorted(chosen),state["tip"]]
    obs = native.build_observation(**S["ctx"],chart_id=S["chart"],observation_id=f"obs-{i}",
        claim_id=f"pair-{i}",proposition="A retained word separates this pair",
        relation="supports" if chosen else "unknown",confidence=float(bool(chosen)),
        source_id="k14-shadow",source_kind="isolated_runtime",raw_artifact_digest=pin(evidence),
        provenance_digests=[state["tip"]],observed_at_ms=3+i,valid_until_ms=N+10)
    step("observe",obs)
    need(chosen<=diff and (ok or not chosen),"witness")
    belief = state["belief"] if i%8 else S["initial"]
    args = dict(**S["ctx"],belief_state=belief,observation=obs)
    result = native.apply_observation(**args)
    new = result["result_state"]
    need(result["status"]=="APPLIED" and not core.validate_belief_state(new,**S["ctx"])
         and not any(new["non_authority"].values()),"belief")
    need(new["claims"][f"pair-{i}"]["status"]==("observed_positive" if chosen else "unknown"),"unknown")
    if REF:
        again = native.apply_observation(**dict(args,belief_state=new))
        need(again["status"]=="REPLAYED" and again["result_state"]==new,"idempotence")
    step("verify",new["observation_belief_state_digest"])
    before = bank.pack()
    if ok and i%STRIDE==0:
        S["baseline"](off,diff,hits[0],Counter())
        bank.learn(diff,hits[1],i,Counter(),REF)
    packed = bank.pack()
    need(len(packed)==188 and (ok or packed==before),"memory")
    words = list(off.items())
    step("learn",[packed.hex(),words])
    score = [a+int(b) for a,b in zip(state["score"],
             (hits[1] and not hits[0] or False,hits[0] and not hits[1] or False,bool(diff) and not hits[0]))]
    rate = state["rate"]
    if (i+1)%WINDOW==0:
        projected_cpu = max(1,state["peak"][0])*WINDOW
        projected_wall = max(1,state["peak"][1])*WINDOW
        fit = (meter["cpu_slack_after_request_and_floor_usec"]>=projected_cpu and
               meter["elapsed_slack_after_request_and_floor_ns"]>=projected_wall)
        rate = plan(*score,fit)
    step("replan",[score,rate])
    step("plan",[i+1,rate,"fresh_check_required"])
    next_state = dict(index=i+1,tip=events[-1][1],bank=packed.hex(),baseline=words,
                     belief=new,rate=rate,score=score if (i+1)%WINDOW else [0,0,0],peak=state["peak"])
    return next_state,dict(events=events,readable=ok,eligible=bool(diff),dual=bool(hits[1]),
                           off=bool(hits[0]),routed=bool(chosen),used=use,rate=state["rate"])

def connect():
    db = sqlite3.connect(DB,isolation_level=None)
    db.execute("PRAGMA journal_mode=WAL")
    db.execute("PRAGMA synchronous=FULL")
    db.execute("CREATE TABLE IF NOT EXISTS ledger (n INTEGER PRIMARY KEY, payload TEXT NOT NULL, seal TEXT NOT NULL)")
    return db


def recover(db):
    state = start()
    seal = pin([BOOT,SCOPE])
    for n,raw,stored in db.execute("SELECT * FROM ledger ORDER BY n"):
        need(n==state["index"]+1 and stored==pin([seal,n,raw]),"journal")
        row = json.loads(raw)
        need(row["parent"]==state["tip"] and row["state"]["index"]==n,"parent")
        need([e[0] for e in row["event"]["events"]]==["observe","verify","learn","replan","plan"]
             and row["event"]["events"][-1][1]==row["state"]["tip"],"event")
        state,seal = row["state"],stored
    return state,seal


def worker(fault):
    anchor = json.loads(Path("anchor.json").read_text())
    db = connect()
    state,seal = recover(db)
    bank = Bank("dual")
    bank.load(bytes.fromhex(state["bank"]))
    need(bank.pack().hex()==state["bank"],"restore")
    off = {tuple(w):v for w,v in state["baseline"]}
    while state["index"]<N:
        i,tip = state["index"],state["tip"]
        db.execute("BEGIN IMMEDIATE")
        previous = db.execute("SELECT n,seal FROM ledger ORDER BY n DESC LIMIT 1").fetchone()
        need(previous==((i,seal) if i else None),"concurrent")
        meter = qualify(anchor,tip,i,state["peak"])
        t,c = time.monotonic_ns(),time.process_time_ns()
        fresh,event = cycle(state,meter,bank,off)
        elapsed,spent = time.monotonic_ns()-t,(time.process_time_ns()-c+999)//1000
        fresh["peak"] = [max(spent,state["peak"][0]),max(elapsed,state["peak"][1])]
        qualify(anchor,tip,i,fresh["peak"])
        raw = json.dumps(dict(parent=tip,state=fresh,event=event,cpu_us=spent,wall_ns=elapsed),
                         separators=(",",":"),sort_keys=True)
        seal = pin([seal,i+1,raw])
        db.execute("INSERT INTO ledger VALUES (?,?,?)",(i+1,raw,seal))
        if fault=="before" and i==513:
            os.kill(os.getpid(),signal.SIGKILL)
        db.execute("COMMIT")
        if fault=="after" and i==1535:
            os.kill(os.getpid(),signal.SIGKILL)
        state = fresh
        anchor.update(next=i+1,tip=state["tip"])
    db.close()


def energy():
    files = list(Path("/sys/class/powercap").glob("intel-rapl:[0-9]*/energy_uj"))
    try:
        return {str(p):int(p.read_text()) for p in files}
    except OSError:
        return {}


def supervisor():
    need(os.geteuid()!=0 and GROUP.name.startswith("k14-"),"isolated worker")
    need(CPU==R40["CPU"] and WALL==R40["WALL"],"policy drift")
    need(STRIDE in (1,16) and not R65["authority"] and not R65["execution_permission"],"dry scope")
    need(not DB.exists(),"new invocation")
    need(not R65["production_activation"] and R65["current_native_execution_eligibility"]=="HOLD","scope drift")
    anchor = dict(clock=R40["anchor"](),scope=SCOPE,boot=BOOT,inode=GROUP.stat().st_ino)
    initial_energy = energy()
    for mode,expected in (("before",513),("after",1536),("normal",N)):
        db = connect()
        st,_ = recover(db)
        db.close()
        anchor.update(next=st["index"],tip=st["tip"])
        Path("anchor.json").write_text(json.dumps(anchor))
        p = subprocess.run([sys.executable,"-B",__file__,sys.argv[1],mode],timeout=WALL/1e9)
        need(p.returncode==(0 if mode=="normal" else -signal.SIGKILL),"child")
        db = connect()
        state,seal = recover(db)
        need(state["index"]==expected,"commit point")
        print("RECOVERY",mode,expected,flush=True)
        db.close()
    db = connect()
    need(db.execute("PRAGMA integrity_check").fetchone()==("ok",),"sqlite integrity")
    def reject(fn,expected):
        try:
            fn()
        except ValueError as exc:
            need(str(exc)==expected,"unexpected refusal")
            return
        raise ValueError("missing refusal")
    reject(lambda:qualify(anchor,"old",0,[0,0]),"stale")
    Path("revoked").touch()
    reject(lambda:qualify(anchor,anchor["tip"],anchor["next"],[0,0]),"revoked")
    Path("revoked").unlink()
    need(not sample(anchor,R40["demand"](CPU,WALL))["numerical_headroom_observed"],"budget")
    need(plan(1,0,1,False)==0,"resource veto")
    # Corrupt only a disposable copy, leaving the actual ledger append-only.
    copy = sqlite3.connect(":memory:")
    db.backup(copy)
    copy.execute("UPDATE ledger SET payload='{}' WHERE n=513")
    reject(lambda:recover(copy),"journal")
    copy.close()
    counts = Counter()
    rates = Counter()
    transcript = sha256()
    for (raw,) in db.execute("SELECT payload FROM ledger ORDER BY n"):
        item = json.loads(raw)
        event = item["event"]
        rates[event["rate"]]+=1
        counts.update({k:int(v) for k,v in event.items() if type(v) is bool})
        transcript.update(pin(event).encode())
    need(sum(rates.values())==N and len(rates)>1,"adaptive")
    db.close()
    meter = sample(anchor,R40["demand"](1,1))
    need(meter["numerical_headroom_observed"],"final bounds")
    end = energy()
    energy_delta = {p:end[p]-v for p,v in initial_energy.items() if p in end and end[p]>=v}
    metrics = dict(seed=SEED,stride=STRIDE,cgroup_cpu_usec=meter["cpu_used_usec"],elapsed_ns=meter["elapsed_upper_ns"],
                   peak_bytes=int((GROUP/"memory.peak").read_text()),package_energy_uj=energy_delta or "NO_DATA",
                   ledger_seal=seal,boot=BOOT,scope=SCOPE)
    result = dict(seed=SEED,stride=STRIDE,cycles=N,events=N*5,counts=counts,rates=rates,trace=transcript.hexdigest(),
                  recoveries=[513,1536],refusals=["stale","revoked","capacity","journal"],
                  production_activation=False,authority=False,qualification="offline observation-plan only")
    for name,obj in (("metrics",metrics),("result",result)):
        raw = json.dumps(obj,sort_keys=True)
        Path(name+".json").write_text(raw+"\n")
        print(name.upper(),raw)


if __name__=="__main__":
    if len(sys.argv)==3:
        worker(sys.argv[2])
    else:
        supervisor()
