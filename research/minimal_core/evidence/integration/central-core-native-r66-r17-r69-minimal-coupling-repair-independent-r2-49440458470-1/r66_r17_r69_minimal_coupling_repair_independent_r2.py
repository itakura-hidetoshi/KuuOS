"""R69 independent R2: typed ZIP receipt and direct primal-dual optimality audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R69 optimizer or its verifier. Fixed synthetic model only.
"""
import hashlib,itertools,json,os,sys,zipfile,copy,importlib.util
from pathlib import Path
from fractions import Fraction as Q
from collections import Counter
from functools import lru_cache
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r69-minimal-coupling-repair-49439341108-1"
RUN=49439341108
JOB=152184429290
RUNNER_ID=1000449834
RUNNER="GitHub Actions 1000449834"
HEAD="736fb1e706eaa0f63cf4ced218e57dcb670fd8e9"
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
ZIP="ab4d993b09c85d37264175d5e916daf610f70274a974fdc8561243586c627b70"
REPORT="9333baa6834b4c8278c7b3d768056876b7c3fd92bae264bc48f2034104960023"
PRE="84c61472894338b0b8dccdab2876cdbc2b64b396"
FINAL="8f8f668792adfabeca762b8c290a9da9b3181f29"
AUDIT="44bea0e8c683dd9ea82def5cf4d03e99da67e883"
RESULT="r69-repair-independent-result.json"
R1_D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r69-minimal-coupling-repair-independent-49439991364-1"
R1_ZIP="b4183bbe1c2ab058634fa9c3e3305697ffab009356cca86f818399bdc8e5b793"
R1_RUN=49439991364;R1_JOB=152186660385;R1_RUNNER_ID=1000449837
R1_HEAD="cd370e90d3c62cf2a102337d9a9993886c983c65"
REG="r69-independent-r1-schema-regression.json"
FIXED={"r66-coupling-normal.json":"c32631ae747950fc9932e16796d310f1dd168fc2046d204b2f001c09dce5db33",
"r67-global-normal.json":"22d182e71646136a171ee8daf0f3db906a0c64867385b763d706437f1547bd2b",
"r68-descent-normal.json":"e61c4613ac1393e1fd4bf1f243587cb541ec358b02e61ef71759a529d8d87ad2",
"r68-descent-optimized.json":"e61c4613ac1393e1fd4bf1f243587cb541ec358b02e61ef71759a529d8d87ad2",
"r68-descent-independent-result.json":"33e9adb6bd3d563c0ef4cc56a944a4fb6915a5a410ed2cc98140beec626e9e31",
"r68-descent-certificate-audit.json":"47df43f67990ea755cda5c9fd483c8c7d59f995ad6123a9d3fc7f8c000008009",
"parent-binding.json":"656969fd050b412c4a676091ca416394d1dc22577d99397d791689d332df712c",
"r69-repair-normal.json":REPORT,"r69-repair-optimized.json":REPORT,
"r69-repair-audit.json":"5994a262962854375f2367e9004a3ae2c2c4fa12be1e8246cb504a7611c4083c"}
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT","R69_INDEPENDENT")
N=(4,3,4,3); EDGES=((0,2),(0,3),(1,2),(1,3))
def need(ok,label):
    if not ok:raise ValueError("R69-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def vec(x):return tuple(Q(t) for t in x)
def tables(x):return tuple(vec(t) for t in x)
def dot(x,y):return sum((a*b for a,b in zip(x,y,strict=True)),Q())
def flags(x):need(all(x[k]==v for k,v in FLAGS.items()),"authority_flags")
@lru_cache(None)
def context(r):
    need(r in (0,1,2),"objective")
    mu=tuple(tuple(Q((6 if j==3 else 2 if j==r else 0) if i in (0,2) else (6 if j==r else 1),8) for j in range(n)) for i,n in enumerate(N))
    S=tuple(tuple(j for j,t in enumerate(m) if t>0) for m in mu)
    atoms=tuple(itertools.product(*S))
    unary=tuple((i,j) for i,s in enumerate(S) for j in s[:-1])
    pair=tuple((e,a,b) for e,(i,j) in enumerate(EDGES) for a in S[i] for b in S[j])
    need((len(atoms),len(unary),len(pair))==(36,6,25),"shape")
    return mu,S,atoms,unary,pair
def scenario(s):
    r=s["objective"];T=tables(s["tables"]);mu,*_=context(r)
    need(len(T)==4,"edge_domain")
    for (i,j),t in zip(EDGES,T,strict=True):
        need(len(t)==N[i]*N[j] and min(t)>=0 and sum(t)==1,"edge_simplex")
        for a in range(N[i]):need(sum(t[a*N[j]+b] for b in range(N[j]))==mu[i][a],"edge_row")
        for b in range(N[j]):need(sum(t[a*N[j]+b] for a in range(N[i]))==mu[j][b],"edge_col")
    return r,T
def projections(r,p):
    mu,S,J,U,P=context(r)
    need(len(p)==36 and min(p)>=0 and sum(p)==1,"joint_simplex")
    for i,m in enumerate(mu):
        need(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==j) for j in range(N[i]))==m,"full_unary")
    return tuple(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==x and a[j]==y) for x in range(N[i]) for y in range(N[j])) for i,j in EDGES)
