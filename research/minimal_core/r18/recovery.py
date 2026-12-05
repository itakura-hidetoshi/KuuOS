"""R18: preserve legacy R8/R9 evidence without reopening its admission route."""
from pathlib import Path
from dataclasses import replace
from unittest.mock import patch
import ast,hashlib,json,subprocess,sys,tempfile
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r16'))
from dependency_guard import install,assert_detached
install()
from fixture_support import copy_runtime,ENTRY_BLOBS,R5_BLOBS,R6_BLOBS,R7_BLOBS,R8_BLOBS,verify_repository,assert_active_imports
from run_original_next_cycle import build_next
from next_cycle_replay import audit_next,NextWitness,seal,unpack,digest,PASS,BLOCKED,NO_DATA
from native_anchor_r16 import source_checkpoint

R9_HEAD='6c09d45d70c5eecd98e0c590c560b7e68a6b23fd'
R16_HEAD='3bbbe177c465c2dc7a41efd119032932b6b94de7'
R17_HEAD='3b7e29f0b60a9569fa2d1d89bf3d295defba260d'
ANCHOR='8504aaa1451bbd6a79444a90c32d85353b953099'
BASE='research/minimal_core/'
OBSTRUCTION='compiler:legacy_compiler_route_projection_mismatch'
PREFIX_CASES=('previous-prefix-missing-compiler-receipt','previous-prefix-conflict','already-compiled-prefix')
R9_FILES=('redeliberation.py','run_original_redeliberation.py','grave_registry.py','test_redeliberation.py')

def require(ok,msg):
    if not ok:raise ValueError(msg)

def git_bytes(repo,ref,path):
    return subprocess.check_output(['git','-C',str(repo),'show',ref+':'+path])

def retained(repo,ref,path):
    raw=git_bytes(repo,ref,path)
    require((repo/path).read_bytes()==raw,'historical_or_successor_source_drift:'+path)
    return raw

def h(raw):return hashlib.sha256(raw).hexdigest()
def blob(repo,path,ref):
    raw=retained(repo,ref,path)
    return {'path':path,'commit':ref,'sha256':h(raw),'git_blob':subprocess.check_output(
        ['git','-C',str(repo),'rev-parse',ref+':'+path],text=True).strip()}

def inspect_legacy(w):
    """This boundary has NO live admission route for old compiler packets.
    Even a valid, consumed native compiler remains readable evidence only."""
    if w is None:return dict(status=NO_DATA,reason='legacy_prefix_missing',source_status=NO_DATA,
        errors=[],missing=['legacy_prefix_missing'],consumed=None,admission_allowed=False)
    require(type(w) is NextWitness,'legacy_witness_type')
    a=audit_next(w)
    errors=[x for x in a['errors'] if x!=OBSTRUCTION]
    consumed=None
    if errors:status,reason=BLOCKED,'legacy_prefix_conflict'
    elif a['missing']:status,reason=NO_DATA,'legacy_prefix_incomplete'
    elif a['status']==PASS:
        require(a['details'].get('adapter') is True and a['details'].get('compiler_receipt_checked') is True and
            w.compiler is not None and w.adapter is not None,'legacy_consumption_unverified')
        c=unpack(w.compiler,'legacy_compiler')
        consumed={'compiler_receipt_sha256':digest(w.compiler),'adapter_snapshot_sha256':digest(w.adapter.snapshot),
            'phase_receipt_sha256':digest(w.phase_receipt),'source_checkpoint':source_checkpoint(w.loop),
            'receipt_digest':c['next_cycle_compiler_receipt_digest']}
        status,reason=NO_DATA,'legacy_already_consumed_archive_only'
    elif a['status']==BLOCKED and a['errors']==[OBSTRUCTION] and a['details'].get('carry') is True:
        status,reason=NO_DATA,'legacy_obstructed_archive_only'
    else:status,reason=BLOCKED,'legacy_prefix_not_classified'
    return dict(status=status,reason=reason,source_status=a['status'],errors=a['errors'],missing=a['missing'],
        consumed=consumed,source_checkpoint=source_checkpoint(w.loop),admission_allowed=False,
        execution_permission=False,authority_granted=False)

