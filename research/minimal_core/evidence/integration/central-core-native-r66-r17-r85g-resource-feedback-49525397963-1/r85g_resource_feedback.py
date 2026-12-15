"""R85G bounded Native self-organization and resource observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. Research only.
"""
from pathlib import Path
import sys, os, time, hashlib, json, importlib.util, math, subprocess, resource, statistics
from fractions import Fraction as F
from collections import Counter
HERE=Path(__file__).resolve()
ROOT=HERE.parents[3]
def need(ok,msg):
    if not ok:raise ValueError("R85G "+msg)
def raw(x):return json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False).encode()
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:
        f.write(raw(x)+b"\n");f.flush();os.fsync(f.fileno())
def pin(rel,h):
    b=(ROOT/rel).read_bytes()
    need(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==h,rel)
    return b

prior=json.loads(pin("research/minimal_core/evidence/integration/central-core-native-r66-r17-r85e-full-replay-r2-49521579735-1-final-audit/receipt.json","697d1029e76929d4e2ad23c86503122a09e290d4"))
need(prior["status"]=="R85E_TRIAL_PASS" and prior["offline_decision"]=="OFFLINE_CRITERIA_MET" and prior["independent_runner_certified"] is True,"prior")
for path,h in {"runtime/kuuos_gauge_field_self_organization_types_v0_60.py":"8d9e200ca7bd646cb994178cf3c222e7e15c02e7","runtime/kuuos_self_organization_cycle_v0_78.py":"143209ae860586c251a05681093d23886ae9a005","runtime/kuuos_self_organization_supervisor_v0_78.py":"23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b","runtime/kuuos_self_organization_types_v0_78.py":"2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678"}.items():pin(path,h)
sys.path.insert(0,str(ROOT))
from runtime import kuuos_self_organization_types_v0_78 as T
from runtime import kuuos_self_organization_supervisor_v0_78 as N
B="research/minimal_core/integration/r66_r17_r85b1_frozen_replay_profile.py"
pin(B,"1507fae746f498dd49d7849994ac6d35af829993")
spec=importlib.util.spec_from_file_location("frozen",ROOT/B)
H=importlib.util.module_from_spec(spec);spec.loader.exec_module(H)
report,read_case,now,RATIOS,LAMS,SPECS=H.report,H.read_case,H.now,H.RATIOS,H.LAMS,H.SPECS
ARMS=("original","candidate","explore")
ROLES=("sandbox","independent")
def state(v):
    s=T.StructureState(v["revision"],tuple(map(tuple,v["coordinates"])),tuple(v["protected_coordinates"]),tuple(v["lineage"]))
    need(s.to_dict()==v and s.values["authority"]==0 and 0<=s.values["charge"]<=1,"state")
    return s
def initial():
    return dict(state=T.StructureState(0,(("authority",0.0),("charge",0.5)),("authority",)).to_dict(),
                odds={str(i):"1" for i in (1,2,4)},seen=[])
def entropy(p):
    return -p*math.log2(p)-(1-p)*math.log2(1-p)
def plan(mem,edges):
    # Latent low/high preservation likelihoods 1/4 and 3/4. Log preference ratio one bit.
    rows=[]
    for oi,g in edges:
        if oi in mem["seen"]:continue
        odds=F(mem["odds"][str(g)])
        p=float((1+3*odds)/(4*(1+odds)))
        info=entropy(p)-entropy(0.25)
        rows.append((round(math.log2(3)-p-info,12),oi,g))
    need(rows,"unseen transition")
    _,oi,g=min(rows)
    charge=state(mem["state"]).values["charge"]
    return dict(order=oi,group=g,lambda_index=min(3,int(4*charge)),scores=sorted(rows))
def context(label,target):
    return T.ObservationContext(label,(("authority",0.0),("charge",target)),(("authority",1.0),("charge",1.0)))