def at(e,T,a,b):
    return T[e][a*N[EDGES[e][1]]+b]
def verify_original(r,T,c):
    mu,S,J,U,P=context(r)
    need(c["atom_count"]==36 and c["coordinate_count"]==16 and c["execution_permission"] is False,"parent_scope")
    if c["state"]=="CERTIFIED_LIFT":
        need(projections(r,vec(c["atom_weights"]))==T,"parent_lift")
        return 0
    need(c["state"]=="CERTIFIED_OBSTRUCTION","parent_state")
    y=vec(c["separator"]);need(len(y)==16,"parent_separator")
    reduced=tuple((e,a,b) for e,(i,j) in enumerate(EDGES) for a in S[i][:-1] for b in S[j][:-1])
    need(len(reduced)==9,"parent_basis")
    for w in J:
        f=y[0]+sum(z for z,(i,a) in zip(y[1:7],U,strict=True) if w[i]==a)
        f+=sum(z for z,(e,a,b) in zip(y[7:],reduced,strict=True) if (w[EDGES[e][0]],w[EDGES[e][1]])==(a,b))
        need(f>=0,"parent_atomic_separator")
    v=y[0]+sum(z*mu[i][a] for z,(i,a) in zip(y[1:7],U,strict=True))+sum(z*at(e,T,a,b) for z,(e,a,b) in zip(y[7:],reduced,strict=True))
    need(v==Q(c["separation_value"])<0,"parent_strict_separator")
    return 36
def optimality(r,T,c):
    mu,S,J,U,P=context(r)
    need(c["state"]=="EXACT_REPAIR_CANDIDATE" and c["execution_permission"] is False and 0<=c["pivots"]<=20000,"repair_scope")
    x=vec(c["primal"]);y=vec(c["dual"])
    need(len(x)==86 and len(y)==32 and min(x)>=0,"certificate_shape")
    p=x[:36];L=projections(r,p)
    need(tables(c["repaired_tables"])==L,"all_pair_cells")
    # The 7 normalization/unary equations are checked by projections().
    # Each of the other 25 equations is a signed residual identity.
    loss=Q()
    for k,(e,a,b) in enumerate(P):
        u,v=x[36+2*k:38+2*k];delta=at(e,T,a,b)-at(e,L,a,b)
        need(u-v==delta,"residual_equation")
        need(u+v==abs(delta),"no_residual_cancellation")
        loss+=abs(delta)
    # Independently interpret the dual as a sum of atom-event functions.
    # Residual column inequalities are exactly -1 <= y_pair <= 1.
    for t in y[7:]:need(t>=-1 and -t>=-1,"residual_dual")
    atom_checks=0
    for w in J:
        f=y[0]+sum(z for z,(i,a) in zip(y[1:7],U,strict=True) if w[i]==a)
        f+=sum(z for z,(e,a,b) in zip(y[7:],P,strict=True) if (w[EDGES[e][0]],w[EDGES[e][1]])==(a,b))
        need(f>=0,"atom_dual")
        atom_checks+=1
    val=y[0]+sum(z*mu[i][a] for z,(i,a) in zip(y[1:7],U,strict=True))+sum(z*at(e,T,a,b) for z,(e,a,b) in zip(y[7:],P,strict=True))
    tv=tuple(sum(abs(a-b) for a,b in zip(t,l,strict=True))/2 for t,l in zip(T,L,strict=True))
    need(tv==vec(c["edge_tv"]) and sum(tv)==Q(c["distance"]) and 2*sum(tv)==loss==sum(x[36:])==-val,"exact_strong_duality")
    return sum(tv),sum(map(len,L)),atom_checks
