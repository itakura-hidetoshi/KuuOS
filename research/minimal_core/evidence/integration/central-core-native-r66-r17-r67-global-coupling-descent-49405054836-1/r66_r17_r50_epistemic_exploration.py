"""R50: bind independently certified R49 distributions, audit epistemic proposal.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No worker dispatch. Append evidence even on obstruction.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
DIR="research/minimal_core/evidence/integration/"
LIVE=DIR+"central-core-native-r66-r17-r49-qualified-predictive-model-selection-independent-49235579671-1"
def need(ok,label):
    if not ok:raise ValueError("R50:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q49():return load("research/minimal_core/integration/r66_r17_r49_qualified_predictive_model_selection.py","c00d1430970924a4e54a1687dee923741c2e2415","r50_q49")
def audit49():return load("research/minimal_core/integration/r66_r17_r49_qualified_predictive_model_selection_independent.py","f550cb51ca8b168af77263cfd2e4b5026a2b1749","r50_audit49")
def core():return load("runtime/kuuos_native_active_self_organization_epistemic_exploration_v0_11.py",None,"r50_core")
def bind(*args):
    *paths,out=args;need(len(paths)==25,"archive_count")
    c=q49();c.bind(*paths[:23],out);c.replay(out/"r49-input.json",out/"r49-normal.json")
    a=audit49();q,o,x=a.parent_data([paths[i] for i in (9,10,12,13,14,15,17,18,19,20,21,22)],out)
    b,r=a.archive_check(q,paths[23],out)
    need(json.loads(b)==x==read(out/"r49-input.json") and b==(out/"r49-input.json").read_bytes() and r==(out/"r49-normal.json").read_bytes(),"prior_exact")
    old=a.check_report(x,json.loads(r),o)
    z=paths[24];h="dcc81d07c856441056a67b380ed05700be22cf267e393647682c598b0ee5a26b"
    pre=q.archive(z,255929,104,h,"41f7162fd7edf3b39de32715ed36f2e1f1496260")
    fp=REPO/(LIVE+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");audit=read(ap)
    need(blob(fp.read_bytes())=="5be95c7cffd6b21967e3ffb60ae33ba508e2dccb" and fr["status"]=="R49_QUALIFIED_MODEL_INDEPENDENT_PASS" and fr["run_id"]=="49235579671" and fr["tested_head"]=="6fa035146e47a57a43ca9c25fc6fb609835b0178" and fr["artifact_id"]=="16727600491" and fr["artifact_digest"]==h and fr["evidence_commit"]=="5d12d66e01b4b6981aea058a7405bf0eab95207e" and fr["evidence_tree"]=="afcb3506ce1ec37403f045f2a65d82d0cfff1c92" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"R49_final")
    need(blob(ap.read_bytes())=="cabfa58bdccadc230d0b345b7fb73cb6ad751be4" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"R49_audit")
    api=read(out/"49235579671-run.json");need(api["id"]==49235579671 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","R49_run")
    with zipfile.ZipFile(z) as f:
        ib=f.read("independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=a.final_gate(pre,ib,audit,fr["steps"],scope)
        need(blob(ib)=="ffb7c92261b759e1050966c5c799cb1441bb55db" and sha(ib)==fr["independent_result_sha256"] and ir["sandbox"]==ir["fresh"]==old and f.read("r49-input.json")==b and f.read("r49-normal.json")==f.read("r49-optimized.json")==r,"R49_independent_replay")
    with zipfile.ZipFile(paths[20]) as f:proto=json.loads(f.read("r48-frozen-plan.json"))["protocol"]
    m=core()
    need(all(y["summary"]["protocol_digest"]==m.digest(proto) for y in x["branches"]),"prior_protocol")
    put(out/"r50-input.json",dict(schema="r50-epistemic-input-v1",qualified_report=json.loads(r),r49_input_sha256=sha(b),r49_report_sha256=sha(r),r49_independent_result_sha256=sha(ib),r49_final_receipt_blobs=m.CERTS,prior_scoped_protocol=proto,all_prior_archive_count=25))
def kl_check(ps,w,s):
    # Direct joint probability route. Verify each exact posterior and expected KL.
    m=core();j=[[a*p[k] for k in range(3)] for a,p in zip(w,ps,strict=True)]
    mix=[sum((r[k] for r in j),Q()) for k in range(3)]
    need(s["prior"]==list(map(str,w)) and s["mixture"]==list(map(str,mix)),"mixture_exact")
    for k in range(3):
        p=[r[k]/mix[k] for r in j]
        need(s["posterior_by_outcome"][k]==list(map(str,p)) and sum(p,Q())==1,"posterior_exact")
    mi=math.fsum(float(j[i][k])*math.log(float(j[i][k]/(w[i]*mix[k]))) for i in range(len(w)) for k in range(3))
    need(abs(mi-s["information_nats"])<=2e-12 and abs(mi-s["expected_kl_nats"])<=2e-12,"joint_information")
def replay(inp,dst):
    m=core();x=read(inp);r=m.proposal(x);fs=x["qualified_report"]["comparison"]["cycle8_forecasts"];idx={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs};checks=0
    for cell in r["scenarios"]:
        v,p,mode=(cell[k] for k in ("view","profile","mode"));ps=[tuple(Q(t) for t in idx[v,p,mode,k]["outcome_probabilities"]) for k in m.MODELS]
        pi=Q(cell["dirichlet_family_prior"]);w=((1-pi)/3,)*3+(pi,);fw=(1-pi,pi)
        mix=tuple(sum((q[k] for q in ps[:3]),Q())/3 for k in range(3))
        kl_check(ps,w,cell["model_information"]);kl_check((mix,ps[3]),fw,cell["family_information"])
        for q,y in zip(ps[:3],cell["pair_information"],strict=True):kl_check((q,ps[3]),fw,y)
        checks+=5
    need(checks==240 and r["robust_preference_agreement"] is True and r["selected_epistemic_proposal"]["profile"]=="COMPACT_TRIAL" and r["selected_epistemic_proposal"]["mode"]=="normal" and r["selected_executor_compatible"] is True and len(r["frozen_target_forecasts"])==16,"observed_rank")
    ps=[(Q(1,3),)*3]*4;zero=m.information(ps,(Q(1,4),)*4)
    need(zero["information_nats"]<=2e-12 and zero["posterior_by_outcome"]==[["1/4"]*4]*3,"no_discrimination")
    tests={}
    for label,fn in (("invalid_probability",lambda:m.information(((Q(1),Q(0),Q(0)),(Q(1,3),)*3),(Q(1,2),)*2)),("invalid_prior",lambda:m.information(((Q(1,3),)*3,)*2,(Q(1,2),Q(1,3)))),("modified_forecast",lambda:m.proposal(dict(x,qualified_report=dict(x["qualified_report"],comparison=dict(x["qualified_report"]["comparison"],cycle8_forecasts=fs[:-1]))))),("false_adoption",lambda:m.proposal(dict(x,qualified_report=dict(x["qualified_report"],comparison=dict(x["qualified_report"]["comparison"],adoption=True)))))):
        try:fn()
        except ValueError:tests[label]=True
        else:need(False,label)
    r.update(independent_joint_information_checks=checks,conditional_posterior_outcomes_checked=checks*3,identical_models_zero_information=True,refusals=tests)
    put(dst,r)
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE")}
    a=read(out/"r50-normal.json") if (out/"r50-normal.json").is_file() else None
    b=read(out/"r50-optimized.json") if (out/"r50-optimized.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and a is not None and a==b and a["status"]=="R50_CONDITIONAL_EPISTEMIC_COMPARISON" and a["independent_joint_information_checks"]==240 and a["conditional_posterior_outcomes_checked"]==720 and a["selected_executor_compatible"] is True and a["execution_policy_changed"] is False and a["model_calibrated"] is False and a["global_action"]=="NO_CHANGE" and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R50_PREUPLOAD_PASS" if ok else "R50_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None
    try:
        need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R50_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success"),"steps")
        need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"scope")
        a=read(f/"final-zip-audit.json")
        need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
        b=(d/"r50-normal.json").read_bytes();c=(d/"r50-optimized.json").read_bytes()
        need(b==c and sha(b)==pre["files"]["r50-normal.json"]==pre["files"]["r50-optimized.json"] and sha((d/"r50-input.json").read_bytes())==pre["files"]["r50-input.json"],"persisted")
        r=json.loads(b);need(all(r[k] is False for k in ("adoption","authority","execution_permission","model_calibrated","cycle8_executed","execution_policy_changed")) and r["global_action"]=="NO_CHANGE" and r["new_native_worker_trials"]==0,"no_authority")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R50_EPISTEMIC_SANDBOX_PASS" if ok else "R50_EPISTEMIC_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(t).resolve() for t in a]
    if op=="bind":bind(*p)
    elif op=="replay":replay(*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
