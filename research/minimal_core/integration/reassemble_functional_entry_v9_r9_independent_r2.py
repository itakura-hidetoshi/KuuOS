"""Independent R9 R2: exact source-derived candidates and typed module/path counts.

Re-execute both original functional fixtures on another runner in normal
and optimized modes. Independently enumerate AST observations and candidate
sets, preserve ambiguous and unresolved occurrences, and compare observed
module identities and readout partitions. No proof of complete imports,
production isolation, new credentials, or full operational integration.
"""
import ast,json,sys,shutil
from pathlib import Path,PurePosixPath
from collections import Counter,defaultdict
from . import reassemble_functional_entry_v9_r9 as candidate
from . import reassemble_functional_entry_v9_r9_independent as failed_r1
from . import reassembly_frontier as f
from . import reassemble_runtime_boundary_v9_r6_independent as r6
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

PRE=CORE/'evidence/integration/reassembly-v9-r9-functional-entry'
CANDIDATE='99342936af1b20705a6482ffbe9b8d0b0b3f1af1'
CANDIDATE_TREE='a6ae45ce90269d5aa4c4a74dc644d7deb48f8b28'
SAVED='0d0f80c268280e922b7b039a1cd163a39aa5186b'
SAVED_TREE='f131e2f746670c142b187b56cc36dd20e52f472f'
SOURCE='a079e4c25efe193225e8730e76627cd3813e0778'
PROBE='fc885fc48b7c229a94897852955e5fce1b3b98e5'
ADAPTER='ec069374bf02bcfb4f3197d3474d5bb2a9496f00'
R8_ADAPTER='716af346ec734defa72e6e9942c2d2b99824f1d7'
RECEIPT='95ba9a9a9f8f9840982e9e3d62f4391998a92ccb'
RESULT='240752c501af898bd6d924227408853fa267736cb3c48c97ad5b6c72a39c8436'
DEPENDENCIES='9191722b93ee47913fc820a89704570dbae56a323e0013972e622ee1ae243f81'
STATUS='SCOPED_REASSEMBLY_V9_R9_INDEPENDENT_R2_PASS'
FAILED='71782dc44534be532bfcc7e27e03ffe9e6fbf2e9'
FAILED_TREE='8f0cee24c80614cafefca6fea400f7b7f1b03cb8'
FAILED_SAVED='ff50fcffb1865b97e7e386da06441af00cbc8baa'
FAILED_SAVED_TREE='5da08665a8cad4e8de298a48da25af07f67826aa'
FAIL_DIR=CORE/'evidence/integration/reassembly-v9-r9-independent-failure-47832753060-1'
FAIL_LOG='75c7c74d940951280654a14f0042951261a9c33c152caafac031e33343478bdf'
FAIL_ARTIFACT_SHA256='afc5947a75cc48e0a19e0e4478a43ec645002da0d419763adcad2888b04c5bea'
EXPECTED_ALIAS=dict(path='research/minimal_core/r23/memory_image.py',blob='558ea0c5707d87ec90b36b8e6944f6f909f1cfce',domain='retained_research',module_names=['memory_image','research.minimal_core.r23.memory_image'],module_object_identity_certified=False)

def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def inventory(p):return candidate.prior.inventory(p)
def canonical(p):
    raw=Path(p).read_bytes();x=json.loads(raw)
    need(seal(x)+b'\n'==raw,'canonical:'+Path(p).name);return x
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if k not in ('receipt.json','preflight.log') and Path(k).name not in ('timing.json','reuse-timing.json') and not k.startswith('optimized-timings/')}

def alias_groups(a,b):
    # Module names and resolved source paths inhabit different domains.
    # Even equal bytes do not establish Python module object identity.
    groups={}
    for name,obs in (('partial',a),('read',b)):
        by_path=defaultdict(list)
        for x in obs['loaded_modules']:by_path[x['path']].append(x)
        aliases=[]
        for path,rows in sorted(by_path.items()):
            if len(rows)==1:continue
            need(len({(x['blob'],x['domain']) for x in rows})==1,'module_alias_source_conflict')
            aliases.append(dict(path=path,blob=rows[0]['blob'],domain=rows[0]['domain'],module_names=sorted(x['module'] for x in rows),module_object_identity_certified=False))
        groups[name]=aliases
    need(groups=={'partial':[],'read':[EXPECTED_ALIAS]},'exact_retained_module_alias')
    return groups

