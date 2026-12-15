"""R68 separate-runner exact certificate audit, independent of producer LP.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Synthetic fixed finite model only. No execution or adoption authority.
"""
import hashlib,itertools,json,os,sys,zipfile,copy
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from functools import lru_cache
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r68-complete-coupling-descent-49419334003-1"
RUN=49419334003
HEAD="c8aa6de047e73d77b2d46ca46b17900d857f56d8"
RUNNER="GitHub Actions 1000449783"
BOOT="b33f45e8-c63a-445d-b112-5624f944bc76"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ZIP="24f8aff3977024409c1d813c16b283efe1b71dfcd8e12038bcd2f7fd781feb65"
REPORT="e61c4613ac1393e1fd4bf1f243587cb541ec358b02e61ef71759a529d8d87ad2"
FIXED={"r66-coupling-normal.json":"c32631ae747950fc9932e16796d310f1dd168fc2046d204b2f001c09dce5db33","r67-global-normal.json":"22d182e71646136a171ee8daf0f3db906a0c64867385b763d706437f1547bd2b","r68-descent-normal.json":REPORT,"r68-descent-optimized.json":REPORT,"r68-descent-certificate-audit.json":"47df43f67990ea755cda5c9fd483c8c7d59f995ad6123a9d3fc7f8c000008009"}
PRE="f7266ff680412f40c65984575888865aeda3a7df"
FINAL="20f390c1004c62e19bf81b7a4c7c6fa2b5f5347f"
AUDIT="ebd379a9c2624210d6bc1136e97c3a96dab87179"
RESULT="r68-descent-independent-result.json"
N=(4,3,4,3); E=((0,2),(0,3),(1,2),(1,3))
LIFT="CERTIFIED_LIFT"; BAD="CERTIFIED_OBSTRUCTION"; HOLD="HOLD"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
def need(ok,label):
    if not ok:raise ValueError("R68-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def flags(x):need(all(x[k]==v for k,v in FLAGS.items()),"authority_flags")
def normalized(T):return tuple(tuple(F(x) for x in t) for t in T)
def id_for(r,T):
    obj=dict(objective=r,tables=[list(map(str,t)) for t in T])
    return sha(json.dumps(obj,sort_keys=True,separators=(",",":"),ensure_ascii=True,allow_nan=False).encode())
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
@lru_cache(None)
def model(r):
    need(r in range(3),"objective")
    M=tuple(tuple(F((6 if j==3 else 2 if j==r else 0) if i%2==0 else (6 if j==r else 1),8) for j in range(n)) for i,n in enumerate(N))
    S=tuple(tuple(j for j,q in enumerate(m) if q) for m in M)
    J=tuple(itertools.product(*S))
    U=tuple((i,j) for i,s in enumerate(S) for j in s[:-1])
    P=tuple((e,i,j,a,b) for e,(i,j) in enumerate(E) for a in S[i][:-1] for b in S[j][:-1])
    need(len(J)==36 and len(U)==6 and len(P)==9,"model")
    return M,S,J,U,P
def coordinates(a,U,P):return (1,)+tuple(int(a[i]==j) for i,j in U)+tuple(int(a[i]==x and a[j]==y) for _,i,j,x,y in P)
def rank(A):
    M=[list(map(F,row)) for row in A];k=0
    for j in range(len(M[0])):
        p=next((i for i in range(k,len(M)) if M[i][j]),None)
        if p is None:continue
        M[k],M[p]=M[p],M[k];z=M[k][j];M[k]=[x/z for x in M[k]]
        for i in range(k+1,len(M)):
            z=M[i][j]
            if z:M[i]=[x-z*y for x,y in zip(M[i],M[k],strict=True)]
        k+=1
        if k==len(M):break
    return k
def local(r,T):
    M,*_=model(r);n=0
    need(len(T)==4,"edge_count")
    for (i,j),t in zip(E,T,strict=True):
        need(len(t)==N[i]*N[j] and min(t)>=0 and sum(t)==1,"local_simplex")
        for a in range(N[i]):
            need(sum(t[a*N[j]+b] for b in range(N[j]))==M[i][a],"row_marginal");n+=1
        for b in range(N[j]):
            need(sum(t[a*N[j]+b] for a in range(N[i]))==M[j][b],"column_marginal");n+=1
    return n
def projection(r,p):
    M,S,J,U,P=model(r);need(len(p)==36 and min(p)>=0 and sum(p)==1,"joint_simplex")
    for i,n in enumerate(N):
        need(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==x) for x in range(n))==M[i],"joint_unary")
    return tuple(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==x and a[j]==y) for x in range(N[i]) for y in range(N[j])) for i,j in E)
