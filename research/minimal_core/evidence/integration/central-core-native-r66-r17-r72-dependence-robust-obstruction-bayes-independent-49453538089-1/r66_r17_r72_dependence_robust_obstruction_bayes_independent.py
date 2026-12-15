"""R72 independent minimax certificate audit. Direct authorship.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R72 optimizer import. Direct model-wise tree evaluation and independent
scalar backward induction at each supplied dual prior. Reuse only fixed
R71 archives and the R72 parent archive binding step, not its optimizer.
"""
from fractions import Fraction as F
from pathlib import Path
from itertools import combinations, product
from collections import Counter
from functools import lru_cache
import hashlib,json,os,sys,zipfile

ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="1465a5e138c5162626fbd7351172f353021b26b2"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r72-dependence-robust-obstruction-bayes-49446108797-1"
ZIP="df286d89f671ccb1166729d011ec93215d05e44c4664e0d394277c756263b160"
MAN="5d2378f9df01ecbecbad1b2a05e4d8d6f3ae29c7606b001990f395cfa3add5ef"
SZIP="a4e0e10d0e46d7dd7d313305321b8f286e4499d0024945fdc977fce9abb43e96"
IZIP="0686255d46834801515ad4b4837bcdeac753fe7da825a601b1b353601812de2f"
SMAN="5d9e40c160fa5600e6fa6851f090aa09b9d98f357fdbc902b95a9c2d9c629651"
IR="e0c7a4f614ebccea645d1df4c4c2607d3ce5a5a872369baa08b01fe64f1b0456"
R70="edea521fd17132f17ce7fbd95ffdc3559440ee4923d926c0a8ffa0185578d049"
MODES=("FRESH_PRODUCT","SHARED_QUANTILE")
PAIRS=tuple(combinations(range(4),2))
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
EXPECTED=dict(cases=24,conditions=648,certificates_verified=1296,tamper_rejected=648,
    adaptive_interior_dual=49,adaptive_two_policy_certificates=46,fixed_two_policy_certificates=23,
    equal_prior_model_information_value=258,equal_prior_strict_adaptive_vs_fixed=237,
    equal_prior_strict_two_vs_one=341,one_model_zero_histories=4812,
    robust_above_equal_prior=303,robust_above_known_worst=49,
    robust_strict_adaptive_vs_fixed=146,robust_strict_two_vs_one=300,
    union_positive_histories=7800,zero_both_histories=56136)
