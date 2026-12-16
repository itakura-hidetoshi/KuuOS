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
