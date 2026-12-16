"""Controlled aliases only. No inference about the creator of a live FD."""
from pathlib import Path
import os,sys,subprocess,json
def need(x):
    if not x:raise ValueError('mount fixture')
def mount(*a):
    subprocess.run(['/usr/bin/mount','-n',*a],check=True)
alias=Path(sys.argv[1])
need(alias.is_absolute() and not alias.is_relative_to('/tmp') and not alias.is_symlink() and not list(alias.iterdir()))
need(os.readlink('/proc/self/ns/mnt')!=os.readlink('/proc/1/ns/mnt'))
mount('-t','tmpfs','-o','size=8M,nodev,noexec,nosuid','tmpfs','/tmp')
mount('--bind','/tmp',str(alias))
def mid(fd):
    return int(next(s.split()[1] for s in Path('/proc/self/fdinfo/'+str(fd)).read_text().splitlines() if s.startswith('mnt_id:')))
p=Path('/tmp/fixture')
p.write_bytes(b'x')
with p.open('rb') as x,(alias/p.name).open('rb') as y:
    a,b=x.fileno(),y.fileno()
    need(os.path.samestat(os.fstat(a),os.fstat(b)) and mid(a)!=mid(b))
    for fd,deny in ((a,0),(b,1)):
        for exe in sys.argv[2:]:
            sub=subprocess.run([exe,str(fd),str(deny)],pass_fds=(fd,),capture_output=True,check=True)
            if deny and exe==sys.argv[-1]:
                row=sub.stderr.decode().strip().split()
                need(row[0]=='R51P_PATH' and row[1]=='1' and row[3:8]==['0','1','1','1','0'] and row[9:]==['0','1','8'])
            elif not deny:need(sub.stdout.endswith(b'pairs 32\n'))
need(len(sys.argv)==4)
print(json.dumps(dict(same_inode=True,distinct_mount=True,accepted=2,rejected=2,live_origin='NO_DATA'),sort_keys=True))
