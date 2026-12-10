"""R25: evidence-bound read-only connection of a candidate journal to the
historical Native Mission Store. Distinct route schemas, no Native promotion.
The stable-lock primitive is tested only on isolated stores; it does not
coordinate with writers using the legacy unlinking lock.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from pathlib import Path
import fcntl,json,os,stat
from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as native
from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as ns

RECEIPT_SHA256='f247b4c38cd9799f58adc1ebefb8023f310fa886cc162c6621ad1d700c4c853f'
RECEIPT_BLOB='808f375401ed426a32b648ed1f737158072cf145'
RECEIPT_HEAD='e1e84b3170854bb3d5960acc4ee2b89b9b28c750'
SCHEMA='r21-r25-native-store-connection-candidate-v1'

class ConnectionHold(ValueError):pass

def need(ok,reason):
    if not ok:raise ConnectionHold(reason)

def receipt(rb):
    need(type(rb) is bytes and h(rb)==RECEIPT_SHA256 and r19.blob(rb)==RECEIPT_BLOB,'r25_R24_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R24_INDEPENDENT_PASS' and
         r['run_id']=='48296683793' and r['tested_head']=='aab397e1f1772561dbb34293e11ba2cb4c896e04' and
         r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True and
         r['reconstructed_journals']==12 and r['reconstructed_events']==120 and
         r['additional_trials']==84 and len(r['files'])==230 and
         all(r[k] is False for k in ('native_store_integrated','native_cycle4_activated',
            'canonical_mission_kernel_repaired','active_now','formal_descent','full_integration',*FLAGS)),
         'r25_R24_scope')
    return r

def surfaces(root):
    root=Path(root)
    need(root.is_dir() and not root.is_symlink(),'r25_native_directory')
    names=(ns.GENESIS_FILE,ns.LEDGER_FILE,ns.SNAPSHOT_FILE)
    data={}
    for name in names:
        p=root/name
        need(p.is_file() and not p.is_symlink() and p.stat().st_nlink==1,'r25_native_file:'+name)
        data[name]=p.read_bytes()
    return data

@contextmanager
def stable_lock(root,blocking=True):
    """Cooperative fixed-inode lock, never unlink. Not a legacy-store patch."""
    root=Path(root)
    need(root.is_dir() and not root.is_symlink(),'r25_lock_directory')
    path=root/ns.LOCK_FILE
    fd=os.open(path,os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600)
    try:
        fcntl.flock(fd,fcntl.LOCK_EX if blocking else fcntl.LOCK_EX|fcntl.LOCK_NB)
        st=os.fstat(fd);observed=path.lstat()
        need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and
             (st.st_dev,st.st_ino)==(observed.st_dev,observed.st_ino),'r25_lock_inode')
        yield
    finally:
        os.close(fd)

def inspect(rb,store,native_root,boundary,bridge,live,ticket,directory,record_pin):
    """Return a scoped connection witness, never an invocation or Native event.
    Requires actual retained native source and strict read-only native replay.
    Assumes the supplied Native Store is isolated from noncooperating writers;
    the repeated observations do not prove general concurrent consistency.
    """
    r=receipt(rb)
    need(type(store) is r24.Store,'r25_candidate_store_type')
    p=h(store.cert.plan)
    with current(bridge.owner,bridge.port):
        result=store.recover(boundary,bridge,live,ticket,directory,record_pin)
        candidate=json.loads(store.cert.candidate);anchor=json.loads(store.cert.anchor)
        plan=json.loads(store.cert.plan)
        for name,b in ((ns.GENESIS_FILE,store.g.read_bytes()),('events.jsonl',store.l.read_bytes())):
            tail='replay/stores/'+p+'/'+name
            need(all(r['files'].get('r21-r24-independent-'+mode+'/'+tail)==h(b)
                     for mode in ('normal','optimized')),'r25_R24_member')
        need(result['state']==candidate['state'] and result['certified_endpoint_exact'] is True and
             candidate['scope']==plan['basis']['current_scope'] and
             candidate['state']['candidate_cycle_index']==4 and
             candidate['state']['candidate_phase']=='plan' and candidate['state']['active_learning_pin'] is None,
             'r25_candidate_endpoint')
        parent=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        w=json.loads(parent['witness']);contract=json.loads(live.contract);mission=json.loads(live.mission)
        need(h(parent['witness'])==r16.R12_WITNESS and w['mission_snapshot']==anchor and
             anchor['current_phase']=='plan' and anchor['cycle_index']==2 and
             len(w['mission_commits'])==anchor['event_count']==13,'r25_native_witness')
        before=surfaces(native_root)
        g=json.loads(before[ns.GENESIS_FILE])
        rows=[json.loads(x) for x in before[ns.LEDGER_FILE].splitlines()]
        need(g['contract_digest']==contract['mission_contract_digest'] and g['mission_state']==mission and
             g['initial_cycle_state']['event_count']==0 and rows==w['mission_commits'],
             'r25_native_exact_history')
        recovered=ns.recover_mission_cycle_store(store_dir=native_root,contract=contract,repair_snapshot=False)
        need(recovered==anchor==json.loads(before[ns.SNAPSHOT_FILE]) and
             not native.validate_mission_cycle_state(recovered,contract,mission),'r25_native_anchor')
        first=candidate['events'][0]
        errors=native.validate_mission_cycle_event(first,contract,mission,recovered)
        need('cycle_event_version_invalid' in errors and 'cycle_event_phase_order_invalid' in errors,
             'r25_native_route_obstruction')
        try:
            native.build_mission_cycle_event(contract=contract,mission_state=mission,cycle_state=recovered,
                artifact_digest=first['event_pin'],actor_id='r25-research-probe',actor_role='worker',
                issued_at_ms=recovered['updated_at_ms'],metadata={})
        except ValueError as exc:
            obstruction=str(exc).split(';')
            need(set(obstruction)=={'act_action_receipt_digest_missing',
                'act_lower_authority_receipt_digest_missing','act_licensed_effect_receipt_required'},
                'r25_native_effect_requirements')
        else:raise ConnectionHold('r25_native_effect_boundary_lost')
        again=store.recover(boundary,bridge,live,ticket,directory,record_pin)
        need(again==result and surfaces(native_root)==before and
             r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)==parent,'r25_final_reobservation')
        return dict(schema=SCHEMA,route='OBSERVATION_PLAN',native_route='LEGACY_EFFECT_CYCLE',
            native_state_digest=anchor['mission_cycle_state_digest'],native_cycle_index=2,
            native_event_count=13,native_witness_pin=h(parent['witness']),
            native_ledger_pin=h(before[ns.LEDGER_FILE]),native_snapshot_pin=h(before[ns.SNAPSHOT_FILE]),
            candidate_plan_pin=p,candidate_ledger_pin=result['ledger_sha256'],
            candidate_terminal_pin=pin(result['state']),candidate_cycle_index=4,
            candidate_event_count=10,scope_pin=pin(candidate['scope']),
            receipt_pin=RECEIPT_SHA256,exact_native_anchor=True,exact_candidate_endpoint=True,
            native_store_unchanged=True,legacy_route_obstruction=errors,missing_effect_receipts=obstruction,
            native_promotion='HOLD',native_store_integrated=False,active_now=False,**FLAGS)
