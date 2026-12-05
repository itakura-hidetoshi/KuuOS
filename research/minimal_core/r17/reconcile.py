"""R17: preserve the exact original historical case image separately from
successor boundary analogues. Neither report activates a lifecycle profile."""
import argparse,hashlib,json,re
from pathlib import Path
def read(p):return json.loads(p.read_bytes())
def rows(p):
    x=[json.loads(l) for l in p.read_bytes().splitlines()]
    return x[:-1],x[-1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--evidence',type=Path,required=True);a=p.parse_args()
    base=a.repo/'research/minimal_core/evidence';root=a.evidence
    old=read(base/'r9/r1-ci-47530872619-job-145707551837.json')
    r16=read(base/'r16/r1-ci-47543198283-job-145745875697.json')
    historical,hs=rows(root/'historical-r9.jsonl');new,ns=rows(root/'partial-cases.jsonl')
    old_by={x['name']:x for x in old['cases']}
    analogues={x['name']:x for x in new if x.get('historical_case')}
    positive={x['name'] for x in old['cases'] if x['status']=='RUNTIME_CHECK_PASSED'}
    negative=set(old_by)-positive
    remaining=negative-set(analogues)
    covered={x['name'] for x in r16['reconciliation']['r9_coverage'] if x['successor_route_debt_status']=='RUNTIME_CHECK_PASSED'}
    test_log=(root/'historical-units.log').read_text()
    tests=re.findall(r'(?m)^test_[a-zA-Z0-9_]+ .+ \.\.\. ok$',test_log)
    check={
        'fixed_old_head':old['tested_head']=='6c09d45d70c5eecd98e0c590c560b7e68a6b23fd',
        'fixed_successor_head':r16['tested_head']=='3bbbe177c465c2dc7a41efd119032932b6b94de7',
        'historical_units':len(tests)==17 and bool(re.search(r'Ran 17 tests',test_log)) and bool(re.search(r'(?m)^OK$',test_log)),
        'historical_case_image':len(historical)==35 and historical==old['cases'] and all(x['ok'] for x in historical),
        'historical_summary':hs==old['r9_summary'],
        'detached_successor_probes':len(new)==31 and ns['status']=='RUNTIME_CHECK_PASSED' and all(x['ok'] and x['status']==x['expected'] for x in new),
        'historical_case_partition':len(positive)==7 and covered==positive and len(analogues)==25 and set(analogues)<=negative and
            remaining=={'previous-prefix-missing-compiler-receipt','previous-prefix-conflict','already-compiled-prefix'},
        'expected_status_analogues':all(x['status']==old_by[k]['expected'] and x['receipt'] is None and
            x['admission_status']=='NO_DATA' and not x['authority_granted'] and not x['execution_permission'] for k,x in analogues.items()),
        'detached_import_boundary':ns['dependency_boundary']=={'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0},
        'no_retirement':ns['retirement']=='HOLD' and ns['new_retired_paths']==0 and ns['old_schema_equivalence']=='NO_DATA',
    }
    inventory=[]
    for x in old['cases']:
        n=x['name']
        inventory.append(dict(name=n,historical_replay=x['status'] if check['historical_case_image'] else 'NO_DATA',
            successor_coverage='ROUTE_DEBT_OBSTRUCTION' if n in covered else 'ANALOGOUS_REFUSAL_OR_MISSING' if n in analogues else 'LEGACY_PREFIX_ONLY_NO_DATA',
            old_receipt_schema_equivalence='NO_DATA'))
    report=dict(version='r17_historical_boundary_reconciliation_v1',status='RUNTIME_CHECK_PASSED' if all(check.values()) else 'BLOCKED',
        checks=check,historical_cases=len(historical),historical_units=len(tests),successor_probes=len(new),
        covered_positive_routes=len(covered),analogous_negative_cases=len(analogues),remaining_legacy_prefix_cases=sorted(remaining),
        inventory=inventory,retirement='HOLD',old_receipt_schema_equivalence='NO_DATA',new_retired_paths=0,
        historical_case_log_sha256=hashlib.sha256((root/'historical-r9.jsonl').read_bytes()).hexdigest(),
        successor_case_log_sha256=hashlib.sha256((root/'partial-cases.jsonl').read_bytes()).hexdigest(),
        scope='isolated historical replay and detached partial-evidence inspection; no production or active profile change')
    raw=json.dumps(report,sort_keys=True)+'\n';(root/'reconciliation.json').write_text(raw);print(raw,end='',flush=True)
    return 0 if all(check.values()) else 1
if __name__=='__main__':raise SystemExit(main())
