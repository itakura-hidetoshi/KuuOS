"""Compare the detached R16 candidate with pinned historical evidence.
Changed policy-dependent identifiers are reported, never silently treated
as identical. Historical R9 receipt-format coverage remains a separate gate.
"""
import argparse,hashlib,json,re
from pathlib import Path

PASS='RUNTIME_CHECK_PASSED'
OLD_R9='research/minimal_core/evidence/r9/r1-ci-47530872619-job-145707551837.json'
OLD_R10='research/minimal_core/evidence/r10/r1-ci-47533186193-job-145714729549.json'
OLD_R15='research/minimal_core/evidence/r15/r1-ci-47540862919-job-145738595279.json'
BOUNDARY={'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0}
def read(p):return json.loads(p.read_bytes())
def lines(p):
    xs=[json.loads(l) for l in p.read_bytes().splitlines()]
    return xs[:-1],xs[-1]
def hex64(x):return isinstance(x,str) and bool(re.fullmatch('[0-9a-f]{64}',x))
def same_cases(xs,ys):
    return len(xs)==len(ys) and [x['name'] for x in xs]==[y['name'] for y in ys] and all(
        (x['expected'],x['status'],x['ok'])==(y['expected'],y['status'],y['ok']) and x['ok'] is True for x,y in zip(xs,ys))

def compare_row(a,b,path=()):
    if a==b:return []
    if type(a) is dict and type(b) is dict:
        if set(a)!=set(b):return [(path,a,b)]
        return [d for k in a for d in compare_row(a[k],b[k],path+(k,))]
    if type(a) is list and type(b) is list and len(a)==len(b):
        return [d for i,(x,y) in enumerate(zip(a,b)) for d in compare_row(x,y,path+(str(i),))]
    return [(path,a,b)]
def allowed_policy_difference(path,a,b):
    # Only identifiers derived from the newly domain-separated signed
    # envelope or subsequent review lineage. Source/checkpoint, basis,
    # spent identifiers, debt kinds and verdicts must still be exact.
    return bool(path) and path[-1] in {'ref','envelope_sha256','review_ref','request_sha256','tip','initial','anchor_ref'} and hex64(a) and hex64(b)

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--evidence',type=Path,required=True)
    args=p.parse_args();repo=args.repo;root=args.evidence
    r9=read(repo/OLD_R9);r10=read(repo/OLD_R10);r15=read(repo/OLD_R15)
    assert r9['tested_head']=='6c09d45d70c5eecd98e0c590c560b7e68a6b23fd'
    assert r10['tested_head']=='7f350812f108846f319fca2636f2312d369faf8d'
    assert r15['tested_head']=='4761e67459e8d22451e8d45f42f8a9a479bc2c00'
    g,gs=lines(root/'generation-compat.jsonl')
    n,ns=lines(root/'native-compat.jsonl')
    t,ts=lines(root/'typed-cases.jsonl')
    pat=re.compile(r'(?:^|\s)(test_[a-zA-Z0-9_]+) \(([^)]+)\) \.\.\. (ok|FAIL|ERROR)$')
    tests=[dict(name=m[1],qualified=m[2],status=m[3]) for l in (root/'compatibility.log').read_text().splitlines() if (m:=pat.search(l))]
    check={}
    check['historical_evidence_success']=all(e['status']=='SANDBOX_SUCCESS_SYNTHETIC_RUNTIME_ONLY' for e in (r9,r10,r15))
    check['unit_test_image']=len(tests)==55 and tests==r15['unit_tests']['cases']
    check['r10_exact_cases']=len(g)==23 and g==r10['cases']
    check['r10_exact_summary']={k:v for k,v in gs.items() if k!='dependency_boundary'}==r10['r10_summary']
    check['r15_native_case_status']=len(n)==34 and same_cases(n,r15['native_compatibility']['cases'])
    check['r15_typed_case_status']=len(t)==47 and same_cases(t,r15['typed_mission']['cases'])
    check['r15_native_summary']={k:v for k,v in ns.items() if k!='dependency_boundary'}==r15['native_compatibility']['summary']
    check['r15_typed_summary']={k:v for k,v in ts.items() if k!='dependency_boundary'}==r15['typed_mission']['summary']
    check['active_import_boundary']=all(x.get('dependency_boundary')==BOUNDARY for x in (gs,ns,ts))
    check['historical_grave_bytes']=hashlib.sha256((root/'lifecycle.json').read_bytes()).hexdigest()==r15['artifact']['member_sha256']['lifecycle.json']
    old_n={x['name']:x for x in r15['native_compatibility']['cases']}
    prior_image=[]
    for row in n:
        if 'prior_policy_envelope_sha256' not in row:continue
        old=old_n[row['name']]
        expected=old.get('envelope_sha256') or old['result']['ref']
        prior_image.append(dict(name=row['name'],expected=expected,actual=row['prior_policy_envelope_sha256'],
            equal=expected==row['prior_policy_envelope_sha256']))
    check['four_exact_prior_domain_packet_images']=len(prior_image)==4 and all(x['equal'] for x in prior_image)
    differences=[];unexpected=[]
    for actual,old in [(n,r15['native_compatibility']['cases']),(t,r15['typed_mission']['cases'])]:
        old_by={x['name']:x for x in old}
        for x in actual:
            a=old_by[x['name']];b=dict(x);b.pop('prior_policy_envelope_sha256',None)
            if x['name']=='retirement-dependencies-retained':
                check['r9_detachment_observed']=b.pop('dependency_boundary',None)==BOUNDARY and b['r9_dependencies']==[]
                b['r9_dependencies']=a['r9_dependencies']
            for path,before,after in compare_row(a,b):
                row=dict(case=x['name'],path='.'.join(path),before=before,after=after)
                if allowed_policy_difference(path,before,after):differences.append(row)
                else:unexpected.append(row)
    check['only_declared_policy_identifier_changes']=not unexpected
    # This is route/debt/obstruction coverage, not exact old R9 receipt schema
    # equivalence. All remaining historical cases stay explicit NO_DATA.
    by={x['name']:x for x in g}
    coverage=[]
    for x in r9['cases']:
        y=by.get(x['name']);r=None if y is None else y.get('receipt')
        matched=bool(x['status']==PASS and r is not None and y['status']==PASS and
            r['route']==x['details']['compiled_route'] and r['open_debts']==x['open_debts'] and
            set(r['old_native_obstructions'])=={x['details']['native_new_wa_substitution_obstruction'],x['details']['r8_native_obstruction']})
        coverage.append(dict(name=x['name'],historical_status=x['status'],
            successor_route_debt_status=PASS if matched else 'NO_DATA',
            old_receipt_schema_equivalence='NO_DATA'))
    check['r9_seven_restricted_path_images']=len(coverage)==35 and sum(x['successor_route_debt_status']==PASS for x in coverage)==7
    report=dict(version='r16_dependency_detachment_report_v1',status=PASS if all(check.values()) else 'BLOCKED',
        checks=check,unit_tests=len(tests),r10_cases=len(g),r15_native_cases=len(n),r15_typed_cases=len(t),
        total=len(tests)+len(g)+len(n)+len(t),prior_domain_packet_images=prior_image,
        declared_policy_identifier_differences=differences,unexpected_differences=unexpected,
        r9_coverage=coverage,r9_positive_route_debt_matches=7 if check['r9_seven_restricted_path_images'] else None,
        r9_full_receipt_schema_equivalence='NO_DATA',r9_remaining_historical_case_obligations=28,
        retired_paths_added=0,retirement='HOLD',scope='synthetic successor import detachment only; historical read/isolated compatibility probe remains; no live migration or retirement',
        authority_granted=False,execution_permission=False)
    raw=json.dumps(report,sort_keys=True)+'\n'
    (root/'reconciliation.json').write_text(raw)
    print(raw,end='',flush=True)
    return 0 if all(check.values()) else 1
if __name__=='__main__':raise SystemExit(main())
