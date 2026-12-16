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
    # FAN_REPORT_DFID_NAME_TARGET, FAN_REPORT_TID, NONBLOCK, CLOEXEC.
    birth=lib.fanotify_init(0x1f03,os.O_RDONLY|os.O_CLOEXEC)
    if birth<0:raise OSError(ctypes.get_errno(),'target group')
    if lib.fanotify_mark(birth,0x101,ctypes.c_uint64(0x100),-100,b'/tmp')<0:
        raise OSError(ctypes.get_errno(),'private birth mark')
    return fd,birth

def changes(fd):
    # Bounded witness journal for this fixed workload. Reject overflow,
    # merged flags, ambiguous targets or incomplete records.
    events=[];fsids=set()
    while True:
        try:raw=os.read(fd,65536)
        except BlockingIOError:break
        check(raw,'eof')
        pos=0
        while pos<len(raw):
            n,v,_,m,mask,neg,pid=struct.unpack_from('=IBBHQii',raw,pos)
            end=pos+n
            check(v==3 and m==24 and m<n and end<=len(raw) and neg==-1 and pid>0 and mask==256,('metadata',n,v,m,mask,neg,pid))
            pos+=m;records={}
            while pos<end:
                kind,_,length=struct.unpack_from('=BBH',raw,pos)
                check(kind in (1,2) and kind not in records and 20<length<=end-pos,'record')
                fsids.add(raw[pos+4:pos+12])
                size=struct.unpack_from('=I',raw,pos+12)[0]
                check(0<size<=128 and 20+size<=length,'handle')
                token=digest(raw[pos+12:pos+20+size])
                if kind==2:
                    name,sep,pad=raw[pos+20+size:pos+length].partition(b'\0')
                    check(name and sep and not any(pad),'name')
                    records[2]=[token,digest(name)]
                else:records[1]=token
                pos+=length
            check(pos==end and set(records)=={1,2} and len(fsids)==1,'target')
            events.append([mask,pid,records[1],*records[2]])
            check(len(events)<=4096,'capacity')
    return events

def observe(command):
    native=ctypes.CDLL(str(Path(__file__).with_name("R51Drain.so")))
    native.observe_until_exit.argtypes=[ctypes.c_int,ctypes.c_ulonglong,ctypes.c_int]
    j=command.index('outer')
    target=Path(command[j+3])/('r51r-'+command[j+4]+'.pin')
    native.configure.argtypes=[ctypes.c_char_p]
    check(not target.exists() and native.configure(os.fsencode(target))==0,'new pin')
    fd,birth=start()
    native.report_cost.argtypes=[ctypes.c_int]
    native.report_cost.restype=None
    seen=set()
    objects={};counts=None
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
                status=native.observe_until_exit(fd,dev,token)
                if status:native.report_cost(status)
                run(status)
            finally:
                os.close(token)
            p.wait()
        os.close(fd)
        status=native.finish_log()
        native.report_cost(status)
        run(status)
        start_ns=time.process_time_ns()
        journal=changes(birth)
        os.close(birth)
        journal_ns=time.process_time_ns()-start_ns
        log.seek(0)
        for line in log:
            kind,key,*args=line.decode('ascii').split()
            if kind=='I':
                check(key not in objects and len(args)==1 and args[0] not in seen,'identity')
                seen.add(args[0]);objects[key]=args[0]
            elif kind=='P':
                check(counts is None,'counts')
                counts=list(map(int,[key,*args]))
            elif kind=='T':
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
    return dict(objects=objects,journal=journal,journal_ns=journal_ns,counts=counts,linked=linked,emit_cpu_ns=timing[0],batches=timing[1],namespace=os.readlink('/proc/self/ns/mnt'),exit=p.returncode,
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