def update(mem,choice,result,x,label):
    s=state(mem["state"])
    odds=mem["odds"].copy();g=str(choice["group"])
    if result!="NO_DATA":
        odds[g]=str(F(odds[g])*(3 if result=="BOTH_PRESERVED" else F(1,3)))
    ys=[int(e["memory_after"]>e["memory_before"]) for e in x["journal"]]
    need(len(ys)==27 and sum(ys)==x["counts"]["acquired"],"acquisition")
    ctx=context(label+"-initial",sum(ys[:14])/14)
    check=context(label+"-check",sum(ys[14:])/13)
    final,cycles,r=N.run_bounded_self_organization(label,s,ctx,(ctx,),check,T.SelfOrganizationPolicy(),1)
    c=cycles[0]
    need(len(cycles)==1 and r.receipt_digest==N.bounded_supervisor_receipt_digest(r) and
        c.receipt_digest==T.cycle_receipt_digest(c) and r.cycle_receipt_digests==(c.receipt_digest,)
        and c.source_state_digest==s.digest and c.final_state_digest==final.digest==r.final_state_digest
        and not any((r.unbounded_execution_allowed,r.host_state_write_performed,c.authority_widening_performed,c.host_state_write_performed))
        and final.values["authority"]==0 and (c.status==T.ADOPTED or final==s),"receipt")
    return dict(state=final.to_dict(),odds=odds,seen=mem["seen"]+[choice["order"]]),c.to_dict(),r.to_dict()