def verify_failed_r1():
    need(blob(Path(failed_r1.__file__))=='f775bc2f5b13e35da7954d4e194486657b6e273a','failed_verifier_pin')
    need(f.object_tree(FAILED)==FAILED_TREE and f.object_tree(FAILED_SAVED)==FAILED_SAVED_TREE and f.git('rev-parse',FAILED_SAVED+'^').decode().strip()==FAILED and f.git('rev-parse',FAILED+'^').decode().strip()==SAVED,'failed_fixed_history')
    log=FAIL_DIR/'reassembly-v9-r9-independent-preflight.log';head=FAIL_DIR/'tested-head.txt'
    need({p.name for p in FAIL_DIR.iterdir()}=={log.name,head.name},'failed_ordinary_inventory')
    need(blob(log)=='c2e99e78766d294f3bbbaf74d7e267e4e2f452e3' and h(log.read_bytes())==FAIL_LOG and len(log.read_bytes())==2410 and blob(head)=='db815ea65b05b66e1a9a26be4aa9f55895b32bf9' and head.read_text()==FAILED+'\n','failed_ordinary_bytes')
    text=log.read_text()
    need('PASS all 37 R9 sandbox hashes, 26 deterministic outputs and R8 independent predecessor' in text and "ValueError: actual_module_reconciliation" in text and "(117,59,172,3)" in text,'failure_boundary')
    a=canonical(PRE/'partial-observation.json');b=canonical(PRE/'read-observation.json');c=canonical(PRE/'activation-reconciliation.json')
    oracle=source_oracle()
    try:failed_r1.module_inventory(a,b,c,oracle)
    except ValueError as ex:need(str(ex)=='actual_module_reconciliation','different_original_failure')
    else:raise ValueError('original_failure_not_reproduced')
    groups=alias_groups(a,b)
    fixed,_=module_inventory(a,b,c,oracle)
    need(fixed==c,'corrected_path_reconciliation')
    record=dict(status='ORIGINAL_COUNT_DOMAIN_FAILURE_REPRODUCED',failed_run=47832753060,failed_job=146675624508,failed_head=FAILED,failed_saved_head=FAILED_SAVED,failed_log_sha256=FAIL_LOG,failed_log_bytes=2410,artifact_id=16065662553,artifact_sha256=FAIL_ARTIFACT_SHA256,artifact_bytes=1000,artifact_audit_scope='prior turn-time direct ZIP byte and CRC check; ordinary member SHA-256 verified here, no new download claimed by CI',old_expected_path_counts=[117,59,172,3],actual_module_names=[117,59],corrected_distinct_path_counts=[117,58,172,3],aliases=groups,original_runtime_candidate_changed=False,full_integration=False,authority=False)
    print('PASS retained original failure reproduced; 117/59 module names, 117/58 source paths, one exact alias retained',flush=True)
    return record

def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(candidate.PROBE)==PROBE and blob(f.REPO/candidate.ADAPTER)==ADAPTER and blob(f.REPO/candidate.prior.candidate.ADAPTER)==R8_ADAPTER,'fixed_R9_sources')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(CANDIDATE)==CANDIDATE_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE and f.git('rev-parse',CANDIDATE+'^').decode().strip()==candidate.SAVED,'R9_fixed_trees')
    need(blob(PRE/'receipt.json')==RECEIPT,'R9_receipt_pin')
    rec=read(PRE/'receipt.json');actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==37 and actual['result.json']==RESULT and actual['dependency-candidates.json']==DEPENDENCIES,'R9_all_37_hashes')
    need(len(deterministic(PRE))==26 and len([k for k in actual if Path(k).name=='timing.json'])==10,'timing_boundary')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47831454449' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'R9_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R8 nine independent files, five common outputs and all original 56 stage obligations')==2,'both_preflight_modes')
    fixed=candidate.verify_prior()
    verify_failed_r1()
    print('PASS all 37 R9 sandbox hashes, 26 deterministic outputs and R8 independent predecessor',flush=True)
    return rec,fixed

