#!/usr/bin/env python3
"""Qi v6.10 R3: pinned direct Lean and actual MCP on stable Lake parent."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

PARENT = 'formal/KUOS/Architecture/QiC60FacewiseHigherAssemblyV6_9.lean'
PARENT_BLOB = '3ebb23e37487857d16fea380b3edbb32b4655d8a'
PARENT_SHA = '2d769fcafc6ee486c7d521e0409e8fe5eb1c366b12ada057a9c8827cf7292ef1'
PARENT_OLEAN_SHA = '36a3e7f87e7a40f2acac222278b62f47d4eee09ab4d64c3d82165b157f6969f7'
SOURCE = 'formal/KUOS/Architecture/QiC60SharedEdgeHigherTransportV6_10.lean'
BLOB = 'db0ca1c961e6e84e3f375fbf100fa496ab357ec9'
SOURCE_SHA = '2a9353fdabd8134f69d1ad61f9138724cc76f3775b274af210d12e5d7c22e15b'
NS = 'KUOS.Architecture.QiC60SharedEdgeV610.'
LEAN = 'leanprover/lean4:v4.30.0-rc2'
MATHLIB = '5450b53e5ddc75d46418fabb605edbf36bd0beb6'
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
MCP_VERSION = '0.30.0'
BASE = '8edd6426158b060d7743da10cd6a3ab4afe4117a'
BASE_TREE = '2c820f60fe57d4475a65e0daccd6f764faca7ff9'


def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def blob(raw):
    return hashlib.sha1(b'blob ' + str(len(raw)).encode() + b'\0' + raw).hexdigest()


def save(path, obj):
    with path.open('x') as f:
        f.write(json.dumps(obj, sort_keys=True, indent=2, ensure_ascii=False) + '\n')


def normalize(ax):
    need(isinstance(ax, list) and all(isinstance(x, str) for x in ax), 'AXIOM_FORMAT')
    aliases = {'Classical.choice.{u}': 'Classical.choice', 'Quot.sound.{u}': 'Quot.sound'}
    result = [aliases.get(x, x) for x in ax]
    need(len(set(result)) == len(result) and set(result) <= ALLOWED, 'NONSTANDARD_OR_DUPLICATE_AXIOM')
    return sorted(result)


def inventory(raw):
    need(blob(raw) == BLOB and sha(raw) == SOURCE_SHA, 'CANDIDATE_HASH')
    s = raw.decode('utf-8')
    names = re.findall(r'(?m)^(?:def|theorem|inductive|abbrev) ([sS]electedV610\w+)', s)
    thms = re.findall(r'(?m)^theorem (selectedV610\w+)', s)
    need(len(names) == len(set(names)) == 31 and len(thms) == 18, 'DECLARATION_INVENTORY')
    need(names == re.findall(r'(?m)^#print axioms ([sS]electedV610\w+)\s*$', s), 'AUDIT_INVENTORY')
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r'\b(?:sorry|admit|axiom|unsafe|native_decide)\b', without_comments_strings(s)), 'FORBIDDEN_SOURCE_TOKEN')
    return names, thms


def audits(log, names):
    need(not re.search(r'\b(?:error|warning):|\bsorryAx\b', log), 'LEAN_DIAGNOSTIC')
    found = re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])", log, re.S)
    result = {}
    for full, _, raw in found:
        if not full.startswith((NS + 'selectedV610', NS + 'SelectedV610')):
            continue
        n = full.removeprefix(NS)
        need(n in names and n not in result, 'UNKNOWN_OR_DUPLICATE_AUDIT:' + n)
        result[n] = normalize([a.strip() for a in raw.split(',') if a.strip()])
    need(set(result) == set(names), 'MISSING_AUDIT:' + str(sorted(set(names) - set(result))))
    return result


def structured(response):
    value = response.get('result')
    need(isinstance(value, dict) and value.get('isError') is False, 'MCP_ERROR')
    items = value.get('content')
    need(isinstance(items, list) and all(isinstance(x, dict) for x in items), 'MCP_CONTENT')
    texts = [x.get('text') for x in items if x.get('type') == 'text']
    need(len(texts) == 1 and isinstance(texts[0], str), 'MCP_TEXT_RESULT')
    txt = json.loads(texts[0])
    obj = value.get('structuredContent')
    need(isinstance(obj, dict), 'MCP_STRUCTURED_RESULT')
    if set(obj) == {'result'}:
        obj = obj['result']
    need(isinstance(obj, dict) and obj == txt, 'MCP_REPRESENTATION_MISMATCH')
    return obj


def diagnostics(response):
    d = structured(response)
    need(d.get('success') is True and d.get('partial') is False and d.get('timed_out') is False
         and d.get('failed_dependencies') == [] and d.get('items') == [], 'MCP_DIAGNOSTICS')
    return d


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--root', required=True, type=Path)
    p.add_argument('--candidate', required=True, type=Path)
    p.add_argument('--out', required=True, type=Path)
    p.add_argument('--base', required=True, help='Independently observed post-v6.09 canonical HEAD')
    p.add_argument('--base-tree', required=True, help='Independently observed post-v6.09 canonical tree')
    p.add_argument('--validation-head', required=True, help='Exact isolated checkout HEAD')
    p.add_argument('--parent-receipt', required=True, type=Path)
    a = p.parse_args()
    need(a.base == BASE and a.base_tree == BASE_TREE, 'EXACT_BASE_BINDING')
    root, candidate, out = a.root.resolve(), a.candidate.resolve(), a.out.resolve()
    need(all(re.fullmatch(r'[0-9a-f]{40}', v) for v in (a.base, a.base_tree, a.validation_head)), 'SHA_FORMAT')
    need(os.environ.get('GITHUB_ACTIONS') == 'true' and os.environ.get('GITHUB_SHA') == a.validation_head, 'ISOLATED_RUNNER_BINDING')
    # Must be a separate checkout. No writing to the validation source checkout.
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root), 'PATH_SCOPE')
    need(candidate.name == Path(SOURCE).name, 'SOURCE_FILENAME')
    need(subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=candidate.parent, text=True).strip() == a.validation_head, 'VALIDATION_HEAD_DRIFT')
    need(subprocess.check_output(['git', 'hash-object', str(candidate)], cwd=candidate.parent, text=True).strip() == BLOB, 'VALIDATION_BLOB_DRIFT')
    need(subprocess.check_output(['git', 'show', f'{a.validation_head}:{SOURCE}'], cwd=candidate.parent) == candidate.read_bytes(), 'VALIDATION_SOURCE_NOT_COMMITTED')
    out.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0, str(root))

    def pins():
        need(subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=root, text=True).strip() == a.base, 'BASE_DRIFT')
        need(subprocess.check_output(['git', 'rev-parse', 'HEAD^{tree}'], cwd=root, text=True).strip() == a.base_tree, 'BASE_TREE_DRIFT')
        need(subprocess.check_output(['git', 'show', f'{a.base}:{PARENT}'], cwd=root) == (root/PARENT).read_bytes(), 'PARENT_NOT_COMMITTED')
        need((root/'lean-toolchain').read_text().strip() == LEAN, 'LEAN_PIN')
        packages = json.loads((root/'lake-manifest.json').read_text())['packages']
        need([x['rev'] for x in packages if x['name'] == 'mathlib'] == [MATHLIB], 'MATHLIB_PIN')
        for path in ('lean-toolchain', 'lake-manifest.json'):
            need(subprocess.check_output(['git', 'show', f'{a.base}:{path}'], cwd=root) == (root/path).read_bytes(), 'PIN_SOURCE_DRIFT')
        need(blob((root/PARENT).read_bytes()) == PARENT_BLOB and sha((root/PARENT).read_bytes()) == PARENT_SHA, 'PARENT_SOURCE_DRIFT')
        subprocess.run(['git', 'diff', '--exit-code', a.base, '--', 'formal', 'lean', 'lakefile.toml', 'lake-manifest.json', 'lean-toolchain'], cwd=root, check=True)

    pins()
    raw = candidate.read_bytes()
    names, thms = inventory(raw)
    version = subprocess.check_output(['lean', '--version'], cwd=root, text=True).strip()
    need('version 4.30.0-rc2' in version, 'LEAN_VERSION')
    parent = root/'.lake/build/lib/lean/KUOS/Architecture/QiC60FacewiseHigherAssemblyV6_9.olean'
    need(parent.is_file(), 'PARENT_OLEAN_MISSING')
    ph = sha(parent.read_bytes())
    pr = json.loads(a.parent_receipt.read_bytes())
    need(pr['status'] == 'QI_V609_LAKE_PARENT_AUDITED' and pr['canonical_head'] == a.base
         and pr['canonical_tree'] == a.base_tree and pr['validation_head'] == a.validation_head
         and pr['source_blob'] == PARENT_BLOB and pr['source_sha256'] == PARENT_SHA
         and pr['standalone_olean_sha256'] == PARENT_OLEAN_SHA
         and pr['lake_olean_sha256'] == ph and pr['lean_version'] == version
         and pr['prior_independent_archive_sha256'] == '1e61de5319d991e27128ca64e7637249bad71ed50855c9ab721b8b6d3705afd7'
         and pr['v605_r1_failure_archive_sha256'] == 'e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
         and pr['v608_r1_failure_archive_sha256'] == '63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
         and pr['v609_r1_failure_archive_sha256'] == '3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b'
         and pr['v609_r2_failure_archive_sha256'] == 'fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b'
         and pr['v610_r1_failure_archive_sha256'] == 'c4f6dea5486347c4a6756bfbaec371dd7b78aa3422e4ee61999143b00d0b0ea6'
         and pr['v610_r2_failure_archive_sha256'] == 'c15a755b7c7967917e3e1dce2f5b4d57a7277c7337b9cd61170a78099a08dfa2'
         and pr['v607_lineage_only'] is True
         and pr['v607_historical_olean_sha256'] == '6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1'
         and pr['audit_count'] == 30 and pr['error_warning_sorryAx'] == [0,0,0],
         'PARENT_LAKE_RECEIPT_BINDING')
    prerequisite = root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    qh = pr['v607_optional_current_olean_sha256']
    need(qh is None or (isinstance(qh,str) and re.fullmatch(r'[0-9a-f]{64}',qh)), 'V607_OPTIONAL_FORMAT')
    need((sha(prerequisite.read_bytes()) if prerequisite.is_file() else None) == qh, 'V607_OPTIONAL_OBSERVATION_DRIFT')
    geometry=pr['geometry_dependencies']
    need(pr['lineage_only'] is False and len(geometry)==22,'GEOMETRY_RECEIPT')
    def geometry_snapshot():
        observed={}
        for module, expected in geometry.items():
            path=module.replace('.','/')
            lean=root/('formal/'+path+'.lean')
            ole=root/('.lake/build/lib/lean/'+path+'.olean')
            need(lean.is_file() and ole.is_file(),'GEOMETRY_MISSING:'+module)
            observed[module]={'source_blob':blob(lean.read_bytes()),
                              'source_sha256':sha(lean.read_bytes()),
                              'olean_sha256':sha(ole.read_bytes())}
        need(observed==geometry,'GEOMETRY_DRIFT')
        return observed
    # Snapshot independently for every phase; record actual changed input before failing.
    def stable(stage):
        obs = {'stage': stage, 'source_sha256': sha(target.read_bytes()) if target.is_file() else None,
               'candidate_sha256': sha(candidate.read_bytes()),
               'parent_olean_sha256': sha(parent.read_bytes()) if parent.is_file() else None,
               'v607_optional_current_olean_sha256': sha(prerequisite.read_bytes()) if prerequisite.is_file() else None,
               'geometry_dependencies': geometry_snapshot()}
        save(out/('inputs-'+stage+'.json'), obs)
        need(obs['source_sha256'] == SOURCE_SHA and obs['candidate_sha256'] == SOURCE_SHA
             and obs['parent_olean_sha256'] == ph and obs['v607_optional_current_olean_sha256'] == qh,
             'INPUT_DRIFT:'+json.dumps(obs,sort_keys=True))
        return obs
    target = root/SOURCE
    need(not target.exists(), 'OVERWRITE_FORBIDDEN')
    with target.open('xb') as f:
        f.write(raw)
    stable('before-direct')
    result = out/'candidate.olean'
    start = time.monotonic()
    with (out/'direct.log').open('x') as f:
        proc = subprocess.run(['lake', 'env', 'lean', '-DwarningAsError=true', '-Dweak.sorryAsError=true', '-o', str(result), SOURCE], cwd=root, stdout=f, stderr=subprocess.STDOUT)
    dt = time.monotonic() - start
    log = (out/'direct.log').read_text()
    print(log, flush=True)
    need(proc.returncode == 0 and result.is_file(), 'DIRECT_LEAN_FAILED')
    rows = audits(log, names)
    stable('after-direct')
    direct = {'status': 'QI_V610_R3_DIRECT_LOCAL_ONLY', 'base': a.base, 'base_tree': a.base_tree,
              'validation_head': a.validation_head, 'source_blob': BLOB, 'source_sha256': sha(raw),
              'parent_blob': PARENT_BLOB, 'parent_olean_sha256': ph, 'lean_version': version,
              'parent_receipt_sha256': sha(a.parent_receipt.read_bytes()),
              'direct_seconds': dt, 'axioms': rows, 'olean_sha256': sha(result.read_bytes()),
              'independent_ci': False, 'merge_authority': False}
    save(out/'direct.json', direct)
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import (
        MCPClient, PROTOCOL_VERSION, call_tool, tool_map, DISABLED_DURING_PROBE, server_version)
    cmd = ['uvx', '--from', f'lean-lsp-mcp=={MCP_VERSION}', 'lean-lsp-mcp', '--transport', 'stdio']
    version_mcp = server_version(cmd[:-2], root)
    env = {'LEAN_PROJECT_PATH': str(root), 'LEAN_LOG_LEVEL': 'NONE', 'LEAN_MCP_DISABLED_TOOLS': DISABLED_DURING_PROBE, 'LEAN_MCP_SCRATCH_SLOTS': '1'}
    mp = {}
    start = time.monotonic()
    stable('before-mcp')
    client = MCPClient(cmd, cwd=root, env=env, timeout_seconds=240)
    try:
        init = client.request('initialize', {'protocolVersion': PROTOCOL_VERSION, 'capabilities': {}, 'clientInfo': {'name': 'Qi-v610-R3', 'version': '1'}})
        save(out/'mcp-initialize.json', init)
        need(init['result']['serverInfo']['version'] == MCP_VERSION, 'MCP_VERSION')
        client.notify('notifications/initialized')
        tools = tool_map(client.request('tools/list'))
        need({'lean_diagnostic_messages', 'lean_verify'} <= set(tools), 'MCP_TOOLS')
        stable('mcp-initialized')
        for severity in ('error', 'warning'):
            r = call_tool(client, 'lean_diagnostic_messages', {'file_path': SOURCE, 'timeout_s': 180, 'severity': severity})
            save(out/f'mcp-diagnostics-{severity}.json', r)
            diagnostics(r)
            stable('mcp-diagnostics-'+severity)
        for i, n in enumerate(thms):
            stable(f'mcp-before-{i:02d}')
            r = call_tool(client, 'lean_verify', {'file_path': SOURCE, 'theorem_name': NS+n, 'scan_source': False})
            save(out/f'mcp-verify-{i:02d}.json', r)
            d = structured(r)
            mp[n] = normalize(d.get('axioms'))
            need(d.get('warnings') == [] and mp[n] == rows[n], 'MCP_AXIOM_MISMATCH:' + n)
            stable(f'mcp-after-{i:02d}')
            print('QI_V610_MCP_AXIOMS', n, json.dumps(mp[n]), flush=True)
    finally:
        client.close()
    mt = time.monotonic() - start
    pins()
    stable('final')
    need(len(mp) == 18 and set(mp) == set(thms), 'MCP_INCOMPLETE')
    receipt = {'status': 'QI_V610_R3_SANDBOX_GREEN', 'canonical_head': a.base, 'canonical_tree': a.base_tree,
               'validation_head': a.validation_head, 'source_blob': BLOB, 'source_sha256': sha(raw),
               'parent_olean_sha256': ph, 'olean_sha256': sha(result.read_bytes()),
               'parent_receipt_sha256': sha(a.parent_receipt.read_bytes()),
               'standalone_parent_olean_sha256': PARENT_OLEAN_SHA,
               'direct_receipt_sha256': sha((out/'direct.json').read_bytes()), 'direct_seconds': dt,
               'mcp_seconds': mt, 'direct_audit_count': 31, 'mcp_theorem_count': 18, 'mcp_axioms': mp,
               'mcp_version': version_mcp, 'error_warning_sorryAx': [0,0,0],
               'v605_r1_failure_archive_sha256': pr['v605_r1_failure_archive_sha256'],
               'prior_independent_archive_sha256': pr['prior_independent_archive_sha256'],
               'v608_r1_failure_archive_sha256': pr['v608_r1_failure_archive_sha256'],
               'v609_r1_failure_archive_sha256': pr['v609_r1_failure_archive_sha256'],
               'v609_r2_failure_archive_sha256': pr['v609_r2_failure_archive_sha256'],
               'v610_r1_failure_archive_sha256': pr['v610_r1_failure_archive_sha256'],
               'v610_r2_failure_archive_sha256': pr['v610_r2_failure_archive_sha256'],
               'v607_historical_olean_sha256': pr['v607_historical_olean_sha256'],
               'v607_optional_current_olean_sha256': qh,
               'v607_lineage_state': pr['v607_lineage_state'],
               'v607_lineage_only': True,
               'historical_f125_concrete_transport': 'BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS',
               'scope': 'SHARED_EDGE_TYPED_BOUNDARY_AND_CONDITIONAL_WITNESS_TRANSPORT',
               'geometry_dependencies': geometry, 'lineage_only': False,
               'independent_ci': False, 'merge_authority': False}
    save(out/'sandbox.json', receipt)
    print(json.dumps(receipt, sort_keys=True), flush=True)


if __name__ == '__main__':
    main()
