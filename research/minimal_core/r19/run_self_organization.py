"""Native v0.78 supervisor and R18 evidence-bound candidate seeds."""
import argparse,json,sys,traceback
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import self_organization as s

def run(repo,out):
    anchor=s.repo_anchor(repo)
    sys.path.insert(0,str(repo))
    a=s.native_api()
    state=s.fixture_state()
    rows=[];saved={}
    def need(ok,reason):s.need(ok,reason)
    def case(name,fn):
        try:x=dict(name=name,ok=True,detail=fn())
        except Exception as e:x=dict(name=name,ok=False,error=str(e),traceback=traceback.format_exc())
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def reject(fn,needle,typ=ValueError):
        try:fn()
        except typ as e:
            need(needle in str(e),'wrong_rejection:'+str(e));return dict(reason=str(e))
        raise AssertionError('missing_rejection:'+needle)
    pressure=dict(recovery_review_priority=1.0,retirement_review_priority=1.0)
    halfway=dict(recovery_review_priority=.5,retirement_review_priority=.5)
    zero=dict(recovery_review_priority=0.0,retirement_review_priority=0.0)
    def p(cid,t=pressure,sh=None,ro=None,n=4,branch='independent',src=state,prev=None):
        return s.proposal(anchor,branch,src,cid,t,(t,) if sh is None else sh,t if ro is None else ro,n,previous=prev)
    def remember(k,z):
        saved[k]=z
        return dict(cycles=len(z['cycles']),stop=z['supervisor']['stop_reason'],statuses=[x['status'] for x in z['cycles']],
            seed=z['seed'],separate_reobservation=z['separate_post_supervisor_observation']['nonworsening'])
    case('real-source-overlap-and-two-historical-tips',lambda:dict(
        declarations=anchor['shared_declarations'],history_branches=anchor['history_branches'],
        recovered_components=len(anchor['recovered_components']),equivalence=anchor['old_schema_equivalence']))
    case('history-choice-required',lambda:reject(lambda:p('missing',branch=None),'explicit_history_selection_required',s.Missing))
    case('foreign-history-rejected',lambda:reject(lambda:p('foreign',branch='forged'),'unknown_history_branch'))
    def adopted():
        z=p('bounded-review');need(z['seed'] is not None and z['supervisor']['stop_reason']=='STOP_NO_CHANGE','expected_convergence')
        need({x['kind'] for x in z['seed']['requests']}=={'AUTOPHAGY_REVIEW','APOPTOSIS_REVIEW'},'candidate_routes')
        need(z['seed']['historical_memorial_retained'] and not z['seed']['retired_ingress_reopened'] and
            not z['seed']['authority_granted'] and not z['seed']['execution_permission'],'candidate_authority')
        need(z['native_no_change_reobservation_empty'],'native_no_change_receipt_boundary')
        return remember('adopted',z)
    case('actual-v078-convergence-creates-only-review-seeds',adopted)
    def bounded():
        z=p('one-cycle',n=1)
        need(z['supervisor']['stop_reason']=='STOP_MAX_CYCLES' and z['supervisor']['cycle_count']==1 and z['seed'] is not None,'one_cycle_bound')
        return remember('bounded',z)
    case('finite-supervisor-stops-at-bound',bounded)
    def rollback():
        z=p('adverse-reobservation',ro=zero)
        need(z['supervisor']['stop_reason']=='STOP_REOBSERVATION_ROLLBACK' and z['source_state']==z['final_state'] and z['seed'] is None and
            z['cycles'][-1]['source_restored_on_failure'],'rollback_not_exact')
        need(z['old_grave_scope_unchanged'],'old_grave_changed')
        return remember('rollback',z)
    case('rollback-restores-review-state-not-retired-module',rollback)
    def conflict():
        z=p('conflicting-shadow',sh=(pressure,zero))
        need(z['seed'] is None and z['supervisor']['stop_reason']=='STOP_NO_CHANGE' and z['final_state']==z['source_state'],'conflicting_shadow_should_hold')
        return remember('conflict',z)
    case('conflicting-shadow-contexts-do-not-create-retirement',conflict)
    def nochange():
        z=p('no-pressure',t=zero)
        need(z['seed'] is None and z['native_no_change_reobservation_empty'] and z['separate_post_supervisor_observation']['nonworsening'],'no_change_observation')
        return remember('nochange',z)
    case('no-change-and-separate-read-only-observation',nochange)
    def protected():
        z=p('protected-pressure',t=dict(authority_grant=1,memorial_retention=0,retired_ingress=1))
        need(z['seed'] is None and z['source_state']==z['final_state'],'protected_pressure_changed')
        return remember('protected',z)
    case('protected-authority-memorial-ingress-unchanged',protected)
    case('excessive-cycle-bound-rejected',lambda:reject(lambda:p('unbounded',n=5),'cycle_bound'))
    def both():
        u=p('same-model',branch='initial');v=p('same-model',branch='independent')
        need(u['final_state']['coordinates']==v['final_state']['coordinates'],'model_outcome')
        need(u['history']!=v['history'] and u['seed']['new_identity']!=v['seed']['new_identity'],'history_collapsed')
        saved['initial_branch']=u;saved['independent_branch']=v
        return dict(tips=[u['history']['terminal_tip'],v['history']['terminal_tip']],seeds=[u['seed']['new_identity'],v['seed']['new_identity']])
    case('competing-historical-branches-not-collapsed',both)
    def second():
        u=p('round-1',t=halfway,n=1)
        need(u['seed'] is not None,'first_seed_missing')
        v=u['final_state'];src=s.fixture_state(dict(v['coordinates']),v['revision'],v['lineage'])
        z=p('round-2',src=src,prev=u,n=1)
        need(z['seed'] is not None and z['parent_packet']==s.h(u) and z['seed']['parent_packet']==s.h(u) and
            z['seed']['new_identity']!=u['seed']['new_identity'],'new_generation_lineage')
        need(s.audit_chain(anchor,'independent',[u,z])==[u,z],'full_chain_replay')
        saved['round1']=u;saved['round2']=z
        return dict(accepted_packets=2,first=u['seed']['new_identity'],second=z['seed']['new_identity'],parent=z['parent_packet'])
    case('two-successive-review-generations-exact-replay',second)
    def cross():
        u=saved['round1'];v=u['final_state'];src=s.fixture_state(dict(v['coordinates']),v['revision'],v['lineage'])
        return reject(lambda:p('foreign-parent',src=src,prev=u,branch='initial'),'predecessor_binding')
    case('cross-history-parent-rejected',cross)
    def stale():
        u=saved['round1'];v=u['final_state'];src=s.fixture_state(dict(v['coordinates']),v['revision'],v['lineage'])
        return reject(lambda:p('round-1',src=src,prev=u),'fresh_context_required')
    case('reused-observation-context-rejected',stale)
    def tamper():
        u=json.loads(s.seal(saved['round1']));u['seed']['authority_granted']=True
        return reject(lambda:s.audit_chain(anchor,'independent',[u]),'supervisor_packet_replay_image')
    case('tampered-seed-authority-rejected-by-replay',tamper)
    def graft():
        u=json.loads(s.seal(saved['round2']));u['parent_packet']='0'*64
        return reject(lambda:s.audit_chain(anchor,'independent',[saved['round1'],u]),'supervisor_packet_replay_image')
    case('rehashed-foreign-parent-rejected',graft)
    def old_target():
        u=json.loads(s.seal(saved['round1']));u['seed']['requests'][0]['target_sources']=[{'path':anchor['retired_paths'][0]}]
        return reject(lambda:s.audit_chain(anchor,'independent',[u]),'supervisor_packet_replay_image')
    case('retired-r9-identity-cannot-be-reintroduced',old_target)
    def protected_input():
        return reject(lambda:s.fixture_state({'retired_ingress':1}),'protected_fixture_state')
    case('protected-input-substitution-rejected',protected_input)
    final_anchor=s.repo_anchor(repo)
    need(final_anchor==anchor,'history_or_sources_changed')
    summary=dict(version='r19_self_organization_summary_v1',status='RUNTIME_CHECK_PASSED' if all(x['ok'] for x in rows) else 'BLOCKED',
        cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],measured_shared_declarations=len(anchor['shared_declarations']),
        history_branches=2,successive_review_generations=2 if 'round2' in saved else 0,
        old_grave_scope_unchanged=True,production_authority=False,actual_retirements=0,formal_refinement='NO_DATA',
        scope='actual v0.78 supervisor on synthetic review-priority coordinates; candidate-only connection to scoped R18 evidence')
    for name,obj in [('anchor.json',anchor),('packets.json',saved),('summary.json',summary)]:
        (out/name).write_bytes(s.seal(obj)+b'\n')
    (out/'cases.jsonl').write_bytes(b''.join(s.seal(x)+b'\n' for x in rows))
    print(json.dumps(summary,sort_keys=True),flush=True)
    return 0 if summary['status']=='RUNTIME_CHECK_PASSED' else 1
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
    raise SystemExit(run(a.repo.resolve(),a.out.resolve()))
