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
        for exe in sys.argv[2:4]:
            sub=subprocess.run([exe,str(fd),str(deny)],pass_fds=(fd,),capture_output=True,check=True)
            if deny and exe==sys.argv[3]:
                lines=sub.stderr.decode().strip().splitlines()
                origin,=[v.split() for v in lines if v.startswith('R51Q_ORIGIN ')]
                need(list(map(int,origin[2:5]))==[os.fstat(fd).st_ino,mid(a),mid(b)])
                row,=[v.split() for v in lines if v.startswith('R51P_PATH ')]
                end,=[list(map(int,v.split()[1:])) for v in lines if v.startswith('R51U_END ')]
                need(end[0]==-119 and end[1:3]==[1,1] and end[4]==end[6]>0 and end[5]==os.stat('/proc/self/ns/mnt').st_ino)
                need(end[7:12]==[8,1,os.fstat(b).st_ino,mid(b),1] and end[-1]>=end[-2]>0)
                need(row[0]=='R51P_PATH' and row[1]=='1' and row[3:8]==['0','1','1','1','0'] and row[9:]==['0','1','8'])
            elif not deny:need(sub.stdout.endswith(b'pairs 32\n'))
need(len(sys.argv)==6)
inside=Path('/tmp/alias')
inside.mkdir()
mount('--bind','/tmp',str(inside))
with p.open('rb') as x,(inside/p.name).open('rb') as y:
    a,b=x.fileno(),y.fileno()
    need(os.path.samestat(os.fstat(a),os.fstat(b)) and mid(a)!=mid(b))
    for exe in sys.argv[4:]:
        proc=subprocess.run([exe,str(a),str(b)],pass_fds=(a,b),capture_output=True,check=True)
        if exe==sys.argv[5]:
            lines=proc.stderr.decode().splitlines()
            need(len(lines)==3 and lines[-1].split()[7:11]==['0',str(len(str(inside/p.name))),'1','1'])
            need(lines[1].split()[1:5]==['3',str(os.fstat(a).st_ino),str(mid(a)),str(mid(b))])

print(json.dumps(dict(warm_alias_old_rejected=True,warm_alias_new_rejected=True,same_inode=True,distinct_mount=True,accepted=2,rejected=2,live_origin='NO_DATA'),sort_keys=True))
