"""R22 common lifecycle: verify archived R18/R21 bytes and exercise two
additional research-profile generations without cloning the engine.
No external operation, old issuer reuse, or live database migration.
"""
import argparse,hashlib,json,sqlite3,sys,tempfile,traceback
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from copy import deepcopy
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r3'))
sys.path.insert(0,str(ROOT/'r22'))
from lifecycle_common import Ledger,ROLES,KEY_ROLES,tag,seal,h,require,policy_for,profile_for,replay_archive
import lifecycle_common as core

BASE=Path('research/minimal_core')
OLD='research/minimal_core/evidence/r21/independent-ci-47577910529-job-145855411775.json'
OLD_BLOB='c2e9f1509c81f4b830ce0b8492982c3d5aff268c'
PASS='RUNTIME_CHECK_PASSED'
def fixed(path,expected):
    raw=path.read_bytes();require(hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==expected,'fixed_blob:'+str(path))
    return raw
def keys(prefix):
    return {k:bytes.fromhex(h((prefix+k).encode())) for k in KEY_ROLES}
def archive(store):
    with store.tx() as c:
        rows=[dict(seq=n,ref=ref,body=json.loads(raw),tag=sig,accepted_at=at,acceptance_tag=at_sig)
            for n,ref,raw,sig,at,at_sig in c.execute('SELECT * FROM journal ORDER BY seq')]
    return b''.join(seal(x)+b'\n' for x in rows)
def image(x):return json.loads(seal(x))

def inputs(repo,source):
    e=json.loads(fixed(repo/OLD,OLD_BLOB))
    require(e['status']=='INDEPENDENT_CI_SUCCESS_SCOPED_FIXTURE_ONLY' and all(e['checks'].values()) and
        all(e['report']['checks'].values()),'archive_evidence')
    members=e['artifact']['member_sha256']
    require({x.name for x in source.iterdir() if x.is_file()}==set(members),'archive_inventory')
    require(all(h((source/k).read_bytes())==v for k,v in members.items()),'archive_member_bytes')
    raw=lambda n:(source/n).read_bytes()
    read=lambda n:json.loads(raw(n))
    b18=read('ancestor-basis.json');b21=read('basis.json')
    require(read('summary.json')==e['summary'] and read('stage.json')==e['stage'],'archive_summary_or_stage')
    old18=fixed(repo/BASE/'r18_r2/lifecycle_r2.py','831493cdcf1340bbadab4d596f66437d70a848d7')
    recovery=fixed(repo/BASE/'r18/recovery.py','4cce98401537c66d48d67e5cdcb2bd527a9f1dc3')
    stage={x['path']:x['sha256'] for x in e['stage']['adapter_sources']}
    pol18=h(seal(['r18-research-selector-v1',h(seal(b18)),h(old18),h(recovery)]))
    pol21=h(seal(['r21-research-selector-v1',h(seal(b21)),stage['lifecycle_r21.py'],stage['recovery.py']]))
    histories={}
    for label in ('initial','independent'):
        ref=b21['ancestor_history_branches'][label];prefix='ancestor-'+label+'-'
        histories[label]=dict(mode='r18',basis=b18,policy=pol18,keyprefix='r18 fixture ',
            raw=raw(prefix+'journal.jsonl'),tip=ref['terminal_tip'],memorial=read(prefix+'memorial.json'),
            archive_sha256=ref['journal_sha256'],rows=14)
    histories['r21']=dict(mode='r21',basis=b21,policy=pol21,keyprefix='r21 fixture ',
        raw=raw('journal.jsonl'),tip=e['summary']['terminal_tip'],memorial=read('memorial.json'),
        archive_sha256=members['journal.jsonl'],rows=16)
    for name,rec in histories.items():
        require(json.loads(rec['raw'].splitlines()[0])['body']['policy']==rec['policy'],'historical_policy:'+name)
    targets=[dict(path=str(BASE/'r18_r2/lifecycle_r2.py'),sha256=h(old18),kind='specialized_lifecycle_source'),
        dict(path=str(BASE/'r20_shadow/lifecycle_r21.py'),sha256=stage['lifecycle_r21.py'],kind='certified_generated_lifecycle_identity')]
    return e,histories,targets
