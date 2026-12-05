"""Exercise the scoped lifecycle using real historical fixtures and R16 replay.
Keys, clock, lease identities and fault injections are synthetic research inputs.
"""
from __future__ import annotations
import argparse,json,sqlite3,subprocess,sys,tempfile,traceback
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from copy import deepcopy
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
sys.path.append(str(Path(__file__).resolve().parent.parent/'r18'))
import recovery as r
from lifecycle_r2 import Ledger,ROLES,KEY_ROLES,tag

def run(repo,out):
    b=r.run(repo);root=r.h(r.seal(b))
    (out/'basis.json').write_bytes(r.seal(b)+b'\n')
    keys={k:bytes.fromhex(r.h(('r18 fixture '+k).encode())) for k in KEY_ROLES}
    now=[100];rows=[]
    def emit(name,fn):
        try:detail=fn();row=dict(name=name,ok=True,detail=detail)
        except Exception as e:row=dict(name=name,ok=False,error=str(e),traceback=traceback.format_exc())
        rows.append(row);print(json.dumps(row,sort_keys=True),flush=True)
    def need(ok,reason):r.require(ok,reason)
    def reject(fn,needle):
        try:fn()
        except (ValueError,sqlite3.IntegrityError) as e:
            need(needle in str(e),'unexpected_rejection:'+str(e))
            return {'reason':str(e)}
        raise AssertionError('missing_rejection:'+needle)
    with tempfile.TemporaryDirectory(prefix='kuuos-r18-ledger-') as tmp:
        path=Path(tmp)/'lifecycle.sqlite'
        store=Ledger(path,b,keys,lambda:now[0],expected_basis=root)
        def prepare(op,data,ttl=30):
            raw=store.request(op,data,now[0]+ttl)
            return raw,tag(keys[ROLES[op]],raw)
        def submit(op,data,ttl=30):
            now[0]+=1
            env=prepare(op,data,ttl);q=store.submit(*env)
            need(q['status']=='COMMITTED','not_committed:'+op)
            return q,env
        def denied(op,data,needle):
            return reject(lambda:store.submit(*prepare(op,data)),needle)
        def phase():return store.view()['state']['phase']
        entry=b['successor_entries'][0];old=b['old_targets'][0]
        emit('three-legacy-ingress-obligations-plus-two-probes',lambda:dict(cases=b['prefix_cases'],total=len(b['prefix_cases'])))
        emit('source-recovery-components-verified',lambda:dict(components=b['components'],count=len(b['components'])))
        emit('wrong-trusted-basis-rejected',lambda:reject(lambda:Ledger(Path(tmp)/'bad.sqlite',b,keys,lambda:now[0],expected_basis='0'*64),'trusted_basis_mismatch'))
        emit('unverified-component-rejected',lambda:denied('HARVEST',{'component':dict(b['components'][0],component_id='forged')},'unverified_component'))
        emit('role-substitution-rejected',lambda:reject(lambda:store.submit(prepare('HARVEST',{'component':b['components'][0]})[0],
            tag(keys['operator'],prepare('HARVEST',{'component':b['components'][0]})[0])),'role_authentication'))
        saved={}
        def harvest():
            q,e=submit('HARVEST',{'component':b['components'][0]});saved['harvest']=e
            need(not q['state']['successor_selected'],'harvest_granted_authority')
            return {'phase':q['state']['phase'],'recovered':1,'successor_selected':False}
        emit('autophagy-does-not-activate',harvest)
        emit('duplicate-harvest-rejected',lambda:denied('HARVEST',{'component':b['components'][0]},'component_already_harvested'))
        emit('successor-not-selected-before-close',lambda:reject(lambda:store.select_successor(entry),'successor_not_selected'))
        emit('old-work-lease-recorded',lambda:dict(leases=submit('LEASE',{'lease':'work1','module':old})[0]['state']['leases']))
        def fade():
            q,e=submit('FADE',{});saved['fade']=e
            need(q['state']['phase']=='FADE' and 'work1' in q['state']['leases'],'fade_lost_work')
            return {'phase':q['state']['phase'],'remaining_work':1}
        emit('fade-closes-ingress-not-existing-work',fade)
        emit('new-old-lease-after-fade-rejected',lambda:denied('LEASE',{'lease':'work2','module':old},'old_ingress_closed'))
        emit('dependency-and-quiescence-gate',lambda:denied('REVIEW',{'basis':root},'dependency_or_quiescence_unresolved'))
        emit('drain-existing-work',lambda:dict(leases=submit('RELEASE',{'lease':'work1'})[0]['state']['leases']))
        emit('consumed-lease-not-reused',lambda:denied('LEASE',{'lease':'work1','module':old},'lease_identity'))
        emit('unrecovered-components-block-review',lambda:denied('REVIEW',{'basis':root},'autophagy_not_complete'))
        def finish_harvest():
            for c in b['components'][1:]:submit('HARVEST',{'component':c})
            q=store.view()['state'];need(q['components']==b['components'],'recovery_image')
            return {'recovered':len(q['components']),'old_authority_transferred':False}
        emit('all-three-components-recovered',finish_harvest)
        emit('approval-without-review-rejected',lambda:denied('APPROVE',{'review':'0'*64},'review_or_approval_missing'))
        def expire_approval():
            q,_=submit('REVIEW',{'basis':root},ttl=10);review=q['state']['review']['receipt']
            q,_=submit('APPROVE',{'review':review},ttl=2);ap=q['state']['approval']
            now[0]=ap['expires']
            return denied('CLOSE',{'approval':ap['receipt']},'approval_expired')
        emit('expired-approval-does-not-close',expire_approval)
        def contend():
            q,_=submit('REVIEW',{'basis':root},ttl=100);review=q['state']['review']['receipt']
            requests=[prepare('APPROVE',{'review':review},ttl=i) for i in (50,60)]
            def worker(env):
                try:return store.submit(*env)['status']
                except ValueError as e:return str(e)
            with ThreadPoolExecutor(max_workers=2) as pool:results=list(pool.map(worker,requests))
            need(sorted(results)==['COMMITTED','stale_parent'],'atomic_approval_competition')
            return {'committed':1,'stale':1,'fresh_review':review}
        emit('fresh-review-after-expiry-and-atomic-approval',contend)
        def close():
            q=store.view()['state'];ap=q['approval']['receipt']
            z,e=submit('CLOSE',{'approval':ap});saved['close']=e
            need(z['state']['phase']=='QUARANTINE' and z['state']['successor_selected'],'closure_phase')
            need(store.select_successor(entry)['execution_permission'] is False,'unexpected_authority')
            return {'phase':z['state']['phase'],'selected':entry,'old_leases':0}
        emit('separate-executor-closes-and-selects-successor',close)
        emit('grave-before-observation-rejected',lambda:denied('GRAVE',{'observation':'0'*64},'stable_observation_required'))
        emit('closed-old-entry-not-selected',lambda:reject(lambda:store.select_successor(old),'entry_not_in_successor_profile'))
        def observation(checks,at):
            return dict(basis=root,old_ingress_closed=True,successor_entry=entry,successor_checks=checks,
                source_bytes_retained=True,old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=at)
        def alert():
            now[0]+=1
            o=observation(dict(expected_cases=23,passed_cases=22,summary_status='BLOCKED',artifact_sha256='0'*64),now[0])
            q,_=submit('OBSERVE',{'observation':o})
            need(q['state']['phase']=='ALERT' and not q['state']['successor_selected'],'alert_did_not_suspend')
            reject(lambda:store.select_successor(entry),'successor_not_selected')
            denied('LEASE',{'lease':'new-after-alert','module':old},'old_ingress_closed')
            denied('GRAVE',{'observation':q['state']['observations'][-1]['receipt']},'stable_observation_required')
            return {'phase':'ALERT','fault_injection':True,'old_resurrected':False,'successor_selected':False}
        emit('fault-injection-alert-never-resurrects-old',alert)
        def reobserve():
            # This actual child process is only an offline diagnostic. The
            # test consumes no host or repository mutation authority.
            pick=store.select_diagnostic(entry);need(pick['diagnostic_only'],'not_diagnostic')
            need(r.blob(repo,entry['path'],entry['commit'])==entry,'entry_source_changed')
            result=subprocess.run([sys.executable,'-I','-B',str(repo/entry['path']),'--repo',str(repo),
                '--run-original-fixtures'],capture_output=True,timeout=600)
            raw=result.stdout;(out/'post-closure-generation.jsonl').write_bytes(raw)
            (out/'post-closure-stderr.log').write_bytes(result.stderr)
            need(result.returncode==0,'successor_diagnostic_failed:'+result.stderr.decode(errors='replace')[-2000:])
            records=[json.loads(x) for x in raw.splitlines()];cases,summary=records[:-1],records[-1]
            checks=dict(expected_cases=23,passed_cases=sum(x['ok'] is True and x['status']==x['expected'] for x in cases),
                summary_status=summary['status'],artifact_sha256=r.h(raw))
            need(len(cases)==23 and checks['passed_cases']==23 and checks['artifact_sha256']==b['certified_generation_case_log_sha256'],
                'successor_diagnostic_not_exact')
            need(summary['dependency_boundary']==b['dependency_boundary'],'post_close_import_boundary')
            need(all(r.blob(repo,x['path'],x['commit'])==x for x in b['old_targets']+b['successor_sources']),'retained_bytes_changed')
            denied('LEASE',{'lease':'new-after-close','module':old},'old_ingress_closed')
            now[0]+=1;o=observation(checks,now[0]);q,e=submit('OBSERVE',{'observation':o},ttl=30)
            need(q['state']['phase']=='OBSERVED' and q['state']['successor_selected'],'observation_did_not_recover')
            saved['observation']=e
            return {'phase':'OBSERVED','actual_post_close_cases':23,'source_log_sha256':checks['artifact_sha256'],
                'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0}
        emit('actual-successor-replay-after-quarantine-and-alert',reobserve)
        def grave():
            v=store.view()['state'];q,e=submit('GRAVE',{'observation':v['observations'][-1]['receipt']});saved['grave']=e
            need(q['state']['phase']=='GRAVE' and q['state']['successor_selected'],'grave_phase')
            m=store.memorial();need(m['retired']==b['old_targets'] and m['recovered']==b['components'] and
                m['legacy_prefix_evidence']==b['prefix_cases'] and m['observations'][0]['stable'] is False and
                m['observations'][1]['stable'] is True and m['non_resurrection'] and not m['repository_deleted'],'memorial_image')
            return {'phase':'GRAVE','retired_scope_paths':len(m['retired']),'recovered_parts':len(m['recovered']),'historical_prefix_records':len(m['legacy_prefix_evidence'])}
        emit('terminal-grave-and-read-only-memorial',grave)
        def terminal():
            before=store.view()
            denied('FADE',{},'fade_phase');denied('LEASE',{'lease':'resurrect','module':old},'old_ingress_closed')
            denied('HARVEST',{'component':b['components'][0]},'harvest_phase')
            reject(lambda:store.select_successor(old),'entry_not_in_successor_profile')
            need(store.view()==before,'terminal_state_changed')
            return {'old_resurrected':False,'terminal':True}
        emit('no-resurrection-or-authority-transfer',terminal)
        def reopen():
            before=store.view()
            reopened=Ledger(path,b,keys,lambda:now[0],expected_basis=root)
            need(reopened.view(expected_tip=before['tip'])==before,'recovery_failed')
            for name in ('harvest','fade','close','observation','grave'):
                q=reopened.submit(*saved[name]);need(q['status']=='REPLAYED' and q['state']==before['state'],'replay_changed_terminal')
            m=reopened.memorial();m['retired'].clear()
            need(reopened.memorial()['retired']==b['old_targets'],'memorial_mutated')
            return {'replayed':5,'phase':before['state']['phase'],'tip':before['tip']}
        emit('restart-historical-replay-and-memorial-isolation',reopen)
        def archive():
            with store.tx() as c:
                data=[dict(seq=n,ref=ref,body=json.loads(raw),tag=sig,accepted_at=at,acceptance_tag=at_sig)
                    for n,ref,raw,sig,at,at_sig in c.execute('SELECT * FROM journal ORDER BY seq')]
            (out/'journal.jsonl').write_bytes(b''.join(r.seal(x)+b'\n' for x in data))
            (out/'memorial.json').write_bytes(r.seal(store.memorial())+b'\n')
            need(all(r.blob(repo,x['path'],x['commit'])==x for x in b['old_targets']),'old_files_changed')
            return {'journal_rows':len(data),'history_preserved':True,'new_execution_authority':False}
        emit('preserve-archive-and-provenance',archive)
        def tamper():
            v=store.view();backup=Path(tmp)/'tamper.sqlite'
            with closing(sqlite3.connect(path)) as src,closing(sqlite3.connect(backup)) as dst:src.backup(dst)
            with closing(sqlite3.connect(backup)) as c,c:
                try:c.execute('DELETE FROM journal WHERE seq=1')
                except sqlite3.IntegrityError:pass
                else:raise AssertionError('journal_delete_allowed')
                c.execute('DROP TRIGGER no_delete_journal')
                c.execute('DELETE FROM journal WHERE seq=(SELECT max(seq) FROM journal)')
            shortened=Ledger(backup,b,keys,lambda:now[0],expected_basis=root)
            return reject(lambda:shortened.view(expected_tip=v['tip']),'external_checkpoint_mismatch')
        emit('append-only-and-external-tip-detect-tail-rollback',tamper)
        final=store.view()
        summary=dict(version='r18_lifecycle_sandbox_summary_v1',status='RUNTIME_CHECK_PASSED' if all(x['ok'] for x in rows) and final['state']['phase']=='GRAVE' else 'BLOCKED',
            tests=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],prefix_cases=len(b['prefix_cases']),legacy_obligations=3,
            recovered_components=len(final['state']['components']),final_phase=final['state']['phase'],
            scope=b['scope'],scoped_retired_paths=len(b['old_targets']) if final['state']['phase']=='GRAVE' else 0,
            canonical_grave_paths_added=0,production_retirement=False,old_schema_equivalence=b['old_schema_equivalence'],
            basis_sha256=root,terminal_tip=final['tip'],old_module_imports=r.assert_detached()['old_module_imports'],
            fixture_roles_only=True,production_authority=False,repository_deletion=False)
        (out/'cases.jsonl').write_bytes(b''.join(r.seal(x)+b'\n' for x in rows))
        (out/'summary.json').write_bytes(r.seal(summary)+b'\n')
        print(json.dumps(summary,sort_keys=True),flush=True)
        return summary
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    a.out.mkdir(parents=True,exist_ok=True)
    result=run(a.repo.resolve(),a.out.resolve());return 0 if result['status']=='RUNTIME_CHECK_PASSED' else 1
if __name__=='__main__':raise SystemExit(main())
