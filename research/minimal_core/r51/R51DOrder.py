"""Controlled private tmpfs only. No inference of birth order from close order.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import hashlib,json,os,sys
from pathlib import Path

def require(c,msg):
    if not c:raise ValueError(msg)

def sha(b):
    return hashlib.sha256(b).hexdigest()

def produce():
    require(not os.listdir('/tmp') and os.readlink('/proc/self/ns/mnt')!=os.readlink('/proc/1/ns/mnt'),'isolation')
    out=[]
    for k,count in enumerate([2]*8+[6,7]):
        path='/tmp/order'+str(k)
        pending=[]
        for j in range(count):
            fd=os.open(path,os.O_CREAT|os.O_EXCL|os.O_RDWR,0o600)
            body=bytes([k,j])
            require(os.write(fd,body)==len(body),'write')
            st=os.fstat(fd)
            require(st.st_nlink==1 and os.stat(path).st_ino==st.st_ino,'birth')
            out.append([sha(path.encode()),j,st.st_ino,sha(body),os.getpid()])
            os.unlink(path)
            pending.append(fd)
        for fd in reversed(pending):
            require(os.fstat(fd).st_nlink==0,'unlink')
            os.close(fd)
    print(json.dumps(out))

def audit(births,a):
    require(a['exit']==0 and a['events']==[] and a['linked']==[0]*29,'flags')
    require(len(births)==len(a['samples'])==29,'count')
    require(len(set(b[2] for b in births))==29 and len(set(b[4] for b in births))==1,'identity')
    i=0;bad=0
    for k,count in enumerate([2]*8+[6,7]):
        rows=births[i:i+count]
        samples=a['samples'][i:i+count]
        for j,(h,g,ino,d,pid) in enumerate(rows):
            require(h==sha(('/tmp/order'+str(k)).encode()) and g==j and d==sha(bytes([k,j])),'birth')
            require(samples[count-j-1]==[h,ino,pid,8,2,d],'binding')
            bad+=int(samples[j][1]!=ino)
        i+=count
    require(bad==28,'counterexample')
    return bad

if __name__=='__main__':
    if sys.argv[1]=='produce':produce()
    else:
        b=json.loads(Path(sys.argv[1]).read_bytes())
        a=json.loads(Path(sys.argv[2]).read_bytes())
        bad=audit(b,a)
        from copy import deepcopy
        for k in range(6):
            x=deepcopy(a)
            x['samples'][0][k]=None
            try:audit(b,x)
            except ValueError as e:require(str(e)=='binding','reason')
            else:raise ValueError('accepted corruption')
        print(json.dumps(dict(bound=29,wrong_by_order=bad,rejected=6,live_order='HOLD')))