def prefix_probes(root):
    # Historical synthetic host fixture generation only. All subsequent audit
    # is host-disabled. No R9 module is loaded.
    w,_=build_next(root/'repair','r18-repair','DIVERGENT','FAILED','repair','plan_assumption','repair')
    other,_=build_next(root/'other','r18-other','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve')
    done,_=build_next(root/'done','r18-done','MATCHED','PASSED','reinforcement','belief_candidate','strengthen')
    cases=[]
    probes=[
        (PREFIX_CASES[0],replace(w,phase_receipt=None),NO_DATA,'legacy_prefix_incomplete','phase_receipt_missing'),
        (PREFIX_CASES[1],replace(w,carry=other.carry),BLOCKED,'legacy_prefix_conflict','carry_exact_debt_image'),
        (PREFIX_CASES[2],done,NO_DATA,'legacy_already_consumed_archive_only',None),
        ('intact-obstructed-prefix',w,NO_DATA,'legacy_obstructed_archive_only',OBSTRUCTION),
        ('missing-and-conflicting-prefix',replace(w,phase_receipt=None,mission_commit=other.mission_commit),BLOCKED,'legacy_prefix_conflict','next_mission_commit_image')]
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r18_no_new_host')) as f:
        for name,src,status,reason,needle in probes:
            a=inspect_legacy(src)
            ok=a['status']==status and a['reason']==reason and a['admission_allowed'] is False and (
                needle is None or any(needle in x for x in a['errors']+a['missing']))
            if name==PREFIX_CASES[2]:ok=ok and a['source_status']==PASS and a['consumed'] is not None
            cases.append(dict(name=name,expected=status,ok=bool(ok),**a))
        f.assert_not_called()
    require(all(x['ok'] for x in cases),'legacy_prefix_cases')
    return cases

def function(tree,name):
    return next(x for x in tree.body if isinstance(x,ast.FunctionDef) and x.name==name)
def ast_image(xs):return [ast.dump(x,include_attributes=False) for x in xs]

def recovered_components(repo):
    """Autophagy candidate: extract narrow reusable code, not old authority."""
    old=BASE+'r9/redeliberation.py';new=BASE+'r16/plan_payload.py'
    x=ast.parse(retained(repo,R9_HEAD,old));y=ast.parse(retained(repo,R16_HEAD,new))
    a=function(x,'payload_for');b=function(y,'plan_payload')
    plan=next(z for z in a.body if isinstance(z,ast.If) and ast.unparse(z.test)=="stem == 'plan'")
    # Exact Plan branch and final rejection. Verify shared locals and the
    # original route-key domain; Decision/Plural/Wa bodies are not recovered.
    require(ast_image(plan.body+[a.body[-1]])==ast_image(b.body[-(len(plan.body)+1):]),'plan_fragment_changed')
    assignments=lambda z:{ast.unparse(n.targets[0]):ast.dump(n.value,include_attributes=False)
        for n in z.body if isinstance(n,ast.Assign) and len(n.targets)==1}
    av,bv=assignments(a),assignments(b)
    require(all(av[k]==bv[k] for k in ('rp','selected','ctx','d','h','nonauth')),'plan_shared_bindings_changed')
    routes=lambda t:next(n.value for n in t.body if isinstance(n,ast.Assign) and any(isinstance(k,ast.Name) and k.id=='ROUTES' for k in n.targets))
    require(set(ast.literal_eval(routes(x)))==set(ast.literal_eval(routes(y))),'plan_route_domain_changed')
    fragment=h(seal(ast_image(plan.body+[a.body[-1]])))
    a1=blob(repo,old,R9_HEAD);b1=blob(repo,new,R16_HEAD)
    old=BASE+'r9/grave_registry.py';new=BASE+'r16/historical_lifecycle.py'
    a2=blob(repo,old,R9_HEAD);b2=blob(repo,new,R16_HEAD)
    require(a2['sha256']==b2['sha256'],'historical_audit_not_exact')
    old=BASE+'r9/run_original_redeliberation.py';new=BASE+'r16/fixture_support.py'
    a3=blob(repo,old,R9_HEAD);b3=blob(repo,new,R16_HEAD)
    # Fixture setup reuses only the named source-copy imports. The former
    # R9 runner is not selected or imported by the detached successor.
    def imported(raw):
        return {(n.module,k.name,k.asname) for n in ast.parse(raw).body if isinstance(n,ast.ImportFrom) for k in n.names}
    oi=imported(retained(repo,R9_HEAD,old));ni=imported(retained(repo,R16_HEAD,new))
    common={q for q in oi if q[0] in ('run_original_next_cycle','run_original_integration') and q[1]!='build_next'}
    require(len(common)==7 and common<=ni,'fixture_setup_imports_not_preserved')
    parts=[('plan_payload',a1,b1,fragment,'exact_AST_branch_and_shared_bindings'),
        ('historical_audit',a2,b2,a2['sha256'],'exact_source_bytes'),
        ('fixture_setup',a3,b3,h(seal(sorted([list(q) for q in common]))),'exact_named_import_surface')]
    out=[]
    for kind,src,dst,witness,method in parts:
        r=dict(kind=kind,source=src,successor=dst,witness_sha256=witness,method=method,
            old_authority_transferred=False,activation_granted=False)
        r['component_id']=h(seal(r));out.append(r)
    return out

