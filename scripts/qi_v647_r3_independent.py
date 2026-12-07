#!/usr/bin/env python3
"""Independent v6.47 R3 replay; archive metadata never substitutes for Lean."""
import hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path

HEAD = 'e0e16d9dd83ca2b7d75aa0e3f641fa6ae7edaadf'
TREE = '9c0ae57d2e8e4e88715d7d23fd6b9116315ec801'
BASE = 'dce57c3ac431a4d6b27ebcad2e156bc770198515'
BASE_TREE = '66ad849656591a8b396ddf22c6d30a584d8ba5da'
RUN, JOB = 47783810756, 146546264798
SOURCE = 'formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47.lean'
BLOB = 'bcc5c205e426b1a44132edca22e57a04e5e26f29'
SOURCE_SHA = '499a33e89059dd6e60f597a5f8b8587fef24fe691f3c9118a3d8126142a49e47'
PARSER = 'e7a741a821e7afabe1ed890f3d2e76e1f101cd7d9fb96d4873eccd7f4bcd9222'
DIRECT = 'ae723597dfe37b2df22b45f5cc9871f245a78aae9ead684cb946697fc049e4f7'
IMPORT = '9dec7217c2397c9b9617aece04c498ddd8e6d0331b9264231d20ffadd7935b5a'
AX = ['Classical.choice', 'Quot.sound', 'propext']
ARCHIVES = {
    'success': (16051158980, 11851743, '0dda417045d174ad968478106d307fc10b1515872495b51c067d81df451074d7', 41),
    'attempt1': (16045298413, 10972564, '10a85f1acd92af0bd3b501c55204372c39d165b7516abbb38e79b5c540a3b0d6', 11),
    'r1-replay': (16051870925, 5477777, 'ba9f24476662e3d21f5dffea376f9d22aed08ae58d4428800acdfc51b0af6fc8', 40),
}
FILES = {'.github/workflows/qi-v647-r3-independent.yml', 'scripts/qi_v647_r3_independent.py'}


def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def git(root, *args):
    return subprocess.check_output(['git', *args], cwd=root, text=True).strip()


def save(p, obj):
    with p.open('x') as f:
        json.dump(obj, f, sort_keys=True)
        f.write('\n')


def structured(raw):
    v = json.loads(raw)['result']
    need(v['isError'] is False, 'MCP_ERROR')
    s = v['structuredContent']
    if set(s) == {'result'}:
        s = s['result']
    t = [x['text'] for x in v['content'] if x['type'] == 'text']
    need(len(t) == 1 and json.loads(t[0]) == s, 'MCP_REPRESENTATIONS')
    return s


def audit(text):
    pairs = re.findall(r"'KUOS\.Architecture\.QiC60SharedEdgeV647\.(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])", text)
    need(len(pairs) == 17 and len(dict(pairs)) == 17, 'RAW_AXIOM_INVENTORY')
    return {n: sorted(x.strip() for x in a.split(',') if x.strip()) for n, a in pairs}


