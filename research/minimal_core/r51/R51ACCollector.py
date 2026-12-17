"""R51P checks for sampled versus cumulative collector CPU. No promotion."""
import sys,zipfile,json,copy
def need(ok,key):
    if not ok:raise ValueError(key)
def meter(m,refusals,a):
    need(len(m)==10 and all(type(i)==int for i in m),'shape')
    code,wakes,reads,events,n,poll,batch,calls,content,emit=m
    need(code<=0 and min(m[1:])>=0 and events>=reads and n==(wakes+127)//128,'domain')
    out=dict(status=code,wakes=wakes,reads=reads,events=events,sampled_wakes=n,
             sampled_poll_ns=poll,sampled_batch_ns=batch,content_calls=calls,content_ns=content,
             emit_ns=emit,closure='HOLD')
    if code:
        need(a is None,'partial')
        out.update(total_ns='NO_DATA',binding='NO_DATA')
        if refusals:
            line,=refusals
            tag,*values=line.split()
            phase,length,err,links,after,same,mount,length2,prefix,equal,mask=map(int,values)
            need(tag=='R51P_PATH' and phase in (1,2) and mask in (1,8,9) and links in (0,1),'path')
            need(same in (-1,0,1) and mount in (-1,0,1) and prefix in (0,1) and equal in (-1,0,1),'tri')
            need((length<0)==(err>0) and not (equal==1 and (length!=length2 or (prefix==1 and mount!=0))),'retry')
            out['path']=dict(phase=phase,length=length,errno=err,links=links,after=after,
                same_inode=same,same_mount=mount,retry_length=length2,retry_tmp_prefix=prefix,same_bytes=equal,mask=mask)
        return out
    need(not refusals and a is not None,'evidence')
    need([wakes,reads,events]==a['counts'] and emit==a['emit_cpu_ns'],'link')
    need(calls==len(a['samples']) and min(n,poll,batch,calls,content,emit)>0,'coverage')
    total=a['collector_cpu_ns']
    need(poll+batch<=total and content+emit+a['journal_ns']<=total,'nested')
    out['total_ns']=total
    return out
def audit(p):
    with zipfile.ZipFile(p) as z:
        need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'archive')
        read=lambda n:json.loads(z.read(n+'.json'))
        r=read('resident')
        need(r['main']=='2c6f71ac460beacfa7afa4cdb5939726f471be5b' and r['head']=='3891981dd4e8dc800ac42f6d7e5e95d2e48a26ba' and r['production'] is False,'pin')
        need(z.read('control-drain')==z.read('control-drain-O')==b'paired=12 rejected=1 accesses=384\n','fixture')
        rows=[]
        for x in r['cycles']:
            m,=x['collector_cost']
            name='r50-access-'+x['mode']
            a=read(name) if name+'.json' in z.namelist() else None
            row=meter(m,x['collector_refusal'],a)
            if row.get('path',{}).get('retry_tmp_prefix')==1:
                last=x['q_ORIGIN'][-1]
                need(last[0]==m[3] and last[2]!=last[3] and row['path']['same_mount']==0 and m[0]<0,'foreign prefix')
            need(not m[0] or not r['stopped'],'refusal')
            for i in [0,4,7]:
                bad=m.copy()
                bad[i]=-1 if i else 1
                try:meter(bad,x['collector_refusal'],a)
                except ValueError:pass
                else:raise ValueError('tamper')
            rows.append(dict(row,mode=x['mode'],rejected=3))
        need(rows,'empty')
        return dict(boot=r['boot'],profile=r['diagnostic_profile'],rows=rows)
out={p:audit(p) for p in sys.argv[1:]}
need(len(out)==len({v['boot'] for v in out.values()})==2,'independence')
print(json.dumps(out,sort_keys=True))
