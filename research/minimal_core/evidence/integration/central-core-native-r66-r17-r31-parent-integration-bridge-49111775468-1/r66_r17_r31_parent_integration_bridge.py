"""R66 R17 R31 R1: parent integration bridge preflight on exact inputs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Not a full-cycle trial, current permission, or performance certificate.
"""
import ast, copy, hashlib, importlib.util, json, os, sys, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
PARENT="e2fb1b32482c4082dbe750aa0425f0b9ad6fc049"
PTREE="9ed73673c2f0408623ee613f3b37aa5a8d726093"
TESTED="89d204ac928a54d5beb2d6a41c6df4a8f2af5ff4"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r30-exact-image-group-demand-r2-independent-49108803464-1"
ZIP="836b72fe876e9f9513d99801dc46fa48f3b21298e11310f215299e212d2ae19d"
RECEIPT="92b8598cfcfd1d8c6e9ee7af94689c1d9fe20603"
RESULT="190df07ea030f6adb2fa91013146ab7b7ae81920"
R30="r66_r17_r30_exact_image_group_demand_r2.py"
R30_BLOB="31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
IND="r66_r17_r30_exact_image_group_demand_r2_independent.py"
IND_BLOB="9899830d8ed5bb9a9ac0e5ea0926cbf27217a752"
R20="r66_r17_r20_native_child_restoration.py"
R20_BLOB="6d07389624382a15d30c61fa60e4e69708ed094d"
OBS="r66_r17_r6_wrapper_cost_observer.py"
OBS_BLOB="c02bc6922d7f239222a530db69f79b89da12a563"
R9="r66_r9_selected_overlap_native.py"
R9_BLOB="4fdd3f143792d888e8890eb8bfdddd77e3a97079"
R10="r66_r10_exact_memory_restoration.py"
R10_BLOB="70f8937d069d157c716ca61b987e2ba46099f273"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
SELECTOR="r66_r17_r4_child_selection.py"
SELECTOR_BLOB="f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f"
MIB=1024*1024
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
 current_main_certified=False,native_whole_cycle_executed=False,performance_certified=False,
 current_reads_skipped=False,qualification_results_cached=False,active_now=False,
 future_only=True,adoption=False,independent_runner_certified=False)
def need(ok,reason):
    if not ok:raise ValueError("R31:"+reason)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def fixed(name,pin):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    return p
def load(name,pin,alias):
    p=fixed(name,pin);s=importlib.util.spec_from_file_location(alias,p)
    m=importlib.util.module_from_spec(s);sys.modules[alias]=m;s.loader.exec_module(m);return m
def candidate():return load(R30,R30_BLOB,"r31_candidate")
def audit(repo,archive,out):
    c=candidate();p=c.prior();ind=load(IND,IND_BLOB,"r31_prior_independent")
    need(p.rev(repo,PARENT+"^{tree}")==PTREE and p.rev(repo,PARENT+"^")==TESTED,"parent")
    need(sha(archive.read_bytes())==ZIP,"zip_digest")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==921 and z.testzip() is None,"zip_domain")
        rb=z.read("receipt.json");rr=json.loads(rb);ib=z.read("independent-result.json");ii=json.loads(ib)
        need(blob(rb)==RECEIPT and blob(ib)==RESULT and rr["status"]==ii["status"]=="R30_R2_INDEPENDENT_DIAGNOSTIC_PASS"
             and rr["result"]==ii and rr["tested_head"]==TESTED and rr["observed_main"]==MAIN
             and rr["fixed_execution_root"]==ROOT and rr["fixed_execution_tree"]==TREE
             and rr["independent_runner_certified"] is True and ii["independent_runner_certified"] is True
             and ii["whole_cycle_performance"]=="NO_DATA" and ii["adoption"] is False
             and set(rr["files"])==set(names)-{"receipt.json"} and all(v=="success" for v in rr["steps"].values()),"receipt")
        files={}
        for row in p.git(repo,"ls-tree","-r","-z",PARENT,"--",E).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(kind=="blob" and n.startswith(E+"/"),"git_domain")
            n=n[len(E)+1:];need(n in names and n not in files,"git_names")
            raw=z.read(n);need(blob(raw)==oid and p.git(repo,"cat-file","blob",oid)==raw
                    and (n=="receipt.json" or sha(raw)==rr["files"][n]),"exact:"+n)
            files[n]=(mode,raw)
        need(set(files)==set(names) and sum(any(x.startswith(".") for x in n.split("/")) for n in names)==72,"full_domain")
        t=p.tree_id(files);need(t==p.rev(repo,PARENT+":"+E),"subtree")
        identity=ii["identity"]
        need(identity["runner"]==rr["runner"]=="GitHub Actions 1000449470"
             and identity["boot"]=="ef9601bd-8db7-4d43-afc4-bd2d27d8a0a1"
             and identity["runner"]!=identity["old_runner"] and identity["boot"]!=identity["old_boot"],"prior_independence")
        raw=json.loads(z.read("result.json"));pairs=ind.summarize(z.read,names,raw,identity["boot"])
        need(pairs==ii["pairs"],"rederived_prior_pairs")
    p.put(out/"r30-independent-audit.json",dict(status="PASS",members=921,hidden=72,tree=t,zip_sha256=ZIP,
          all_git_zip_bytes_equal=True,prior_diagnostic_independent=True,
          gains={k:v["gain"] for k,v in pairs.items()},**FLAGS))