def reject(fn):
    try:fn()
    except ValueError:return
    raise ValueError("R69-independent:tamper_accepted")
def derive(R,P,A):
    flags(A)
    need(R["status"]=="R69_MINIMAL_COUPLING_REPAIR_RESEARCH" and R["metric"]=="SUM_FOUR_UNWEIGHTED_EDGE_TOTAL_VARIATION" and R["fixed_unary_marginals"] is True and R["original_evidence_preserved"] is True and R["prior_report_scope"]==P["scope"],"scope")
    need(all(R[k] is False for k in ("repair_applied","execution_permission","authority","adoption","production_activation","model_calibrated","native_whole_cycle_executed")) and R["occurrences"]==P["occurrences"],"no_authority_or_provenance_drift")
    byid={};dist=Counter();cells=atom=parent_atom=tamper=0;piv=[];positive_edges=Counter()
    for a,z in zip(P["catalogue"],R["catalogue"],strict=True):
        h=a["scenario_id"];s=a["scenario"];old=a["certificate"];c=z["repair"]
        need(h==z["scenario_id"] and h not in byid and s==z["original_scenario"] and old==z["original_certificate"],"parent_preservation")
        r,T=scenario(s)
        need(h==sha(json.dumps(dict(objective=r,tables=[list(map(str,t)) for t in T]),sort_keys=True,separators=(",",":"),ensure_ascii=True,allow_nan=False).encode()),"scenario_id")
        parent_atom+=verify_original(r,T,old)
        d,cc,aa=optimality(r,T,c);cells+=cc;atom+=aa
        need((d==0)==(old["state"]=="CERTIFIED_LIFT"),"zero_iff")
        if d==0:
            need(c["method"]=="PARENT_LIFT_ZERO_DUAL" and c["primal"][:36]==old["atom_weights"] and not any(vec(c["dual"])) and c["pivots"]==0,"reuse")
        else:
            need(c["method"]=="EXACT_TWO_PHASE_SIMPLEX" and c["pivots"]>0,"positive_method")
            positive_edges[str(sum(t>0 for t in vec(c["edge_tv"])))]+=1
        byid[h]=d;dist[str(d)]+=1;piv.append(c["pivots"])
        b=copy.deepcopy(c);b["primal"][0]="-1";reject(lambda:optimality(r,T,b));tamper+=1
        b=copy.deepcopy(c);b["distance"]=str(d+1);reject(lambda:optimality(r,T,b));tamper+=1
        if d>0:
            b=copy.deepcopy(c);b["dual"]=["0"]*32;reject(lambda:optimality(r,T,b));tamper+=1
    oc={};seen=set()
    for row in R["occurrences"]:
        h=row["scenario_id"];d=byid[h];seen.add(h)
        need((d==0)==(row["state"]=="CERTIFIED_LIFT"),"occurrence_state")
        oc.setdefault(row["origin"],Counter())[str(d)]+=1
    oc={k:dict(v) for k,v in oc.items()}
    need(len(byid)==93 and len(R["occurrences"])==2735 and seen==set(byid),"coverage")
    need(dict(dist)=={"0":69,"1/4":18,"1/2":6} and oc=={"R66":{"0":1334,"1/4":26,"1/2":7},"R67":{"0":1365},"R67_CONSTRUCTED_OBSTRUCTION":{"1/2":3}},"distances")
    need(cells==4557 and atom==3348 and parent_atom==864 and tamper==210,"checks")
    need(A["status"]=="R69_REPAIR_CERTIFICATES_PASS" and A["distinct"]==93 and A["occurrences"]==2735 and A["unresolved"]==0 and A["distinct_distances"]==dict(dist) and A["occurrence_distances"]==oc and A["primal_equalities"]==93*32 and A["dual_inequalities"]==93*86 and A["tamper_rejected"]==tamper and A["pivot_range"]==[min(piv),max(piv)],"sandbox_agreement")
    return dict(distinct=93,occurrences=2735,unresolved=0,distinct_distances=dict(dist),occurrence_distances=oc,primal_equalities=2976,dual_inequalities=7998,full_pair_cells=cells,atomic_dual_inequalities=atom,residual_dual_inequalities=93*50,original_separator_atom_checks=parent_atom,original_certificates_preserved=93,minimum_distance_certified=93,tamper_rejected=tamper,positive_witness_changed_edge_counts=dict(positive_edges),pivot_range=[min(piv),max(piv)])
