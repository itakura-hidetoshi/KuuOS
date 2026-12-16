"""FADE. Controlled fanotify payloads and timing in a fresh private tmpfs."""
import hashlib,json,os,subprocess,sys,time
from pathlib import Path
def need(c):
    if not c:raise ValueError('controlled delivery')
N=384
def data(j):return (str(j)+'#').encode()*64
def sha(b):return hashlib.sha256(b).hexdigest()
if sys.argv[1]=='outer':
    for j in range(N):
        Path('/tmp/f'+str(j)).write_bytes(data(j))
        time.sleep(.00025)
    for j in range(N):
        need(Path('/tmp/f'+str(j)).read_bytes()==data(j))
        time.sleep(.00025)
else:
    d=Path(sys.argv[1])
    need(os.stat('/proc/self/ns/mnt').st_ino!=os.stat('/proc/1/ns/mnt').st_ino)
    subprocess.run(['/usr/bin/mount','-n','-t','tmpfs','-o','size=8M,nosuid,nodev,noexec','tmpfs','/tmp'],check=True)
    out=d/(sys.argv[2]+'.json')
    cmd=[sys.executable,'-I','-B','-S',d/'R51RAccess.py',out,sys.executable,'-I','-B',__file__,'outer','-','-',d,'control']
    p=subprocess.run(cmd,capture_output=True,timeout=15)
    need(p.returncode==0)
    a=json.loads(out.read_bytes())
    need(a['exit']==0 and len(a['objects'])==len(a['journal'])==len(a['events'])==N)
    need(len(a['samples'])==a['counts'][2]==2*N and all(a['linked']))
    seq=[[s[0],*s[3:]] for s in a['samples']]
    expected=[[sha(('/tmp/f'+str(j)).encode()),m,len(data(j)),sha(data(j))] for m in [8,1] for j in range(N)]
    need(seq==expected)
    need(all(not deleted and count==1 for _,_,_,deleted,count in a['events']))
    print(json.dumps(dict(variant=sys.argv[2][0],counts=a['counts'],cpu_ns=a['collector_cpu_ns'],payload=sha(json.dumps(seq).encode()))))
