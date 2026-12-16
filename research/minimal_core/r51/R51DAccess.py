"""Research only. Observe access notifications on a new private tmpfs.
Hash regular files in memory. No content is exported. No system-wide marks.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import ctypes,hashlib,json,os,select,stat,struct,subprocess,sys,time
from pathlib import Path

def check(ok,why):
    if not ok: raise ValueError(why)

def digest(raw):
    return hashlib.sha256(raw).hexdigest()

def start():
    # Require the private, empty tmpfs established by the harness.
    mounts=[x for x in Path('/proc/self/mountinfo').read_text().splitlines() if x.split()[4]=='/tmp']
    check(len(mounts)==1 and ' - tmpfs tmpfs ' in mounts[0] and not os.listdir('/tmp'),'private tmpfs')
    check(os.readlink('/proc/self/ns/mnt')!=os.readlink('/proc/1/ns/mnt'),'mount isolation')
    lib=ctypes.CDLL(None,use_errno=True)
    fd=lib.fanotify_init(0x103,os.O_RDONLY|os.O_CLOEXEC|os.O_LARGEFILE)
    if fd<0: raise OSError(ctypes.get_errno(),'fanotify_init')
    if lib.fanotify_mark(fd,0x101,ctypes.c_uint64(9),-100,b'/tmp')<0:
        raise OSError(ctypes.get_errno(),'private tmpfs mark')
    return fd

def observe(command):
    native=ctypes.CDLL(str(Path(__file__).with_name("R51Drain.so")))
    native.observe_until_exit.argtypes=[ctypes.c_int,ctypes.c_ulonglong,ctypes.c_int]
    fd=start()
    dev=os.stat('/tmp').st_dev
    def run(ret):
        if ret:raise RuntimeError('collector line '+str(-ret))
    import tempfile
    events=[];samples=[];linked=[];timing=None
    with tempfile.TemporaryFile(dir=Path(__file__).parent) as log:
        run(native.begin_log(log.fileno()))
        with subprocess.Popen(command,close_fds=True) as p:
            token=os.pidfd_open(p.pid)
            try:
                run(native.observe_until_exit(fd,dev,token))
            finally:
                os.close(token)
            p.wait()
        os.close(fd)
        run(native.finish_log())
        log.seek(0)
        for line in log:
            kind,key,*args=line.decode('ascii').split()
            if kind=='T':
                check(timing is None,'duplicate timing')
                timing=[int(key),int(args[0])]
            elif kind=='A':
                pid,ino,deleted,n=map(int,args)
                events.append([key,pid,ino,bool(deleted),n])
            else:
                check(kind=='S','sample')
                ino,pid,mask,size=map(int,args[:4])
                check(len(args)==6 and args[5] in ('0','1'),'flag')
                linked.append(int(args[5]))
                samples.append([key,ino,pid,mask,size,args[4]])
    check(timing is not None, "timing")
    return dict(linked=linked,emit_cpu_ns=timing[0],batches=timing[1],namespace=os.readlink('/proc/self/ns/mnt'),exit=p.returncode,
                events=sorted(events),samples=samples,collector_cpu_ns=time.process_time_ns())

def fixture():
    p=Path('/tmp/r50')
    p.write_bytes(b'X')
    f=os.open(p,os.O_RDONLY)
    no=Path('/tmp/open-only')
    no.write_bytes(b'Y')
    os.close(os.open(no,os.O_RDONLY))
    pid=os.fork()
    if pid==0:
        dup=os.dup(f)
        os.close(f)
        os._exit(0 if os.read(dup,1)==b'X' else 3)
    os.close(f)
    check(os.waitpid(pid,0)[1]==0,'child')
    # Ordered fixture. No accesses on reused paths, only close-write.
    q=Path('/tmp/reused')
    for j in range(29):
        q.write_bytes(bytes([j]))
        q.unlink()
    print(pid,flush=True)

if __name__=='__main__':
    if sys.argv[1]=='fixture':
        fixture()
    else:
        target=Path(sys.argv[1])
        result=observe(sys.argv[2:])
        encoded=json.dumps(result,sort_keys=True).encode()
        # Include setup, notification handling and serialization; file output excluded.
        encoded=encoded.replace(('"collector_cpu_ns": '+str(result['collector_cpu_ns'])).encode(),
                                ('"collector_cpu_ns": '+str(time.process_time_ns())).encode(),1)
        with target.open('xb') as out:out.write(encoded)
        sys.exit(result['exit'])
