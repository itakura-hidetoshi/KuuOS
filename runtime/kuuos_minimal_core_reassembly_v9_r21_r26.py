"""R21 R26: pinned historical Native persistence and exact-prefix recovery.
An isolated, cooperative, append-only recovery domain. No legacy Store
mutation, new event, authority, general latest proof or native promotion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from pathlib import Path
import json, os, stat
from runtime import kuuos_minimal_core_reassembly_v9_r21_r25 as r25
from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,FLAGS
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as ns

R25_SHA='b3aead0629064f62ac62536c67b23d0e1fc6c7a55d0eaf81a186efe9fdb830f8'
R25_BLOB='ab8afdd00d93aac5ece5a9ae2a9cfdf2be5bdf34'
R25_HEAD='609a9cd415739d78200b19f0141656635c911682'
AUDIT='reconstruction-audit.json'
MARKER='r26-anchor.json'
ORDER=(MARKER,ns.GENESIS_FILE,ns.LEDGER_FILE,ns.SNAPSHOT_FILE)
SCHEMA='r21-r26-pinned-native-recovery-v1'
class RecoveryHold(ValueError):pass
def need(ok,reason):
    if not ok:raise RecoveryHold(reason)
def pretty(v):
    return (json.dumps(v,sort_keys=True,ensure_ascii=False,indent=2,allow_nan=False)+'\n').encode()

def receipt(rb,ab):
    need(type(rb) is bytes and h(rb)==R25_SHA and r19.blob(rb)==R25_BLOB,
         'r26_R25_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R25_INDEPENDENT_PASS' and
         r['run_id']=='48412987361' and r['tested_head']=='87cd33ec9b6f6202713f705ac27643ad1a0fb879' and
         r['sandbox_receipt_sha256']=='9d1fa821459c08097559e42ad0a3fc76f3dea12468d8d57d47115261f4b2dfff' and
         r['R24_independent_receipt_sha256']==r25.RECEIPT_SHA256 and
         r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True and
         r['reconstructed_connections']==12 and r['historical_native_commits_replayed']==156 and
         r['native_byte_domain_counterexamples']==24 and r['native_usage_delta_counterexamples']==12 and
         len(r['files'])==242 and all(r[k] is False for k in (
             'strict_native_byte_identity_proven','stable_lock_integrated_into_legacy_store',
             'native_store_integrated','native_cycle4_activated','canonical_mission_kernel_repaired',
             'active_now','formal_descent','full_integration',*FLAGS)),
         'r26_R25_scope')
    need(type(ab) is bytes and all(r['files'].get('r21-r25-independent-'+m+'/'+AUDIT)==h(ab)
                                   for m in ('normal','optimized')),'r26_R25_audit_pin')
    rows=json.loads(ab)
    need(type(rows) is list and len(rows)==len({x['plan_pin'] for x in rows})==12 and
         all(x['exact'] is True and all(x[k] is False for k in FLAGS) for x in rows),
         'r26_R25_audit_domain')
    return {x['plan_pin']:x for x in rows}

def prepare(rb,ab,r24b,store,native_root,boundary,bridge,live,ticket,directory,record_pin):
    """Reconstruct canonical bytes from the live witness and historical kernel.
    R25 supplies eligibility/connection, not the expected serialized bytes.
    The independently pinned audit binds all three Native surfaces.
    """
    rows=receipt(rb,ab)
    c=r25.inspect(r24b,store,native_root,boundary,bridge,live,ticket,directory,record_pin)
    a=rows.get(c['candidate_plan_pin'])
    need(a is not None and a['binding']==bridge.pin and a['connection_pin']==h(raw(c)) and
         c['native_promotion']=='HOLD' and c['native_cycle_index']==2 and c['native_event_count']==13 and
         all(c[k] is False for k in FLAGS),'r26_connection')
    with current(bridge.owner,bridge.port):
        p=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        w=json.loads(p['witness'])
    need(h(p['witness'])==r16.R12_WITNESS and h(p['witness'])==c['native_witness_pin'],
         'r26_witness')
    source=r25.surfaces(native_root)
    g=json.loads(source[ns.GENESIS_FILE]);contract=json.loads(live.contract);mission=json.loads(live.mission)
    initial=g['initial_cycle_state']
    expected_g=dict(contract_digest=contract['mission_contract_digest'],mission_id=contract['mission_id'],
                    mission_state=mission,initial_cycle_state=initial)
    need(raw(g)==raw(expected_g) and initial['event_count']==0 and
         not nk.validate_mission_cycle_state(initial,contract,mission),'r26_genesis')
    state=initial;commits=w['mission_commits']
    need(len(commits)==13 and a['historical_commits']==13 and a['candidate_events']==10,'r26_history')
    for row in commits:
        need(not ns._validate_store_commit(row) and row['mission_id']==contract['mission_id'] and
             row['contract_digest']==contract['mission_contract_digest'] and
             row['source_state_digest']==state['mission_cycle_state_digest'] and
             row['event_digest']==row['event']['mission_cycle_event_digest'],'r26_commit_chain')
        res=nk.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],
                                        cycle_state=state,event=row['event'])
        need(res['status']=='APPLIED' and res['result_state_digest']==row['result_state_digest'] and
             raw(res['mission_usage_delta'])==raw(row['mission_usage_delta']),'r26_kernel_usage')
        state=res['result_state']
    need(raw(state)==raw(w['mission_snapshot']) and state['mission_cycle_state_digest']==c['native_state_digest']
         and state['cycle_index']==2 and state['event_count']==13 and state['current_phase']=='plan',
         'r26_native_endpoint')
    data={ns.GENESIS_FILE:pretty(expected_g),ns.LEDGER_FILE:b''.join(raw(x) for x in commits),
          ns.SNAPSHOT_FILE:pretty(state)}
    for name,key in ((ns.GENESIS_FILE,'native_genesis_pin'),(ns.LEDGER_FILE,'native_ledger_pin'),
                     (ns.SNAPSHOT_FILE,'native_snapshot_pin')):
        need(h(data[name])==a[key] and source[name]==data[name],'r26_exact_source:'+name)
    marker=raw(dict(schema=SCHEMA,receipt_pin=R25_SHA,connection_pin=h(raw(c)),
                    candidate_plan_pin=c['candidate_plan_pin'],scope_pin=c['scope_pin'],
                    witness_pin=c['native_witness_pin'],surfaces={k:h(v) for k,v in data.items()},
                    native_cycle_index=2,native_event_count=13,native_promotion='HOLD',**FLAGS))
    return {MARKER:marker,**data}

def _syncdir(root):
    fd=os.open(root,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW)
    try:os.fsync(fd)
    finally:os.close(fd)

def _read(path,limit):
    try:fd=os.open(path,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
    except FileNotFoundError:return None
    except OSError as e:raise RecoveryHold('r26_file_open:'+path.name) from e
    try:
        st=os.fstat(fd);ls=path.lstat()
        need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and
             (st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino) and st.st_size<=limit,
             'r26_file_identity:'+path.name)
        with os.fdopen(os.dup(fd),'rb') as f:return f.read(limit+1)
    finally:os.close(fd)

@contextmanager
def _locked(root,blocking=True):
    need(root.is_dir() and not root.is_symlink(),'r26_target_directory')
    with r25.stable_lock(root,blocking=blocking):
        lp=root/ns.LOCK_FILE;st=lp.lstat()
        need(_read(lp,0)==b'','r26_lock_not_empty')
        _syncdir(root)
        yield
        after=lp.lstat()
        need((st.st_dev,st.st_ino)==(after.st_dev,after.st_ino),'r26_lock_changed')

def _observe(root,expected):
    need(tuple(expected)==ORDER and all(type(x) is bytes and x for x in expected.values()),
         'r26_expected_domain')
    need(set(p.name for p in root.iterdir())<=set(ORDER)|{ns.LOCK_FILE},'r26_unknown_target')
    result={};prior=True
    for name in ORDER:
        full=expected[name];data=_read(root/name,len(full))
        need(data is None or prior,'r26_order:'+name)
        need(data is None or full.startswith(data),'r26_not_exact_prefix:'+name)
        result[name]=data
        prior=prior and data==full
    return result

def _append(root,name,old,extra):
    path=root/name
    flags=os.O_WRONLY|os.O_APPEND|os.O_NOFOLLOW|os.O_NONBLOCK
    if old is None:flags|=os.O_CREAT|os.O_EXCL
    fd=os.open(path,flags,0o600)
    try:
        st=os.fstat(fd);ls=path.lstat()
        need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and
             (st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino) and st.st_size==len(old or b''),
             'r26_append_identity:'+name)
        left=memoryview(extra)
        while left:
            n=os.write(fd,left)
            need(n>0,'r26_short_write')
            left=left[n:]
        os.fsync(fd)
    finally:os.close(fd)
    _syncdir(root)

def _restore(root,expected,repair):
    """Private storage stage. Requires the fixed lock and a prepared witness.
    Preflight every existing byte before appending anything. Files are never
    truncated or replaced. A torn exact byte prefix can be completed because
    the complete suffix is already independently pinned.
    """
    before=_observe(root,expected)
    complete=all(before[k]==expected[k] for k in ORDER)
    need(complete or repair is True,'r26_incomplete_endpoint')
    if not complete:
        for name in ORDER:
            b=before[name];full=expected[name]
            if b!=full:_append(root,name,b,full[len(b or b''):])
    need(_observe(root,expected)==expected,'r26_final_exact_bytes')
    return not complete

def recover(rb,ab,r24b,store,native_root,target,boundary,bridge,live,ticket,directory,record_pin,*,repair=False):
    """Scoped recovery of a previously certified historical endpoint only.
    The caller creates a distinct research directory; legacy users must not
    access it. Refusal after durable append is not a rollback.
    """
    root=Path(target)
    need(root.is_dir() and not root.is_symlink(),'r26_target_directory')
    rp=root.resolve()
    for other in (native_root,store.root,directory):
        op=Path(other).resolve()
        need(rp!=op and not rp.is_relative_to(op) and not op.is_relative_to(rp),
             'r26_target_alias')
    args=(rb,ab,r24b,store,native_root,boundary,bridge,live,ticket,directory,record_pin)
    with _locked(root):
        expected=prepare(*args)
        changed=_restore(root,expected,repair)
        need(prepare(*args)==expected and _observe(root,expected)==expected,
             'r26_final_live_reobservation')
    return dict(schema=SCHEMA,anchor_pin=h(expected[MARKER]),surface_pins={k:h(v) for k,v in expected.items()},
        recovered_missing_suffix=changed,exact_endpoint=True,live_reobserved=True,native_cycle_index=2,
        native_event_count=13,native_promotion='HOLD',native_store_integrated=False,
        active_now=False,**FLAGS)
