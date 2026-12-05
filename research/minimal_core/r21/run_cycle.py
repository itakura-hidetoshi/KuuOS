"""R21: second scoped retirement, with exact R18 historical replay and
post-close R20/R17/R18 diagnostics. No live migration or production authority.
"""
from __future__ import annotations
import argparse,json,sqlite3,subprocess,sys,tempfile,traceback
from pathlib import Path
from contextlib import closing
from copy import deepcopy
sys.path.insert(0,str(Path(__file__).resolve().parent))
from stage import fixed,sha,need,BASE

R18_RECORDS={
 'initial':('evidence/r18/r2-ci-47545807819-job-145754039391.json','05d35a9da8730048e48deb14a19aaa8009702615',50),
 'independent':('evidence/r18/independent-ci-47546533349-job-145756286042.json','27116c2c7626612919d37250f9f782e966533d2d',60)}
R16='3bbbe177c465c2dc7a41efd119032932b6b94de7'
R20='de2e0ef02e6796385525a1022ae70e06e6f84419'
PASS='RUNTIME_CHECK_PASSED'

def install(repo):
    shadow=repo/BASE/'r20_shadow'
    sys.path.insert(0,str(shadow))
    import recovery as r
    import lifecycle_r2 as old
    import lifecycle_r21 as new
    need(all(Path(x.__file__).resolve().parent==shadow for x in (r,old,new)),'wrong_staged_source')
    return shadow,r,old,new
def journal(store,r):
    with store.tx() as c:
        rows=[dict(seq=n,ref=ref,body=json.loads(raw),tag=sig,accepted_at=at,acceptance_tag=at_sig)
            for n,ref,raw,sig,at,at_sig in c.execute('SELECT * FROM journal ORDER BY seq')]
    return b''.join(r.seal(x)+b'\n' for x in rows)
def historical(repo,out,r,old,b,root,work):
    # These are the exact schedules observed in the two downloaded R18
    # artifact journals, not new admissions of a historical authority.
    # Exact journal AND memorial byte hashes must match pinned prior evidence.
    refs={};memorials={};receipts={}
    for label,(path,blob,winning_ttl) in R18_RECORDS.items():
        e=json.loads(fixed(repo,BASE/path,blob))
        need(e['summary']['basis_sha256']==root and sha(r.seal(b)+b'\n')==e['artifact']['member_sha256']['basis.json'],'historical_basis')
        keys={k:bytes.fromhex(r.h(('r18 fixture '+k).encode())) for k in old.KEY_ROLES}
        now=[100];db=old.Ledger(work/(label+'.sqlite'),b,keys,lambda:now[0],expected_basis=root)
        def event(op,data,at,expires):
            now[0]=at;raw=db.request(op,data,expires)
            sig=old.tag(keys[old.ROLES[op]],raw)
            q=db.submit(raw,sig);need(q['status']=='COMMITTED','historical_replay:'+op)
            return q,(raw,sig)
        c=b['components'];entry=b['successor_entries'][0]
        event('HARVEST',{'component':c[0]},101,131)
        event('LEASE',{'lease':'work1','module':b['old_targets'][0]},102,132)
        event('FADE',{},103,133);event('RELEASE',{'lease':'work1'},104,134)
        event('HARVEST',{'component':c[1]},105,135);event('HARVEST',{'component':c[2]},106,136)
        q,_=event('REVIEW',{'basis':root},107,117)
        event('APPROVE',{'review':q['state']['review']['receipt']},108,110)
        q,_=event('REVIEW',{'basis':root},111,211)
        q,_=event('APPROVE',{'review':q['state']['review']['receipt']},111,111+winning_ttl)
        event('CLOSE',{'approval':q['state']['approval']['receipt']},112,142)
        def obs(stable,at):
            return dict(basis=root,old_ingress_closed=True,successor_entry=entry,
                successor_checks=dict(expected_cases=23,passed_cases=23 if stable else 22,
                    summary_status=PASS if stable else 'BLOCKED',
                    artifact_sha256=b['certified_generation_case_log_sha256'] if stable else '0'*64),
                source_bytes_retained=True,old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=at)
        event('OBSERVE',{'observation':obs(False,113)},114,144)
        q,_=event('OBSERVE',{'observation':obs(True,115)},116,146)
        q,last=event('GRAVE',{'observation':q['state']['observations'][-1]['receipt']},117,147)
        image=journal(db,r);mem=db.memorial();mraw=r.seal(mem)+b'\n'
        need(q['state']['phase']=='GRAVE' and q['tip']==e['summary']['terminal_tip'] and
            sha(image)==e['artifact']['member_sha256']['journal.jsonl'] and sha(mraw)==e['artifact']['member_sha256']['memorial.json'],'historical_exact_archive:'+label)
        (out/('ancestor-'+label+'-journal.jsonl')).write_bytes(image)
        (out/('ancestor-'+label+'-memorial.json')).write_bytes(mraw)
        refs[label]=dict(evidence_blob=blob,terminal_tip=q['tip'],journal_sha256=sha(image),memorial_sha256=sha(mraw))
        memorials[label]=mem;receipts[label]=last
    need(refs['initial']['terminal_tip']!=refs['independent']['terminal_tip'],'historical_branches_collapsed')
    return refs,memorials,receipts

