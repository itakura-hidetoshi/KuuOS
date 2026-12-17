"""Check successful descriptor records against the role projection of the same trace.
Entry times and FD numbers alone do not prove open-file-description identity.
"""
import json, zipfile, sys, re, hashlib
from collections import Counter

def need(ok):
    if not ok:
        raise ValueError('descriptor projection')

def audit(events, processes):
    ids={int(k) for k in processes}
    births=sorted((t,int(pid),op,kid) for pid,v in processes.items() for t,kid,op in v['birth'])
    need(len(births)==len(ids)-1==len({b[3] for b in births}))
    observed=[]
    pipes=[]
    redirects=[]
    counts=Counter()
    last={}
    for stamp,pid,op,ret,fds,shared,clo in events:
        need(re.fullmatch('[0-9]+[.][0-9]{6}',stamp) and type(pid) is int and pid in ids)
        t=int(stamp.replace('.',''))
        need(last.get(pid,0)<=t and type(ret) is int and ret>=0 and shared is False and type(clo) is bool)
        last[pid]=t
        need(all(type(fd) is int and fd>=0 for fd in fds))
        counts[op]+=1
        if op in ('fork','vfork','clone','clone3'):
            need(not fds and not clo and pid!=ret and ret in ids)
            observed.append((t,pid,op,ret))
        elif op=='pipe2':
            need(ret==0 and len(fds)==2 and fds[0]!=fds[1] and clo)
            pipes.append((t,pid,*fds))
        elif op in ('dup','fcntl'):
            need(len(fds)==2 and fds[1]==ret and fds[0]!=ret and clo==(op=='fcntl'))
        elif op=='dup2':
            need(len(fds)==3 and fds[1:]==[ret,ret] and fds[0]!=ret and not clo)
            redirects.append((t,pid,fds[0],ret))
        else:
            raise ValueError('new operation')
    need(sorted(observed)==births and counts['fcntl']>0 and counts['dup']>0 and redirects)
    candidates=[]
    for t,pid,src,dst in redirects:
        [(born,parent,kind,kid)]=[b for b in births if b[3]==pid]
        need(born<=t and dst==1)
        matches=[p for p in pipes if p[1]==parent and p[0]<=born and p[3]==src]
        need(matches)
        candidates.append(dict(pid=pid,parent=parent,kind=kind,source=src,target=dst,
                               matching_prior_pipes=len(matches),latest_us=matches[-1][0],birth_us=born,dup_us=t))
    return dict(counts=dict(counts),birth_matches=len(births),stdout_candidates=candidates,
                shared_table_observed=False,close_history='NO_DATA',open_file_description_identity='HOLD')

def inspect(f):
    out={}
    with zipfile.ZipFile(f) as z:
        for c in json.loads(z.read('resident.json'))['cycles']:
            mode=c['mode']
            if 'r50' not in c:
                out[mode]='NO_DATA'
                continue
            d=c['r50']['descriptors']
            raw=z.read('r51i-roles-'+mode+'.json')
            roles=json.loads(raw)['processes']
            r=audit(d,roles)
            r['role_sha256']=hashlib.sha256(raw).hexdigest()
            need(r['role_sha256']==c['role_digest'])
            r['events_sha256']=hashlib.sha256(json.dumps(d,separators=(',',':')).encode()).hexdigest()
            i=next(i for i,e in enumerate(d) if e[2]=='dup2')
            j=next(i for i,e in enumerate(d) if e[2]=='fcntl')
            k=next(i for i,e in enumerate(d) if e[2]=='vfork')
            tests=[(i,4,[d[i][4][0],1,2]),(j,6,False),(k,5,True),(k,3,d[k][1]),(j,4,[-1,d[j][3]])]
            for row,col,val in tests:
                copy=d.copy()
                copy[row]=d[row].copy()
                copy[row][col]=val
                try:audit(copy,roles)
                except ValueError:continue
                raise ValueError('mutation accepted')
            r['rejections']=len(tests)
            out[mode]=r
    return out
if __name__=='__main__':
    print(json.dumps({p:inspect(p) for p in sys.argv[1:]},sort_keys=True))
