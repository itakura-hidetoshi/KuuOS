"""R24 sandbox: live-qualified append-only candidate journal and real
isolated writer death. Preserve the entire R23 live replay and all prior
sources. Faults are injected only into isolated research stores.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from collections import Counter
from copy import deepcopy
from tempfile import TemporaryDirectory
import json,shutil,signal,subprocess,sys

def need(ok,reason):
    if not ok:raise ValueError(reason)

def h(b):return sha256(b).hexdigest()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,pin,FLAGS
    saved=e/'reassembly-v9-r21-native-non-effect-cycle-r23-r2-independent'
    rb=(saved/'receipt.json').read_bytes();r=r24.receipt(rb)
    files=inventory(saved);del files['receipt.json']
    need(len(files)==154 and files==r['files'],'r24_parent_inventory')
    parent=saved/'r21-r23-r2-independent-normal/replay'
    need(inventory(parent)==inventory(saved/'r21-r23-r2-independent-optimized/replay'),
         'r24_parent_modes')
    out.mkdir(parents=True,exist_ok=False);stores=out/'stores';stores.mkdir()
    audits=[];refusals=[];initials={}
    def reject(fn,reason,case,phase,bridge,target,extra=None):
        before=(inventory(target),inventory(stores),inventory(extra) if extra is not None else None)
        try:fn()
        except ValueError as ex:need(str(ex)==reason,'r24_wrong_refusal:'+case+':'+str(ex))
        else:raise ValueError('r24_fail_open:'+case)
        after=(inventory(target),inventory(stores),inventory(extra) if extra is not None else None)
        need(after==before,'r24_refusal_mutation')
        refusals.append(dict(binding=bridge.pin,phase=phase,case=case,reason=reason,stores_unchanged=True))

    def eligible(mode,phase,boundary,bridge,live,ticket,target,q,plan,result):
        plan_bytes=raw(plan);p=h(plan_bytes);d=parent/'candidates'/p
        candidate=(d/'candidate.json').read_bytes();anchor=(d/'native-anchor.json').read_bytes()
        ledger=(d/'events.jsonl').read_bytes()
        need(candidate==raw(result) and raw(result['anchor'])==anchor and
             ledger==b''.join(raw(ev) for ev in result['events']),'r24_actual_R23_candidate')
        cert=r24.load_certificate(rb,plan_bytes,candidate,anchor,ledger)
        events=result['events'];expected=result['expected_payloads'];a=result['anchor']
        state=result['state'];scope=result['scope'];source=result['source_plan']
        def load(receipt=rb,b=candidate,log=ledger):
            return r24.load_certificate(receipt,plan_bytes,b,anchor,log)
        reject(lambda:load(receipt=rb+b' '),'r24_R23_independent_receipt',
               'wrong_receipt',phase,bridge,target)
        earlier=r23.fold(a,scope,source,events[:5],expected[:5])
        forged=raw(dict(result,events=events[:5],expected_payloads=expected[:5],state=earlier))
        need(earlier['candidate_event_count']==5 and earlier['candidate_cycle_index']==3,
             'r24_reproduce_prefix_counterexample')
        reject(lambda:load(b=forged,log=b''.join(raw(ev) for ev in events[:5])),
               'r24_independent_member','caller_paired_prefix_certificate',phase,bridge,target)
        first=r23.fold(a,scope,source,events[:1],expected[:1])
        false=deepcopy(expected[1]);false['verdict']='passed'
        false_ev=r23.event_for(first,false);false_state=r23.transition(first,false_ev,false)
        false_events=[events[0],false_ev];false_expected=[expected[0],false]
        false_ledger=b''.join(raw(ev) for ev in false_events)
        forged=raw(dict(result,events=false_events,expected_payloads=false_expected,state=false_state))
        need(false_state['current_artifacts']['verify']==pin(false) and false!=expected[1],
             'r24_reproduce_false_verdict_counterexample')
        reject(lambda:load(b=forged,log=false_ledger),'r24_independent_member',
               'caller_paired_false_certificate',phase,bridge,target)
        store=r24.Store(stores/p,cert)
        args=(boundary,bridge,live,ticket,target,q)
        created=store.initialize(*args)
        need(created['status']=='INITIALIZED' and store.l.read_bytes()==b'','r24_initial_empty')
        reject(lambda:store.recover(*args),'r24_incomplete_endpoint','empty_not_endpoint',phase,bridge,target)
        lines=ledger.splitlines(keepends=True)
        prefix=b''.join(lines[:5])+lines[5][:len(lines[5])//2]
        need(0<len(prefix)<len(ledger) and ledger.startswith(prefix) and not prefix.endswith(b'\n'),
             'r24_torn_prefix_domain')
        # An actual separate process appends an exact partial transcript,
        # fsyncs, and dies by SIGKILL while holding the journal flock.
        # It is an isolated fault injector, never an authorized worker.
        child_code="""import fcntl,os,signal,sys
