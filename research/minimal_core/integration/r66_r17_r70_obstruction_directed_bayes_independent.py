"""R70 independent finite Bayesian review and exact mixture certificates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent of the R70 runtime: direct atom-event sums and unnormalized
joint masses. Not a calibrated likelihood, dispatch, or full optimal face.
"""
from fractions import Fraction as Q
from itertools import product
from functools import lru_cache
from collections import Counter
from pathlib import Path
import hashlib,json,os,sys,zipfile,copy
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r70-obstruction-directed-bayes-49441269919-1"
RUN=49441269919;JOB=152191016995;RID=1000449840
RUNNER="GitHub Actions 1000449840";BOOT="6822ef0f-82a4-438e-baca-71886d8ad8da"
HEAD="a46584bd122a9b7834b86b9834c6f002f9124c03"
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
ZIP="7fc28a86bdd304bcaaa8e00fa08ce77020a4902e6bc5236f9c454e33d9bd224f"
REPORT="edea521fd17132f17ce7fbd95ffdc3559440ee4923d926c0a8ffa0185578d049"
PRE="86999776d041cf6e9a6e025cf0a3b778f683e60c";FINAL="c867a519b18184905e29674df95d0697c69d0c62";AUDIT="c8a94f8cef03f85bae5d72d5e490a2c1da8cb100"
RESULT="r70-observation-independent-result.json"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT","R70_INDEPENDENT")
FIXED={"r69-repair-normal.json":"9333baa6834b4c8278c7b3d768056876b7c3fd92bae264bc48f2034104960023","r69-repair-independent-result.json":"758091415d8701312002fe2cbc8be7a03f13d8aa9a96b8f511525e80df341f81","r69-independent-r1-schema-regression.json":"88120409782e7def7bb8f5284ab0f3ccf6ecf695e707bbd8788d44e5ca3157c8","r68-descent-normal.json":"e61c4613ac1393e1fd4bf1f243587cb541ec358b02e61ef71759a529d8d87ad2","r70-parent-binding.json":"55902b1c4e1c640f36b8df1f7dba4824033cb835dab15a00cf07e0e60415c480","r70-observation-normal.json":REPORT,"r70-observation-optimized.json":REPORT,"r70-observation-audit.json":"5c5a719ab14639377d01ae485595b52b56f2c2ff057c85ee265969b872d49d25"}
N=(4,3,4,3);E=((0,2),(0,3),(1,2),(1,3))
ALPHA=(Q(1,4),Q(1,2),Q(3,4));PEN=(Q(),Q(1,2),Q(1));FEE=(Q(),Q(1,64),Q(1,16))
ZIP_KEYS=set("active_now adoption all_git_zip_bytes_equal authority crc_pass current_main_certified current_reads_skipped exact_member_count execution_permission future_only git_commit git_subtree independent_runner_certified native_whole_cycle_executed optimization_selected performance_certified production_activation qualification_results_cached reconstructed_subtree_equal status zip_bytes zip_sha256".split())
def need(x,m):
    if not x:raise ValueError("R70-independent:"+m)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def flags(x):need(all(x[k] is v for k,v in FLAGS.items()),"research_flags")
def zip_flags(x):
    need(set(x)==ZIP_KEYS,"zip_schema")
    need(all(x[k] is v for k,v in FLAGS.items() if k!="model_calibrated"),"zip_flags")
    need(all(x[k] is False for k in ("current_main_certified","current_reads_skipped","independent_runner_certified","qualification_results_cached")) and x["optimization_selected"] is None,"zip_scope")