BASE="research/minimal_core/evidence/integration/central-core-native-r66-r17-r85f-native-feedback-r2-49524223583-1"
TRAIN=16
TEST=range(TRAIN,24)
def calibrate():
    d=ROOT/BASE
    final=json.loads(pin(BASE+"-final-audit/receipt.json","bee6d7dca5614898ab58bc1c68e009ca5391debe"))
    receipt=json.loads(pin(BASE+"/receipt.json","50231698d07fedf000eb0fc67e1e9152fd0247d5"))
    need(final["independent_runner_certified"] and final["bounded_decision"]=="BOUNDED_CRITERIA_MET" and
         final["tested_head"]==receipt["tested_head"]=="4094d35997c24a827b5760137dcf81bbde91217e","F qualification")
    def get(name):
        b=(d/name).read_bytes()
        need(sha(b)==receipt["files"][name],"input "+name)
        return json.loads(b)
    fits={};caps=[];prices=[]
    for role in ROLES:
        trace=get(role+".chain.json");head=get(role+".json")
        need([sha(raw(x)) for x in trace]==head["hashes"] and len(trace)==144,"F chain")
        work=[x["work"] for x in trace]
        n=TRAIN*6
        observed=[];y={};fits[role]={}
        for arm in ("original","candidate"):
            records=[get(f"{role}-{i}-{arm}.json")["cycles"] for i in range(6)]
            observed.extend(v["phases"]["observe"]["cpu_ns"] for rows in records for v in rows[:n])
            target=[statistics.median([r[j]["phases"]["policy"]["cpu_ns"] for r in records]) for j in range(144)]
            y[arm]=target
            slope=sum(w*t for w,t in zip(work[:n],target[:n]))/sum(w*w for w in work[:n])
            base=statistics.mean(target[:n])
            def err(pred):
                return sum(abs(pred(w)-t) for w,t in zip(work[n:],target[n:]))/sum(target[n:])
            fits[role][arm]=dict(ns_per_work=slope,constant_ns=base,work_wape=err(lambda w:w*slope),
                                   constant_wape=err(lambda w:base))
        savings=sorted(sum(y["original"][j]-y["candidate"][j] for j in range(6*i,6*i+6)) for i in range(TRAIN))
        caps.append(max(0,int(savings[3]/4)))
        prices.append(max(100000,4*sorted(observed)[math.ceil(.95*len(observed))-1]))
        fits[role]["lower_quartile_saved_ns"]=savings[3]
    budget=min(caps);price=max(prices)
    return dict(fits=fits,budget_ns=budget,price_ns=price,limit=min(6,budget//price),
                test=list(TEST),source_run=49524223583)

def predict(odds):
    u=F(odds)
    return (1+3*u)/(4*(1+u))
def evidence(mem,g,obs):
    need(obs in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observation")
    if obs!="NO_DATA":
        mem["odds"][str(g)]=str(F(mem["odds"][str(g)])*(3 if obs=="BOTH_PRESERVED" else F(1,3)))

def explore(m,C,orders,probe,limit):
    # Each edge starts at the centre. No first-edge labels or inner results supplied.
    mem=initial();records=[]
    if not limit:return mem,records
    pts=sorted(C);centre=pts[13]
    reserved={tuple(v[:2]) for _,v,_ in orders}
    pool=[(m.group(centre,t),j,t) for j,t in enumerate(pts) if m.group(centre,t) in (1,2,4)]
    need(len(pool)==6 and all((centre,t) not in reserved for _,_,t in pool),"separation")
    while pool and len(records)<limit:
        def rank(row):
            g,j,_=row
            return (-round(entropy(float(predict(mem["odds"][str(g)])))-entropy(.25),12),j)
        picked=min(pool,key=rank);pool.remove(picked)
        g,j,t=picked
        y=probe(centre,t)[0]
        evidence(mem,g,y)
        records.append([g,j,y])
    return mem,records

def evaluate(rows):
    trials=[];loss=F(0);n=early=missing=0
    for i in TEST:
        group=rows[(i-TRAIN)*6:(i-TRAIN+1)*6]
        need(len(group)==6 and len({z["choice"]["order"] for z in group})==6,"outcome coverage")
        odds=group[0]["seed"]["odds"]
        for z in group:
            y=z["observation"];g=z["choice"]["group"]
            if y=="NO_DATA":missing+=1;continue
            p=predict(odds[str(g)]);hit=int(y=="BOTH_PRESERVED")
            loss+=(p-hit)**2;n+=1
            if z["step"]<3:early+=hit
        trials.append([z["choice"]["order"] for z in group])
    need(n>0,"no target data")
    return dict(brier=str(loss/n),scored=n,missing=missing,early_hits=early,orders=trials,
        work=sum(z["work"] for z in rows),reused=sum(z["counts"]["reused"] for z in rows),
        probe_count=sum(z["counts"]["probes"] for z in rows),extra=sum(len(z["extra"]) for z in rows))
def worker(arm,folder):
    need(arm in ARMS,"arm")
    if arm!="original":H.SOURCES["R84"]=("research/minimal_core/integration/r85d_candidate.py","422102830ddded920d45dd13baca79b0af1c28e3",H.SOURCES["R84"][2])
    spec0=read(folder/"allocation.json")
    limit=spec0["limit"] if arm=="explore" else 0
    extra_cpu=[]
    name="R84";load=H.load
    start=now();m=load(name);p=load("classifier");j=p.reader();a=j.parent_reader()
    p75,M,m75=report("R75");_,A,_=report("R75I");_,B,_=report("R76");_,I,_=report("R76I")
    q,Z,qrec=report(name);_,V,_=report(name+"I")
    need(A["case_hashes"]==[x["sha256"] for x in M["case_index"]],"R75 independent scope")
    need(I["sandbox_result_sha256"]==H.REPORTS["R76"][2] and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"R76 independent scope")
    need(V["sandbox_result_sha256"]==H.REPORTS[name][2] and V["exact_journal_events"]==373248 and V["exact_full_journal_hashes"]==13824,"runtime independent scope")
    need(all(V[k]==Z[k] for k in ("counts","action_counts","planning_work_proxy_counts","hypothetical_augmented_costs")),"independent aggregate match")
    need(all(len(t)==24 for t in (M["case_index"],A["support_certificates"],B["scenarios"],I["case_hashes"],Z["case_index"],V["scenario_proofs"])),"scenario count")
    modes=tuple(m.MODES);names=tuple((mode,A0,lam) for mode in modes for A0 in RATIOS for lam in LAMS)
    need(len(names)==48 and list(modes)==Z["modes"] and list(RATIOS)==Z["ratios"] and list(map(str,LAMS))==Z["lambdas"],"runtime domain")
    keys=[mode+":"+str(A0)+":"+str(lam) for mode,A0,lam in names]

    prep=H.elapsed(start)
    chain="0"*64;stats=Counter();dur=[];lines=[]
    for i in TEST:
        prep0=now()
        im=M["case_index"][i];iz=Z["case_index"][i];iv=V["scenario_proofs"][i]
        row=read_case(p75,m75,"r75",i,im["sha256"])
        old=read_case(q,qrec,name.lower(),i,iz["sha256"])
        c=A["support_certificates"][i];b=B["scenarios"][i]
        sid=row["scenario_id"]
        need(im["index"]==iz["index"]==iv["index"]==i and len({sid,im["scenario_id"],iz["scenario_id"],iv["scenario_id"],c["scenario_id"],b["scenario_id"],old["scenario_id"]})==1,"scenario binding")
        need(iz["sha256"]==iv["case_sha256"] and [j.h(o) for o in old["orders"]]==iv["order_hashes"] and j.h(b["transitions"])==I["case_hashes"][i],"independent case bytes")
        C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(z["source"]),j.k(z["target"])):z for z in b["transitions"]}
        need(len(C)==27 and S.keys()==C.keys() and len(R)==len(b["transitions"])==702 and set(R)=={(s,t) for s in C for t in C if s!=t},"context relation")
        def probe(s,t):return p.classify(R[s,t],*C[t])
        def acquire(t,s):
            v,x,o=C[t]
            if s is None:
                need(F(S[t]["parent_value"])==v and F(S[t]["minimum_exposure"])==x and max(j.k(S[t]["candidate_risk"]))==v,"fallback certificate")
            else:need(probe(s,t)[0]=="BOTH_PRESERVED","reuse certificate")
            return o
        need(len(old["orders"])==12,"order count")
        orders=[]
        for oi,(ax,rev) in enumerate(SPECS):
            ref=old["orders"][oi]
            need(ref["axes"]==list(ax) and ref["reverse"]==rev and set(ref["runs"])==set(keys),"order domain")
            orders.append((oi,sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev),ref["runs"]))

        H.add(prep,H.elapsed(prep0))
        # Six distinct directed first edges from the twelve canonical orders.
        edges=[];used=set()
        for oi,order,_ in orders:
            edge=tuple(order[:2])
            if edge not in used:edges.append((oi,m.group(*edge)));used.add(edge)
        need(len(edges)==6 and {g for _,g in edges}=={1,2,4},"grid")
        tic=time.process_time_ns()
        mem,extra=explore(m,C,orders,probe,limit)
        seed=json.loads(raw(mem))
        if limit:
            put(folder/f"exploration-{i}.json",dict(seed=seed,extra=extra))
            need(read(folder/f"exploration-{i}.json")==dict(seed=seed,extra=extra),"extra memory")
        extra_cpu.append(time.process_time_ns()-tic)
        for step in range(6):
            phases={}
            tick=now()
            t=now()
            if step:
                saved=read(prev)
                need(sha(raw(saved))==chain,"reload")
                mem=saved["after"]
            choice=plan(mem,edges)
            oi=choice["order"];_,order,refs=orders[oi];lam=LAMS[choice["lambda_index"]]
            mode="INTERVAL_COST_STOP";A0=8
            phases["restore_plan"]=H.elapsed(t)
            t=now()
            result=probe(*order[:2])[0]
            need(result in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"probe")
            phases["observe"]=H.elapsed(t)
            t=now();x=m.run(order,A0,mode,lam,probe,acquire);phases["policy"]=H.elapsed(t)
            t=now();journal=j.h(x)
            need(journal==refs[mode+":8:"+str(lam)]["full_journal_sha256"] and
                all(e["execution_permission"] is False for e in x["journal"]),"journal")
            phases["verify"]=H.elapsed(t)
            label="s%02d-c%d"%(i,step)
            t=now();after,c,r=update(mem,choice,result,x,label);phases["structure"]=H.elapsed(t)
            t=now()
            rec=dict(extra=extra if step==0 else [],seed=seed if step==0 else None,parent=chain,scenario=i,step=step,edges=edges,choice=choice,observation=result,after=after,
                     receipt=c,supervisor=r,journal=journal,counts=x["counts"],posterior=x["posterior"],work=x["planning_work_proxy"])
            prev=folder/(label+".json");put(prev,rec);chain=sha(raw(rec))
            phases["commit"]=H.elapsed(t)
            dur.append(dict(total=H.elapsed(tick),phases=phases))
            stats[c["status"]]+=1;stats["events"]+=len(x["journal"]);stats["probes"]+=x["counts"]["probes"]
            stats["reused"]+=x["counts"]["reused"];stats["changed_charge"]+=int(choice["lambda_index"]!=2)
            stats["nontrivial_order"]+=int(oi!=min(k for k,_ in edges if k not in mem["seen"]))
            lines.append(chain)
    need(stats["events"]==1296 and stats["probes"],"feedback")
    put(folder/"head.json",dict(head=chain,hashes=lines,stats=dict(stats),cache=H.snapshot(m,name)))
    put(folder/"cost.json",dict(extra_cpu=extra_cpu,init_data=prep,cycles=dur,peak_rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss))