def build_basis(repo,out,shadow,r,old_basis,refs,memorials,selected):
    need(selected in refs,'explicit_ancestor_required')
    a=json.loads(fixed(repo,BASE/'evidence/r20/r1-ci-47548361266-job-145762066883.json','c4e444b3c8b1069e946bf8a2ba9ef2e1e0f5661d'))
    p=json.loads(fixed(repo,BASE/'evidence/r17/r1-ci-47544086099-job-145748661821.json','e913d8d82de17a504e02f2e3f2356c4ed9f67b80'))
    stage=json.loads((out/'stage.json').read_bytes())
    need(stage['status']==PASS and stage['core_sources']==a['recovery_manifest']['shadow_sources'],'stage_image')
    for q in stage['core_sources']+stage['adapter_sources']:
        need(sha((shadow/q['path']).read_bytes())==q['sha256'],'staged_source_drift:'+q['path'])
    expected={
        'generation':dict(cases=23,sha256=a['artifact']['member_sha256']['generation-compat.jsonl']),
        'partial':dict(cases=31,sha256=p['artifact']['member_sha256']['partial-cases.jsonl']),
        'legacy':dict(cases=5,sha256=sha(r.seal(old_basis)+b'\n'))}
    targets=[r.blob(repo,str(BASE/'r16'/x),R16) for x in ('generation_base_r16.py','generation_r16.py')]
    comps=[]
    for x in a['recovery_manifest']['declarations']:
        z=dict(kind='recovered_declaration',name=x['name'],witness=x,source=targets,
            target=dict(path=str(BASE/'r20/generation_common.py'),sha256=sha((repo/BASE/'r20/generation_common.py').read_bytes())),
            old_authority_transferred=False,activation_granted=False)
        z['component_id']=r.h(r.seal(z));comps.append(z)
    entry=dict(profile='r21-diagnostic-generation-partial-legacy',path=str(BASE/'r21/run_cycle.py'),
        sha256=sha(Path(__file__).read_bytes()),stage_sha256=sha((out/'stage.json').read_bytes()))
    return dict(version='r21_scoped_lifecycle_basis_v1',scope='isolated R21 second-generation research selector only',
        old_head=R16,successor_head=R20,old_targets=targets,successor_entries=[entry],components=comps,
        historical_evidence={'r20_initial':'c4e444b3c8b1069e946bf8a2ba9ef2e1e0f5661d','r20_independent':'6d5565743f8814a7b3d970ceeae98b79d498004e','r17':'e913d8d82de17a504e02f2e3f2356c4ed9f67b80'},
        ancestor_history_branches=refs,selected_ancestor=selected,ancestor_memorial=memorials[selected],
        prior_retired=memorials[selected]['retired'],prefix_cases=old_basis['prefix_cases'],
        coverage=dict(certified_r20_checks=165,detached_partial_cases=31,legacy_prefix_cases=5),
        diagnostic_expected_cases=59,diagnostic_image=expected,diagnostic_image_sha256=r.h(r.seal(expected)),
        stage=stage,old_schema_equivalence='NO_DATA',production_cutover=False,repository_deletion_allowed=False,authority_granted=False)

