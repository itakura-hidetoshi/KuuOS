"""R25 actual legacy Store boundary and candidate connection sandbox.
Only isolated, historical research fixtures; no new Native event issuance.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from collections import Counter
from tempfile import TemporaryDirectory
from copy import deepcopy
from hashlib import sha256
import json,os,select,shutil,subprocess,sys

def need(ok,reason):
    if not ok:raise ValueError(reason)

def h(b):return sha256(b).hexdigest()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def lock_trial(root,stable,runtime_dir):
    """A opens/holds, B opens same inode and waits, A releases, B holds.
    A legacy unlink allows C to acquire a different inode while B holds."""
    code="""import json,os,sys
from pathlib import Path
sys.path[:0]=json.loads(sys.argv[5])
sys.path.insert(0,sys.argv[1])
from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import _exclusive_store_lock,LOCK_FILE
from runtime.kuuos_minimal_core_reassembly_v9_r21_r25 import stable_lock
root=Path(sys.argv[2]);stable=sys.argv[3]=='stable';third=sys.argv[4]=='third'
real=os.open
def observed(path,*a,**kw):
    fd=real(path,*a,**kw)
    if str(path).endswith(LOCK_FILE):
        st=os.fstat(fd);print('OPEN '+str(st.st_dev)+':'+str(st.st_ino),flush=True)
    return fd
os.open=observed
try:
    ctx=stable_lock(root,blocking=not third) if stable else _exclusive_store_lock(root)
    with ctx:
        print('HELD',flush=True)
        if sys.stdin.readline().strip()!='release':raise ValueError('release_required')
except BlockingIOError:
    print('BLOCKED',flush=True)
