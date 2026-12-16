"""Post-process existing isolated worker traces. Include successful wait4 and waitid calls.
Export only structural roles, lifecycle records and digests.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from pathlib import Path
import hashlib,json,re,sys,signal
def need(x,key):
    if not x:raise ValueError(key)
def digest(line):
    return hashlib.sha256(line.encode()).hexdigest()
def classify(line):
    # Accept only a complete Python -c bootstrap in the argument vector.
    match=re.fullmatch(r'execve\("([^"]+)", (\[.*\]), .*\)\s+= 0',line)
    if not match:return 'other'
    exe,args=match.groups()
    if not re.fullmatch(r'python(?:3(?:\.\d+)?)?',Path(exe).name):return 'other'
    try:a=json.loads(args)
    except ValueError:return 'other'
    if not a or a[0]!=exe or '-c' not in a:return 'other'
    j=a.index('-c')
    if not all(x in ('-I','-B','-O','-S','-s','-E','-OO') for x in a[1:j]):return 'other'
    tail=a[j+1:]
    if len(tail)==1 and re.fullmatch(r'from multiprocessing\.resource_tracker import main;main\(\d+\)',tail[0]):return 'resource_tracker'
    if len(tail)==2 and tail[1]=='--multiprocessing-fork' and re.fullmatch(r'from multiprocessing\.spawn import spawn_main; spawn_main\(tracker_fd=\d+, pipe_handle=\d+\)',tail[0]):return 'spawn_main'
    return 'other'
def parse_wait(line):
    op=line.split('(',1)[0]
    unknown=[op,None,None,'unknown']
    end=re.search(r'\s+= (\d+)$',line)
    if not end:return unknown
    pid=int(end[1])
    if op=='wait4':
        if not pid:return [op,0,None,'empty']
        status=re.search(r'WIFEXITED\(s\) && WEXITSTATUS\(s\) == (\d+)',line)
        killed=re.search(r'WIFSIGNALED\(s\) && WTERMSIG\(s\) == (SIG[A-Z0-9]+)',line)
    else:
        if pid or 'WNOWAIT' in line:return [op,None,None,'unconsumed']
        child=re.search(r'\bsi_pid=(\d+)',line)
        if not child:return unknown
        pid=int(child[1])
        if not pid:return [op,0,None,'empty']
        status=re.search(r'si_code=CLD_EXITED, .*si_status=(\d+)',line)
        killed=re.search(r'si_code=CLD_(?:KILLED|DUMPED), .*si_status=(SIG[A-Z0-9]+)',line)
    if status:code=int(status[1])
    elif killed and hasattr(signal,killed[1]):code=-int(getattr(signal,killed[1]))
    else:return unknown
    return [op,pid,code,'consumed']
def extract(lines,mode):
    row=dict(waits=[],birth=[],exec=[],terminal=[],receipt=[])
    for raw in lines:
        stamp,sep,line=raw.strip().partition(' ')
        if not sep:continue
        line=line.lstrip()
        if not re.fullmatch(r'\d+\.\d{6}',stamp):continue
        t=int(stamp.replace('.',''))
        if line.startswith(('wait4(','waitid(')):
            row['waits'].append([t,*parse_wait(line),digest(line)])
        elif line.startswith(('execve(','execveat(')):
            row['exec'].append([t,classify(line),digest(line)])
        elif line.startswith(('clone(','clone3(','fork(','vfork(')):
            m=re.search(r' = (\d+)$',line)
            need(m,'birth')
            row['birth'].append([t,int(m[1]),line.split('(',1)[0]])
        elif line.startswith('+++'):
            normal=re.fullmatch(r'\+\+\+ exited with (\d+) \+\+\+',line)
            killed=re.fullmatch(r'\+\+\+ killed by (SIG[A-Z0-9]+)(?: \(core dumped\))? \+\+\+',line)
            if normal:code=int(normal[1])
            elif killed:code=-int(getattr(signal,killed[1]))
            else:code=None
            row['terminal'].append([t,code,digest(line)])
        elif line.startswith(('open(','openat(','openat2(')) and 'O_CREAT' in line and 'O_EXCL' in line and 'reuse-' in line:
            for kind in ('old','fresh'):
                suffix='/reuse-'+kind+'-'+mode+'.json'
                if suffix+'"' in line and line.endswith(suffix+'>'):
                    row['receipt'].append([t,kind,digest(line)])
    return row
if __name__=='__main__':
    path,mode,output=sys.argv[1:]
    need(mode in ('normal','optimized'),'mode')
    rows={}
    for f in sorted(Path(path).glob('open.*')):
        p=f.name.split('.')[-1]
        need(p.isdigit() and p not in rows,'pid')
        with f.open(errors='replace') as stream:rows[p]=extract(stream,mode)
    need(rows,'empty')
    with open(output,'x') as w:json.dump(dict(mode=mode,processes=rows),w,sort_keys=True)
