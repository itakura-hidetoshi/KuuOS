"""Live listing every time, with separate same-input checks outside the cycle."""
import os,tempfile,time,json,_kuu_r51n as native
from pathlib import Path
def need(x):
    if not x:raise ValueError('directory differential')
def old(p):
    with os.scandir(p) as stream:return sorted(x.name for x in stream if x.is_dir())
with tempfile.TemporaryDirectory() as td:
    p=Path(td)/'group';p.mkdir()
    name=os.fsencode(p)
    cap=native.open_dir(name)
    def new():return native.directories(cap,name)
    for i in range(64):(p/str(i)).touch()
    for i in range(128):
        item=p/('child%d'%i)
        item.mkdir();need(new()==old(p)==[item.name])
        item.rmdir();need(new()==old(p)==[])
    for k in ['z','.hidden','a','空']:(p/k).mkdir()
    (p/'link').symlink_to('a')
    need(new() is None and 'link' in old(p))
    (p/'link').unlink()
    need(new()==old(p))
    order='ABBABAAB';ns=[]
    for key in order:
        fn=new if key=='B' else lambda:old(p)
        t=time.thread_time_ns()
        for _ in range(512):fn()
        ns.append(time.thread_time_ns()-t)
    p.rename(p.parent/'old')
    try:new()
    except FileNotFoundError:pass
    else:raise ValueError('missing')
    p.mkdir()
    try:new()
    except ValueError:pass
    else:raise ValueError('replacement')
    del cap
    print(json.dumps(dict(equal=257,rejected=2,fallback=1,order=order,ns=ns,block=512)))
