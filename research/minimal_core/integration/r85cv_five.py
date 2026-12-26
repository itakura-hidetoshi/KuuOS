"""Static import closure. No compilation claim for F112."""
import sys,re,hashlib,json
from pathlib import Path
base=Path("formal")
seen={}
external=set()
def go(name):
    if name in seen:return
    p=base/(name.replace(".","/")+".lean")
    if not p.is_file():
        external.add(name)
        return
    s=p.read_text()
    seen[name]=hashlib.sha256(p.read_bytes()).hexdigest()
    for t in re.findall(r"(?m)^\s*(?:public\s+)?import\s+([A-Za-z0-9_.]+)",s):go(t)
sys.setrecursionlimit(10000)
go("Kuu.F112.PolygonNativeF55P94DK5PentagonatorThirteenCellNecessity")
print("F112",len(seen),sum((base/(n.replace('.','/')+'.lean')).stat().st_size for n in seen),
    hashlib.sha256(json.dumps(seen,sort_keys=True).encode()).hexdigest(),sorted(n for n in external if n.startswith('Kuu'))[:10])
print("GrayGrade source matches", [n for n in seen if "GrayGrade" in (base/(n.replace('.','/')+'.lean')).read_text()][:8])
