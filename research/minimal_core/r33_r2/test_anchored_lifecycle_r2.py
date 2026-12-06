"""Executable R33 R2 fixture regressions. No production action or new Lean proof."""
from pathlib import Path
from itertools import product
from contextlib import closing
from concurrent.futures import ThreadPoolExecutor
from threading import Event
import json, sqlite3, shutil, sys, hashlib, hmac
import anchored_lifecycle_r2 as m
p=m.prior;r32=p.r32;need=m.need;digest=m.digest;seal=m.seal;H=m.H
BASE=m.BASE; PRE=BASE/'r33_local/normal'; AUDIT=BASE/'minimal_audit_CrVYr8'
PINS={
 'r33_local/normal/r33_result.json':'d1fa18fd782248d7d6b571faa58a843a68b53d92c010997f87e9ff82b4565237',
 'r33_local/normal/handoff_report.json':'86e3b0a16dfaf965343d4a95c9a311015cac2156f7b8139e6a8794d3b30a01c2',
 'r33_local/normal/basis.json':'1788c2da0f037444f0723b58b8233aef1e8dedcaa786f12355011770042c488e',
 'r33_local/normal/lifecycle_journal.json':'4ffb1acd7cd892b807a56816a300ab7160617fba75e2d9c8726347139daf4406',
 'minimal_audit_CrVYr8/boundary_audit.json':'16f089aaa1e4fb3a417523e6076d4d8932f18c225c441d0ad97a2f7e69021f02',
 'minimal_audit_CrVYr8/read_race_audit.json':'4562c73bc54f0e6829f53987d06191f61606d909fe060f6ee80c8c331620531d'}