def v(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def tabs(x):return tuple(v(t) for t in x)
def enc(T):return [ss(t) for t in T]
def ident(r,T):
    return sha(json.dumps(dict(objective=r,tables=enc(T)),sort_keys=True,separators=(",",":"),ensure_ascii=True,allow_nan=False).encode())
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def tv(A,B):return sum(abs(x-y) for a,b in zip(A,B,strict=True) for x,y in zip(a,b,strict=True))/2
@lru_cache(None)
def model(r):
    need(r in (0,1,2),"objective")
    mu=tuple(tuple(Q((2 if j==r else 6 if j==3 else 0) if i in (0,2) else (6 if j==r else 1),8) for j in range(n)) for i,n in enumerate(N))
    S=tuple(tuple(i for i,x in enumerate(m) if x) for m in mu);J=tuple(product(*S))
    U=tuple((i,a) for i,s in enumerate(S) for a in s[:-1])
    P=tuple((e,a,b) for e,(i,j) in enumerate(E) for a in S[i] for b in S[j])
    need((len(J),len(U),len(P))==(36,6,25),"model_shape")
    return mu,J,U,P
def local(r,T):
    mu,*_=model(r);need(len(T)==4,"edges")
    for e,(i,j) in enumerate(E):
        t=T[e];need(len(t)==N[i]*N[j] and min(t)>=0 and sum(t)==1,"table")
        need(tuple(sum(t[a*N[j]+b] for b in range(N[j])) for a in range(N[i]))==mu[i],"row")
        need(tuple(sum(t[a*N[j]+b] for a in range(N[i])) for b in range(N[j]))==mu[j],"col")
def projection(r,p):
    mu,J,_,_=model(r)
    need(len(p)==len(J) and min(p)>=0 and sum(p)==1,"joint")
    U=[[Q() for _ in range(n)] for n in N];T=[[Q() for _ in range(N[i]*N[j])] for i,j in E]
    for a,w in zip(J,p,strict=True):
        for i,k in enumerate(a):U[i][k]+=w
        for e,(i,j) in enumerate(E):T[e][a[i]*N[j]+a[j]]+=w
    need(tuple(map(tuple,U))==mu,"unary")
    return tuple(map(tuple,T))
def dual(r,T,y):
    mu,J,U,P=model(r)
    return y[0]+sum(z*mu[i][a] for z,(i,a) in zip(y[1:7],U,strict=True))+sum(z*T[e][a*N[E[e][1]]+b] for z,(e,a,b) in zip(y[7:],P,strict=True))
def check_dual(r,y):
    mu,J,U,P=model(r);need(len(y)==32 and all(abs(z)<=1 for z in y[7:]),"dual_residual_bounds")
    for a in J:
        z=y[0]+sum(t for t,(i,b) in zip(y[1:7],U,strict=True) if a[i]==b)
        z+=sum(t for t,(e,b,c) in zip(y[7:],P,strict=True) if (a[E[e][0]],a[E[e][1]])==(b,c))
        need(z>=0,"dual_atom")
def certificate(r,H,W,y,d,m,record):
    # Work with unnormalized masses, including direct weighted atom counts.
    z=sum(m);need(z>0 and min(m)>=0 and len(m)==len(H)==len(W),"mixture_mass")
    q=[[] for _ in E]
    for e in range(4):
        q[e]=tuple(sum(m[i]*H[i][e][k] for i in range(len(m)))/z for k in range(len(H[0][e])))
    q=tuple(q)
    p=tuple(sum(m[i]*W[i][k] for i in range(len(m)))/z for k in range(36))
    L=projection(r,p)
    upper=tv(q,L);lower=-dual(r,q,y)/2
    need(upper==lower==d*m[0]/z,"exact_mixture_bounds")
    need(record==dict(atom_weights=ss(p),distance=str(upper),dual_lower=str(lower)),"mixture_witness")
    return upper
def risk(m,L):
    costs=[dot(row,m) for row in L];v0=min(costs)
    return v0,[i for i,z in enumerate(costs) if z==v0]
def reject(fn):
    try:fn()
    except ValueError:return
    raise ValueError("R70-independent:tamper_accepted")
def pool(P):
    by={}
    for a in P["catalogue"]:
        r=a["original_scenario"]["objective"];c=a["repair"];q=tabs(c["repaired_tables"]);p=v(c["primal"][:36]);k=ident(r,q)
        need(c["state"]=="EXACT_REPAIR_CANDIDATE" and c["execution_permission"] is False and projection(r,p)==q,"pool_certificate")
        x=by.setdefault(k,dict(objective=r,tables=q,p=p,sources=[]))
        need(x["objective"]==r and x["tables"]==q,"pool_identity");x["sources"].append(a["scenario_id"])
    return by
def derive(R,P,A):
    flags(R);flags(A)
    need(R["status"]=="R70_OBSTRUCTION_DIRECTED_BAYES_RESEARCH" and R["hypothesis_scope"]=="ORIGINAL_LOCAL_TABLES_AND_CATALOGUE_NEAREST_COMPATIBLE_PROJECTIONS" and R["terminal_decisions"]=="HYPOTHETICAL_REVIEW_LABELS_ONLY","report_scope")
    need(all(R[k] is False for k in ("complete_optimal_face_enumerated","joint_law_for_obstructed_hypothesis","actual_dispatch_allowed","repair_applied")) and all(R[k] is True for k in ("single_edge_observation_only","original_evidence_preserved")) and R["actual_probability_model"]==R["actual_acquisition_cost"]=="NO_DATA","scope")
    need(P["status"]=="R69_MINIMAL_COUPLING_REPAIR_RESEARCH" and R["occurrences"]==P["occurrences"] and len(R["occurrences"])==2735,"parent")
    by=pool(P);bad=[a for a in P["catalogue"] if Q(a["repair"]["distance"])>0]
    need(len(by)==R["compatible_pool_count"]==91 and len(bad)==len(R["cases"])==24,"catalogue")
    counts=Counter();hist=Counter();fees=Counter();strict=set();info=set();tamper=0
    for c,a in zip(R["cases"],bad,strict=True):
        s=a["original_scenario"];r=s["objective"];T=tabs(s["tables"]);local(r,T);d=Q(a["repair"]["distance"]);y=v(a["repair"]["dual"])
        need(c["scenario_id"]==a["scenario_id"]==ident(r,T) and c["objective"]==r and c["distance"]==str(d) and c["original_scenario"]==s and c["original_certificate"]==a["original_certificate"] and a["original_certificate"]["state"]=="CERTIFIED_OBSTRUCTION" and c["dual"]==ss(y),"original")
        check_dual(r,y);need(dual(r,T,y)==-2*d,"parent_dual_value")
        ids=sorted(k for k,x in by.items() if x["objective"]==r and tv(T,x["tables"])==d)
        need(ids and c["hypothesis_ids"]==[a["scenario_id"]]+ids and ident(r,tabs(a["repair"]["repaired_tables"])) in ids,"complete_finite_search")
        need(c["alternative_sources"]==[dict(id=k,source_scenario_ids=by[k]["sources"],tables=enc(by[k]["tables"]),atom_weights=ss(by[k]["p"])) for k in ids],"alternative_sources")
        H=[T]+[by[k]["tables"] for k in ids];W=[v(a["repair"]["primal"][:36])]+[by[k]["p"] for k in ids]
        need(c["original_repair_atom_weights"]==ss(W[0]) and tv(T,projection(r,W[0]))==d,"original_repair")
        need(all(dual(r,t,y)==0 for t in H[1:]),"supporting_face")
        C=tuple(tuple(tv(q,t) for t in H) for q in H);need(c["pairwise_tv"]==[ss(row) for row in C],"loss_geometry")
        counts["repair_alternatives"]+=len(ids);hist[str(len(ids))]+=1
        for alpha,pr in zip(ALPHA,c["priors"],strict=True):
            w=(alpha,)+((1-alpha)/len(ids),)*len(ids)
            need(pr["original_prior"]==str(alpha) and pr["prior"]==ss(w),"prior")
            initial=certificate(r,H,W,y,d,w,pr["initial_mixture"]);counts["prior_mixture_certificates"]+=1
            b0=dict(pr["initial_mixture"],distance=str(initial+1));reject(lambda:certificate(r,H,W,y,d,w,b0));tamper+=1
            losses=[tuple(tuple(x+(lam*d if i==0 else 0) for x in row) for i,row in enumerate(C)) for lam in PEN]
            baselines=[risk(w,L) for L in losses];action_costs=[]
            for e,act in zip(range(4),pr["actions"],strict=True):
                need(act["edge"]==e,"edge_id")
                masses=[tuple(w[i]*H[i][e][j] for i in range(len(H))) for j in range(len(T[e]))]
                need(tuple(sum(m[i] for m in masses) for i in range(len(w)))==w,"total_probability")
                expected=Q();epistemic=Q();after=[Q() for _ in PEN];branch_risks=[[] for _ in PEN]
                for j,(m,b) in enumerate(zip(masses,act["branches"],strict=True)):
                    z=sum(m);need(b["cell"]==j and b["probability"]==str(z),"predictive_mass");counts["posterior_outcome_rows"]+=1
                    if not z:
                        need(b==dict(cell=j,probability="0",posterior="NO_DATA",mixture="NO_DATA"),"zero_branch")
                        counts["zero_outcomes"]+=1
                        for vals in branch_risks:vals.append("NO_DATA")
                        continue
                    u=tuple(x/z for x in m);need(b["posterior"]==ss(u),"bayes")
                    dist=certificate(r,H,W,y,d,m,b["mixture"]);counts["positive_outcomes"]+=1
                    expected+=z*dist
                    epistemic+=sum((x-z*t)**2/z for x,t in zip(m,w,strict=True))
                    for k,L in enumerate(losses):
                        value,best=risk(m,L);after[k]+=value;branch_risks[k].append(dict(risk=str(value/z),minimizers=best))
                need(expected==initial and act["expected_posterior_distance"]==str(expected) and act["obstruction_distance_reduction"]=="0" and Q(act["brier_information"])==epistemic>=0,"distance_and_information")
                counts["observation_actions"]+=1;counts["zero_obstruction_gain"]+=1
                for k,(lam,val) in enumerate(zip(PEN,act["decision_values"],strict=True)):
                    base,bs=baselines[k];gain=base-after[k]
                    need(gain>=0 and val==dict(penalty=str(lam),prior_risk=str(base),prior_minimizers=bs,expected_posterior_risk=str(after[k]),information_value=str(gain),branch_decisions=branch_risks[k]),"unnormalized_decision_value")
                    counts["action_values"]+=1
                    if gain>0:counts["strict_information_values"]+=1;info.add(c["scenario_id"])
                action_costs.append(after)
            for (k,fee),p in zip(product(range(3),FEE),pr["policies"],strict=True):
                base=baselines[k][0];vals=[base]+[a[k]+fee for a in action_costs];best=min(vals)
                labels=["STOP","EDGE_0","EDGE_1","EDGE_2","EDGE_3"];opt=[lab for lab,x in zip(labels,vals,strict=True) if x==best]
                status="STRICT_OBSERVE_PREFERENCE" if best<base else "STOP_ONLY" if opt==["STOP"] else "TIE_STOP_OBSERVE"
                need(p==dict(penalty=str(PEN[k]),fee=str(fee),risks=ss(vals),minimum=str(best),net_value=str(base-best),minimizers=opt,status=status,execution_permission=False),"policy")
                counts["policy_cases"]+=1;counts[status]+=1
                if best<base:strict.add(c["scenario_id"]);fees[str(fee)]+=1
    expected=dict(repair_alternatives=70,prior_mixture_certificates=72,observation_actions=288,zero_obstruction_gain=288,posterior_outcome_rows=3528,positive_outcomes=1260,zero_outcomes=2268,action_values=864,strict_information_values=522,policy_cases=648,STRICT_OBSERVE_PREFERENCE=329,STOP_ONLY=262,TIE_STOP_OBSERVE=57)
    need(dict(counts)==expected and dict(fees)=={"0":198,"1/64":119,"1/16":12} and len(strict)==len(info)==24 and tamper==72,"coverage")
    need(dict(hist)=={"1":3,"2":10,"3":6,"4":2,"6":1,"7":1,"8":1},"alternatives")
    stats=dict(cases=24,compatible_pool_count=91,occurrences=2735,obstructed_occurrences=sum(o["state"]=="CERTIFIED_OBSTRUCTION" for o in R["occurrences"]),alternative_histogram=dict(hist),strict_cases=len(strict),information_cases=len(info),strict_by_fee=dict(fees),**counts)
    need(stats["obstructed_occurrences"]==36 and A["status"]=="R70_OBSERVATION_CERTIFICATES_PASS" and A["report_sha256"]==REPORT and A["mixture_tamper_rejected"]==1 and all(A[k]==v for k,v in stats.items()),"sandbox_agreement")
    return dict(**stats,mixture_certificates_checked=1332,mixture_tamper_rejected=tamper,dual_atomic_inequalities=24*36,dual_residual_inequalities=24*50)
def parent_receipts():
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and blob((D/"receipt.json").read_bytes())==PRE and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"frozen_receipts")
    flags(fr);flags(pre);zip_flags(aa)
    need(fr["status"]=="R70_OBSERVATION_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["observed_main"]==MAIN and fr["artifact_id"]=="16832988558" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="6850db2af622d978065a00c73ca5797dd6de5432" and fr["evidence_tree"]=="4c3b2b8c8d927b36d65b5e47758cf6dbe2c2e316" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(pre["status"]=="R70_OBSERVATION_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"sandbox_pre")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["zip_bytes"]==1289395 and aa["exact_member_count"]==32 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip")
    return fr,aa,pre