class SyntaxObservations(ast.NodeVisitor):
    def __init__(self):
        self.imports=[];self.dynamic=[]
    def visit_Import(self,n):
        self.imports.extend((n.lineno,n.col_offset,a.name,0) for a in n.names)
        self.generic_visit(n)
    def visit_ImportFrom(self,n):
        names=[n.module] if n.module else [a.name for a in n.names]
        self.imports.extend((n.lineno,n.col_offset,name,n.level) for name in names)
        self.generic_visit(n)
    def visit_Call(self,n):
        fn=n.func
        op=fn.id if isinstance(fn,ast.Name) else fn.attr if isinstance(fn,ast.Attribute) else None
        direct=op in {'import_module','__import__','exec','eval','run_path','run_module','spec_from_file_location'}
        path_mutation=op in {'insert','append','extend'} and isinstance(fn,ast.Attribute) and ast.unparse(fn.value)=='sys.path'
        if direct or path_mutation:self.dynamic.append(dict(line=n.lineno,column=n.col_offset,operation=op,expression=ast.unparse(fn)))
        self.generic_visit(n)

def source_oracle():
    m=read(candidate.PRE/'catalog.json')
    need(h((candidate.PRE/'catalog.json').read_bytes())==candidate.CATALOG,'fixed_R8_catalog')
    paths={p:m['objects'][i][1] for p,_,i in m['files']}
    native={k:f.tree_map(ref,'runtime') for k,ref in [('historical_runtime',f.HIST),('main_runtime',f.MAIN)]}
    membership=defaultdict(set)
    for s in m['stages']:
        items=list(s['tracked_paths'])
        if s['primary_source'] is not None:items.append(s['primary_source']['path'])
        for p in items:
            if p.endswith('.py'):membership[p].add(s['stage'])
    need(len(membership)==170,'all_stage_python_members')
    bare=defaultdict(list)
    for p in sorted(paths):
        q=PurePosixPath(p)
        if q.suffix=='.py':bare[q.parent.name if q.name=='__init__.py' else q.stem].append(p)
    def resolve(path,name,level):
        if level:
            parts=PurePosixPath(path).parts[:-level]
            key='/'.join((*parts,*name.split('.')))
            return [dict(path=p,blob=paths[p],scope='relative_candidate') for p in (key+'.py',key+'/__init__.py') if p in paths]
        if name=='runtime' or name.startswith('runtime.'):
            key=name.replace('.','/')
            return [dict(path=p,blob=native[d][p][1],scope=d) for p in (key+'.py',key+'/__init__.py') for d in ('historical_runtime','main_runtime') if p in native[d]]
        if name.startswith('research.'):
            key=name.replace('.','/')
            return [dict(path=p,blob=paths[p],scope='qualified_candidate') for p in (key+'.py',key+'/__init__.py') if p in paths]
        return [dict(path=p,blob=paths[p],scope='bare_name_candidate') for p in bare[name.split('.')[0]]]
    sources=[];counts=Counter();unresolved=[];ambiguous=[];dynamic=[]
    for path,stages in sorted(membership.items()):
        # Original path identity is separate from shared content identity.
        raw=(f.REPO/path).read_bytes()
        need(f.blob_bytes(raw)==paths[path],'source_blob:'+path)
        visitor=SyntaxObservations();visitor.visit(ast.parse(raw,filename=path))
        imports=[]
        for line,column,name,level in sorted(visitor.imports):
            opts=resolve(path,name,level)
            kind='candidate_set' if opts else 'stdlib_name' if not level and name.split('.')[0] in sys.stdlib_module_names else 'unresolved'
            x=dict(line=line,column=column,name=name,level=level,classification=kind,candidates=opts)
            imports.append(x)
            if kind=='unresolved':unresolved.append(dict(source=path,**x))
            if len(opts)>1:ambiguous.append(dict(source=path,**x))
        ds=sorted(visitor.dynamic,key=lambda x:(x['line'],x['column'],x['operation']))
        dynamic.extend(dict(source=path,**x) for x in ds)
        s=sorted(stages);counts.update(s)
        sources.append(dict(path=path,blob=paths[path],stages=s,imports=imports,dynamic_sites=ds))
    rows=[dict(stage=s['stage'],primary_source=s['primary_source'],observed_python_sources=counts[s['stage']],source_missing=s['primary_source'] is None,static_candidates_only=True,integration_status='HOLD',authority=False) for s in m['stages']]
    expected=dict(schema='kuuos_r9_dependency_candidates_v1',catalog_sha256=candidate.CATALOG,stages=rows,sources=sources,parse_faults=[],unresolved_preserved=True,dynamic_imports_not_certified=True,complete_runtime_dependency_proof=False,authority=False)
    need(sum(len(s['imports']) for s in sources)==1973 and len(unresolved)==15 and len(ambiguous)==295 and len(dynamic)==156,'independent_AST_counts')
    return dict(expected=expected,paths=paths,native=native,unresolved=unresolved,ambiguous=ambiguous,dynamic=dynamic)

