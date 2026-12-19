from pathlib import Path
from random import Random
import hashlib,json,resource,sys,time
N=1000
BUDGET={'state_bytes':16777216,'cpu_seconds':600,'address_space':268435456,'calls':1000,'input_tokens':4096,'output_tokens':512}
def encode(o):return json.dumps(o,sort_keys=True,separators=(',',':'),allow_nan=False).encode()
def sha(o):return hashlib.sha256(encode(o)).hexdigest()
def check(ok,why):
 if not ok:raise ValueError(why)
def verify_pins():
 pins=json.loads(Path('pins.json').read_text())
 for path,blob in pins['blobs'].items():
  raw=Path('up',path).read_bytes()
  check(hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==blob,path)
 check(set(pins['blobs'])=={str(p.relative_to('up')) for p in Path('up').rglob('*.py')}|{'LICENSE'},'unexpected module')
 return pins['commit']
def limit():
 for k,v in [(resource.RLIMIT_CPU,BUDGET['cpu_seconds']),(resource.RLIMIT_AS,BUDGET['address_space'])]:
  resource.setrlimit(k,(v,v))
def cases():
 rng=Random(6191000)
 for i in range(1,N+1):
  a,b,c,d=[rng.randrange(2) for _ in range(4)]
  y=(a,a,a^(b&c),1-a,a^(b&c),a^b^d)[(i-1)//167]
  yield dict(t=i,x=f'{a}{b}{c}{d}'),int(y^(rng.random()<.05)),y
def bounded(data):
 n=len(encode(data));check(n<=BUDGET['state_bytes'],'memory limit');return n
if __name__=='__main__':print(verify_pins())