def identity(out):
    old=read(D/"r70-runner-identity.json");cur=read(out/"r70-runner-identity.json")
    need(sha((D/"r70-runner-identity.json").read_bytes())=="5dce30530e343a2a84ff2c15165b4c5df9c1835f26472a0b1b0d745d0135a8b3","old_identity_hash")
    need(old==dict(boot=BOOT,job_id=JOB,run_id=RUN,runner=RUNNER,runner_id=RID,tested_head=HEAD),"old_identity")
    oj=read(out/"49441269919-jobs.json")["jobs"];cj=read(out/"current-jobs.json")["jobs"]
    need(len(oj)==len(cj)==1,"job_domain")
    for x,j in ((old,oj[0]),(cur,cj[0])):
        need(j["id"]==x["job_id"] and j["run_id"]==x["run_id"] and j["runner_id"]==x["runner_id"] and j["runner_name"]==x["runner"] and j["head_sha"]==x["tested_head"] and j["runner_group_name"]=="GitHub Actions" and "ubuntu-24.04" in j["labels"],"hosted_runner")
    need(oj[0]["conclusion"]=="success" and cur["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=RUN and cur["runner"]==os.environ["RUNNER_NAME"]!=RUNNER and cur["tested_head"]==os.environ["GITHUB_SHA"] and cur["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip()!=BOOT and cur["runner_id"] not in (0,RID) and cur["job_id"]!=JOB,"independence")
    return dict(**cur,sandbox_run=RUN,sandbox_job=JOB,sandbox_runner=RUNNER,sandbox_runner_id=RID,sandbox_boot=BOOT,runner_identity_basis="GITHUB_HOSTED_RUN_JOB_RUNNER_IDS_AND_BOOT")
def compare(archive,out):
    fr,aa,pre=parent_receipts();api=read(out/"49441269919-run.json")
    need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success" and aa==read(out/"r70-sandbox-zip-audit.json"),"sandbox_api")
    need(archive.stat().st_size==1289395 and sha(archive.read_bytes())==ZIP,"archive")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==32 and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (D/"receipt.json").read_bytes(),"members")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(D/n).read_bytes(),"member:"+n)
        for n,h in FIXED.items():need(sha(z.read(n))==h and z.read(n)==(out/n).read_bytes(),"fresh:"+n)
    who=identity(out);res=derive(read(out/"r70-observation-normal.json"),read(out/"r69-repair-normal.json"),read(out/"r70-observation-audit.json"))
    put(out/RESULT,dict(status="R70_OBSERVATION_INDEPENDENT_DERIVATION_PASS",**who,report_sha256=REPORT,sandbox_zip_sha256=ZIP,sandbox_members=32,parent_archives_freshly_reaudited=3,archived_fresh_inputs_equal=True,independent_derivation=res,current_main_certified=False,**FLAGS))
