"""Reassembly v9 R1: actual upper-layer replays and fixed-main comparison.
No successful finite regression authorizes global integration.
"""
from pathlib import Path
from collections import Counter
from hashlib import sha256
import json,os,re,subprocess,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent))
import reassembly_frontier as f
need=f.need;read=f.read;write=f.write;h=f.h;blob=f.blob
SOURCE_PIN='634b333c79671c7706a0e50ce504127b56999830'
R16='c82690d1337d2fd840ec31af31fec77330d804e8'
R17='e913d8d82de17a504e02f2e3f2356c4ed9f67b80'
R16_E=f.CORE/'evidence/r16/r1-ci-47543198283-job-145745875697.json'
R17_E=f.CORE/'evidence/r17/r1-ci-47544086099-job-145748661821.json'

def verify():
    need(blob(Path(f.__file__))==SOURCE_PIN,'frontier_source_pin')
    need(blob(R16_E)==R16 and blob(R17_E)==R17,'upper_receipts')
    result=f.verify_retention()
    return result
def command(args,out,*,cwd=None):
    opts=['-O'] if sys.flags.optimize else []
    q=subprocess.run([sys.executable,'-I','-B',*opts,*map(str,args)],cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=900)
    Path(out).write_bytes(q.stdout)
    Path(str(out)+'.stderr').write_bytes(q.stderr)
    if q.returncode:
        sys.stdout.buffer.write(q.stdout);sys.stderr.buffer.write(q.stderr)
        raise ValueError('subprocess_failed:'+str(args[0])+':'+str(q.returncode))
    return q
def units(directory,out,logs):
    # Use the original unittest discovery. Preserve raw measured log,
    # compare the actual discovered result rows, not elapsed time.
    q=command(['-c','import sys,unittest;sys.path.insert(0,sys.argv[1]);unittest.main(module=None,argv=["unittest","discover","-v","-s",sys.argv[1]])',directory],out/'unit-stdout.txt',cwd=directory)
    combined=(q.stdout+q.stderr).decode()
    rows=[]
    pat=re.compile(r'(?:^|\s)(test_[a-zA-Z0-9_]+) \(([^)]+)\) \.\.\. (ok|FAIL|ERROR)$')
    for line in combined.splitlines():
        m=pat.search(line)
        if m:rows.append(dict(name=m[1],qualified=m[2],status=m[3]))
    need(rows and all(x['status']=='ok' for x in rows) and re.search(r'(?m)^OK$',combined),'unit_pass')
    logs.append(dict(suite=str(directory.relative_to(f.REPO)),stdout=q.stdout.decode(),stderr=q.stderr.decode()))
    # Keep deterministic unittest text with wall-clock line normalized.
    stable=re.sub(r'Ran (\d+) tests? in [0-9.]+s',r'Ran \1 tests in <measured>s',combined)
    (out/'unit-stdout.txt').unlink();(out/'unit-stdout.txt.stderr').unlink()
    (out/'compatibility.log').write_text(stable)
    write(out/'unit-cases.json',rows)
    return rows