def validate(get):
    j = lambda n: json.loads(get(n))
    v = 'validation/'
    m = v + 'module/'
    s = j(v + 'sandbox.json')
    need(s['status'] == 'QI_V647_R3_SANDBOX_GREEN' and s['validation_head'] == HEAD and s['validation_tree'] == TREE and s['canonical_head'] == BASE and s['canonical_tree'] == BASE_TREE and s['source_blob'] == BLOB and s['source_sha256'] == SOURCE_SHA and s['source_line_count'] == 247 and s['declaration_count'] == 17 and s['theorem_count'] == 5, 'R3_SCOPE')
    source = get(v + 'candidate-source.lean')
    need(sha(source) == SOURCE_SHA and len(source.decode().splitlines()) == 247 and sha(get(v + 'ParseImports.lean')) == PARSER, 'R3_SOURCE_PARSER')
    dr, lake, mc = s['direct'], s['lake_import'], s['mcp']
    ds = j(v + 'inventory.json')
    names = {x['name'] for x in ds}
    thms = [x['name'] for x in ds if x['kind'] == 'theorem']
    axioms = {n: ([] if n in ('selectedV647Id_heq', 'selectedV647Comp_heq') else AX) for n in names}
    need(len(ds) == len(names) == 17 and len(thms) == 5 and dr == j(m + 'direct.json') and lake == j(m + 'lake-import.json') and mc == j(m + 'mcp.json'), 'RAW_SUMMARY_LINK')
    need(dr['passed'] and lake['passed'] and mc['passed'] and dr['exit_code'] == lake['exit_code'] == 0 and dr['issues'] == lake['issues'] == dr['missing'] == mc['errors'] == mc['full_diagnostic_axiom_issues'] == s['mcp_errors'] == [], 'LEAN_MCP_ERRORS')
    need(dr['axioms'] == lake['axioms'] == mc['full_diagnostic_axioms'] == axioms == audit(get(m + 'direct.log').decode()) == audit(get(m + 'import-audit.log').decode()), 'ALL_AXIOMS')
    diag = structured(get(m + 'mcp-diagnostics-full.json'))
    need(diag['success'] and not diag['partial'] and not diag['timed_out'] and not diag['failed_dependencies'] and len(diag['items']) == 17 and all(x['severity'] == 'info' for x in diag['items']) and audit('\n'.join(x['message'] for x in diag['items'])) == axioms, 'ACTUAL_MCP_FULL')
    need(mc['coverage']['full'] == {'failed_dependencies': [], 'partial': False, 'success': True, 'timed_out': False} and mc['axioms'] == {n: axioms[n] for n in thms}, 'MCP_COVERAGE')
    for i, n in enumerate(thms):
        t = structured(get(m + f'mcp-verify-{i:02d}.json'))
        need(t['warnings'] == [] and sorted(t['axioms']) == axioms[n], 'MCP_THEOREM:' + n)
    obs = j(m + 'declaration-observations.json')
    need(len(obs) == 17 and {x['name'] for x in obs} == names and all(x['print_observed'] and x['direct'] == x['mcp'] == 'standard_axioms_observed' and not x['local_diagnostics'] for x in obs), 'ALL_DECLARATIONS')
    inputs = j(v + 'inputs-before.json')
    d = j(v + 'input-stability-differences.json')
    need(inputs == j(v + 'inputs-after-direct.json') == j(v + 'inputs-after-mcp.json') and len(inputs['local_dependencies']) == 993 and len(inputs['external_oleans']) == 121 and s['input_stable'] and d == s['input_drift'] and d['before_to_direct'] == d['direct_to_mcp'] == [], 'INPUT_STABILITY')
    need(sha(get(m + 'candidate.olean')) == dr['olean_sha256'] == d['direct_olean_before_mcp'] == d['direct_olean_after_mcp'] and lake['olean_sha256'] == d['import_olean_before_mcp'] == d['import_olean_after_mcp'], 'OLEAN_STABILITY')
    need(s['parent_dependency_matches'] == 993 and s['parent_audit_count'] == 15 and s['parent_nested_failures_replayed'] and s['r1_established_axioms_preserved'] and s['r1_failure_replayed'] and s['r2_pre_lean_failure_verified'] and s['parser_sha256'] == PARSER and s['hom_category_equivalence'] == s['intrinsic_local_hom_category'] == 'PROVED' and s['historical_f125_concrete_transport'] == 'BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS' and all(s[k] == 'NOT_CLAIMED' for k in ('arbitrary_weak_transition_descent', 'weak_bilimit', 'hyperdescent')) and s['merge_authority'] is False and s['independent_ci'] is False, 'SCOPE_AND_PARENT')
    return s


def checked_zip(path, key):
    _, size, digest, count = ARCHIVES[key]
    need(path.stat().st_size == size and sha(path.read_bytes()) == digest, 'ARCHIVE_BYTES:' + key)
    z = zipfile.ZipFile(path)
    need(len(z.namelist()) == len(set(z.namelist())) == count and z.testzip() is None, 'ARCHIVE_CRC:' + key)
    return z