def restore(rec):
    x=replay_archive(rec['basis'],rec['mode'],rec['policy'],keys(rec['keyprefix']),rec['raw'],
        expected_basis=h(seal(rec['basis'])),expected_tip=rec['tip'],expected_archive_sha256=rec['archive_sha256'])
    require(x['rows']==rec['rows'] and x['state']['memorial']==rec['memorial'] and not x['admission_allowed'],'archive_state_image')
    return x

def manifest_entry(out,generation,lineage,ancestor):
    # Entry identity is a selector profile, not a new copy of engine code.
    p=dict(version='r22_profile_identity_v1',generation=generation,lineage_id=lineage,
        ancestor_tip=ancestor,engine_sha256=h(Path(core.__file__).read_bytes()),
        authority_granted=False,execution_permission=False)
    raw=seal(p);(out/f'profile-g{generation}.json').write_bytes(raw+b'\n')
    return dict(path=f'profile:r22/g{generation}/{lineage}',sha256=h(raw),kind='research_profile_identity',engine_sha256=p['engine_sha256'])

def make_basis(out,generation,lineage,ancestor,old_targets,entry,records,components):
    m=ancestor['memorial'];prior=list(m['retired'])+list(m.get('prior_retired',m.get('ancestor_memorial',{}).get('retired',[])))
    diagnostic={name:dict(cases=r['rows'],sha256=r['archive_sha256']) for name,r in records.items()}
    return dict(version='r22_reusable_lifecycle_basis_v1',scope='isolated R22 reusable research selector only',
        generation=generation,lineage_id=lineage,old_head=h(seal(old_targets)),successor_head=entry['sha256'],
        old_targets=old_targets,successor_entries=[entry],components=components,prior_retired=prior,
        ancestor_tip=ancestor['tip'],ancestor_memorial=m,ancestor_memorial_sha256=h(seal(m)),
        historical_evidence={k:dict(tip=r['tip'],archive_sha256=r['archive_sha256']) for k,r in records.items()},
        prefix_cases=m['legacy_prefix_evidence'],coverage={'archive_replay_rows':sum(r['rows'] for r in records.values())},
        diagnostic_expected_cases=sum(r['rows'] for r in records.values()),diagnostic_image=diagnostic,
        diagnostic_image_sha256=h(seal(diagnostic)),old_schema_equivalence='NO_DATA',
        production_cutover=False,repository_deletion_allowed=False,authority_granted=False)

