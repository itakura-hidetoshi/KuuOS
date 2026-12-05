"""Evidence-bound GRAVE registry for the R9 research profile, not production.
Historical files remain readable, while retired entries cannot be selected
by this profile. Missing/contradictory evidence prevents profile activation.
"""
from __future__ import annotations
import argparse,json,subprocess,sys
from pathlib import Path

PIN='20bff292bf132a629ebcb754409552e14dbb9aa6'
TREE='5a2ece3fc3c556c5e0387e015ef69db4539d5d07'
ANCHOR='e69d44ae44b4e273e91e06f81c5103ce3335ca20'
ANCHOR_TREE='41fa6472f208fff9e4ae0efa4da6bc6619799fc4'
MANIFEST='research/minimal_core/lifecycle/active-r9.json'
ACTIVE=('r3','r4','r5','r6','r7_r2','r8_r2','r9')
RECORDS={'research/minimal_core/lifecycle/r7-r1-to-r2.json':'acf6fd7bec2d313f2dbd97b21d8882d765d5a529',
         'research/minimal_core/lifecycle/r8-r1-to-r2.json':'73315294e289c2f3cea9890cc53c642db0b0baa7'}
RULES={'append_only':True,'no_destructive_deletion':True,'fade_precedes_grave':True,
       'successor_evidence_required':True,'same_root_required':True,'retained_history_readable':True,
       'active_import_forbidden':True,'reauthorization_required':True}

class RegistryError(ValueError):pass

def require(ok,reason):
    if not ok:raise RegistryError(reason)

def validate_manifest(m):
    require(m['version']=='minimal_core_research_lifecycle_v1' and m['fixed_reference']==PIN
        and m['fixed_reference_tree']==TREE and m['anchor_head']==ANCHOR and m['anchor_tree']==ANCHOR_TREE,'registry_scope')
    require(m['rules']==RULES,'registry_rules')
    require(tuple(m['active_suites'])==ACTIVE,'active_profile')
    require({x['path']:x['blob'] for x in m['records']}==RECORDS and len(m['records'])==len(RECORDS),'record_index')
    return tuple(m['active_suites'])

def validate_record(r):
    require(r['former_suite'] in ('r7','r8') and r['successor_suite']==r['former_suite']+'_r2','succession_identity')
    require([x['event'] for x in r['transitions']]==['FADE','SUPERSEDE','GRAVE'] and
        all(bool(x['reason']) for x in r['transitions']),'lifecycle_order')
    require(r['active_selection_allowed'] is False and r['delete_allowed'] is False and
        r['history_replay_allowed'] is True and bool(r['possible_reactivation_conditions']),'grave_boundary')
    require(r['former_suite'] not in ACTIVE and r['successor_suite'] in ACTIVE,'grave_active_selection')
    require(len(r['files'])==3 and len({x['path'] for x in r['files']})==3,'retired_file_count')
    for x in r['files']:
        require(x['path'].startswith('research/minimal_core/'+r['former_suite']+'/') and
            x['successor_path'].startswith('research/minimal_core/'+r['successor_suite']+'/') and
            x['path'].split('/')[-1]==x['successor_path'].split('/')[-1],'retired_file_scope')
    retired={x['path'] for x in r['files']}
    require(not retired&{x['path'] for x in r['retained_shared']},'shared_dependency_retired')
    require(bool(r['failed_cases']) and all(x['successor_ok'] is True and x['required_status']==x['successor_status']
        for x in r['failed_cases']),'successor_failure_resolution')
    return retired

