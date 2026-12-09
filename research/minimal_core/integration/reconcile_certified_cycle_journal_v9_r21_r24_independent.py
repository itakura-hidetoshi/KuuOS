"""R24 independent finite journal reconstruction and live fault trials.
The previously independent R23 reconstruction is reused from its fixed
source; no R24 genesis/fold function supplies the expected bytes.
Only isolated research stores are subjected to faults.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier
from tempfile import TemporaryDirectory
from unittest.mock import patch
import json,os,shutil,signal,subprocess,sys

R24_PIN='99954b544fbbc3b4f1816ded4e5e2a5755790e8a375ed8f9431e4d61e2780059'
R23_PIN='05ebc19871237bef8b02a1efad74e552ec859a98b0d19c2a984f471612df137d'
STATUS='SCOPED_REASSEMBLY_V9_R21_R24_INDEPENDENT_PASS'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)

def need(ok,why):
    if not ok:raise ValueError(why)

def h(b):return sha256(b).hexdigest()

def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()

def pin(v):return h(raw(v))

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def fixed(d,digest,status,count):
    b=(d/'receipt.json').read_bytes()
    need(h(b)==digest,'r24i_receipt:'+d.name)
    r=json.loads(b);files=inventory(d);del files['receipt.json']
    need(r['status']==status and len(files)==count and files==r['files'],
         'r24i_inventory:'+d.name)
    return r

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_native_non_effect_cycle_v9_r21_r23_r2_independent import (
        reconstruct,member,R22_PIN,R18_PIN,R21_PIN)
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import NON_AUTHORITY_FLAGS,state_digest
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    s=e/'reassembly-v9-r21-certified-cycle-journal-r24'
    p23=e/'reassembly-v9-r21-native-non-effect-cycle-r23-r2-independent'
    p22=e/'reassembly-v9-r21-successor-observation-plan-r22-independent'
    p18=e/'reassembly-v9-r21-non-effect-cycle-r18-independent'
    p21=e/'reassembly-v9-r21-live-evidence-learning-r21-independent'
    rs=fixed(s,R24_PIN,'SCOPED_REASSEMBLY_V9_R21_R24_CERTIFIED_CYCLE_JOURNAL_SANDBOX_PASS',224)
    r23=fixed(p23,R23_PIN,'SCOPED_REASSEMBLY_V9_R21_R23_R2_INDEPENDENT_PASS',154)
    r22=fixed(p22,R22_PIN,'SCOPED_REASSEMBLY_V9_R21_R22_INDEPENDENT_PASS',74)
    r18=fixed(p18,R18_PIN,'SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86)
    r21p=fixed(p21,R21_PIN,'SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS',42)
    scope_false=('native_store_integrated','native_cycle4_activated','canonical_mission_kernel_repaired',
        'new_native_mission_event_issued','new_native_learn_receipt_issued','formal_descent',
        'full_integration','active_now','general_global_latest_proven',
        'uncooperative_filesystem_writer_protected',*FLAGS)
    need(rs['tested_head']=='5674148462b48af1ef4f12790fabd1c053b95306' and
         rs['run_id']=='48283131850' and rs['R23_independent_receipt_sha256']==R23_PIN and
         rs['R23_independent_saved_head']=='c0e9855deca62a5b28c96335e5775c8fa37859d7' and
         rs['independent_runner_certified'] is False and all(rs[k] is False for k in scope_false) and
         all(r['independent_runner_certified'] is True for r in (r23,r22,r18,r21p)),
         'r24i_scope')
    normal=s/'r21-r24-normal';optimized=s/'r21-r24-optimized'
    parent=p23/'r21-r23-r2-independent-normal/replay'
    need(inventory(normal)==inventory(optimized) and inventory(normal/'replay')==inventory(parent),
         'r24i_saved_mode_and_parent')
    rows=json.loads((normal/'journal-audit.json').read_bytes())
    need(len(rows)==12 and len({x['plan_pin'] for x in rows})==12 and
         Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4} and
         len(inventory(normal/'stores'))==36,'r24i_journal_domain')
    reconstruction=[]
    for row in rows:
        mode,m,p=(row[k] for k in ('mode','binding','plan_pin'))
        pre='replay/candidates/'+p+'/'
        cb=member(p23,r23,'r21-r23-r2-independent-',pre+'candidate.json')
        ab=member(p23,r23,'r21-r23-r2-independent-',pre+'native-anchor.json')
        eb=member(p23,r23,'r21-r23-r2-independent-',pre+'events.jsonl')
        pb=member(p22,r22,'r21-r22-independent-','replay/plans/'+p+'.json')
        need(pb==member(p23,r23,'r21-r23-r2-independent-','replay/replay/plans/'+p+'.json'),
             'r24i_plan_cross_binding')
        plan=json.loads(pb);anchor=json.loads(ab);scope=plan['basis']['current_scope']
        gb,lb,sb=(member(p18,r18,'r21-r18-independent-',mode+'/'+m+'/'+name)
                  for name in ('genesis.json','events.jsonl','state.json'))
        g,end=json.loads(gb),json.loads(sb);ledger=[json.loads(x) for x in lb.splitlines()]
        q=plan['basis']['live_record_pin']
        record=member(p21,r21p,'r21-r21-independent-','replay/records/'+mode+'/'+m+'/'+q+'.json')
        rec=json.loads(record)
        need(h(pb)==p and h(record)==q and rec['scope']==scope and
             scope['mode']==mode and scope['binding']==m and
             all(rec['outputs'][k]==plan['basis'][k+'_pin'] for k in ('learning','belief','verification')) and
             plan['basis']['predecessor_ledger_pin']==h(lb) and
             plan['basis']['predecessor_state_pin']==h(sb) and
             plan['basis']['predecessor_event_pin']==end['last_event']==ledger[-1]['event_pin'] and
             len(ledger)==9 and anchor['cycle_index']==anchor['completed_cycles']==2 and
             anchor['current_phase']=='plan' and anchor['non_authority']==NON_AUTHORITY_FLAGS and
             g['source_native_cycle_digest']==anchor['mission_cycle_state_digest']==state_digest(anchor)==
             plan['basis']['native_cycle_digest'],'r24i_source_chain')
        events,payloads,state=reconstruct(anchor,scope,p,plan,g,ledger,NON_AUTHORITY_FLAGS)
        candidate=dict(anchor=anchor,scope=scope,source_plan=g['source_plan_digest'],
            successor_plan_pin=p,events=events,expected_payloads=payloads,state=state,
            actual_recovery_count=4,R18_ledger_exact=True,native_prefix_unchanged=True,
            candidate_cycle4_plan_reached=True,native_cycle4_activated=False,
            canonical_mission_kernel_repaired=False,active_now=False,**FLAGS)
        log=b''.join(raw(x) for x in events)
        genesis=dict(schema='r21-r24-certified-candidate-cycle-journal-v1',
            external_receipt_sha256=R23_PIN,plan_pin=p,candidate_pin=h(raw(candidate)),
            anchor_pin=h(raw(anchor)),expected_ledger_sha256=h(log),expected_ledger_bytes=len(log),
            expected_event_count=len(events),expected_terminal_pin=pin(state),scope_pin=pin(scope),
            record_pin=q,mode=mode,binding=m,candidate_cycle_index=4,native_cycle_index=2,
            future_candidate_only=True,active_now=False,**FLAGS)
        d=normal/'stores'/p
        need(raw(candidate)==cb and raw(anchor)==ab and log==eb and
             raw(genesis)==(d/'genesis.json').read_bytes() and log==(d/'events.jsonl').read_bytes() and
             (d/'journal.lock').read_bytes()==b'' and state['candidate_cycle_index']==4 and
             state['candidate_phase']=='plan' and state['active_learning_pin'] is None and
             len(events)==10 and row['genesis_pin']==pin(genesis) and row['ledger_sha256']==h(log) and
             row['terminal_pin']==pin(state) and row['candidate_pin']==h(cb),
             'r24i_independent_reconstruction')
        reconstruction.append(dict(mode=mode,binding=m,phase=row['phase'],plan_pin=p,
             genesis_pin=pin(genesis),candidate_pin=h(cb),ledger_pin=h(log),
             terminal_pin=pin(state),event_count=len(events),exact=True,**FLAGS))

    out.mkdir(parents=True,exist_ok=False);trials=[]
    def fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert):
        args=(boundary,bridge,live,ticket,target,q)
        ledger=cert.events;state=result['state'];p=h(cert.plan)
        baseline=(inventory(target),inventory(store.root.parent))
        def note(case,**fields):
            trials.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=p,
                case=case,**fields,**FLAGS))
        def deny(fn,reason):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,'r24i_wrong_hold:'+str(ex))
            else:raise ValueError('r24i_fail_open:'+reason)
        with TemporaryDirectory(prefix='r24-independent-fault-') as tmp:
            root=Path(tmp)
            def copy(name,empty=True):
                d=root/name;shutil.copytree(store.root,d)
                if empty:(d/'events.jsonl').write_bytes(b'')
                return r24.Store(d,cert)
            # Two live-qualified callers, same owner gate and same journal.
            # The ordering may differ; the multiset and exact bytes may not.
            need(not bridge.owner._gate._is_owned(),'r24i_outer_gate_held')
            race=copy('concurrent');barrier=Barrier(2,timeout=30)
            def caller():
                barrier.wait()
                return r24.Store(race.root,cert).complete(*args)
            with ThreadPoolExecutor(max_workers=2) as pool:
                fs=[pool.submit(caller) for _ in range(2)]
                replies=[f.result(timeout=600) for f in fs]
            need(sorted(x['status'] for x in replies)==['APPENDED','REPLAYED'] and
                 sum(x['appended_bytes'] for x in replies)==len(ledger) and
                 all(x['state']==state and x['ledger_sha256']==h(ledger) for x in replies) and
                 race.l.read_bytes()==ledger,'r24i_concurrent_exact')
            note('cooperating_concurrent_complete',appends=1,replays=1,ledger_pin=h(ledger))

            # Each injected mismatch follows a real retained read.
            def divergence(j,fn,ordinal,reason):
                actual=boundary.read_retained;calls=[]
                def read(*a,**kw):
                    b=actual(*a,**kw);calls.append(1)
                    return b+b' ' if len(calls)==ordinal else b
                with patch.object(boundary,'read_retained',side_effect=read):
                    deny(fn,reason)
                need(len(calls)==ordinal,'r24i_read_ordinal')
            pre=copy('preappend');before=inventory(pre.root)
            divergence(pre,lambda:pre.complete(*args),2,'r24_final_live_scope')
            need(inventory(pre.root)==before,'r24i_preappend_mutated')
            note('preappend_scope_mismatch',stores_unchanged=True)
            read=copy('recover',False);before=inventory(read.root)
            divergence(read,lambda:read.recover(*args),2,'r24_final_live_scope')
            need(inventory(read.root)==before,'r24i_recover_mutated')
            note('recover_final_scope_mismatch',stores_unchanged=True)
            post=copy('postappend')
            divergence(post,lambda:post.complete(*args),3,'r24_final_live_scope')
            # The refusal is not transactional rollback: exact appended bytes
            # are already durable, but no success/result was issued.
            need(post.l.read_bytes()==ledger and post.recover(*args)['state']==state,
                 'r24i_postappend_exact_requalification')
            note('postappend_final_scope_mismatch',result_rejected=True,
                durable_exact_endpoint_retained=True,fresh_recovery_exact=True)

            # A real short append followed by a simulated write error.
            # The retained Sandbox replay independently includes SIGKILL.
            part=copy('write-error');cut=len(ledger)//3;real_write=r24._write_all
            def short_write(fd,data):
                real_write(fd,data[:cut]);os.fsync(fd)
                raise OSError('r24i_interrupted_write')
            with patch.object(r24,'_write_all',side_effect=short_write):
                try:part.complete(*args)
                except OSError as ex:need(str(ex)=='r24i_interrupted_write','r24i_write_error')
                else:raise ValueError('r24i_write_error_not_seen')
            need(part.l.read_bytes()==ledger[:cut],'r24i_exact_short_prefix')
            deny(lambda:part.recover(*args),'r24_incomplete_endpoint')
            repaired=part.complete(*args)
            need(repaired['appended_bytes']==len(ledger)-cut and repaired['state']==state and
                 part.l.read_bytes()==ledger,'r24i_short_write_repair')
            note('short_write_error',prefix_bytes=cut,exact_suffix_recovered=True)

            # A separate isolated process dies during the initialize-shaped
            # file creation sequence. This is not an authorized worker call.
            init=root/'partial-init'
            child_code="""import os,signal,sys
