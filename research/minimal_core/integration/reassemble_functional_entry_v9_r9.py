"""R9 fixed dependency candidates and actual shared-entry functional probes."""
import ast,json,sys,tempfile,subprocess
from pathlib import Path,PurePosixPath
from collections import Counter,defaultdict
from . import reassemble_shared_entry_v9_r8_independent as prior
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need
PRE=CORE/'evidence/integration/reassembly-v9-r8-shared-entry-independent'
SAVED='32f647fcc338c7cf600a6cbaa5e272c536599519'
SAVED_TREE='cfb0b33056833df152f2e8418e7e6ab66b393fc9'
TESTED='4878cfbce464196a03c07773516fc68723066f8a'
TESTED_TREE='29cf0b6efd3284500d5ee23da2b0a96fafd184c4'
RECEIPT='064aeffddccd636dab03136e2f66899369fa45bc'
RESULT='71318e2e4d56926622fe9651fe6190a464eb707455c53236964f077ef204f6db'
CATALOG=prior.CATALOG
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r9.py'
PROBE=CORE/'integration/probe_functional_entry_v9_r9.py'
STATUS='SCOPED_REASSEMBLY_V9_R9_FUNCTIONAL_ENTRY_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def digest(v):return h(seal(v))
def verify_prior():
    need(blob(Path(prior.__file__))=='3ff545924ca78e8d1203a01bb1bcb0ddf44c8215','R8_independent_source')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R8_independent_trees')
    rec,fixed=prior.verify_prior()
    actual=prior.inventory(PRE);actual.pop('receipt.json');r=read(PRE/'receipt.json')
    need(blob(PRE/'receipt.json')==RECEIPT and actual==r['files'] and len(actual)==9 and actual['result.json']==RESULT and r['tested_head']==TESTED and r['status']==prior.STATUS,'all_R8_independent_bytes')
    need(all(actual[k]==v for k,v in rec['files'].items() if k!='preflight.log'),'five_common_R8_outputs')
    prior.reconcile(PRE,fixed,prior.source_tree())
    x=read(PRE/'independent-entry-probe.json')
    need(r['all_catalog_paths_retrieved']==3464 and r['git_object_bytes_checked']==1830 and r['all_stage_member_checks']==495 and r['stage_cross_scope_refusals']==56 and x['member_count']==3464 and x['stage_member_checks']==495 and r['root_reactivation_checks']==50 and r['native_commits']==38,'R8_scope')
    need(all(r[k] is False for k in ('all_stage_operational_connections_certified','full_integration','production_authority','execution_permission','source_retirement','original_r24_r25_authentication','original_R33_R1_recovered','original_R33_R2_certified')),'R8_limits')
    print('PASS R8 nine independent files, five common outputs and all original 56 stage obligations',flush=True)
    return r