def module_inventory(a,b,reconciliation,oracle):
    overlays={candidate.prior.candidate.ADAPTER:R8_ADAPTER,candidate.ADAPTER:ADAPTER}
    results=[];sets=[]
    for route,obs,domain,commit,tree,n in [
        ('partial',a,'historical_runtime',f.HIST,f.HIST_TREE,2099),
        ('read',b,'main_runtime',f.MAIN,f.MAIN_TREE,2100)]:
        loaded=obs['loaded_modules'];names=[x['module'] for x in loaded]
        need(names==sorted(set(names)),'actual_module_inventory:'+route)
        for x in loaded:
            p=x['path']
            if x['domain']=='isolated_runtime':
                want=overlays.get(p,oracle['native'][domain].get(p,(None,None))[1])
            else:
                need(x['domain']=='retained_research','observed_module_domain')
                want=oracle['paths'].get(p)
            need(want is not None and x['blob']==want,'observed_source_identity:'+p)
        sets.append({x['path'] for x in loaded})
        results.append(dict(route=route,commit=commit,tree=tree,runtime_blobs_verified=n,loaded_module_count=len(loaded),overlay_blobs=overlays,authority=False))
    ap,bp=sets
    need('research/minimal_core/r17/partial_evidence.py' in ap-bp and 'research/minimal_core/r44/bounded_service.py' in bp-ap,'separate_actual_routes')
    expected=dict(routes=results,partial_only=sorted(ap-bp),read_only=sorted(bp-ap),shared=sorted(ap&bp),observed_paths=len(ap|bp),complete_dynamic_closure=False,authority=False)
    need(reconciliation==expected,'actual_module_reconciliation')
    need((len(a['loaded_modules']),len(b['loaded_modules']))==(117,59),'actual_module_name_counts')
    need((len(ap),len(bp),len(ap|bp),len(ap&bp))==(117,58,172,3),'actual_distinct_source_path_counts')
    alias_groups(a,b)
    # Record exact matches of static candidate paths to observed paths;
    # neither presence nor absence proves an actual import edge.
    matches=[]
    for route,paths in [('partial',ap),('read',bp)]:
        for s in oracle['expected']['sources']:
            if s['path'] not in paths:continue
            for x in s['imports']:
                q=sorted({v['path'] for v in x['candidates']} & paths)
                if q:matches.append(dict(route=route,source=s['path'],line=x['line'],column=x['column'],name=x['name'],observed_candidate_paths=q,edge_certified=False))
    return expected,matches

