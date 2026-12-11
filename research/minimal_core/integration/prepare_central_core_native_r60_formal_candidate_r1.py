"""R37-R60 Central Core Native formal preparation R1.
Read and audit frozen independent evidence, construct a source-review preview tree.
A preview is not a certified dependency closure, formal integration, or activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import concurrent.futures, hashlib, json, os, re, subprocess, sys, tempfile, urllib.request, zipfile
from pathlib import Path, PurePosixPath
FROZEN = "9abb0d67dcff72b5ca783f5d3597438236bd8a7f"
FROZEN_TREE = "64da7eb1412afcc000d267ec94f972c6d14f7c90"
HIST = "dae017a705a8edb3587db5dca916a91a24714855"
EVIDENCE = "research/minimal_core/evidence/integration/"
SOURCE = "research/minimal_core/integration/"
ROWS = [[37,"reassembly-v9-r21-whole-worker-r37-r4b-independent-48623487424-1","c7f2e437e02b8b6e51a041e1eb0a791f5ecff278",241],[38,"reassembly-v9-r21-native-clock-r38-independent-r2-48649941265-1","e80ac6f010a092a075f3b400a1fa8fa69f819fbf",240],[39,"reassembly-v9-r21-native-condition-r39-r2-independent-48663325288-1","ceb8b0034aacd4764a9a11a8e0c209d499500204",247],[40,"reassembly-v9-r21-native-resource-policy-r40-r4-independent-r2-48701904561-1","4208221e8206d9dbfb8a26415dac7fbb6bd53b38",270],[41,"reassembly-v9-r21-native-reservation-r41-independent-48703925414-1","898717fa53fbc66cd80f977088763ade09421e90",26],[42,"reassembly-v9-r21-native-reservation-witness-r42-independent-48716651769-1","d36620e8ac405a77e13d5b4780c32697c48be263",54],[43,"reassembly-v9-r21-native-reservation-checkpoint-r43-independent-48721774965-1","ae8094ffe5d1eb3792a63f074b35ebb3e1aea555",68],[44,"reassembly-v9-r21-cross-runner-checkpoint-r44-independent-48723184021-1","40b7c7ef9e6320ba0caa8a5f0e8548685bac3a40",7],[45,"reassembly-v9-r21-checkpoint-publication-r45-independent-48724543439-1","f80a5ee8f1481f4021cb5a08b140bb170f979fcc",6],[46,"reassembly-v9-r21-historical-current-context-r46-independent-48734690323-1","533d43f1a296da574bf50f97cc40bf910f0f2abe",282],[47,"reassembly-v9-r21-condition-gate-r47-r3-independent-48745949476-1","82035d2941a8c0667c44365b3595cfd0e2763130",19],[48,"central-core-native-r21-r48-r1-independent-48752395247-1","597840b89b3a8512ee63f0fb20c90137832f5887",25],[49,"central-core-native-r21-r49-r2-independent-48754650111-1","8a7bc33982d8a468812db31980ed5b04522a9ed8",38],[50,"central-core-native-r21-r50-r1-independent-48756358300-1","9f8f4de6cb55dd47906189e6e88a9e62ddb31bc6",10],[51,"central-core-native-r21-r51-r1-independent-48758026436-1","491a61ad8754b8ab28882eaae14429f46a4fa7c9",6],[52,"central-core-native-r21-r52-r1-independent-48760633007-1","006f84c6a8fbfd0372c6ed325207f3278d621398",310],[53,"central-core-native-r21-r53-r1-independent-48766436756-1","f212a07f7ab477fec24daeb76b7581237e1be885",297],[54,"central-core-native-r21-r54-r1-independent-48769445406-1","c3aabf704b43599716d8fedfa895baf139b25299",20],[55,"central-core-native-r21-r55-r1-independent-48771197096-1","34faf7fd2a8236b380cf44837bee3db8cc3d063b",10],[56,"central-core-native-r21-r56-r1-independent-48773257440-1","5ca69a986e814ff65974457991823e2652477943",7],[57,"central-core-native-r21-r57-r1-independent-48776555309-1","ebf8be6f75694c8d76eb73ad7cb98bc566006772",326],[58,"central-core-native-r21-r58-r2-independent-48781647828-1","ff90ad7428caef0aa8dfba579a778872bc8d203c",356],[59,"central-core-native-r21-r59-r1-independent-48785309017-1","ab0fd38979c4506b1af4768e180b89b3081e1cb6",384],[60,"central-core-native-r21-r60-r1-independent-48799901495-1","e05e39a7d2e8a240a4a4507f34909f0c4f401356",400]]
ZIP_HASH = "5f93447b996e2451fd8700f0152647099bae952ee7879a148c942e585a60fcfd"
POLICY = SOURCE + "r59_scoped_research_operation_policy.json"

def need(ok, reason):
    if not ok:
        raise ValueError(reason)

def sha(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()
def raw(j): return (json.dumps(j, sort_keys=True, indent=2, ensure_ascii=False, allow_nan=False) + "\n").encode()
def put(out, name, value):
    with (out/name).open("xb") as f:
        f.write(raw(value))
def git(repo, *args, env=None):
    return subprocess.check_output(["git", "-C", str(repo), *args], env=env)
def rev(repo, ref): return git(repo,"rev-parse",ref).decode().strip()
def ancestor(repo, a, b):
    git(repo,"merge-base","--is-ancestor",a,b)
def entries(repo, ref, path):
    ans = {}
    for item in git(repo,"ls-tree","-r","-z",ref,"--",path).split(b"\0"):
        if not item: continue
        meta,n = item.split(b"\t",1)
        mode,typ,oid = meta.decode().split()
        ans[n.decode()] = (mode,typ,oid)
    return ans
def safe(n):
    p = PurePosixPath(n)
    return not p.is_absolute() and ".." not in p.parts and p.as_posix()==n and n not in ("",".")
def api(path):
    url = os.environ["GITHUB_API_URL"]+"/repos/"+os.environ["GITHUB_REPOSITORY"]+path
    req=urllib.request.Request(url, headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-formal-preparation-R1"})
    with urllib.request.urlopen(req, timeout=30) as f: return json.load(f)
def check_run(row):
    n,name,head,count = row
    run_id = name.rsplit("-",2)[1]
    r = api("/actions/runs/"+run_id)
    need(str(r["id"])==run_id and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R%d_run_binding"%n)
    return n, {"run_id":run_id,"head":head,"workflow":r["path"].split("@",1)[0],"url":r["html_url"],"conclusion":r["conclusion"],"attempt":r["run_attempt"]}
def audit_stage(repo,row,runs):
    n,name,head,count=row
    d=EVIDENCE+name
    inv=entries(repo,FROZEN,d)
    rec=(repo/d/"receipt.json").read_bytes()
    r=json.loads(rec)
    need(blob(rec)==inv[d+"/receipt.json"][2],"R%d_receipt_blob"%n)
    need(r["tested_head"]==head and str(r["run_id"])==runs[n]["run_id"] and r["independent_runner_certified"] is True and r["status"].startswith("R%d_"%n) and r["status"].endswith("_PASS"),"R%d_receipt_scope"%n)
    ancestor(repo,head,FROZEN)
    files=r["files"]
    need(len(files)==count and all(safe(k) and re.fullmatch(r"[0-9a-f]{64}",v) for k,v in files.items()),"R%d_manifest"%n)
    need(set(inv)=={d+"/receipt.json"}|{d+"/"+k for k in files},"R%d_exact_domain"%n)
    for name,digest in files.items():
        rel=d+"/"+name
        p=repo/rel
        mode,typ,oid=inv[rel]
        need(typ=="blob" and mode in ("100644","100755") and p.is_file() and not p.is_symlink(),"R%d_regular_file:%s"%(n,name))
        b=p.read_bytes()
        need(sha(b)==digest and blob(b)==oid,"R%d_exact_bytes:%s"%(n,name))
    for flag in ("authority","execution_permission","production_activation"):
        if flag in r: need(r[flag] is False,"R%d_nonpromotion:%s"%(n,flag))
    print("R%d independent: %d saved files rehashed"%(n,count),flush=True)
    return {**runs[n],"stage":n,"status":r["status"],"runner":r["runner"],"receipt":d+"/receipt.json","receipt_git_blob":blob(rec),"receipt_sha256":sha(rec),"files":count,"authority":r.get("authority"),"execution_permission":r.get("execution_permission")}
def audit_r60(repo,archive):
    d=repo/EVIDENCE/ROWS[-1][1]
    r=json.loads((d/"receipt.json").read_bytes())
    need(sha(archive.read_bytes())==ZIP_HASH,"R60_archive_sha256")
    with zipfile.ZipFile(archive) as z:
        names=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==400 and set(names)==set(r["files"]) and z.testzip() is None,"R60_archive_domain")
        for n in names:
            b=z.read(n)
            need(sha(b)==r["files"][n] and b==(d/n).read_bytes(),"R60_archive_git_bytes:"+n)
        need(r["actual_read_operations"]==r["completed_receipts"]==r["worker_post_reobservations"]==2 and r["actual_protocol_refusals"]==16 and r["additional_fixture_refusals"]==20 and r["authority"] is False and r["execution_permission"] is False and r["global_exactly_once_proved"] is False,"R60_scope")
        for mode in ("normal","optimized"):
            s=r["mode_stats"][mode]
            cp=z.read("r57-service-"+mode+"/checkpoint.jsonl")
            n=s["result"]["bytes"]
            need(n==10834 and sha(cp[:n])==s["result"]["sha256"],"R60_operation_result:"+mode)
            x=json.loads(z.read("r53-"+mode+"/r60-execution-use.json"))
            need(x["reply"]["execution"]["sha256"]==s["execution_receipt_sha256"] and x["reply"]["execution"]["payload"]["result"]==s["result"],"R60_execution_receipt:"+mode)
            for log,k in (("r60-execution.jsonl","execution_journal_sha256"),("r60-requests.jsonl","request_log_sha256")):
                need(sha(z.read("r57-service-"+mode+"/"+log))==s[k],"R60_log:"+mode+":"+log)
    return {"artifact":16528479308,"sha256":ZIP_HASH,"members":400,"archive_exact_git_bytes":True,"checkpoint_results_rehashed":2,"authority":False,"execution_permission":False}
def source_review(repo,base,runs):
    sources=entries(repo,FROZEN,SOURCE)
    bystage={row[0]:entries(repo,row[2],SOURCE) for row in ROWS}
    main=entries(repo,base,SOURCE)
    pool={}
    adds=[]
    obstructions=[]
    workflow_bytes={}
    for stage,rr in runs.items():
        workflow_bytes[stage]=git(repo,"show",rr["head"]+":"+rr["workflow"])
    pattern=re.compile(r"r(3[7-9]|[45][0-9]|60)_[A-Za-z0-9_]+\.(?:py|json)$")
    for p, (mode,typ,oid) in sorted(sources.items()):
        m=pattern.fullmatch(p[len(SOURCE):])
        if not m: continue
        stage=int(m.group(1))
        b=(repo/p).read_bytes()
        need(typ=="blob" and mode in ("100644","100755") and not (repo/p).is_symlink() and blob(b)==oid,"source_blob:"+p)
        matches=bystage[stage].get(p)==(mode,typ,oid)
        refstages=[k for k,w in workflow_bytes.items() if p.encode() in w]
        if p.endswith(".py"):
            compile(b,p,"exec",dont_inherit=True,optimize=0)
            compile(b,p,"exec",dont_inherit=True,optimize=2)
        else: json.loads(b)
        row={"stage":stage,"mode":mode,"git_blob":oid,"sha256":sha(b),"exact_at_own_independent_head":matches,"workflow_literal_references":refstages,"role":"research_source_review_only","activation":False}
        if not matches:
            row["preview"]="EXCLUDED_UNBOUND"
            obstructions.append({"path":p,"reason":"not exact at own independent HEAD"})
        elif p in main:
            need(main[p]==(mode,typ,oid),"main_source_collision:"+p)
            row["preview"]="ALREADY_PRESENT"
        else:
            row["preview"]="PREVIEW_ADDITION"
            adds.append((p,mode,oid))
        pool[p]=row
    need(POLICY in pool and pool[POLICY]["git_blob"]=="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1","policy_pin")
    need(SOURCE+"r60_scoped_native_read_execution.py" in pool and pool[SOURCE+"r60_scoped_native_read_execution.py"]["git_blob"]=="b52baba9f8410145779ee03bc25785b993f44bb1","r60_source_pin")
    with tempfile.TemporaryDirectory() as d:
        env={**os.environ,"GIT_INDEX_FILE":str(Path(d)/"index")}
        git(repo,"read-tree",base,env=env)
        for p,m,o in adds: git(repo,"update-index","--add","--cacheinfo",m+","+o+","+p,env=env)
        tree=git(repo,"write-tree",env=env).decode().strip()
    diff=git(repo,"diff-tree","--no-commit-id","--name-status","-r","-z",base,tree).split(b"\0")
    need(not diff[-1],"preview_diff_format")
    need(len(diff[:-1])==2*len(adds) and set(zip(diff[0:-1:2],diff[1:-1:2]))=={(b"A",p.encode()) for p,_,_ in adds},"preview_not_append_only")
    return {"source_members":pool,"source_pool_count":len(pool),"preview_additions":len(adds),"preview_tree":tree,"excluded":obstructions,"preview_only":True,"dependency_closure_certified":False,"live_reexecution_certified":False,"failed_variant_role_review_required":True,"formal_candidate_ready":False,"production_activation":False}
def main():
    repo,base,archive,out=Path(sys.argv[1]),sys.argv[2],Path(sys.argv[3]),Path(sys.argv[4])
    need(rev(repo,"HEAD^")==FROZEN and rev(repo,FROZEN+"^{tree}")==FROZEN_TREE,"frozen_parent")
    ancestor(repo,HIST,base)
    retained={p:rev(repo,base+":"+p) for p in ("runtime","research",".github")}
    need(all(retained[p]==rev(repo,HIST+":"+p) for p in retained),"current_base_native_tree_changed")
    put(out,"base.json",{"base":base,"base_tree":rev(repo,base+"^{tree}"),"historical":HIST,"retained_subtrees":retained,"diff_from_historical":git(repo,"diff","--name-status",HIST,base).decode().splitlines()})
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as ex:
        runs=dict(ex.map(check_run,ROWS))
    stages=[audit_stage(repo,row,runs) for row in ROWS]
    put(out,"independent-stage-audit.json",stages)
    a=audit_r60(repo,archive)
    put(out,"r60-artifact-audit.json",a)
    s=source_review(repo,base,runs)
    put(out,"source-review-preview.json",s)
    live=api("/branches/main")["commit"]["sha"]
    result={"status":"R60_FORMAL_PREPARATION_R1_SOURCE_REVIEW_PASS","frozen_evidence":FROZEN,"base":base,"main_at_close":live,"base_stable_during_preparation":live==base,"independent_stages":len(stages),"evidence_files_rehashed":sum(x["files"] for x in stages),"r60_archive_members":a["members"],"source_review_pool":s["source_pool_count"],"preview_additions":s["preview_additions"],"preview_tree":s["preview_tree"],"unbound_sources":len(s["excluded"]),"source_dependency_closure_certified":False,"formal_candidate_ready":False,"governance_ready":False,"current_native_execution_eligibility":"HOLD","authority":False,"execution_permission":False,"production_activation":False}
    put(out,"result.json",result)
    print(raw(result).decode(),flush=True)
if __name__=="__main__": main()
