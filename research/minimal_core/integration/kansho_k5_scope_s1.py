from pathlib import Path
import hashlib,json,re
base=Path('certified/formal')
def sha(s):return hashlib.sha256(s.encode()).hexdigest()
def uncomment(s):
    last=''
    while last!=s:
        last=s
        s=re.sub(r'/-((?!/-|-/)[\s\S])*?-/',' ',s)
    return re.sub(r'--[^\n]*','',s)
def closure(root):
    seen={};external=set();gray=[];imports=0;pending=[root]
    while pending:
        n=pending.pop()
        if n in seen:continue
        path=base/(n.replace('.','/')+'.lean')
        if not path.is_file():
            assert not n.startswith(('Kuu.','KUOS.')),n
            external.add(n);continue
        s=path.read_text()
        seen[n]=sha(s)
        t=uncomment(s)
        if 'GrayGrade' in t:gray.append(n)
        for m in re.findall(r'(?m)^\s*(?:(?:public|private|meta|all)\s+)*import\s+([^\n]+)',t):
            for q in m.strip().split():
                if q not in ('all','meta','public','private'):
                    pending.append(q);imports+=1
    return dict(root=root,modules=len(seen),links=imports,external=sorted(external),gray=gray,digest=sha(json.dumps(seen,sort_keys=True)))
for root in ('KUOS.Architecture.DependentOriginationEtaV126','Kuu.F112.PolygonNativeF55P94DK5PentagonatorThirteenCellNecessity'):
    row=closure(root)
    print('K5scope',json.dumps(row,sort_keys=True))
    assert not row['gray']
    assert all(n.startswith(('Mathlib','Init','Lean','Std','Batteries','Aesop','Qq')) for n in row['external'])
