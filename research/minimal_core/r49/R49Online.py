"""Controlled Linux replay with online selection before each read.
A fixture, not an observer running inside Native. Copyright Hidetoshi Itakura.
"""
from pathlib import Path
import hashlib, json, os, runpy, tempfile, time, zipfile, statistics, random
src=Path(__file__).with_name('R49Audit.py')
if hashlib.sha256(src.read_bytes()).hexdigest()!='f7037198e56656ee08b612e19998ef2717959f19923e1af9d6717ac9f1d55042':raise ValueError('source')
m=runpy.run_path(str(src))
check=m['check']
def trial(order,paths,miss,policy):
    # The same work runs regardless of the policy. No raw payload crosses the pipe.
    rd,wr=os.pipe()
    pid=os.fork()
    if pid==0:
        try:
            os.close(rd)
            seen=set()
            start=time.process_time_ns()
            for i,s in enumerate(order):
                take=policy=='full' or s not in seen
                fd=os.open(paths[s],os.O_RDONLY)
                if i in miss:os.lseek(fd,0,os.SEEK_END)
                value=os.read(fd,1)
                os.close(fd)
                if take:
                    check(os.write(wr,bytes((i,len(value))))==2,'write')
                    if value:seen.add(s)
            dt=time.process_time_ns()-start
            os.write(wr,dt.to_bytes(8,'big'))
            os._exit(0)
        except BaseException:os._exit(1)
    os.close(wr)
    with os.fdopen(rd,'rb') as f:data=f.read()
    check(os.waitpid(pid,0)[1]==0 and len(data)>=8 and len(data)%2==0,'child')
    obs={i:bool(b) for i,b in zip(data[:-8:2],data[1:-8:2],strict=True)}
    check(len(obs)*2+8==len(data),'duplicate')
    return obs,int.from_bytes(data[-8:],'big')

def test(order):
    with tempfile.TemporaryDirectory() as tmp:
        paths={s:Path(tmp)/str(s[0]) for s in order}
        for p in paths.values():p.write_bytes(b'X')
        repeated=next(s for s in order if order.count(s)>1)
        last=next(i for i in reversed(range(55)) if order[i]==repeated)
        scenarios={'positive':set(),'first_miss':{order.index(repeated)},'hidden_miss':{last},
                   'empty_generation':{i for i,s in enumerate(order) if s==repeated},'all_eof':set(range(55))}
        report={}
        for name,miss in scenarios.items():
            a,_=trial(order,paths,miss,'full')
            b,_=trial(order,paths,miss,'select')
            check(a=={i:i not in miss for i in range(55)},'oracle')
            check(b==m['stream'](order,a,'slots'),'online')
            goal=m['decide'](order,b,'slots')
            check(goal==m['decide'](order,a,'slots'),'wrong target')
            universal=m['decide'](order,b,'all')
            if name=='hidden_miss':
                check(universal=='HOLD' and m['decide'](order,a,'all')=='REFUTED','overclaim')
            report[name]=dict(sent=len(b),slots=goal,all_selected=universal,all_reference=m['decide'](order,a,'all'))
        for _ in range(2):
            for policy in ['full','select']:trial(order,paths,set(),policy)
        pairs=[]
        for j in range(20):
            one={}
            for policy in (['full','select'] if j%2==0 else ['select','full']):
                obs,ns=trial(order,paths,set(),policy)
                check(len(obs)==(55 if policy=='full' else 13) and ns>0,'sample')
                one[policy]=ns
            pairs.append(one)
        return report,pairs

def main():
    rows=[];timings=[]
    for ident,pin in m['PINS'].items():
        p=Path(ident+'.zip')
        check(m['sha'](p.read_bytes())==pin,'zip')
        with zipfile.ZipFile(p) as z:
            check(z.testzip() is None,'crc')
            for x in json.loads(z.read('resident.json'))['cycles']:
                r,t=test(m['schedule'](z,x))
                rows.append(dict(artifact=ident,mode=x['mode'],result=r))
                timings.extend(t)
    check(len(rows)==4 and len(timings)==80,'coverage')
    Path('outcomes.json').write_text(json.dumps(rows,sort_keys=True))
    Path('timings.json').write_text(json.dumps(dict(unit='child process CPU ns from before open loop through final close and event dispatch; excludes fork, parent, setup, timer write',pairs=timings,full=statistics.median(t['full'] for t in timings),select=statistics.median(t['select'] for t in timings),paired_delta=statistics.median(t['select']-t['full'] for t in timings)),sort_keys=True))
if __name__=='__main__':main()
