"""Differential fixture only; no authority over live paths."""
import os,sys,subprocess,tempfile
def check(ok):
    if not ok:raise ValueError('collector regression')
def pair(fd,deny):
    results=[]
    for exe in sys.argv[1:]:
        p=subprocess.run([exe,str(fd),str(int(deny))],capture_output=True,pass_fds=(fd,),check=True)
        results.append(p.stdout)
    check(len(results)==2 and results[0]==results[1])
    if deny:
        fields=next(t.split() for t in p.stderr.decode().splitlines() if t.startswith('R51P_PATH '))
        check(fields[0]=='R51P_PATH' and len(fields)==12 and fields[6]=='1' and fields[9:11]==['0','1'])
        terminal,=[t for t in p.stderr.decode().splitlines() if t.startswith('R51U_END ')]
        code,n,count,pid,a,ns,b,mask,ok,ino,mid,links,final,ready,bits,t,u=map(int,terminal.split()[1:])
        check(code==-119 and n==count==1 and pid>0 and a==b>0 and ns>0 and mask==8)
        check(ok==1 and ino==os.fstat(fd).st_ino and mid==int(next(t.split()[4] for t in p.stderr.decode().splitlines() if t.startswith('R51Q_ORIGIN '))) and links==0 and final==bits==0 and ready==-1 and u>=t>0)
    else:check(results[0].endswith(b'pairs 32\n') and results[0].count(b'\nS ')==2)
for size in (0,1,4095,8192,65537,1048576):
    with tempfile.NamedTemporaryFile(dir='/tmp',delete=False) as f:
        f.write(b'Q'*size);f.flush()
        try:pair(f.fileno(),False)
        finally:os.unlink(f.name)
        pair(f.fileno(),False)
fd=os.memfd_create('fixture')
try:pair(fd,True)
finally:os.close(fd)
print('paired=12 rejected=1 accesses=384')