def restore(folder):
    head=read(folder/"head.json")
    chain="0"*64
    for i in TEST:
        mem=initial()
        for step in range(6):
            z=read(folder/("s%02d-c%d.json"%(i,step)))
            need(z["parent"]==chain and (z["scenario"],z["step"])==(i,step),"lineage")
            if step==0:
                need(len({j for _,j,_ in z["extra"]})==len(z["extra"]),"duplicate")
                for g,j,y in z["extra"]:evidence(mem,g,y)
                need(mem==z["seed"],"restore posterior")
            need(raw(plan(mem,z["edges"]))==raw(z["choice"]),"future plan")
            chain=sha(raw(z))
            need(chain==head["hashes"][6*(i-TRAIN)+step],"checkpoint")
            mem=z["after"]
            need(state(mem["state"]).digest==z["receipt"]["final_state_digest"],"recovered")
    need(chain==head["head"] and len(head["hashes"])==48,"end")
    put(folder/"restored.json",dict(head=chain,verified=48))

def launch(folder,op):
    def used():
        u=resource.getrusage(resource.RUSAGE_CHILDREN)
        return round(1e9*(u.ru_utime+u.ru_stime))
    t=used();w=time.perf_counter_ns()
    subprocess.run([sys.executable,"-I","-B",str(HERE),op,str(folder)],check=True,timeout=150)
    return dict(cpu_ns=used()-t,wall_ns=time.perf_counter_ns()-w)
