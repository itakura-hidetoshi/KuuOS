"""R19: native bounded self-organization generates candidate-only review seeds.

The R18 terminal selector histories are immutable evidence. A numeric fixture
models priorities for *review*, never repository mutation, authority, or a
proof that duplicated code can be retired. Both independent race outcomes
remain available, and a seed binds exactly one explicitly chosen history.
"""
import ast,hashlib,json,math,subprocess
from pathlib import Path
from dataclasses import replace

BASE='research/minimal_core/'
FIXED_MAIN='12a3082198d8c390725e25fc4213dd62d42a567c'
R18='247794358939338d1a045ff88b2d5b4d4810c9a3'
R18_TREE='d7b6e65de3aa38e077a0c35b74bd9d302eafe57c'
R16='3bbbe177c465c2dc7a41efd119032932b6b94de7'
EVIDENCE={
 'initial':('evidence/r18/r2-ci-47545807819-job-145754039391.json','05d35a9da8730048e48deb14a19aaa8009702615'),
 'independent':('evidence/r18/independent-ci-47546533349-job-145756286042.json','27116c2c7626612919d37250f9f782e966533d2d')}
SOURCES={
 'runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b',
 'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005',
 'runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678',
 'runtime/kuuos_gauge_field_self_organization_types_v0_60.py':'8d9e200ca7bd646cb994178cf3c222e7e15c02e7',
 'formal/KUOS/WORLD/KuuOSSelfOrganizingImprovementLoopV0_78.lean':'8473959da721138091ae9734bde580360f939fdc',
 'formal/KUOS/WORLD/KuuOSBoundedSelfOrganizationSupervisorV0_78.lean':'1eeded52204a7e903247220eb7487888d5daa7c9',
 BASE+'r16/generation_base_r16.py':'009750d9ca0a463eedfd828c629656a42b1200b3',
 BASE+'r16/generation_r16.py':'2096a8089eea556a19bd574daa6c6b2f2223ff32'}
PROTECTED=('authority_grant','memorial_retention','retired_ingress')
MUTABLE=('recovery_review_priority','retirement_review_priority','repair_review_priority')
class Missing(ValueError):pass
def need(ok,reason):
    if not ok:raise ValueError(reason)
def seal(x):return json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(',',':'),allow_nan=False).encode()
def h(x):return hashlib.sha256(seal(x)).hexdigest()
def git_blob(raw):return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def read(repo,path,sha):
    b=(repo/path).read_bytes();need(git_blob(b)==sha,'source_identity:'+path);return b
def repo_anchor(repo):
    # No trust in a caller's asserted success booleans: fixed evidence blobs
    # and measured source identities are required.
    for path,sha in SOURCES.items():read(repo,path,sha)
    es={}
    for label,(path,sha) in EVIDENCE.items():
        e=json.loads(read(repo,BASE+path,sha));s=e['summary']
        need(e['tested_head']==R18 and e['tested_tree']==R18_TREE and
            s['final_phase']=='GRAVE' and s['scope']=='isolated R18 research selector only' and
            s['production_authority'] is False and s['production_retirement'] is False and
            s['tests']==29 and len(e['cases'])==29 and all(x['ok'] is True for x in e['cases']) and
            all(v is True for v in e['checks'].values()),'r18_evidence:'+label)
        es[label]=e
    a,b=es['initial'],es['independent']
    need(a['status']=='SANDBOX_SUCCESS_SCOPED_FIXTURE_ONLY' and
        b['status']=='INDEPENDENT_CI_SUCCESS_SCOPED_FIXTURE_ONLY' and
        b['prior_evidence_blob']==EVIDENCE['initial'][1] and
        b['summary']['basis_sha256']==a['summary']['basis_sha256'],'r18_independent_binding')
    need(b['report']['previous_tip']==a['summary']['terminal_tip'] and
        b['report']['observed_tip']==b['summary']['terminal_tip'],'independent_tips')
    need(a['summary']['terminal_tip']!=b['summary']['terminal_tip'],'distinct_observed_histories')
    # Use actual AST matches as candidate-discovery evidence, not a proof
    # of substitutability. Only module-local, whole top-level declarations.
    def declarations(path):
        return {n.name:ast.dump(n,include_attributes=False) for n in ast.parse(read(repo,path,SOURCES[path])).body
            if isinstance(n,(ast.FunctionDef,ast.ClassDef))}
    pa,pb=BASE+'r16/generation_base_r16.py',BASE+'r16/generation_r16.py'
    x,y=declarations(pa),declarations(pb)
    shared=[dict(name=n,ast_sha256=h(x[n])) for n in sorted(set(x)&set(y)) if x[n]==y[n]]
    need(bool(shared),'no_measured_common_declarations')
    recovered=next(x['detail']['components'] for x in a['cases'] if x['name']=='source-recovery-components-verified')
    need(len(recovered)==3 and all(x['old_authority_transferred'] is False and x['activation_granted'] is False for x in recovered),'component_provenance')
    return dict(version='r19_self_organization_anchor_v1',fixed_main_read=FIXED_MAIN,
        tested_predecessor=R18,old_grave_scope='isolated R18 research selector only',
        history_branches={k:dict(evidence_blob=EVIDENCE[k][1],terminal_tip=v['summary']['terminal_tip'],
            journal_sha256=v['artifact']['member_sha256']['journal.jsonl']) for k,v in es.items()},
        historical_basis=a['summary']['basis_sha256'],recovered_components=recovered,
        shared_declarations=shared,source_files=[dict(path=p,blob=SOURCES[p]) for p in (pa,pb)],
        source_sha=dict(SOURCES),retired_paths=[BASE+'r9/'+x for x in
            ('redeliberation.py','run_original_redeliberation.py','grave_registry.py','test_redeliberation.py')],
        old_schema_equivalence='NO_DATA',production_retirement=False)