def certificate(r,T,c):
    M,S,J,U,P=model(r)
    need(c["coordinate_count"]==16 and c["atom_count"]==36 and c["execution_permission"] is False and 0<=c["pivots"]<=20000,"certificate_scope")
    if c["state"]==LIFT:
        need(projection(r,tuple(map(F,c["atom_weights"])))==T,"all_pair_cells")
        return (49,0)
    if c["state"]==BAD:
        y=tuple(map(F,c["separator"]));need(len(y)==16,"separator_length")
        coeff=[[F()]*len(t) for t in T]
        coeff[0]=[y[0]]*len(T[0])
        for z,(i,a) in zip(y[1:7],U,strict=True):
            e=next(e for e,p in enumerate(E) if i in p);u,v=E[e]
            for x,w in itertools.product(range(N[u]),range(N[v])):
                if (x if i==u else w)==a:coeff[e][x*N[v]+w]+=z
        for z,(e,i,j,a,b) in zip(y[7:],P,strict=True):coeff[e][a*N[j]+b]+=z
        for a in J:
            q=sum(coeff[e][a[i]*N[j]+a[j]] for e,(i,j) in enumerate(E))
            need(q==dot(y,coordinates(a,U,P))>=0,"atom_separator")
        b=(F(1),)+tuple(M[i][a] for i,a in U)+tuple(T[e][a*N[j]+b] for e,i,j,a,b in P)
        q=sum(dot(x,t) for x,t in zip(coeff,T,strict=True))
        need(q==dot(y,b)==F(c["separation_value"])<0,"strict_separation")
        return (0,36)
    need(False,"unresolved_scope")
def cycle(r,T):
    ds=[]
    for (i,j),t in zip(E,T,strict=True):
        bit=lambda k,a: a==r if k%2==0 else a!=r
        ds.append(sum(t[a*N[j]+b] for a,b in itertools.product(range(N[i]),range(N[j])) if bit(i,a)!=bit(j,b)))
    return any(2*x>sum(ds) for x in ds)
def reject(f):
    try:f()
    except ValueError:return
    raise ValueError("R68-independent:tamper_accepted")