def static_inventory(m):
    # Scope: every Python source assigned to a stage, not the complete
    # possible import closure of all runtime code. Candidate matches from
    # the complete fixed catalog and both fixed native runtime trees.
    paths={p:(mode,m['objects'][i]) for p,mode,i in m['files']}
    main=f.tree_map(f.MAIN,'runtime');historical=f.tree_map(f.HIST,'runtime')
    by_stem=defaultdict(list)
    for p in sorted(paths):
        if p.endswith('.py'):
            key=PurePosixPath(p).stem
            if key=='__init__':key=PurePosixPath(p).parent.name
            by_stem[key].append(p)
    memberships=defaultdict(list)
    for stage in m['stages']:
        ps=set(stage['tracked_paths'])|({stage['primary_source']['path']} if stage['primary_source'] is not None else set())
        for p in sorted(ps):
            if p.endswith('.py'):memberships[p].append(stage['stage'])
    def candidates(path,name,level):
        q=[]
        if level:
            base=PurePosixPath(path).parent
            for _ in range(level-1):base=base.parent
            target=base.joinpath(*name.split('.')) if name else base
            for p in (str(target)+'.py',str(target/'__init__.py')):
                if p in paths:q.append(dict(path=p,blob=paths[p][1][1],scope='relative_candidate'))
        elif name.startswith('runtime.') or name=='runtime':
            target=name.replace('.','/')
            for p in (target+'.py',target+'/__init__.py'):
                for domain,table in (('historical_runtime',historical),('main_runtime',main)):
                    if p in table:q.append(dict(path=p,blob=table[p][1],scope=domain))
        elif name.startswith('research.'):
            target=name.replace('.','/')
            for p in (target+'.py',target+'/__init__.py'):
                if p in paths:q.append(dict(path=p,blob=paths[p][1][1],scope='qualified_candidate'))
        else:
            # Bare imports can be shadowed by original per-stage sys.path.
            # Retain all basename candidates; do not pick by probability.
            first=name.split('.')[0]
            for p in by_stem[first]:q.append(dict(path=p,blob=paths[p][1][1],scope='bare_name_candidate'))
        return q
    rows=[];parse_faults=[];stage_counts=Counter()
    for path,stages in sorted(memberships.items()):
        data=(f.REPO/path).read_bytes()
        need([h(data),f.blob_bytes(data),len(data)]==paths[path][1],'stage_source_bytes')
        try:node=ast.parse(data,filename=path)
        except (SyntaxError,ValueError) as ex:
            parse_faults.append(dict(path=path,stages=stages,error=type(ex).__name__,line=getattr(ex,'lineno',None)));continue
        occurrences=[];dynamic=[]
        for n in ast.walk(node):
            if isinstance(n,ast.Import):pairs=[(x.name,0) for x in n.names]
            elif isinstance(n,ast.ImportFrom):pairs=[(n.module,n.level)] if n.module else [(x.name,n.level) for x in n.names]
            else:pairs=[]
            for name,level in pairs:
                options=candidates(path,name,level)
                kind='candidate_set' if options else 'stdlib_name' if not level and name.split('.')[0] in sys.stdlib_module_names else 'unresolved'
                occurrences.append(dict(line=n.lineno,column=n.col_offset,name=name,level=level,classification=kind,candidates=options))
            if isinstance(n,ast.Call):
                fn=n.func
                label=fn.id if isinstance(fn,ast.Name) else fn.attr if isinstance(fn,ast.Attribute) else ''
                if label in ('import_module','__import__','exec','eval','run_path','run_module','spec_from_file_location','insert','append','extend'):
                    # For generic list methods, record only actual sys.path calls.
                    if label in ('insert','append','extend') and not (isinstance(fn,ast.Attribute) and ast.unparse(fn.value)=='sys.path'):continue
                    dynamic.append(dict(line=n.lineno,column=n.col_offset,operation=label,expression=ast.unparse(fn)))
        occurrences.sort(key=lambda x:(x['line'],x['column'],x['name'],x['level']))
        dynamic.sort(key=lambda x:(x['line'],x['column'],x['operation']))
        rows.append(dict(path=path,blob=paths[path][1][1],stages=stages,imports=occurrences,dynamic_sites=dynamic))
        stage_counts.update(stages)
    need(set(memberships)=={x['path'] for x in rows}|{x['path'] for x in parse_faults},'all_stage_python_sources')
    stage_rows=[]
    for x in m['stages']:
        n=x['stage'];s=x['primary_source']
        stage_rows.append(dict(stage=n,primary_source=s,observed_python_sources=stage_counts[n],source_missing=s is None,static_candidates_only=True,integration_status='HOLD',authority=False))
    need([x['stage'] for x in stage_rows if x['source_missing']]==[24,25] and len(stage_rows)==56,'stage_domain')
    return dict(schema='kuuos_r9_dependency_candidates_v1',catalog_sha256=CATALOG,stages=stage_rows,sources=rows,parse_faults=parse_faults,unresolved_preserved=True,dynamic_imports_not_certified=True,complete_runtime_dependency_proof=False,authority=False)