# R37 ZIP evidence certifies byte identity, not calibration. Its exact
# schema is distinct from the R69 research receipt. Missing calibration is
# never imputed as either True or False in the ZIP record.
ZIP_KEYS=set("active_now adoption all_git_zip_bytes_equal authority crc_pass current_main_certified current_reads_skipped exact_member_count execution_permission future_only git_commit git_subtree independent_runner_certified native_whole_cycle_executed optimization_selected performance_certified production_activation qualification_results_cached reconstructed_subtree_equal status zip_bytes zip_sha256".split())
def zip_flags(x):
    need(set(x)==ZIP_KEYS,"zip_receipt_schema")
    need(all(x[k] is v for k,v in FLAGS.items() if k!="model_calibrated"),"zip_authority_flags")
    need(all(x[k] is False for k in ("current_main_certified","current_reads_skipped","independent_runner_certified","qualification_results_cached")) and x["optimization_selected"] is None,"zip_scope_flags")
def parent_receipts():
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and blob((D/"receipt.json").read_bytes())==PRE and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"frozen_receipts")
    for x in (fr,pre):flags(x)
    zip_flags(aa)
    need(fr["status"]=="R69_REPAIR_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["observed_main"]==MAIN and fr["artifact_id"]=="16832612615" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="ea0baf7a358d83cab94a2ff0b64742cae359cfac" and fr["evidence_tree"]=="8c0632a433b8b43116978ea7bb6b63059da62072" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(pre["status"]=="R69_REPAIR_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"sandbox_pre")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["exact_member_count"]==22 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip")
    return fr,aa,pre