def verify_case_coverage(r,old,new):
    require(old['tested_head']==r['former']['head'] and old['tested_tree']==r['former']['tree']
        and old['conclusion']=='failure','former_evidence_identity')
    require(new['tested_head']==r['successor']['head'] and new['tested_tree']==r['successor']['tree']
        and new['status']=='SANDBOX_SUCCESS_SYNTHETIC_RUNTIME_ONLY' and new['run']['conclusion']=='success','successor_evidence_identity')
    require(old['run']==r['former']['run'] and old['job']==r['former']['job'] and new['run']['id']==r['successor']['run']
        and new['job']['id']==r['successor']['job'],'run_job_identity')
    a={x['name']:x for x in old['cases']};b={x['name']:x for x in new['cases']}
    require(len(a)==len(old['cases']) and len(b)==len(new['cases']),'duplicate_case')
    require(set(a)<=set(b) and all(b[k]['ok'] is True and b[k]['expected']==a[k]['expected']==b[k]['status'] for k in a),'historical_case_coverage')
    failed={k for k,x in a.items() if not x['ok']}
    require(failed=={x['name'] for x in r['failed_cases']},'failure_index')
    require(all(x['failed_status']==a[x['name']]['status'] and x['required_status']==a[x['name']]['expected'] and
        x['successor_status']==b[x['name']]['status'] for x in r['failed_cases']),'failure_evidence_binding')
    return len(a),len(b)

def git(repo,*args):
    return subprocess.check_output(['git','-C',str(repo),*args],text=True).strip()

def verify_repository(repo):
    repo=Path(repo).resolve()
    def read(path):
        q=repo/path
        require(q.is_file() and q.resolve().is_relative_to(repo),'registry_file_missing:'+path)
        return json.loads(q.read_text(encoding='utf-8'))
    def blob(path,expected,ref=None):
        require(git(repo,'hash-object','--',path)==expected,'blob_mismatch:'+path)
        if ref is not None:require(git(repo,'rev-parse',ref+':'+path)==expected,'historical_blob_mismatch:'+path)
    def ancestor(a,b):
        require(subprocess.run(['git','-C',str(repo),'merge-base','--is-ancestor',a,b],check=False).returncode==0,'not_same_root:'+a+':'+b)
    m=read(MANIFEST);active=validate_manifest(m)
    require(git(repo,'rev-parse',PIN+'^{tree}')==TREE and git(repo,'rev-parse',ANCHOR+'^{tree}')==ANCHOR_TREE,'fixed_trees')
    ancestor(PIN,ANCHOR);ancestor(ANCHOR,'HEAD')
    retired=set();summary=[]
    for x in m['records']:
        blob(x['path'],x['blob']);r=read(x['path']);paths=validate_record(r)
        require(not (retired&paths),'duplicate_grave_identity');retired.update(paths)
        o,n=r['former'],r['successor']
        for q in (o,n):
            require(git(repo,'rev-parse',q['head']+'^{tree}')==q['tree'],'retirement_tree')
            ancestor(PIN,q['head']);ancestor(q['head'],ANCHOR)
            blob(q['evidence_path'],q['evidence_blob'],ANCHOR)
        ancestor(o['head'],n['head'])
        counts=verify_case_coverage(r,read(o['evidence_path']),read(n['evidence_path']))
        for y in r['files']:
            blob(y['path'],y['blob'],o['head']);blob(y['successor_path'],y['successor_blob'],n['head'])
        for y in r['retained_shared']:
            blob(y['path'],y['blob'],ANCHOR)
        summary.append(dict(id=r['id'],historical_cases=counts[0],successor_cases=counts[1],
            resolved_failure_ids=[z['name'] for z in r['failed_cases']],retired_count=len(paths),
            shared_count=len(r['retained_shared'])))
    require(len(retired)==6,'grave_count')
    return dict(status='RUNTIME_CHECK_PASSED',active_suites=list(active),grave_paths=sorted(retired),
        records=summary,authority_granted=False,scope=m['scope'])

def assert_active_imports(repo,retired):
    """The active harness must not resolve obsolete modules from grave paths."""
    paths={str((Path(repo)/p).resolve()) for p in retired}
    actual=[]
    for name,module in tuple(sys.modules.items()):
        file=getattr(module,'__file__',None)
        if file and str(Path(file).resolve()) in paths:actual.append(name)
    require(not actual,'grave_module_imported:'+','.join(actual))
    return True

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--active-suites',action='store_true')
    a=p.parse_args();result=verify_repository(a.repo)
    print(' '.join(result['active_suites']) if a.active_suites else json.dumps(result,sort_keys=True))
    return 0

if __name__=='__main__':raise SystemExit(main())
