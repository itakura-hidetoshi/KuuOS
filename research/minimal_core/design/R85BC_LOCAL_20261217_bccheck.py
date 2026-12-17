import json,re,hashlib,sys
from pathlib import Path
r=json.load(open(sys.argv[1]))
def ck(t):
    if not t:raise ValueError('check')
a,b=r['archives']
ck(a['metrics']['dist']==b['metrics']['dist'] and '4.30.0-rc2' in a['metrics']['lean-version']==b['metrics']['lean-version'])
ck(a['metrics']['axioms']==b['metrics']['axioms'])
lines=a['metrics']['axioms'].splitlines()
ck(len(lines)==len(r['decl']))
for n,l in zip(r['decl'],lines):
    start="'R85BC."+n+"' "
    ck(l.startswith(start))
    x=l[len(start):]
    if x=='does not depend on any axioms':continue
    m=re.fullmatch(r'depends on axioms: \[([^\]]+)\]',x)
    ck(m and set(m[1].split(', '))<={'Classical.choice','propext','Quot.sound'})
print('axioms ok',len(lines))
data=json.load(open('local/integration/candidate.bc'))
from collections import Counter
s=Counter()
for k,(r,j) in data.items():
    n=int(k[0])
    for typ in ['warm','cold']:
        v=r[typ]
        ck(v['states']==4*(1<<n)*(n+1))
        ck(v['extra']==v['proposals']-v['rejected'])
    s.update(j['counts'])
ck(sum(s.values())==5960 and s['impossible']==1054)
print(s)
