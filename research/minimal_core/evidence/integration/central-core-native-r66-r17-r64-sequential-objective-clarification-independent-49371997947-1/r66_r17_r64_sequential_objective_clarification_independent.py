"""R64 distinct-runner independent sequential clarification certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Use primitive unnormalized objective masses and integer signal kernels for
the sequential Bellman problem, and R62 independent normalized posterior
opportunity-loss pricing at each acquisition leaf. No R64 runtime solver
or restricted LP vertex enumerator is used to derive the numeric result.
"""
import copy,hashlib,importlib.util,itertools,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r64-sequential-objective-clarification-49334869096-1"
RUN=49334869096;HEAD="ce13701aacc9624e22400b29bd691a19709a7bb1"
RUNNER="GitHub Actions 1000449756";BOOT="86b17b0a-cbaa-430d-990a-8e961d06f3e3"
ZIP="248307691bb9c10a24371749c6d3a111eac9afabb69cc82e4f56b7fd8603b4e9"
PRE="7a0f0b29e4970f91eee63e7e06ef8ce102f44699";FINAL="dafeb669af7e600823968853ade6636c0a78b823";AUDIT="3a3302bb343e9fb90fb8361c9c18ccc7618c6c94"
REPORT="63d458bac85b1e728d6483230c6546f81858c2fc2f8dd4e3ca245cf0d4a4ba6b"
INPUT="590223fb847311e793760d30ece30fa24b6895ce2be9253191a32d1291177787"
CERT="e1048ce365fae65bdb3512d5b34764050dab01c9a9beff4f1a84425e9184709a"
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),
   "NOISY":((6,1,1),(1,6,1),(1,1,6))}
ACT=("STOP","ERASURE","NOISY");MUL={"STOP":0,"ERASURE":1,"NOISY":2}
FEES=(F(0),F(1,1024),F(1,64));H=2;CAP=32
ZERO=(F(0),)*3

