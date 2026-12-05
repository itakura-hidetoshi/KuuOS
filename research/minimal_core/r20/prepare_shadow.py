"""R20 build an isolated successor path from retained, hash-pinned source.

No original tracked file changes. The generated policy is deliberately new.
The common declarations have fixed global bindings; variant-specific
construct and RESTRICTED are passed explicitly. Identity/reflection and
arbitrary mutation of module globals are not claimed equivalent.
"""
from __future__ import annotations
import argparse,ast,builtins,hashlib,json,shutil,symtable
from pathlib import Path

BASE=Path('research/minimal_core')
FILES=('generation_base_r16.py','generation_r16.py')
DIRECT=('unique','select_candidate','old_sources','Mission','Driver')
ALL=DIRECT+('candidate_field','audit_generation')
HELPERS={'candidate_field':'candidate_field_for','audit_generation':'audit_for'}
PARAMS={'candidate_field':'RESTRICTED','audit_generation':'construct'}
R16_EVIDENCE=BASE/'evidence/r16/r1-ci-47543198283-job-145745875697.json'
R19_EVIDENCE=BASE/'evidence/r19/r1-ci-47547399994-job-145759026540.json'

def need(x,label):
    if not x:raise ValueError(label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def fixed(repo,p,expected):
    raw=(repo/p).read_bytes()
    need(blob(raw)==expected,'fixed_blob:'+str(p))
    return json.loads(raw)
def dump(x):return ast.dump(x,include_attributes=False)
def declarations(t):return {x.name:x for x in t.body if isinstance(x,(ast.ClassDef,ast.FunctionDef))}
def bound(t):
    out={}
    for x in t.body:
        if isinstance(x,(ast.Import,ast.ImportFrom)):
            for a in x.names:
                k=a.asname or (a.name.split('.')[0] if isinstance(x,ast.Import) else a.name)
                out[k]=dump(x)
        elif isinstance(x,ast.Assign):
            for k in x.targets:
                if isinstance(k,ast.Name):out[k.id]=dump(x)
        elif isinstance(x,(ast.FunctionDef,ast.ClassDef)):out[x.name]=dump(x)
    return out
def globals_for(n):
    t=symtable.symtable(ast.unparse(n),'candidate','exec')
    out=set()
    def scan(s):
        for x in s.get_symbols():
            if x.is_referenced() and x.is_global():out.add(x.get_name())
        for q in s.get_children():scan(q)
    scan(t)
    return out
def exact_replace(text,a,b):
    need(text.count(a)==1,'replacement_count:'+a)
    return text.replace(a,b)

def prepare(repo,out):
    old=repo/BASE/'r16';new=repo/BASE/'r20';shadow=repo/BASE/'r20_shadow'
    need(not shadow.exists(),'shadow_already_exists')
    e=fixed(repo,R16_EVIDENCE,'c82690d1337d2fd840ec31af31fec77330d804e8')
    p=fixed(repo,R19_EVIDENCE,'7f9f3ee2a585bff6c7bac7982bc771bc6420796d')
    need(e['status']=='SANDBOX_SUCCESS_SYNTHETIC_RUNTIME_ONLY' and e['reconciliation']['total']==159 and all(e['checks'].values()),'r16_status')
    need(p['status']=='SANDBOX_SUCCESS_CANDIDATE_ONLY' and p['summary']['measured_shared_declarations']==7 and all(p['checks'].values()),'r19_status')
    for item in e['source_sha256']:
        need(sha((repo/item['path']).read_bytes())==item['sha256'],'old_source_hash:'+item['path'])
    source={name:(old/name).read_text() for name in FILES}
    variant={name:(new/name).read_text() for name in FILES}
    common=(new/'generation_common.py').read_text()
    before=[ast.parse(source[name]) for name in FILES]
    after=[ast.parse(variant[name]) for name in FILES]
    c=ast.parse(common);cd=declarations(c);orig=[declarations(t) for t in before]
    bind=[bound(t) for t in before];shared=bound(c)
    r19=next(x['detail']['declarations'] for x in p['cases'] if x['name']=='real-source-overlap-and-two-historical-tips')
    need(set(x['name'] for x in r19)==set(ALL),'r19_candidate_set')
    prior={x['name']:x['ast_sha256'] for x in r19}
    records=[]
    for name in ALL:
        a,b=[t[name] for t in orig]
        need(dump(a)==dump(b),'old_ast_diff:'+name)
        need(sha(json.dumps(dump(a),ensure_ascii=False,separators=(',',':')).encode())==prior[name],'r19_ast_binding:'+name)
        newname=HELPERS.get(name,name);n=cd[newname]
        expected=ast.parse(ast.unparse(a)).body[0]
        if name in HELPERS:
            expected.name=newname;expected.args.args.insert(0,ast.arg(arg=PARAMS[name]))
        need(dump(expected)==dump(n),'common_ast_image:'+name)
        deps=globals_for(a)
        expected_deps=deps-{PARAMS[name]} if name in PARAMS else deps
        # Recursion would be a distinct binding issue. No such declaration
        # may silently use a generation-specific global.
        need(globals_for(n)==expected_deps,'global_domain:'+name)
        binding=[]
        for k in sorted(expected_deps):
            if k in bind[0] or k in bind[1]:
                need(k in bind[0] and k in bind[1] and k in shared and bind[0][k]==bind[1][k]==shared[k],
                    'global_binding_mismatch:'+name+':'+k)
                binding.append(dict(name=k,kind='same_AST_binding',binding_sha256=sha(shared[k].encode())))
            else:
                need(hasattr(builtins,k),'unresolved_global:'+name+':'+k)
                binding.append(dict(name=k,kind='builtin'))
        records.append(dict(name=name,mode='explicit_generation_argument' if name in HELPERS else 'direct_shared',
            source_ast_sha256=prior[name],common_ast_sha256=sha(dump(n).encode()),global_bindings=binding,
            explicit_argument=PARAMS.get(name),scope='static declaration and resolved-binding image'))
    # Every non-extracted statement must be byte-independent AST identical
    # in each generation, including construct and validate_assessment.
    expected_import=ast.parse('from generation_common import unique,select_candidate,old_sources,Mission,Driver,candidate_field_for,audit_for').body[0]
    wrappers=ast.parse('def candidate_field(debt,rp):\n    return candidate_field_for(RESTRICTED,debt,rp)\ndef audit_generation(loop,spec,raw):\n    return audit_for(construct,loop,spec,raw)\n').body
    for oldtree,newtree in zip(before,after,strict=True):
        rem=[x for x in oldtree.body if not (isinstance(x,(ast.FunctionDef,ast.ClassDef)) and x.name in ALL)]
        actual=[x for x in newtree.body if not (isinstance(x,ast.ImportFrom) and x.module=='generation_common') and not (isinstance(x,ast.FunctionDef) and x.name in HELPERS)]
        need(list(map(dump,rem))==list(map(dump,actual)),'variant_specific_statement_changed')
        need([dump(x) for x in newtree.body if isinstance(x,ast.ImportFrom) and x.module=='generation_common']==[dump(expected_import)],'common_import_image')
        need(all(dump(declarations(newtree)[x.name])==dump(x) for x in wrappers),'wrapper_image')
    need(dump(orig[0]['construct'])!=dump(orig[1]['construct']) and dump(orig[0]['validate_assessment'])!=dump(orig[1]['validate_assessment']),
        'generation_specific_difference_lost')
    shutil.copytree(old,shadow,ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
    for name in (*FILES,'generation_common.py'):shutil.copyfile(new/name,shadow/name)
    policy=shadow/'durable_core_r16.py'
    policy.write_text(exact_replace(exact_replace(policy.read_text(),
        "POLICY = 'KuuOS-Minimal-Core-R16-detached-dependencies-research-v1'",
        "POLICY = 'KuuOS-Minimal-Core-R20-recovered-generator-research-v1'"),
        "'generation_base_r16.py','generation_r16.py','dissent_r16.py'",
        "'generation_base_r16.py','generation_r16.py','generation_common.py','dissent_r16.py'"))
    guard=shadow/'dependency_guard.py'
    guard.write_text(exact_replace(guard.read_text(),
        "('r9','r10','r11','r13','r14','r15')","('r9','r10','r11','r13','r14','r15','r16')"))
    # Preserve the exact shadow source image, but don't copy an executable
    # predecessor into Git. The original pinned inputs are rechecked later.
    inv=[dict(path=x.name,sha256=sha(x.read_bytes())) for x in sorted(shadow.glob('*.py'))]
    need(len(inv)==19,'shadow_inventory')
    changed={x['path'] for x in inv if not (old/x['path']).exists() or x['sha256']!=sha((old/x['path']).read_bytes())}
    need(changed==set(FILES)|{'generation_common.py','durable_core_r16.py','dependency_guard.py'},'unexpected_shadow_change')
    old_lines=sum(len(x.splitlines()) for x in source.values());new_lines=sum(len(x.splitlines()) for x in variant.values())+len(common.splitlines())
    need(new_lines<old_lines,'no_source_reduction')
    report=dict(version='r20_recovery_manifest_v1',status='RUNTIME_CHECK_PASSED',declarations=records,
        direct_shared=5,explicit_generation_arguments=2,original_generator_lines=old_lines,successor_generator_lines=new_lines,
        removed_active_generator_lines=old_lines-new_lines,shadow_sources=inv,changed_shadow_files=sorted(changed),
        new_policy='KuuOS-Minimal-Core-R20-recovered-generator-research-v1',old_r16_imports_forbidden=True,
        equivalence_scope='exact extracted declaration images and global binding ASTs; not general Python reflection or mutation equivalence',
        authority_granted=False,execution_permission=False,retired_paths_added=0)
    (out/'recovery-manifest.json').write_text(json.dumps(report,sort_keys=True)+'\n')
    print(json.dumps(report,sort_keys=True),flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    prepare(a.repo.resolve(),a.out.resolve())
