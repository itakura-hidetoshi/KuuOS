"""Run from this experiment directory inside a full local clone."""
from common import *
pins=json.loads(Path("pins.json").read_text())
check(not Path("up").exists(),"up exists")
for name,digest in pins['blobs'].items():
 import subprocess
 data=subprocess.check_output(['git','show',pins['commit']+':'+name])
 check(hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==digest,name)
 dest=Path("up")/name
 dest.parent.mkdir(parents=True,exist_ok=True)
 dest.write_bytes(data)
Path('out').mkdir(exist_ok=True)
print(verify_pins())
