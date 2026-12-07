"""Independent R5 certification: exact full recomputation and source-derived reconciliation.

The two runtime modes repeat the original R5 calculation on a fresh runner.
The structural oracle independently derives root and record identities, reachability,
scope changes and refusals from the fixed R23 and R29/R30 data. No new issuer,
missing-original authentication, general formal refinement or production authority.
"""
import json,sys,tempfile,shutil
from collections import defaultdict
from pathlib import Path
from . import reassemble_read_boundary_v9_r5 as candidate
from research.minimal_core.memoryos.inputs import CORE,blob,h,seal,need,read_members
from research.minimal_core.r23 import memory_image as codec
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r5-read-boundary'
CANDIDATE='64e02ede12c4f76a91905fd322a62018ef39e748'
CANDIDATE_TREE='78c5d75d53ff9d0455f0119c321763e7b3bfe674'
SAVED='73105fea3b8bf8c9dc64c2c4dcf69f83b2809bcb'
SAVED_TREE='baf1ee26bfd3831ba186a61e33db45c93a88802a'
SOURCE='d978e35403e71392f42317992bcd53b216dcea14'
RECEIPT='dbf62ea20f76051bcd8143521d09e650165650ae'
RESULT='cde4ca54b55ec3276cedc8903737f5bbf37454233410c8a76e50935a83ae38a5'
STATUS='SCOPED_REASSEMBLY_V9_R5_INDEPENDENT_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def write(p,v):candidate.write(p,v)
def inventory(p):
    p=Path(p);entries=list(p.rglob('*'))
    need(all(not x.is_symlink() and (x.is_dir() or x.is_file()) for x in entries),'unsafe_evidence')
    return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in sorted(entries) if x.is_file()}
def canonical(p):
    p=Path(p);raw=p.read_bytes();v=json.loads(raw)
    need(seal(v)+b'\n'==raw,'noncanonical:'+p.name)
    return v

def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'candidate_receipt_pin')
    need(git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE and git('rev-parse',CANDIDATE+'^{tree}').decode().strip()==CANDIDATE_TREE and git('rev-parse',SAVED+'^{tree}').decode().strip()==SAVED_TREE,'fixed_candidate_and_saved_tree')
    extra={'r36/witness_handover.py':'5206bcdb7fa4b774336465a00ba4aa5be381c953','r40/immediate_observation.py':'75c7e0cfd2ba21021fd1df79d4043d51f9c58e49','r23/memory_image.py':'558ea0c5707d87ec90b36b8e6944f6f909f1cfce'}
    for rel,pin in extra.items():need(blob(CORE/rel)==pin,'additional_native_pin:'+rel)
    rec=read(PRE/'receipt.json');actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==6 and actual['result.json']==RESULT,'all_six_sandbox_bytes')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47811229263' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'sandbox_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R4D 13 sandbox and 16 independent files, 12 deterministic common files, 56 stage obligations')==2,'sandbox_preflight')
    candidate.verify_prior()
    print('PASS R5 fixed candidate tree, all six sandbox bytes and R4D independent predecessor',flush=True)
    return rec

