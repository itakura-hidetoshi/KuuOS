"""Optional R3 original-fixture integration runner. NOT run against KuuOS here.
Run in a network-disabled sandbox, with a complete local pinned Git object DB.
Uses temporary original synthetic fixtures (including fixture.success), never a
real host registry. Does not write the repository, call GitHub or start CI.
"""
from __future__ import annotations
from pathlib import Path,PurePosixPath
from hashlib import sha1
from dataclasses import asdict,replace
import os,sys,subprocess,tempfile,json,argparse
# -I excludes the script directory; explicitly expose only this artifact directory.
sys.path.insert(0,str(Path(__file__).resolve().parent))
from typed_handoff_adapter import (PIN,TREE,EDGES,InitRequest,audit_initial,original_backend,seal,PASS,NO_DATA,BLOCKED)

# Explicit MCP-observed entry blobs; the runtime copy also checks every tracked
# runtime byte against the fixed Git tree before imports.
ENTRY_BLOBS={
 'runtime/kuuos_decision_os_state_v0_1.py':'80ea719c2a77fb30cef488fe5f9f1f9ae597991a',
 'runtime/kuuos_decision_os_plural_kernel_v0_2.py':'fd7a336640c5f25e6596be5ec29ec36ff7fce03d',
 'runtime/kuuos_decision_os_wa_state_v0_3.py':'b0e6ea237d14f3b41e7cd2caf9cc1813d0918734',
 'runtime/kuuos_decision_os_wa_kernel_v0_3.py':'0ebc222ac5c73da86fea8c4e09f03782f84314b3',
 'runtime/kuuos_plan_os_state_v0_1.py':'20ebe52c2d8696281968fb4870f1904c976dac37',
 'runtime/kuuos_act_os_kernel_v0_1.py':'db91d45cefd8982309f4a8d58e792f0df0c2c5d4',
 'runtime/kuuos_observe_os_kernel_v0_1.py':'670b205f975149cacc3d6a82c3f27edcded8c4ca',
 'runtime/kuuos_verify_os_kernel_v0_1.py':'81a415d4eac83d0e828dca2a9e23a0dcfaedf4f0',
 'runtime/kuuos_learn_os_kernel_v0_1.py':'8eeaf80af8522df2dc99a1df546b3145aafa2612',
 'runtime/kuuos_lean_python_contract_bridge_v0_1.py':'f6c3f570a996f9fc6c65f026b2fb001ae03c0097',
 'runtime/kuuos_lean_python_lineage_handoff_v0_2.py':'7cfa1037b4316fa7c646da0b2e678ac3231a0d4c',
 'runtime/kuuos_observe_os_fixture_v0_1.py':'ad0609912425eee789bf7cbf40440566069d7856',
 'runtime/kuuos_verify_os_fixture_v0_1.py':'3b7c326f913e212cab6450921f7834213eb265f7',
 'runtime/kuuos_learn_os_fixture_v0_1.py':'b1e97bda4c4d27a01cbe882c2aafc1bae9bbe0b0',
 'runtime/v02_decision_os_plural_harmony_appeal.py':'43d8819f32d5290f72bfb753656dbbcb4f2ab214',
 'runtime/v03_decision_os_wa_relational_harmony.py':'2ae49fbf54e4cb77c53a2e82371c35669d5863eb',
 'runtime/v01_plan_os_replan_bound_synthesis.py':'6b089b7c20b523b735a0644e86103fc0e15ee53a',
 'runtime/v017_host_adapter_fixtures.py':'0c2b20c5079783d1ff26c0a61a930d6e5c6d3405',
}

def git(repo,*args):
    return subprocess.check_output(['git','--no-replace-objects','-C',str(repo),*args],env={**os.environ,'GIT_NO_LAZY_FETCH':'1','GIT_TERMINAL_PROMPT':'0'},stderr=subprocess.PIPE)

def blob(data):return sha1(f'blob {len(data)}\0'.encode()+data).hexdigest()