def run(repo,source,out):
    e,records,targets=inputs(repo,source);rows=[];saved={}
    def case(name,fn):
        try:x=dict(name=name,ok=True,detail=fn())
        except Exception as exc:x=dict(name=name,ok=False,error=str(exc),traceback=traceback.format_exc())
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def deny(fn,reason):
        try:fn()
        except (ValueError,sqlite3.IntegrityError) as exc:
            require(reason in str(exc),'wrong_rejection:'+str(exc));return dict(reason=str(exc))
        raise AssertionError('missing_rejection:'+reason)
    def old_replay():
        result={k:restore(v) for k,v in records.items()}
        require(result['initial']['tip']!=result['independent']['tip'],'branch_collapse')
        require(result['r21']['state']['memorial']['ancestor_memorial']==result['independent']['state']['memorial'],'ancestor_selection_changed')
        return dict(total_rows=sum(x['rows'] for x in result.values()),tips={k:x['tip'] for k,x in result.items()},historical_admission=False)
    case('actual-three-archives-replayed-by-one-engine',old_replay)
    case('wrong-archive-hash-refused',lambda:deny(lambda:replay_archive(records['r21']['basis'],'r21',records['r21']['policy'],keys('r21 fixture '),
        records['r21']['raw'],expected_basis=h(seal(records['r21']['basis'])),expected_tip=records['r21']['tip'],expected_archive_sha256='0'*64),'archive_bytes_mismatch'))
    def tamper():
        rec=dict(records['r21']);z=[json.loads(x) for x in rec['raw'].splitlines()];z[0]['tag']='0'*64
        rec['raw']=b''.join(seal(x)+b'\n' for x in z);rec['archive_sha256']=h(rec['raw'])
        return deny(lambda:restore(rec),'role_authentication')
    case('rehash-does-not-authenticate-altered-history',tamper)
    def tail():
        rec=dict(records['r21']);rec['raw']=b'\n'.join(rec['raw'].splitlines()[:-1])+b'\n';rec['archive_sha256']=h(rec['raw']);rec['rows']-=1
        return deny(lambda:restore(rec),'external_checkpoint_mismatch')
    case('rehashed-truncated-history-cannot-meet-trusted-tip',tail)
    def wrong_profile():
        q=records['r21'];return deny(lambda:replay_archive(q['basis'],'r18',q['policy'],keys(q['keyprefix']),q['raw'],
            expected_basis=h(seal(q['basis'])),expected_tip=q['tip'],expected_archive_sha256=q['archive_sha256']),'basis_scope')
    case('historical-profile-substitution-rejected',wrong_profile)
    lineage=h(seal(['r22-fixture-lineage',records['r21']['tip'],OLD_BLOB]))
    entry3=manifest_entry(out,3,lineage,records['r21']['tip'])
    comp=dict(kind='shared_lifecycle_engine',source=targets,target_sha256=h(Path(core.__file__).read_bytes()),
        recovered_rules=list(ROLES),historical_archive_replay_obligation=44,
        old_authority_transferred=False,activation_granted=False)
    comp['component_id']=h(seal(comp))
    b3=make_basis(out,3,lineage,records['r21'],targets,entry3,records,[comp])
    (out/'basis-g3.json').write_bytes(seal(b3)+b'\n')
    with tempfile.TemporaryDirectory(prefix='r22-common-') as tmp:
        tmp=Path(tmp);clock=[300]
        def open_db(b,name,expected=None):
            return Ledger(tmp/(name+'.sqlite'),b,keys('r22 fixture generation '+str(b['generation'])+' '),lambda:clock[0],expected_basis=h(seal(b)) if expected is None else expected)
        case('historical-basis-has-no-admission-api',lambda:deny(lambda:Ledger(tmp/'historical.sqlite',records['r21']['basis'],keys('r21 fixture '),lambda:clock[0],
            expected_basis=h(seal(records['r21']['basis']))),'basis_scope'))
        case('wrong-trusted-basis-rejected',lambda:deny(lambda:open_db(b3,'bad','0'*64),'trusted_basis_mismatch'))
        def resurrect_basis():
            b=image(b3);b['old_targets'].append(b['prior_retired'][0])
            return deny(lambda:open_db(b,'resurrect'),'retired_identity_reintroduced')
        case('ancestor-identity-cannot-become-new-retirement-subject',resurrect_basis)
        def resurrect_successor():
            b=image(b3);b['successor_entries']=[b['prior_retired'][0]]
            return deny(lambda:open_db(b,'resurrect-successor'),'successor_is_retired')
        case('ancestor-identity-cannot-become-successor',resurrect_successor)
        def erased():
            b=image(b3);b['prior_retired'].pop()
            return deny(lambda:open_db(b,'erased'),'ancestor_inventory')
        case('ancestor-inventory-erasure-rejected',erased)
        def bad_diagnostic():
            b=image(b3);b['diagnostic_expected_cases']-=1
            return deny(lambda:open_db(b,'bad-diagnostic'),'diagnostic_image')
        case('diagnostic-count-cannot-be-weakened',bad_diagnostic)
        def cycles(b,label,recset):
            store=open_db(b,label);root=h(seal(b));entry=b['successor_entries'][0];target=b['old_targets'][0]
            ks=keys('r22 fixture generation '+str(b['generation'])+' ');accepted={}
            def prepare(op,data,ttl=50):
                raw=store.request(op,data,clock[0]+ttl);return raw,tag(ks[ROLES[op]],raw)
            def submit(op,data,ttl=50):
                clock[0]+=1;env=prepare(op,data,ttl);q=store.submit(*env)
                require(q['status']=='COMMITTED','commit:'+op);accepted[op]=env;return q
            def refuse(op,data,why):return deny(lambda:store.submit(*prepare(op,data)),why)
            oldrow=json.loads(records['r21']['raw'].splitlines()[-1])
            refuse_old=deny(lambda:store.submit(seal(oldrow['body']),oldrow['tag']),'receipt_scope')
            require(refuse_old['reason']=='receipt_scope','historical_receipt')
            refuse('LEASE',{'lease':'ancestor','module':b['prior_retired'][0]},'old_ingress_closed')
            deny(lambda:store.select_successor(entry),'successor_not_selected')
            submit('LEASE',{'lease':label+'-work','module':target})
            submit('FADE',{})
            refuse('LEASE',{'lease':'new-old-work','module':target},'old_ingress_closed')
            refuse('REVIEW',{'basis':root},'dependency_or_quiescence_unresolved')
            submit('RELEASE',{'lease':label+'-work'})
            refuse('REVIEW',{'basis':root},'autophagy_not_complete')
            for c in b['components']:submit('HARVEST',{'component':c})
            refuse('CLOSE',{'approval':'0'*64},'authorization_or_quiescence_missing')
            q=submit('REVIEW',{'basis':root},ttl=10)
            q=submit('APPROVE',{'review':q['state']['review']['receipt']},ttl=2)
            clock[0]=q['state']['approval']['expires']
            refuse('CLOSE',{'approval':q['state']['approval']['receipt']},'approval_expired')
            q=submit('REVIEW',{'basis':root},ttl=100)
            review=q['state']['review']['receipt']
            # Two different valid contenders, one transaction wins.
            envs=[prepare('APPROVE',{'review':review},ttl=x) for x in (60,70)]
            def worker(env):
                try:return store.submit(*env)['status']
                except ValueError as ex:return str(ex)
            with ThreadPoolExecutor(max_workers=2) as pool:results=list(pool.map(worker,envs))
            require(sorted(results)==['COMMITTED','stale_parent'],'approval_atomicity')
            v=store.view()['state'];submit('CLOSE',{'approval':v['approval']['receipt']})
            deny(lambda:store.select_successor(entry),'successor_not_selected')
            require(store.select_diagnostic(entry)['diagnostic_only'],'quarantine_not_diagnostic')
            refuse('GRAVE',{'observation':'0'*64},'stable_observation_required')
            n=b['diagnostic_expected_cases']
            def observation(stable,actual_hash):
                clock[0]+=1
                return dict(basis=root,old_ingress_closed=True,successor_entry=entry,
                    successor_checks=dict(expected_cases=n,passed_cases=n if stable else n-1,
                        summary_status=PASS if stable else 'BLOCKED',artifact_sha256=actual_hash),
                    source_bytes_retained=True,old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=clock[0])
            q=submit('OBSERVE',{'observation':observation(False,'0'*64)})
            require(q['state']['phase']=='ALERT','fault_not_alert')
            deny(lambda:store.select_successor(entry),'successor_not_selected')
            refuse('LEASE',{'lease':'after-alert','module':target},'old_ingress_closed')
            # Real read-only replay after closure, not a precomputed success flag.
            diag={}
            for name,rec in recset.items():
                result=restore(rec);diag[name]=dict(cases=result['rows'],sha256=h(rec['raw']))
            require(diag==b['diagnostic_image'],'post_close_archive_image')
            q=submit('OBSERVE',{'observation':observation(True,h(seal(diag)))})
            require(q['state']['phase']=='OBSERVED' and not store.select_successor(entry)['execution_permission'],'stability_gate')
            q=submit('GRAVE',{'observation':q['state']['observations'][-1]['receipt']})
            m=store.memorial();require(q['state']['phase']=='GRAVE' and m['ancestor_memorial']==b['ancestor_memorial'] and
                m['prior_retired']==b['prior_retired'] and m['retired']==b['old_targets'],'memorial_lineage')
            for p in b['old_targets']+b['prior_retired']:
                refuse('LEASE',{'lease':'resurrect','module':p},'old_ingress_closed')
                deny(lambda p=p:store.select_successor(p),'entry_not_in_successor_profile')
            v=store.view();reopened=open_db(b,label)
            require(reopened.view(expected_tip=v['tip'])==v,'restart')
            for op in ('CLOSE','OBSERVE','GRAVE'):
                q=reopened.submit(*accepted[op]);require(q['status']=='REPLAYED' and q['state']==v['state'],'replay_changed_state')
            raw=archive(reopened);(out/f'journal-{label}.jsonl').write_bytes(raw)
            (out/f'memorial-{label}.json').write_bytes(seal(m)+b'\n')
            item=dict(mode='new',basis=b,policy=reopened.policy,keyprefix='r22 fixture generation '+str(b['generation'])+' ',
                raw=raw,tip=v['tip'],memorial=m,archive_sha256=h(raw),rows=len(raw.splitlines()))
            require(restore(item)['state']==v['state'],'common_new_archive_replay')
            saved[label]=item
            return dict(generation=b['generation'],phase='GRAVE',journal_rows=item['rows'],post_close_rows=n,
                inherited_identities=len(b['prior_retired']),new_scoped_identities=len(b['old_targets']),terminal_tip=v['tip'],
                quarantine_diagnostic_only=True,role_separation_fixture=True,one_approval_committed=True)
        case('generation-three-common-engine-lifecycle',lambda:cycles(b3,'g3',records))
        def fourth():
            p=saved['g3'];entry4=manifest_entry(out,4,lineage,p['tip'])
            require(entry4['engine_sha256']==entry3['engine_sha256'] and entry4['sha256']!=entry3['sha256'],'profile_identity')
            # Retire a scoped profile identity, not the shared engine itself.
            rs={**records,'g3':p}
            c=dict(kind='reuse_same_engine_new_profile',source=[entry3],target=entry4,
                old_authority_transferred=False,activation_granted=False)
            c['component_id']=h(seal(c))
            b=make_basis(out,4,lineage,p,[entry3],entry4,rs,[c])
            (out/'basis-g4.json').write_bytes(seal(b)+b'\n')
            return cycles(b,'g4',rs)
        case('generation-four-same-engine-new-profile',fourth)
        def cross():
            a,b=saved['g3'],saved['g4']
            require(a['policy']!=b['policy'] and b['memorial']['ancestor_memorial']==a['memorial'] and
                len(b['memorial']['prior_retired'])==8 and b['memorial']['retired']==[entry3],'cross_generation_memory')
            q=json.loads(a['raw'].splitlines()[-1]);db=open_db(b['basis'],'g4')
            return deny(lambda:db.submit(seal(q['body']),q['tag']),'receipt_scope')
        case('old-generation-receipt-rejected-and-all-ancestors-preserved',cross)
        def wrong_lineage():
            b=image(saved['g4']['basis']);b['lineage_id']='0'*64
            return deny(lambda:open_db(b,'foreign'),'ancestor_generation_or_lineage')
        case('foreign-lineage-rejected',wrong_lineage)
        def suffix():
            p=saved['g4'];db=open_db(p['basis'],'g4');backup=tmp/'tail.sqlite'
            with closing(sqlite3.connect(db.path)) as src,closing(sqlite3.connect(backup)) as dst:src.backup(dst)
            with closing(sqlite3.connect(backup)) as c,c:
                c.execute('DROP TRIGGER no_delete_journal');c.execute('DELETE FROM journal WHERE seq=(SELECT max(seq) FROM journal)')
            q=Ledger(backup,p['basis'],keys(p['keyprefix']),lambda:clock[0],expected_basis=h(seal(p['basis'])))
            return deny(lambda:q.view(expected_tip=p['tip']),'external_checkpoint_mismatch')
        case('persisted-tail-rollback-detected',suffix)
    def boundary():
        old=[n for n,m in list(sys.modules.items()) if '/minimal_core/r18' in str(getattr(m,'__file__','')) or '/minimal_core/r21' in str(getattr(m,'__file__','')) or '/minimal_core/r16/' in str(getattr(m,'__file__',''))]
        require(not old,'old_lifecycle_modules_imported:'+repr(old))
        require(not any(n=='runtime' or n.startswith('runtime.') for n in sys.modules),'unexpected_runtime_import')
        return dict(old_lifecycle_imports=0,original_runtime_imports=0)
    case('old-lifecycle-execution-modules-not-imported',boundary)
    summary=dict(version='r22_common_lifecycle_summary_v1',status=PASS if all(x['ok'] for x in rows) and set(saved)=={'g3','g4'} else 'BLOCKED',
        cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],historical_archive_rows=44,
        new_generations=len(saved),engine_sha256=h(Path(core.__file__).read_bytes()),new_engine_copies=1,
        final_tips={k:v['tip'] for k,v in saved.items()},new_journal_rows={k:v['rows'] for k,v in saved.items()},
        historical_and_new_profiles_share_transition_engine=True,canonical_grave_paths_added=0,production_authority=False,
        production_retirement=False,repository_deletion=False,formal_refinement='NO_DATA')
    (out/'cases.jsonl').write_bytes(b''.join(seal(x)+b'\n' for x in rows))
    (out/'summary.json').write_bytes(seal(summary)+b'\n')
    print(json.dumps(summary,sort_keys=True),flush=True)
    return 0 if summary['status']==PASS else 1
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--archive',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True);raise SystemExit(run(a.repo.resolve(),a.archive.resolve(),a.out.resolve()))