def check(ok,label):
    if not ok:raise ValueError("R72-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def vec(x):return tuple(map(F,x))
def total(xs):return sum(xs,F(0))
def dot(x,y):return total(a*b for a,b in zip(x,y,strict=True))
def tv(a,b):return total(abs(x-y) for u,v in zip(a,b,strict=True) for x,y in zip(u,v,strict=True))/2
def pin_flags(r):
    for k,v in FLAGS.items():check(r[k] is v,"authority:"+k)
def archive_check(archive,out):
    f=D.with_name(D.name+"-final-audit");p=D/"receipt.json"
    pre=read(p);fr=read(f/"receipt.json")
    check(blob(p.read_bytes())=="302b890c6104ef1af500152d275d0a453e7f5d74" and blob((f/"receipt.json").read_bytes())=="2e06c1ecf663ed96af2ffa058ae2ae259ccfc788","receipt pins")
    for r in (pre,fr):
        pin_flags(r);check(r["run_id"]=="49446108797" and r["tested_head"]==HEAD and r["observed_main"]==MAIN and r["independent_runner_certified"] is False,"parent scope")
    check(pre["status"]=="R72_SANDBOX_PREUPLOAD_PASS" and fr["status"]=="R72_SANDBOX_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"parent stages")
    check(fr["artifact_id"]=="16835651833" and fr["artifact_digest"]==ZIP and fr["result_sha256"]==MAN and fr["evidence_commit"]=="6e7720752e29b847c391718fbc7239550472dffc" and fr["evidence_tree"]=="de3f249c94d8427632a41777cfebf954bf3fcf54","archive scope")
    a=read(out/"r72-sandbox-zip-audit.json")
    check(a==read(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and a["exact_member_count"]==66,"fresh ZIP audit")
    check(archive.stat().st_size==189087 and sha(archive.read_bytes())==ZIP,"archive bytes")
    run=read(out/"49446108797-run.json");job=read(out/"49446108797-jobs.json")["jobs"]
    check(run["id"]==49446108797 and run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and len(job)==1 and job[0]["id"]==152207585749 and job[0]["runner_id"]==1000449845 and job[0]["conclusion"]=="success","parent CI")
    now=read(out/"r72-runner-identity.json")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();check(len(names)==len(set(names))==66 and set(names)==set(pre["files"])|{"receipt.json"} and z.testzip() is None,"archive domain")
        check(z.read("receipt.json")==p.read_bytes(),"archive receipt")
        for n,h in pre["files"].items():check(sha(z.read(n))==h and z.read(n)==(D/n).read_bytes(),"member:"+n)
        old=json.loads(z.read("r72-runner-identity.json"))
        check(old["runner_id"]==1000449845 and old["job_id"]==152207585749 and old["tested_head"]==HEAD and all(now[k]!=old[k] for k in ("runner_id","job_id","run_id","boot","runner")),"distinct runner")
        b=z.read("r72-normal.json");check(sha(b)==MAN and b==z.read("r72-optimized.json"),"manifest bytes")
        M=json.loads(b);pin_flags(M)
        check(M["status"]=="R72_DEPENDENCE_ROBUST_SEQUENTIAL_RESEARCH" and M["parent_manifest_sha256"]==SMAN and M["parent_independent_sha256"]==IR and M["parent_r70_sha256"]==R70 and M["hidden_model_fixed_across_horizon"] is True and M["common_model_blind_terminal_decisions"] is True and M["joint_law_for_original_obstruction"] is False and M["observation_horizon"]==2 and M["distinct_edges_only"] is True and M["model_prior_independent_of_hypothesis"] is True and M["randomization"]=="PRIVATE_EX_ANTE_OVER_COMMON_DETERMINISTIC_TREES" and M["adversary"]=="FIXED_MODEL_SELECTED_BEFORE_OBSERVATIONS_AND_PRIVATE_RANDOMIZATION","model scope")
        rows=[]
        for j,x in enumerate(M["case_index"]):
            name="r72-normal-case-%02d.json"%j;bb=z.read(name)
            check(x["index"]==j and sha(bb)==x["sha256"] and bb==z.read(name.replace("normal","optimized")),"case bytes")
            r=json.loads(bb);check(r["scenario_id"]==x["scenario_id"],"case identity");pin_flags(r);rows.append(r)
        check(len(rows)==24,"case coverage")
    return M,rows
def parent_rows(s,i):
    check(sha(s.read_bytes())==SZIP and sha(i.read_bytes())==IZIP,"R71 archive pins")
    with zipfile.ZipFile(s) as a,zipfile.ZipFile(i) as b:
        r=a.read("r70-observation-normal.json");x=a.read("r71-sequential-normal.json");y=b.read("r71-independent-normal.json")
        check(sha(r)==R70 and sha(x)==SMAN and sha(y)==IR and r==b.read("r70-observation-normal.json"),"R71 results")
        R=json.loads(r);M=json.loads(x);I=json.loads(y)
        check(I["status"]=="R71_INDEPENDENT_EXACT_RECONSTRUCTION_PASS" and I["sandbox_manifest_sha256"]==SMAN and len(R["cases"])==len(M["case_index"])==24,"R71 scope")
        rows=[]
        for j,c in enumerate(M["case_index"]):
            data=a.read("r71-sequential-normal-case-%02d.json"%j)
            check(sha(data)==c["sha256"]==I["case_sha256"][j],"R71 row")
            rows.append(json.loads(data))
        return R["cases"],rows
class Experiment:
    def __init__(self,c,pr,p):
        self.w=vec(pr["prior"]);self.n=len(self.w)
        check(pr["prior"]==p["prior"] and sum(self.w)==1 and min(self.w)>=0,"prior")
        H=[tuple(vec(t) for t in c["original_scenario"]["tables"])]+[tuple(vec(t) for t in a["tables"]) for a in c["alternative_sources"]]
        self.d=F(c["distance"]);self.C=tuple(tuple(tv(a,b) for b in H) for a in H)
        check(self.C==tuple(vec(t) for t in c["pairwise_tv"]) and len(H)==self.n,"loss")
        self.lens=tuple(map(len,H[0]));zero=(F(0),)*self.n
        self.first={}
        for e in range(4):
            for j in range(self.lens[e]):
                m=tuple(w*T[e][j] for w,T in zip(self.w,H,strict=True))
                if sum(m):self.first[e,j]=m
        self.joint=[{},{}];self.union={};self.exclusive=0;self.zeros=0
        check([m["model"] for m in p["models"]]==list(MODES),"models")
        for k,(e,f) in enumerate(PAIRS):
            tables=[]
            for mode in range(2):
                z=p["models"][mode]["pairs"][k];check(z["edges"]==[e,f] and z["shape"]==[self.lens[e],self.lens[f]],"pair scope")
                cells={}
                for h in z["positive_histories"]:
                    j,l=h["cells"];m=vec(h["mass"]);check((j,l) not in cells and 0<=j<self.lens[e] and 0<=l<self.lens[f] and len(m)==self.n and min(m)>=0 and total(m)==F(h["probability"])>0,"pair mass")
                    cells[j,l]=m
                check(len(cells)+z["zero_histories"]==self.lens[e]*self.lens[f],"pair domain")
                for u,v in ((e,f),(f,e)):
                    for j in range(self.lens[u]):
                        m=tuple(total(cells.get((j,l) if u==e else (l,j),zero)[h] for l in range(self.lens[v])) for h in range(self.n))
                        check(m==self.first.get((u,j),zero),"pair marginal")
                tables.append(cells)
            keys=set(tables[0])|set(tables[1]);self.exclusive+=sum((j,l) not in tables[0] or (j,l) not in tables[1] for j,l in keys)
            self.zeros+=self.lens[e]*self.lens[f]-len(keys)
            for j,l in sorted(keys):
                for u,v,x,y in ((e,f,j,l),(f,e,l,j)):
                    self.union.setdefault((u,x,v),[]).append(y)
                    for mode in range(2):self.joint[mode][u,x,v,y]=tables[mode].get((j,l),zero)
        self.count=sum(len(v) for v in self.union.values())//2
    def coverage(self,alpha):return dict(original_prior=alpha,union_positive_histories=self.count,zero_both_histories=self.zeros,one_model_zero_histories=self.exclusive)
class Audit:
    def __init__(self,E,pen,fee):
        self.E=E;self.fee=fee;self.L=tuple(tuple(x+(pen*E.d if j==0 else 0) for x in t) for j,t in enumerate(E.C))
        self.root=tuple(dot(E.w,t) for t in self.L)
        self.stop={h:tuple(dot(m,t) for t in self.L) for h,m in E.first.items()}
        self.leaf=[{h:tuple(dot(m,t) for t in self.L) for h,m in j.items()} for j in E.joint]
    @lru_cache(None)
    def scalar(self,q):
        # Scalar Bellman recurrence using model-weighted risks, with common
        # terminal labels. No risk-vector optimizer or envelope search.
        root=min(self.root);ones={};fixed={};adapt={}
        for e in range(4):
            hs=[(h,m) for h,m in self.E.first.items() if h[0]==e]
            ones[e]=self.fee+total(min(self.stop[h]) for h,_ in hs)
            continuations={}
            for (u,j),m in hs:
                for f in range(4):
                    if e==f:continue
                    terms=[]
                    for k in self.E.union.get((e,j,f),[]):
                        h=(e,j,f,k)
                        terms.append(min(q*a+(1-q)*b for a,b in zip(self.leaf[0][h],self.leaf[1][h],strict=True)))
                    continuations[j,f]=self.fee*sum(m)+total(terms)
            adapt[e]=self.fee+total(min([min(self.stop[e,j])]+[continuations[j,f] for f in range(4) if f!=e]) for (_,j),m in hs)
            for f in range(e+1,4):fixed[e,f]=self.fee+total(continuations[j,f] for (_,j),m in hs)
        a={"STOP":root,**{"EDGE_"+str(e):v for e,v in adapt.items()}}
        b={"STOP":root,**{"EDGE_"+str(e):v for e,v in ones.items()},**{"PAIR_%d_%d"%(e,f):v for (e,f),v in fixed.items()}}
        return a,b,min([root]+list(ones.values()))
    def optimum(self,q,scope):
        values=self.scalar(q)[0 if scope=="adaptive" else 1];v=min(values.values())
        return v,[k for k,w in values.items() if w==v]
    def evaluate(self,p,scope):
        e=p["edge"]
        if e==-1:
            check(set(p)=={"edge","label"} and type(p["label"]) is int and 0<=p["label"]<len(self.L),"stop label")
            return (self.root[p["label"]],)*2
        check(type(e) is int and 0<=e<4 and set(p)=={"edge","branches"},"root policy")
        br=p["branches"];valid=sorted(j for u,j in self.E.first if u==e)
        check([b[0] for b in br]==valid,"complete first history")
        if scope=="fixed":check(len({b[1] for b in br})==1,"fixed observation")
        risk=[self.fee,self.fee]
        for j,f,z in br:
            check(type(f) is int and -1<=f<4 and f!=e,"second edge")
            if f==-1:
                check(type(z) is int and 0<=z<len(self.L),"first review")
                for m in range(2):risk[m]+=self.stop[e,j][z]
            else:
                check([x[0] for x in z]==sorted(self.E.union.get((e,j,f),[])),"union support")
                for k,a in z:check(type(a) is int and 0<=a<len(self.L),"terminal label")
                for m in range(2):risk[m]+=self.fee*sum(self.E.first[e,j])+total(self.leaf[m][e,j,f,k][a] for k,a in z)
        return tuple(risk)
    def verify(self,c,scope):
        q,v=F(c["q"]),F(c["value"]);check(0<=q<=1,"dual domain")
        check(self.optimum(q,scope)[0]==v,"independent Bellman lower bound")
        w=vec([x["weight"] for x in c["components"]]);check(1<=len(w)<=2 and min(w)>0 and sum(w)==1,"primal domain")
        risks=[]
        for x in c["components"]:
            r=self.evaluate(x["policy"],scope);check(r==vec(x["risk"]) and q*r[0]+(1-q)*r[1]==v,"direct component evaluation");risks.append(r)
        r=tuple(total(a*b[m] for a,b in zip(w,risks,strict=True)) for m in range(2))
        check(r==vec(c["risk"]) and max(r)==v,"primal upper bound")
        return v
def compare(out,s,i,z,dst):
    M,rows=archive_check(z,out);cases,parents=parent_rows(s,i)
    C=Counter();maxgap=F(0);maxrow=None
    for c,p,row in zip(cases,parents,rows,strict=True):
        check(c["scenario_id"]==p["scenario_id"]==row["scenario_id"] and len(row["conditions"])==27,"case alignment")
        coverage=[]
        for pr,pp in zip(c["priors"],p["priors"],strict=True):
            E=Experiment(c,pr,pp);cov=E.coverage(pr["original_prior"]);coverage.append(cov)
            for k in ("union_positive_histories","zero_both_histories","one_model_zero_histories"):C[k]+=cov[k]
            for pen,fee in product((F(0),F(1,2),F(1)),(F(0),F(1,64),F(1,16))):
                matches=[t for t in row["conditions"] if F(t["original_prior"])==F(pr["original_prior"]) and F(t["penalty"])==pen and F(t["fee"])==fee]
                check(len(matches)==1,"condition coverage");t=matches[0];g=Audit(E,pen,fee)
                one=g.scalar(F(1,2))[2];base=min(g.root)
                known=[]
                for m,q in enumerate((F(1),F(0))):
                    op=next(x for x in pp["models"][m]["policies"] if F(x["penalty"])==pen and F(x["fee"])==fee)
                    v,l=g.optimum(q,"adaptive");f,fl=g.optimum(q,"fixed")
                    check(v==F(op["adaptive_minimum"]) and l==op["adaptive_minimizers"] and f==F(op["fixed_minimum"]) and fl==op["fixed_minimizers"],"R71 endpoints")
                    known.append(v)
                mid,labels=g.optimum(F(1,2),"adaptive");midf,_=g.optimum(F(1,2),"fixed")
                check(tuple(known)==vec(t["known_values"]) and one==F(t["one_value"]) and base==F(t["stop_value"]) and mid==F(t["equal_prior_value"]) and midf==F(t["equal_prior_fixed"]) and labels==t["equal_prior_root_minimizers"],"Bayes baseline")
                a=t["adaptive"];f=t["fixed"];v=g.verify(a,"adaptive");vf=g.verify(f,"fixed")
                check(max(known)<=v<=vf<=one<=base and mid<=v and midf<=vf and total(known)/2<=mid,"bounds")
                bad=dict(a,risk=[str(v+1),str(v+1)])
                try:g.verify(bad,"adaptive")
                except ValueError:pass
                else:raise ValueError("tampered risk accepted")
                check(t["tamper_rejected"] is True,"historical tamper")
                C["conditions"]+=1;C["certificates_verified"]+=2;C["tamper_rejected"]+=1
                C["robust_strict_two_vs_one"]+=int(v<one);C["robust_strict_adaptive_vs_fixed"]+=int(v<vf)
                C["robust_above_known_worst"]+=int(v>max(known));C["robust_above_equal_prior"]+=int(v>mid)
                C["adaptive_two_policy_certificates"]+=int(len(a["components"])==2);C["fixed_two_policy_certificates"]+=int(len(f["components"])==2)
                C["adaptive_interior_dual"]+=int(0<F(a["q"])<1)
                C["equal_prior_strict_two_vs_one"]+=int(mid<one);C["equal_prior_strict_adaptive_vs_fixed"]+=int(mid<midf)
                C["equal_prior_model_information_value"]+=int(mid>total(known)/2)
                if v-mid>maxgap:
                    maxgap=v-mid;maxrow=dict(scenario_id=row["scenario_id"],original_prior=t["original_prior"],penalty=t["penalty"],fee=t["fee"],robust_value=str(v),equal_prior_value=str(mid),gap=str(maxgap))
        check(coverage==row["coverage"],"support coverage")
    C["cases"]=len(rows);check(dict(C)==EXPECTED and all(M["summary"][k]==v for k,v in C.items()),"independent summary")
    check(M["summary"]["maximum_robust_equal_prior_gap"]==str(maxgap) and M["summary"]["maximum_gap_case"]==maxrow,"maximum gap")
    put(dst,dict(status="R72_INDEPENDENT_PRIMAL_DUAL_PASS",counts=dict(C),maximum_robust_equal_prior_gap=str(maxgap),maximum_gap_case=maxrow,sandbox_manifest_sha256=MAN,sandbox_zip_sha256=ZIP,case_hashes=[x["sha256"] for x in M["case_index"]],independent_optimizer_import=False,runner=read(out/"r72-runner-identity.json"),**FLAGS))
def audit(out):
    a=out/"r72-independent-normal.json";b=out/"r72-independent-optimized.json";x=read(a)
    check(a.read_bytes()==b.read_bytes() and x["status"]=="R72_INDEPENDENT_PRIMAL_DUAL_PASS" and x["counts"]==EXPECTED and x["independent_optimizer_import"] is False and len(x["case_hashes"])==24,"process equality")
    put(out/"r72-independent-audit.json",dict(status="R72_INDEPENDENT_AUDIT_PASS",result_sha256=sha(a.read_bytes()),counts=EXPECTED,**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {x.relative_to(p).as_posix():sha(x.read_bytes()) for x in p.rglob("*") if x.is_file()}
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};sc=scope();ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages")
        a=read(out/"r72-independent-audit.json");x=read(out/"r72-independent-normal.json")
        check(a["status"]=="R72_INDEPENDENT_AUDIT_PASS" and a["counts"]==x["counts"]==EXPECTED and a["result_sha256"]==sha((out/"r72-independent-normal.json").read_bytes())==sha((out/"r72-independent-optimized.json").read_bytes()),"independent result")
        j=x["runner"];check(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"runner scope");ok=True
    except (ValueError,KeyError,TypeError,OSError) as exc:why=str(exc)
    put(out/"receipt.json",dict(status="R72_INDEPENDENT_PREUPLOAD_PASS" if ok else "R72_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=False,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    commit=os.environ["COMMIT"];tree=os.environ["TREE"];digest=os.environ["DIGEST"];ok=False;why=None;result=None
    try:
        check(pre["status"]=="R72_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json")
        check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==commit and a["git_subtree"]==tree and a["zip_sha256"]==digest and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        check(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        x=read(p/"r72-independent-normal.json");b=read(p/"r72-independent-audit.json")
        check(x["counts"]==b["counts"]==EXPECTED and b["result_sha256"]==pre["files"]["r72-independent-normal.json"]==pre["files"]["r72-independent-optimized.json"],"final result")
        result=b["result_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as exc:why=str(exc)
    put(out/"receipt.json",dict(status="R72_INDEPENDENT_PASS" if ok else "R72_INDEPENDENT_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=ok,artifact_id=os.environ["ARTIFACT"],artifact_digest=digest,evidence_commit=commit,evidence_tree=tree,independent_result_sha256=result,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("compare","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
