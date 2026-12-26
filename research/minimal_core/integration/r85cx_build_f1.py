import subprocess,os
order=[]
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
    order.append(name)
sys.setrecursionlimit(10000)
go("Kuu.F112.PolygonNativeF55P94DK5PentagonatorThirteenCellNecessity")
print("F112",len(seen),sum((base/(n.replace('.','/')+'.lean')).stat().st_size for n in seen),
    hashlib.sha256(json.dumps(seen,sort_keys=True).encode()).hexdigest(),sorted(n for n in external if n.startswith('Kuu'))[:10])
print("GrayGrade source matches", [n for n in seen if "GrayGrade" in (base/(n.replace('.','/')+'.lean')).read_text()][:8])

assert len(order)==192
assert hashlib.sha256(json.dumps(seen,sort_keys=True).encode()).hexdigest()=="b9800b58046971e33b081c29b2ce4ec711df207825db85d0fcae51d622a856c3"
go("Kuu.F112.PolygonNativeF55P94DK5PentagonatorFourteenCellNecessity")
print("CX14",len(order),hashlib.sha256(json.dumps(seen,sort_keys=True).encode()).hexdigest())
assert not any("GrayGrade" in (base/(n.replace(".","/")+".lean")).read_text() for n in order)
assert not any(n.startswith("Kuu") for n in external)
def run(args):
    with open('current.log','w') as f:
        result=subprocess.run(args,stdout=f,stderr=subprocess.STDOUT)
    if result.returncode:
        print(Path('current.log').read_text()[-3500:])
        result.check_returncode()
run(["lake","exe","cache","get"]+sorted(n for n in external if n.startswith("Mathlib")))
os.environ["LEAN_PATH"]=str(Path("support").resolve())+":"+subprocess.check_output(["lake","env","printenv","LEAN_PATH"],text=True).strip()
for i,n in enumerate(order):
    dest=Path("support")/(n.replace(".","/")+".olean")
    dest.parent.mkdir(parents=True,exist_ok=True)
    print(i,n,flush=True)
    run(["lean",*["-DwarningAsError=true","-Dlinter.unnecessarySimpa=false","-Dlinter.unusedVariables=false","-Dlinter.unusedSectionVars=false","-Dlinter.unreachableTactic=false","-Dlinter.unnecessarySeqFocus=false","-Dlinter.unusedTactic=false","-Dlinter.unusedSimpArgs=false"],"-R","formal","-o",str(dest),str(base/(n.replace(".","/")+".lean"))])