def copy_runtime(repo,dest,commit=PIN,tree=TREE,entries=ENTRY_BLOBS):
    # Read Git objects; never check out or import the user's mutable working tree.
    if git(repo,'rev-parse',commit+'^{commit}').decode().strip()!=commit:raise RuntimeError('commit_mismatch')
    if git(repo,'rev-parse',commit+'^{tree}').decode().strip()!=tree:raise RuntimeError('tree_mismatch')
    rows=git(repo,'ls-tree','-r','-z',commit,'runtime').split(b'\0');spec={}
    for row in rows:
        if not row:continue
        prefix,rawpath=row.split(b'\t',1);mode,typ,oid=prefix.decode().split();path=rawpath.decode();p=PurePosixPath(path)
        if mode not in ('100644','100755') or typ!='blob' or p.parts[0]!='runtime' or '..' in p.parts or p.is_absolute():raise RuntimeError('unsupported_runtime_tree_entry:'+path)
        spec[path]=oid
    if not spec or any(spec.get(k)!=v for k,v in entries.items()):raise RuntimeError('MCP_entry_blob_mismatch')
    if (dest/'runtime').exists():raise RuntimeError('destination_runtime_exists')
    # Batched object reads, no network. Only copy the runtime subtree.
    proc=subprocess.Popen(['git','--no-replace-objects','-C',str(repo),'cat-file','--batch'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,env={**os.environ,'GIT_NO_LAZY_FETCH':'1','GIT_TERMINAL_PROMPT':'0'})
    try:
        for path,oid in spec.items():
            proc.stdin.write((oid+'\n').encode());proc.stdin.flush()
            header=proc.stdout.readline().decode().strip().split()
            if len(header)!=3 or header[:2]!=[oid,'blob']:raise RuntimeError('missing_blob:'+path)
            n=int(header[2]);data=proc.stdout.read(n)
            if len(data)!=n or proc.stdout.read(1)!=b'\n' or blob(data)!=oid:raise RuntimeError('runtime_blob_mismatch:'+path)
            dst=dest/path;dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(data)
        proc.stdin.close()
        if proc.wait()!=0:raise RuntimeError('git_cat_file_failed')
    finally:
        if proc.poll() is None:proc.kill();proc.wait()
        for stream in (proc.stdin,proc.stdout,proc.stderr):
            if stream is not None and not stream.closed:stream.close()
    return len(spec)

def run_fixtures(root):
    # Actual original builders and validators; only the pinned fixture registry.
    from runtime.v02_decision_os_plural_harmony_appeal import _source_decision,_new_plural_store,_complete_plural_cycle,_stakeholders,PLURAL_THRESHOLDS
    from runtime.v03_decision_os_wa_relational_harmony import _initial_wa,_standard_profiles,_complete_wa_cycle,WA_WEIGHTS,WA_THRESHOLDS
    from runtime.kuuos_decision_os_wa_store_v0_3 import WaDecisionStore
    from runtime.v01_plan_os_replan_bound_synthesis import _wa_activation,_new_plan_state
    from runtime.kuuos_observe_os_fixture_v0_1 import source_act_state
    from runtime.kuuos_verify_os_fixture_v0_1 import source_observe_state
    from runtime.kuuos_learn_os_fixture_v0_1 import source_verify_state
    from runtime.v017_host_adapter_fixtures import registry,success_executor
    if registry()!={'fixture.success':success_executor}:raise RuntimeError('unexpected_fixture_registry')
    b=original_backend();results=[]
    def check(edge,s,t,a,act=None):
        q=InitRequest(*edge,seal(s),seal(t),seal(a),seal(act) if act is not None else None)
        r=audit_initial(q,b);results.append({'edge':edge,'case':'positive',**asdict(r)})
        # Record per-edge negative target substitution (reseal original state not required for this case).
        broken=dict(t,mission_contract_digest='other-mission');x=audit_initial(replace(q,target=seal(broken)),b)
        results.append({'edge':edge,'case':'mission_substitution',**asdict(x)})
        return q
    d=_source_decision(root/'decision');ps,pi=_new_plural_store(root,'plural',d)
    check(('DecisionOS','PluralDecisionOS'),d,pi,{'plural_id':'plural-plural','lineage_id':'plural-lineage-v02','thresholds':PLURAL_THRESHOLDS,'now_ms':10_000})
    plural,_=_complete_plural_cycle(store=ps,state=pi,stakeholders=_stakeholders(),appeals=(),handover_required=False,requested_route='CONSENSUS_CANDIDATE',tick_base=10)
    wi=_initial_wa(plural,'wa');check(('PluralDecisionOS','WaOS'),plural,wi,{'wa_id':'wa','weights':WA_WEIGHTS,'thresholds':WA_THRESHOLDS,'now_ms':30_000})
    ws=WaDecisionStore(root/'wa');wi=ws.initialize(wi);wa,_=_complete_wa_cycle(ws,wi,profiles=_standard_profiles(plural),requested_route='ENDORSE',tick_base=20)
    activation=_wa_activation(wa,'r3');plan=_new_plan_state(plan_id='r3-plan',wa_state=wa,activation=activation)
    q=check(('WaOS','PlanOS'),wa,plan,{'plan_id':'r3-plan','plan_budget':2.0,'maximum_step_risk':0.4,'now_ms':60_000},activation)
    from runtime.kuuos_decision_os_wa_types_v0_3 import wa_activation_receipt_digest
    altered=dict(activation,route='REJECT');altered['wa_activation_receipt_digest']=wa_activation_receipt_digest(altered)
    results.append({'edge':['WaOS','PlanOS'],'case':'resealed_wrong_route',**asdict(audit_initial(replace(q,activation=seal(altered)),b))})
    from runtime.kuuos_act_os_types_v0_1 import state_digest as act_digest
    from runtime.kuuos_observe_os_types_v0_1 import state_digest as observe_digest
    act=source_act_state(root/'act');a={'observe_id':'r3-observe','now_ms':100_000};o=b.builders['ObserveOS'](act_state=act,**a)
    q=check(('ActOS','ObserveOS'),act,o,a)
    bad=dict(act);bad.pop('host_receipt',None);bad['act_state_digest']=act_digest(bad)
    bad_o=dict(o,source_act_state_digest=bad['act_state_digest']);bad_o['observe_state_digest']=observe_digest(bad_o)
    results.append({'edge':['ActOS','ObserveOS'],'case':'resealed_missing_host_receipt',**asdict(audit_initial(replace(q,source=seal(bad),target=seal(bad_o)),b))})
    for verdict in ('MATCHED','DIVERGENT','INCONCLUSIVE','CONFLICTED'):
        observed=source_observe_state(root/('observe-'+verdict),verdict=verdict)
        a={'verify_id':'r3-verify-'+verdict,'now_ms':max(110_000,observed['updated_at_ms'])};v=b.builders['VerifyOS'](observe_state=observed,**a)
        check(('ObserveOS','VerifyOS'),observed,v,a)
    for verdict in ('PASSED','FAILED','INDETERMINATE'):
        verified=source_verify_state(root/('verify-'+verdict),verdict=verdict)
        a={'learn_id':'r3-learn-'+verdict,'now_ms':max(200_000,verified['updated_at_ms'])};l=b.builders['LearnOS'](verify_state=verified,**a)
        check(('VerifyOS','LearnOS'),verified,l,a)
    return results

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true',help='explicit opt-in for LOCAL synthetic original fixture execution in isolated network-disabled sandbox');args=p.parse_args()
    if not args.run_original_fixtures:print(json.dumps({'status':NO_DATA,'reason':'fixture_execution_not_requested'}));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_imported_before_verification')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-original-r3-') as tmp:
            root=Path(tmp);n=copy_runtime(args.repo,root);sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            results=run_fixtures(root/'fixtures')
            ok=len(results)==24 and all(r['status']==(PASS if r['case']=='positive' else BLOCKED) and r['admission_status']==NO_DATA and not r['authority_granted'] for r in results)
            print(json.dumps({'status':PASS if ok else BLOCKED,'commit':PIN,'tree':TREE,'runtime_blobs_verified':n,'results':results,'scope':'original synthetic fixtures only; no external effect/authority/refinement'},indent=2));return 0 if ok else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps({'status':NO_DATA,'reason':'pinned_git_object_db_unavailable','detail':str(exc)}));return 2

if __name__=='__main__':raise SystemExit(main())