def summary(data,cfg):
    rows=data["trials"]
    need(len(rows)==6 and all(set(r)==set(ARMS) for r in rows),"triples")
    cpu={a:statistics.median(r[a]["cpu"] for r in rows) for a in ARMS}
    ratio=statistics.median(r["explore"]["cpu"]/r["original"]["cpu"] for r in rows)
    over=sum(v>cfg["budget_ns"] for r in rows for v in r["explore"]["extra_cpu"])
    wins=sum(r["explore"]["cpu"]<r["original"]["cpu"] for r in rows)
    return dict(median_cpu_ns=cpu,median_ratio=ratio,over=over,wins=wins,
                measured_extra_median_ns=statistics.median(v for r in rows for v in r["explore"]["extra_cpu"]),
                net_saving_ok=ratio<1 and wins>=5 and over==0)
def suite(role,out):
    import tempfile,itertools
    cfg=calibrate()
    put(out/(role+".calibration.json"),cfg)
    records={};trials=[]
    schedules=list(itertools.permutations(ARMS))
    for block,order in enumerate(schedules if role=="sandbox" else schedules[::-1]):
        row={}
        for arm in order:
            with tempfile.TemporaryDirectory() as tmp:
                f=Path(tmp);put(f/"allocation.json",cfg)
                live=launch(f,arm);cold=launch(f,"restore")
                h=read(f/"head.json");cost=read(f/"cost.json")
                need(h["head"]==read(f/"restored.json")["head"],"cold")
                trace=[read(p) for p in sorted(f.glob("s*-c*.json"))]
                need([sha(raw(z)) for z in trace]==h["hashes"] and len(trace)==48,"trace")
                result=dict(head=h,quality=evaluate(trace))
                if arm not in records:
                    records[arm]=result
                    put(out/f"{role}-{arm}.chain.json",trace)
                need(result==records[arm],"replicate")
                row[arm]=dict(live=live,cold=cold,cpu=live["cpu_ns"]+cold["cpu_ns"],
                    extra_cpu=cost["extra_cpu"],rss=cost["peak_rss_kib"],cycle_cpu=sum(y["total"]["cpu_ns"] for y in cost["cycles"]))
                put(out/f"{role}-{block}-{arm}.json",cost)
        trials.append(row)
        print(block,order,[row[a]["cpu"] for a in ARMS],flush=True)
    need(records["candidate"]==records["original"],"R85F reference")
    put(out/(role+".json"),records)
    metrics=dict(trials=trials);metrics["summary"]=summary(metrics,cfg)
    print(json.dumps(metrics["summary"]),flush=True)
    put(out/(role+".metrics.json"),metrics)