def run(out):
    out.mkdir(parents=True,exist_ok=False);frontier=verify()
    write(out/'frontier.json',frontier)
    old16,old17=read(R16_E),read(R17_E);logs=[]
    for e in (old16,old17):need(e['status']=='SANDBOX_SUCCESS_SYNTHETIC_RUNTIME_ONLY' and all(e['checks'].values()),'historical_evidence_identity')
    d16=out/'r16';d16.mkdir()
    u=units(f.CORE/'r16',d16,logs)
    need(u==old16['unit_tests']['cases'] and len(u)==55,'R16_exact_units')
    scripts=[('historical_lifecycle.py','lifecycle.json',False),('run_generation_compat.py','generation-compat.jsonl',True),('run_native_compat.py','native-compat.jsonl',True),('run_typed_mission.py','typed-cases.jsonl',True)]
    for script,name,fixture in scripts:
        command([f.CORE/'r16'/script,'--repo',f.REPO,*(['--run-original-fixtures'] if fixture else [])],d16/name)
        need(h((d16/name).read_bytes())==old16['artifact']['member_sha256'][name],'R16_original_member:'+name)
    command([f.CORE/'r16/reconcile.py','--repo',f.REPO,'--evidence',d16],d16/'reconciliation-stdout.json')
    need(h((d16/'reconciliation.json').read_bytes())==old16['artifact']['member_sha256']['reconciliation.json'],'R16_reconciliation_bytes')
    need(read(d16/'reconciliation.json')==old16['reconciliation'],'R16_reconciliation_image')
    print('PASS R16 55 unit rows and 104 original fixture cases',flush=True)
    d17=out/'r17';d17.mkdir()
    # The original R9 suite remains a separate historical execution.
    u9=units(f.CORE/'r9',d17,logs)
    need(len(u9)==17,'R9_units')
    (d17/'compatibility.log').rename(d17/'historical-units.log')
    command([f.CORE/'r9/run_original_redeliberation.py','--repo',f.REPO,'--run-original-fixtures'],d17/'historical-r9.jsonl')
    command([f.CORE/'r17/run_partial_evidence.py','--repo',f.REPO],d17/'partial-cases.jsonl')
    command([f.CORE/'r17/reconcile.py','--repo',f.REPO,'--evidence',d17],d17/'reconciliation-stdout.json')
    for name in ('historical-r9.jsonl','partial-cases.jsonl','reconciliation.json'):
        need(h((d17/name).read_bytes())==old17['artifact']['member_sha256'][name],'R17_original_member:'+name)
    r17=read(d17/'reconciliation.json')
    need(r17==old17['reconciliation'] and r17['old_receipt_schema_equivalence']=='NO_DATA' and r17['retirement']=='HOLD','R17_reconciliation')
    print('PASS R17 17 historical units, 35 historical cases, 31 successor probes',flush=True)
    for version in ('historical','main'):
        command([f.HERE/'reassembly_frontier.py','native',version,out/(version+'-native.json')],out/(version+'-native.log'))
    old=read(out/'historical-native.json');current=read(out/'main-native.json')
    need(old['commit']==f.HIST and current['commit']==f.MAIN and old['tree']==f.HIST_TREE and current['tree']==f.MAIN_TREE,'native_distinct_identities')
    # Preserve differences, not just a pass count. Both runs must have
    # valid local verdicts; an exact comparison is a separate assertion.
    diffs=[dict(case=i,historical=a,main=b) for i,(a,b) in enumerate(zip(old['results'],current['results'],strict=True)) if a!=b]
    loaded_changes=[dict(path=k,historical=old['loaded_runtime_blobs'].get(k),main=current['loaded_runtime_blobs'].get(k)) for k in sorted(set(old['loaded_runtime_blobs'])|set(current['loaded_runtime_blobs'])) if old['loaded_runtime_blobs'].get(k)!=current['loaded_runtime_blobs'].get(k)]
    # Independently run actual main v0.1 tests with exact native runtime
    # bytes copied from main. No modification or live checkout of main.
    sys.path.insert(0,str(f.CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='reassembly-main-v01-') as tmp:
        root=Path(tmp);spec=f.tree_map(f.MAIN,'runtime')
        n=runner.copy_runtime(f.REPO,root,commit=f.MAIN,tree=f.MAIN_TREE,entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY})
        path=root/'test_kuuos_minimal_core_v0_1.py';data=f.git('show',f.MAIN+':tests/test_kuuos_minimal_core_v0_1.py')
        need(f.blob_bytes(data)==f.MAIN_TEST,'main_native_test_blob');path.write_bytes(data)
        q=command(['-c','import sys,unittest;sys.path.insert(0,sys.argv[1]);unittest.main(module="test_kuuos_minimal_core_v0_1",argv=["unittest","-v"])',root],out/'main-v01-stdout.txt')
        combined=(q.stdout+q.stderr).decode();logs.append(dict(suite='main_v01',stdout=q.stdout.decode(),stderr=q.stderr.decode()))
        tests=re.findall(r'(?m)^test_[a-zA-Z0-9_]+ .+ \.\.\. ok$',combined)
        need(tests and re.search(r'(?m)^OK$',combined) and len(tests)==len(set(tests)),'main_v01_test_pass')
        counts=[json.loads(x.split('=',1)[1]) for x in q.stdout.decode().splitlines() if x.startswith('minimal_core_native_commit_counts=')]
        need(len(counts)==1 and set(counts[0])=={'DecisionOS','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS'},'main_v01_six_stores')
        (out/'main-v01-stdout.txt').unlink();(out/'main-v01-stdout.txt.stderr').unlink()
        write(out/'main-v01.json',dict(commit=f.MAIN,tree=f.MAIN_TREE,runtime_blobs_verified=n,source_blob=f.MAIN_ENTRY,test_blob=f.MAIN_TEST,unit_tests=tests,native_commit_counts=counts[0],scope='existing six native store regression only',authority=False))
    write(out/'timing.json',logs)
    report=dict(status='SCOPED_REASSEMBLY_V9_FRONTIER_PASS',full_integration=False,main_integration='HOLD',stages=frontier['stage_count'],source_inventory=frontier['original_files'],workflow_inventory=frontier['historical_workflows'],retained_parent_files=frontier['retained_parent_files'],original_obstructions=len(frontier['remaining_obstructions']),frontier_refusals=len(frontier['refusals']),r16_units=55,r16_cases=104,r17_historical_units=17,r17_historical_cases=35,r17_successor_probes=31,native_constructor_cases=24,native_constructor_results_equal=not diffs,native_constructor_differences=diffs,loaded_runtime_differences=loaded_changes,main_v01_units=len(tests),main_v01_native_counts=counts[0],r3_independent_result=frontier['r3_result'],operational_successor_authorized=False,production_authority=False,execution_permission=False,lean_executed=False,scope='complete retained stage map and parent-byte audit; historical upper-layer replays; current main finite native constructor comparison and existing native store tests, not full integration')
    write(out/'result.json',report)
    print('SCOPED_REASSEMBLY_V9_FRONTIER_PASS',json.dumps({k:report[k] for k in ('stages','retained_parent_files','native_constructor_results_equal','main_v01_units')},sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS retained stage inventory',verify()['stage_count'])
    else:run(Path(sys.argv[1]))