def source_oracle():
    r4=candidate.R4;b,pin,pins,inv=r4.r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r5-independent-exact-') as tmp:
        directory=r4.r2.v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        members=read_members(directory)
        need(len(members)==12 and {k:h(v) for k,v in members.items()}==pins,'exact_twelve_R23_members')
        graph=json.loads(members['provenance-image.json']);roots=json.loads(members['root-inventory.json']);image=json.loads(members['memory-image.json'])
        need(len(graph)==99 and len(roots)==25 and roots==inv,'root_and_causal_inventory')
        objects={k:codec.unpack(image,k,v['sha256']) for k,v in roots.items()}
        need(all(h(objects[k])==v['sha256'] for k,v in roots.items()),'all_original_root_bytes')
        root_bindings={};by_origin=defaultdict(list)
        for k in sorted(roots):
            label,kind=k.split('/')
            n=0 if kind in ('basis','profile') else len(objects[label+'/journal'].splitlines())
            origin=f'{label}:{n}'
            need(origin in graph,'original_root_origin')
            identity=digest([pins['memory-image.json'],pins['provenance-image.json'],pins['root-inventory.json'],k,roots[k]['sha256'],origin])
            root_bindings[k]=dict(key=k,content_sha256=roots[k]['sha256'],origin=origin,identity=identity)
            by_origin[origin].append(k)
        need(len({v['identity'] for v in root_bindings.values()})==25,'distinct_root_identities')
        need(objects['r18-independent/basis']==objects['r18-initial/basis'] and root_bindings['r18-independent/basis']['identity']!=root_bindings['r18-initial/basis']['identity'],'equal_bytes_distinct_roots')
        # Compute all ancestors by fixed-point expansion, not by invoking
        # the original archive gate or the R5 candidate's closure helper.
        anc={n:{n} for n in graph}
        for n,parents in graph.items():need(set(parents)<=set(graph),'unknown_parent')
        for _ in range(len(graph)):
            nxt={n:anc[n].union(*(anc[p] for p in graph[n])) for n in graph}
            if nxt==anc:break
            anc=nxt
        else:raise ValueError('closure_not_stable')
        need(all(n not in anc[p] for n,parents in graph.items() for p in parents),'causal_cycle')
    rows=[json.loads(x) for x in (r4.r3.PRE/'r29_segments.jsonl').read_bytes().splitlines()]
    atlas=read(r4.r3.PRE/'shared_atlas.json');need(len(atlas['objects'])==1,'atlas_domain')
    oid=next(iter(atlas['objects']));need(digest(atlas['objects'][oid])==oid,'atlas_identity')
    need(len(rows)==len(atlas['bindings'])==920,'record_domain')
    refs=[];relations=[]
    for i,(row,binding) in enumerate(zip(rows,atlas['bindings'],strict=True)):
        n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
        origin=f"{row['history']}:{n}"
        expected=dict(index=i,record_sha256=digest(row),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=origin,atlas_sha256=oid,kind=row['kind'],authority_granted=False)
        need(binding==expected and origin in graph and row['authority_granted'] is False,'source_record_identity')
        ref=dict(index=i,binding_sha256=digest(binding),record_sha256=digest(row),origin=origin)
        refs.append(ref);relations.append(dict(ref,archive_roots_same_origin=by_origin.get(origin,[]),candidate_is_read_evidence=False,authority=False))
    need(len({x['record_sha256'] for x in refs})==len({x['binding_sha256'] for x in refs})==920,'distinct_record_bindings')
    retained=read(candidate.PRE/'r32/bound-transition-receipts.json')
    need(len(retained)==920 and all(all(row[k]==v for k,v in ref.items()) for ref,row in zip(refs,retained,strict=True)),'R4D_record_identity')
    return root_bindings,graph,anc,refs,relations

