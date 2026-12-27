"""Rebuild each certified module in its original Lean import context."""
from pathlib import Path
import json, re, subprocess, sys

here = Path(__file__).resolve().parent
d = here.parent / "integration"
manifest = json.loads((here / 'sources.json').read_text())
for name, sha in manifest['blobs'].items():
    raw = (d/name).read_bytes()
    if name in manifest['workflow_views']:
        for wf, oid in manifest['historical_workflows'].items():
            url = f'https://api.github.com/repos/itakura-hidetoshi/KuuOS/git/blobs/{oid}#{wf}'
            raw = raw.replace(url.encode(), ('.github/workflows/'+wf).encode())
    assert subprocess.check_output(['git','hash-object','--stdin'],input=raw).decode().strip() == sha, name
if sys.argv[1] == 'inputs':
    print("Verified blobs",len(manifest['blobs']))
    sys.exit(0)

def run(*args):
    p = subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(p.stdout, flush=True)
    p.check_returncode()
    assert not re.search(r'warning:|error:|sorry',p.stdout)
    return p.stdout

template = (d/'KanshoK14Audit_u2.lean').read_text().rsplit('#[',1)[0]
audits = {x for x in manifest['blobs'] if re.fullmatch(r'Kansho.*(?:Walk|Audit)_\w+\.lean',x)}
total = 0
for source, aliases, expected in manifest['modules']:
    print("SOURCE",source,flush=True)
    for mod in aliases:
        log = run('lean','-o',f'support/{mod}.olean',d/source)
        roots = re.findall(r"'([^']+)' (?:does not depend on any axioms|depends on axioms:)",log)
        assert len(roots) == expected, (roots,expected)
        for deps in re.findall(r'depends on axioms: \[([^\]]*)\]',log):
            assert set(re.findall(r'[\w.]+',deps)) <= {'Classical.choice','propext','Quot.sound'}
        audit = source.replace('_','Audit_')
        if 'Site_' in source:
            audit = source.replace('Site_', 'Audit_')
        if 'Five_' in source or 'Joint_' in source:
            audit = source.replace('_','Audit_')
        if audit not in audits:
            audit = re.sub(r'(Frontier|Replay)?_', 'Walk_', source)
        if mod=='Binding':
            audit = 'KanshoK5Audit_a2.lean'
        if audit in audits:
            assert 'watched=0 GrayGrade=0' in run('lean',d/audit)
            audits.remove(audit)
    total += len(roots)
    walk = template.replace('import K14Five','import '+mod)
    if mod in ('Kansho','K5Replay'):
        # These roots are fragment-local or finite replay lemmas. Require
        # their observed absence of direct Kuu/KUOS namespace dependencies.
        walk = walk.replace(' || project == 0',' || project != 0')
    Path('WalkAll.lean').write_text(walk+'#['+','.join(chr(96)+n for n in roots)+']\n')
    assert 'watched=0 GrayGrade=0' in run('lean','WalkAll.lean')
assert not audits, audits
print("Axiom checks including definitions and historical stages",total)
