"""Join each child's terminal status to a consuming wait in its creator.
Wait timestamps are syscall entries and are not exit or return times.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import sys,os,json,zipfile,hashlib,re
from copy import deepcopy
ROOT='b999f5ac604b0d6789c19e047d57604cbcb88818'
HEAD='679b38f910ff76eea0588b8d84ca5e8cf89929a3'
def need(c,msg):
    if not c:raise ValueError(msg)
def sha(b):
    return hashlib.sha256(b).hexdigest()
def digest(s):
    return isinstance(s,str) and re.fullmatch('[a-f0-9]{64}',s)
def link(seq,parent,kind,wait,ticks):
    q=seq[str(parent)]
    need(len(q['receipt'])==1 and q['receipt'][0][1]==kind and digest(q['receipt'][0][2]),'receipt')
    mark=q['receipt'][0][0]
    need(len(q['birth'])==2 and len({x[1] for x in q['birth']})==2,'direct births')
    need(len(wait)==1 and len(wait[0])==4,'wait count')
    pid,status,user,system=wait[0]
    need(min(user,system)>=0 and os.waitstatus_to_exitcode(status)==(-9 if kind=='old' else 0),'wait status')
    consumed=[w for w in q['waits'] if w[4]=='consumed']
    need(len(consumed)==2 and all(w[4] in ('consumed','empty') for w in q['waits']),'consumption')
    out={}
    for t,i,op in q['birth']:
        need(op in ('clone','clone3','vfork','fork') and str(i) in seq,'child')
        r=seq[str(i)]
        need(len(r['exec'])==1 and digest(r['exec'][0][2]),'exec')
        launch,role,_=r['exec'][0]
        need(role in ('spawn_main','resource_tracker') and role not in out,'role')
        need(len(r['terminal'])==1 and digest(r['terminal'][0][2]),'exit')
        stop,code,_=r['terminal'][0]
        need(t<=launch<stop and launch<mark,'times')
        if role=='spawn_main':
            need(i==pid and stop<mark and code==os.waitstatus_to_exitcode(status),'reaped')
        else:
            need(i!=pid and stop>mark and code==0,'late exit')
        hits=[w for w in consumed if w[2]==i]
        need(len(hits)==1,'wait child')
        entry,call,_,status_code,_,signature=hits[0]
        need(call in ('wait4','waitid') and digest(signature) and status_code==code,'wait result')
        need(entry>=t and (entry<mark if role=='spawn_main' else entry>mark),'wait window')
        samples=[s for s in ticks['rows'] if s[0]==i]
        need(len(samples)==1 and samples[0][2]==parent and samples[0][1]>0,'identity')
        _,start,_,u0,s0,u,s,n=samples[0]
        need(n>0 and 0<=u0<=u and 0<=s0<=s and ticks['hz']>0,'account')
        out[role]=dict(pid=i,wait_call=call,wait_entry_relative_us=entry-mark,start_ticks=start,exit=code,relative_to_receipt_us=stop-mark,
            sample_count=n,hz=ticks['hz'],last_own_ticks=u+s,
            waited_us=(user+system if i==pid else None))
    need(set(out)=={'spawn_main','resource_tracker'},'pair')
    return out
def negatives(seq,p,kind,w,ticks,roles):
    a=str(roles['spawn_main']['pid']);t=str(roles['resource_tracker']['pid'])
    cases=[('receipt',lambda x,y,z:x[str(p)].update(receipt=[])),
        ('direct births',lambda x,y,z:x[str(p)]['birth'].pop()),
        ('wait count',lambda x,y,z:y.clear()),
        ('wait status',lambda x,y,z:y[0].__setitem__(1,7<<8)),
        ('exec',lambda x,y,z:x[t].update(exec=[])),
        ('role',lambda x,y,z:x[a]['exec'][0].__setitem__(1,'other')),
        ('exit',lambda x,y,z:x[t].update(terminal=[])),
        ('times',lambda x,y,z:x[t]['terminal'][0].__setitem__(0,0)),
        ('reaped',lambda x,y,z:x[a]['terminal'][0].__setitem__(1,7)),
        ('late exit',lambda x,y,z:x[t]['terminal'][0].__setitem__(1,-9)),
        ('identity',lambda x,y,z:next(s for s in z['rows'] if s[0]==int(t)).__setitem__(2,-1)),
        ('account',lambda x,y,z:z.update(hz=0))]
    idx=next(i for i,w0 in enumerate(seq[str(p)]['waits']) if w0[2]==int(t))
    cases.extend([
        ('consumption',lambda x,y,z:x[str(p)]['waits'].pop(idx)),
        ('consumption',lambda x,y,z:x[str(p)]['waits'][idx].__setitem__(4,'unconsumed')),
        ('wait child',lambda x,y,z:x[str(p)]['waits'][idx].__setitem__(2,0)),
        ('wait result',lambda x,y,z:x[str(p)]['waits'][idx].__setitem__(3,7)),
        ('wait result',lambda x,y,z:x[str(p)]['waits'][idx].__setitem__(5,'bad')),
        ('wait window',lambda x,y,z:x[str(p)]['waits'][idx].__setitem__(0,0))])
    for reason,edit in cases:
        x,y,z=deepcopy((seq,w,ticks));edit(x,y,z)
        try:link(x,p,kind,y,z)
        except ValueError as e:need(str(e)==reason,'mutation '+str(e))
        else:raise ValueError('accepted '+reason)
    return len(cases)
def audit(f):
    results=[]
    with zipfile.ZipFile(f) as z:
        need(len(set(z.namelist()))==len(z.namelist()) and z.testzip() is None,'archive')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']=={'17052323485.zip': '679b38f910ff76eea0588b8d84ca5e8cf89929a3', '17053800227.zip': '679b38f910ff76eea0588b8d84ca5e8cf89929a3'}[f] and r['main']==ROOT and not r['production'],'root')
        for row in r['cycles']:
            m=row['mode'];raw=z.read('r51i-roles-'+m+'.json')
            need(sha(raw)==row['role_digest'],'binding')
            d=json.loads(raw);seq=d['processes']
            need(d['mode']==m and set(seq)==set(row['trace']['by_process']),'tasks')
            children=[(int(p),i,t,op) for p,q in seq.items() for t,i,op in q['birth']]
            need(len({x[1] for x in children})==len(children),'duplicate child')
            if 'r50' in row:
                expected=[(p,i,int(stamp.replace('.','')),op) for stamp,p,op,i,*_ in row['r50']['descriptors'] if op in ('clone','clone3','fork','vfork')]
                need(sorted(children)==sorted(expected),'descriptor edges')
            for kind,src in [('old','r36-origin-'),('fresh','r37-fresh-')]:
                k='reuse-'+kind+'-'+m
                if k+'.json' not in z.namelist() or src+m+'.json' not in z.namelist():
                    results.append(dict(mode=m,kind=kind,coverage='NO_DATA'));continue
                x=read(k);snap=read(src+m)
                need(x['boot']==r['boot']==snap['boot'] and snap['mode']==m and x['driver']=='6750fe9f4d88793968a736c8fe67874ac6897e79','receipt binding')
                args=seq,x['pid'],kind,x['wait4'],snap['cpu_ticks']
                roles=link(*args)
                need(abs(x['waited_children_us']-roles['spawn_main']['waited_us'])<=4,'sum')
                results.append(dict(mode=m,kind=kind,roles=roles,parent=x['pid'],rejected=negatives(*args,roles),descriptor_crosscheck='r50' in row))
    return dict(stopped=r['stopped'],windows=results,full_closure='HOLD')
if __name__=='__main__':
    print(json.dumps({f:audit(f) for f in sys.argv[1:]},sort_keys=True))
