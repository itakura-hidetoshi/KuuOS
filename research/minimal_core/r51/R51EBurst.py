"""Synthetic timing only, on a new private tmpfs. No live equivalence claim.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import json,hashlib,os,time,sys
from pathlib import Path
def need(ok,msg):
    if not ok:raise ValueError(msg)
def sha(b):
    return hashlib.sha256(b).hexdigest()

def run():
    need(not os.listdir('/tmp') and os.readlink('/proc/self/ns/mnt')!=os.readlink('/proc/1/ns/mnt'),'isolation')
    start=time.process_time_ns()
    births=[]
    for k in range(20):
        fd=os.open('/tmp/burst',os.O_CREAT|os.O_EXCL|os.O_RDWR,0o600)
        payload=bytes([k])*256
        need(os.write(fd,payload)==256,'write')
        ino=os.fstat(fd).st_ino
        for _ in range(6000):
            need(os.pread(fd,256,0)==payload,'read')
        births.append([ino,sha(payload)])
        os.close(fd)
        os.unlink('/tmp/burst')
    print(json.dumps([births,os.getpid(),time.process_time_ns()-start]))

def verify(base):
    a=json.loads(Path(base+'.json').read_bytes())
    births,p,cpu=json.loads(Path(base+'.child').read_bytes())
    need(len(births)==len(a['objects'])==len(a['journal'])==20 and a['exit']==0,'coverage')
    need(len(set(a['objects'].values()))==20 and len(set(x[3] for x in a['journal']))==1,'unique')
    seen=set()
    for h,pid,ino,deleted,n in a['events']:
        need(h==sha(b'/tmp/burst') and pid==p and n>0,'task')
        seen.add(ino)
    need(seen=={x[0] for x in births},'access')
    for j,(i,d) in enumerate(births):
        e=a['journal'][j]
        need(e==[256,p,a['objects'][str(i)],e[3],sha(b'burst')],'create')
        need(d==sha(bytes([j])*256) and any(s==[sha(b'/tmp/burst'),i,p,s[3],256,d] and s[3]&8 for s in a['samples']),'sample')
    return dict(case=base,worker_ns=cpu,collector_ns=a['collector_cpu_ns'],emit_ns=a['emit_cpu_ns'],journal_ns=a['journal_ns'],
        counts=a['counts'],deleted_groups=sum(e[3] for e in a['events']),linked_inodes=len({s[1] for s,l in zip(a['samples'],a['linked'],strict=True) if l}),
        access_notifications=sum(e[4] for e in a['events']),read_calls=120000,stable_births=20,live='HOLD')
if __name__=='__main__':
    if sys.argv[1]=='run':run()
    else:print(json.dumps([verify(base) for base in sys.argv[1:]],sort_keys=True))
