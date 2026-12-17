from pathlib import Path
import json,sys,zipfile,hashlib
def ck(ok):
    if not ok:raise ValueError('check')
r=json.load(open('axmeta.json'))
prior=json.load(open('ax50066138552.json'))
boots=set()
dists=set()
for run in (prior,r):
    for item in run['archives']:
        z=zipfile.ZipFile(str(item['id'])+'.zip')
        boots.add(z.read('boot'))
        dists.add(z.read('dist'))
        ck(z.read('source.lean')==Path('r1.lean' if run==prior else 'r2.lean').read_bytes())
        if run==r:
            ck(z.read('repair')==Path('repair.diff').read_bytes())
            ck(z.read('failed')==Path('failure.log').read_bytes())
            ck(b'4.30.0-rc2' in z.read('lean-version'))
            actual=z.read('axioms').decode().splitlines()
            expected=[]
            for name in r['decl']:
                tail={'realizedFactor':'[Classical.choice]','totalFactor':'[Classical.choice]','extraTest':'[propext, Classical.choice, Quot.sound]'}.get(name)
                expected.append("'R85AX."+name+"' "+('depends on axioms: '+tail if tail else 'does not depend on any axioms'))
            if actual!=expected:print('inspect',set(actual)^set(expected))
            ck(actual==expected)
ck(len(boots)==4 and len(dists)==1)
d=json.load(open('local/integration/candidate.json'))
ck(len(d['cover'])==36)
total=0
for name,row in d['cover'].items():
    good=set(row['successful'])
    bad=set(map(int,row['failed']))
    ck(not good&bad and good|bad==set(range(128)))
    ck(all((k in good)==any(m&k==m for m in row['minimal']) for k in range(128)))
    total+=len(bad)
print('failed masks',total,'good masks',4608-total)
print('ok')