from pathlib import Path
root=Path(sys.argv[1])
with (root/'journal.lock').open('r+b') as lock:
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX)
    with (root/'events.jsonl').open('ab') as f:
        f.write(sys.stdin.buffer.read());f.flush();os.fsync(f.fileno())
        os.kill(os.getpid(),signal.SIGKILL)
"""
        child=subprocess.run([sys.executable,'-I','-B','-c',child_code,str(store.root)],
            input=prefix,capture_output=True,timeout=20)
        need(child.returncode==-signal.SIGKILL and child.stdout==child.stderr==b'' and
             store.l.read_bytes()==prefix,'r24_actual_writer_death')
        cold=r24.Store(store.root,cert)
        reject(lambda:cold.recover(*args),'r24_incomplete_endpoint','torn_not_endpoint',phase,bridge,target)
        completed=cold.complete(*args)
        need(completed['status']=='APPENDED' and completed['before_sha256']==h(prefix) and
             completed['appended_bytes']==len(ledger)-len(prefix) and
             completed['suffix_sha256']==h(ledger[len(prefix):]) and cold.l.read_bytes()==ledger and
             completed['prefix_retained'] is True and completed['state']==state,'r24_exact_suffix_completion')
        before=inventory(stores);reopened=r24.Store(store.root,cert)
        recovered=reopened.recover(*args);again=reopened.complete(*args)
        need(recovered['state']==again['state']==state and recovered['ledger_sha256']==h(ledger) and
             again['status']=='REPLAYED' and again['appended_bytes']==0 and
             inventory(stores)==before,'r24_exact_cold_idempotence')
        forged_ticket=deepcopy(ticket);forged_ticket['mac']='0'*64
        reject(lambda:reopened.recover(boundary,bridge,live,forged_ticket,target,q),
               'r21_stale_or_wrong_live_ticket','forged_ticket',phase,bridge,target)
        reject(lambda:reopened.recover(boundary,bridge,live,ticket,target,'0'*64),
               'r21_retained_scope','wrong_record_pin',phase,bridge,target)
        with TemporaryDirectory(prefix='r24-isolated-fault-') as tmp:
            root=Path(tmp)
            def copy(name):
                path=root/name;shutil.copytree(store.root,path);return r24.Store(path,cert)
            rollback=copy('rollback');valid_prefix=b''.join(lines[:5]);rollback.l.write_bytes(valid_prefix)
            reject(lambda:rollback.recover(*args),'r24_incomplete_endpoint','valid_prefix_not_endpoint',
                   phase,bridge,target,root)
            fixed=rollback.complete(*args)
            need(fixed['status']=='APPENDED' and fixed['before_sha256']==h(valid_prefix) and
                 rollback.l.read_bytes()==ledger,'r24_valid_prefix_repair')
            corrupt=copy('false-verdict');corrupt.l.write_bytes(false_ledger)
            reject(lambda:corrupt.recover(*args),'r24_nonprefix_ledger','false_ledger_read',
                   phase,bridge,target,root)
            reject(lambda:corrupt.complete(*args),'r24_nonprefix_ledger','false_ledger_append',
                   phase,bridge,target,root)
            bad=copy('wrong-genesis');bad.g.write_bytes(bad.g.read_bytes()+b' ')
            reject(lambda:bad.recover(*args),'r24_genesis_pin','wrong_genesis_read',
                   phase,bridge,target,root)
            reject(lambda:bad.complete(*args),'r24_genesis_pin','wrong_genesis_append',
                   phase,bridge,target,root)
        if phase=='initial':
            initials[bridge.pin]=(cert,store.root)
        else:
            old_cert,old_root=initials[bridge.pin]
            old=r24.Store(old_root,old_cert)
            reject(lambda:old.recover(*args),'r24_live_scope','old_scope_current_ticket',
                   phase,bridge,target)
            reject(lambda:old.complete(*args),'r24_live_scope','old_scope_current_append',
                   phase,bridge,target)
        need(all(obj[k] is False for obj in (created,completed,recovered,again,state) for k in FLAGS) and
             store.l.read_bytes()==ledger and pin(state)==json.loads(store.g.read_bytes())['expected_terminal_pin'],
             'r24_scope_and_terminal')
        audits.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,
             candidate_pin=h(candidate),genesis_pin=h(store.g.read_bytes()),
             ledger_sha256=h(ledger),terminal_pin=pin(state),event_count=10,
             writer_killed=True,torn_prefix_sha256=h(prefix),torn_prefix_bytes=len(prefix),
             appended_bytes=completed['appended_bytes'],suffix_sha256=completed['suffix_sha256'],
             valid_prefix_repaired=True,cold_recovery_exact=True,idempotent=True,
             certified_endpoint_exact=True,**FLAGS))

    def unavailable_or_denied(phase,bridge,boundary,live,y,target,reason,case):
        cert,root=initials[bridge.pin];store=r24.Store(root,cert)
        args=(boundary,bridge,live,y['initial_ticket'],target,y['initial_pin'])
        reject(lambda:store.recover(*args),reason,case+':read',phase,bridge,target)
        reject(lambda:store.complete(*args),reason,case+':append',phase,bridge,target)
    def denied(phase,bridge,boundary,live,y,target):
        unavailable_or_denied(phase,bridge,boundary,live,y,target,
                              'r21_stale_or_wrong_live_ticket','lifecycle')
    def unavailable(mode,label,bridge,boundary,live,y,target,why):
        unavailable_or_denied(label,bridge,boundary,live,y,target,why,'unavailable')

    source=c/'integration/probe_native_non_effect_cycle_v9_r21_r23_r2.py'
    src=source.read_bytes();code=src.decode()
    anchors=[
      ("        result=make();s=result['state'];anchor=result['anchor'];events=result['events'];expected=result['expected_payloads']\n",
       "        r24_eligible(mode,phase,boundary,bridge,live,ticket,target,q,plan,result)\n"),
      ("             y['initial_pin'],initial_plans[bridge.pin]),'r21_stale_or_wrong_live_ticket','lifecycle',phase,bridge,target)\n",
       "        r24_denied(phase,bridge,boundary,live,y,target)\n"),
      ("             y['initial_pin'],initial_plans[bridge.pin]),why,'unavailable',label,bridge,target)\n",
       "        r24_unavailable(mode,label,bridge,boundary,live,y,target,why)\n")]
    for anchor,addition in anchors:
        need(code.count(anchor)==1,'r24_unique_parent_hook')
        code=code.replace(anchor,anchor+addition)
    ns=dict(__name__='r24_R23_live_replay',__file__=str(source),
            r24_eligible=eligible,r24_denied=denied,r24_unavailable=unavailable)
    exec(compile(code,str(source),'exec'),ns)
    replay=out/'replay';ns['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(parent),'r24_R23_replay_exact')
    explicit=('wrong_receipt','caller_paired_prefix_certificate','caller_paired_false_certificate',
        'empty_not_endpoint','torn_not_endpoint','forged_ticket','wrong_record_pin',
        'valid_prefix_not_endpoint','false_ledger_read','false_ledger_append',
        'wrong_genesis_read','wrong_genesis_append')
    expected_counts=dict({k:12 for k in explicit},old_scope_current_ticket=4,old_scope_current_append=4)
    expected_counts.update({'lifecycle:read':20,'lifecycle:append':20,
                            'unavailable:read':24,'unavailable:append':24})
    need(len(audits)==12 and Counter(x['phase'] for x in audits)=={'initial':8,'shrunk':4} and
         len(inventory(stores))==36 and Counter(x['case'] for x in refusals)==expected_counts and
         all(x['stores_unchanged'] for x in refusals),'r24_total_domain')
    (out/'journal-audit.json').write_bytes(raw(audits))
    (out/'refusals.json').write_bytes(raw(refusals))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R24_CERTIFIED_CYCLE_JOURNAL_SANDBOX_PASS',
        parent_independent_files_rehashed=154,exact_R23_live_replay=True,certified_journals=12,
        certified_events=120,actual_isolated_writer_deaths=12,torn_prefix_repairs=12,
        valid_prefix_repairs=12,cold_recoveries=12,idempotent_completions=12,
        rejected_prefix_certificates=12,rejected_false_certificates=12,
        explicit_refusals=144,old_scope_refusals=8,lifecycle_refusals=40,unavailable_refusals=48,
        certified_endpoint_exact=True,general_global_latest_proven=False,
        uncooperative_filesystem_writer_protected=False,native_store_integrated=False,
        native_cycle4_activated=False,canonical_mission_kernel_repaired=False,active_now=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
