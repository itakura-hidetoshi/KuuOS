"""Conditional CPU attribution on verified R51J archives. Hidetoshi Itakura.
wait4 includes reaped descendants. Proc tick counters are direct-process
observations only. Neither is additive to the cgroup charge.
"""
import sys,json,zipfile,os
from copy import deepcopy
HEAD='679b38f910ff76eea0588b8d84ca5e8cf89929a3'
ROOT='b999f5ac604b0d6789c19e047d57604cbcb88818'
def need(ok,key):
    if not ok:raise ValueError(key)
def validate(x,ticks,edges,pids):
    w=x['pid'];total=x['waited_children_us']
    need(type(total)==int and total>=0 and str(w) in pids,'worker')
    rows=ticks['rows'];hz=ticks['hz']
    need(type(hz)==int and hz>0,'rate')
    samples={}
    for p,b,pp,u0,s0,u,s,n in rows:
        need(all(type(a)==int for a in (p,b,pp,u0,s0,u,s,n)) and p>0 and b>0 and n>0 and 0<=u0<=u and 0<=s0<=s,'tick range')
        need(p not in samples,'pid reuse')
        if edges is not None:
            need(str(p) in pids and edges.get(p)==pp,'proc edge')
        samples[p]=(b,pp,u,s,n)
    waits={};accounted=0
    for pid,status,user,system in x['wait4']:
        need(all(type(a)==int for a in (pid,status,user,system)) and pid>0 and pid!=w and user>=0 and system>=0 and 0<=status<=65535,'wait domain')
        need(os.WIFEXITED(status) or os.WIFSIGNALED(status),'terminal')
        need(pid not in waits and str(pid) in pids,'wait identity')
        if edges is not None:need(edges.get(pid)==w,'wait edge')
        if pid in samples:need(samples[pid][1]==w,'tick parent')
        waits[pid]=dict(exit=os.waitstatus_to_exitcode(status),user_us=user,system_us=system)
        accounted+=user+system
    residual=total-accounted
    # Integer microsecond truncation in kernel and separately returned totals.
    tolerance=2*(len(waits)+1)
    need(residual>=-tolerance,'overcount')
    per_pid={}
    if w in samples:
        descendants={w}
        for _ in range(len(samples)):
            descendants.update(p for p,r in samples.items() if r[1] in descendants)
        for p in sorted(descendants):
            b,pp,u,s,n=samples[p]
            per_pid[p]=dict(start=b,parent=pp,user_ticks=u,system_ticks=s,reads=n)
    return dict(worker=w,waits=waits,waited_us=total,unassigned_us=residual,within_rounding=abs(residual)<=tolerance,
        hz=hz,sampled=per_pid,edge_checked=edges is not None,other_direct_children=None if edges is None else sorted(p for p,v in edges.items() if v==w and p not in waits))
def checks(x,ticks,edges,pids):
    trials=[('worker',lambda a,t:a.update(waited_children_us=-1)),('rate',lambda a,t:t.update(hz=0))]
    if ticks['rows']:
        trials.extend([('tick range',lambda a,t:t['rows'][0].__setitem__(5,-1)),('pid reuse',lambda a,t:t['rows'].append(t['rows'][0]))])
    if x['wait4']:
        trials.extend([('wait domain',lambda a,t:a['wait4'][0].__setitem__(2,-1)),('terminal',lambda a,t:a['wait4'][0].__setitem__(1,0x137f)),('wait identity',lambda a,t:a['wait4'].append(a['wait4'][0])),('overcount',lambda a,t:a['wait4'][0].__setitem__(3,10**12))])
    for why,edit in trials:
        a,t=deepcopy(x),deepcopy(ticks);edit(a,t)
        try:validate(a,t,edges,pids)
        except ValueError as e:need(str(e)==why,'unexpected '+str(e))
        else:raise ValueError('mutation')
    return len(trials)
def audit(f):
    with zipfile.ZipFile(f) as z:
        need(len(set(z.namelist()))==len(z.namelist()) and z.testzip() is None,'archive')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']=={'17052323485.zip': '679b38f910ff76eea0588b8d84ca5e8cf89929a3', '17053800227.zip': '679b38f910ff76eea0588b8d84ca5e8cf89929a3'}[f] and r['main']==ROOT and not r['production'],'root')
        result=[]
        for row in r['cycles']:
            m=row['mode'];c=read('r65-cycle-'+m)
            need(c['boot']==r['boot'] and c['mode']==m,'boot')
            edges=None
            if 'r50' in row:
                edges={}
                for _,p,op,ret,*_ in row['r50']['descriptors']:
                    if op in ('clone','clone3','vfork','fork'):
                        need(ret not in edges,'multiple parents')
                        edges[ret]=p
            for kind,src in [('old','r36-origin-'),('fresh','r37-fresh-')]:
                key='reuse-'+kind+'-'+m
                if key+'.json' not in z.namelist():continue
                x=read(key)
                need(x['boot']==r['boot'] and x['r51f']['pid']==x['pid'] and x['driver']=='6750fe9f4d88793968a736c8fe67874ac6897e79','driver')
                if src+m+'.json' not in z.namelist():
                    result.append(dict(mode=m,kind=kind,attribution='NO_DATA'));continue
                snap=read(src+m)
                need(snap['mode']==m and snap['boot']==r['boot'] and snap['pid']==c['inner_pid'],'snapshot')
                if edges is not None:need(snap==row['origin' if kind=='old' else 'fresh'],'live snapshot')
                args=(x,snap['cpu_ticks'],edges,row['trace']['by_process'])
                record=validate(*args)
                result.append(dict(record,mode=m,kind=kind,rejected=checks(*args)))
        return dict(stopped=r['stopped'],observed=result,closure='HOLD')
if __name__=='__main__':
    print(json.dumps({f:audit(f) for f in sys.argv[1:]},sort_keys=True))