def reconcile(folder,oracle,read_oracle):
    folder=Path(folder);graph=canonical(folder/'dependency-candidates.json')
    need(graph==oracle['expected'] and h((folder/'dependency-candidates.json').read_bytes())==DEPENDENCIES,'all_static_occurrences_and_candidates')
    a=canonical(folder/'partial-observation.json');b=canonical(folder/'read-observation.json')
    raw=(folder/'partial-cases.jsonl').read_bytes()
    original=CORE/'evidence/integration/reassembly-v9-r1-independent/r17/partial-cases.jsonl'
    need(raw==original.read_bytes() and h(raw)=='b2e4d2b497b721e416128ce3acd5d083ad01e4dc48103b95c114dda701600044','original_R17_exact_bytes')
    rows=[json.loads(x) for x in raw.splitlines()];cases=rows[:-1];summary=rows[-1]
    counts=dict(Counter(x['status'] for x in cases))
    need(len(cases)==31 and len({x['name'] for x in cases})==31 and counts=={'BLOCKED':21,'NO_DATA':7,'RUNTIME_CHECK_PASSED':3},'R17_case_partition')
    need(all(x['ok'] is True and x['authority_granted'] is False and x['execution_permission'] is False and x['admission_status']=='NO_DATA' for x in cases),'R17_authority_boundary')
    need(all((x['receipt'] is not None)==(x['status']=='RUNTIME_CHECK_PASSED') for x in cases),'R17_receipt_partition')
    need(a['exact_original'] is True and a['cases']==31 and a['counts']==counts and a['original_sha256']==h(raw) and a['legacy_obligations']==summary['remaining_legacy_obligations'] and a['old_schema_equivalence']==summary['old_schema_equivalence']=='NO_DATA' and a['retirement']==summary['retirement']=='HOLD','partial_observation_binding')
    need(a['inactive_refusal']==['HistoricalMissing','NO_DATA:inactive_service:partial_evidence'],'inactive_partial')
    need(a['status']==dict(calls=dict(partial_audit=31,bounded_read=0),memory=dict(active=False,stats=None,authority=False),authority=False) and a['authority'] is False,'partial_cold_route')
    transcript,ready=r6.derive(read_oracle)
    r6dir=CORE/'evidence/integration/reassembly-v9-r6-runtime-boundary-independent'
    need(transcript==(r6dir/'original-transcript.jsonl').read_bytes(),'R6_original_transcript')
    old=read(r6dir/'original-trajectory.json')['observations'];observed=[];residency=[]
    for i,(r,stage) in enumerate(zip(ready,read_oracle['stages'],strict=True),1):
        scan=r6.scan_oracle(r,stage,read_oracle)
        need(old[i-1]['ready']==r and old[i-1]['scan']==scan,'R6_source_derived')
        accepted=scan['archive_read']
        observed.append(dict(stage=i,ready_sha256=digest(r),readout_sha256=scan['readout_sha256'],accepted=accepted,historical_held_still_recoverable=25-accepted,synthetic_refusals=920,authority=False))
        # Actual worker diagnostics bind to the independently reconstructed
        # ready report; the extra reads are not a false original stop digest.
        d=folder/'read-workers'/str(i)
        boot=canonical(d/'boot.json');stop=canonical(d/'stop.json');plan=canonical(d/'hierarchy.json');cost=canonical(d/'cost-planning.json')
        need(boot['ready_sha256']==stop['ready_sha256']==digest(r) and boot['representation']==stop['representation']=='indexed','actual_ready_stop_binding')
        sel=boot['selection'];budget=sel['choice']['budget']
        need(sel['accepted']==scan['archive_accepted'] and sel['scope']==scan['scope']['bundle'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'actual_read_scope')
        need(cost['choice']==sel['choice'] and plan['roots']==accepted and plan['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0),'dormant_planning')
        need(all(x['authority'] is False for x in (boot,stop,plan,cost)) and 0<=stop['stats']['resident_bytes']<=budget==16384,'bounded_residency')
        need(canonical(d/'timing.json')['cost_plan_ns']>=0,'timing_observation')
        residency.append(dict(stage=i,roots=accepted,budget=budget,resident_bytes=stop['stats']['resident_bytes'],authority=False))
    need(b['readouts']==observed and b['workers']==5 and b['authority'] is False,'actual_readout_digests')
    denied=[dict(stage=i,kind=k,result=v) for i in range(2,6) for k,v in [('old_port',['error','Missing','NO_DATA:worker_unavailable']),('stale_bundle',['error','Held','HOLD:stale_coordinator_evidence'])]]
    need(b['refusals']==denied and b['initial_refusals']==[['HistoricalMissing','NO_DATA:inactive_service:bounded_service'],['HistoricalConflict','read_operation_not_allowed'],['HistoricalConflict','original_read_port_required']],'original_read_refusals')
    need(b['status']==dict(calls=dict(partial_audit=0,bounded_read=43),memory=dict(active=False,stats=None,authority=False),authority=False),'read_route_call_inventory')
    activation,matches=module_inventory(a,b,canonical(folder/'activation-reconciliation.json'),oracle)
    result=canonical(folder/'result.json')
    expected=dict(stage_obligations=56,source_candidates=170,parse_faults=0,static_import_occurrences=1973,unresolved_imports=15,ambiguous_candidate_sets=295,dynamic_sites=156,actual_routes=2,partial_cases=31,partial_exact_original=True,read_workers=5,archive_reads=[25,17,15,17,17],synthetic_refusals=4600,old_port_term_refusals=8,historical_held_recoverable=34,native_entry_retained=True)
    need(result['status']==candidate.STATUS and all(result[k]==v for k,v in expected.items()),'R9_summary')
    need(all(result[k] is False for k in ('all_stage_operational_connections_certified','complete_runtime_dependency_proof','source_retirement','original_r24_r25_authentication','original_R33_R1_recovered','original_R33_R2_certified','full_R6_scope_launch_authorized','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','full_integration','production_authority','execution_permission','lean_executed')),'R9_limits')
    return dict(**expected,partial_status_counts=counts,actual_loaded_paths=activation['observed_paths'],partial_loaded_module_names=len(a['loaded_modules']),read_loaded_module_names=len(b['loaded_modules']),module_aliases=alias_groups(a,b),module_object_identity_certified=False,partial_loaded_paths=len(activation['partial_only'])+len(activation['shared']),read_loaded_paths=len(activation['read_only'])+len(activation['shared']),shared_loaded_paths=len(activation['shared']),readout_digests_recomputed=True,actual_module_pins_checked=True,static_candidate_matches=len(matches),static_matches_are_not_import_edges=True,residency=residency,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,full_integration=False,authority=False),matches

def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out));_,fixed=verify_prior()
    expected=deterministic(PRE)
    for p in (normal,optimized):
        a=inventory(p);need(len(a)==31 and len([k for k in a if Path(k).name=='timing.json'])==5,'runtime_output_inventory')
    need(len(expected)==26 and deterministic(normal)==deterministic(optimized)==expected,'all_26_recomputed_outputs')
    oracle=source_oracle();ro=r6.source_oracle()
    a,matches=reconcile(normal,oracle,ro);need(reconcile(optimized,oracle,ro)==reconcile(PRE,oracle,ro)==(a,matches),'independent_relation')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    for p in optimized.rglob('timing.json'):
        dest=out/'optimized-timings'/p.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
    write(out/'structural-reconciliation.json',a)
    write(out/'failed-r1-reconciliation.json',verify_failed_r1())
    write(out/'dependency-obstructions.json',dict(unresolved=oracle['unresolved'],ambiguous=oracle['ambiguous'],dynamic_sites=oracle['dynamic'],static_observed_matches=matches,complete_runtime_dependency_proof=False,authority=False))
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=37,deterministic_files=26,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=a,failed_r1_reproduced=True,original_candidate_unchanged=True,source_retirement=False,all_stage_operational_connections_certified=False,complete_runtime_dependency_proof=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,operational_successor_authorized=False,global_old_route_revocation=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary);print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        verify_prior();reconcile(PRE,source_oracle(),r6.source_oracle());print('PASS independent R9 static and actual functional-route reconciliation',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