def derive(R,B,C):
    flags(R);flags(B);flags(C)
    need(R["status"]=="R68_COMPLETE_COUPLING_DESCENT_RESEARCH" and R["scope"]=="R67_FIXED_FOUR_POTENTIAL_SIGNAL_GLOBAL_LIFT_OF_ALL_FOUR_ORDERED_PAIR_TABLES" and R["phase_i_cap"]==20000 and R["prior_git_archives"]==66 and R["unresolved_distinct"]==0,"report_scope")
    need(R["memory_head"]==B["memory_head"]==C["memory_head"] and R["checkpoint_digest"]==B["checkpoint_digest"]==C["checkpoint_digest"],"root")
    ranks={str(r):rank(zip(*(coordinates(a,model(r)[3],model(r)[4]) for a in model(r)[2]),strict=True)) for r in range(3)}
    need(set(ranks.values())=={16},"coordinate_rank")
    catalog={};states=Counter();cells=atoms=unary=tamper=0;pivots=[]
    for entry in R["catalogue"]:
        r=entry["scenario"]["objective"];T=normalized(entry["scenario"]["tables"]);c=entry["certificate"];h=id_for(r,T)
        need(h==entry["scenario_id"] and h not in catalog,"scenario_identity")
        unary+=local(r,T);a,b=certificate(r,T,c);cells+=a;atoms+=b
        state=c["state"];states[state]+=1;catalog[h]=(r,T,state);pivots.append(c["pivots"])
        bad=copy.deepcopy(c)
        if state==LIFT:bad["atom_weights"][0]="-1"
        else:bad["separator"]=[str(-F(x)) for x in c["separator"]]
        reject(lambda:certificate(r,T,bad));tamper+=1
    need(len(catalog)==R["distinct_scenarios"]==93 and states==Counter({LIFT:69,BAD:24}),"distinct_counts")
    expected=[];counts={};seen=set();parent=0;old=new=0;r66dist={};new_ids=set()
    def add(origin,where,r,T):
        nonlocal old,new
        h=id_for(r,T);need(h in catalog,"missing_scenario")
        rr,tt,state=catalog[h];need((rr,tt)==(r,T),"hash_collision")
        expected.append(dict(origin=origin,**where,scenario_id=h,state=state));seen.add(h)
        counts.setdefault(origin,dict.fromkeys((LIFT,BAD,HOLD),0))[state]+=1
        if origin=="R66":
            r66dist[h]=state
            if cycle(r,T):
                need(state==BAD,"known_cycle");old+=1
            elif state==BAD:new+=1;new_ids.add(h)
        elif origin=="R67":need(state==LIFT,"parent_lift")
        else:need(state==BAD,"constructed")
    for origin,src in (("R66",B),("R67",C)):
        need(src["exact_cases"]==108,"parent_cases")
        for g in src["groups"]:
            for f in g["fee_cases"]:
                for i,o in enumerate(f["rows"]):
                    r=o["objective"]
                    if origin=="R66":T=normalized(o["tables"]);local(r,T)
                    else:T=projection(r,tuple(map(F,o["atom_weights"])));parent+=1
                    add(origin,dict(budget=g["budget"],prior_id=g["prior_id"],fee=f["fee"],row=i),r,T)
    for i,o in enumerate(C["gluing_scan"]["constructed_obstructions"]):
        s=o["scenario"];add("R67_CONSTRUCTED_OBSTRUCTION",dict(index=i),s["objective"],normalized(s["tables"]))
    need(expected==R["occurrences"] and len(expected)==2735 and seen==set(catalog),"all_occurrences")
    need(counts==R["occurrence_counts"]=={"R66":{LIFT:1334,BAD:33,HOLD:0},"R67":{LIFT:1365,BAD:0,HOLD:0},"R67_CONSTRUCTED_OBSTRUCTION":{LIFT:0,BAD:3,HOLD:0}},"occurrence_counts")
    need(Counter(r66dist.values())==Counter({LIFT:34,BAD:21}) and old==R["r66_cycle_obstruction_occurrences"]==26 and new==R["r66_new_obstruction_occurrences"]==7 and len(new_ids)==6 and parent==1365,"coverage")
    need(cells==3381 and atoms==864 and unary==2604 and tamper==93 and min(pivots)==13 and max(pivots)==65,"certificate_coverage")
    return dict(distinct_states=dict(states),occurrence_counts=counts,coordinate_ranks=ranks,full_pair_cell_checks=cells,full_atom_separator_checks=atoms,local_unary_checks=unary,occurrence_checks=len(expected),parent_joint_checks=parent,r66_distinct_states=dict(Counter(r66dist.values())),old_cycle_obstructions=old,new_obstruction_occurrences=new,new_obstruction_distinct=len(new_ids),tamper_rejected=tamper,pivot_range=[min(pivots),max(pivots)])
def parent_receipts():
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and blob((D/"receipt.json").read_bytes())==PRE and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"frozen_receipts")
    flags(fr);flags(pre)
    need(fr["status"]=="R68_DESCENT_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["observed_main"]==MAIN and fr["artifact_id"]=="16822852942" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="6da15bb43d84e4bd6901dc9ab370e178239fcad9" and fr["evidence_tree"]=="ebf9434ede878e74eaad45521e1a3f31b6a8cded" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(pre["status"]=="R68_DESCENT_PREUPLOAD_PASS" and all(v=="success" for v in pre["steps"].values()) and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"sandbox_preupload")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["exact_member_count"]==417 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip_audit")
    return fr,aa,pre
