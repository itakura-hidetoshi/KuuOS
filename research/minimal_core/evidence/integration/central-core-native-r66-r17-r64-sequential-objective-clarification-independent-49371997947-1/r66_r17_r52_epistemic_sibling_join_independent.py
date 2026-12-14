"""Independent audit of certified R51 sibling integration and dependence uncertainty.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R52 candidate-learning routine is used in the independent numerical audit.
Finite rational witness checks are not general formal proofs or calibration.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r52-epistemic-sibling-join-49244878896-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_RUN=49244878896;OLD_HEAD="f4098ef022854893ac4dae6a8d569ebb9e982966"
OLD_RUNNER="GitHub Actions 1000449651";OLD_BOOT="dd8a5935-442a-4023-9d2a-f67bb1d1e41e"
OLD_ZIP="2cd4b261d1c2edeef09da6fbc389091e7022faf8ab6005ca71bf162e51918217"
INPUT="41bf6b5403fc18ef5593f3f875721a20ca39391a097987d9f3d9a14df0dfe944"
REPORT="e61379e6b09e85e0667d114dcc28122a18432d0d393ef5304bb35517c7c28f03"
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
NEXT="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
PINS=((49240469111,"0e66131c7cc3ad098365ce80c63b7f554bc33b041496dad0201063a5e186f666","7bb3ab4728c3a3bb5c8512ce27583cff040d4624934f1d9a77017015d29f4f47","568e58f94830242aa796451a3e567398ce78f077"),(49242635309,"d90f5be7272a6e6e5215530a4e28d252866a4126f8ef9337f13ffcf981fd4ff5","01f4491cd785a0a792c325fa07c00bf4bb2c49718f94856ea8ec6a7563852b69","548b8db303a825b6b0f85c4b7496f09d64a0943c"))
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R52-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def node(**x):return dict(x,head=dig(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def close(x,y,tol,label):
    need(type(x) in (int,float) and math.isfinite(x) and math.isfinite(y) and abs(x-y)<=tol,label)
def oracle():
    p=HERE.with_name("r66_r17_r51_epistemic_native_execution_independent.py")
    need(blob(p.read_bytes())=="00aac897a20ce41fe7212d5f133bb2d3eca8aa44","oracle_pin")
    s=importlib.util.spec_from_file_location("r52_independent_a51",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def within_latent(t,r):
    return tuple((1-r)*math.comb(2,k)*t**k*(1-t)**(2-k)+r*((1-t) if k==0 else t if k==2 else Q()) for k in range(3))
def joint_matrix(f,shared):
    p=tuple(Q(x) for x in f["outcome_probabilities"]);q=f["posterior"]
    need(len(p)==3 and sum(p,Q())==1 and all(x>0 for x in p),"marginal")
    rows=[]
    for i in range(3):
        if not shared:cond=p
        elif f["model"]==MODELS[3]:
            a=q["alpha"];n=sum(a)
            need(tuple(Q(v,n) for v in a)==p,"dirichlet_prior")
            cond=tuple(Q(a[j]+int(i==j),n+1) for j in range(3))
        else:
            r=Q(q["rho"]);w=Q(q["high_latent_weight"]);hi=within_latent(Q(4,5),r);lo=within_latent(Q(1,5),r)
            need(tuple(w*x+(1-w)*y for x,y in zip(hi,lo,strict=True))==p,"latent_prior")
            h=w*hi[i]/p[i]
            cond=tuple(h*x+(1-h)*y for x,y in zip(hi,lo,strict=True))
        rows.append(tuple(p[i]*v for v in cond))
    need(all(v>0 for row in rows for v in row) and tuple(sum(row,Q()) for row in rows)==p and tuple(sum((rows[i][j] for i in range(3)),Q()) for j in range(3))==p and all(rows[i][j]==rows[j][i] for i in range(3) for j in range(3)),"joint_law")
    return rows
def joint_info(ps,w):
    n=len(ps[0])
    need(len(ps)==len(w)==4 and all(v>0 for v in w) and sum(w,Q())==1 and all(len(p)==n and all(v>0 for v in p) and sum(p,Q())==1 for p in ps),"distribution")
    joint=[[w[i]*ps[i][k] for k in range(n)] for i in range(4)]
    marg=[sum((row[k] for row in joint),Q()) for k in range(n)]
    post=[[joint[i][k]/marg[k] for i in range(4)] for k in range(n)]
    need(all(sum(q,Q())==1 for q in post) and [sum((marg[k]*post[k][i] for k in range(n)),Q()) for i in range(4)]==list(w),"martingale")
    mi=math.fsum(float(joint[i][k])*math.log(float(ps[i][k]/marg[k])) for i in range(4) for k in range(n))
    kl=[math.fsum(float(q[i])*math.log(float(q[i]/w[i])) for i in range(4)) for q in post]
    close(mi,math.fsum(float(p)*k for p,k in zip(marg,kl,strict=True)),2e-12,"expected_kl")
    close(mi,entropy(w)-math.fsum(float(p)*entropy(q) for p,q in zip(marg,post,strict=True)),2e-12,"entropy_identity")
    need(mi>=-2e-12,"information_nonnegative")
    return marg,post,max(0.,mi),kl
def check_info(saved,matrices,w,y,z):
    ps=[tuple(x for row in j for x in row) for j in matrices];marg,post,mi,kl=joint_info(ps,w);k=3*y+z
    expected=dict(prior=list(map(str,w)),mixture=list(map(str,marg)),posterior_by_outcome=[list(map(str,p)) for p in post],expected_information_nats=saved["expected_information_nats"],observed_posterior=list(map(str,post[k])),observed_likelihood=str(marg[k]),realized_kl_nats=saved["realized_kl_nats"],entropy_change_nats=saved["entropy_change_nats"])
    need(saved==expected and post[k]==post[3*z+y],"conditional_posterior")
    close(saved["expected_information_nats"],mi,2e-12,"mi")
    close(saved["realized_kl_nats"],kl[k],2e-12,"realized_kl")
    close(saved["entropy_change_nats"],entropy(post[k])-entropy(w),2e-12,"entropy_change")
    return tuple(post[k])
def bound_witness(saved,fs,w,y,z):
    # Independent exact finite construction: start from each model's diagonal
    # coupling and move delta from its y,y and z,z cells to y,z and z,y.
    # This preserves both marginals and produces any chosen event likelihood
    # between zero and min(p_y,p_z). No actual dependence is asserted.
    ps=[tuple(Q(t) for t in f["outcome_probabilities"]) for f in fs]
    lo=[max(Q(),p[y]+p[z]-1) for p in ps];hi=[min(p[y],p[z]) for p in ps]
    need(y!=z and all(t==0 for t in lo) and all(t>0 for t in hi),"finite_zero_lower")
    bounds=[]
    for i in range(4):
        a=w[i]*lo[i];b=w[i]*hi[i]
        l=a+sum((w[k]*hi[k] for k in range(4) if k!=i),Q())
        h=b+sum((w[k]*lo[k] for k in range(4) if k!=i),Q())
        need(l>0 and h>0,"bound_denominator")
        bounds.append([str(a/l),str(b/h)])
    need(saved==dict(likelihood_lower=list(map(str,lo)),likelihood_upper=list(map(str,hi)),posterior_coordinate_bounds=bounds,scope="FRECHET_OUTER_BOUNDS_GIVEN_FROZEN_MARGINALS_AND_POSITIVE_OBSERVATION_PROBABILITY"),"bounds")
    need(bounds==[["0","1"]]*4,"vacuous_coordinate_bounds")
    witnesses=[]
    for target in [tuple(Q(int(i==k)) for i in range(4)) for k in range(4)]+[(Q(1,4),)*4]:
        scale=min(w[i]*hi[i]/target[i] for i in range(4) if target[i]>0)
        need(scale>0,"positive_event")
        delta=[scale*target[i]/w[i] for i in range(4)]
        for p,t in zip(ps,delta,strict=True):
            a=[[p[i] if i==j else Q() for j in range(3)] for i in range(3)]
            a[y][y]-=t;a[z][z]-=t;a[y][z]+=t;a[z][y]+=t
            need(all(v>=0 for row in a for v in row) and tuple(sum(row,Q()) for row in a)==p and tuple(sum((a[i][j] for i in range(3)),Q()) for j in range(3))==p and a[y][z]==t,"coupling_witness")
        joint=[w[i]*delta[i] for i in range(4)]
        need(sum(joint,Q())==scale and tuple(t/scale for t in joint)==target,"posterior_witness")
        witnesses.append(dict(target=list(map(str,target)),observation_probability=str(scale),conditional_event_likelihoods=list(map(str,delta))))
    return witnesses
def evaluate(inp,r,r49,ir,a49,o):
    need(inp["schema"]=="r52-sibling-input-v1" and inp["prior_archive_count"]==30 and inp["packet"]==r49["packet"],"input")
    p=inp["checkpoint"];rs=p["records"];fs=inp["forecasts"];packet=inp["packet"]
    need(a49.reconstruct(r49,o)==p and p["head"]==JOIN and p["cycle"]==8 and len(rs)==17 and dig(p)=="eeffc2ec5ae626a6f63dec94f0fc30f4d448a76b0475e1c8544ceaa5c0fef199" and dig(fs)=="1fe551595b30763e3b20f7e044240820b6c164e524d0dbce08467da919ab71ce","parent")
    need(ir["status"]=="R51_INDEPENDENT_EPISTEMIC_NATIVE_PASS" and ir["distinct_sibling_branches"] is True,"R51_certificate")
    bs=inp["branches"];need(len(bs)==2,"siblings");new=[];nodes=[];counts=[]
    for b,pin,summary in zip(bs,PINS,(ir["sandbox"],ir["fresh"]),strict=True):
        run,ev,head,cert=pin;e=b["event"];row=e["row"];receipt=b["certificate"]
        need(b["summary"]==summary and row["run_id"]==run==summary["run_id"] and dig(e)==ev==summary["event_digest"] and summary["next_head"]==head and summary["initial_head"]==JOIN and summary["cycle9_executed"] is False,"sibling_binding")
        need(e["parent_head"]==JOIN and e["admission"]=="R51_RAW_PENDING_FINAL" and e["final_ci_certified"] is False and row["cycle"]==8 and row["eligible_from"]==9 and row["pairs"]==summary["pairs"] and row["evidence_sha256"]==summary["observation_sha256"],"event_scope")
        need(receipt==dict(run_id=run,event_digest=ev,branch_head=head,final_receipt_blob=cert,final_ci_certified=True,raw_oracle_reaudited=True),"receipt")
        for k in ("boot","runner","run_id","evidence_sha256"):need(row[k] not in {z["row"].get(k) for z in rs+new},"unique:"+k)
        k,_=o.outcomes(dict(row=row),"normal");need(k==summary["observed_count"],"outcome");counts.append(k)
        new.append(dict(row=row,admission="R51_FINAL_PASS_REAUDITED",provenance_digest=dig(dict(event=e,certificate=receipt))))
        nodes.append(node(parent=head,event_digest=ev,receipt_digest=dig(receipt),eligible_from=9,scope="FINAL_RECEIPT_STATUS_ONLY"))
    need(counts==[1,2] and len({b["summary"]["inner_observation_sha256"] for b in bs})==2,"distinct_observations")
    rows=o.sort_records(rs+new);n=node(parents=[a["head"] for a in nodes],prior_head=JOIN,cycle=9,scope="R51_CERTIFIED_SIBLING_JOIN",records_digest=dig(rows))
    views={v:len(a49.admitted(rows,v)) for v in VIEWS};need(views==dict(zip(VIEWS,(19,18,17,16),strict=True)) and n["head"]==NEXT,"join")
    state=dict(schema="r52-sibling-checkpoint-v1",cycle=9,head=n["head"],join_node=n,receipt_nodes=nodes,prior_checkpoint_digest=dig(p),records=rows,branches=bs,unique_runner_clusters=19,view_cluster_counts=views,**FLAGS)
    need(r["checkpoint"]==state,"checkpoint")
    comp=r["comparison"];future=r["next_plan"];fc=future["forecast_candidates"];old={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs};newf={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fc}
    domain={(v,pf,mo,m) for v in VIEWS for pf in PROFILES for mo in MODES for m in MODELS}
    need(len(fs)==len(fc)==len(old)==len(newf)==64 and set(old)==set(newf)==domain,"forecasts")
    y,z=counts;updates=iter(comp["conditional_updates"]);weights={};witnesses=[];changed=retained=sequential=0
    for v in VIEWS:
        base=a49.admitted(rs,v);train=a49.admitted(rows,v);ff=[old[v,"COMPACT_TRIAL","normal",m] for m in MODELS]
        shared=[joint_matrix(f,True) for f in ff];redraw=[joint_matrix(f,False) for f in ff]
        for f,j in zip(ff,shared,strict=True):
            probs=o.verify_prediction({k:t for k,t in f.items() if k!="view"},o.prediction(packet,base,8,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal"))
            for b,k,l in zip(new,counts,reversed(counts),strict=True):
                _,_,p1=o.prediction(packet,base+[b],9,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal")
                need(probs[k]*p1[l]==j[k][l],"conditional_sequence");sequential+=1
        for pi in PRIORS:
            u=next(updates);w=((1-pi)/3,)*3+(pi,)
            need(u["view"]==v and u["dirichlet_family_prior"]==str(pi) and u["observed_counts"]==counts and set(u)=={"view","dirichlet_family_prior","observed_counts","shared_latent","independent_redraw","dependence_bounds"},"update_domain")
            a=check_info(u["shared_latent"],shared,w,y,z);b=check_info(u["independent_redraw"],redraw,w,y,z)
            ws=bound_witness(u["dependence_bounds"],ff,w,y,z)
            for q in (a,b):
                for t,lr in zip(q,u["dependence_bounds"]["posterior_coordinate_bounds"],strict=True):need(Q(lr[0])<=t<=Q(lr[1]),"conditional_within_bounds")
            weights[v,str(pi)]=a;witnesses.append(dict(view=v,prior=str(pi),witnesses=ws))
        for pf in PROFILES:
            for mo in MODES:
                for model in MODELS:
                    f=old[v,pf,mo,model];g=newf[v,pf,mo,model]
                    o.verify_prediction({k:t for k,t in f.items() if k!="view"},o.prediction(packet,base,8,"ALL_RAW",model,pf,mo))
                    o.verify_prediction({k:t for k,t in g.items() if k!="view"},o.prediction(packet,train,9,"ALL_RAW",model,pf,mo))
                    if (pf,mo)==("COMPACT_TRIAL","normal"):
                        ids={b["row"]["evidence_sha256"] for b in new}
                        need(g["training_count"]==f["training_count"]+2 and set(g["training_ids"])-set(f["training_ids"])==ids and len(g["training_ids"])==len(set(g["training_ids"])) and not (ids & set(f["training_ids"])),"future_once");changed+=1
                    else:
                        need({k:t for k,t in f.items() if k!="cycle"}=={k:t for k,t in g.items() if k!="cycle"},"noninterference");retained+=1
    need(next(updates,None) is None and (changed,retained,sequential,len(witnesses))==(16,48,32,12),"coverage")
    options=future["options"];need(len(options)==4,"options");rank=[]
    for opt,(pf,mo) in zip(options,[(a,b) for a in PROFILES for b in MODES],strict=True):
        need((opt["profile"],opt["mode"])==(pf,mo) and len(opt["scenarios"])==12,"option_domain");vals=[]
        for t,(v,pi) in zip(opt["scenarios"],[(v,pi) for v in VIEWS for pi in PRIORS],strict=True):
            ff=[newf[v,pf,mo,m] for m in MODELS];ps=[tuple(Q(x) for x in f["outcome_probabilities"]) for f in ff];w=weights[v,str(pi)]
            marg,_,mi,_=joint_info(ps,w);cost=Q(ff[0]["expected_cpu_usec"])
            need(cost>0 and all(Q(f["expected_cpu_usec"])==cost for f in ff) and t["view"]==v and t["prior"]==str(pi) and t["mixture"]==list(map(str,marg)),"option_mixture")
            rate=mi/(float(cost)/1e6);efe=math.fsum(float(a)*f["diagnostic_efe"] for a,f in zip(w,ff,strict=True))
            close(t["information_nats"],mi,2e-12,"option_mi");close(t["information_per_cpu_second"],rate,2e-15,"option_rate");close(t["conditional_weighted_efe"],efe,2e-12,"option_efe")
            vals.append((mi,rate,efe))
        close(opt["worst_information"],min(t[0] for t in vals),2e-12,"worst_mi")
        close(opt["worst_information_per_cpu_second"],min(t[1] for t in vals),2e-15,"worst_rate")
        close(opt["worst_conditional_weighted_efe"],max(t[2] for t in vals),2e-12,"worst_efe")
        rank.append((min(t[1] for t in vals),pf,mo))
    rank.sort(reverse=True);winner=dict(profile=rank[0][1],mode=rank[0][2]) if rank[0][0]-rank[1][0]>2e-15 else None
    need(future==dict(cycle=9,memory_head=NEXT,forecast_candidates=fc,options=options,epistemic_shadow_preference=winner,weight_scope="SHARED_LATENT_CONDITIONAL_AND_CROSS_CONTEXT_SENSITIVITY",dispatch_decision="HOLD_DEPENDENCE_NOT_IDENTIFIED_AND_NO_ADOPTION_AUTHORITY",cycle9_executed=False,global_action="NO_CHANGE",**FLAGS),"future")
    need(comp==dict(status="R52_CERTIFIED_SIBLING_CONDITIONAL_LEARNING",memory_head=NEXT,parent_head=JOIN,observed_counts=counts,conditional_updates=comp["conditional_updates"],prior_archive_count=30,unique_runner_clusters=19,new_historical_clusters=2,new_native_workers=0,inner_adapter_clusters_added=0,failed_rows_added=0,shared_latent_assumption="CONDITIONAL_IID_GIVEN_MODEL_LATENT_NOT_EMPIRICALLY_CERTIFIED",independent_redraw_assumption="PRODUCT_OF_FROZEN_MARGINALS_SENSITIVITY_ONLY",stochastic_independence_certified=False,updated_forecasts=16,retained_forecasts=48,conditional_model_updates=12,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS),"comparison")
    return dict(memory_head=NEXT,observed_counts=counts,unique_runner_clusters=19,view_cluster_counts=views,conditional_updates_checked=12,joint_models_checked=24,conditional_posterior_outcomes_checked=216,sequential_joint_checks=32,frechet_coordinate_bounds_checked=48,coupling_witnesses_checked=60,coupling_witnesses=witnesses,old_forecasts_checked=64,future_forecasts_checked=64,updated_forecasts=16,retained_forecasts=48,future_option_scenarios_checked=48,conditional_epistemic_preference=winner,checkpoint_digest=dig(state),future_plan_digest=dig(future),stochastic_independence_certified=False,new_native_workers=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def compare(z,z51,out):
    a51=oracle();a48,a49,_=a51.oracles();o=a48.oracles()[1]
    pre=a48.archive(z,418519,136,OLD_ZIP,"ecf76f4dfa048d9789e80285984c05afdcb4b045")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);a=read(ap)
    need(blob(fp.read_bytes())=="82c20d139557a432f3b3d2fc2c95af107e805625" and blob(ap.read_bytes())=="a5a3cf4b9403c8c810757afdcff6356bea07ca8c" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and a==read(out/"49244878896-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R52_EPISTEMIC_SIBLING_SANDBOX_PASS" and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["artifact_id"]=="16729839386" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="16c41f0baca75ad71f05b548d632dd8354037b2a" and fr["evidence_tree"]=="e662175c465b860bcddb123a88af837c005cd3a4" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_scope")
    need(pre["status"]=="R52_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and a["exact_member_count"]==136 and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_gate")
    api=read(out/"49244878896-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    # R52 bind has already rerun both R51 raw oracles and receipt gates.
    # The independent numerical path consumes the exact fixed R51 result.
    with zipfile.ZipFile(z51) as f:
        ib=f.read("r51-independent-result.json")
    need(blob(ib)=="743b127e70df4ad9b10f3ff5853d98fd23b295b0" and sha(ib)=="e26c326616879c867a25b48a2d5c7b97221fce2d9f28f2687a0d83752c98350e","R51_independent_pin");ir=json.loads(ib)
    with zipfile.ZipFile(z) as f:
        b=f.read("r52-input.json");rb=f.read("r52-normal.json");r49=json.loads(f.read("r49-input.json"));ip=json.loads(f.read("r51-frozen-plan.json"))
        need(sha(b)==INPUT and sha(rb)==REPORT and rb==f.read("r52-optimized.json") and ip["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and ip["run_id"]==OLD_RUN,"sandbox_bytes")
        old=evaluate(json.loads(b),json.loads(rb),r49,ir,a49,o)
    newb=(out/"r52-input.json").read_bytes();newr=(out/"r52-normal.json").read_bytes()
    need(b==newb and rb==newr==(out/"r52-optimized.json").read_bytes(),"exact_replay")
    inp=json.loads(newb);report=json.loads(newr);r49live=read(out/"r49-input.json");need(r49live==r49,"parent_input")
    fresh=evaluate(inp,report,r49live,ir,a49,o);need(fresh==old,"independent_agreement")
    for label in ("certificate","bound","future"):
        x=json.loads(newb);r=json.loads(newr)
        if label=="certificate":x["branches"][0]["certificate"]["final_ci_certified"]=False
        elif label=="bound":r["comparison"]["conditional_updates"][0]["dependence_bounds"]["posterior_coordinate_bounds"][0]=["0","1/2"]
        else:r["next_plan"]["forecast_candidates"][0]["training_ids"].pop()
        try:evaluate(x,r,r49live,ir,a49,o)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();p=read(out/"r51-frozen-plan.json")
    need(p["identity"]==dict(boot=boot,runner=runner) and p["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r52-independent-result.json",dict(status="R52_INDEPENDENT_EPISTEMIC_SIBLING_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_archives_reaudited=31,conditional_updates_checked=24,conditional_posterior_outcomes_checked=432,sequential_joint_checks=64,frechet_coordinate_bounds_checked=96,coupling_witnesses_checked=120,future_forecasts_checked=128,independent_tamper_refusals=True,unique_runner_clusters=19,stochastic_independence_certified=False,new_native_workers=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r52-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R52_INDEPENDENT_EPISTEMIC_SIBLING_PASS" and r.get("coupling_witnesses_checked")==120 and r.get("future_forecasts_checked")==128 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R52_INDEPENDENT_PREUPLOAD_PASS" if ok else "R52_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R52_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r52-independent-result.json"]==sha(rb) and pre["files"]["r52-input.json"]==INPUT and pre["files"]["r52-normal.json"]==pre["files"]["r52-optimized.json"]==REPORT,"result_binding")
    r=json.loads(rb);need(r["status"]=="R52_INDEPENDENT_EPISTEMIC_SIBLING_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    need(r["prior_archives_reaudited"]==31 and r["conditional_updates_checked"]==24 and r["conditional_posterior_outcomes_checked"]==432 and r["sequential_joint_checks"]==64 and r["frechet_coordinate_bounds_checked"]==96 and r["coupling_witnesses_checked"]==120 and r["future_forecasts_checked"]==128 and r["independent_tamper_refusals"] is True,"coverage")
    for t in (r,r["sandbox"],r["fresh"]):need(all(t[k]==v for k,v in FLAGS.items()) and t["stochastic_independence_certified"] is False and t["unique_runner_clusters"]==19 and t["new_native_workers"]==0 and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r52-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R52_EPISTEMIC_SIBLING_INDEPENDENT_PASS" if ok else "R52_EPISTEMIC_SIBLING_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