def source_contract(root,out):
    c=candidate();p=c.prior();r28=p.r28_at()
    pins={R20:R20_BLOB,OBS:OBS_BLOB,R9:R9_BLOB,R10:R10_BLOB,SELECTOR:SELECTOR_BLOB,R30:R30_BLOB}
    src={n:fixed(n,b).read_text() for n,b in pins.items()}
    need(p.rev(root,"HEAD")==ROOT and p.rev(root,"HEAD^{tree}")==TREE and blob((root/CODEC).read_bytes())==CODEC_BLOB,"fixed")
    def statements(name,fn):
        t=ast.parse(src[name]);f=next(x for x in t.body if isinstance(x,ast.FunctionDef) and x.name==fn)
        return {ast.unparse(x) for x in ast.walk(f)}
    s=statements(R20,"worker");t=statements(R9,"seal_worker");u=statements(R10,"worker")
    need("shared_cap = m.SHARED_CAP - p.PARSE_CAP - config['cap_bytes']" in s
         and "shared_entries = m.SHARED_ENTRIES - entries - config['max_entries']" in s
         and "module.CAP, module.ENTRIES = (shared_cap, shared_entries)" in s
         and "result = original_selftest(r6)" in s and "observer.install()" in s
         and "r6 = load(root / D / R6, R6_BLOB, 'r66r9_live_canonical_R6')" in t
         and "tests = r8.selftest(r6)" in t and "m = memory_at(root)" in u
         and "memo = RestoreMemo(m)" in u,"worker_seams")
    a=statements(R20,"audit_trial")
    need(any("result['shared_bytes'] == m.SHARED_CAP" in x for x in a)
         and any("simultaneous_parent_child_bound" in x for x in a),"existing_budget_audit")
    spec=src[R20]
    need('else "r66_r17_r20_native_cost_observer.py")' in spec
         and '"r66_r17_r14_native_cost_observer.py" if trial == "control"' in spec,"distinct_R20_arms")
    p.put(out/"source-contract.json",dict(status="PASS",source_pins=pins,
         captured_actual_R6_seam="R9 r8.selftest(r6) before R9 Shared creation",
         memory_attach_seam="R10 memory_at(root) before RestoreMemo(m)",
         original_shared_observer_must_remain_installed=True,
         next_matched_arm_observer_required=True,
         existing_R20_budget_audit_requires_explicit_tightened_extension=True,
         bare_codec_must_remain_original=True,whole_cycle_entry_adapter_installed=False,**FLAGS))
def partition(child):
    b=child["cap_bytes"];n=child["max_entries"]
    need((b,n)==(0,0) or b in (4*MIB,8*MIB) and n in (8,16,32),"child_configuration")
    d=dict(restore_bytes=8*MIB,restore_entries=16,parse_bytes=8*MIB,parse_entries=16,
           child_bytes=b,child_entries=n,group_bytes=8*MIB,group_entries=64,
           shared_bytes=40*MIB-b,shared_entries=416-n)
    need(sum(v for k,v in d.items() if k.endswith("_bytes"))==64*MIB
         and sum(v for k,v in d.items() if k.endswith("_entries"))==512,"joint_reservation")
    return d
