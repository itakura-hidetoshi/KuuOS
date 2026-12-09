"""R25 independent connection audit and counterexamples.
Rebuild the expected connection from pinned R24 members and historical
Native commit bytes; the implementation under test never supplies expected
hashes. All adverse probes use isolated research copies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from collections import Counter
from tempfile import TemporaryDirectory
from unittest.mock import patch
import json,os,select,shutil,signal,subprocess,sys

R25_PIN='9d1fa821459c08097559e42ad0a3fc76f3dea12468d8d57d47115261f4b2dfff'
R24_PIN='f247b4c38cd9799f58adc1ebefb8023f310fa886cc162c6621ad1d700c4c853f'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
STATUS='SCOPED_REASSEMBLY_V9_R21_R25_INDEPENDENT_PASS'

def need(ok,why):
    if not ok:raise ValueError(why)

def h(b):return sha256(b).hexdigest()

def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()

def pretty(v):
    return (json.dumps(v,sort_keys=True,ensure_ascii=False,indent=2)+'\n').encode()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def fixed(d,digest,status,count):
    b=(d/'receipt.json').read_bytes()
    need(h(b)==digest,'r25i_receipt:'+d.name)
    r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(r['status']==status and len(f)==count and f==r['files'],'r25i_inventory:'+d.name)
    return r

def lock_death(root,r25):
    """A real cooperating lock holder dies; fixed path/inode remains."""
    root.mkdir();code="""import json,sys
from pathlib import Path
sys.path[:0]=json.loads(sys.argv[2])
from runtime.kuuos_minimal_core_reassembly_v9_r21_r25 import stable_lock
with stable_lock(Path(sys.argv[1])):
    print('HELD',flush=True)
    sys.stdin.readline()
