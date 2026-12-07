"""Independent R4D certification: repeat all finite calculations on a fresh runner.

In addition to exact evidence comparison, reconstruct all binding state
digests, transition lineages and revocation counts from the pinned inputs.
This does not recover lost authentication or certify general Lean semantics.
"""
import json,sys,shutil,tempfile
from collections import Counter
from itertools import product
from pathlib import Path
from . import recompute_c60_and_bound_views_v9_r4d as candidate
from . import recompute_c60_and_bound_views_v9_r4 as r4
from research.minimal_core.memoryos.inputs import CORE,blob,h,seal,need,read_members
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r4d-c60-and-bound-views'
CANDIDATE='0fabee158b8b24c191f2ab350a8988f5e6698803'
SAVED='394ada0b7c446de030eafc78db6ad121d1b65d7f'
SOURCE='2ea12cb08beca0bdd1d92c50fe6f931b7a30c0ea'
RECEIPT='770e080c0dfed713d351fd120a12636ab592d2bc'
RESULT='ff14940f72c0ec770651fe6f445f4ba8a0d679902f46b7b69d01068c1af9d3f9'
STATUS='SCOPED_REASSEMBLY_V9_R4D_INDEPENDENT_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def inventory(p):
    p=Path(p)
    entries=list(p.rglob('*'))
    need(all(not x.is_symlink() and (x.is_file() or x.is_dir()) for x in entries),'unsafe_evidence')
    return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in sorted(entries) if x.is_file()}
def canonical(p):
    raw=p.read_bytes();v=json.loads(raw)
    need(seal(v)+b'\n'==raw,'noncanonical:'+p.name)
    return v
def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'candidate_receipt_pin')
    need(git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE,'saved_parent')
    rec=read(PRE/'receipt.json')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==13 and actual['result.json']==RESULT,'all_13_sandbox_bytes')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47809000660' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'sandbox_receipt_scope')
    text=(PRE/'preflight.log').read_text()
    need(text.count('PASS R4D exact malformed pin corrected, original strict pin, fixture compile and R23 preflight')==2,'sandbox_preflight_modes')
    candidate.checked_sources()
    print('PASS retained R4D source, receipt and all 13 sandbox file hashes',flush=True)
    return rec
def graph_input():
    b,pin,pins,inv=r4.r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r4d-independent-r23-') as t:
        d=r4.r2.v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
        members=read_members(d)
        need(len(members)==12 and {k:h(v) for k,v in members.items()}==pins,'exact_R23_members')
        graph=json.loads(members['provenance-image.json'])
        need(len(graph)==99,'provenance_domain')
        return graph
def closures(graph):
    result={}
    for n in graph:
        reached={n};todo=[n]
        while todo:
            cur=todo.pop()
            need(cur in graph,'unknown_parent')
            for p in graph[cur]:
                if p not in reached:reached.add(p);todo.append(p)
        result[n]=reached
    # Independently reject any proper cyclic parent path.
    need(all(n not in result[p] for n,ps in graph.items() for p in ps),'provenance_cycle')
    return result
