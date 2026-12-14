"""R65 independent full-class scalar pricing and rational duality.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent derivation uses absolute unnormalized history masses and integer
interval intersections, not the v0.26 conditional-kernel Bellman or simplex.
Synthetic finite scope only. Prior acquisition pricing is the independent R62 oracle.
"""
import hashlib,importlib.util,itertools,json,os,sys,zipfile,copy
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r65-dependence-robust-objective-clarification-49375404737-1"
RUN=49375404737;HEAD="0fb12d9f361a0374635a5f607b0f1e3017cda3d6";RUNNER="GitHub Actions 1000449761";BOOT="807f01f3-ebfa-4006-ab46-fee1cf0fc321"
ZIP="bdce96dccc2ad152c3a820c70a69b922bfb7c773b3fed244b4950d0d293671de"
PRE="87415de4d6d597699ae32173088f64bdb705855e";FINAL="c5884c620e2196b111199a61da56368571e57483";AUDIT="34d10c96c120f6a8f2e950989af2364e5b1695eb"
REPORT="88adb8f8f2d1b0453e16099609d00be14d8589adab3f24f4625160bb43c62bf3"
CERT="362678fb9ab9ee009d8a02654c60428ec77e446e95ee494c9313133c65e41cf1"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
MODELS=("INDEPENDENT","SHARED_LATENT","DUPLICATE","MIXED")
N=12;S=tuple(itertools.product(MODELS,range(3)))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),"NOISY":((6,1,1),(1,6,1),(1,1,6))}
M={"ERASURE":1,"NOISY":2};FEES=(F(),F(1,1024),F(1,64))
def need(ok,label):
    if not ok:raise ValueError("R65-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def v(x):return tuple(map(F,x))
def ss(x):return list(map(str,x))
def dot(x,y):return sum((a*b for a,b in zip(x,y,strict=True)),F())
def expand(x):return tuple(x[r] for _,r in S)
def simplex(w):return bool(w) and min(w)>=0 and sum(w)==1
def driver():
    p=REPO/"research/minimal_core/integration/r66_r17_r65_dependence_robust_objective_clarification.py"
    need(blob(p.read_bytes())=="74affa75fee32faf70085a74f7bce814359a1db4","driver_pin")
    s=importlib.util.spec_from_file_location("r65_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def steps(z):return z.steps(*z.deps()[:-1])+("R65_INDEPENDENT",)
def scope_flags(ref,x):
    need(all(x[k]==a for k,a in ref.FLAGS.items()) and all(x[k]==a for k,a in ref.SCOPE.items()),"scope")

def overlap(a,s,b,t):
    return max(0,min(sum(a[:s+1]),sum(b[:t+1]))-max(sum(a[:s]),sum(b[:t])))
@lru_cache(None)
def prob(h,i):
    m,r=S[i]
    if not h:return F(1)
    q,s=h[0];a=K[q][r]
    if len(h)==1:return F(a[s],8)
    need(len(h)==2,"horizon")
    z,t=h[1];b=K[z][r]
    independent=F(a[s]*b[t],64)
    shared=F(overlap(a,s,b,t),8)
    if m=="INDEPENDENT":return independent
    if m=="SHARED_LATENT":return shared
    if m=="DUPLICATE":return F(a[s],8) if q==z and s==t else F() if q==z else independent
    return (independent+shared)/2

def kernels():
    n=0
    for i in range(N):
        for q,z in itertools.product(K,repeat=2):
            a,b=K[q][S[i][1]],K[z][S[i][1]]
            J=[[prob(((q,s),(z,t)),i) for t in range(len(b))] for s in range(len(a))]
            need(all(x>=0 for row in J for x in row) and tuple(map(sum,J))==tuple(F(x,8) for x in a) and tuple(sum(row[t] for row in J) for t in range(len(b)))==tuple(F(x,8) for x in b),"joint_marginals")
            if q==z and S[i][0] in ("SHARED_LATENT","DUPLICATE"):
                need(all(J[s][t]==0 for s in range(len(a)) for t in range(len(b)) if s!=t),"duplicate")
            n+=1
    return n

def replay_tree(tree,fee,success,price=None,w=None):
    """Forward replay using absolute trajectory probabilities, no posterior products."""
    g=[F()]*N;f=[F()]*N;n=[F()]*N;end=[F()]*N;nodes=0
    def walk(t,h):
        nonlocal nodes
        nodes+=1;action=t["action"];P=tuple(prob(h,i) for i in range(N))
        if action=="STOP":
            p=t["terminal"];loss=v(p["regrets"]);ww=v(p["weights"])
            need(len(loss)==len(ww)==3 and simplex(ww) and min(loss)>=0 and dot(ww,loss)==F(p["weighted_regret"]) and p["conditional_success"]==success and p["execution_permission"] is False,"leaf")
            if price is not None:
                need(price(ww)==p,"independent_acquisition_leaf")
            if w is not None:
                mass=tuple(w[i]*P[i] for i in range(N));s=sum(mass)
                if s:need(ww==tuple(sum(mass[i] for i,(_,r) in enumerate(S) if r==j)/s for j in range(3)),"leaf_belief")
            for i,(_,r) in enumerate(S):
                end[i]+=P[i];g[i]+=P[i]*loss[r]
            return
        need(action in K and len(h)<2 and [b["signal"] for b in t["branches"]]==list(range(len(K[action][0]))),"tree_action")
        for i in range(N):
            f[i]+=P[i]*fee*M[action];n[i]+=P[i]
        for b in t["branches"]:
            child=h+((action,b["signal"]),)
            if w is not None:
                parent=sum(w[i]*P[i] for i in range(N));mass=tuple(w[i]*prob(child,i) for i in range(N));s=sum(mass)
                if parent:
                    need(F(b["mass"])==s/parent and (not s or v(b["posterior"])==tuple(x/s for x in mass)),"branch_belief")
            walk(b["tree"],child)
    walk(tree,())
    need(end==[F(1)]*N and all(0<=x<=2 for x in n) and all(0<=x<=4*fee for x in f),"trajectory_mass")
    return tuple(g),tuple(f),tuple(n),nodes

def bellman(w,fee,price):
    """Absolute masses m_i(h)=w_i P(h|i); no normalization of joint state."""
    calls=0
    @lru_cache(None)
    def V(h):
        nonlocal calls
        calls+=1
        m=tuple(w[i]*prob(h,i) for i in range(N));s=sum(m)
        if not s:return F()
        W=tuple(sum(m[i] for i,(_,r) in enumerate(S) if r==j) for j in range(3))
        stop=s*F(price(tuple(x/s for x in W))["weighted_regret"])
        if len(h)==2:return stop
        offers=[stop]
        for q in K:
            offers.append(s*fee*M[q]+sum(V(h+((q,t),)) for t in range(len(K[q][0]))))
        return min(offers)
    return V(()),calls

def oldtree(cert):
    ns={n["id"]:n for n in cert["nodes"]}
    def walk(k):
        n=ns[k];t=n["offers"][n["selected"]]
        if t["action"]=="STOP":return dict(action="STOP",terminal=t["policy"])
        return dict(action=t["action"],branches=[dict(signal=b["signal"],tree=walk(b["child"])) for b in t["branches"]])
    return walk(cert["root"])

def derive(report,r64,r63,r62,r60,r58,p57,g,a,ref,c):
    scope_flags(ref,report)
    need(report["status"]=="R65_FINITE_DEPENDENCE_RESEARCH" and report["models"]==list(MODELS) and report["states"]==[list(x) for x in S] and report["memory_head"]==c.JOIN and report["checkpoint_digest"]==c.CHECKPOINT and report["prior_git_archives"]==58 and report["raw_failure_artifacts"]==1 and report["dispatch_decision"]=="HOLD_NO_CALIBRATED_DEPENDENCE_OR_AUTHORITY","report")
    count=dict(joint_tables=kernels(),groups=0,cases=0,exact_cases=0,pricing_rounds=0,pricing_nodes=0,tree_nodes=0,independent_recovery=0,naive_worse=0,robust_better_naive=0,strict_improvement=0)
    need(report["model_checks"]==dict(state_count=12,joint_tables=count["joint_tables"],marginal_preservation=True,duplicate_no_new_information_given_model=True),"model_checks")
    raw,clear=a.model(r60,r58,p57,g)
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    def groups(t):return {(x["budget"],x["prior_id"]):x for x in t["groups"]}
    old,one,base=map(groups,(r64,r63,r62));seen=set();summaries=[];feesummary={str(f):[0,0,0] for f in FEES}
    need(set(old)==set(one)==set(base) and len(old)==36,"parent_coverage")
    for row in report["groups"]:
        b,j=k=row["budget"],row["prior_id"];need(k in old and k not in seen,"group");seen.add(k);count["groups"]+=1
        prior=v(row["joint_prior"]);need(prior==v(old[k]["joint_prior"])==v(one[k]["joint_prior"]) and row["historical_deterministic_obstruction"]==old[k]["historical_deterministic_obstruction"] and row["execution_permission"] is False,"group_binding")
        success=base[k]["rounds"][0]["pricing"]["conditional_success"]
        star=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(b,j,prior,w,star)
        def check_price(p,w,fee):
            need(len(w)==N and simplex(w),"price_weights")
            gg,ff,nn,nodes=replay_tree(p["tree"],fee,success,price,w)
            dd=tuple(x+y for x,y in zip(gg,ff,strict=True))
            z,n=bellman(w,fee,price);count["pricing_nodes"]+=n;count["tree_nodes"]+=nodes
            need(gg==v(p["gross"]) and ff==v(p["fees"]) and nn==v(p["queries"]) and dd==v(p["regrets"]) and z==dot(w,dd)==F(p["weighted"]),"full_class_minimum")
            return dd,z
        vals=[]
        for t,u,o,fee in zip(row["fee_cases"],one[k]["optional"],old[k]["fee_cases"],FEES,strict=True):
            need(F(t["fee"])==F(u["fee_unit"])==F(o["fee_unit"])==fee and t["execution_permission"] is False,"fee")
            lo0=F(o["upper"]);hi0=F(u["upper"]);need(lo0==F(o["lower"])==F(t["r64_value"]) and hi0==F(u["lower"])==F(t["r63_value"]),"parent_exact")
            _,r=check_price(t["independent_recovery"],v(o["rounds"][-1]["dual_weights"])+(F(),)*9,fee);need(r==lo0,"independent_recovery");count["independent_recovery"]+=1
            uc={x["id"]:x for x in u["initial_columns"]+u["added_columns"]}
            oc={x["id"]:x for x in o["initial_columns"]+o["added_columns"]}
            def onecol(k):
                x=uc[k];gg=expand(v(x["gross_regrets"]));ff=(F(x["fee"]),)*N;nn=(F(int(x["action"]!="SKIP")),)*N
                need(tuple(a+b for a,b in zip(gg,ff,strict=True))==expand(v(x["regrets"])),"parent_col")
                return dict(id="R63_"+k,regrets=ss(expand(v(x["regrets"]))),gross=ss(gg),fees=ss(ff),queries=ss(nn),source_parent=k)
            expected=[onecol(m["id"]) for m in u["mixture"]];naive=[]
            for m in o["mixture"]:
                x=oc[m["id"]]
                if "source_parent" in x:y=onecol(x["source_parent"])
                else:
                    tree=oldtree(o["rounds"][x["source_round"]]["pricing"])
                    gg,ff,nn,nodes=replay_tree(tree,fee,success,price);count["tree_nodes"]+=nodes
                    y=dict(id="R64_"+x["id"],regrets=ss(tuple(a+b for a,b in zip(gg,ff,strict=True))),gross=ss(gg),fees=ss(ff),queries=ss(nn),tree=tree)
                need(v(y["regrets"])[:3]==v(x["regrets"]) and v(y["gross"])[:3]==v(x["gross_regrets"]) and v(y["fees"])[:3]==v(x["conditional_fees"]) and v(y["queries"])[:3]==v(x["conditional_queries"]),"old_policy_independent")
                naive.append((F(m["probability"]),y))
                if y["id"] not in [z["id"] for z in expected]:expected.append(y)
            def nav(field):return tuple(sum(q*F(y[field][i]) for q,y in naive) for i in range(N))
            nw=nav("regrets")
            need(sum(q for q,y in naive)==1 and max(nw[:3])==lo0 and t["r64_naive"]==dict(regrets=ss(nw),gross=ss(nav("gross")),fees=ss(nav("fees")),queries=ss(nav("queries")),mixture=[dict(id=y["id"],probability=str(q)) for q,y in naive]),"naive_replay")
            cols=t["columns"];need(cols[:len(expected)]==expected and len({x["id"] for x in cols})==len(cols),"initial_columns")
            size=len(expected);lower=lo0;last=None
            need(1<=len(t["rounds"])<=64,"rounds")
            for ii,rr in enumerate(t["rounds"]):
                W,P=v(rr["dual"]),v(rr["primal"]);ds=[v(x["regrets"]) for x in cols[:size]];value=F(rr["value"]);E=v(rr["expected"])
                need(len(W)==N and len(P)==len(ds) and simplex(W) and simplex(P) and E==tuple(sum(P[l]*d[i] for l,d in enumerate(ds)) for i in range(N)) and max(E)==dot(W,E)==value and min(dot(W,d) for d in ds)==value,"primal_dual")
                dd,L=check_price(rr["pricing"],W,fee)
                need(L<=value and lo0<=value<=hi0 and value<=max(nw),"bounds");lower=max(lower,L);count["pricing_rounds"]+=1
                if last is not None:need(value<=last,"restricted_monotone")
                last=value
                if ii+1<len(t["rounds"]):
                    need(L<value and dd not in ds and size<len(cols) and cols[size]==dict(id="PRICE_"+str(ii),**{x:rr["pricing"][x] for x in ("regrets","gross","fees","queries","tree")}),"column_append");size+=1
                else:need(L==value or len(t["rounds"])==64,"stop")
            need(size==len(cols) and lower==value==F(t["upper"])==F(t["lower"]) and F(t["gap"])==0 and t["exact"] is True,"exact")
            def avg(field):return tuple(sum(P[l]*F(x[field][i]) for l,x in enumerate(cols)) for i in range(N))
            gg,ff,nn=map(avg,("gross","fees","queries"))
            need(E==v(t["expected"])==tuple(a+b for a,b in zip(gg,ff,strict=True)) and gg==v(t["gross"]) and ff==v(t["fees"]) and nn==v(t["queries"]) and t["strict_improvement"]==(value<hi0),"mixture")
            count["cases"]+=1;count["exact_cases"]+=1;count["strict_improvement"]+=int(value<hi0);count["naive_worse"]+=int(max(nw)>lo0);count["robust_better_naive"]+=int(value<max(nw))
            s=feesummary[str(fee)];s[0]+=int(value<hi0);s[1]+=int(max(nw)>lo0);s[2]+=int(value<max(nw))
            summaries.append(dict(budget=b,prior_id=j,fee=str(fee),independent=str(lo0),robust=str(value),one_step=str(hi0),naive_worst=str(max(nw))))
            vals.append(value)
        need(vals==sorted(vals),"fee_monotone");price.cache_clear()
    clear()
    need(seen==set(old) and count["groups"]==report["group_cases"]==36 and count["cases"]==report["fee_cases"]==count["exact_cases"]==report["exact_cases"]==108 and count["strict_improvement"]==report["strict_robust_sequential_improvement_cases"]==10 and count["naive_worse"]==report["r64_naive_worst_cases_increased"]==10 and count["robust_better_naive"]==report["robust_improves_over_naive_cases"]==10 and count["pricing_rounds"]==129,"coverage")
    return dict(**count,fee_summary=feesummary,results=summaries,**ref.SCOPE,**ref.FLAGS)

def compare(archive,out):
    z=driver();o,old,y,x,a,d,ref,c=z.deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49375404737-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R65_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16801807738" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="26d544dca90394027153b6ebb9873723778df147" and fr["evidence_tree"]=="dc9da11092ea2e576ad0c14fc5f46caa2db9995d" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(all(fr[k]==val for k,val in ref.FLAGS.items()) and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["exact_member_count"]==357 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip_audit")
    api=read(out/"49375404737-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    need(archive.stat().st_size==4805988 and sha(archive.read_bytes())==ZIP,"sandbox_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==357 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        need(pre["status"]=="R65_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(z.steps(o,old,y,x,a,d,ref),"success") and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"preupload")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        for n,h in dict(o.fixed_files(old,y,x,d),**{"r65-normal.json":REPORT,"r65-optimized.json":REPORT,"r65-certificate-audit.json":CERT}).items():
            need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        frozen=[json.loads(f.read(n)) for n in ("r65-normal.json",)+z.ORDER]
    current=[read(out/n) for n in ("r65-normal.json",)+z.ORDER]
    need(frozen==current,"fixed_inputs")
    # Same exact input bytes on a new runner. Reconstruct independently once,
    # bind to both the archived and freshly reproduced report.
    result=derive(*current,a,ref,c)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run!=RUN and runner!=RUNNER and boot!=BOOT and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    put(out/"r65-independent-result.json",dict(status="R65_INDEPENDENT_FINITE_DEPENDENCE_PASS",sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,report_sha256=REPORT,sandbox_zip_sha256=ZIP,prior_git_archives_reaudited=59,raw_failure_artifacts=1,archived_fresh_inputs_equal=True,independent_derivation=result,current_main_certified=False,**ref.SCOPE,**ref.FLAGS))

def valid(r,ref,sc):
    need(r["status"]=="R65_INDEPENDENT_FINITE_DEPENDENCE_PASS" and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(sc["run_id"])!=RUN and r["runner"]==sc["runner"]!=RUNNER and r["boot"]!=BOOT and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["prior_git_archives_reaudited"]==59 and r["raw_failure_artifacts"]==1 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"result_identity")
    scope_flags(ref,r);s=r["independent_derivation"];scope_flags(ref,s)
    need(s["joint_tables"]==48 and s["groups"]==36 and s["cases"]==s["exact_cases"]==s["independent_recovery"]==108 and s["pricing_rounds"]==129 and s["strict_improvement"]==s["naive_worse"]==s["robust_better_naive"]==10 and len(s["results"])==108 and s["pricing_nodes"]>0 and s["tree_nodes"]>0,"result_coverage")
    need(len({(x["budget"],x["prior_id"],x["fee"]) for x in s["results"]})==108 and all(F(x["independent"])<=F(x["robust"])<=min(F(x["one_step"]),F(x["naive_worst"])) for x in s["results"]),"result_bounds")
def preupload(out):
    z=driver();o,old,y,x,a,d,ref,c=z.deps();st={k:os.environ[k] for k in steps(z)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        valid(read(out/"r65-independent-result.json"),ref,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R65_INDEPENDENT_PREUPLOAD_PASS" if ok else "R65_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,aa,st,sc,z,ref):
    need(pre["status"]=="R65_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(z),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r65-independent-result.json"]==sha(rb) and pre["files"]["r65-normal.json"]==pre["files"]["r65-optimized.json"]==REPORT and pre["files"]["r65-certificate-audit.json"]==CERT,"binding")
    valid(json.loads(rb),ref,sc)
def final(f):
    z=driver();o,old,y,x,a,d,ref,c=z.deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r65-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,sc,z,ref)
        for n,h0 in pre["files"].items():need(sha((p/n).read_bytes())==h0,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):
            try:final_gate(pre,b0,a0,st,s0,z,ref)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R65_INDEPENDENT_PASS" if ok else "R65_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
