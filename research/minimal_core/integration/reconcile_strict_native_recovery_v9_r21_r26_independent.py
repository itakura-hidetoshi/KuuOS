"""R26 independent historical recovery and qualification boundary audit.
Expected bytes come from pinned R25 records and historical Native replay,
not R26.prepare or its saved output. All writes are isolated research copies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from hashlib import sha256
from collections import Counter
from unittest.mock import patch
import json,os,select,shutil,signal,sys

R26_PIN='383dbe8cd4f5e657d01315e77b30e84abab1960999faf105e271b40c37c65fc1'
R25_PIN='b3aead0629064f62ac62536c67b23d0e1fc6c7a55d0eaf81a186efe9fdb830f8'
STATUS='SCOPED_REASSEMBLY_V9_R21_R26_INDEPENDENT_PASS'
SANDBOX='SCOPED_REASSEMBLY_V9_R21_R26_STRICT_NATIVE_RECOVERY_SANDBOX_PASS'
SCHEMA='r21-r26-pinned-native-recovery-v1'
ORDER=('r26-anchor.json','genesis.json','cycle-ledger.jsonl','snapshot.json')
LOCK='.mission-cycle.lock'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
def need(ok,reason):
    if not ok:raise ValueError(reason)
def h(b):return sha256(b).hexdigest()
def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pretty(v):
    return (json.dumps(v,sort_keys=True,ensure_ascii=False,indent=2,allow_nan=False)+'\n').encode()
def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def fixed(d,digest,status,count):
    b=(d/'receipt.json').read_bytes();need(h(b)==digest,'r26i_receipt:'+d.name)
    r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(r['status']==status and len(f)==count and f==r['files'],'r26i_inventory:'+d.name)
    return b,r
def target_exact(root,expected):
    return {p.name:p.read_bytes() for p in root.iterdir()}=={**expected,LOCK:b''}

def actual_death(root,expected,surface,r26,public):
    """Real subprocess termination at a synced byte prefix; public recovery
    in the parent must re-establish current eligibility and all byte pins."""
    root.mkdir();rfd,wfd=os.pipe();pid=os.fork()
    if pid==0:
        os.close(rfd)
        try:
            append=r26._append
            def interrupted(d,name,old,extra):
                if name==surface:
                    append(d,name,old,extra[:len(extra)//2])
                    os.write(wfd,b'R');signal.pause()
                else:append(d,name,old,extra)
            with r26._locked(root),patch.object(r26,'_append',side_effect=interrupted):
                r26._restore(root,expected,True)
            os._exit(9)
        except BaseException:os._exit(8)
    os.close(wfd);waited=False
    try:
        need(bool(select.select([rfd],[],[],30)[0]) and os.read(rfd,1)==b'R','r26i_death_checkpoint')
        lp=root/LOCK;st=lp.stat()
        try:
            with r26._locked(root,blocking=False):raise ValueError('r26i_death_overlap')
        except BlockingIOError:pass
        os.kill(pid,signal.SIGKILL);_,status=os.waitpid(pid,0);waited=True
        need(os.WIFSIGNALED(status) and os.WTERMSIG(status)==signal.SIGKILL,'r26i_death_signal')
        i=ORDER.index(surface)
        before={k:expected[k] for k in ORDER[:i]}
        before[surface]=expected[surface][:len(expected[surface])//2]
        need({p.name:p.read_bytes() for p in root.iterdir()}=={**before,LOCK:b''},
             'r26i_death_exact_prefix')
        recovered=public(root,repair=True)
        after=lp.stat()
        need(recovered['recovered_missing_suffix'] is True and recovered['live_reobserved'] is True and
             recovered['native_promotion']=='HOLD' and target_exact(root,expected) and
             (st.st_dev,st.st_ino)==(after.st_dev,after.st_ino) and
             all((root/k).read_bytes().startswith(v) for k,v in before.items()),'r26i_death_recovery')
        return dict(surface=surface,actual_sigkill=True,excluded_while_alive=True,
                    same_inode=True,exact_prefix_retained=True,public_live_recovery=True,**FLAGS)
    finally:
        os.close(rfd)
        if not waited:
            try:os.kill(pid,signal.SIGKILL)
            except ProcessLookupError:pass
            os.waitpid(pid,0)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r26 as r26
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import store_commit_digest
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
    s=e/'reassembly-v9-r21-strict-native-recovery-r26'
    parent=e/'reassembly-v9-r21-native-store-connection-r25-independent'
    sb,sr=fixed(s,R26_PIN,SANDBOX,252)
    rb,pr=fixed(parent,R25_PIN,'SCOPED_REASSEMBLY_V9_R21_R25_INDEPENDENT_PASS',242)
    normal=s/'r21-r26-normal';pn=parent/'r21-r25-independent-normal'
    scope=('legacy_store_integrated','canonical_mission_kernel_repaired','general_global_latest_proven',
           'native_cycle4_activated','new_native_mission_event_issued','new_native_learn_receipt_issued',
           'full_integration','formal_descent','active_now',*FLAGS)
    need(sr['tested_head']=='8fd4581c4ad9ff3a783533ca17a6f3b9467aecdf' and
         sr['run_id']=='48438188651' and sr['R25_independent_receipt_sha256']==R25_PIN and
         sr['independent_runner_certified'] is False and sr['normal_optimized_exact'] is True and
         pr['independent_runner_certified'] is True and all(sr[k] is False for k in scope),
         'r26i_scope')
    need(inventory(normal)==inventory(s/'r21-r26-optimized') and
         inventory(pn)==inventory(parent/'r21-r25-independent-optimized') and
         inventory(normal/'parent-replay')==inventory(pn),'r26i_fixed_replay')
    ab=(pn/'reconstruction-audit.json').read_bytes()
    audit={x['plan_pin']:x for x in json.loads(ab)}
    connections={x['plan_pin']:x['connection'] for x in json.loads((pn/'replay/connection-audit.json').read_bytes())}
    baseline={x['plan_pin']:x for x in json.loads((normal/'native-recovery-audit.json').read_bytes())}
    need(len(audit)==len(connections)==len(baseline)==12 and set(audit)==set(connections)==set(baseline),'r26i_domain')
    out.mkdir(parents=True,exist_ok=False);rows=[];faults=[];suffixes=[];deaths=[];post=[];limits=[]
    def hook(r24b,store,native_root,args,p):
        boundary,bridge,live,ticket,directory,record_pin=args
        a=audit[p];con=connections[p]
        need(a['binding']==bridge.pin and a['connection_pin']==h(raw(con)) and
             con['candidate_plan_pin']==p and con['native_promotion']=='HOLD','r26i_connection_pin')
        with current(bridge.owner,bridge.port):
            parent_live=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        w=json.loads(parent_live['witness'])
        need(h(parent_live['witness'])==r16.R12_WITNESS==con['native_witness_pin'],'r26i_witness')
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        initial=json.loads((native_root/'genesis.json').read_bytes())['initial_cycle_state']
        state=initial;previous=None;history=w['mission_commits']
        need(len(history)==13 and initial['event_count']==0 and
             not nk.validate_mission_cycle_state(initial,contract,mission),'r26i_genesis')
        for row in history:
            need(row['mission_cycle_store_commit_digest']==store_commit_digest(row) and
                 row['source_state_digest']==state['mission_cycle_state_digest'] and
                 row['event_digest']==row['event']['mission_cycle_event_digest'] and
                 row['mission_id']==contract['mission_id'] and
                 row['contract_digest']==contract['mission_contract_digest'],'r26i_chain')
            res=nk.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],
                                            cycle_state=state,event=row['event'])
            need(res['status']=='APPLIED' and res['result_state_digest']==row['result_state_digest'] and
                 raw(res['mission_usage_delta'])==raw(row['mission_usage_delta']),'r26i_usage')
            previous=state;state=res['result_state']
        need(raw(state)==raw(w['mission_snapshot']) and state['cycle_index']==2 and
             state['event_count']==13 and state['current_phase']=='plan','r26i_endpoint')
        data={'genesis.json':pretty(dict(contract_digest=contract['mission_contract_digest'],
                 mission_id=contract['mission_id'],mission_state=mission,initial_cycle_state=initial)),
              'cycle-ledger.jsonl':b''.join(raw(x) for x in history),'snapshot.json':pretty(state)}
        for name,key in (('genesis.json','native_genesis_pin'),('cycle-ledger.jsonl','native_ledger_pin'),
                         ('snapshot.json','native_snapshot_pin')):
            need(h(data[name])==a[key] and (native_root/name).read_bytes()==data[name],'r26i_native_bytes')
        def marker(connection):
            return raw(dict(schema=SCHEMA,receipt_pin=R25_PIN,connection_pin=h(raw(connection)),
                candidate_plan_pin=connection['candidate_plan_pin'],scope_pin=connection['scope_pin'],
                witness_pin=connection['native_witness_pin'],surfaces={k:h(v) for k,v in data.items()},
                native_cycle_index=2,native_event_count=13,native_promotion='HOLD',**FLAGS))
        expected={ORDER[0]:marker(con),**data};pins={k:h(v) for k,v in expected.items()}
        need(baseline[p]==dict(plan_pin=p,history=13,exact=True,live_reobserved=True,
                              anchor_pin=pins[ORDER[0]],surface_pins=pins,**FLAGS),'r26i_expected_audit')
        base=(inventory(native_root),inventory(store.root.parent),inventory(directory))
        def public(target,repair=False,receipt=rb,audit_bytes=ab,source=native_root,call_args=args):
            return r26.recover(receipt,audit_bytes,r24b,store,source,target,*call_args,repair=repair)
        result_expected=dict(schema=SCHEMA,anchor_pin=pins[ORDER[0]],surface_pins=pins,
            recovered_missing_suffix=True,exact_endpoint=True,live_reobserved=True,native_cycle_index=2,
            native_event_count=13,native_promotion='HOLD',native_store_integrated=False,active_now=False,**FLAGS)
        with TemporaryDirectory(prefix='r26i-boundary-') as tmp:
            d=Path(tmp)
            def blank(name):
                root=d/name;root.mkdir();(root/LOCK).touch();return root
            def full(root):
                for k,v in expected.items():(root/k).write_bytes(v)
            # Independent positive test through public API, rotating all four surfaces.
            root=blank('public-prefix');i=len(rows)%4;surface=ORDER[i]
            before={k:expected[k] for k in ORDER[:i]}
            before[surface]=expected[surface][:len(expected[surface])//3]
            for k,v in before.items():(root/k).write_bytes(v)
            need(public(root,repair=True)==result_expected and target_exact(root,expected) and
                 all((root/k).read_bytes().startswith(v) for k,v in before.items()),'r26i_public_prefix')
            need(public(root)==dict(result_expected,recovered_missing_suffix=False),'r26i_public_idempotence')
            suffixes.append(dict(plan_pin=p,surface=surface,exact=True,public_live_recovery=True,**FLAGS))
            def deny(case,target,reason,fn):
                before=inventory(d);source_before=(inventory(native_root),inventory(store.root.parent),inventory(directory))
                try:fn()
                except ValueError as ex:need(reason in str(ex),'r26i_wrong_refusal:'+case+':'+str(ex))
                else:raise ValueError('r26i_fail_open:'+case)
                need(inventory(d)==before and (inventory(native_root),inventory(store.root.parent),inventory(directory))==source_before,
                     'r26i_refusal_mutation:'+case)
                faults.append(dict(plan_pin=p,case=case,reason=reason,unchanged=True,**FLAGS))
            target=blank('deny')
            deny('receipt',target,'r26_R25_receipt',lambda:public(target,True,receipt=rb+b' '))
            deny('audit',target,'r26_R25_audit_pin',lambda:public(target,True,audit_bytes=ab+b' '))
            stale=(r21.Boundary(boundary._cert),*args[1:])
            deny('stale_boundary',target,'r21_stale_or_wrong_live_ticket',lambda:public(target,True,call_args=stale))
            deny('source_alias',native_root,'r26_target_alias',lambda:public(native_root,True))
            for name,reason in (('genesis.json','r26_exact_source:genesis.json'),
                                ('cycle-ledger.jsonl','r26_connection'),('snapshot.json','r26_connection')):
                source=d/('source-'+name);shutil.copytree(native_root,source)
                f=source/name;f.write_bytes(f.read_bytes()+b' ' if name!='cycle-ledger.jsonl' else b' '+f.read_bytes())
                deny('source_whitespace_'+name,target,reason,lambda:public(target,True,source=source))
            false=d/'source-false-usage';shutil.copytree(native_root,false)
            forged=json.loads(raw(history));forged[-1]['mission_usage_delta']['cost']=123.0
            forged[-1]['mission_cycle_store_commit_digest']=store_commit_digest(forged[-1])
            (false/'cycle-ledger.jsonl').write_bytes(b''.join(raw(x) for x in forged))
            deny('source_forged_usage',target,'r25_native_exact_history',lambda:public(target,True,source=false))
            symlink=blank('symlink');external=d/'external';external.write_bytes(expected[ORDER[0]])
            (symlink/ORDER[0]).symlink_to(external)
            deny('symlink',symlink,'r26_file_open',lambda:public(symlink,True))
            hard=blank('hardlink');os.link(external,hard/ORDER[0])
            deny('hardlink',hard,'r26_file_identity',lambda:public(hard,True))
            other=blank('other-scope');other_con=connections[next(k for k in sorted(connections) if k!=p)]
            (other/ORDER[0]).write_bytes(marker(other_con))
            deny('other_scope',other,'r26_not_exact_prefix',lambda:public(other,True))
            rollback=blank('rollback');full(rollback)
            (rollback/'cycle-ledger.jsonl').write_bytes(b''.join(raw(x) for x in history[:-1]))
            (rollback/'snapshot.json').write_bytes(pretty(previous))
            deny('consistent_old_endpoint',rollback,'r26_order:snapshot.json',lambda:public(rollback,True))
            # Actual stale-boundary validation at the post-write check.
            # This is injection of a wrong boundary, not external revocation.
            late=blank('late');prepare=r26.prepare;calls=[]
            def late_check(*a,**kw):
                calls.append(1)
                if len(calls)==2:
                    v=list(a);v[5]=stale[0];return prepare(*v,**kw)
                return prepare(*a,**kw)
            with patch.object(r26,'prepare',side_effect=late_check):
                try:public(late,True)
                except ValueError as ex:need('r21_stale_or_wrong_live_ticket' in str(ex),'r26i_late_reason:'+str(ex))
                else:raise ValueError('r26i_late_fail_open')
            need(len(calls)==2 and target_exact(late,expected),'r26i_late_durable_bytes')
            need(public(late)==dict(result_expected,recovered_missing_suffix=False),'r26i_late_reobserve')
            post.append(dict(plan_pin=p,actual_gate_rejected=True,injected_stale_boundary=True,
                durable_bytes_retained=True,valid_reobservation=True,rollback_claimed=False,**FLAGS))
            # Known boundary: the stable lock can be created before eligibility
            # fails. No mission payload is written. Record, do not call it pure.
            fresh=d/'fresh-refusal';fresh.mkdir()
            try:public(fresh,True,receipt=rb+b' ')
            except ValueError as ex:need('r26_R25_receipt' in str(ex),'r26i_fresh_reason')
            else:raise ValueError('r26i_fresh_fail_open')
            need({x.name:x.read_bytes() for x in fresh.iterdir()}=={LOCK:b''},'r26i_fresh_lock_effect')
            limits.append(dict(plan_pin=p,refused=True,lock_created=True,mission_payload_written=False,
                               refusal_is_side_effect_free=False,**FLAGS))
            if len(deaths)<3:
                surf=(ORDER[0],ORDER[1],ORDER[3])[len(deaths)]
                deaths.append(dict(plan_pin=p,**actual_death(d/'death',expected,surf,r26,public)))
        need(base==(inventory(native_root),inventory(store.root.parent),inventory(directory)),'r26i_source_mutation')
        rows.append(dict(plan_pin=p,history=13,independently_replayed=True,surface_pins=pins,
                         current_eligibility_reobserved=True,**FLAGS))
    src=c/'integration/probe_strict_native_recovery_v9_r21_r26.py'
    original=src.read_bytes();code=original.decode()
    anchor="        expected=r26.prepare(*liveargs)\n"
    need(code.count(anchor)==1,'r26i_unique_hook')
    code=code.replace(anchor,'        r26i_hook(r24b,store,native_root,args,p)\n'+anchor)
    env=dict(__name__='r26i_parent',__file__=str(src),r26i_hook=hook)
    exec(compile(code,str(src),'exec'),env)
    replay=out/'replay';env['run'](repo,replay)
    need(src.read_bytes()==original and inventory(replay)==inventory(normal),'r26i_exact_R26_live_replay')
    need(len(rows)==12 and {x['plan_pin'] for x in rows}==set(baseline) and
         sum(x['history'] for x in rows)==156 and len(suffixes)==12 and
         Counter(x['surface'] for x in suffixes)=={k:3 for k in ORDER} and
         len(faults)==144 and len(Counter(x['case'] for x in faults))==12 and
         set(Counter(x['case'] for x in faults).values())=={12} and
         len(post)==len(limits)==12 and len(deaths)==3,'r26i_result_domain')
    for name,data in (('independent-reconstruction',rows),('public-prefix-recovery',suffixes),
                      ('additional-refusals',faults),('post-write-qualification',post),
                      ('prequalification-lock-limit',limits),('additional-process-deaths',deaths)):
        (out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,sandbox_files_rehashed=252,parent_independent_files_rehashed=242,
        independent_recoveries=12,historical_commits_replayed=156,retained_prefix_recoveries=144,
        additional_public_prefix_recoveries=12,retained_refusals=480,additional_public_refusals=144,
        post_write_qualification_refusals=12,prequalification_lock_side_effects=12,
        retained_process_deaths=3,additional_process_deaths=3,exact_live_replay=True,
        fixed_endpoint_only=True,cooperating_writers_only=True,power_loss_safety_proven=False,
        legacy_mixed_writer_safety_proven=False,refusal_is_side_effect_free=False,
        **{k:False for k in scope})
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