def audit(out):
    cfg=calibrate();measured={}
    old=read(ROOT/BASE/"sandbox.chain.json")[96:]
    for role in ROLES:
        need(cfg==read(out/(role+".calibration.json")),"calibration")
        records=read(out/(role+".json"))
        metrics=read(out/(role+".metrics.json"));measured[role]=summary(metrics,cfg)
        need(measured[role]==metrics["summary"],"summary")
        for arm in ARMS:
            trace=read(out/f"{role}-{arm}.chain.json")
            need([sha(raw(z)) for z in trace]==records[arm]["head"]["hashes"] and
                 evaluate(trace)==records[arm]["quality"],"quality")
            for i,r in enumerate(metrics["trials"]):
                data=read(out/f"{role}-{i}-{arm}.json")
                v=r[arm]
                need(len(data["extra_cpu"])==8 and v["extra_cpu"]==data["extra_cpu"] and
                     v["cpu"]==v["live"]["cpu_ns"]+v["cold"]["cpu_ns"],"resource")
            if arm!="explore":
                for x,y in zip(trace,old,strict=True):
                    need(all(x[k]==y[k] for k in y if k!="parent"),"R85F retained semantics")
            else:
                need(records[arm]["quality"]["extra"]==8*cfg["limit"],"allocation")
            labels={(x["scenario"],x["choice"]["order"]):x["observation"] for x in trace}
            need(labels=={(x["scenario"],x["choice"]["order"]):x["observation"] for x in old},"matched targets")
    need(read(out/"sandbox.json")==read(out/"independent.json"),"independent")
    before=records["candidate"]["quality"];after=records["explore"]["quality"]
    changed=sum(x!=y for x,y in zip(before["orders"],after["orders"],strict=True))
    quality=F(after["brier"])<F(before["brier"]) and after["early_hits"]>=before["early_hits"]
    ok=quality and all(x["net_saving_ok"] for x in measured.values())
    put(out/"qualification.json",dict(decision="BOUNDED_REINVESTMENT_SUPPORTED" if ok else "NO_CHANGE",
        quality_gate=quality,changed_scenarios=changed,baseline=before,explore=after,measured=measured,
        calibration=cfg,external_data=False,authority=False,adoption=False,whole_native=False))

if __name__=="__main__":
    op,path=sys.argv[1:];dest=Path(path)
    if op in ARMS:worker(op,dest)
    elif op in ROLES:suite(op,dest)
    elif op=="restore":restore(dest)
    elif op=="audit":audit(dest)
    else:raise ValueError("operation")
