"""R64 parent archive binding, sequential certificates and Sandbox gates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent normalized base pricing is also replayed here; distinct-runner
R64 certification is a subsequent gate, not claimed by this Sandbox.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q

HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r63-robust-objective-clarification-independent-49299488556-1"
RUN=49299488556;HEAD="39f6f4b58453cbd5cdcf894683b51352504664c9"
RUNNER="GitHub Actions 1000449751";BOOT="0110198f-0f05-426f-99ab-21b21159bd22"
ZIP="9dd95ffc1aee20dcc7e0572cff78247e5c1987694343b65988385ff6d407ce28"
PRE="5c46ed384de56d26e9251521c83f7ec1b82061f3";FINAL="8f555d6824b2dccca440d27b30498947b1c7b875";AUDIT="379e8f83b5139ae0df4f4cc5ff7aa23297097c1c"
REPORT="ed6e4e92778e0f0d3843bde785f0132e0d2ddabf14723fe9ea4a84518fe857de"
IR="491e1fae54b00f9e4f5526245dcf3b070e73b02641f515e1c66ec67dd510fced"
INPUT="69f044963334c134516bc4ee64359a826d6c22753c51402f2a9c36f68d65cebc"
CERT="4c4e365423636b214127bd3117359c7a5454009fc131fa6dd3b396a8f88f1d7e"

def need(ok,label):
    if not ok:raise ValueError("R64:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent():return load("research/minimal_core/integration/r66_r17_r63_robust_objective_clarification_independent.py","3b9f0a1cba88a8fe2ffd785f7011e4fcf3c6b393","r64_a63")
def core():return load("runtime/kuuos_native_active_self_organization_sequential_objective_clarification_v0_25.py","f681712944d43d638ab11dd63f4f4c7086c7eaa8","r64_core")
def deps():
    y=parent();x=y.driver();a=x.parent();d=a.driver();ref=d.oracle();c=d.core()
    return y,x,a,d,ref,c
def steps(y,x,a,d,ref):return y.steps(x,a,d,ref)+("R64_BIND","R64_POLICY","R64_RESTORE","R64_CERTIFICATE")
def fixed_files(y,x,d):return y.fixed_files(x,d)
def vec(v):return tuple(map(Q,v))
def ss(v):return list(map(str,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def bind(z,out):
    y,x,a,d,ref,c=deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49299488556-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R63_ROBUST_OBJECTIVE_CLARIFICATION_INDEPENDENT_PASS" and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16759251372" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="1cf634061eabd1a867a4153bd7a7a65a6fbdb90a" and fr["evidence_tree"]=="1c3d5823e41925ffa861afb4c50fa8d10962ebb2" and fr["independent_result_sha256"]==IR and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49299488556-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    need(z.stat().st_size==3400595 and sha(z.read_bytes())==ZIP,"parent_zip")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==330 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"parent_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"parent_member:"+n)
        rb=f.read("r63-independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        y.final_gate(pre,rb,aa,fr["steps"],scope,x,a,d,ref);need(sha(rb)==IR,"parent_result")
        old=json.loads(rb)
        for n,h in fixed_files(y,x,d).items():need(sha(f.read(n))==h and pre["files"][n]==h and f.read(n)==(out/n).read_bytes(),"fixed_file:"+n)
    now=read(out/"r63-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and old["boot"]==BOOT and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_parent")
    need(now["main_context"]==ref.oracle().context()==read(out/"r60-main-context.json") and now["current_main_certified"] is False,"main_context")
    put(out/"r64-parent-binding.json",dict(status="R63_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",old_run=RUN,old_runner=RUNNER,old_boot=BOOT,fresh_run=now["run_id"],fresh_runner=now["runner"],fresh_boot=now["boot"],archive_sha256=ZIP,old_independent_result_sha256=IR,fresh_independent_result_sha256=sha((out/"r63-independent-result.json").read_bytes()),prior_git_archives=56,parent_final_receipt_blob=FINAL,parent_zip_audit_blob=AUDIT,**ref.FLAGS))
    put(out/"r64-input.json",dict(schema="r64-sequential-objective-clarification-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(read(out/"r63-normal.json")),parent_summary_digest=c.dig(old["fresh"]),parent_file_sha256=fixed_files(y,x,d),parent_independent_result_sha256=IR,parent_final_receipt_blob=FINAL,parent_zip_sha256=ZIP,fixed_native_root=d.ROOT,fixed_native_tree=d.ROOT_TREE,prior_git_archives=56,raw_failure_artifacts=1))

ORDER=("r63-normal.json","r63-independent-result.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
def inputs(out,y,x,a,d,ref):
    inp=read(out/"r64-input.json")
    need(inp["parent_file_sha256"]==fixed_files(y,x,d) and all(sha((out/n).read_bytes())==h for n,h in fixed_files(y,x,d).items()) and inp["parent_independent_result_sha256"]==IR and inp["parent_final_receipt_blob"]==FINAL and inp["parent_zip_sha256"]==ZIP and inp["fixed_native_root"]==d.ROOT and inp["fixed_native_tree"]==d.ROOT_TREE,"binding")
    b=read(out/"r64-parent-binding.json")
    need(b["status"]=="R63_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and b["fresh_independent_result_sha256"]==sha((out/"r63-independent-result.json").read_bytes()) and all(b[k]==v for k,v in ref.FLAGS.items()) and read(out/"r60-main-context.json")==ref.oracle().context(),"fresh_binding")
    return inp,[read(out/n) for n in ORDER]

def replay(out,dst):
    y,x,a,d,ref,c=deps();r=core();inp,args=inputs(out,y,x,a,d,ref)
    for label,ii,pp in (("memory",dict(inp,memory_head="0"*64),args[0]),("authority",inp,dict(args[0],authority=True)),("archive",dict(inp,prior_git_archives=55),args[0])):
        try:r.evaluate(ii,pp,*args[1:],c,ref)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,r.evaluate(inp,*args,c,ref))

def verify(report,parent_report,r62,ref):
    """Check full sequential DAG certificates and weak-duality witnesses
    independently of the source vertex enumerator and recursive composition.
    Terminal pricing is additionally reconstructed in certificate().
    """
    R=core();C=R.CHANNELS;M=R.MULT;H=R.HORIZON
    need(report["status"]=="R64_CONDITIONAL_SEQUENTIAL_OBJECTIVE_CLARIFICATION" and report["schema"]=="r64-sequential-objective-clarification-v1" and report["memory_head"]==ref.JOIN and report["checkpoint_digest"]==ref.CHECKPOINT and report["prior_git_archives"]==56 and report["raw_failure_artifacts"]==1,"report")
    need(all(report[k]==v for k,v in ref.FLAGS.items()) and all(report[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(report["clarification_scope"]=="AT_MOST_TWO_ADAPTIVE_PRE_ACQUISITION_SIGNALS_CONDITIONALLY_INDEPENDENT_GIVEN_FIXED_OBJECTIVE_AND_INDEPENDENT_OF_LATENT_ACQUISITION_STATE" and report["objective_scope"]=="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and report["fee_scope"]=="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION" and report["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE","study_scope")
    need(report["channels"]=={k:[ss(r) for r in z] for k,z in C.items()} and report["fee_units"]==ss(R.FEES) and report["fee_multipliers"]==M and report["horizon"]==2 and report["pricing_limit"]==R.LIMIT,"menu")
    pg={(g["budget"],g["prior_id"]):g for g in parent_report["groups"]};bg={(g["budget"],g["prior_id"]):g for g in r62["groups"]};seen=set()
    counters=dict(fee_cases=0,one_step_embedding_checks=0,exact_cases=0,strict_sequential_improvement_cases=0,second_query_used_cases=0,pricing_rounds=0,new_columns=0)
    checked_nodes=checked_edges=0
    def check_price(cert,h,w,fee,success,p):
        nonlocal checked_nodes,checked_edges
        need(cert["horizon"]==h and vec(cert["weights"])==w and min(w)>=0 and sum(w)==1 and cert["execution_permission"] is False and cert["conditional_success"]==success,"price")
        nodes={n["id"]:n for n in cert["nodes"]};need(len(nodes)==len(cert["nodes"]),"duplicate_node")
        done={}
        def key(k,b):return str(k)+":"+",".join(ss(b))
        def visit(k,b):
            nonlocal checked_nodes,checked_edges
            id=key(k,b)
            if id in done:return done[id]
            n=nodes[id];need(n["remaining"]==k and vec(n["weights"])==b,"node")
            offers=n["offers"];need([o["action"] for o in offers]==(["STOP",*C] if k else ["STOP"]),"all_actions")
            for offer in offers:
                action=offer["action"];G=vec(offer["gross"]);F=vec(offer["fees"]);N=vec(offer["queries"])
                need(len(G)==len(F)==len(N)==3 and min(G)>=0 and all(0<=v<=2*fee*k for v in F) and all(0<=v<=k for v in N),"vector_bounds")
                if action=="STOP":
                    policy=offer["policy"]
                    need(offer["branches"]==[] and vec(policy["regrets"])==G and vec(policy["weights"])==b and Q(policy["weighted_regret"])==dot(b,G) and policy["conditional_success"]==success and policy["execution_permission"] is False and Q(policy["expected_cost"])==dot(p,vec(policy["conditional_cost"])) and F==N==(Q(0),)*3,"stop_policy")
                else:
                    K=C[action];B=offer["branches"];need(k>0 and len(B)==len(K[0]),"branches")
                    gg=[Q(0)]*3;ff=[fee*M[action]]*3;nn=[Q(1)]*3
                    for s,br in enumerate(B):
                        joint=tuple(b[r]*K[r][s] for r in range(3));q=sum(joint);post=tuple(z/q for z in joint) if q else (Q(1,3),)*3
                        need(br["signal"]==s and Q(br["mass"])==q and vec(br["posterior"])==post and br["zero_mass"]==(q==0) and br["child"]==key(k-1,post),"posterior")
                        g,f,nq=visit(k-1,post)
                        for r in range(3):gg[r]+=K[r][s]*g[r];ff[r]+=K[r][s]*f[r];nn[r]+=K[r][s]*nq[r]
                        checked_edges+=1
                    need(tuple(gg)==G and tuple(ff)==F and tuple(nn)==N,"sequential_composition")
                    need(sum(Q(br["mass"]) for br in B)==1 and tuple(sum(Q(br["mass"])*Q(br["posterior"][r]) for br in B) for r in range(3))==b,"martingale")
                need(Q(offer["weighted_regret"])==dot(b,tuple(x+y for x,y in zip(G,F,strict=True))),"weighted")
            i=min(range(len(offers)),key=lambda i:(Q(offers[i]["weighted_regret"]),i))
            need(n["selected"]==i,"bellman_minimum")
            v=offers[i];done[id]=(vec(v["gross"]),vec(v["fees"]),vec(v["queries"]));checked_nodes+=1;return done[id]
        G,F,N=visit(h,w);D=tuple(x+y for x,y in zip(G,F,strict=True));root=nodes[key(h,w)]
        need(set(done)==set(nodes) and cert["root"]==key(h,w) and cert["root_action"]==root["offers"][root["selected"]]["action"] and vec(cert["gross_regrets"])==G and vec(cert["conditional_fees"])==F and vec(cert["conditional_queries"])==N and vec(cert["regrets"])==D and Q(cert["weighted_regret"])==dot(w,D),"root")
        return D
    def game(row,parent,fee,base,success,p):
        prev=Q(parent["upper"]);need(prev==Q(parent["lower"])==Q(row["one_step_value"]) and row["horizon"]==H and Q(row["fee_unit"])==fee and row["execution_permission"] is False,"game_parent")
        d1=check_price(row["one_step_pricing"],1,vec(parent["rounds"][-1]["dual_weights"]),fee,success,p)
        need(dot(vec(parent["rounds"][-1]["dual_weights"]),d1)==prev,"horizon_one")
        parentcols={c["id"]:c for c in parent["initial_columns"]+parent["added_columns"]}
        cols={}
        need(len(row["initial_columns"])==len(parent["mixture"]),"seed_count")
        for col,m in zip(row["initial_columns"],parent["mixture"],strict=True):
            c=parentcols[m["id"]];q=Q(int(c["action"]!="SKIP"));f=Q(c["fee"])
            expect=dict(id="R63_"+c["id"],source_parent=c["id"],root_action="STOP" if c["action"]=="SKIP" else c["action"],regrets=c["regrets"],gross_regrets=c["gross_regrets"],conditional_fees=ss((f,)*3),conditional_queries=ss((q,)*3),execution_permission=False)
            need(col==expect and col["id"] not in cols,"seed");cols[col["id"]]=col
        rounds=row["rounds"];added=row["added_columns"];cursor=0;lows=[];need(1<=len(rounds)<=R.LIMIT,"rounds")
        for i,rr in enumerate(rounds):
            w=vec(rr["dual_weights"]);t=Q(rr["restricted_value"]);need(rr["round"]==i and len(w)==3 and min(w)>=0 and sum(w)==1 and min(dot(w,vec(c["regrets"])) for c in cols.values())==t,"dual")
            mu=rr["mixture"];ids=[m["id"] for m in mu];mass=[Q(m["probability"]) for m in mu]
            need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and all(k in cols for k in ids) and min(mass)>0 and sum(mass)==1,"primal")
            def avg(k):return tuple(sum(z*Q(cols[i][k][r]) for z,i in zip(mass,ids,strict=True)) for r in range(3))
            E=avg("regrets");need(E==vec(rr["expected_regret"]) and max(E)==dot(w,E)==t and all(dot(w,vec(cols[k]["regrets"]))==t for k in ids),"duality")
            cert=rr["pricing"];d=check_price(cert,H,w,fee,success,p);lo=dot(w,d);lows.append(lo)
            need(0<=lo<=t<=prev<=base and rr["strict_violation"]==(lo<t),"separation")
            if i+1<len(rounds):
                expected=dict(id="PRICE_"+str(i),root_action=cert["root_action"],regrets=cert["regrets"],gross_regrets=cert["gross_regrets"],conditional_fees=cert["conditional_fees"],conditional_queries=cert["conditional_queries"],source_round=i,execution_permission=False)
                need(lo<t and cursor<len(added) and added[cursor]==expected and expected["id"] not in cols and d not in [vec(c["regrets"]) for c in cols.values()],"append")
                cols[expected["id"]]=expected;cursor+=1
            else:need(lo==t or len(rounds)==R.LIMIT,"stop")
        L=max(lows);U=t
        need(cursor==len(added) and Q(row["lower"])==L<=U==Q(row["upper"]) and Q(row["gap"])==U-L and row["status"]==("EXACT_FULL_STATED_FINITE_CLASS" if lo==t else "BOUNDED_PRICING_CAP") and row["mixture"]==mu,"bounds")
        G=avg("gross_regrets");F=avg("conditional_fees");N=avg("conditional_queries");m={a:sum((z for z,i in zip(mass,ids,strict=True) if cols[i]["root_action"]==a),Q()) for a in M}
        need(E==vec(row["expected_regret"])==tuple(x+y for x,y in zip(G,F,strict=True)) and G==vec(row["conditional_gross_regret"]) and F==vec(row["conditional_query_fees"]) and N==vec(row["conditional_query_counts"]) and all(0<=v<=H for v in N) and all(0<=v<=2*fee*H for v in F),"replay")
        used=any(v>m["ERASURE"]+m["NOISY"] for v in N)
        need(row["root_action_probabilities"]=={a:str(z) for a,z in m.items()} and row["second_query_used"]==used and Q(row["improvement_vs_one_step_lower"])==prev-U and Q(row["improvement_vs_one_step_upper"])==prev-L and Q(row["improvement_vs_no_query_lower"])==base-U,"improvement")
        counters["fee_cases"]+=1;counters["one_step_embedding_checks"]+=1;counters["exact_cases"]+=int(lo==t);counters["strict_sequential_improvement_cases"]+=int(U<prev);counters["second_query_used_cases"]+=int(used);counters["pricing_rounds"]+=len(rounds);counters["new_columns"]+=len(added)
        return L,U
    for g in report["groups"]:
        k=g["budget"],g["prior_id"];need(k in pg and k not in seen and g["execution_permission"] is False,"group");seen.add(k);parent=pg[k];b=bg[k];base=Q(b["upper"]);p=vec(g["joint_prior"])
        need(p==vec(parent["joint_prior"])==vec(b["joint_prior"]) and base==Q(b["lower"])==Q(parent["baseline_robust_regret"])==Q(g["no_query_value"]) and g["historical_deterministic_obstruction"]==parent["historical_deterministic_obstruction"] and len(g["fee_cases"])==3,"group_parent")
        success=b["rounds"][0]["pricing"]["conditional_success"]
        vals=[game(row,pr,fee,base,success,p) for row,pr,fee in zip(g["fee_cases"],parent["optional"],R.FEES,strict=True)]
        need(all(x[0]<=y[1] for x,y in zip(vals,vals[1:])) and (base!=0 or all(v[1]==0 for v in vals)),"monotonic")
    need(seen==set(pg)==set(bg) and len(seen)==report["group_cases"]==36 and counters["fee_cases"]==108 and all(report[k]==v for k,v in counters.items()),"coverage")
    return dict(status="R64_SEQUENTIAL_DAG_AND_GAME_CERTIFICATES_PASS",group_cases=36,dag_nodes_checked=checked_nodes,signal_edges_checked=checked_edges,**counters,**ref.FLAGS)

def certificate(out):
    y,x,a,d,ref,c=deps();r=core();inp,args=inputs(out,y,x,a,d,ref);p=out/"r64-normal.json"
    need(p.read_bytes()==(out/"r64-optimized.json").read_bytes(),"optimized")
    normal=read(p)
    independent=r.evaluate(inp,*args,c,ref,independent_factory=a.model)
    need(normal==independent,"normalized_base_reconstruction")
    del independent
    summary=verify(normal,args[0],args[2],ref)
    put(out/"r64-certificate-audit.json",dict(report_sha256=sha(p.read_bytes()),normalized_base_pricing_recomputed=True,distinct_runner_certified=False,**summary))

def expected(out,p,ref):
    return dict(report_sha256=sha(p.read_bytes()),normalized_base_pricing_recomputed=True,distinct_runner_certified=False,**verify(read(p),read(out/"r63-normal.json"),read(out/"r62-normal.json"),ref))

def preupload(out):
    y,x,a,d,ref,c=deps();st={k:os.environ[k] for k in steps(y,x,a,d,ref)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==d.MAIN,"steps")
        p=out/"r64-normal.json";need(p.read_bytes()==(out/"r64-optimized.json").read_bytes() and read(out/"r64-certificate-audit.json")==expected(out,p,ref),"certificate");ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R64_PREUPLOAD_PASS" if ok else "R64_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=d.HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,aa,st,scope,p,y,x,a,d,ref):
    need(pre["status"]=="R64_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(y,x,a,d,ref),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==d.MAIN and pre["historical_main"]==d.HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r64-normal.json"]==pre["files"]["r64-optimized.json"]==sha(rb) and all(pre["files"][n]==h for n,h in fixed_files(y,x,d).items()),"binding")
    need(read(p/"r64-certificate-audit.json")==expected(p,p/"r64-normal.json",ref),"certificate")

def final(f):
    y,x,a,d,ref,c=deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r64-normal.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,scope,p,y,x,a,d,ref)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        need(read(p/"r60-main-context.json")==ref.oracle().context(),"context")
        for bs,zz,ss0 in ((rb+b" ",aa,scope),(rb,dict(aa,git_subtree="0"*40),scope),(rb,dict(aa,zip_sha256="0"*64),scope),(rb,aa,dict(scope,observed_main=d.HISTORICAL))):
            try:final_gate(pre,bs,zz,st,ss0,p,y,x,a,d,ref)
            except ValueError:pass
            else:need(False,"tamper")
        ok=True;h=sha(rb)
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_SANDBOX_PASS" if ok else "R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_SANDBOX_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=d.HISTORICAL,current_main_certified=False,result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","certificate","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
