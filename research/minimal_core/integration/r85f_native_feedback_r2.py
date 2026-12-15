"""R85F bounded Native self-organization and resource observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. Research only.
"""
from pathlib import Path
import sys, os, time, hashlib, json, importlib.util, math, subprocess, resource, statistics
from fractions import Fraction as F
from collections import Counter
HERE=Path(__file__).resolve()
ROOT=HERE.parents[3]
def need(ok,msg):
    if not ok:raise ValueError("R85F "+msg)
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
ARMS=("original","candidate")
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

def worker(arm,folder):
    need(arm in ARMS,"arm")
    if arm=="candidate":H.SOURCES["R84"]=("research/minimal_core/integration/r85d_candidate.py","422102830ddded920d45dd13baca79b0af1c28e3",H.SOURCES["R84"][2])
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
    for i in range(24):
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
        mem=initial()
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
            rec=dict(parent=chain,scenario=i,step=step,edges=edges,choice=choice,observation=result,after=after,
                     receipt=c,supervisor=r,journal=journal,counts=x["counts"],posterior=x["posterior"],work=x["planning_work_proxy"])
            prev=folder/(label+".json");put(prev,rec);chain=sha(raw(rec))
            phases["commit"]=H.elapsed(t)
            dur.append(dict(total=H.elapsed(tick),phases=phases))
            stats[c["status"]]+=1;stats["events"]+=len(x["journal"]);stats["probes"]+=x["counts"]["probes"]
            stats["reused"]+=x["counts"]["reused"];stats["changed_charge"]+=int(choice["lambda_index"]!=2)
            stats["nontrivial_order"]+=int(oi!=min(k for k,_ in edges if k not in mem["seen"]))
            lines.append(chain)
    need(stats["events"]==3888 and stats["changed_charge"] and stats[T.ADOPTED] and stats["probes"],"feedback")
    put(folder/"head.json",dict(head=chain,hashes=lines,stats=dict(stats),cache=H.snapshot(m,name)))
    put(folder/"cost.json",dict(init_data=prep,cycles=dur,peak_rss_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss))

def restore(folder):
    head=read(folder/"head.json")
    chain="0"*64
    for i in range(24):
        mem=initial()
        for step in range(6):
            z=read(folder/("s%02d-c%d.json"%(i,step)))
            need(z["parent"]==chain and (z["scenario"],z["step"])==(i,step),"lineage")
            need(raw(plan(mem,z["edges"]))==raw(z["choice"]),"future plan")
            chain=sha(raw(z))
            need(chain==head["hashes"][6*i+step],"checkpoint")
            mem=z["after"]
            need(state(mem["state"]).digest==z["receipt"]["final_state_digest"],"recovered")
    need(chain==head["head"] and len(head["hashes"])==144,"end")
    put(folder/"restored.json",dict(head=chain,verified=144))

def launch(folder,op):
    def used():
        u=resource.getrusage(resource.RUSAGE_CHILDREN)
        return round(1e9*(u.ru_utime+u.ru_stime))
    t=used();w=time.perf_counter_ns()
    subprocess.run([sys.executable,"-I","-B",str(HERE),op,str(folder)],check=True,timeout=150)
    return dict(cpu_ns=used()-t,wall_ns=time.perf_counter_ns()-w)
def summary(pairs):
    def ratios(k):return [p["candidate"][k]/p["original"][k] for p in pairs]
    gain={k:1-statistics.median(ratios(k)) for k in ("cpu_ns","wall_ns","cycle_cpu","policy_cpu")}
    rss={a:max(p[a]["peak_rss_kib"] for p in pairs) for a in ARMS}
    wins=sum(x<1 for x in ratios("cpu_ns"))
    met=gain["cpu_ns"]>=0.05 and wins>=5 and rss["candidate"]*10<=rss["original"]*11
    return dict(median_gain=gain,peak_rss_kib=rss,wins=wins,criterion_met=met)