def reconcile(folder,oracle):
    folder=Path(folder);root_bindings,graph,anc,refs,relations=oracle
    report=canonical(folder/'result.json');r33=canonical(folder/'r33-original-regressions.json')
    need(report['status']==candidate.STATUS and all(report[k] is False for k in ('full_integration','production_authority','execution_permission','lean_executed','original_R33_R1_recovered','original_R33_R2_certified','original_r24_r25_authentication')),'bounded_claim')
    need(r33['status']=='LOCAL_SCOPED_PASS' and r33['bindings']==root_bindings and r33['roots']==25 and r33['causal_nodes']==99 and all(r33[k] is False for k in ('production_authority','actual_revocation','lean_executed')),'R33_binding_inventory')
    blocked=sum(len(anc[v['origin']]) for v in root_bindings.values())
    need(r33['revocation_pairs']==25*99==2475 and blocked==1155==r33['blocked'] and r33['allowed']==1320,'all_R33_revocation_pairs')
    checks=['all_scoped_root_revocations','same_bytes_distinct_causal_identity','grave_refresh_without_lifecycle_mutation','post_grave_successor_profile_readonly','external_trust_assumption_visible']
    rejects=['content_equal_cross_stream','revoked_origin_cannot_be_relabelled','other_label_is_not_substitute','stale_point_with_external_latest','missing_external_point','synthetic_comparison_has_no_binding','origin_argument_not_accepted','stale_read_evidence_after_configuration','new_context_excludes_basis','active_resurrection','wrong_grave_tip','wrong_successor','wrong_memorial','wrong_source','unknown_revocation','forged_authority','checkpoint_changed_during_read','altered_graph','missing_member']
    need(r33['checks']==checks and r33['rejections']==rejects,'R33_named_regressions')
    actual=canonical(folder/'binding-root-relations.json')
    need(actual==relations and len(actual)==920,'all_binding_root_relations')
    associated=sum(bool(x['archive_roots_same_origin']) for x in relations)
    need(associated==135,'same_origin_association_count')
    labels=sorted({k.split('/')[0] for k in root_bindings})
    allcontexts={k:'all' for k in labels}
    revoked=['r22-independent-g3:0']
    narrow={**allcontexts,'r18-initial':'memorial'}
    sequence=[('genesis',allcontexts,[]),('revoked',allcontexts,revoked),('narrowed',narrow,revoked),('reactivated',allcontexts,revoked),('coordinator_transferred',allcontexts,revoked)]
    synthetic=['r32-binding/'+x['record_sha256'] for x in refs]
    need(len(set(synthetic))==920 and not set(synthetic)&set(root_bindings),'separate_read_domains')
    refusals=digest([[k,'Missing','NO_DATA:unbound_object'] for k in synthetic])
    expected=[]
    for name,contexts,rev in sequence:
        revset=set(rev)
        roots=[k for k,v in root_bindings.items() if not anc[v['origin']]&revset and (contexts[k.split('/')[0]]=='all' or k.endswith('/'+contexts[k.split('/')[0]]))]
        eligible=[x for x in refs if not anc[x['origin']]&revset]
        expected.append(dict(name=name,contexts=contexts,revoked=rev,archive_accepted=roots,archive_read=len(roots),archive_refused=25-len(roots),synthetic_refused=920,synthetic_refusal_digest=refusals,view_eligible=len(eligible),view_held=920-len(eligible),view_eligible_digest=digest(eligible),authority=False))
    need(canonical(folder/'read-boundary-stages.json')==expected,'all_five_scope_and_revocation_stages')
    faults=[
      ('bound_view_proposal_not_read_evidence','Held','HOLD:stale_coordinator_evidence'),
      ('synthetic_scalar','Missing','NO_DATA:unbound_object'),
      ('stale_scalar','Held','HOLD:stale_checkpoint_evidence'),
      ('stale_bundle','Held','HOLD:stale_checkpoint_evidence'),
      ('ABA_bundle','Held','HOLD:stale_checkpoint_evidence'),
      ('retired_coordinator','Held','HOLD:inactive_coordinator'),
      ('stale_term','Held','HOLD:stale_coordinator_evidence')]
    need(canonical(folder/'boundary-refusals.json')==[dict(name=n,exception=e,reason=r) for n,e,r in faults],'exact_boundary_refusals')
    reads=[x['archive_read'] for x in expected];views=[x['view_eligible'] for x in expected]
    need(reads==[25,17,15,17,17] and views==[920,580,580,580,580],'derived_stage_counts')
    need(report['bindings']==920 and report['genuine_roots']==25 and report['stages']==5 and report['archive_reads']==reads and report['synthetic_refusals']==4600 and report['view_guard_pairs']==9200 and report['boundary_faults']==len(faults) and report['same_origin_associations']==associated and report['r33_revocation_pairs']==2475,'summary_reconciliation')
    stats=report['history_final'];need(report['lazy_budget']==stats['budget']==16384 and 0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'] and stats['retirements']==1,'bounded_template_residency')
    return dict(bindings=920,roots=25,causal_nodes=99,stage_count=5,archive_reads=reads,view_eligible=views,synthetic_refusals=4600,view_guard_pairs=9200,view_holds=2*sum(x['view_held'] for x in expected),same_origin_associations=associated,r33_revocation_pairs=2475,r33_allowed=1320,r33_held=1155,r33_checks=len(checks),r33_refusals=len(rejects),boundary_refusals=len(faults),all_root_identities_recomputed=True,all_record_identities_recomputed=True,all_stage_digests_recomputed=True,full_integration=False,authority=False)

def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out))
    rec=verify_prior();expected=dict(rec['files']);expected.pop('preflight.log')
    need(len(expected)==5 and inventory(normal)==inventory(optimized)==expected,'all_five_recomputed_bytes')
    oracle=source_oracle();relation=reconcile(normal,oracle)
    need(reconcile(optimized,oracle)==reconcile(PRE,oracle)==relation,'independent_structural_equality')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=6,deterministic_files=5,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=relation,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary)
    print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        verify_prior();reconcile(PRE,source_oracle());print('PASS independent R5 source-derived reconciliation',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
