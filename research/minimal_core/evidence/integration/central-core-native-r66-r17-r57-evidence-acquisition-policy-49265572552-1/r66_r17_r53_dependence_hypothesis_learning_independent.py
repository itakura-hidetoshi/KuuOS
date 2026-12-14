"""R53 independent eight-hypothesis audit with direct joint-law information.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Uses R52's independent finite-law oracle, not the R53 learning runtime.
No general dependence identification, new observation, calibration or dispatch.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r53-dependence-hypothesis-learning-49249253548-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49249253548;OLD_HEAD="e8e21e60224e6e4acab9a607b222df490f4f08f0"
OLD_RUNNER="GitHub Actions 1000449660";OLD_BOOT="db30677c-f157-41d7-b5d8-ee789f4144a4"
OLD_ZIP="e42a194fd13e7713a312286c8b069069de80190ab9ac370b5a4be2121d6a1d88"
INPUT="77643168d7dae67141be9a7489d8b1cf7c7b4b1cde6c013ba09db78afac20f20"
REPORT="1379691e80cb68b5b7a04eff3e1fe73cfaeb06c0c8009638c0f03101368a705a"
PINPUT="41bf6b5403fc18ef5593f3f875721a20ca39391a097987d9f3d9a14df0dfe944"
PREPORT="e61379e6b09e85e0667d114dcc28122a18432d0d393ef5304bb35517c7c28f03"
IR="71296f965fc0aed3d0f5ac4bbf748f6ec60e28f798bc85c42a7b89f15fc096fa"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
DEPS=("SHARED_LATENT_PERSISTENCE","FROZEN_INDEPENDENT_REDRAW")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R53-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def close(x,y,tol,label):
    need(type(x) in (int,float) and math.isfinite(x) and math.isfinite(y) and abs(x-y)<=tol,label)
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r52_epistemic_sibling_join_independent.py","438d2ef465bdaf17b00346ba435a85c221c22d4b","r53_independent_a52")
def strings(x):return list(map(str,x))
def norm(p,n):
    need(len(p)==n and all(x>0 for x in p) and sum(p,Q())==1,"positive_distribution")
def groups(p):
    return tuple(sum(p[2*m:2*m+2],Q()) for m in range(4)),tuple(sum((p[2*m+d] for m in range(4)),Q()) for d in range(2))
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def divergence(p,q):return math.fsum(float(a)*math.log(float(a/b)) for a,b in zip(p,q,strict=True) if a)
def direct_information(joint):
    # Direct discrete joint KL, independent from R53's posterior KL/entropy route.
    rows=[sum(r,Q()) for r in joint]
    cols=[sum((r[k] for r in joint),Q()) for k in range(len(joint[0]))]
    need(sum(rows,Q())==sum(cols,Q())==1 and all(x>0 for x in rows+cols),"joint_domain")
    return math.fsum(float(a)*math.log(float(a/(rows[i]*cols[k]))) for i,r in enumerate(joint) for k,a in enumerate(r) if a)
def check_information(saved,ps,w):
    n=len(ps[0]);norm(w,8);need(len(ps)==8,"hypothesis_domain")
    for p in ps:norm(p,n)
    joint=[[w[h]*ps[h][k] for k in range(n)] for h in range(8)]
    mix=tuple(sum((joint[h][k] for h in range(8)),Q()) for k in range(n));norm(mix,n)
    post=[tuple(joint[h][k]/mix[k] for h in range(8)) for k in range(n)]
    for q in post:norm(q,8)
    need(tuple(sum((mix[k]*post[k][h] for k in range(n)),Q()) for h in range(8))==tuple(w),"martingale")
    mw,dw=groups(w);mp=[];dp=[]
    for q in post:
        a,b=groups(q);mp.append(a);dp.append(b)
    jM=[[joint[2*m][k]+joint[2*m+1][k] for k in range(n)] for m in range(4)]
    jD=[[sum((joint[2*m+d][k] for m in range(4)),Q()) for k in range(n)] for d in range(2)]
    IJ=direct_information(joint);IM=direct_information(jM);ID=direct_information(jD)
    # Conditional mutual informations by explicit conditioned joint laws.
    CDM=math.fsum(float(mw[m])*direct_information([[joint[2*m+d][k]/mw[m] for k in range(n)] for d in range(2)]) for m in range(4))
    CMD=math.fsum(float(dw[d])*direct_information([[joint[2*m+d][k]/dw[d] for k in range(n)] for m in range(4)]) for d in range(2))
    vals=dict(joint=IJ,model=IM,dependence=ID,dependence_given_model=CDM,model_given_dependence=CMD)
    need(min(vals.values())>=-2e-12,"nonnegative_information")
    close(IJ,IM+CDM,2e-12,"chain_M");close(IJ,ID+CMD,2e-12,"chain_D")
    close(IJ,entropy(w)-math.fsum(float(a)*entropy(q) for a,q in zip(mix,post,strict=True)),2e-12,"entropy")
    close(IJ,math.fsum(float(a)*divergence(q,w) for a,q in zip(mix,post,strict=True)),2e-12,"expected_KL")
    need(saved==dict(prior=strings(w),mixture=strings(mix),posterior_by_outcome=[strings(q) for q in post],model_posterior_by_outcome=[strings(q) for q in mp],dependence_posterior_by_outcome=[strings(q) for q in dp],information_nats=saved["information_nats"]) and set(saved["information_nats"])==set(vals),"exact_posterior")
    for k,v in vals.items():close(saved["information_nats"][k],v,2e-12,"information:"+k)
    return mix,post,vals
def singles(ps):return [tuple(sum(p[3*i:3*i+3],Q()) for i in range(3)) for p in ps]
def projection(one,two):
    sm,sp,si=one;pm,pp,pi=two
    for i in range(3):
        need(sum(pm[3*i:3*i+3],Q())==sm[i] and tuple(sum((pm[3*i+j]*pp[3*i+j][h] for j in range(3)),Q())/sm[i] for h in range(8))==sp[i],"projection")
    for k in ("joint","model","dependence"):need(si[k]<=pi[k]+2e-12,"data_processing:"+k)
def evaluate(inp,parent,report,r,a):
    state=report["checkpoint"];comp=report["comparison"]
    need(inp==dict(schema="r53-dependence-input-v1",memory_head=JOIN,checkpoint_digest=dig(state),parent_input_digest=dig(parent),parent_report_digest=dig(report),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["82c20d139557a432f3b3d2fc2c95af107e805625","a1531d02e385c028286ba1509a0f12a3c70d1ba3"],prior_archive_count=32),"input")
    need(state["head"]==JOIN and state["cycle"]==9 and len(state["records"])==state["unique_runner_clusters"]==19 and dig(state)=="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8" and comp["observed_counts"]==[1,2] and comp["stochastic_independence_certified"] is False and report["next_plan"]["cycle9_executed"] is False,"parent")
    fs=parent["forecasts"];fc=report["next_plan"]["forecast_candidates"]
    old={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs};new={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fc}
    need(len(fs)==len(fc)==len(old)==len(new)==64,"forecasts")
    cells={(u["view"],u["dirichlet_family_prior"]):u for u in comp["conditional_updates"]};need(len(cells)==12,"parent_cases")
    cases=r["cases"];need(len(cases)==36,"case_domain");i=0;cond_checks=projections=post_checks=future_checks=0;stats={1:[],2:[]};ratios=[]
    for v in VIEWS:
        ff=[old[v,"COMPACT_TRIAL","normal",m] for m in MODELS];gg=[new[v,"COMPACT_TRIAL","normal",m] for m in MODELS]
        # Independent R52 conditional law construction, no R53 candidate functions.
        past=[];future=[]
        for f,g in zip(ff,gg,strict=True):
            for sh in (True,False):
                past.append(tuple(x for row in a.joint_matrix(f,sh) for x in row))
                future.append(tuple(x for row in a.joint_matrix(g if sh else f,sh) for x in row))
        cost=Q(gg[0]["expected_cpu_usec"]);need(0<cost<=720000000 and all(Q(f["expected_cpu_usec"])==cost for f in gg),"historical_cost")
        for pi in PRIORS:
            mw=((1-pi)/3,)*3+(pi,);u=cells[v,str(pi)]
            need(u["dependence_bounds"]["posterior_coordinate_bounds"]==[["0","1"]]*4,"unrestricted_bounds")
            for lam in PRIORS:
                t=cases[i];i+=1;dw=(lam,1-lam);w=tuple(mw[m]*dw[d] for m in range(4) for d in range(2))
                hist=check_information(t["historical_pair"],past,w);mix,post,iv=hist
                # Independently derive first-outcome marginal and its posterior.
                sm=tuple(sum(mix[3*j:3*j+3],Q()) for j in range(3))
                sp=[tuple(sum((mix[3*j+k]*post[3*j+k][h] for k in range(3)),Q())/sm[j] for h in range(8)) for j in range(3)]
                singlelaws=singles(past)
                for j in range(3):
                    exact=tuple(w[h]*singlelaws[h][j]/sm[j] for h in range(8))
                    need(sp[j]==exact and groups(exact)[1]==dw,"historical_single_dependence_null")
                close(t["historical_single_dependence_information_nats"],0.,2e-12,"zero_D_information")
                projections+=1
                for d,key in enumerate(("shared_latent","independent_redraw")):
                    saved=u[key]
                    for j,q in enumerate(post):
                        den=groups(q)[1][d]
                        need(strings(tuple(q[2*m+d]/den for m in range(4)))==saved["posterior_by_outcome"][j],"R52_conditional_model")
                        cond_checks+=1
                    need(sum((mw[m]*past[2*m+d][5] for m in range(4)),Q())==Q(saved["observed_likelihood"]),"R52_likelihood")
                q=post[5];qm,qd=groups(q);need(q==post[7],"sibling_order")
                bf=Q(u["shared_latent"]["observed_likelihood"])/Q(u["independent_redraw"]["observed_likelihood"])
                need(qd[0]/qd[1]==lam/(1-lam)*bf,"dependence_odds")
                need(t==dict(view=v,dirichlet_family_prior=str(pi),shared_dependence_prior=str(lam),historical_pair=t["historical_pair"],historical_single_dependence_information_nats=t["historical_single_dependence_information_nats"],observed_counts=[1,2],observed_joint_posterior=strings(q),observed_model_posterior=strings(qm),observed_dependence_posterior=strings(qd),dependence_bayes_factor=str(bf),realized_joint_kl_nats=t["realized_joint_kl_nats"],realized_dependence_kl_nats=t["realized_dependence_kl_nats"],future_options=t["future_options"]),"case")
                close(t["realized_joint_kl_nats"],divergence(q,w),2e-12,"realized_joint_KL");close(t["realized_dependence_kl_nats"],divergence(qd,dw),2e-12,"realized_D_KL")
                post_checks+=9;ratios.append(qd[0]);opts=t["future_options"];need(len(opts)==2,"option_domain")
                results=[]
                for n,opt,ps in zip((1,2),opts,(singles(future),future),strict=True):
                    res=check_information(opt["predictive"],ps,q);results.append(res);vals=res[2];sec=float(cost*n)/1e6
                    need(opt==dict(clusters=n,worker_trials=4*n,expected_cpu_usec=str(cost*n),predictive=opt["predictive"],dependence_information_per_cpu_second=opt["dependence_information_per_cpu_second"],joint_information_per_cpu_second=opt["joint_information_per_cpu_second"],cost_scope="R52_HISTORICAL_MEAN_FOUR_WORKER_CPU_NOT_RUNTIME_GUARANTEE",new_observation=False),"option_fields")
                    close(opt["dependence_information_per_cpu_second"],vals["dependence"]/sec,2e-15,"D_rate")
                    close(opt["joint_information_per_cpu_second"],vals["joint"]/sec,2e-15,"joint_rate")
                    stats[n].append((vals["dependence"],vals["joint"],vals["dependence"]/sec,vals["joint"]/sec));future_checks+=1
                projection(*results);projections+=1
    need((i,cond_checks,post_checks,projections,future_checks)==(36,648,324,72,72),"coverage")
    opts=r["options"];need(len(opts)==2,"rank_domain");rates={}
    for n,opt in zip((1,2),opts,strict=True):
        need(opt["clusters"]==n and opt["worker_trials"]==4*n,"rank_option")
        keys=("worst_dependence_information_nats","worst_joint_information_nats","worst_dependence_information_per_cpu_second","worst_joint_information_per_cpu_second")
        rates[n]=tuple(min(t[k] for t in stats[n]) for k in range(4))
        for k,name in enumerate(keys):close(opt[name],rates[n][k],2e-12 if k<2 else 2e-15,"worst:"+name)
    dep_order=sorted((1,2),key=lambda n:-rates[n][2]);joint_order=sorted((1,2),key=lambda n:-rates[n][3])
    need(rates[dep_order[0]][2]-rates[dep_order[1]][2]>2e-15 and rates[joint_order[0]][3]-rates[joint_order[1]][3]>2e-15 and dep_order==[2,1] and joint_order==[1,2],"objective_disagreement")
    need(r==dict(schema="r53-joint-dependence-learning-v1",status="R53_CONDITIONAL_MODEL_AND_DEPENDENCE_LEARNING",cycle=9,memory_head=JOIN,checkpoint_digest=dig(state),parent_input_digest=dig(parent),parent_report_digest=dig(report),prior_archive_count=32,unique_runner_clusters=19,observed_counts=[1,2],hypothesis_order=[dict(model=m,dependence=d) for m in MODELS for d in DEPS],hypothesis_count=8,prior_scope="FACTORIZED_RESEARCH_SENSITIVITY_NOT_CALIBRATED",historical_dependence_scope="TWO_CONDITIONAL_MECHANISMS_NOT_EXHAUSTIVE",future_scope="COMPACT_NORMAL_ONLY_SHARED_PERSISTENCE_VERSUS_FROZEN_REDRAW_NO_CROSS_CONTEXT_TRANSFER",cases=cases,case_count=36,historical_posteriors_checked=324,R52_conditional_model_posteriors_checked=648,exact_projection_checks=72,future_information_evaluations=72,options=opts,conditional_dependence_epistemic_preference_clusters=2,unrestricted_dependence_bounds="ALL_MODEL_COORDINATES_0_TO_1_RETAINED",dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NONEXHAUSTIVE_DEPENDENCE_HYPOTHESES_AND_NO_EXECUTION_AUTHORITY",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS),"report_scope")
    return dict(memory_head=JOIN,checkpoint_digest=dig(state),hypothesis_count=8,case_count=36,historical_posteriors_checked=324,R52_conditional_model_posteriors_checked=648,exact_projection_checks=72,future_information_evaluations=72,information_chain_rule_checks=216,historical_single_dependence_null_checks=36,dependence_posterior_min=str(min(ratios)),dependence_posterior_max=str(max(ratios)),dependence_preference_clusters=2,joint_preference_clusters=1,objective_preference_disagreement=True,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def compare(z,out):
    a=oracle();a48,_,_=a.oracle().oracles()
    pre=a48.archive(z,657421,149,OLD_ZIP,"1c657f4dd3d99d85397439387b70c7909bcc98a8")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="8a7da58c03328fed2420ea15d2c8d62f2e625819" and blob(ap.read_bytes())=="ec644fe2f7add5492352624dcd6ee57a270e82ec" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49249253548-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R53_DEPENDENCE_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16733485413" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="1ed02c06748aa481cf0dc8c4b801738d11f89d51" and fr["evidence_tree"]=="14e5ad321ddf530d609fdcfbc47e06faa18a5274" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R53_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and aa["exact_member_count"]==149 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49249253548-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r53-input.json");r=f.read("r53-normal.json");p=f.read("r52-input.json");pr=f.read("r52-normal.json");ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(r)==REPORT and sha(p)==PINPUT and sha(pr)==PREPORT and r==f.read("r53-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        old=evaluate(json.loads(b),json.loads(p),json.loads(pr),json.loads(r),a)
    for name,data in (("r53-input.json",b),("r53-normal.json",r),("r53-optimized.json",r),("r52-input.json",p),("r52-normal.json",pr)):need((out/name).read_bytes()==data,"exact_replay:"+name)
    x=read(out/"r53-input.json");parent=read(out/"r52-input.json");report=read(out/"r52-normal.json");v=read(out/"r53-normal.json")
    fresh=evaluate(x,parent,report,v,a);need(fresh==old,"independent_agreement")
    for label in ("posterior","information","scope"):
        bad=json.loads(r)
        if label=="posterior":bad["cases"][0]["observed_joint_posterior"][0]="0"
        elif label=="information":bad["cases"][0]["future_options"][1]["predictive"]["information_nats"]["dependence"]=0.5
        else:bad["dependence_identified"]=True
        try:evaluate(x,parent,report,bad,a)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r53-independent-result.json",dict(status="R53_INDEPENDENT_DEPENDENCE_LEARNING_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=33,case_count=72,historical_posteriors_checked=648,R52_conditional_model_posteriors_checked=1296,exact_projection_checks=144,future_information_evaluations=144,information_chain_rule_checks=432,historical_single_dependence_null_checks=72,independent_tamper_refusals=True,objective_preference_disagreement=True,dependence_preference_clusters=2,joint_preference_clusters=1,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r53-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R53_INDEPENDENT_DEPENDENCE_LEARNING_PASS" and r.get("R52_conditional_model_posteriors_checked")==1296 and r.get("future_information_evaluations")==144 and r.get("objective_preference_disagreement") is True and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R53_INDEPENDENT_PREUPLOAD_PASS" if ok else "R53_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R53_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r53-independent-result.json"]==sha(rb) and pre["files"]["r53-input.json"]==INPUT and pre["files"]["r53-normal.json"]==pre["files"]["r53-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R53_INDEPENDENT_DEPENDENCE_LEARNING_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==33 and r["case_count"]==72 and r["historical_posteriors_checked"]==648 and r["R52_conditional_model_posteriors_checked"]==1296 and r["exact_projection_checks"]==144 and r["future_information_evaluations"]==144 and r["information_chain_rule_checks"]==432 and r["historical_single_dependence_null_checks"]==72 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["sandbox"],r["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and t["objective_preference_disagreement"] is True and t["dependence_preference_clusters"]==2 and t["joint_preference_clusters"]==1 and t["unrestricted_dependence_bounds_retained"] is True and t["dependence_identified"] is False and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==t["new_observation_clusters"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r53-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R53_DEPENDENCE_INDEPENDENT_PASS" if ok else "R53_DEPENDENCE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