def need(ok,label):
    if not ok:raise ValueError("R64-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def vec(v):return tuple(map(F,v))
def ss(v):return list(map(str,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
def driver():
    p=REPO/"research/minimal_core/integration/r66_r17_r64_sequential_objective_clarification.py"
    need(blob(p.read_bytes())=="7df1199819c6bd95cb02e1029de6742de3e1d127","driver_pin")
    s=importlib.util.spec_from_file_location("r64_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def steps(z,y,x,a,d,ref):return z.steps(y,x,a,d,ref)+("R64_INDEPENDENT",)
def fixed_files(z,y,x,d):return dict(z.fixed_files(y,x,d),**{"r64-input.json":INPUT,"r64-normal.json":REPORT,"r64-optimized.json":REPORT,"r64-certificate-audit.json":CERT})

def primitive(raw):
    g=math.gcd(*raw);need(min(raw)>=0 and g>0,"primitive")
    return tuple(x//g for x in raw),g
def mass(w):
    q=math.lcm(*(x.denominator for x in w));return primitive(tuple(int(x*q) for x in w))[0]
def weights(m):
    return tuple(F(x,sum(m)) for x in m)
def key(h,m):return str(h)+":"+",".join(ss(weights(m)))

def sequential(leaf,fee,success):
    """Independent homogeneous Bellman recursion. For positive signal mass
    m*K[:,s], its primitive child contributes gcd/8 times child value.
    A zero-mass signal contributes zero to the scalar but still retains a
    replayable feasible uniform-weight policy for off-support objectives.
    """
    @lru_cache(None)
    def solve(h,m):
        need(0<=h<=H and primitive(m)[0]==m,"state")
        S=sum(m);w=weights(m);p=leaf(w);G=vec(p["regrets"])
        need(vec(p["weights"])==w and p["conditional_success"]==success and p["execution_permission"] is False and F(p["weighted_regret"])==dot(w,G) and min(G)>=0,"leaf")
        offers=[dict(action="STOP",gross=ss(G),fees=ss(ZERO),queries=ss(ZERO),weighted_regret=str(dot(w,G)),policy=p,branches=[])]
        vals=[dot(m,G)]
        if h>0:
            for act,kernel in K.items():
                childlist=[];parts=[]
                value=S*fee*MUL[act]
                for s in range(len(kernel[0])):
                    raw=tuple(m[r]*kernel[r][s] for r in range(3))
                    if sum(raw):n,g=primitive(raw)
                    else:n,g=(1,1,1),0
                    child,cv=solve(h-1,n)
                    q=F(sum(raw),8*S)
                    value+=F(g,8)*cv
                    parts.append(child["offers"][child["selected"]])
                    childlist.append(dict(signal=s,mass=str(q),posterior=ss(weights(n)),zero_mass=g==0,child=key(h-1,n)))
                need(tuple(sum(F(x["mass"])*F(x["posterior"][r]) for x in childlist) for r in range(3))==w and sum(F(x["mass"]) for x in childlist)==1,"martingale")
                # Conditional vectors include off-support objectives.
                def coord(field,constant):
                    return tuple(constant+sum(F(kernel[r][s],8)*F(c[field][r]) for s,c in enumerate(parts)) for r in range(3))
                G=coord("gross",F(0));A=coord("fees",fee*MUL[act]);N=coord("queries",F(1))
                need(min(G)>=0 and all(0<=n<=h for n in N) and all(0<=a<=2*fee*h for a in A) and value==dot(m,tuple(x+y for x,y in zip(G,A,strict=True))),"homogeneous_disintegration")
                vals.append(value);offers.append(dict(action=act,gross=ss(G),fees=ss(A),queries=ss(N),weighted_regret=str(value/S),branches=childlist))
        i=min(range(len(vals)),key=lambda i:(vals[i],i))
        return dict(id=key(h,m),remaining=h,weights=ss(w),offers=offers,selected=i),vals[i]
    def certificate(h,w):
        m=mass(w);root,value=solve(h,m);nodes={}
        def gather(n):
            if n["id"] in nodes:return
            nodes[n["id"]]=n
            for o in n["offers"]:
                for br in o["branches"]:
                    child,_=solve(n["remaining"]-1,mass(vec(br["posterior"])))
                    need(child["id"]==br["child"],"child_id");gather(child)
        gather(root);o=root["offers"][root["selected"]]
        result=dict(weights=ss(w),horizon=h,root=root["id"],root_action=o["action"],gross_regrets=o["gross"],conditional_fees=o["fees"],conditional_queries=o["queries"],regrets=ss(tuple(x+y for x,y in zip(vec(o["gross"]),vec(o["fees"]),strict=True))),weighted_regret=str(value/sum(m)),nodes=[nodes[k] for k in sorted(nodes)],conditional_success=success,execution_permission=False)
        return result
    return certificate,solve.cache_clear

def derive(report,r63,r62,r60,r58,p57,g,a,ref):
    need(report["schema"]=="r64-sequential-objective-clarification-v1" and report["status"]=="R64_CONDITIONAL_SEQUENTIAL_OBJECTIVE_CLARIFICATION" and report["memory_head"]==ref.JOIN and report["checkpoint_digest"]==ref.CHECKPOINT,"report")
    for t in (report,r63,r62,r60):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(report["objective_scope"]=="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and report["clarification_scope"]=="AT_MOST_TWO_ADAPTIVE_PRE_ACQUISITION_SIGNALS_CONDITIONALLY_INDEPENDENT_GIVEN_FIXED_OBJECTIVE_AND_INDEPENDENT_OF_LATENT_ACQUISITION_STATE" and report["fee_scope"]=="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION" and report["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE","study_scope")
    need(report["channels"]=={a:[ss(tuple(F(x,8) for x in r)) for r in k] for a,k in K.items()} and report["fee_units"]==ss(FEES) and report["fee_multipliers"]==MUL and report["horizon"]==H and report["pricing_limit"]==CAP and report["prior_git_archives"]==56 and report["raw_failure_artifacts"]==1,"fixed_menu")
    price,clear=a.model(r60,r58,p57,g)
    pg={(x["budget"],x["prior_id"]):x for x in r63["groups"]};bg={(x["budget"],x["prior_id"]):x for x in r62["groups"]}
    known={(x["reward"],x["budget"],x["prior_id"],x["mode"]):x for x in r60["policy_results"]}
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(a.PRIORS,a.PRIORS)]
    need(len(pg)==len(bg)==36 and len(known)==972,"parent_coverage")
    seen=set();games=rounds=added=nodes=edges=leaf_weights=embeds=0
    improved=[];feesummary=[dict(fee=str(f),strict_improvement=0,second_query_used=0) for f in FEES]
    for group in report["groups"]:
        b,j=group["budget"],group["prior_id"];k=b,j
        need(k in pg and k not in seen and group["execution_permission"] is False,"group");seen.add(k)
        parent=pg[k];old=bg[k];p=grid[j];base=F(old["upper"])
        need(vec(group["joint_prior"])==vec(parent["joint_prior"])==vec(old["joint_prior"])==p and base==F(old["lower"])==F(parent["baseline_robust_regret"])==F(group["no_query_value"]) and group["historical_deterministic_obstruction"]==parent["historical_deterministic_obstruction"],"parent")
        success=old["rounds"][0]["pricing"]["conditional_success"]
        vstar=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in a.REWARDS)
        @lru_cache(None)
        def leaf(w):return price(b,j,p,w,vstar)
        vals=[];need(len(group["fee_cases"])==len(parent["optional"])==3,"fees")
        for fi,(fee,row,one) in enumerate(zip(FEES,group["fee_cases"],parent["optional"],strict=True)):
            cert,release=sequential(leaf,fee,success)
            def verify_price(observed,h,w):
                nonlocal nodes,edges
                actual=cert(h,w);need(actual==observed,"independent_mass_certificate:"+str(k)+":"+str(fee)+":"+str(h))
                nodes+=len(actual["nodes"]);edges+=sum(len(o["branches"]) for n in actual["nodes"] for o in n["offers"])
                return vec(actual["regrets"])
            prev=F(one["upper"])
            need(one["status"]=="EXACT_FULL_STATED_FINITE_CLASS" and prev==F(one["lower"])==F(row["one_step_value"])<=base and one["menu"]==["SKIP","ERASURE","NOISY"] and F(one["fee_unit"])==F(row["fee_unit"])==fee and row["horizon"]==H and row["execution_permission"] is False,"one_step")
            w1=vec(one["rounds"][-1]["dual_weights"]);d1=verify_price(row["one_step_pricing"],1,w1)
            need(dot(w1,d1)==prev,"embedded_optimum");embeds+=1
            priorcols={c["id"]:c for c in one["initial_columns"]+one["added_columns"]};cols={}
            need(len(row["initial_columns"])==len(one["mixture"])>0,"seed_count")
            for seed,m in zip(row["initial_columns"],one["mixture"],strict=True):
                c=priorcols[m["id"]];q=F(int(c["action"]!="SKIP"));cost=F(c["fee"])
                expect=dict(id="R63_"+c["id"],source_parent=c["id"],root_action="STOP" if c["action"]=="SKIP" else c["action"],regrets=c["regrets"],gross_regrets=c["gross_regrets"],conditional_fees=ss((cost,)*3),conditional_queries=ss((q,)*3),execution_permission=False)
                need(seed==expect and seed["id"] not in cols,"seed");cols[seed["id"]]=seed
            seq=row["rounds"];new=row["added_columns"];cursor=0
            need(1<=len(seq)<=CAP,"round_count")
            for i,rr in enumerate(seq):
                w=vec(rr["dual_weights"]);t=F(rr["restricted_value"])
                need(rr["round"]==i and len(w)==3 and min(w)>=0 and sum(w)==1 and min(dot(w,vec(c["regrets"])) for c in cols.values())==t,"dual_feasible")
                mu=rr["mixture"];ids=[m["id"] for m in mu];probs=[F(m["probability"]) for m in mu]
                need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and all(k in cols for k in ids) and min(probs)>0 and sum(probs)==1,"primal_feasible")
                def avg(field):
                    return tuple(sum(z*F(cols[k][field][r]) for k,z in zip(ids,probs,strict=True)) for r in range(3))
                e=avg("regrets");need(e==vec(rr["expected_regret"]) and max(e)==dot(w,e)==t and all(dot(w,vec(cols[k]["regrets"]))==t for k in ids),"weak_duality_equality")
                witness=rr["pricing"];v=verify_price(witness,H,w);lo=dot(w,v)
                need(0<=lo<=t<=prev and rr["strict_violation"]==(lo<t),"separation")
                if i+1<len(seq):
                    c=dict(id="PRICE_"+str(i),root_action=witness["root_action"],regrets=witness["regrets"],gross_regrets=witness["gross_regrets"],conditional_fees=witness["conditional_fees"],conditional_queries=witness["conditional_queries"],source_round=i,execution_permission=False)
                    need(lo<t and cursor<len(new) and new[cursor]==c and c["id"] not in cols and all(v!=vec(o["regrets"]) for o in cols.values()),"append");cols[c["id"]]=c;cursor+=1
                else:need(lo==t,"full_class_exactness")
            need(cursor==len(new) and F(row["lower"])==F(row["upper"])==t and F(row["gap"])==0 and row["status"]=="EXACT_FULL_STATED_FINITE_CLASS" and row["mixture"]==mu,"global")
            G=avg("gross_regrets");A=avg("conditional_fees");N=avg("conditional_queries")
            roots={act:sum((z for k,z in zip(ids,probs,strict=True) if cols[k]["root_action"]==act),F(0)) for act in ACT}
            used=any(n>roots["ERASURE"]+roots["NOISY"] for n in N)
            need(e==vec(row["expected_regret"])==tuple(x+y for x,y in zip(G,A,strict=True)) and G==vec(row["conditional_gross_regret"]) and A==vec(row["conditional_query_fees"]) and N==vec(row["conditional_query_counts"]) and all(0<=n<=H for n in N) and all(0<=x<=2*fee*H for x in A),"mixture_replay")
            need(sum(roots.values())==1 and row["root_action_probabilities"]=={act:str(z) for act,z in roots.items()} and row["second_query_used"]==used and F(row["improvement_vs_one_step_lower"])==F(row["improvement_vs_one_step_upper"])==prev-t and F(row["improvement_vs_no_query_lower"])==base-t,"improvement")
            feesummary[fi]["strict_improvement"]+=int(t<prev);feesummary[fi]["second_query_used"]+=int(used)
            if t<prev:improved.append(dict(budget=b,prior_id=j,fee=str(fee),one_step_value=str(prev),two_step_value=str(t),improvement=str(prev-t),conditional_query_counts=ss(N),conditional_query_fees=ss(A),root_action_probabilities={act:str(z) for act,z in roots.items()}))
            vals.append(t);games+=1;rounds+=len(seq);added+=cursor;release()
        need(vals==sorted(vals) and (base!=0 or all(t==0 for t in vals)),"monotonic")
        n=leaf.cache_info().currsize;need(n==group["distinct_bellman_weights"],"leaf_coverage");leaf_weights+=n;leaf.cache_clear()
    clear()
    need(seen==set(pg)==set(bg) and (games,embeds,rounds,added,nodes,edges,len(improved))==(108,108,154,46,2610,5999,10),"coverage")
    need([(x["strict_improvement"],x["second_query_used"]) for x in feesummary]==[(6,6),(4,4),(0,0)],"fee_cases")
    need(tuple(report[k] for k in ("group_cases","fee_cases","one_step_embedding_checks","exact_cases","strict_sequential_improvement_cases","second_query_used_cases","pricing_rounds","new_columns"))==(36,108,108,108,10,10,154,46),"report_counts")
    return dict(group_cases=36,fee_cases=games,one_step_embedding_checks=embeds,exact_cases=games,strict_sequential_improvement_cases=len(improved),second_query_used_cases=sum(x["second_query_used"] for x in feesummary),pricing_rounds=rounds,new_columns=added,dag_nodes_checked=nodes,signal_edges_checked=edges,distinct_leaf_weights=leaf_weights,fee_summary=feesummary,positive_improvements=improved,method="PRIMITIVE_OBJECTIVE_MASS_INTEGER_SIGNAL_BELLMAN_NORMALIZED_ACQUISITION_LOSS_AND_WEAK_DUALITY",**ref.SCOPE,**ref.FLAGS)

def compare(archive,out):
    z=driver();y,x,a,d,ref,c=z.deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49334869096-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_SANDBOX_PASS" and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16781197536" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="3c334913a7f206b81d6493c9d85708af10d4061b" and fr["evidence_tree"]=="ff8104d0be33fc45d29ce32d253da885e6702eb5" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_final")
    api=read(out/"49334869096-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    need(archive.stat().st_size==4435806 and sha(archive.read_bytes())==ZIP,"sandbox_zip")
    order=("r64-normal.json","r63-normal.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==341 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        rb=f.read("r64-normal.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        z.final_gate(pre,rb,aa,fr["steps"],scope,D,y,x,a,d,ref)
        for n,h in fixed_files(z,y,x,d).items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fresh_fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        old=derive(*(json.loads(f.read(n)) for n in order),a,ref)
    args=[read(out/n) for n in order];fresh=derive(*args,a,ref);need(old==fresh,"independent_reproduction")
    for label,mut in (("authority",lambda t:t.update(authority=True)),("channel",lambda t:t["channels"]["ERASURE"][0].__setitem__(0,"1")),("one_step",lambda t:t["groups"][0]["fee_cases"][0].update(one_step_value="1")),("dual",lambda t:t["groups"][0]["fee_cases"][0]["rounds"][0].update(dual_weights=["1","1","0"])),("sequential_node",lambda t:t["groups"][0]["fee_cases"][0]["rounds"][0]["pricing"]["nodes"][0].update(selected=1))):
        bad=copy.deepcopy(args[0]);mut(bad)
        try:derive(bad,*args[1:],a,ref)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run!=RUN and runner!=RUNNER and boot!=BOOT and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    ctx=ref.oracle().context();need(ctx==read(out/"r60-main-context.json"),"context")
    put(out/"r64-independent-result.json",dict(status="R64_INDEPENDENT_SEQUENTIAL_OBJECTIVE_CLARIFICATION_PASS",sandbox=old,fresh=fresh,sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=57,raw_failure_artifacts=1,group_cases_checked=72,fee_cases_checked=216,one_step_embedding_checks=216,exact_cases_checked=216,pricing_rounds_checked=308,new_column_checks=92,strict_sequential_improvement_checks=20,second_query_used_checks=20,dag_nodes_checked=5220,signal_edges_checked=11998,distinct_leaf_weights_checked=old["distinct_leaf_weights"]+fresh["distinct_leaf_weights"],independent_tamper_refusals=True,main_context=ctx,current_main_certified=False,**ref.SCOPE,**ref.FLAGS))

def valid(r,ref,scope):
    need(r["status"]=="R64_INDEPENDENT_SEQUENTIAL_OBJECTIVE_CLARIFICATION_PASS" and r["sandbox"]==r["fresh"] and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(scope["run_id"])!=RUN and r["runner"]==scope["runner"]!=RUNNER and r["boot"]!=BOOT and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    req=dict(prior_git_archives_reaudited=57,raw_failure_artifacts=1,group_cases_checked=72,fee_cases_checked=216,one_step_embedding_checks=216,exact_cases_checked=216,pricing_rounds_checked=308,new_column_checks=92,strict_sequential_improvement_checks=20,second_query_used_checks=20,dag_nodes_checked=5220,signal_edges_checked=11998,independent_tamper_refusals=True,current_main_certified=False)
    need(all(r[k]==v for k,v in req.items()) and r["main_context"]==ref.oracle().context(),"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    f=r["fresh"];need(tuple(f[k] for k in ("group_cases","fee_cases","one_step_embedding_checks","exact_cases","pricing_rounds","new_columns","strict_sequential_improvement_cases","second_query_used_cases","dag_nodes_checked","signal_edges_checked"))==(36,108,108,108,154,46,10,10,2610,5999) and len(f["positive_improvements"])==10 and all(F(x["improvement"])>0 for x in f["positive_improvements"]) and [(v["strict_improvement"],v["second_query_used"]) for v in f["fee_summary"]]==[(6,6),(4,4),(0,0)] and r["distinct_leaf_weights_checked"]==2*f["distinct_leaf_weights"]>0,"summary")

def preupload(out):
    z=driver();y,x,a,d,ref,c=z.deps();st={k:os.environ[k] for k in steps(z,y,x,a,d,ref)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==d.MAIN,"steps")
        valid(read(out/"r64-independent-result.json"),ref,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        need(all(sha((out/n).read_bytes())==h for n,h in fixed_files(z,y,x,d).items()),"fixed")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R64_INDEPENDENT_PREUPLOAD_PASS" if ok else "R64_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=d.HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,aa,st,scope,z,y,x,a,d,ref):
    need(pre["status"]=="R64_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(z,y,x,a,d,ref),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==d.MAIN and pre["historical_main"]==d.HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r64-independent-result.json"]==sha(rb) and all(pre["files"][n]==h for n,h in fixed_files(z,y,x,d).items()),"binding")
    valid(json.loads(rb),ref,scope)

def final(f):
    z=driver();y,x,a,d,ref,c=z.deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r64-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,scope,z,y,x,a,d,ref)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        need(read(p/"r60-main-context.json")==ref.oracle().context(),"context")
        for bs,zz,ss0 in ((rb+b" ",aa,scope),(rb,dict(aa,git_subtree="0"*40),scope),(rb,dict(aa,zip_sha256="0"*64),scope),(rb,aa,dict(scope,observed_main=d.HISTORICAL))):
            try:final_gate(pre,bs,zz,st,ss0,z,y,x,a,d,ref)
            except ValueError:pass
            else:need(False,"tamper")
        ok=True;h=sha(rb)
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_INDEPENDENT_PASS" if ok else "R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_INDEPENDENT_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=d.HISTORICAL,current_main_certified=False,independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