def suite(role,out):
    import tempfile
    pairs=[];first=None
    for i in range(6):
        pair={}
        for arm in (ARMS if (i+int(role=="independent"))%2==0 else ARMS[::-1]):
            with tempfile.TemporaryDirectory() as d:
                f=Path(d);run=launch(f,arm);cold=launch(f,"restore")
                h=read(f/"head.json");metrics=read(f/"cost.json")
                need(h["head"]==read(f/"restored.json")["head"],"cold")
                if first is None:
                    first=h
                    put(out/(role+".json"),h)
                    put(out/(role+".chain.json"),[read(p) for p in sorted(f.glob("s*-c*.json"))])
                    # Three destructive tests only on a temporary worker copy of the first checkpoint.
                    file=f/"s00-c0.json";b=file.read_bytes()
                    for field in ("parent","choice","after"):
                        alt=json.loads(b);alt[field]=None;file.write_bytes(raw(alt))
                        try:restore(f)
                        except ValueError as e:need(str(e) in ("R85F lineage","R85F future plan","R85F checkpoint"),"fault type")
                        else:need(False,"tamper accepted")
                        finally:file.write_bytes(b)
                need(h==first,"exact trace/cache")
                put(out/f"{role}-{i}-{arm}.json",metrics)
                rows=metrics["cycles"];need(len(rows)==144,"length")
                phases={k:sum(y["phases"][k]["cpu_ns"] for y in rows) for k in rows[0]["phases"]}
                pair[arm]=dict(cpu_ns=run["cpu_ns"]+cold["cpu_ns"],wall_ns=run["wall_ns"]+cold["wall_ns"],
                    main_process=run,restoration=cold,peak_rss_kib=metrics["peak_rss_kib"],init_data=metrics["init_data"],
                    phase_cpu_ns=phases,cycle_cpu=sum(y["total"]["cpu_ns"] for y in rows),policy_cpu=phases["policy"])
        pairs.append(pair)
        print(i,summary(pairs),flush=True)
    put(out/(role+".metrics.json"),dict(pairs=pairs,summary=summary(pairs),fault_tests=3))

def audit(out):
    records={}
    for role in ROLES:
        h=read(out/(role+".json"));rows=read(out/(role+".chain.json"))
        need(len(rows)==144 and [sha(raw(z)) for z in rows]==h["hashes"],"trace")
        data=read(out/(role+".metrics.json"));pairs=data["pairs"]
        need(len(pairs)==6 and summary(pairs)==data["summary"] and data["fault_tests"]==3,"recheck")
        for i,pair in enumerate(pairs):
            for arm in ARMS:
                v=pair[arm];m=read(out/f"{role}-{i}-{arm}.json")
                need(v["cpu_ns"]==v["main_process"]["cpu_ns"]+v["restoration"]["cpu_ns"] and
                     v["cycle_cpu"]==sum(y["total"]["cpu_ns"] for y in m["cycles"]) and
                     v["peak_rss_kib"]==m["peak_rss_kib"] and v["policy_cpu"]==sum(y["phases"]["policy"]["cpu_ns"] for y in m["cycles"]),"measurement")
        records[role]=data["summary"]
    need(read(out/"sandbox.json")==read(out/"independent.json"),"independent chain")
    put(out/"qualification.json",dict(decision="BOUNDED_CRITERIA_MET" if all(v["criterion_met"] for v in records.values()) else "NO_CHANGE",
        summaries=records,stats=h["stats"],chain=h["head"],native_self_organization_executed=True,
        legacy_r65_whole_cycle_executed=False,external_observation=False,physical_cost_calibrated=False,
        authority=False,adoption=False))

if __name__=="__main__":
    op,path=sys.argv[1:];dest=Path(path)
    if op in ARMS:worker(op,dest)
    elif op in ROLES:suite(op,dest)
    elif op=="restore":restore(dest)
    elif op=="audit":audit(dest)
    else:raise ValueError("operation")