def identity():
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(run!=RUN and runner!=RUNNER and boot!=BOOT,"separate_runner")
    return dict(run_id=run,runner=runner,boot=boot)
def compare(archive,out):
    fr,aa,pre=parent_receipts();api=read(out/"49419334003-run.json")
    need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success" and aa==read(out/"49419334003-zip-audit.json"),"sandbox_api")
    need(archive.stat().st_size==6757580 and sha(archive.read_bytes())==ZIP,"sandbox_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json")
        need(len(names)==len(set(names))==417 and f.testzip() is None and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"archive_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        for n,h in FIXED.items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fresh_fixed:"+n)
        old=read(D/"r51-frozen-plan.json")
        need(old["identity"]==dict(boot=BOOT,runner=RUNNER) and old["run_id"]==RUN,"sandbox_identity")
    who=identity();plan=read(out/"r51-frozen-plan.json");need(plan["identity"]==dict(boot=who["boot"],runner=who["runner"]) and plan["run_id"]==who["run_id"],"fresh_plan")
    result=derive(read(out/"r68-descent-normal.json"),read(out/"r66-coupling-normal.json"),read(out/"r67-global-normal.json"))
    put(out/RESULT,dict(status="R68_DESCENT_INDEPENDENT_DERIVATION_PASS",sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,**who,report_sha256=REPORT,sandbox_zip_sha256=ZIP,prior_git_archives_reaudited=67,raw_failure_artifacts=1,archived_fresh_inputs_equal=True,independent_derivation=result,current_main_certified=False,**FLAGS))
def valid(r,scope):
    flags(r);need(r["status"]=="R68_DESCENT_INDEPENDENT_DERIVATION_PASS" and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(scope["run_id"])!=RUN and r["runner"]==scope["runner"]!=RUNNER and r["boot"]!=BOOT and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["prior_git_archives_reaudited"]==67 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"result_binding")
    a=r["independent_derivation"]
    need(a["distinct_states"]=={LIFT:69,BAD:24} and a["coordinate_ranks"]==dict.fromkeys(("0","1","2"),16) and a["occurrence_checks"]==2735 and a["full_pair_cell_checks"]==3381 and a["full_atom_separator_checks"]==864 and a["local_unary_checks"]==2604 and a["parent_joint_checks"]==1365 and a["old_cycle_obstructions"]==26 and a["new_obstruction_occurrences"]==7 and a["new_obstruction_distinct"]==6 and a["tamper_rejected"]==93,"result_coverage")
def expected_steps():
    _,_,pre=parent_receipts();return dict.fromkeys(tuple(pre["steps"])+("R68_INDEPENDENT",),"success")
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in expected_steps()};scope=dict(tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    ok=False;why=None
    try:
        need(st==expected_steps() and scope["observed_main"]==MAIN,"steps")
        valid(read(out/RESULT),scope)
        need(all(sha((out/n).read_bytes())==h for n,h in FIXED.items()),"fixed")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R68_DESCENT_INDEPENDENT_PREUPLOAD_PASS" if ok else "R68_DESCENT_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**scope,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def gate(pre,rb,aa,st,sc):
    flags(pre)
    need(pre["status"]=="R68_DESCENT_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==expected_steps() and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False,"final_scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"final_zip")
    need(pre["files"][RESULT]==sha(rb) and all(pre["files"][n]==h for n,h in FIXED.items()),"final_hash")
    valid(json.loads(rb),sc)
def final(f):
    p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/RESULT).read_bytes();aa=read(f/"final-zip-audit.json");gate(pre,rb,aa,st,sc)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):
            reject(lambda:gate(pre,b0,a0,st,s0))
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R68_DESCENT_INDEPENDENT_PASS" if ok else "R68_DESCENT_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