def evidence(repo,cases,parts):
    repo=Path(repo).resolve()
    evpaths={
        'r9':BASE+'evidence/r9/r1-ci-47530872619-job-145707551837.json',
        'r16':BASE+'evidence/r16/r1-ci-47543198283-job-145745875697.json',
        'r17':BASE+'evidence/r17/r1-ci-47544086099-job-145748661821.json'}
    ev={k:json.loads(retained(repo,ANCHOR,p)) for k,p in evpaths.items()}
    require(all(v['status']=='SANDBOX_SUCCESS_SYNTHETIC_RUNTIME_ONLY' for v in ev.values()),'predecessor_evidence_status')
    require(ev['r9']['tested_head']==R9_HEAD and ev['r16']['tested_head']==R16_HEAD and ev['r17']['tested_head']==R17_HEAD,'predecessor_evidence_identity')
    r16=ev['r16']['reconciliation'];r17=ev['r17']['reconciliation']
    require(r16['total']==159 and all(r16['checks'].values()) and r16['r9_positive_route_debt_matches']==7,'r16_successor_coverage')
    require(r17['historical_cases']==35 and r17['historical_units']==17 and r17['analogous_negative_cases']==25 and
        all(r17['checks'].values()) and set(r17['remaining_legacy_prefix_cases'])==set(PREFIX_CASES),'r17_history_coverage')
    require(len(cases)==5 and all(x['ok'] and not x['admission_allowed'] for x in cases),'prefix_coverage')
    for name in PREFIX_CASES:
        actual=next(x for x in cases if x['name']==name);old=next(x for x in ev['r9']['cases'] if x['name']==name)
        require(actual['status']==old['expected'],'prefix_obligation_status:'+name)
    require(parts==recovered_components(repo),'component_image_changed')
    # The predecessor evidence certifies R16 detached entrypoints, not all
    # possible clients of R9. Retirement is scoped only to this profile.
    sources=[blob(repo,x['path'],R16_HEAD) for x in ev['r16']['source_sha256']]
    require(len(sources)==18 and all(a['sha256']==b['sha256'] and a['path']==b['path'] for a,b in zip(sources,ev['r16']['source_sha256'])),'successor_source_hash_inventory')
    targets=[blob(repo,BASE+'r9/'+x,R9_HEAD) for x in R9_FILES]
    entries=[blob(repo,BASE+'r16/'+x,R16_HEAD) for x in
        ('run_generation_compat.py','run_native_compat.py','run_typed_mission.py')]
    return dict(version='r18_scoped_lifecycle_basis_v1',scope='isolated R18 research selector only',
        anchor=ANCHOR,old_head=R9_HEAD,successor_head=R16_HEAD,old_targets=targets,successor_entries=entries,successor_sources=sources,
        historical_evidence={k:blob(repo,p,ANCHOR) for k,p in evpaths.items()},
        components=parts,prefix_cases=cases,coverage={'positive_analogue':7,'negative_analogue':25,'legacy_ingress':3,'historical_replay':35},
        certified_generation_case_log_sha256=ev['r16']['artifact']['member_sha256']['generation-compat.jsonl'],
        old_schema_equivalence=NO_DATA,dependency_boundary=assert_detached(),authority_granted=False,
        production_cutover=False,repository_deletion_allowed=False)

def run(repo):
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    require(not any(k=='runtime' or k.startswith('runtime.') for k in sys.modules),'runtime_loaded_before_pin')
    with tempfile.TemporaryDirectory(prefix='kuuos-r18-prefix-') as tmp:
        root=Path(tmp);n=copy_runtime(repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        require(n==2099,'runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        try:
            cases=prefix_probes(root/'fixtures')
            parts=recovered_components(repo);p=evidence(repo,cases,parts)
            assert_active_imports(repo,profile['grave_paths'])
            p['runtime_blobs_verified']=n;return p
        finally:sys.path.remove(str(root))