def binding():
    cur = Path('independent647')
    head = os.environ['GITHUB_SHA']
    need(git(cur, 'rev-parse', 'HEAD') == head and git(cur, 'rev-parse', 'HEAD^') == HEAD and git(cur, 'rev-parse', 'HEAD~2') == BASE and git(cur, 'rev-parse', 'HEAD~2^{tree}') == BASE_TREE, 'INDEPENDENT_HEAD')
    need(git(cur, 'rev-parse', 'HEAD^{tree}') != TREE and git(cur, 'rev-parse', 'HEAD~2^{tree}') == BASE_TREE and set(git(cur, 'diff', '--name-status', HEAD, head).splitlines()) == {'A\t' + p for p in FILES}, 'APPEND_ONLY')
    need(git(Path('v647r3'), 'rev-parse', 'HEAD') == HEAD and git(Path('v647r3'), 'rev-parse', 'HEAD^{tree}') == TREE and git(cur, 'hash-object', SOURCE) == BLOB and sha((cur / SOURCE).read_bytes()) == SOURCE_SHA, 'CANDIDATE_PIN')
    run, attempt = int(os.environ['GITHUB_RUN_ID']), int(os.environ['GITHUB_RUN_ATTEMPT'])
    need(run != RUN, 'SAME_RUN')
    return {'head': head, 'tree': git(cur, 'rev-parse', 'HEAD^{tree}'), 'run_id': run, 'attempt': attempt, 'candidate_head': HEAD, 'candidate_tree': TREE}


