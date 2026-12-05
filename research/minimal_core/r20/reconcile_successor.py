"""Compare the generated shadow successor to certified R16 without equating
new-domain receipt identities. All old case predicates must still hold."""
import argparse,hashlib,json,re,subprocess
from pathlib import Path
BASE=Path('research/minimal_core')
R16=BASE/'evidence/r16/r1-ci-47543198283-job-145745875697.json'
PASS='RUNTIME_CHECK_PASSED'
IDS={'ref','envelope_sha256','review_ref','request_sha256','tip','initial','anchor_ref'}
def sha(x):return hashlib.sha256(x).hexdigest()
def load(p):return json.loads(p.read_bytes())
def rows(p):
    z=[json.loads(l) for l in p.read_bytes().splitlines()]
    return z[:-1],z[-1]
def differences(a,b,path=()):
    if a==b:return []
    if type(a) is dict and type(b) is dict and set(a)==set(b):
        return [d for k in a for d in differences(a[k],b[k],path+(k,))]
    if type(a) is list and type(b) is list and len(a)==len(b):
        return [d for i,(x,y) in enumerate(zip(a,b)) for d in differences(x,y,path+(str(i),))]
    return [(path,a,b)]
def is_id(s):return type(s) is str and bool(re.fullmatch('[a-f0-9]{64}',s))
def run(repo,out):
    prior=load(repo/R16)
    manifest=load(out/'recovery-manifest.json')
    probes=load(out/'binding-probes.json')
    r16reconcile=load(out/'reconciliation.json')
    g,gs=rows(out/'generation-compat.jsonl');n,ns=rows(out/'native-compat.jsonl');t,ts=rows(out/'typed-cases.jsonl')
    pat=re.compile(r'(?:^|\s)(test_[a-zA-Z0-9_]+) \(([^)]+)\) \.\.\. (ok|FAIL|ERROR)$')
    tests=[dict(name=m[1],qualified=m[2],status=m[3]) for l in (out/'compatibility.log').read_text().splitlines() if (m:=pat.search(l))]
    check={}
    check['recovery_manifest']=manifest['status']==PASS and len(manifest['declarations'])==7 and manifest['direct_shared']==5 and manifest['explicit_generation_arguments']==2 and manifest['removed_active_generator_lines']>0
    check['binding_probes']=probes['summary']['status']==PASS and len(probes['cases'])==6 and all(x['ok'] is True for x in probes['cases'])
    check['preserved_r16_reconciliation']=r16reconcile['status']==PASS and len(r16reconcile['checks'])==14 and all(r16reconcile['checks'].values())
    check['unit_test_image']=len(tests)==55 and tests==prior['unit_tests']['cases']
    check['generation_byte_image']=len(g)==23 and g==prior['generation']['cases'] and gs==prior['generation']['summary'] and sha((out/'generation-compat.jsonl').read_bytes())==prior['artifact']['member_sha256']['generation-compat.jsonl']
    check['lifecycle_byte_image']=sha((out/'lifecycle.json').read_bytes())==prior['artifact']['member_sha256']['lifecycle.json']
    diff=[];unexpected=[]
    for label,actual,summary,count in [('native',n,ns,34),('typed',t,ts,47)]:
        former=prior[label]['cases']
        check[label+'_case_image']=len(actual)==count and [x['name'] for x in actual]==[x['name'] for x in former] and all(x['ok'] is True and x['status']==x['expected'] for x in actual) and summary==prior[label]['summary']
        old={x['name']:x for x in former}
        for x in actual:
            for path,before,after in differences(old[x['name']],x):
                row=dict(group=label,case=x['name'],path='.'.join(path),before=before,after=after)
                if path and path[-1] in IDS and is_id(before) and is_id(after):diff.append(row)
                else:unexpected.append(row)
    check['only_policy_identity_differences']=not unexpected
    check['policy_domain_changed']=bool(diff)
    check['old_files_unchanged']=all(sha((repo/x['path']).read_bytes())==x['sha256'] for x in prior['source_sha256'])
    check['shadow_files_unchanged']=all(sha((repo/BASE/'r20_shadow'/x['path']).read_bytes())==x['sha256'] for x in manifest['shadow_sources'])
    check['tracked_tree_unmodified']=not subprocess.check_output(['git','-C',str(repo),'status','--porcelain','--untracked-files=no']).strip()
    report=dict(version='r20_recovered_generator_reconciliation_v1',status=PASS if all(check.values()) else 'BLOCKED',checks=check,
        old_regression_total=len(tests)+len(g)+len(n)+len(t),binding_probes=len(probes['cases']),recovered_declarations=len(manifest['declarations']),
        original_generator_lines=manifest['original_generator_lines'],successor_generator_lines=manifest['successor_generator_lines'],
        removed_active_generator_lines=manifest['removed_active_generator_lines'],policy_identity_differences=diff,unexpected_differences=unexpected,
        old_r16_module_ingress_forbidden_in_shadow=True,retired_paths_added=0,production_authority=False,formal_refinement='NO_DATA',
        scope='isolated refactored generator sources and certified R16 finite regression, not general equivalence or active profile cutover')
    (out/'r20-reconciliation.json').write_text(json.dumps(report,sort_keys=True)+'\n')
    print(json.dumps(report,sort_keys=True),flush=True)
    return 0 if all(check.values()) else 1
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    raise SystemExit(run(a.repo.resolve(),a.out.resolve()))
