"""R26 historical Native recovery and actual process-death sandbox.
The fixed R25 independent experiment is replayed without source mutation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from hashlib import sha256
from collections import Counter
import json,os,select,signal,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R26_STRICT_NATIVE_RECOVERY_SANDBOX_PASS'
def need(ok,reason):
    if not ok:raise ValueError(reason)
def h(b):return sha256(b).hexdigest()
def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def death(root,expected,r26):
    """Kill the real lock holder after a durable torn ledger prefix."""
    root.mkdir()
    rfd,wfd=os.pipe();pid=os.fork()
    if pid==0:
        os.close(rfd)
        try:
            real=r26._append
            def cut(d,n,old,extra):
                if n=='cycle-ledger.jsonl':
                    real(d,n,old,extra[:len(extra)//2])
                    os.write(wfd,b'R');signal.pause()
                else:real(d,n,old,extra)
            with r26._locked(root),patch.object(r26,'_append',side_effect=cut):
                r26._restore(root,expected,True)
            os._exit(9)
        except BaseException:os._exit(8)
    os.close(wfd);waited=False
    try:
        need(bool(select.select([rfd],[],[],30)[0]) and os.read(rfd,1)==b'R','r26_death_checkpoint')
        lp=root/'.mission-cycle.lock';before=lp.stat()
        try:
            with r26._locked(root,blocking=False):raise ValueError('r26_death_overlap')
        except BlockingIOError:pass
        os.kill(pid,signal.SIGKILL);_,status=os.waitpid(pid,0);waited=True
        need(os.WIFSIGNALED(status) and os.WTERMSIG(status)==signal.SIGKILL,'r26_death_status')
        ledger=root/'cycle-ledger.jsonl'
        need(ledger.read_bytes()==expected[ledger.name][:len(expected[ledger.name])//2]
             and not (root/'snapshot.json').exists(),'r26_death_prefix')
        with r26._locked(root):
            after=lp.stat()
            need((before.st_dev,before.st_ino)==(after.st_dev,after.st_ino),'r26_death_inode')
            need(r26._restore(root,expected,True),'r26_death_recovered')
            need(not r26._restore(root,expected,False),'r26_death_exact')
        return dict(actual_sigkill=True,excluded_while_alive=True,same_inode=True,
                    exact_prefix_retained=True,exact_endpoint=True)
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
    from runtime import kuuos_autonomous_mission_cycle_types_v0_21 as nt
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,FLAGS
    parent=e/'reassembly-v9-r21-native-store-connection-r25-independent'
    normal=parent/'r21-r25-independent-normal'
    rb=(parent/'receipt.json').read_bytes();ab=(normal/r26.AUDIT).read_bytes()
    rows=r26.receipt(rb,ab);f=inventory(parent);del f['receipt.json']
    need(len(f)==242 and f==json.loads(rb)['files'],'r26_parent_inventory')
    need(inventory(normal)==inventory(parent/'r21-r25-independent-optimized'),'r26_parent_modes')
    out.mkdir(parents=True,exist_ok=False);accepted=[];prefixes=[];refusals=[];deaths=[]
    def hook(r24b,store,native_root,args,p):
        boundary,bridge,live,ticket,directory,record_pin=args
        liveargs=(rb,ab,r24b,store,native_root,boundary,bridge,live,ticket,directory,record_pin)
        original=(inventory(native_root),inventory(store.root.parent),inventory(directory))
        expected=r26.prepare(*liveargs)
        need(p in rows and all(h(expected[k])==rows[p][v] for k,v in (
            ('genesis.json','native_genesis_pin'),('cycle-ledger.jsonl','native_ledger_pin'),
            ('snapshot.json','native_snapshot_pin'))),'r26_expected_audit')
        with TemporaryDirectory(prefix='r26-recovery-') as t:
            tmp=Path(t);target=tmp/'live';target.mkdir()
            def public(repair=False):
                return r26.recover(rb,ab,r24b,store,native_root,target,*args,repair=repair)
            first=public(True)
            need(first['exact_endpoint'] is True and first['live_reobserved'] is True and
                 first['recovered_missing_suffix'] is True and first['native_promotion']=='HOLD' and
                 all(first[k] is False for k in FLAGS),'r26_live_recovery')
            stable=inventory(target)
            need(public()==dict(first,recovered_missing_suffix=False) and inventory(target)==stable,
                 'r26_live_repeat')
            # Every surface, including marker and snapshot, is interrupted at
            # zero, interior and final-minus-one exact bytes.
            for i,name in enumerate(r26.ORDER):
                full=expected[name]
                for j,cut in enumerate((0,len(full)//2,len(full)-1)):
                    root=tmp/f'prefix-{i}-{j}';root.mkdir()
                    for prev in r26.ORDER[:i]:(root/prev).write_bytes(expected[prev])
                    (root/name).write_bytes(full[:cut])
                    with r26._locked(root):
                        need(r26._restore(root,expected,True),'r26_prefix_repair')
                        need(not r26._restore(root,expected,False),'r26_prefix_repeat')
                    need(all((root/k).read_bytes()==v for k,v in expected.items()),'r26_prefix_bytes')
                    prefixes.append(dict(plan_pin=p,surface=name,cut=cut,exact=True))
            def deny(case,change,reason,repair=True):
                root=tmp/case;root.mkdir()
                # Establish a known stable lock before measuring mutation.
                with r26._locked(root):
                    change(root)
                    before=inventory(root)
                    try:r26._restore(root,expected,repair)
                    except r26.RecoveryHold as ex:need(reason in str(ex),'r26_wrong_refusal:'+case+':'+str(ex))
                    else:raise ValueError('r26_fail_open:'+case)
                    need(inventory(root)==before,'r26_refusal_mutation:'+case)
                refusals.append(dict(plan_pin=p,case=case,reason=reason,unchanged=True))
            def fullcopy(root):
                for k,v in expected.items():(root/k).write_bytes(v)
            def alter(root,name,data):
                fullcopy(root);(root/name).write_bytes(data)
            def order(root):(root/'genesis.json').write_bytes(expected['genesis.json'])
            def absent_ledger(root):
                fullcopy(root);(root/'cycle-ledger.jsonl').unlink()
            def unknown(root):(root/'unrecognized').write_bytes(b'x')
            def wrong_usage(root):
                commits=[json.loads(x) for x in expected['cycle-ledger.jsonl'].splitlines()]
                commits[-1]['mission_usage_delta']['cost']=123.0
                commits[-1]['mission_cycle_store_commit_digest']=nt.store_commit_digest(commits[-1])
                alter(root,'cycle-ledger.jsonl',b''.join(raw(x) for x in commits))
            def rollback(root):
                ledger=expected['cycle-ledger.jsonl']
                fullcopy(root);(root/'cycle-ledger.jsonl').write_bytes(b''.join(ledger.splitlines(keepends=True)[:-1]))
                (root/'snapshot.json').write_bytes(r26.pretty(json.loads(expected['genesis.json'])['initial_cycle_state']))
            deny('marker_missing',order,'r26_order')
            deny('ledger_missing_with_snapshot',absent_ledger,'r26_order')
            deny('unexpected_file',unknown,'r26_unknown_target')
            deny('marker_altered',lambda d:alter(d,r26.MARKER,b'!'+expected[r26.MARKER][1:]),'r26_not_exact_prefix')
            deny('genesis_whitespace',lambda d:alter(d,'genesis.json',expected['genesis.json']+b' '),'r26_file_identity')
            deny('ledger_whitespace',lambda d:alter(d,'cycle-ledger.jsonl',b' '+expected['cycle-ledger.jsonl']),'r26_file_identity')
            deny('snapshot_whitespace',lambda d:alter(d,'snapshot.json',expected['snapshot.json']+b' '),'r26_file_identity')
            deny('usage_delta_forgery',wrong_usage,'r26_')
            deny('consistent_rollback_not_terminal',rollback,'r26_order')
            deny('partial_read_only',lambda d:(d/r26.MARKER).write_bytes(expected[r26.MARKER][:8]),
                 'r26_incomplete_endpoint',False)
            if len(deaths)<3:deaths.append(dict(plan_pin=p,**death(tmp/'death',expected,r26)))
        need(original==(inventory(native_root),inventory(store.root.parent),inventory(directory)),
             'r26_live_sources_unchanged')
        accepted.append(dict(plan_pin=p,history=13,exact=True,live_reobserved=True,
                             anchor_pin=first['anchor_pin'],surface_pins=first['surface_pins'],**FLAGS))
    src=c/'integration/reconcile_native_store_connection_v9_r21_r25_independent.py'
    original=src.read_bytes();code=original.decode()
    anchor="        audits.append(dict(plan_pin=p,mode=mode,phase=phase,binding=bridge.pin,\n"
    need(code.count(anchor)==1,'r26_unique_hook')
    code=code.replace(anchor,'        r26_hook(rb,store,root,args,p)\n'+anchor)
    env=dict(__name__='r26_parent_replay',__file__=str(src),r26_hook=hook)
    exec(compile(code,str(src),'exec'),env)
    replay=out/'parent-replay';env['run'](repo,replay)
    need(src.read_bytes()==original and inventory(replay)==inventory(normal),'r26_R25_exact_replay')
    need(len(accepted)==len({x['plan_pin'] for x in accepted})==12 and
         {x['plan_pin'] for x in accepted}==set(rows) and len(prefixes)==144 and
         Counter(x['surface'] for x in prefixes)=={k:36 for k in r26.ORDER} and
         len(refusals)==120 and len(Counter(x['case'] for x in refusals))==10 and
         set(Counter(x['case'] for x in refusals).values())=={12} and len(deaths)==3,'r26_domain')
    for name,data in (('native-recovery-audit',accepted),('prefix-recovery',prefixes),
                      ('additional-refusals',refusals),('actual-process-deaths',deaths)):
        (out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,parent_files_rehashed=242,exact_R25_live_replay=True,
        live_native_recoveries=12,historical_commits_replayed=156,exact_prefix_recoveries=144,
        additional_refusals=120,actual_process_deaths=3,retained_R25_and_R24_refusals=360,
        retained_native_byte_counterexamples=24,retained_legacy_usage_counterexamples=12,
        retained_legacy_prefix_counterexamples=12,retained_legacy_split_lock_counterexamples=3,
        fixed_endpoint_only=True,cooperating_writers_only=True,
        legacy_store_integrated=False,canonical_mission_kernel_repaired=False,
        general_global_latest_proven=False,native_cycle4_activated=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        full_integration=False,formal_descent=False,active_now=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