def run(out):
    out.mkdir(parents=True,exist_ok=False)
    for k,v in PINS.items():need(H((BASE/k).read_bytes())==v,'prior_evidence:'+k)
    p.pinned(); e=r32.build();e.forward_cache={n:r32.forward(e.graph,n) for n in e.graph}
    old=r32.Model(e,out/'old_reference'); before=p.inv(old.d); summary=json.loads((PRE/'r33_result.json').read_bytes());b=json.loads((PRE/'basis.json').read_bytes()); expected=json.loads((PRE/'handoff_report.json').read_bytes())
    rp=summary['diagnostic_sha256']; profile=dict(expected_cases=summary['diagnostic_total'],diagnostic_sha256=rp,provisional_selection=False,memorial_extra=dict(successor=summary['successor'],catalog=summary['successor_catalog'],predecessor=summary['predecessor'],scope='research fixture only'))
    shutil.copytree(PRE/'successor',out/'successor'); reader=p.Reader(out/'successor',summary['successor_catalog'],e)
    oracle={(r,k):old.read(old.catalog[r,k]) for r,k in product(range(9),('coarse','exact'))}
    def observe():
        need(p.inv(old.d)==before,'old_archive_changed');v=p.report(reader,e,oracle,before);need(v==expected and digest(v)==rp,'handoff_report_changed');return v
    actual=observe(); origin='r18-independent:0'; other='r18-initial:0';faults=[]; checks=[]
    def ok(name,condition):need(condition,'failed:'+name);checks.append(name)
    def create(name,**kw):return m.AnchoredJournal.provision(out/f'{name}.sqlite',out/f'{name}.anchor.sqlite',name,b,profile,reader,old,observe,**kw)
    def reopen(j,path=None,anchor=None):return m.AnchoredJournal(path or j.path,anchor or j.anchor_path,j.trust,b,profile,reader,old,observe)
    def deny(name,fn,reason,j=None):
        pre=j.snapshot() if j is not None else None
        try:fn()
        except (ValueError,sqlite3.Error,KeyError,TypeError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex))
            if j is not None:need(j.snapshot()==pre,'rejected_event_changed_state:'+name)
            faults.append(dict(name=name,reason=str(ex)));return
        raise ValueError('missing_rejection:'+name)
    def cfg(j,context,revoked,at):
        c=j.snapshot()['point']['config'];return j.send('CONFIGURE',dict(generation=c['generation']+1,context=context,revoked=sorted(revoked)),at)
    def phase(j):return j.snapshot()['state']['phase']
    def state(j):return j.snapshot()['state']
    def prepare(j,lease=False):
        t=1
        if lease:j.send('LEASE',{'lease':'L','module':b['old_targets'][0]},t);t+=1
        j.send('FADE',{},t);t+=1
        if lease:j.send('RELEASE',{'lease':'L'},t);t+=1
        for c in b['components']:j.send('HARVEST',{'component':c},t);t+=1
        return t
    def approve(j,t,ttl=10):
        s=j.send('REVIEW',{'basis':digest(b)},t,ttl);s=j.send('APPROVE',{'review':s['review']['receipt']},t+1,ttl-1);return s,t+2
    def complete(j,t):
        s,t=approve(j,t);s=j.send('CLOSE',{'approval':s['approval']['receipt']},t);t+=1
        need(s['phase']=='QUARANTINE','close');s=j.send('OBSERVE',{'observation':j.observation(t)},t);t+=1
        need(s['phase']=='OBSERVED','observe');s=j.send('GRAVE',{'observation':s['observations'][-1]['receipt']},t);return s,t+1
    # R33 R1 success coverage re-evaluated on exact original handoff evidence.
    ok('prior_exact_handoff_report',actual==expected and sum(actual['counts'].values())==11666)
    j=create('main');deny('successor_before_observation',lambda:j.successor_read(0,'coarse',origin),'successor_not_selected',j)
    lease='L';j.send('LEASE',{'lease':lease,'module':b['old_targets'][0]},1)
    ok('old_active_read',j.old_read(lease,0,'coarse',origin)==oracle[0,'coarse']);j.send('HARVEST',{'component':b['components'][0]},2)
    deny('duplicate_harvest',lambda:j.send('HARVEST',{'component':b['components'][0]},3),'component_already_harvested',j)
    j.send('FADE',{},3);ok('existing_lease_drains',j.old_read(lease,0,'exact',origin)==oracle[0,'exact'])
    deny('new_lease_after_fade',lambda:j.send('LEASE',{'lease':'L2','module':b['old_targets'][0]},4),'old_ingress_closed',j)
    deny('review_with_open_lease',lambda:j.send('REVIEW',{'basis':digest(b)},4),'dependency_or_quiescence_unresolved',j)
    j.send('RELEASE',{'lease':lease},4);deny('review_incomplete_harvest',lambda:j.send('REVIEW',{'basis':digest(b)},5),'autophagy_not_complete',j)
    for i,c in enumerate(b['components'][1:],5):j.send('HARVEST',{'component':c},i)
    bad=dict(b['components'][0],activation_granted=True);deny('forged_authority',lambda:j.send('HARVEST',{'component':bad},7),'unverified_component',j)
    deny('wrong_basis',lambda:j.send('REVIEW',{'basis':'0'*64},7),'review_basis',j)
    s=j.send('REVIEW',{'basis':digest(b)},7,3);deny('approve_wrong_review',lambda:j.send('APPROVE',{'review':'0'*64},8),'review_or_approval_missing',j)
    s=j.send('APPROVE',{'review':s['review']['receipt']},8,2)
    deny('expired_close',lambda:j.send('CLOSE',{'approval':s['approval']['receipt']},11),'authorization_or_quiescence_missing',j)
    s,t=approve(j,12,20); req=j.request('CLOSE',{'approval':s['approval']['receipt']},t,30)
    ep=reader.path/'catalog.json';original=ep.read_bytes();ep.write_bytes(seal(dict(json.loads(original),authority=True))+b'\n')
    try:deny('corrupt_catalog_before_close',lambda:j.submit(*req,t),'content_hash_mismatch',j)
    finally:ep.write_bytes(original)
    s=j.submit(*req,t);ok('close',s['phase']=='QUARANTINE');t+=1
    deny('consumed_close',lambda:j.submit(*req,t),'receipt_already_consumed',j)
    deny('closed_old_read',lambda:j.old_read(lease,0,'exact',origin),'old_activity_closed',j)
    deny('quarantine_successor',lambda:j.successor_read(0,'exact',origin),'successor_not_selected',j)
    deny('grave_without_observation',lambda:j.send('GRAVE',{'observation':'0'*64},t),'stale_observation_epoch',j)
    exact=reader.catalog()['payload']['exact'];ep=reader.path/'objects'/f'{exact}.json';original=ep.read_bytes();ep.unlink()
    try:
        obs=j.observation(t);s=j.send('OBSERVE',{'observation':obs},t);ok('missing_observation_alert',s['phase']=='ALERT' and not s['successor_selected']);t+=1
        deny('grave_after_alert',lambda:j.send('GRAVE',{'observation':s['observations'][-1]['receipt']},t),'stale_observation_epoch',j)
        deny('no_resurrection_alert',lambda:j.old_read(lease,0,'coarse',origin),'old_activity_closed',j)
    finally:ep.write_bytes(original)
    forged=j.observation(t);forged['successor_checks']['passed_cases']-=1;deny('forged_observation',lambda:j.send('OBSERVE',{'observation':forged},t),'observation_not_recomputed',j)
    s=j.send('OBSERVE',{'observation':j.observation(t)},t);t+=1;ok('observed',s['phase']=='OBSERVED')
    for r,k in product(range(9),('coarse','exact')):need(j.successor_read(r,k,origin)==oracle[r,k],'successor_view')
    ok('all_18_successor_views',True)
    deny('unknown_provenance',lambda:j.successor_read(0,'exact','unknown'),'NO_DATA',j)
    deny('wrong_grave_observation',lambda:j.send('GRAVE',{'observation':'0'*64},t),'stable_observation_required',j)
    s=j.send('GRAVE',{'observation':s['observations'][-1]['receipt']},t);t+=1
    ok('grave_memorial',s['phase']=='GRAVE' and s['memorial']['read_only'] and s['memorial']['non_resurrection'] and not s['memorial']['old_authority_transferred'] and not s['memorial']['repository_deleted'])
    deny('grave_no_lease',lambda:j.send('LEASE',{'lease':'L3','module':b['old_targets'][0]},t),'old_ingress_closed',j)
    ep.unlink()
    try:deny('grave_no_fallback',lambda:j.successor_read(0,'exact',origin),'NO_DATA',j);deny('grave_no_resurrection',lambda:j.old_read(lease,0,'exact',origin),'old_activity_closed',j)
    finally:ep.write_bytes(original)
    ok('durable_reopen',reopen(j).snapshot()==j.snapshot())
    for path,table in [(j.path,'events'),(j.anchor_path,'points')]:
        for verb in ('UPDATE','DELETE'):
            def mutate(path=path,table=table,verb=verb):
                with closing(sqlite3.connect(path)) as c:c.execute(f'{verb} {table} '+('SET seq=seq ' if verb=='UPDATE' else '').replace('SET','SET')+'WHERE seq=1' if verb=='UPDATE' else f'DELETE FROM {table} WHERE seq=1');c.commit()
            deny(f'{table}_{verb.lower()}',mutate,'append_only',j)
    deny('bad_signature',lambda:j.submit(req[0],'0'*64,t),'fixture_authentication',j)
    # 1: cloned past valid prefix, external latest checkpoint unchanged.
    clone=out/'past.sqlite';shutil.copy2(j.path,clone)
    with closing(sqlite3.connect(clone)) as c:c.execute('DROP TRIGGER events_DELETE');c.execute('DELETE FROM events WHERE seq>2');c.commit()
    deny('rollback_old_signed_prefix',lambda:reopen(j,path=clone),'external_checkpoint_mismatch')
    # 2: authoritative persisted revocation; no optional revocation argument.
    cfg(j,'both_modes',[origin],t);t+=1
    deny('revocation_omission_after_reopen',lambda:reopen(j).successor_read(0,'exact',origin),'revoked_dependency',j)
    deny('unaffected_requires_fresh_observation',lambda:j.successor_read(0,'exact',other),'stale_observation_epoch',j)
    deny('revocation_removal',lambda:cfg(j,'both_modes',[],t),'revocation_relaxation_forbidden',j)
    deny('unknown_revocation',lambda:cfg(j,'exact',[origin,'unknown'],t),'NO_DATA',j)
    deny('old_after_revocation',lambda:j.old_read(lease,0,'exact',origin),'old_activity_closed',j)
    # 3: stale request AND reissued stale approval both blocked after epoch change.
    k=create('context');tt=prepare(k);s,tt=approve(k,tt,10);oldreq=k.request('CLOSE',{'approval':s['approval']['receipt']},tt,100)
    cfg(k,'exact',[origin],tt);tt+=1;kk=reopen(k)
    deny('old_signed_close_new_context',lambda:kk.submit(*oldreq,tt),'context_or_revocation_changed',kk)
    deny('new_signature_old_approval',lambda:kk.send('CLOSE',{'approval':s['approval']['receipt']},tt),'stale_approval_epoch',kk)
    ss,tt=approve(kk,tt+20,20);ss=kk.send('CLOSE',{'approval':ss['approval']['receipt']},tt);tt+=1
    ok('fresh_review_and_approval',ss['phase']=='QUARANTINE');ss=kk.send('OBSERVE',{'observation':kk.observation(tt)},tt);tt+=1
    deny('persisted_revocation_in_observed',lambda:kk.successor_read(0,'exact',origin),'revoked_dependency',kk)
    deny('persisted_context_in_observed',lambda:kk.successor_read(0,'coarse',other),'read_context_mismatch',kk)
    ok('unrevoked_exact_view',kk.successor_read(0,'exact',other)==oracle[0,'exact'])
    cfg(kk,'both_modes',[origin],tt);tt+=1
    deny('grave_stale_observation',lambda:kk.send('GRAVE',{'observation':ss['observations'][-1]['receipt']},tt),'stale_observation_epoch',kk)
    ss=kk.send('OBSERVE',{'observation':kk.observation(tt)},tt);tt+=1;ss=kk.send('GRAVE',{'observation':ss['observations'][-1]['receipt']},tt)
    ok('fresh_observation_grave',ss['phase']=='GRAVE')
    # Active lease cannot be reused under a new config; release remains legal.
    v=create('lease_epoch');v.send('LEASE',{'lease':'L','module':b['old_targets'][0]},1);cfg(v,'exact',[],2)
    deny('stale_lease_epoch',lambda:v.old_read('L',0,'exact',other),'stale_lease_epoch',v);v.send('RELEASE',{'lease':'L'},3);ok('stale_lease_can_drain',not state(v)['leases'])
    # 4: deterministic controlled read-vs-release interleaving across handles.
    w=create('read_race');w.send('LEASE',{'lease':'L','module':b['old_targets'][0]},1);w.send('FADE',{},2);w2=reopen(w)
    rel=w2.request('RELEASE',{'lease':'L'},3);start=Event();resume=Event();attempt=Event();finished=Event();orig_guard=old.guard
    def pause(*args):start.set();need(resume.wait(10),'read_resume_timeout');return orig_guard(*args)
    def release():
        attempt.set()
        try:return w2.submit(*rel,3)
        finally:finished.set()
    old.guard=pause
    try:
        with ThreadPoolExecutor(2) as pool:
            rd=pool.submit(w.old_read,'L',0,'coarse',origin);need(start.wait(10),'read_start_timeout');wr=pool.submit(release);need(attempt.wait(10),'writer_start_timeout')
            try:ok('release_not_completed_during_read',not finished.wait(.25))
            finally:resume.set()
            ok('inflight_read_completed',rd.result(timeout=10)==oracle[0,'coarse']);ok('release_after_materialization',not wr.result(timeout=10)['leases'])
    finally:old.guard=orig_guard;resume.set()
    for i,c in enumerate(b['components'],4):w.send('HARVEST',{'component':c},i)
    ss,tt=complete(w,7);ok('close_grave_after_drain',ss['phase']=='GRAVE')
    # Same-parent contention across independent journal handles.
    x=create('race');y=reopen(x); reqs=[x.request('HARVEST',{'component':c},1) for c in b['components'][:2]]
    def compete(i):
        try:[x,y][i].submit(*reqs[i],1);return True
        except ValueError as ex:need('stale_parent_or_chain' in str(ex),'race_wrong_rejection');return False
    with ThreadPoolExecutor(2) as pool:outcomes=list(pool.map(compete,range(2)))
    ok('same_parent_at_most_one',sum(outcomes)==1 and x.snapshot()['point']['seq']==1)
    # Anchor-first crash gap must never silently re-anchor from DB.
    u=create('interrupt');q=u.request('LEASE',{'lease':'L','module':b['old_targets'][0]},1)
    deny('interrupt_after_anchor_commit',lambda:u.submit(*q,1,_fixture_interrupt=True),'injected_interruption')
    deny('interrupted_reopen_held',lambda:reopen(u),'external_checkpoint_mismatch')
    deny('interrupted_read_held',lambda:u.old_read('L',0,'coarse',origin),'external_checkpoint_mismatch')
    # Missing anchor must not auto-create. Wrong stream must not substitute.
    z=create('missing');z.anchor_path.rename(out/'anchor_saved.sqlite');deny('missing_anchor',lambda:reopen(z),'NO_DATA');ok('anchor_not_recreated',not z.anchor_path.exists())
    deny('wrong_anchor_stream',lambda:reopen(k,anchor=j.anchor_path),'external_checkpoint_scope')
    # Same tip, different accepted time, valid fixture HMAC, cannot match checkpoint chain.
    v=create('same_tip');raw,sig=v.request('FADE',{},1,20);v.submit(raw,sig,1);snap=v.snapshot();clone=out/'same_tip_modified.sqlite';shutil.copy2(v.path,clone)
    ref=H(raw); ac=v.tag('executor',seal([v.policy,v.trust.stream,1,ref,2,v.trust.genesis]));
    with closing(sqlite3.connect(clone)) as c:c.execute('DROP TRIGGER events_UPDATE');c.execute('UPDATE events SET accepted=?,acceptance=? WHERE seq=1',(2,ac));c.commit()
    deny('same_tip_altered_acceptance',lambda:reopen(v,path=clone),'external_checkpoint_mismatch')
    ok('same_tip_preserved',v.snapshot()==snap)
    ok('source_retained',p.inv(old.d)==before and p.inv(reader.path)==p.inv(PRE/'successor'))
    result=dict(status='LOCAL_R33_R2_FIXTURE_PASS',research=p.RESEARCH,source_pins=PINS,repair_source_sha256=H(Path(m.__file__).read_bytes()),test_source_sha256=H(Path(__file__).read_bytes()),prior_handoff_counts=actual['counts'],prior_diagnostic_total=11666,checks=checks,faults=faults,checks_count=len(checks),fault_count=len(faults),four_prior_obstructions=dict(rollback='held',revocation_omission='rejected',stale_context='rejected',inflight_read='serialized'),anchor_fault='HOLD',event_export=j.export(),checkpoint=j.snapshot()['point'],context_repair_checkpoint=kk.snapshot()['point'],scope='trusted independent logical checkpoint fixture; same-host SQLite; pure materialization serialized, no external delivery guarantee; fixture keys; R23 provenance graph separate from R30 synthetic comparisons; no canonical writeback or production retirement',lean_executed=False,independent_ci=False,production_authority=False)
    (out/'r33_r2_result.json').write_bytes(seal(result)+b'\n');print(json.dumps({k:result[k] for k in ('status','prior_handoff_counts','checks_count','fault_count','four_prior_obstructions','checkpoint','scope')},indent=2))
if __name__=='__main__':run(Path(sys.argv[1]))