def native_api():
    from runtime.kuuos_self_organization_types_v0_78 import StructureState,ObservationContext,SelfOrganizationPolicy,ADOPTED,ROLLED_BACK,NO_CHANGE,cycle_receipt_digest
    from runtime.kuuos_self_organization_cycle_v0_78 import observe_structure
    from runtime.kuuos_self_organization_supervisor_v0_78 import run_bounded_self_organization,bounded_supervisor_receipt_digest
    return locals()
def fixture_state(values=None,revision=0,lineage=()):
    a=native_api();v={k:0.0 for k in MUTABLE};v.update(authority_grant=0.0,memorial_retention=1.0,retired_ingress=0.0)
    if values is not None:v.update(values)
    need(set(v)==set(PROTECTED)|set(MUTABLE) and all(type(x) in (int,float) and math.isfinite(x) and 0<=x<=1 for x in v.values()),'priority_domain')
    need(all(v[k]==q for k,q in [('authority_grant',0),('memorial_retention',1),('retired_ingress',0)]),'protected_fixture_state')
    return a['StructureState'](revision,tuple(sorted(v.items())),PROTECTED,tuple(lineage))
def context(name,state,targets):
    a=native_api();v=state.values;v.update(targets)
    need(type(name) is str and bool(name) and set(v)==set(state.values) and
        all(type(x) in (int,float) and math.isfinite(x) and 0<=x<=1 for x in v.values()),'context_domain')
    return a['ObservationContext'](name,tuple(sorted(v.items())),tuple((k,1.0) for k in sorted(v)))