def identity(out):
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];head=os.environ["GITHUB_SHA"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    old=read(out/"49439341108-jobs.json")["jobs"];cur=read(out/"current-jobs.json")["jobs"]
    need(len(old)==len(cur)==1,"job_domain")
    old,cur=old[0],cur[0]
    need(old["run_id"]==RUN and old["id"]==JOB and old["head_sha"]==HEAD and old["runner_id"]==RUNNER_ID and old["runner_name"]==RUNNER and old["conclusion"]=="success" and old["runner_group_name"]=="GitHub Actions" and "ubuntu-24.04" in old["labels"],"old_host")
    need(run not in (RUN,R1_RUN) and runner not in (RUNNER,"GitHub Actions 1000449837") and cur["run_id"]==run and cur["head_sha"]==head and cur["id"] not in (JOB,R1_JOB) and cur["runner_id"] not in (0,RUNNER_ID,R1_RUNNER_ID) and cur["runner_name"]==runner and cur["runner_group_name"]=="GitHub Actions" and "ubuntu-24.04" in cur["labels"],"new_host")
    return dict(run_id=run,runner=runner,runner_id=cur["runner_id"],job_id=cur["id"],boot=boot,sandbox_run=RUN,sandbox_job=JOB,sandbox_runner=RUNNER,sandbox_runner_id=RUNNER_ID,sandbox_boot="NO_DATA",boot_comparison="NO_DATA",runner_identity_basis="GITHUB_HOSTED_RUN_JOB_RUNNER_IDS")
def regression(archive,out):
    # Audit the complete failed attempt and reproduce its exact old predicate.
    pre=read(R1_D/"receipt.json");fp=R1_D.with_name(R1_D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob((R1_D/"receipt.json").read_bytes())=="392545a7f6f05d786b13af32fb9a793098ae7dda" and blob(fp.read_bytes())=="4763e1a7d5da1d36c9a8400979edcd866db09947" and blob(ap.read_bytes())=="866c88bf26baaa082c7b02b1ef30bf95f0f94ad0" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"r1_receipts")
    flags(pre);flags(fr);zip_flags(aa)
    need(pre["status"]=="R69_REPAIR_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==dict(BIND="success",SOLVE="success",RESTORE="success",AUDIT="success",R69_INDEPENDENT="failure") and fr["status"]=="R69_REPAIR_INDEPENDENT_FAILURE" and fr["independent_runner_certified"] is False and fr["independent_result_sha256"] is None and fr["steps"]==dict(PERSIST="failure",UPLOAD="success",FINALZIP="success"),"r1_failure")
    need(all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and fr["run_id"]==str(R1_RUN) and fr["tested_head"]==R1_HEAD and fr["runner"]=="GitHub Actions 1000449837" and fr["observed_main"]==MAIN and fr["artifact_id"]=="16832263862" and fr["artifact_digest"]==R1_ZIP and fr["evidence_commit"]=="c2538953cb8d662a9813603f1c2f3e28f93c15df" and fr["evidence_tree"]=="43f2a959aff7004622a0e7ead506a0ee7e0dc037","r1_binding")
    need(aa==read(out/"r1-zip-audit.json") and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["zip_sha256"]==R1_ZIP and aa["zip_bytes"]==979674 and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["exact_member_count"]==29 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"r1_zip_audit")
    api=read(out/"49439991364-run.json");need(api["id"]==R1_RUN and api["head_sha"]==R1_HEAD and api["status"]=="completed" and api["conclusion"]=="failure","r1_run")
    jobs=read(out/"49439991364-jobs.json")["jobs"];need(len(jobs)==1,"r1_job_domain");j=jobs[0]
    need(j["id"]==R1_JOB and j["run_id"]==R1_RUN and j["runner_id"]==R1_RUNNER_ID and j["head_sha"]==R1_HEAD and j["conclusion"]=="failure","r1_job")
    need(archive.stat().st_size==979674 and sha(archive.read_bytes())==R1_ZIP,"r1_zip")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==29 and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (R1_D/"receipt.json").read_bytes(),"r1_members")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(R1_D/n).read_bytes(),"r1_member:"+n)
        for n,h in FIXED.items():need(sha(z.read(n))==h and z.read(n)==(out/n).read_bytes(),"r1_frozen:"+n)
    path=REPO/"research/minimal_core/integration/r66_r17_r69_minimal_coupling_repair_independent.py"
    need(blob(path.read_bytes())=="870abc1ecf733d8053d36406a085938071b55bfc","r1_source")
    spec=importlib.util.spec_from_file_location("r69_failed_r1",path);old=importlib.util.module_from_spec(spec);spec.loader.exec_module(old)
    try:old.parent_receipts()
    except KeyError as e:need(e.args==("model_calibrated",),"old_failure_key")
    else:need(False,"old_failure_not_reproduced")
    sfr,saa,spre=parent_receipts()
    for x in (dict(saa,authority=True),{k:v for k,v in saa.items() if k!="authority"},dict(saa,model_calibrated=False)):reject(lambda:zip_flags(x))
    put(out/REG,dict(status="R69_R1_TYPED_RECEIPT_FAILURE_REPRODUCED",r1_run=R1_RUN,r1_job=R1_JOB,r1_runner_id=R1_RUNNER_ID,r1_zip_sha256=R1_ZIP,r1_members=29,original_error="KeyError: model_calibrated",zip_calibration="NOT_APPLICABLE",research_model_calibrated=sfr["model_calibrated"],typed_schema_tamper_rejected=3,report_sha256=REPORT,**FLAGS))
