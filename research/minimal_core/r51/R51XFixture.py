"""Private isolated test only. No raw path samples are exported."""
from pathlib import Path
import sys,subprocess,json,os,time
def need(ok):
    if not ok:raise ValueError('fixture')
here=Path(__file__).resolve().parent
if sys.argv[1]=='inner':
    d=Path(sys.argv[4])
    mode=sys.argv[5]
    if mode!='missing':
        src=(here/'R51XDriver.py').read_text().split('import hashlib,importlib.util')[0]
        exec(compile(src,'registration','exec'),dict(__name__='__main__'))
        if mode=='changed':
            p=d/('r51r-'+mode+'.pin')
            row=p.read_text().split()
            row[4]=str(int(row[4])+1)
            p.write_text(' '.join(row)+'\n')
    p=Path('/tmp/sample')
    p.write_bytes(b'x')
    time.sleep(.25)
    if mode=='alias':
        Path('/tmp/alias').mkdir()
        subprocess.run(['/usr/bin/mount','-n','--bind','/tmp','/tmp/alias'],check=True)
        Path('/tmp/alias/sample').read_bytes()
    else:p.read_bytes()
    time.sleep(.15)
elif sys.argv[1]=='outer':
    mode=sys.argv[5]
    Path('/tmp/outside').write_bytes(b'o')
    subprocess.run(['/usr/bin/unshare','--mount','--propagation','private','--',sys.executable,'-I','-B',__file__,'inner',*sys.argv[2:]],check=True)
else:
    need(os.stat('/proc/self/ns/mnt').st_ino!=os.stat('/proc/1/ns/mnt').st_ino)
    d=Path(sys.argv[1])
    mode=sys.argv[2]
    subprocess.run(['/usr/bin/mount','-n','-t','tmpfs','-o','size=8M,nosuid,nodev,noexec','tmpfs','/tmp'],check=True)
    out=d/(mode+'.json')
    cmd=[sys.executable,'-I','-B','-S',here/'R51RAccess.py',out,sys.executable,'-I','-B',__file__,'outer','-','-',d,mode]
    p=subprocess.run(cmd,capture_output=True,timeout=12)
    lines=p.stderr.decode().splitlines()
    def rows(tag):return [list(map(int,s.split()[1:])) for s in lines if s.startswith(tag+' ')]
    routes,=rows('R51R_ROUTES')
    meter,=rows('R51P_COST')
    need(routes[2]==1 and meter[3]==routes[2]+routes[5]+int(mode!='ok'))
    if mode=='ok':
        need(p.returncode==meter[0]==0 and routes[5]==2 and routes[3]!=routes[0] and routes[4]!=routes[1])
        a=json.loads(out.read_bytes())
        need(a['exit']==0 and len(a['objects'])==len(a['journal'])==2 and len(a['events'])==1)
    else:
        need(p.returncode!=0 and meter[0]<0 and not out.exists())
        need(len(rows('R51R_DENY'))==int(mode!='alias') and len(rows('R51P_PATH'))==1)
        need(routes[5]==int(mode=='alias'))
    ends=rows('R51U_END')
    need(len(ends)==int(mode!='ok'))
    if ends:
        code,n,count,pid,a,ns,b,mask,ok,ino,mid,links,final,ready,bits,t,u=ends[0]
        need(code==meter[0]==-119 and count==n==meter[3] and ok==1 and ino>0 and mid!=routes[0] and t>0 and u>=t)
        need(pid>0 and mask in (1,8,9) and final in (0,1) and ready in (0,1))
    print(json.dumps(dict(mode=mode,ends=ends,routes=routes,status=meter[0],denials=rows('R51R_DENY'))))