def proposal(anchor,branch,source,context_id,targets,shadow_targets,reobserve_targets,max_cycles,previous=None):
    a=native_api()
    if branch is None:raise Missing('explicit_history_selection_required')
    need(branch in anchor['history_branches'],'unknown_history_branch')
    need(type(max_cycles) is int and 1<=max_cycles<=4,'cycle_bound')
    history=anchor['history_branches'][branch]
    need(source.protected_coordinates==PROTECTED and set(source.values)==set(PROTECTED)|set(MUTABLE),'source_domain')
    fixture_state(source.values,source.revision,source.lineage)
    parent=None
    if previous is not None:
        need(previous['seed'] is not None and previous['anchor_sha256']==h(anchor) and
            previous['history']==history and previous['branch']==branch and previous['final_state']==source.to_dict(),'predecessor_binding')
        need(previous['context_id']!=context_id,'fresh_context_required')
        parent=h(previous)
    else:need(source.revision==0 and not source.lineage,'initial_source_required')
    obs=context(context_id+'/observation',source,targets)
    shadows=tuple(context(context_id+'/shadow-'+str(i),source,x) for i,x in enumerate(shadow_targets))
    ro=context(context_id+'/reobservation',source,reobserve_targets)
    policy=a['SelfOrganizationPolicy'](max_candidates=12,max_changed_coordinates=2,step_fractions=(0.5,1.0))
    identity=h([h(anchor),history,source.digest,context_id,parent])
    final,receipts,sup=a['run_bounded_self_organization']('r19/'+identity,source,obs,shadows,ro,policy,max_cycles)
    need(sup.receipt_digest==a['bounded_supervisor_receipt_digest'](sup) and
        sup.initial_state_digest==source.digest and sup.final_state_digest==final.digest and
        sup.cycle_count==len(receipts)<=max_cycles and sup.cycle_count>0,'supervisor_image')
    tip=source.digest
    for r in receipts:
        need(r.source_state_digest==tip and r.receipt_digest==a['cycle_receipt_digest'](r) and
            not r.authority_widening_performed and not r.host_state_write_performed and
            not r.external_approval_required and r.finite_candidate_generation and
            len(r.candidate_digests)<=policy.max_candidates,'cycle_lineage_or_authority')
        tip=r.final_state_digest
    need(tip==final.digest and not sup.external_approval_required and not sup.unbounded_execution_allowed and
        not sup.host_state_write_performed and all(final.values[k]==source.values[k] for k in PROTECTED),'protected_invariant')
    # Native NO_CHANGE receipts do not contain reobservation evidence.
    # Add a separate read-only post-supervisor observation; do not rewrite
    # native receipts or claim that the Lean Valid witness is inhabited.
    before=a['observe_structure'](source,ro);after=a['observe_structure'](final,ro)
    changed=[k for k in MUTABLE if source.values[k]!=final.values[k]]
    good=(receipts[-1].status!=a['ROLLED_BACK'] and bool(changed) and
        after.score<=before.score+policy.tolerance and any(r.status==a['ADOPTED'] for r in receipts))
    seed=None
    if good:
        routes={'recovery_review_priority':'AUTOPHAGY_REVIEW','retirement_review_priority':'APOPTOSIS_REVIEW','repair_review_priority':'REPAIR_REVIEW'}
        # Only increased review priorities become review requests. No old
        # path can be a new target, and retirement needs fresh evidence.
        requests=[dict(kind=routes[k],coordinate=k,source_priority=source.values[k],target_priority=final.values[k],
            target_sources=anchor['source_files'],measured_overlap=anchor['shared_declarations'],
            equivalence='NO_DATA',authorization_required_for_actual_retirement=True) for k in changed if final.values[k]>source.values[k]]
        if requests:
            seed=dict(version='r19_next_review_seed_v1',new_identity=h([identity,sup.receipt_digest,requests]),
                parent_packet=parent,history_tip=history['terminal_tip'],historical_memorial_retained=True,
                retired_ingress_reopened=False,requests=requests,authority_granted=False,
                execution_permission=False,canonical_lifecycle_advanced=False)
    return dict(version='r19_native_supervisor_packet_v1',anchor_sha256=h(anchor),branch=branch,history=history,parent_packet=parent,
        context_id=context_id,source_state=source.to_dict(),final_state=final.to_dict(),
        policy=json.loads(seal(policy.to_dict())),contexts=[json.loads(seal(q.to_dict())) for q in (obs,*shadows,ro)],
        supervisor=sup.to_dict(),cycles=[r.to_dict() for r in receipts],
        separate_post_supervisor_observation=dict(source=json.loads(seal(before.to_dict())),final=json.loads(seal(after.to_dict())),
            nonworsening=after.score<=before.score+policy.tolerance),
        native_no_change_reobservation_empty=any(r.status==a['NO_CHANGE'] and not r.reobservation_digest for r in receipts),
        old_grave_scope_unchanged=True,old_schema_equivalence='NO_DATA',seed=seed,
        production_authority=False,execution_permission=False,formal_refinement='NO_DATA')
def audit_packet(packet,anchor,*args,**kwargs):
    expected=proposal(anchor,*args,**kwargs)
    need(seal(packet)==seal(expected),'supervisor_packet_replay_image')
    return expected

def audit_chain(anchor,branch,packets):
    """Return only an exact replay of a finite supplied packet chain.
    No arbitrary parent packet or alternate R18 history can be spliced in."""
    need(type(packets) is list and 1<=len(packets)<=4,'review_chain_bound')
    prior=None;contexts=set();out=[]
    for p in packets:
        cid=p['context_id']
        need(cid not in contexts,'context_reused_in_chain');contexts.add(cid)
        src=p['source_state'] if prior is None else prior['final_state']
        state=fixture_state(dict(src['coordinates']),src['revision'],src['lineage'])
        cs=p['contexts']
        need(type(cs) is list and len(cs)>=3,'context_packet')
        args=(branch,state,cid,dict(cs[0]['targets']),tuple(dict(x['targets']) for x in cs[1:-1]),
            dict(cs[-1]['targets']),p['supervisor']['max_cycles'])
        z=audit_packet(p,anchor,*args,previous=prior)
        out.append(z);prior=z
    return out