def run_route(route,out,catalog,m):
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    commit,tree=(f.HIST,f.HIST_TREE) if route=='partial' else (f.MAIN,f.MAIN_TREE)
    original=f.tree_map(commit,'runtime')
    with tempfile.TemporaryDirectory(prefix='r9-'+route+'-runtime-') as t:
        t=Path(t);entries=runner.ENTRY_BLOBS if route=='partial' else {'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY}
        n=runner.copy_runtime(f.REPO,t,commit=commit,tree=tree,entries=entries)
        need(n==(2099 if route=='partial' else 2100),'fixed_runtime_count')
        overlays={}
        for path in (prior.candidate.ADAPTER,ADAPTER):
            data=(f.REPO/path).read_bytes();dest=t/path;need(not dest.exists(),'no_runtime_overwrite');dest.write_bytes(data);overlays[path]=f.blob_bytes(data)
        probe=t/'r9_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        q=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(t),str(catalog),CATALOG,route,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=900)
        if q.returncode:
            sys.stdout.buffer.write(q.stdout);sys.stderr.buffer.write(q.stderr);raise ValueError('functional_probe_failure:'+route+':'+str(q.returncode))
        result=read(out/(route+'-observation.json'))
        for r in result['loaded_modules']:
            if r['domain']=='isolated_runtime':
                expected=overlays.get(r['path'],original.get(r['path'],(None,None))[1])
                need(r['blob']==expected,'actual_runtime_import:'+r['path'])
            else:
                paths={p:m['objects'][i][1] for p,_,i in m['files']}
                need(r['blob']==paths[r['path']],'actual_research_import:'+r['path'])
        return result,dict(route=route,commit=commit,tree=tree,runtime_blobs_verified=n,loaded_module_count=len(result['loaded_modules']),overlay_blobs=overlays,authority=False)
def run(out):
    r=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    catalog=PRE/'catalog.json';m=read(catalog);need(h(catalog.read_bytes())==CATALOG,'catalog_pin')
    static=static_inventory(m);write(out/'dependency-candidates.json',static)
    a,pa=run_route('partial',out,catalog,m);b,pb=run_route('read',out,catalog,m)
    need(a['exact_original'] and a['cases']==31 and a['old_schema_equivalence']=='NO_DATA' and a['retirement']=='HOLD','partial_scope')
    need(b['workers']==5 and [x['accepted'] for x in b['readouts']]==[25,17,15,17,17] and sum(x['synthetic_refusals'] for x in b['readouts'])==4600 and len(b['refusals'])==8,'bounded_read_scope')
    names=lambda z:{x['path'] for x in z['loaded_modules']}
    ap,bp=names(a),names(b)
    need('research/minimal_core/r17/partial_evidence.py' in ap and 'research/minimal_core/r44/bounded_service.py' in bp and 'research/minimal_core/r17/partial_evidence.py' not in bp and 'research/minimal_core/r44/bounded_service.py' not in ap,'actual_route_separation')
    write(out/'activation-reconciliation.json',dict(routes=[pa,pb],partial_only=sorted(ap-bp),read_only=sorted(bp-ap),shared=sorted(ap&bp),observed_paths=len(ap|bp),complete_dynamic_closure=False,authority=False))
    imports=[x for s in static['sources'] for x in s['imports']]
    result=dict(status=STATUS,stage_obligations=56,source_candidates=len(static['sources']),parse_faults=len(static['parse_faults']),static_import_occurrences=len(imports),unresolved_imports=sum(x['classification']=='unresolved' for x in imports),ambiguous_candidate_sets=sum(len(x['candidates'])>1 for x in imports),dynamic_sites=sum(len(x['dynamic_sites']) for x in static['sources']),actual_routes=2,partial_cases=31,partial_exact_original=True,read_workers=5,archive_reads=[25,17,15,17,17],synthetic_refusals=4600,old_port_term_refusals=8,historical_held_recoverable=34,native_entry_retained=True,all_stage_operational_connections_certified=False,complete_runtime_dependency_proof=False,source_retirement=False,original_r24_r25_authentication=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='static candidate dependency graph for assigned stage Python sources; actual R17 and R52 bounded read fixtures through additive common entry; host retains existing activation authority and all original outcomes')
    write(out/'result.json',result);verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