from pathlib import Path
d=Path(sys.argv[1]);d.mkdir()
for name,data in [('journal.lock',b''),('genesis.json',sys.stdin.buffer.read())]:
    with (d/name).open('xb') as f:
        f.write(data);f.flush();os.fsync(f.fileno())
fd=os.open(d,os.O_RDONLY|os.O_DIRECTORY)
try:os.fsync(fd)
finally:os.close(fd)
os.kill(os.getpid(),signal.SIGKILL)
"""
            g=store.g.read_bytes()
            child=subprocess.run([sys.executable,'-I','-B','-c',child_code,str(init)],
                input=g[:len(g)//2],capture_output=True,timeout=30)
            need(child.returncode==-signal.SIGKILL and child.stdout==child.stderr==b'' and
                 not (init/'events.jsonl').exists(),'r24i_partial_init_death')
            incomplete=r24.Store(init,cert);before=inventory(init)
            deny(lambda:incomplete.recover(*args),'r24_journal_domain')
            deny(lambda:incomplete.complete(*args),'r24_journal_domain')
            try:incomplete.initialize(*args)
            except FileExistsError:pass
            else:raise ValueError('r24i_partial_init_replaced')
            need(inventory(init)==before,'r24i_partial_init_mutation')
            note('partial_initialize_process_death',actual_sigkill=True,hold=True,
                bytes_preserved=True,automatic_initialization_recovery=False)

            stale=copy('stale-boundary',False);before=inventory(stale.root)
            fresh=r21.Boundary(boundary._cert)
            deny(lambda:stale.recover(fresh,*args[1:]),'r21_stale_or_wrong_live_ticket')
            deny(lambda:stale.complete(fresh,*args[1:]),'r21_stale_or_wrong_live_ticket')
            need(inventory(stale.root)==before,'r24i_stale_boundary_mutation')
            note('old_ticket_new_boundary',stores_unchanged=True)
        need((inventory(target),inventory(store.root.parent))==baseline,
             'r24i_live_or_baseline_mutated')

    source=c/'integration/probe_certified_cycle_journal_v9_r21_r24.py'
    src=source.read_bytes();code=src.decode()
    anchor="        if phase=='initial':\n"
    need(code.count(anchor)==1,'r24i_unique_hook')
    code=code.replace(anchor,
        '        independent_fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,store,cert)\n'+anchor)
    ns=dict(__name__='r24_independent_replay',__file__=str(source),independent_fault_hook=fault_hook)
    exec(compile(code,str(source),'exec'),ns)
    replay=out/'replay';ns['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(normal),'r24i_live_replay_exact')
    refusals=json.loads((replay/'refusals.json').read_bytes())
    need(len(refusals)==240 and all(x['stores_unchanged'] is True for x in refusals),
         'r24i_refusals')
    cases=('cooperating_concurrent_complete','preappend_scope_mismatch','recover_final_scope_mismatch',
        'postappend_final_scope_mismatch','short_write_error','partial_initialize_process_death',
        'old_ticket_new_boundary')
    need(len(trials)==84 and Counter(x['case'] for x in trials)=={k:12 for k in cases} and
         {x['plan_pin'] for x in trials}=={x['plan_pin'] for x in reconstruction} and
         all(Counter(x['case'] for x in trials if x['plan_pin']==p)=={k:1 for k in cases}
             for p in {x['plan_pin'] for x in reconstruction}),'r24i_trial_domain')
    (out/'reconstruction-audit.json').write_bytes(raw(reconstruction))
    (out/'additional-trials.json').write_bytes(raw(trials))
    result=dict(status=STATUS,sandbox_files_rehashed=224,parent_independent_files_rehashed=356,
        reconstructed_journals=12,reconstructed_events=120,exact_live_replay=True,
        retained_refusals=240,actual_isolated_writer_deaths=12,
        additional_trials=84,concurrent_exact=12,postappend_requalification=12,
        partial_initialization_holds=12,automatic_partial_initialization_recovery=False,
        certified_endpoint_exact=True,**{k:False for k in scope_false})
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
