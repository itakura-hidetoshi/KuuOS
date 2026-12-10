"""Prepare an add-only, inactive Native v0.22 integration candidate.
Preserve the exact 43 R36 runtime blobs, close their source dependencies,
test clean imports without historical data, then use fixed read-only research
fixtures to evaluate the actual candidate runtime. No production activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha1,sha256
from collections import defaultdict
import ast,importlib,json,os,subprocess,sys

MAIN='122bd7399e3993fac2f002666929a901edfa50fc'
MAIN_TREE='af5ae020c2d29dbdedcefa5aea12f8f130444849'
SOURCE='17e9f3d0cadb0de91bf51b6eae3eac7694b34ae9'
SOURCE_TREE='bf336f0714dd747d2c0cfbbb184d1320e67882a3'
R36='49e621c1c6ecbb11079ac2433fbf8d66865d2fdfa4df73d2bce4492711cc5986'
R36_BLOB='6b46ec7c9325e5c71b2df842935477f28f0ab9e5'
OVERLAY='a1833d851d66c1f31c6dbdf4681774ad05ca9fbec8524b8bde60f8d9052451e2'
PREFIX='research/minimal_core/'
INTEGRATION=PREFIX+'integration/'
EVIDENCE=PREFIX+'evidence/integration/'
MANIFEST='docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json'
RUNTIME_ENTRY='runtime.kuuos_autonomous_mission_cycle_native_integration_v0_22_r36'
HIST='3ea6eff7e42dd96af54f8d95af1e814a8e73d1c8'
HIST_TREE='03c6ebf2e4727ff4d0b9f6e6fe77a11c97365a33'
V02='runtime/kuuos_minimal_core_v0_2.py'
V02_BLOB='1af7e846f4f11ffd0c37482a760cbde8ba2756f4'
V02_TEST='tests/test_kuuos_minimal_core_v0_2.py'
V02_TEST_BLOB='91b33b4e60487bfc73ad1e469c05990d4a74d364'
R17_RECEIPT_BLOB='81d6aa98f6d3c5a28509c8d75f7dae384fcf5275'
HARNESS_ROOTS=tuple(INTEGRATION+x for x in (
    'reconcile_native_integration_v9_r21_r36_independent.py',
    'probe_native_integration_v9_r21_r36.py',
    'probe_live_archival_connection_v9_r21_r28.py',
    'probe_certified_native_segment_store_v9_r21_r35.py',
    'reconcile_native_migration_store_v9_r21_r33_independent.py',
    'reconcile_derived_cycle_v9_r21_r10_independent_r2.py'))

def need(ok,why):
    if not ok:raise RuntimeError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def git(repo,*args):return subprocess.check_output(['git','-C',str(repo),*args])
def gt(repo,ref,*paths):
    out={}
    for item in git(repo,'ls-tree','-r','-z',ref,*paths).split(b'\0'):
        if not item:continue
        meta,name=item.split(b'\t',1);mode,kind,sha=meta.decode().split()
        need(kind=='blob','unsupported_git_kind:'+name.decode())
        out[name.decode()]=(mode,sha)
    return out
def inventory(root):return {p.relative_to(root).as_posix():h(p.read_bytes()) for p in root.rglob('*') if p.is_file()}
def install(root,path,data,mode):
    p=root/path
    need(not p.exists() and not p.is_symlink(),'candidate_path_collision:'+path)
    need(mode in ('100644','100755'),'unsupported_source_mode:'+path)
    p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(data)
    p.chmod(0o755 if mode=='100755' else 0o644)
def receipt(repo):
    root=repo/(EVIDENCE+'reassembly-v9-r21-native-integration-r36-independent')
    b=(root/'receipt.json').read_bytes();r=json.loads(b);f=inventory(root);f.pop('receipt.json')
    need(h(b)==R36 and blob(b)==R36_BLOB and len(f)==219 and r['files']==f and
         r['status']=='SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_INDEPENDENT_PASS' and
         r['tested_head']=='0597ca478c885fd1e908a1fdf905b9cc05a04d6f' and r['run_id']=='48541894465' and
         r['canonical_main']==MAIN and r['canonical_main_tree']==MAIN_TREE and
         r['independent_runner_certified'] is True and r['direct_git_overlay_reconstructed'] is True and
         r['exact_reference_match'] is True and r['canonical_runtime_members']==2100 and r['added_runtime_members']==43 and
         r['existing_main_files_replaced']==0 and r['native_promotion']=='HOLD' and
         r['current_native_execution_eligibility']=='HOLD' and r['production_resource_policy']=='HOLD' and
         all(r[k] is False for k in ('authority','execution_permission','host_invoked','production_activation','native_mission_event')),
         'R36_independent_receipt')
    b=(repo/(EVIDENCE+'reassembly-v9-r21-native-integration-r36/r36-overlay.json')).read_bytes()
    need(h(b)==OVERLAY,'R36_overlay_pin');ov=json.loads(b)
    need(ov['canonical_main']==MAIN and ov['canonical_main_tree']==MAIN_TREE and
         len(ov['additions'])==43 and ov['reused']=={} and ov['existing_main_files_replaced']==0,'R36_overlay_scope')
    return ov
def prepare(repo,root,out):
    need(git(repo,'rev-parse',SOURCE+'^{tree}').decode().strip()==SOURCE_TREE and
         git(repo,'rev-parse',MAIN+'^{tree}').decode().strip()==MAIN_TREE and
         git(root,'rev-parse','HEAD').decode().strip()==MAIN,'fixed_parent')
    ov=receipt(repo);base=gt(repo,MAIN);research=gt(repo,SOURCE,'runtime',PREFIX.rstrip('/'))
    need(git(repo,'rev-parse',HIST+'^{tree}').decode().strip()==HIST_TREE,'historical_v02_tree')
    historic=gt(repo,HIST,'runtime');main_runtime=gt(repo,MAIN,'runtime')
    need(len(main_runtime)==2100 and len(historic)==2101 and
         set(historic)-set(main_runtime)=={V02} and
         all(historic.get(p)==v for p,v in main_runtime.items()) and
         historic[V02]==('100644',V02_BLOB),'historical_runtime_exact_single_addition')
    r17root=repo/(EVIDENCE+'reassembly-v9-r17-native-cycle-r2-independent')
    r17bytes=(r17root/'receipt.json').read_bytes();r17=json.loads(r17bytes);r17files=inventory(r17root);r17files.pop('receipt.json')
    need(blob(r17bytes)==R17_RECEIPT_BLOB and r17['status']=='SCOPED_REASSEMBLY_V9_R17_INDEPENDENT_PASS' and
         r17['run_id']=='47958598582' and r17['tested_head']=='1e698f94b983d7da30e49d41541266a91c2677c0' and
         r17['native_stores']==8 and r17['native_events']==52 and r17['typed_edges']==7 and
         len(r17files)==13 and r17['files']==r17files and r17['authority'] is False and
         r17['execution_permission'] is False,'R17_historical_source_evidence')
    historical_support={V02:historic[V02]}
    rt={p:(v['mode'],v['git_blob']) for p,v in ov['additions'].items()}
    need(all(p not in base and research.get(p)==row for p,row in rt.items()) and
         sum(p.startswith('runtime/') for p in base)==2100,'fixed_runtime_additions')
    candidates={p:row for p,row in research.items() if p.startswith(PREFIX) and p.endswith('.py') and
        not p.startswith((PREFIX+'evidence/',PREFIX+'memoryos/data/',PREFIX+'recovery_capsules/',PREFIX+'recovered_local/'))
        and row[0] in ('100644','100755')}
    runtime_sources={**rt,**historical_support}
    all_src={**candidates,**runtime_sources};by_stem=defaultdict(set)
    for p in candidates:
        if not p.endswith('/__init__.py'):by_stem[Path(p).stem].add(p)
    cache={};edges={};ambiguous={}
    def load(p):
        if p not in cache:
            mode,sha=all_src[p];b=git(repo,'cat-file','blob',sha)
            need(blob(b)==sha,'source_blob:'+p);cache[p]=b
        return cache[p]
    def resolve(name):
        if not name:return set()
        parts=name.split('.')
        if parts[0] in sys.stdlib_module_names:return set()
        if parts[0]=='runtime':
            return {p for j in range(len(parts),1,-1)
                for p in ('/'.join(parts[:j])+'.py','/'.join(parts[:j])+'/__init__.py') if p in runtime_sources}
        if parts[0]=='research':
            return {p for j in range(len(parts),1,-1)
                for p in ('/'.join(parts[:j])+'.py','/'.join(parts[:j])+'/__init__.py') if p in candidates}
        found=set(by_stem.get(parts[0],()))
        if len(found)>1:ambiguous[name]=sorted(found)
        return found
    def deps(p):
        if p in edges:return edges[p]
        data=load(p);module=ast.parse(data,filename=p);found=set()
        for d in Path(p).parents:
            if str(d)=='.':break
            q=d.as_posix()+'/__init__.py'
            if q in candidates and q!=p:found.add(q)
        for node in ast.walk(module):
            if isinstance(node,ast.Import):
                for a in node.names:found.update(resolve(a.name))
            elif isinstance(node,ast.ImportFrom):
                name=node.module or ''
                if node.level:
                    pkg=Path(p).parent.parts
                    need(node.level<=len(pkg),'relative_import_scope:'+p)
                    name='.'.join((*pkg[:len(pkg)-node.level+1],*([name] if name else [])))
                found.update(resolve(name))
                for a in node.names:
                    if a.name!='*':found.update(resolve(name+'.'+a.name))
            elif isinstance(node,ast.Call) and node.args and isinstance(node.args[0],ast.Constant) and isinstance(node.args[0].value,str):
                fun=node.func
                if (isinstance(fun,ast.Name) and fun.id=='__import__') or (isinstance(fun,ast.Attribute) and fun.attr=='import_module'):
                    found.update(resolve(node.args[0].value))
        found.discard(p);edges[p]=sorted(found);return edges[p]
    def closure(roots):
        pending=list(roots);seen=set()
        while pending:
            p=pending.pop()
            need(p in all_src,'missing_source:'+p)
            if p in seen:continue
            seen.add(p);pending.extend(q for q in deps(p) if q not in seen)
        return seen
    production=closure(rt)
    harness=closure(HARNESS_ROOTS)
    # Test-support imports may expose additional non-harness source dependencies.
    # Keep the conservative exact source superset, but no test-only integration
    # scripts unless directly imported by the certified runtime itself.
    source_set=production|{p for p in harness if not p.startswith(INTEGRATION)}
    support=sorted(source_set-set(rt));test_only=sorted(harness-source_set)
    need(V02 in support and len(support)<=200 and all((p.startswith(PREFIX) or p==V02) and p not in base for p in support),
         'support_scope')
    records={}
    for p in sorted(source_set):
        mode,sha=all_src[p];data=load(p)
        if p in rt:need(h(data)==ov['additions'][p]['sha256'],'certified_runtime_sha256:'+p)
        install(root,p,data,mode)
        records[p]=dict(mode=mode,git_blob=sha,sha256=h(data),source_commit=HIST if p==V02 else SOURCE,
                        role='certified_runtime' if p in rt else 'pinned_source_support')
    manifest=dict(schema='kuuos-minimal-core-native-v0-22-r36-integration-candidate-v1',
        canonical_main=MAIN,canonical_main_tree=MAIN_TREE,source_commit=SOURCE,source_tree=SOURCE_TREE,
        R36_independent_receipt_sha256=R36,R36_independent_run_id='48541894465',
        R36_overlay_sha256=OVERLAY,certified_runtime_members=43,source_support_members=len(support),
        historical_v02_source_commit=HIST,historical_v02_source_tree=HIST_TREE,
        historical_v02_blob=V02_BLOB,R17_independent_receipt_blob=R17_RECEIPT_BLOB,
        historical_v02_regression_required=True,
        source_members=records,existing_main_files_replaced=0,source_closure_method='conservative_ast_import_closure',
        standalone_import_test_required=True,actual_candidate_live_test_required=True,
        scope='NON_EFFECT_NATIVE_INTEGRATION_REVIEW_CANDIDATE',
        native_promotion='HOLD',current_native_execution_eligibility='HOLD',production_resource_policy='HOLD',
        authority=False,execution_permission=False,host_invoked=False,production_activation=False)
    install(root,MANIFEST,raw(manifest),'100644')
    diagnostics=dict(source_support=support,production_import_closure=sorted(production),
        test_only_source_members=test_only,ambiguous_bare_imports=ambiguous,
        dependency_edges={p:edges[p] for p in sorted(production|harness)},manifest_sha256=h(raw(manifest)))
    (out/'source-closure.json').write_bytes(raw(diagnostics));(out/'candidate-source-manifest.json').write_bytes(raw(manifest))
    print('certified runtime:',len(rt),'pinned source support:',len(support),'test-only source closure:',len(test_only),flush=True)

def verify_candidate(root):
    b=(root/MANIFEST).read_bytes();m=json.loads(b)
    need(raw(m)==b and m['canonical_main']==MAIN and m['source_commit']==SOURCE and
         m['R36_independent_receipt_sha256']==R36 and m['certified_runtime_members']==43 and
         m['native_promotion']=='HOLD' and m['execution_permission'] is False,'candidate_manifest')
    records=m['source_members'];need(len(records)==43+m['source_support_members'],'candidate_inventory')
    need(m['historical_v02_source_commit']==HIST and m['historical_v02_source_tree']==HIST_TREE and
         records[V02]['git_blob']==V02_BLOB and records[V02]['source_commit']==HIST and
         records[V02]['role']=='pinned_source_support' and m['R17_independent_receipt_blob']==R17_RECEIPT_BLOB,
         'candidate_v02_pin')
    for p,x in records.items():
        f=root/p;need(f.is_file() and not f.is_symlink(),'candidate_file:'+p);b=f.read_bytes()
        need(blob(b)==x['git_blob'] and h(b)==x['sha256'] and
             bool(f.stat().st_mode&0o100)==(x['mode']=='100755'),'candidate_bytes:'+p)
    expected=set(records)|{MANIFEST}
    changes=git(root,'diff','--no-renames','--name-status',MAIN,'HEAD').decode().splitlines()
    need(set(changes)=={'A\t'+p for p in expected} and len(changes)==len(expected),'candidate_not_additive')
    return m

def smoke(root,out):
    m=verify_candidate(root);expected=m['source_members'];base=gt(root,MAIN,'runtime')
    need(not (root/(PREFIX+'evidence')).exists() and not (root/(PREFIX+'memoryos/data')).exists(),
         'smoke_contains_historical_data')
    sys.path.insert(0,str(root))
    for n in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(root/(PREFIX+n)))
    modules=[RUNTIME_ENTRY]+[p[:-3].replace('/','.') for p,x in expected.items()
                               if x['role']=='certified_runtime' and p[:-3].replace('/','.')!=RUNTIME_ENTRY]
    imported=[]
    for name in modules:
        x=importlib.import_module(name);path=Path(x.__file__).resolve()
        need(path.is_relative_to(root) and path.relative_to(root).as_posix() in expected,'smoke_runtime_origin:'+name)
        imported.append(name)
    seen={}
    for name,x in tuple(sys.modules.items()):
        f=getattr(x,'__file__',None)
        if not isinstance(f,str):continue
        p=Path(f).resolve()
        if not p.is_relative_to(root):
            need('/research/minimal_core/' not in p.as_posix() and '/runtime/kuuos_' not in p.as_posix(),
                 'smoke_external_source:'+name)
            continue
        rel=p.relative_to(root).as_posix()
        if rel.startswith(('runtime/',PREFIX)):
            need(rel in expected or rel in base,'smoke_untracked_source:'+rel)
            seen[name]=rel
    need(len(imported)==43 and seen.get('runtime.kuuos_minimal_core_v0_2')==V02,'smoke_count_and_historical_v02')
    out.write_bytes(raw(dict(status='CLEAN_SOURCE_IMPORT_PASS',imported_runtime_modules=imported,
        observed_candidate_modules=seen,source_support_members=m['source_support_members'],
        historical_data_present=False,external_research_code_used=False,production_activation=False)))
    print('clean standalone imports:',len(imported),flush=True)

def fixtures(repo,root,out):
    m=verify_candidate(root);source=gt(repo,SOURCE,PREFIX.rstrip('/'))
    diagnostics=json.loads((out/'source-closure.json').read_bytes())
    # Only pinned test harness code not in the production source manifest
    # is staged after clean imports; never commit these test fixtures.
    for p in diagnostics['test_only_source_members']:
        mode,sha=source[p];data=git(repo,'cat-file','blob',sha);need(blob(data)==sha,'test_source_pin')
        install(root,p,data,mode)
    for p in HARNESS_ROOTS:
        need((root/p).is_file(),'test_harness_missing:'+p)
    print('pinned test-only sources staged:',len(diagnostics['test_only_source_members']),flush=True)

if __name__=='__main__':
    args=sys.argv[1:]
    if args[0]=='--prepare':prepare(*(Path(x).resolve() for x in args[1:]))
    elif args[0]=='--smoke':smoke(*(Path(x).resolve() for x in args[1:]))
    elif args[0]=='--fixtures':fixtures(*(Path(x).resolve() for x in args[1:]))
    elif args[0]=='--verify':verify_candidate(Path(args[1]).resolve())
    else:raise SystemExit('unknown operation')