def diagnostics(repo,out,shadow,r,b):
    commands={
        'generation':[str(shadow/'run_generation_compat.py'),'--repo',str(repo),'--run-original-fixtures'],
        'partial':[str(shadow/'run_partial_evidence.py'),'--repo',str(repo)],
        'legacy':[str(Path(__file__).resolve()),'--repo',str(repo),'--out',str(out),'--legacy-only']}
    result={}
    for name,args in commands.items():
        p=subprocess.run([sys.executable,'-I','-B',*args],capture_output=True,timeout=600)
        (out/('post-close-'+name+'.jsonl')).write_bytes(p.stdout)
        (out/('post-close-'+name+'.stderr')).write_bytes(p.stderr)
        need(p.returncode==0,'diagnostic_failed:'+name+':'+p.stderr.decode(errors='replace')[-1000:])
        if name=='legacy':
            v=json.loads(p.stdout)
            count=len(v['prefix_cases'])
            need(count==5 and all(x['ok'] and x['admission_allowed'] is False for x in v['prefix_cases']),'legacy_cases')
            need(v['dependency_boundary']=={'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0},'legacy_import_boundary')
        else:
            z=[json.loads(x) for x in p.stdout.splitlines()];count=len(z)-1
            need(z[-1]['status']==PASS and z[-1]['cases']==count and all(x['ok'] and x['status']==x['expected'] for x in z[:-1]),'diagnostic_cases:'+name)
            need(z[-1]['dependency_boundary']=={'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0},'diagnostic_import_boundary:'+name)
        result[name]=dict(cases=count,sha256=sha(p.stdout))
    need(result==b['diagnostic_image'],'post_close_exact_diagnostic_image')
    return result

def run(repo,out,selected):
    shadow,r,old,new=install(repo)
    basis=r.run(repo);root=r.h(r.seal(basis))
    (out/'ancestor-basis.json').write_bytes(r.seal(basis)+b'\n')
    rows=[]
    def case(name,fn):
        try:x=dict(name=name,ok=True,detail=fn())
        except Exception as e:x=dict(name=name,ok=False,error=str(e),traceback=traceback.format_exc())
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def reject(fn,reason):
        try:fn()
        except (ValueError,sqlite3.IntegrityError) as e:
            need(reason in str(e),'wrong_rejection:'+str(e));return dict(reason=str(e))
        raise AssertionError('missing_rejection:'+reason)
    with tempfile.TemporaryDirectory(prefix='kuuos-r21-lifecycle-') as tmp:
        work=Path(tmp);refs,mems,receipts=historical(repo,out,r,old,basis,root,work)
        case('two-exact-ancestor-journals-and-memorials',lambda:dict(histories=refs))
        b=build_basis(repo,out,shadow,r,basis,refs,mems,selected);checkpoint=r.h(r.seal(b))
        (out/'basis.json').write_bytes(r.seal(b)+b'\n')
        keys={k:bytes.fromhex(r.h(('r21 fixture '+k).encode())) for k in new.KEY_ROLES}
        now=[200];store=new.Ledger(work/'r21.sqlite',b,keys,lambda:now[0],expected_basis=checkpoint)
        def prep(op,data,ttl=30):
            raw=store.request(op,data,now[0]+ttl);return raw,new.tag(keys[new.ROLES[op]],raw)
        def submit(op,data,ttl=30):
            now[0]+=1;e=prep(op,data,ttl);q=store.submit(*e);need(q['status']=='COMMITTED','not_committed');return q,e
        def deny(op,data,reason):return reject(lambda:store.submit(*prep(op,data)),reason)
        old_path=b['old_targets'][0];entry=b['successor_entries'][0]
        case('ancestor-receipt-cannot-authorize-new-generation',lambda:reject(lambda:store.submit(*receipts[selected]),'receipt_scope'))
        case('ancestor-r9-identity-not-admitted-even-while-active',lambda:deny('LEASE',{'lease':'resurrection','module':b['prior_retired'][0]},'old_ingress_closed'))
        case('new-generation-candidate-not-yet-selected',lambda:reject(lambda:store.select_successor(entry),'successor_not_selected'))
        case('old-r16-work-lease',lambda:dict(leases=submit('LEASE',{'lease':'r16-work','module':old_path})[0]['state']['leases']))
        case('fade-stops-new-r16-ingress',lambda:dict(phase=submit('FADE',{})[0]['state']['phase']))
        case('late-old-r16-work-refused',lambda:deny('LEASE',{'lease':'late-r16','module':old_path},'old_ingress_closed'))
        case('unfinished-work-blocks-review',lambda:deny('REVIEW',{'basis':checkpoint},'dependency_or_quiescence_unresolved'))
        case('drain-old-r16-work',lambda:dict(leases=submit('RELEASE',{'lease':'r16-work'})[0]['state']['leases']))
        case('incomplete-recovery-blocks-review',lambda:deny('REVIEW',{'basis':checkpoint},'autophagy_not_complete'))
        def harvest():
            for x in b['components']:submit('HARVEST',{'component':x})
            v=store.view()['state'];need(v['components']==b['components'] and not v['successor_selected'],'recovery_image')
            return dict(recovered=len(v['components']),authority_granted=False)
        case('seven-declarations-harvested-without-authority',harvest)
        case('close-without-authorization-refused',lambda:deny('CLOSE',{'approval':'0'*64},'authorization_or_quiescence_missing'))
        saved={}
        def close():
            q,_=submit('REVIEW',{'basis':checkpoint})
            q,_=submit('APPROVE',{'review':q['state']['review']['receipt']})
            q,e=submit('CLOSE',{'approval':q['state']['approval']['receipt']});saved['close']=e
            need(q['state']['phase']=='QUARANTINE','quarantine_phase')
            return dict(phase=q['state']['phase'],no_execution_license=not store.select_successor(entry)['execution_permission'])
        case('separate-review-authorization-and-closure',close)
        case('grave-before-reobservation-refused',lambda:deny('GRAVE',{'observation':'0'*64},'stable_observation_required'))
        def observation(stable):
            now[0]+=1
            return dict(basis=checkpoint,old_ingress_closed=True,successor_entry=entry,
                successor_checks=dict(expected_cases=59,passed_cases=59 if stable else 58,
                    summary_status=PASS if stable else 'BLOCKED',artifact_sha256=b['diagnostic_image_sha256'] if stable else '0'*64),
                source_bytes_retained=True,old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=now[0])
        def alert():
            q,_=submit('OBSERVE',{'observation':observation(False)})
            need(q['state']['phase']=='ALERT','alert_phase')
            reject(lambda:store.select_successor(entry),'successor_not_selected')
            for p in [old_path,b['prior_retired'][0]]:deny('LEASE',{'lease':'attempt-resurrection','module':p},'old_ingress_closed')
            return dict(phase='ALERT',old_identities_not_reactivated=True)
        case('alert-suspends-successor-without-resurrecting-ancestors',alert)
        def observe():
            need(store.select_diagnostic(entry)['diagnostic_only'],'diagnostic_route')
            result=diagnostics(repo,out,shadow,r,b)
            need(all(sha((shadow/x['path']).read_bytes())==x['sha256'] for x in b['stage']['core_sources']+b['stage']['adapter_sources']),'diagnostic_source_drift')
            q,e=submit('OBSERVE',{'observation':observation(True)});saved['observe']=e
            need(q['state']['phase']=='OBSERVED' and q['state']['successor_selected'],'post_close_observation')
            return dict(cases=59,diagnostics=result,phase='OBSERVED')
        case('actual-post-close-generation-partial-and-legacy-replay',observe)
        def grave():
            v=store.view()['state'];q,e=submit('GRAVE',{'observation':v['observations'][-1]['receipt']});saved['grave']=e
            m=store.memorial()
            need(q['state']['phase']=='GRAVE' and m['retired']==b['old_targets'] and m['ancestor_memorial']==mems[selected] and
                m['ancestor_history_branches']==refs and m['selected_ancestor']==selected and
                m['recovered']==b['components'] and m['non_resurrection'] and m['read_only'] and not m['repository_deleted'],'memorial_inheritance')
            return dict(phase='GRAVE',scoped_retired_paths=2,ancestor_retired_paths=len(m['ancestor_memorial']['retired']),recovered=7)
        case('second-scoped-grave-preserves-entire-selected-ancestor-memorial',grave)
        def terminal():
            v=store.view()
            for p in b['old_targets']+b['prior_retired']:deny('LEASE',{'lease':'terminal-resurrection','module':p},'old_ingress_closed')
            deny('HARVEST',{'component':b['components'][0]},'harvest_phase')
            for p in b['old_targets']+b['prior_retired']:reject(lambda p=p:store.select_successor(p),'entry_not_in_successor_profile')
            need(store.view()==v,'terminal_state_changed')
            return dict(denied_identities=len(b['old_targets']+b['prior_retired']),same_tip=True)
        case('both-generations-stay-nonresurrectable',terminal)
        def reopen():
            v=store.view();db=new.Ledger(work/'r21.sqlite',b,keys,lambda:now[0],expected_basis=checkpoint)
            need(db.view(expected_tip=v['tip'])==v,'reopen')
            for name,e in saved.items():
                q=db.submit(*e);need(q['status']=='REPLAYED' and q['state']==v['state'],'replay_changed_state')
            (out/'journal.jsonl').write_bytes(journal(db,r));(out/'memorial.json').write_bytes(r.seal(db.memorial())+b'\n')
            return dict(replayed=len(saved),tip=v['tip'],phase=v['state']['phase'])
        case('restart-and-exact-replay-preserve-second-memorial',reopen)
        def tail():
            v=store.view();p=work/'short.sqlite'
            with closing(sqlite3.connect(store.path)) as src,closing(sqlite3.connect(p)) as dst:src.backup(dst)
            with closing(sqlite3.connect(p)) as c,c:
                c.execute('DROP TRIGGER no_delete_journal');c.execute('DELETE FROM journal WHERE seq=(SELECT max(seq) FROM journal)')
            db=new.Ledger(p,b,keys,lambda:now[0],expected_basis=checkpoint)
            return reject(lambda:db.view(expected_tip=v['tip']),'external_checkpoint_mismatch')
        case('external-tip-detects-second-generation-tail-rollback',tail)
        v=store.view();boundary=r.assert_detached()
        need(all(r.blob(repo,x['path'],x['commit'])==x for x in b['old_targets']+b['prior_retired']),'historical_files_changed')
        summary=dict(version='r21_second_lifecycle_summary_v1',status=PASS if all(x['ok'] for x in rows) and v['state']['phase']=='GRAVE' else 'BLOCKED',
            cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],ancestor_branches=2,selected_ancestor=selected,
            ancestor_retired_paths=4,new_scoped_retired_paths=2 if v['state']['phase']=='GRAVE' else 0,post_close_cases=59 if 'observe' in saved else 0,
            recovered_components=len(v['state']['components']),final_phase=v['state']['phase'],terminal_tip=v['tip'],dependency_boundary=boundary,
            canonical_grave_paths_added=0,production_retirement=False,production_authority=False,repository_deletion=False,
            formal_refinement='NO_DATA',scope=b['scope'])
        (out/'cases.jsonl').write_bytes(b''.join(r.seal(x)+b'\n' for x in rows))
        (out/'summary.json').write_bytes(r.seal(summary)+b'\n')
        print(json.dumps(summary,sort_keys=True),flush=True)
        return 0 if summary['status']==PASS else 1
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    p.add_argument('--ancestor',choices=list(R18_RECORDS));p.add_argument('--legacy-only',action='store_true');a=p.parse_args()
    repo=a.repo.resolve();out=a.out.resolve()
    if a.legacy_only:
        _,r,_,_=install(repo);sys.stdout.buffer.write(r.seal(r.run(repo))+b'\n');raise SystemExit(0)
    need(a.ancestor is not None,'explicit_ancestor_required')
    raise SystemExit(run(repo,out,a.ancestor))
