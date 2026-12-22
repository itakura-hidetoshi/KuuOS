import hashlib,json,zipfile,pathlib,sys
from pathlib import Path
root=Path(sys.argv[1])
m=json.loads((root/"verification.json").read_bytes())
sha=lambda x:hashlib.sha256(x).hexdigest()
def read(job):
 a=m[job]
 p=root/"artifacts"/(str(a["id"])+".zip")
 assert p.stat().st_size==a["size_in_bytes"] and "sha256:"+sha(p.read_bytes())==a["digest"]
 z=zipfile.ZipFile(p)
 assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
 assert z.read("proposal.txt").decode().strip()==m["sha"]
 assert z.read("base.txt").decode().strip()==m["base"]
 src=z.read("candidate.lean")
 assert hashlib.sha1(b"blob "+str(len(src)).encode()+b"\x00"+src).hexdigest()==m["blob"]
 return z
a,b=read('sandbox'),read('independent')
assert b.read("sandbox.zip")==Path(a.filename).read_bytes()
r=json.loads(b.read("independent-receipt.json"))
d=r.pop("receipt_digest")
assert d==sha(json.dumps(r,sort_keys=True,separators=(",",":")).encode())
assert r["independent_ci"] and r["actual_mcp_evaluation"] and r["independent_runner"]!=r["sandbox_runner"]
assert len(r["axioms"])==24 and len(r["mcp_axioms"])==13
assert set().union(*r["axioms"].values())=={"propext","Classical.choice","Quot.sound"}
assert all(r["axioms"][n]==v for n,v in r["mcp_axioms"].items())
for n,h in r["exact_compared_members"].items():
 assert sha(a.read(n))==h and a.read(n)==b.read(n)
assert len(a.read('closure.txt').splitlines())==6524
assert sum(x.startswith(b'#guard') for x in a.read('Differential.lean').splitlines())==5044
assert b.read('independent-receipt.json')==(root/'independent-receipt.json').read_bytes()
for item in m["previous"]:
 p=root/"artifacts"/(str(item["id"])+".zip")
 assert p.stat().st_size==item["size_in_bytes"] and "sha256:"+sha(p.read_bytes())==item["digest"]
 with zipfile.ZipFile(p) as z:
  assert z.testzip() is None and z.read("candidate.lean")==a.read("candidate.lean")
print(d)