def valid(r,sc):
    flags(r);need(r["status"]=="R70_OBSERVATION_INDEPENDENT_DERIVATION_PASS" and r["run_id"]==int(sc["run_id"])!=RUN and r["runner"]==sc["runner"]!=RUNNER and r["tested_head"]==sc["tested_head"] and r["runner_id"] not in (0,RID) and r["job_id"]!=JOB and r["boot"]!=BOOT and r["sandbox_run"]==RUN and r["sandbox_job"]==JOB and r["sandbox_runner"]==RUNNER and r["sandbox_runner_id"]==RID and r["sandbox_boot"]==BOOT and r["runner_identity_basis"]=="GITHUB_HOSTED_RUN_JOB_RUNNER_IDS_AND_BOOT" and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["sandbox_members"]==32 and r["parent_archives_freshly_reaudited"]==3 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"result_scope")
    a=r["independent_derivation"];need(a["cases"]==24 and a["repair_alternatives"]==70 and a["occurrences"]==2735 and a["obstructed_occurrences"]==36 and a["prior_mixture_certificates"]==72 and a["positive_outcomes"]==1260 and a["zero_outcomes"]==2268 and a["posterior_outcome_rows"]==3528 and a["mixture_certificates_checked"]==1332 and a["zero_obstruction_gain"]==288 and a["action_values"]==864 and a["strict_information_values"]==522 and a["policy_cases"]==648 and a["STRICT_OBSERVE_PREFERENCE"]==329 and a["STOP_ONLY"]==262 and a["TIE_STOP_OBSERVE"]==57 and a["mixture_tamper_rejected"]==72 and a["dual_atomic_inequalities"]==864 and a["dual_residual_inequalities"]==1200,"result_coverage")
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    ok=False;why=None
    try:
        need(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"steps");valid(read(out/RESULT),sc)
        need(all(sha((out/n).read_bytes())==h for n,h in FIXED.items()),"fixed");ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R70_OBSERVATION_INDEPENDENT_PREUPLOAD_PASS" if ok else "R70_OBSERVATION_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def gate(pre,rb,aa,st,sc):
    flags(pre);zip_flags(aa)
    need(pre["status"]=="R70_OBSERVATION_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False,"final_scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"final_zip")
    need(pre["files"][RESULT]==sha(rb) and all(pre["files"][n]==h for n,h in FIXED.items()),"final_hash");valid(json.loads(rb),sc)
def final(f):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R70_OBSERVATION_INDEPENDENT_PREUPLOAD_PASS","preupload:"+str(pre.get("obstruction")))
        rb=(p/RESULT).read_bytes();aa=read(f/"final-zip-audit.json");gate(pre,rb,aa,st,sc)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):reject(lambda:gate(pre,b0,a0,st,s0))
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R70_OBSERVATION_INDEPENDENT_PASS" if ok else "R70_OBSERVATION_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(x).resolve() for x in args))
    else:raise ValueError("command")