def reconcile(folder,graph):
    folder=Path(folder);summary=canonical(folder/'result.json')
    geom=canonical(folder/'r28/geometry-result.json')
    gresult=canonical(folder/'r28/result.json')
    viewres=canonical(folder/'r32/result.json')
    need(summary['status']=='SCOPED_REASSEMBLY_V9_R4D_C60_AND_BOUND_VIEWS_PASS' and summary['r28']==gresult and summary['r32']==viewres,'summary_binding')
    need(all(v is False for k,v in summary.items() if k.startswith('original_') or k in ('full_integration','production_authority','execution_permission','lean_executed')),'unproved_scope')
    prior=read(r4.REC/'r28_local/r28_result.json')
    need(blob(r4.REC/'r28_local/r28_result.json')==r4.R28_RESULT and geom=={k:prior[k] for k in geom},'original_geometry_result')
    need(gresult['geometry']==geom['geometry'] and gresult['counts']==geom['counts'] and gresult['r28_original_geometry_result_equal'] is True,'geometry_result_binding')
    need(geom['geometry']['vertices']==60 and geom['geometry']['edges']==90 and geom['geometry']['faces']==32 and geom['geometry']['flags']==360 and geom['counts']['mixed_diagonal_rejections']==7680,'geometry_counts')
    anchors=canonical(folder/'r28/flag-anchors.json')
    gm=r4.geometry_module()
    flags=list(product(gm.edges,range(2),range(2)))
    expect=[]
    for e,i,j in flags:
        v=gm.edgeEndpoints(e)[i];f=gm.faceAt(e,j)
        need(gm.inc(('vertex',v),('edge',e)) and gm.inc(('edge',e),('face',f)) and gm.inc(('vertex',v),('face',f)),'independent_flag_incidence')
        expect.append(dict(flag=json.loads(seal([e,i,j])),anchor=digest([e,i,j,v,f])))
    need(anchors==expect and len(anchors)==len({x['anchor'] for x in anchors})==360,'all_flag_anchors')
    # Link archived R29 windows to their source records, not just counts.
    pre=r4.r3.PRE
    rows=[json.loads(x) for x in (pre/'r29_segments.jsonl').read_bytes().splitlines()]
    windows=[x for x in rows if x['kind']=='archived_signed_replay']
    placements=canonical(folder/'r28/r29-flag-bindings.json')
    need(len(windows)==len(placements)==64 and gresult['r29_flags']==dict(flags=360,shared_edge_pairs=11520,window_flag_bindings=23040),'window_inventory')
    ah=digest([a['anchor'] for a in anchors])
    for w,p in zip(windows,placements,strict=True):
        need(p['record_sha256']==digest(w) and p['effect_sha256']==w['effect_sha256'] and p['history']==w['history'] and p['start']==w['start'] and p['flag_anchor_digest']==ah and p['authority'] is False,'window_flag_source')
    # Independent source-derived binding references.
    atlas=read(pre/'shared_atlas.json')
    need(len(atlas['objects'])==1 and len(atlas['bindings'])==len(rows)==920,'source_binding_inventory')
    atlas_id=next(iter(atlas['objects']))
    need(digest(atlas['objects'][atlas_id])==atlas_id,'atlas_identity')
    refs=[]
    for i,(b,row) in enumerate(zip(atlas['bindings'],rows,strict=True)):
        n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
        origin=f"{row['history']}:{n}"
        expected=dict(index=i,record_sha256=digest(row),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=origin,atlas_sha256=atlas_id,kind=row['kind'],authority_granted=False)
        need(b==expected and origin in graph and row['authority_granted'] is False,'source_binding')
        refs.append(dict(index=i,binding_sha256=digest(b),record_sha256=digest(row),origin=origin))
    need(len({r['binding_sha256'] for r in refs})==len({r['record_sha256'] for r in refs})==920,'distinct_source_records')
    # Compare actual restored catalogue inventory to the historical manifest.
    historical=read(r4.CAP/'restart_manifest.json')
    pins={x['path'][len('views/'):]:x['sha256'] for x in historical['r32']['files'] if x['path'].startswith('views/')}
    cat=canonical(folder/'r32/catalog-inventory.json')
    need(cat==pins and len(cat)==20,'catalog_original_pins')
    views=canonical(folder/'r32/view-bindings.json')
    by_view={(v['root'],v['mode']):v for v in views}
    need(len(views)==len(by_view)==18 and set(by_view)==set(product(range(9),('coarse','exact'))),'view_domain')
    for v in views:
        need(v['accepted']==920 and v['binding_refs_sha256']==digest(refs) and 'manifests/'+v['view_pin']+'.json' in cat and v['authority'] is False,'view_binding_refs')
    # Reconstruct every complete state and every transition digest from
    # primitive JSON and SHA-256, without invoking the transaction kernel.
    schedule=viewres['native_R31_candidate_schedule']
    need([(x['root'],x['mode']) for x in schedule]==[(0,'coarse'),(2,'exact'),(5,'coarse'),(8,'exact')],'stage_schedule')
    r31=read(r4.PRE/'r31/r2/r31_r2_result.json')
    cycles=[json.loads(x) for x in (r4.PRE/'r31/r2/r31_r2_cycles.jsonl').read_bytes().splitlines()]
    for stage,native in zip(schedule,r31['sequence'],strict=True):
        items=[x for x in cycles if x['cycle_id'].split('/')[0]==native['name']]
        need(len(items)==native['cycles'] and items[-1]['status']=='NO_CHANGE' and items[-1]['final_support']==native['final_support'] and stage['support']==native['final_support'] and stage['mode']==native['mode'] and stage['native_final']==items[-1]['final_digest'] and stage['native_receipt']==items[-1]['receipt_sha256'],'native_schedule_binding')
        need(all(digest({k:v for k,v in x.items() if k!='receipt_sha256'})==x['receipt_sha256'] for x in items),'native_cycle_receipt')
    receipts=canonical(folder/'r32/bound-transition-receipts.json')
    need(len(receipts)==920,'transition_domain')
    counts=Counter();finals=set()
    def view(root,mode):
        return dict(root=root,mode=mode,pin=by_view[root,mode]['view_pin'])
    for ref,rec in zip(refs,receipts,strict=True):
        need(all(rec[k]==v for k,v in ref.items()) and rec['authority'] is False and len(rec['stages'])==4,'transition_binding')
        bound={k:ref[k] for k in ('index','binding_sha256','record_sha256')}
        inner=dict(origin=ref['origin'],view=view(0,'coarse'),revision=0,lineage=digest(['r32',ref['origin']]))
        for stage,actual in zip(schedule,rec['stages'],strict=True):
            old=digest(dict(bound,inner=inner))
            target=view(stage['root'],stage['mode'])
            if target==inner['view']:status='NO_CHANGE'
            else:
                status='ADOPTED_LOCAL_VIEW'
                inner=dict(origin=ref['origin'],view=target,revision=inner['revision']+1,lineage=digest(dict(parent=inner['lineage'],source=digest(inner),target=target,context=stage['mode'],revocation_epoch=digest([]))))
            new=digest(dict(bound,inner=inner))
            expect=dict(stage,status=status,source=old,result=new,lineage=inner['lineage'],revision=inner['revision'])
            need(actual==expect,'transition_digest:'+str(ref['index']))
            counts[status]+=1
        need(inner['revision']==3,'final_revision')
        finals.add(digest(dict(bound,inner=inner)))
    need(counts==Counter(NO_CHANGE=920,ADOPTED_LOCAL_VIEW=2760) and len(finals)==920,'all_transition_digests')
    # Recompute every finite revocation relation by explicit graph traversal.
    anc=closures(graph)
    holds=2*sum(len(anc[r['origin']]) for r in refs)
    guard_pairs=2*len(refs)*len(graph)
    need(holds==87404 and guard_pairs==182160 and holds==viewres['counts']['hypothetical_holds'] and guard_pairs==viewres['counts']['revocation_guard_pairs'],'all_revocation_relations')
    mixed=canonical(folder/'r32/mixed-revocation-batches.json')
    need(mixed==viewres['mixed_batches'] and len(mixed)==2 and {x['mode'] for x in mixed}=={'coarse','exact'},'mixed_batch_modes')
    for x in mixed:
        held=sum(x['revoked'] in anc[r['origin']] for r in refs)
        need(x['held']==held and x['accepted']==920-held and 0<held<920 and x['payload_sha256']==by_view[0,x['mode']]['payload_sha256'] and x['authority'] is False,'mixed_revocation')
    fixture=canonical(folder/'r32/cross-binding-fixture.json')
    a,b=refs[fixture['first_index']],refs[fixture['second_index']]
    multiplicity=Counter(x['origin'] for x in refs)
    need(a!=b and a['origin']==b['origin']==fixture['origin'] and a['record_sha256']!=b['record_sha256'] and fixture['distinct_record_sha256'] is True and sum(n>1 for n in multiplicity.values())==fixture['shared_origin_groups']==49,'same_origin_counterexample')
    faults={'cross_binding_same_origin','changed_context','revoked_origin','changed_revocation_epoch','stale_bound_state','cross_record','cross_binding','authority_injection','missing_binding','missing_record','boolean_binding_index','duplicate_binding','unknown_revocation','boolean_root','invalid_context','revocation_schema','missing_exact','corrupt_exact'}
    need(set(viewres['faults'])==faults and len(viewres['faults'])==len(faults),'fault_inventory')
    need(all(viewres[k] is True for k in ('all_held_no_payload','empty_no_payload','coarse_without_exact','exact_without_coarse','mode_local_file_io_only','native_schedule_replayed_not_reexecuted')) and viewres['authority'] is False and viewres['production_authority'] is False and viewres['full_integration'] is False,'finite_readonly_scope')
    return dict(flag_anchors=360,r29_window_sources=64,r29_flag_placements=23040,geometry_original_equal=True,mixed_diagonal_rejections=7680,bindings=920,views=18,view_binding_pairs=16560,catalog_files=20,transition_digests=3680,local_adoptions=2760,no_change=920,distinct_final_states=920,revocation_guard_pairs=guard_pairs,hypothetical_holds=holds,shared_origin_groups=49,faults=len(faults),full_integration=False,authority=False)
def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out))
    rec=verify_prior();expected=dict(rec['files']);expected.pop('preflight.log')
    need(len(expected)==12 and inventory(normal)==inventory(optimized)==expected,'all_recomputed_bytes')
    graph=graph_input()
    relation=reconcile(normal,graph)
    need(reconcile(optimized,graph)==reconcile(PRE,graph)==relation,'independent_structural_equality')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    r4.write(out/'structural-reconciliation.json',relation)
    report=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=13,deterministic_files=12,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=relation,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r27_merkle=False,original_r28_full_replay=False,original_r29_full_replay=False,original_r30_full_replay=False,original_r31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    r4.write(out/'independent-comparison.json',report)
    print(json.dumps(report,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();reconcile(PRE,graph_input());print('PASS independent structural check of retained evidence',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