print('DONE',flush=True)
"""
    root.mkdir();processes=[]
    def launch(third=False):
        p=subprocess.Popen([sys.executable,'-I','-B','-c',code,str(runtime_dir),str(root),
            'stable' if stable else 'legacy','third' if third else 'ordinary',json.dumps(sys.path)],
            stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,bufsize=0)
        processes.append(p);return p
    def line(p):
        need(bool(select.select([p.stdout],[],[],30)[0]),'r25_lock_timeout')
        b=p.stdout.readline()
        need(bool(b),'r25_lock_child_closed')
        return b.decode().strip()
    def opened(p):
        x=line(p);need(x.startswith('OPEN '),'r25_lock_open:'+x);return x[5:]
    def release(p):
        p.stdin.write(b'release\n');p.stdin.flush()
        need(line(p)=='DONE' and p.wait(timeout=30)==0 and p.stderr.read()==b'','r25_lock_release')
    try:
        a=launch();ia=opened(a);need(line(a)=='HELD','r25_lock_A')
        b=launch();ib=opened(b);need(ia==ib,'r25_lock_initial_inode')
        release(a);need(line(b)=='HELD','r25_lock_B')
        c=launch(True);ic=opened(c)
        if stable:
            need(ic==ib and line(c)=='BLOCKED' and line(c)=='DONE' and c.wait(timeout=30)==0 and
                 c.stderr.read()==b'','r25_stable_lock_exclusion')
            release(b)
            need((root/'.mission-cycle.lock').is_file(),'r25_stable_lock_retained')
        else:
            need(ic!=ib and line(c)=='HELD' and b.poll() is None,'r25_legacy_split_lock')
            release(c);release(b)
        return dict(legacy_split_lock_observed=not stable,stable_exclusion_observed=stable,
                    three_processes=True,initial_waiter_same_inode=True)
    finally:
        for p in processes:
            if p.poll() is None:p.kill()
            p.wait(timeout=30)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r25 as r25
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,FLAGS
    from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as ns
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
    from run_generation import build_loop
    fixed=e/'reassembly-v9-r21-certified-cycle-journal-r24-independent'
    rb=(fixed/'receipt.json').read_bytes();r=r25.receipt(rb)
    files=inventory(fixed);del files['receipt.json']
    need(len(files)==230 and files==r['files'],'r25_parent_inventory')
    parent=fixed/'r21-r24-independent-normal/replay'
    need(inventory(parent)==inventory(fixed/'r21-r24-independent-optimized/replay'),'r25_parent_modes')
    out.mkdir(parents=True,exist_ok=False);rows=[];refusals=[];legacy=[]
    runtime_dir=Path(r25.__file__).resolve().parent.parent
    with TemporaryDirectory(prefix='r25-locks-') as t:
        for i in range(3):
            # separate parents, lock_trial creates its own store directory
            d=Path(t)/str(i);d.mkdir()
            legacy.append(dict(trial=i,**lock_trial(d/'legacy',False,runtime_dir)))
            legacy.append(dict(trial=i,**lock_trial(d/'stable',True,runtime_dir)))
    with TemporaryDirectory(prefix='r25-historical-genesis-') as t:
        loop,_=build_loop(Path(t)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                         'reobservation','observation_policy')
        genesis=json.loads(loop.first_cycle.initial)
    def hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert):
        args=(boundary,bridge,live,ticket,target,q)
        p=h(cert.plan);parent_live=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        w=json.loads(parent_live['witness']);contract=json.loads(live.contract);mission=json.loads(live.mission)
        before=(inventory(target),inventory(store.root.parent))
        with TemporaryDirectory(prefix='r25-isolated-native-') as t:
            root=Path(t)/'native'
            need(genesis['mission_cycle_state_digest']==w['mission_commits'][0]['source_state_digest'],
                 'r25_exact_genesis')
            ns.initialize_mission_cycle_store(store_dir=root,contract=contract,mission_state=mission,
                                              initial_cycle_state=genesis)
            earlier=None
            for i,row in enumerate(w['mission_commits']):
                applied=ns.apply_mission_cycle_event_persisted(store_dir=root,contract=contract,
                    mission_state=row['mission_state'],event=row['event'])
                need(applied['status']=='APPLIED' and applied['result_state_digest']==row['result_state_digest'],
                     'r25_historical_native_commit')
                if i==11:earlier=deepcopy(applied['result_state'])
            need(len(w['mission_commits'])==13 and earlier is not None and
                 ns.recover_mission_cycle_store(store_dir=root,contract=contract)==result['anchor'],
                 'r25_native_store_reconstruction')
            exact=inventory(root)
            def connect(receipt=rb,d=root,a=args):
                return r25.inspect(receipt,store,d,*a)
            connection=connect()
            need(connection['native_promotion']=='HOLD' and connection['native_event_count']==13 and
                 connection['candidate_event_count']==10 and inventory(root)==exact and
                 all(connection[k] is False for k in FLAGS),'r25_connection_witness')
            need(connect()==connection,'r25_connection_repeat')
            def reject(fn,reason,case,d=root):
                b=(inventory(d),inventory(target),inventory(store.root.parent))
                try:fn()
                except ValueError as ex:need(reason in str(ex),'r25_wrong_refusal:'+case+':'+str(ex))
                else:raise ValueError('r25_fail_open:'+case)
                need(b==(inventory(d),inventory(target),inventory(store.root.parent)),'r25_refusal_mutation')
                refusals.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,
                    case=case,reason=reason,stores_unchanged=True))
            reject(lambda:connect(receipt=rb+b' '),'r25_R24_receipt','wrong_receipt')
            fresh=r21.Boundary(boundary._cert)
            reject(lambda:connect(a=(fresh,*args[1:])),'r21_stale_or_wrong_live_ticket','old_ticket_new_boundary')
            bad=Path(t)/'bad-snapshot';shutil.copytree(root,bad)
            s=json.loads((bad/ns.SNAPSHOT_FILE).read_bytes());s['event_count']-=1
            (bad/ns.SNAPSHOT_FILE).write_bytes(raw(s))
            reject(lambda:connect(d=bad),'snapshot_ledger_mismatch','bad_native_snapshot',bad)
            rollback=Path(t)/'rollback';shutil.copytree(root,rollback)
            l=rollback/ns.LEDGER_FILE;l.write_bytes(b''.join(l.read_bytes().splitlines(keepends=True)[:-1]))
            (rollback/ns.SNAPSHOT_FILE).write_bytes(raw(earlier))
            need(ns.recover_mission_cycle_store(store_dir=rollback,contract=contract)==earlier,
                 'r25_legacy_prefix_recovery_counterexample')
            reject(lambda:connect(d=rollback),'r25_native_exact_history','native_prefix_not_anchor',rollback)
            # Real legacy apply on the actual candidate packet, no new effect.
            reject(lambda:nk.apply_mission_cycle_event(contract=contract,mission_state=mission,
                cycle_state=result['anchor'],event=result['events'][0]),
                'cycle_event_phase_order_invalid','candidate_native_apply')
            need(inventory(root)==exact,'r25_native_immutable')
            rows.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,
                 historical_native_commits=13,native_prefix_recovery_counterexample=True,
                 connection=connection))
        need(before==(inventory(target),inventory(store.root.parent)),'r25_live_immutable')

    source=c/'integration/probe_certified_cycle_journal_v9_r21_r24.py'
    src=source.read_bytes();code=src.decode();anchor="        if phase=='initial':\n"
    need(code.count(anchor)==1,'r25_unique_hook')
    code=code.replace(anchor,'        r25_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert)\n'+anchor)
    scope=dict(__name__='r25_R24_replay',__file__=str(source),r25_hook=hook)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay';scope['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(parent),'r25_R24_exact_replay')
    need(len(rows)==12 and len({x['plan_pin'] for x in rows})==12 and
         Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4} and
         Counter(x['case'] for x in refusals)=={k:12 for k in ('wrong_receipt','old_ticket_new_boundary',
          'bad_native_snapshot','native_prefix_not_anchor','candidate_native_apply')} and
         len(legacy)==6,'r25_domain')
    (out/'connection-audit.json').write_bytes(raw(rows))
    (out/'refusals.json').write_bytes(raw(refusals))
    (out/'lock-trials.json').write_bytes(raw(legacy))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R25_NATIVE_STORE_CONNECTION_SANDBOX_PASS',
        R24_independent_files_rehashed=230,exact_R24_live_replay=True,connections=12,
        historical_native_commits_replayed=156,candidate_events_checked=120,retained_refusals=240,
        additional_refusals=60,legacy_prefix_counterexamples=12,legacy_split_lock_counterexamples=3,
        stable_lock_exclusion_trials=3,native_cycle_index=2,candidate_cycle_index=4,
        stable_lock_integrated_into_legacy_store=False,native_store_integrated=False,
        native_cycle4_activated=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        general_global_latest_proven=False,formal_descent=False,full_integration=False,active_now=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
