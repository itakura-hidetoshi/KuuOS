"""Replay ordered projections. No assumption that CLOCK_BOOTTIME equals CLOCK_MONOTONIC."""
import sys, json, zipfile, hashlib, collections
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51ADDescriptors import audit

def need(ok):
    if not ok:
        raise ValueError('AE observation')

def order(left,right,start,end):
    need(0<left<=right and 0<start<=end)
    if right<start:return 'BEFORE_WRITE'
    if left>end:return 'AFTER_WRITE'
    return 'OVERLAP_OR_TIE'

def timing(c,edge,terminal):
    owner,child,inode,t,at_poll,decision,left,right,drain=edge
    need(all(type(k) is int and k>=0 for k in edge))
    need((owner,child,inode)==(c['observer_pid'],c['inner_pid'],c['outer_inode']))
    need(c['poll_interval_ms']==20 and c['drained'] and c['remaining_child_groups'] is not None)
    need(c['start_ns']<=c['samples'][-1]['sample_ns']<=t<=c['end_ns'])
    need(0<at_poll<=c['total_cpu_usec'] and drain>0)
    if c['kill_issued']:
        need(0<decision<=left<=right<=drain and c['refusal']=='CPU_BUDGET' and at_poll>180000000)
    else:
        need(left==right==0 and decision<=drain)
    out=dict(sample_boottime_ns=t,poll_cpu_us=at_poll,decision_monotonic_ns=decision or None,
             write_monotonic_ns=[left,right] if left else None,drain_observed_monotonic_ns=drain,
             terminal_lookup='NOT_OBSERVED',event_time='NO_DATA',mount_disappearance='NO_DATA')
    if terminal:
        row,=terminal
        a,b=row[-2:]
        need(0<a<=b)
        out.update(terminal_lookup=order(a,b,left,right) if left else 'NO_WRITE',
                   lookup_monotonic_ns=[a,b],decision_to_lookup_start_ns=a-decision if decision else None)
    return out

def project(streams,events,roles):
    need(set(streams)==set(roles))
    summary=audit(events,roles)
    counts=collections.Counter()
    seen=[]
    matches=[]
    for pid,stream in streams.items():
        opened=set()
        closed=set()
        pipes={}
        for i,record in enumerate(stream):
            op,*args=record
            need(type(op) is int)
            if op in (0,1):
                fd,=args
                need(type(fd) is int and fd>=0)
                pipes.pop(fd,None)
                if op==1:
                    counts['opens']+=1
                    if fd in closed:
                        counts['open_close_reopen']+=1
                        closed.remove(fd)
                    opened.add(fd)
                else:
                    counts['close']+=1
                    closed.discard(fd)
                    if fd in opened:
                        counts['open_close']+=1
                        opened.remove(fd)
                        closed.add(fd)
            elif op==2:
                lo,hi,clo,unshare=args
                need(type(lo) is type(hi) is int and 0<=lo<=hi<=4294967295 and type(clo) is type(unshare) is bool)
                counts['range']+=1
                opened.clear()
                closed.clear()
                pipes.clear()
            elif op==3:
                need(not args)
                opened.clear()
                closed.clear()
                pipes.clear()
                counts['exec']+=1
            else:
                need(op==4)
                j,=args
                need(type(j) is int and 0<=j<len(events))
                seen.append(j)
                _,who,kind,ret,fds,_,_=events[j]
                need(who==int(pid))
                if kind=='pipe2':
                    for fd in fds:
                        opened.discard(fd)
                        closed.discard(fd)
                        pipes[fd]=i
                elif kind in ('dup','dup2','fcntl'):
                    opened.discard(ret)
                    closed.discard(ret)
                    pipes.pop(ret,None)
                else:
                    inherited=dict(pipes)
                    for k,child in enumerate(streams[str(ret)]):
                        if child[0] in (0,1):
                            inherited.pop(child[1],None)
                            continue
                        if child[0]==2:
                            inherited={n:v for n,v in inherited.items() if not child[1]<=n<=child[2]}
                            continue
                        if child[0]!=4:break
                        e=events[child[1]]
                        if e[2]=='dup2':
                            source=e[4][0]
                            need(e[1]==ret and source in inherited)
                            matches.append([who,inherited[source],i,ret,k,source,e[3]])
                        break
    need(len(matches)==len(summary['stdout_candidates']))
    need(sorted(seen)==list(range(len(events))))
    need(0<counts['open_close_reopen']<=counts['open_close']<=min(counts['opens'],counts['close']))
    need(counts['exec']==sum(len(v['exec']) for v in roles.values()))
    summary.update(local_sequences=dict(counts),immediate_stdout_candidates=sorted(matches),
                   close_history='SUCCESSFUL_TRACED_CALLS_ONLY',implicit_close='NO_DATA',
                   inherited_identity='HOLD',scope='per traced TID, successful operations in trace order')
    return summary