def compare(archive,out):
    fr,aa,pre=parent_receipts()
    api=read(out/"49439341108-run.json")
    need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success" and aa==read(out/"r69-sandbox-zip-audit.json"),"sandbox_api")
    need(archive.stat().st_size==963671 and sha(archive.read_bytes())==ZIP,"archive")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==22 and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (D/"receipt.json").read_bytes(),"members")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(D/n).read_bytes(),"member:"+n)
        for n,h in FIXED.items():need(sha(z.read(n))==h and z.read(n)==(out/n).read_bytes(),"fresh:"+n)
    reg=read(out/REG)
    need(reg["status"]=="R69_R1_TYPED_RECEIPT_FAILURE_REPRODUCED" and reg["r1_zip_sha256"]==R1_ZIP and reg["report_sha256"]==REPORT and reg["typed_schema_tamper_rejected"]==3,"r1_regression")
    who=identity(out)
    result=derive(read(out/"r69-repair-normal.json"),read(out/"r68-descent-normal.json"),read(out/"r69-repair-audit.json"))
    put(out/RESULT,dict(status="R69_REPAIR_INDEPENDENT_DERIVATION_PASS",**who,report_sha256=REPORT,sandbox_zip_sha256=ZIP,sandbox_members=22,parent_archives_freshly_reaudited=2,r1_failure_archive_reaudited=True,r1_regression_sha256=sha((out/REG).read_bytes()),archived_fresh_inputs_equal=True,independent_derivation=result,current_main_certified=False,**FLAGS))
def valid(r,scope):
    flags(r);need(r["status"]=="R69_REPAIR_INDEPENDENT_DERIVATION_PASS" and r["run_id"]==int(scope["run_id"])!=RUN and r["runner"]==scope["runner"]!=RUNNER and r["runner_id"] not in (0,RUNNER_ID,R1_RUNNER_ID) and r["job_id"] not in (JOB,R1_JOB) and r["run_id"]!=R1_RUN and r["runner"]!="GitHub Actions 1000449837" and r["sandbox_run"]==RUN and r["sandbox_job"]==JOB and r["sandbox_runner_id"]==RUNNER_ID and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==r["boot_comparison"]=="NO_DATA" and r["runner_identity_basis"]=="GITHUB_HOSTED_RUN_JOB_RUNNER_IDS" and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["sandbox_members"]==22 and r["parent_archives_freshly_reaudited"]==2 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"result_scope")
    need(r["r1_failure_archive_reaudited"] is True and len(r["r1_regression_sha256"])==64,"regression_binding")
    a=r["independent_derivation"]
    need(a["distinct"]==a["minimum_distance_certified"]==a["original_certificates_preserved"]==93 and a["occurrences"]==2735 and a["unresolved"]==0 and a["primal_equalities"]==2976 and a["dual_inequalities"]==7998 and a["full_pair_cells"]==4557 and a["atomic_dual_inequalities"]==3348 and a["residual_dual_inequalities"]==4650 and a["original_separator_atom_checks"]==864 and a["tamper_rejected"]==210 and a["distinct_distances"]=={"0":69,"1/4":18,"1/2":6},"result_coverage")
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    ok=False;why=None
    try:
        need(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"steps");valid(read(out/RESULT),sc)
        need(all(sha((out/n).read_bytes())==h for n,h in FIXED.items()) and read(out/RESULT)["r1_regression_sha256"]==sha((out/REG).read_bytes()),"fixed");ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R69_REPAIR_INDEPENDENT_PREUPLOAD_PASS" if ok else "R69_REPAIR_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def gate(pre,rb,aa,st,sc):
    flags(pre);zip_flags(aa)
    need(pre["status"]=="R69_REPAIR_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False,"final_scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"final_zip")
    need(pre["files"][RESULT]==sha(rb) and all(pre["files"][n]==h for n,h in FIXED.items()) and pre["files"][REG]==json.loads(rb)["r1_regression_sha256"],"final_hash");valid(json.loads(rb),sc)
def final(f):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R69_REPAIR_INDEPENDENT_PREUPLOAD_PASS","preupload:"+str(pre.get("obstruction")))
        rb=(p/RESULT).read_bytes();aa=read(f/"final-zip-audit.json");gate(pre,rb,aa,st,sc)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):reject(lambda:gate(pre,b0,a0,st,s0))
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R69_REPAIR_INDEPENDENT_PASS" if ok else "R69_REPAIR_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("regression","compare","preupload","final"):globals()[op](*(Path(x).resolve() for x in args))
    else:raise ValueError("command")
