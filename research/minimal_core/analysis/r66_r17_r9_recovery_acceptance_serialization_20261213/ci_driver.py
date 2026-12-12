"""Fixed-source historical acceptance serialization diagnostic; not Native admission."""
import ast, hashlib, json, sys
from pathlib import Path
import probe
import typed_handoff_adapter as typed

ROOT=Path(__file__).resolve().parent
PINS={"typed_handoff_adapter.py":"2bb836f8c4970adc56c27d18b465452046af6093",
      "memory_image.py":"558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
      "lifecycle_common.py":"2724d61bf605936d6fed48715a5c9215791dc265"}
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def write(name,x): (ROOT/name).write_text(json.dumps(x,sort_keys=True)+"\n")
def load(name):return json.loads((ROOT/name).read_bytes())
def functions(path):
    return {n.name:n for n in ast.parse(path.read_text()).body if isinstance(n,ast.FunctionDef)}
def bind():
    for name,pin in PINS.items():
        probe.need(blob((ROOT/name).read_bytes())==pin,"source:"+name)
    a,b=functions(ROOT/"probe.py"),functions(ROOT/"typed_handoff_adapter.py")
    for n in ("_json_type","seal"):
        probe.need(ast.dump(a[n])==ast.dump(b[n]),"local_excerpt_drift:"+n)
    replay=functions(ROOT/"lifecycle_common.py")["replay_rows"]
    expected=ast.dump(ast.parse("seal([policy,seq,ref,at])",mode="eval").body)
    probe.need(sum(isinstance(n,ast.Call) and ast.dump(n)==expected for n in ast.walk(replay))==1,"acceptance_site")
    probe.need(typed.seal.__globals__ is vars(typed) and typed._json_type.__globals__ is vars(typed),"source_globals")
    probe.seal=typed.seal
    probe._json_type=typed._json_type
    probe.Conflict=typed.Conflict
    probe.fns["NO_CHANGE"]=typed.seal

def main():
    bind()
    stage=sys.argv[1]
    if stage=="freeze":
        names=("ci-train-normal.json","ci-train-opt.json")
        rows=[load(n) for n in names]
        probe.need([r["optimize"] for r in rows]==[0,1],"train_modes")
        eligible=("FLAT_CHECKED","PREBOUND_ENCODER")
        passing=[k for k in eligible if all(r["results"][k]["ratio"]<=.95 for r in rows)]
        choice=min(passing,key=lambda k:max(r["results"][k]["ratio"] for r in rows)) if passing else "NO_CHANGE"
        write("ci-frozen-plan.json",{"choice":choice,"threshold":.95,"train_sha256":{n:sha((ROOT/n).read_bytes()) for n in names},"probe_sha256":sha((ROOT/"probe.py").read_bytes()),"driver_sha256":sha(Path(__file__).read_bytes()),"heldout_not_timed":True})
        return
    train,held,counts=probe.collect(Path(sys.argv[2]))
    probe.need(len(train)==24 and len(held)==17 and not ({probe.seal(x) for x in train}&{probe.seal(x) for x in held}),"corpus")
    neg=probe.negative_cases()
    out={"stage":stage,"optimize":sys.flags.optimize,"roots_verified":25,"train_n":len(train),"heldout_n":len(held),"heldout_key_disjoint":True,"negative_cases":neg,"row_counts":counts,"original_module_bound":True,"fixed_source_blobs":PINS,"result_cache_entries":0,"native_cycle_executed":False,"authority":False,"current_main_certified":False}
    if stage=="train":
        corpus=train
    elif stage=="heldout":
        plan=load("ci-frozen-plan.json")
        for n,h in plan["train_sha256"].items():probe.need(sha((ROOT/n).read_bytes())==h,"train_changed:"+n)
        probe.need(plan["probe_sha256"]==sha((ROOT/"probe.py").read_bytes()) and plan["driver_sha256"]==sha(Path(__file__).read_bytes()),"candidate_drift")
        choice=plan["choice"]
        probe.need(choice in ("NO_CHANGE","FLAT_CHECKED","PREBOUND_ENCODER"),"choice")
        probe.fns={"NO_CHANGE":typed.seal,choice:probe.fns[choice]}
        out["choice"]=choice
        out["plan_sha256"]=sha((ROOT/"ci-frozen-plan.json").read_bytes())
        corpus=held
    else:raise ValueError(stage)
    out["results"]=probe.measure(corpus)
    if stage=="heldout":
        out["selected_pass_5_percent"]=choice!="NO_CHANGE" and out["results"][choice]["ratio"]<=.95
        out["local_preference_only"]=True
    write("ci-"+stage+("-opt.json" if sys.flags.optimize else "-normal.json"),out)

if __name__=="__main__":main()