def controls():
    roles={'1':dict(birth=[[2000000,2,'vfork']],exec=[]),'2':dict(birth=[],exec=[])}
    events=[['1.000000',1,'pipe2',0,[3,4],False,True],
            ['2.000000',1,'vfork',2,[],False,False],
            ['3.000000',2,'dup2',1,[4,1,1],False,False],
            ['4.000000',2,'dup',3,[1,3],False,False],
            ['5.000000',2,'fcntl',5,[1,5],False,True]]
    streams={'1':[[4,0],[4,1]],'2':[[0,3],[4,2],[4,3],[4,4],[1,6],[0,6],[1,6]]}
    need(project(streams,events,roles)['local_sequences']['open_close_reopen']==1)
    for pid,idx,rec in [('1',1,[0,4]),('2',0,[0,4]),('2',0,[1,4]),('2',0,[2,3,5,False,False]),('2',0,[3]),('2',6,[3])]:
        bad=streams[pid].copy()
        bad.insert(idx,rec)
        try:project({**streams,pid:bad},events,roles)
        except ValueError:continue
        raise ValueError('stale source or generation')

    need([order(*v,10,20) for v in [(1,9),(10,11),(9,21),(20,21),(21,22)]]==
         ['BEFORE_WRITE','OVERLAP_OR_TIE','OVERLAP_OR_TIE','OVERLAP_OR_TIE','AFTER_WRITE'])
    for x in [(0,1,2,3),(2,1,2,3),(1,2,4,3)]:
        try:order(*x)
        except ValueError:continue
        raise ValueError('interval accepted')

def inspect(path):
    result=[]
    with zipfile.ZipFile(path) as z:
        read=lambda name:json.loads(z.read(name+'.json'))
        for row in read('resident')['cycles']:
            m=row['mode']
            c=read('r65-cycle-'+m)
            edge,=row['ae_edge']
            bounds=timing(c,edge,row['u_end'])
            for i,value in [(0,0),(1,0),(2,0),(3,0),(4,0),(8,0),(6,edge[8]+1)]:
                bad=edge.copy()
                bad[i]=value
                try:timing(c,bad,row['u_end'])
                except ValueError:continue
                raise ValueError('clock mutation')
            raw=z.read('r51i-roles-'+m+'.json')
            need(hashlib.sha256(raw).hexdigest()==row['role_digest'])
            roles=json.loads(raw)['processes']
            events=row['ae_descriptor_events']
            if 'r50' in row:need(events==row['r50']['descriptors'])
            streams=row['ae_fds']
            d=project(streams,events,roles)
            need(d['local_sequences']['opens']==sum(row['trace']['by_process'].values()))
            p=next(iter(streams))
            for rec in ([0,-1],[4,len(events)],[2,3,2,False,False],[5]):
                try:project({**streams,p:[rec]+streams[p]},events,roles)
                except ValueError:continue
                raise ValueError('descriptor mutation')
            need(row['ae_trace_prefix_cpu_ns']>0)
            result.append(dict(mode=m,timing=bounds,fd=d,mutations_rejected=11,
                post_cycle_trace_prefix_cpu_ns=row['ae_trace_prefix_cpu_ns']))
    return result

if __name__=='__main__':
    controls()
    print(json.dumps({p:inspect(p) for p in sys.argv[1:]},sort_keys=True))
