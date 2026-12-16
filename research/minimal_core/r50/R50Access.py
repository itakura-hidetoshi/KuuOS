"""Research only. Observe access notifications on a new private tmpfs.
No file data is read by the collector. No system-wide marks.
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
    if lib.fanotify_mark(fd,0x101,ctypes.c_uint64(1),-100,b'/tmp')<0:
        raise OSError(ctypes.get_errno(),'private tmpfs mark')
    return fd

def observe(command):
    cpu=time.process_time_ns()
    fd=start()
    dev=os.stat('/tmp').st_dev
    events={}
    def drain():
        while True:
            try: b=os.read(fd,65536)
            except BlockingIOError: return
            check(b,'queue closed')
            i=0
            while i<len(b):
                n,ver,_,header,mask,f,pid=struct.unpack_from('=IBBHQii',b,i)
                check(n>=header>=24 and i+n<=len(b) and ver==3,'format')
                i+=n
                check(not mask & 0x4000 and f>=0,'queue loss')
                try:
                    check(mask==1 and pid>0,'event')
                    st=os.fstat(f)
                    check(st.st_dev==dev and stat.S_ISREG(st.st_mode),'file scope')
                    name=os.readlink('/proc/self/fd/'+str(f))
                    check(name.startswith('/tmp/'),'outside scope')
                    deleted=name.endswith(' (deleted)')
                    if deleted:name=name[:-10]
                    key=(digest(os.fsencode(name)),pid,st.st_ino,deleted)
                    events[key]=events.get(key,0)+1
                finally:os.close(f)
    with subprocess.Popen(command,close_fds=True) as p:
        while p.poll() is None:
            if select.select([fd],[],[],0.075)[0]:drain()
        drain()
    os.close(fd)
    return dict(collector_cpu_ns=time.process_time_ns()-cpu,namespace=os.readlink('/proc/self/ns/mnt'),
                exit=p.returncode,events=[[*k,v] for k,v in sorted(events.items())])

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
    print(pid,flush=True)

if __name__=='__main__':
    if sys.argv[1]=='fixture':
        fixture()
    else:
        target=Path(sys.argv[1])
        result=observe(sys.argv[2:])
        with target.open('x') as out:json.dump(result,out,sort_keys=True)
        sys.exit(result['exit'])