"""
    p=subprocess.Popen([sys.executable,'-I','-B','-c',code,str(root),json.dumps(sys.path)],
        stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    try:
        need(bool(select.select([p.stdout],[],[],30)[0]) and p.stdout.readline()==b'HELD\n',
             'r25i_lock_holder')
        lock=root/'.mission-cycle.lock';before=lock.stat()
        try:
            with r25.stable_lock(root,blocking=False):raise ValueError('r25i_lock_overlap')
        except BlockingIOError:pass
        p.kill();need(p.wait(timeout=30)==-signal.SIGKILL,'r25i_lock_death')
        with r25.stable_lock(root,blocking=False):
            after=lock.stat()
            need((before.st_dev,before.st_ino)==(after.st_dev,after.st_ino),'r25i_lock_inode_changed')
        need(lock.is_file() and p.stderr.read()==b'','r25i_lock_retained')
        return dict(actual_sigkill=True,excluded_while_alive=True,reacquired_same_inode=True)
    finally:
        if p.poll() is None:p.kill()
        p.wait(timeout=30)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r25 as r25
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
    from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as ns
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import store_commit_digest
    s=e/'reassembly-v9-r21-native-store-connection-r25'
    p24=e/'reassembly-v9-r21-certified-cycle-journal-r24-independent'
    rs=fixed(s,R25_PIN,'SCOPED_REASSEMBLY_V9_R21_R25_NATIVE_STORE_CONNECTION_SANDBOX_PASS',232)
    rp=fixed(p24,R24_PIN,'SCOPED_REASSEMBLY_V9_R21_R24_INDEPENDENT_PASS',230)
    scope_false=('native_store_integrated','native_cycle4_activated','canonical_mission_kernel_repaired',
       'new_native_mission_event_issued','new_native_learn_receipt_issued','formal_descent',
       'full_integration','active_now','general_global_latest_proven',*FLAGS)
    need(rs['run_id']=='48394673425' and rs['tested_head']=='d785c200025ee80fc678f4bef6efcba1cfdd5fe5' and
         rs['R24_independent_receipt_sha256']==R24_PIN and rs['independent_runner_certified'] is False and
         rs['normal_optimized_exact'] is True and rp['independent_runner_certified'] is True and
         all(rs[k] is False and rp[k] is False for k in scope_false),'r25i_receipt_scope')
    normal=s/'r21-r25-normal';parent=p24/'r21-r24-independent-normal/replay'
    need(inventory(normal)==inventory(s/'r21-r25-optimized') and
         inventory(normal/'replay')==inventory(parent),'r25i_saved_replay')
    rows=json.loads((normal/'connection-audit.json').read_bytes())
    expected={x['plan_pin']:x for x in rows}
    need(len(rows)==len(expected)==12 and Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4},
         'r25i_rows')
    out.mkdir(parents=True,exist_ok=False);audits=[];faults=[];limits=[];locks=[]
    with TemporaryDirectory(prefix='r25i-lock-') as tmp:
        for i in range(3):locks.append(dict(trial=i,**lock_death(Path(tmp)/str(i),r25)))

    def hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert,
             root,connection,w,genesis,parent_live):
        p=h(cert.plan);args=(boundary,bridge,live,ticket,target,q)
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        saved=parent/'replay/candidates'/p
        cb=(saved/'candidate.json').read_bytes();ab=(saved/'native-anchor.json').read_bytes()
        eb=(saved/'events.jsonl').read_bytes();candidate=json.loads(cb);anchor=json.loads(ab)
        need(cb==cert.candidate and ab==cert.anchor and eb==cert.events and
             raw(candidate)==cb and raw(anchor)==ab and
             b''.join(raw(x) for x in candidate['events'])==eb and
             (parent/'stores'/p/'events.jsonl').read_bytes()==eb and
             store.l.read_bytes()==eb and store.g.read_bytes()==(parent/'stores'/p/'genesis.json').read_bytes(),
             'r25i_R24_member')
        # Independent serialized surfaces and exact replay of the 13
        # historical commits using the historical kernel, not R25.inspect.
        commits=w['mission_commits'];state=genesis
        need(len(commits)==13 and w['mission_snapshot']==anchor,'r25i_native_witness')
        for row in commits:
            need(row['source_state_digest']==state['mission_cycle_state_digest'] and
                 row['mission_cycle_store_commit_digest']==store_commit_digest(row),'r25i_native_chain')
            a=nk.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],
                cycle_state=state,event=row['event'])
            need(a['status']=='APPLIED' and a['result_state_digest']==row['result_state_digest'] and
                 a['mission_usage_delta']==row['mission_usage_delta'],'r25i_native_replay')
            state=a['result_state']
        g=dict(contract_digest=contract['mission_contract_digest'],mission_id=contract['mission_id'],
               mission_state=mission,initial_cycle_state=genesis)
        ledger=b''.join(raw(x) for x in commits);snapshot=pretty(anchor)
        need(state==anchor and anchor['cycle_index']==2 and anchor['event_count']==13 and
             (root/ns.GENESIS_FILE).read_bytes()==pretty(g) and
             (root/ns.LEDGER_FILE).read_bytes()==ledger and (root/ns.SNAPSHOT_FILE).read_bytes()==snapshot,
             'r25i_native_surfaces')
        errors=nk.validate_mission_cycle_event(candidate['events'][0],contract,mission,anchor)
        need('cycle_event_phase_order_invalid' in errors and 'cycle_event_version_invalid' in errors,
             'r25i_legacy_boundary')
        expected_connection=dict(schema='r21-r25-native-store-connection-candidate-v1',
            route='OBSERVATION_PLAN',native_route='LEGACY_EFFECT_CYCLE',
            native_state_digest=anchor['mission_cycle_state_digest'],native_cycle_index=2,
            native_event_count=len(commits),native_witness_pin=h(parent_live['witness']),
            native_ledger_pin=h(ledger),native_snapshot_pin=h(snapshot),candidate_plan_pin=p,
            candidate_ledger_pin=h(eb),candidate_terminal_pin=h(raw(candidate['state'])),
            candidate_cycle_index=4,candidate_event_count=len(candidate['events']),
            scope_pin=h(raw(candidate['scope'])),receipt_pin=R24_PIN,
            exact_native_anchor=True,exact_candidate_endpoint=True,native_store_unchanged=True,
            legacy_route_obstruction=errors,missing_effect_receipts=['act_action_receipt_digest_missing',
                'act_lower_authority_receipt_digest_missing','act_licensed_effect_receipt_required'],
            native_promotion='HOLD',native_store_integrated=False,active_now=False,**FLAGS)
        need(connection==expected_connection==expected[p]['connection'] and
             (mode,phase,bridge.pin)==tuple(expected[p][k] for k in ('mode','phase','binding')),
             'r25i_independent_connection')
        base=(inventory(root),inventory(target),inventory(store.root.parent))
        rb=(p24/'receipt.json').read_bytes()
        def note(dest,case,**details):
            dest.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,case=case,**details,**FLAGS))
        with TemporaryDirectory(prefix='r25i-fault-') as tmp:
            d=Path(tmp)
            def native_copy(name):
                x=d/name;shutil.copytree(root,x);return x
            def candidate_copy(name):
                x=d/name;shutil.copytree(store.root,x);return r24.Store(x,cert)
            def call(n=root,j=store):
                return r25.inspect(rb,j,n,*args)
            def deny(fn,reason,case):
                before=inventory(d)
                try:fn()
                except ValueError as ex:need(reason in str(ex),'r25i_wrong_refusal:'+case+':'+str(ex))
                else:raise ValueError('r25i_fail_open:'+case)
                need(inventory(d)==before and (inventory(root),inventory(target),inventory(store.root.parent))==base,
                     'r25i_refusal_mutation')
                note(faults,case,reason=reason,stores_unchanged=True)
            torn=candidate_copy('candidate-prefix')
            torn.l.write_bytes(eb[:len(eb)//2])
            deny(lambda:call(j=torn),'r24_incomplete_endpoint','candidate_torn')
            bad=candidate_copy('candidate-genesis')
            bad.g.write_bytes(bad.g.read_bytes()+b' ')
            deny(lambda:call(j=bad),'r24_genesis_pin','candidate_genesis')
            missing=native_copy('native-missing')
            (missing/ns.LEDGER_FILE).unlink()
            deny(lambda:call(n=missing),'r25_native_file:cycle-ledger.jsonl','native_missing_ledger')
            false=native_copy('native-usage-delta')
            modified=json.loads(raw(commits))
            modified[-1]['mission_usage_delta']['cost']=123.0
            modified[-1]['mission_cycle_store_commit_digest']=store_commit_digest(modified[-1])
            (false/ns.LEDGER_FILE).write_bytes(b''.join(raw(x) for x in modified))
            need(ns.recover_mission_cycle_store(store_dir=false,contract=contract,repair_snapshot=False)==anchor,
                 'r25i_legacy_usage_delta_counterexample')
            deny(lambda:call(n=false),'r25_native_exact_history','native_false_usage_delta')
            actual=r25.surfaces;calls=[]
            def divergent(*a,**kw):
                z=actual(*a,**kw);calls.append(1)
                if len(calls)==2:z[ns.SNAPSHOT_FILE]+=b' '
                return z
            with patch.object(r25,'surfaces',side_effect=divergent):
                deny(call,'r25_final_reobservation','final_native_reobservation')
            need(len(calls)==2,'r25i_final_read_reached')

            # A semantic equality check does not enforce canonical bytes.
            # Record these acceptances as limitations, not successful refusals.
            for name,file,data,field in (
                ('native_ledger_whitespace',ns.LEDGER_FILE,b' '+ledger,'native_ledger_pin'),
                ('native_snapshot_whitespace',ns.SNAPSHOT_FILE,snapshot+b' ','native_snapshot_pin')):
                changed=native_copy(name);(changed/file).write_bytes(data)
                before=inventory(changed);z=call(n=changed)
                need(z==dict(connection,**{field:h(data)}) and h(data)!=connection[field] and
                     inventory(changed)==before and z['native_promotion']=='HOLD','r25i_byte_domain_limit')
                note(limits,name,semantic_state_equal=True,byte_pin_changed=True,
                     connection_returned=True,native_promotion='HOLD',stores_unchanged=True)
        need((inventory(root),inventory(target),inventory(store.root.parent))==base,'r25i_baseline_mutated')
        audits.append(dict(plan_pin=p,mode=mode,phase=phase,binding=bridge.pin,
             historical_commits=len(commits),candidate_events=len(candidate['events']),
             native_genesis_pin=h(pretty(g)),native_ledger_pin=h(ledger),native_snapshot_pin=h(snapshot),
             candidate_terminal_pin=h(raw(candidate['state'])),connection_pin=h(raw(connection)),
             exact=True,**FLAGS))

    source=c/'integration/probe_native_store_connection_v9_r21_r25.py'
    src=source.read_bytes();code=src.decode()
    anchor="            rows.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,\n"
    need(code.count(anchor)==1,'r25i_unique_hook')
    code=code.replace(anchor,'            independent_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert,root,connection,w,genesis,parent_live)\n'+anchor)
    env=dict(__name__='r25i_replay',__file__=str(source),independent_hook=hook)
    exec(compile(code,str(source),'exec'),env)
    replay=out/'replay';env['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(normal),'r25i_live_replay_exact')
    need(len(audits)==12 and {x['plan_pin'] for x in audits}==set(expected) and
         sum(x['historical_commits'] for x in audits)==156 and sum(x['candidate_events'] for x in audits)==120 and
         Counter(x['case'] for x in faults)=={k:12 for k in ('candidate_torn','candidate_genesis',
            'native_missing_ledger','native_false_usage_delta','final_native_reobservation')} and
         Counter(x['case'] for x in limits)=={'native_ledger_whitespace':12,'native_snapshot_whitespace':12} and
         len(locks)==3,'r25i_domain')
    (out/'reconstruction-audit.json').write_bytes(raw(audits))
    (out/'additional-refusals.json').write_bytes(raw(faults))
    (out/'native-byte-domain-counterexamples.json').write_bytes(raw(limits))
    (out/'stable-lock-death.json').write_bytes(raw(locks))
    result=dict(status=STATUS,sandbox_files_rehashed=232,parent_independent_files_rehashed=230,
        reconstructed_connections=12,historical_native_commits_replayed=156,candidate_events_checked=120,
        retained_R24_refusals=240,retained_R25_refusals=60,additional_refusals=60,
        native_usage_delta_counterexamples=12,native_byte_domain_counterexamples=24,
        actual_stable_lock_holder_deaths=3,legacy_split_lock_counterexamples=3,
        legacy_prefix_counterexamples=12,stable_lock_exclusion_trials=3,
        exact_live_replay=True,native_cycle_index=2,candidate_cycle_index=4,
        strict_native_byte_identity_proven=False,stable_lock_integrated_into_legacy_store=False,
        **{k:False for k in scope_false})
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