def main():
    need(len(sys.argv) == 2 and sys.argv[1] in ('preflight', 'compare'), 'PHASE')
    now = binding()
    temp = Path(os.environ['RUNNER_TEMP'])
    proof = temp / 'qi-v647-r3-independent-proof'
    fresh = temp / 'qi-v647-r3-evidence'
    if sys.argv[1] == 'preflight':
        proof.mkdir(exist_ok=False)
        sys.path.insert(0, str(Path('canonical').resolve()))
        from scripts import ci_verified_lean_project_cache_v1 as cache
        for attempt in (1, 2):
            run = cache.api(f'actions/runs/{RUN}/attempts/{attempt}')
            jobs = cache.api(f'actions/runs/{RUN}/attempts/{attempt}/jobs?per_page=100')
            need(run['id'] == RUN and run['head_sha'] == HEAD and run['status'] == 'completed' and run['run_attempt'] == attempt and run['path'].split('@', 1)[0] == '.github/workflows/qi-v647-r3-sandbox.yml' and jobs['total_count'] == len(jobs['jobs']) == 1, 'SANDBOX_ATTEMPT_BINDING')
            job = jobs['jobs'][0]
            need(job['head_sha'] == HEAD and job['status'] == 'completed', 'SANDBOX_JOB_BINDING')
            if attempt == 2:
                steps = {x['name']: x['conclusion'] for x in job['steps']}
                need(job['id'] == JOB and run['conclusion'] == job['conclusion'] == 'success' and all(steps[n] == 'success' for n in ('Compare R1 and R2 failure evidence, restore parser and evaluate every R3 declaration', 'Retain v6.47 R3 candidate evidence including failures', 'Retain v6.47 candidate evidence including failures')), 'SANDBOX_SUCCESS')
            else:
                need(run['conclusion'] != 'success' and job['conclusion'] != 'success', 'FIRST_ATTEMPT_NOT_SUCCESS')
            save(proof / f'attempt-{attempt}-run.json', run)
            save(proof / f'attempt-{attempt}-jobs.json', jobs)
        for key, (aid, size, digest, _) in ARCHIVES.items():
            meta = cache.api(f'actions/artifacts/{aid}')
            w = meta['workflow_run']
            need(meta['id'] == aid and meta['size_in_bytes'] == size and meta['digest'] == 'sha256:' + digest and meta['expired'] is False and w['id'] == RUN and w['head_sha'] == HEAD and w['head_repository_id'] == w['repository_id'] == cache.REPO_ID, 'ARTIFACT_BINDING:' + key)
            save(proof / (key + '-metadata.json'), meta)
            cache.download_zip({'artifact_id': aid, 'artifact_size': size, 'artifact_digest': digest}, proof / (key + '.zip'))
        with checked_zip(proof / 'success.zip', 'success') as z, checked_zip(proof / 'attempt1.zip', 'attempt1') as f, checked_zip(proof / 'r1-replay.zip', 'r1-replay') as r:
            s = validate(z.read)
            need(s['direct']['olean_sha256'] == DIRECT and s['lake_import']['olean_sha256'] == IMPORT and z.read('research-head.txt').decode().strip() == f.read('research-head.txt').decode().strip() == HEAD, 'ARCHIVED_R3_PIN')
            need(json.loads(z.read('preflight.json'))['attempt'] == 2 and json.loads(f.read('preflight.json'))['attempt'] == 1 and 'validation/sandbox.json' not in f.namelist() and all(f.read(n) == z.read(n) for n in ('r1-failed.zip', 'r2-failed.zip', 'r2-failure.json')), 'FIRST_ATTEMPT_ARCHIVE')
            need(json.loads(r.read('validation/sandbox.json'))['status'] == 'HOLD' and len(json.loads(r.read('validation/inventory.json'))) == 17 and r.read('validation/ParseImports.lean') == z.read('validation/ParseImports.lean'), 'R1_REPLAY_ARCHIVE')
        save(proof / 'binding.json', now)
        print('QI_V647_R3_INDEPENDENT_PREFLIGHT_GREEN', flush=True)
        return
    need(json.loads((proof / 'binding.json').read_bytes()) == now, 'PREFLIGHT_BINDING')
    with checked_zip(proof / 'success.zip', 'success') as z:
        before, after = validate(z.read), validate(lambda n: (fresh / n).read_bytes())
        need(before['direct']['axioms'] == after['direct']['axioms'] and before['mcp']['axioms'] == after['mcp']['axioms'] and before['scope'] == after['scope'], 'INDEPENDENT_AXIOMS_SCOPE')
        for n in ('r1-failed.zip', 'r2-failed.zip', 'r1-replay.json', 'r2-failure.json', 'parser-restoration.json', 'validation/candidate-source.lean', 'validation/ParseImports.lean', 'validation/inventory.json', 'validation/inputs-before.json', 'validation/module/declaration-observations.json'):
            need(z.read(n) == (fresh / n).read_bytes(), 'INDEPENDENT_EVIDENCE:' + n)
        for n in ('mcp-diagnostics-full.json', *(f'mcp-verify-{i:02d}.json' for i in range(5))):
            p = 'validation/module/' + n
            need(structured(z.read(p)) == structured((fresh / p).read_bytes()), 'INDEPENDENT_MCP:' + n)
        pre = json.loads((fresh / 'preflight.json').read_bytes())
        need(pre['head'] == HEAD and pre['run_id'] == now['run_id'] and pre['attempt'] == now['attempt'], 'FRESH_RUN_BINDING')
        ole = Path('canonical/.lake/build/lib/lean') / (SOURCE.removeprefix('formal/').removesuffix('.lean') + '.olean')
        need(sha(ole.read_bytes()) == after['lake_import']['olean_sha256'], 'FRESH_IMPORT_BYTES')
        receipt = dict(now, status='QI_V647_R3_INDEPENDENT_LEAN_GREEN', canonical_head=BASE, canonical_tree=BASE_TREE, source_blob=BLOB, source_sha256=SOURCE_SHA, sandbox_run_id=RUN, sandbox_job_id=JOB, sandbox_attempt=2, direct_audit_count=17, full_mcp_declaration_count=17, individual_mcp_theorem_count=5, axioms=after['direct']['axioms'], fresh_direct_olean=after['direct']['olean_sha256'], fresh_import_olean=after['lake_import']['olean_sha256'], direct_olean_equal=before['direct']['olean_sha256'] == after['direct']['olean_sha256'], import_olean_equal=before['lake_import']['olean_sha256'] == after['lake_import']['olean_sha256'], input_stable=True, error_warning_sorryAx=[0, 0, 0], first_attempt_preserved=True, parent_dependency_matches=993, parent_nested_failures_replayed=True, scope=after['scope'], historical_f125_concrete_transport=after['historical_f125_concrete_transport'], weak_bilimit='NOT_CLAIMED', hyperdescent='NOT_CLAIMED', merge_authority=False)
        save(proof / 'independent.json', receipt)
        print(json.dumps(receipt, sort_keys=True), flush=True)


if __name__ == '__main__':
    main()