def preflight(root,out):
    c=candidate();p=c.prior();r28=p.r28_at()
    need(p.rev(root,"HEAD")==ROOT and p.rev(root,"HEAD^{tree}")==TREE,"root")
    obs=load(OBS,OBS_BLOB,"r31_actual_wrapper_observer")
    r10=load(R10,R10_BLOB,"r31_actual_r10")
    selector=load(SELECTOR,SELECTOR_BLOB,"r31_child_selector")
    sys.path.insert(0,str(root));sys.path.insert(0,str(root/D))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    need(blob(Path(p35.__file__).read_bytes())==r28.FIXTURES[D+"probe_certified_native_segment_store_v9_r21_r35.py"],"p35")
    p35.setup(root)
    memory=r10.memory_at(root);mi=memory.mi
    import terminal_read as terminal
    bare=terminal.codec
    need(bare is not mi and blob(Path(bare.__file__).read_bytes())==CODEC_BLOB and blob(Path(mi.__file__).read_bytes())==CODEC_BLOB,"alias_scope")
    original=mi.unpack;original_bare=bare.unpack
    directory=root/"research/minimal_core/memoryos/data/r23"
    b=(directory/"memory-image.json").read_bytes();iv=(directory/"root-inventory.json").read_bytes()
    need(sha(b)=="9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96"
         and sha(iv)=="f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526","fixture")
    image=json.loads(b);inv=json.loads(iv);keys=sorted(inv);need(len(keys)==25,"fixture_roots")
    expected={k:original(image,k,inv[k]["sha256"]) for k in keys}
    configs=dict(no_change=dict(cap_bytes=0,max_entries=0,audit_every=16),**selector.CONFIGS)
    need(len(configs)==7,"finite_config_domain")
    records={}
    def outcome(fn,*args):
        try:return ("ok",fn(*args))
        except (ValueError,KeyError,TypeError,IndexError) as e:return (type(e).__name__,str(e))
    for label,config in sorted(configs.items()):
        reserve=partition(config)
        r8,r6,r9=obs._test_modules(root)
        r8.CAP=reserve["shared_bytes"];r8.ENTRIES=reserve["shared_entries"]
        observer=obs.SharedCostObserver(r8,r6).install()
        dumps=json.dumps;loads=json.loads
        memo=None;group=None
        try:
            r8.json=r9.JsonView(dumps);memo=r8.Shared(r6,128)
            dispatch=obs._dispatch(observer,r9,{str(root/CODEC):CODEC})
            json.dumps=dispatch
            group=c.GroupMemo(mi,r6,"candidate",root);mi.unpack=group
            need(group.r6 is r6 and bare.unpack is original_bare,"actual_module_and_bare_scope")
            for k in keys:
                need(group(image,k,inv[k]["sha256"])==expected[k],"first_restore")
            for k in reversed(keys):
                need(group(copy.deepcopy(image),k,inv[k]["sha256"])==expected[k],"reused_restore")
            hits=group.stats["root_hits"];need(hits==25,"root_hits")
            # Exact bytes are compared; an unrelated object change also denies reuse.
            changed=copy.deepcopy(image);changed["r31_unrelated"]="mutation"
            k=keys[0];pin=inv[k]["sha256"]
            need(group(changed,k,pin)==expected[k] and group.stats["root_hits"]==hits,"unrelated_no_hit")
            bad=copy.deepcopy(image);bad["roots"][k]["sha256"]="0"*64
            for v,kk,hh in ((bad,k,pin),(image,k,"0"*64),(image,"missing",pin)):
                aa=outcome(original,v,kk,hh);bb=outcome(group,v,kk,hh)
                need(aa==bb and aa[0]!="ok" and group.stats["root_hits"]==hits,"refusal")
            need(group(image,k,pin)==expected[k] and group.stats["root_hits"]==hits+1,"post_fault_hit")
            gr=group.report();rep=observer.report()
            obs.validate_report(rep,observer.pid)
            need(rep["guard_checks_passed"] is True and rep["obstructions"]==[]
                 and rep["metrics"]["fast_key_outside_shared"]["calls"]>0
                 and rep["shared_cap_bytes"]==reserve["shared_bytes"] and rep["shared_entry_limit"]==reserve["shared_entries"]
                 and gr["stats"]["peak_bytes"]<=reserve["group_bytes"] and gr["stats"]["peak_entries"]<=reserve["group_entries"]
                 and rep["original_shared_stats"]["peak_accounted_cache_bytes"]<=reserve["shared_bytes"],"joint_live_observation")
            records[label]=dict(reservation=reserve,root_requests=55,observed_group=gr,
                 original_shared_observer=rep,unchanged_bare_codec=True)
        finally:
            mi.unpack=original;json.dumps=dumps
            if group is not None:group.groups.clear()
            if memo is not None:memo.cache.clear()
            end=observer.close();obs.validate_report(end,observer.pid)
            need(end["guard_checks_passed"] is True and end["obstructions"]==[] and json.loads is loads
                 and mi.unpack is original and bare.unpack is original_bare,"restored_identities")
    p.put(out,dict(status="R31_BRIDGE_PREFLIGHT_PASS",configs=records,exact_R23_roots=25,
         actual_R9_dispatch_and_R6_observer=True,actual_R10_memory_module=True,qualified_codec_only=True,
         original_oracle_not_executed=True,whole_cycle_entry_adapter_installed=False,**FLAGS))
def finish(out):
    c=candidate();p=c.prior()
    a=p.read(out/"r30-independent-audit.json");b=p.read(out/"source-contract.json")
    need(a["status"]==b["status"]=="PASS","audits")
    reports={m:p.read(out/("preflight-"+m+".json")) for m in ("normal","optimized")}
    need(set(reports["normal"]["configs"])==set(reports["optimized"]["configs"]),"mode_domain")
    for m,r in reports.items():
        need(r["status"]=="R31_BRIDGE_PREFLIGHT_PASS" and len(r["configs"])==7,"mode")
        for k,x in r["configs"].items():
            y=reports["normal"]["configs"][k]
            need(x["reservation"]==y["reservation"] and x["observed_group"]["stats"]["root_hits"]==26
                 and x["original_shared_observer"]["guard_checks_passed"] is True,"mode_reuse")
    p.put(out/"result.json",dict(status="R31_PARENT_BRIDGE_PREFLIGHT_COMPLETE",
          configurations_per_mode=7,exact_fixture_roots=25,
          prior_independent_result_retained=True,matched_arm_full_cycle_preparation_required=True,
          full_cycle_obstruction=["R20 observer arms differ","R20 original budget audit requires explicit tightened extension"],
          whole_cycle_performance="NO_DATA",**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="stage":candidate().prior().r28_at().stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="source":source_contract(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="preflight":preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
