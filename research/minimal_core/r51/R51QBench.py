"""FADE only. Same-root synthetic ABBA, no cached validation decisions."""
import io,json,marshal,os,pickle,sys,threading,time,types
from pathlib import Path
def need(x,msg):
    if not x:raise ValueError(msg)
def fast(x):
    f=io.BytesIO()
    p=pickle.Pickler(f,protocol=4)
    p.fast=True
    p.dump(x)
    return f.getvalue()
def verify(b):
    need(fast(pickle.loads(b))==b,'local key')
def seal(x):return json.dumps(x,separators=(',',':'),sort_keys=True).encode()
def variant(k):
    src=Path(__file__).with_name('R51'+k+'Driver.py').read_text()
    env=dict(globals(),v=types.SimpleNamespace(fast_key=fast,verify_encoding=verify,pickle=pickle))
    exec(src[src.index('class Serial:'):src.index('def checkpoint(')]+src[src.index('def plan_tree('):src.index('def extend(')],env)
    return env['Serial'](seal),env['Decode']()
data=[seal(dict(i=i,body=['a'*n,True,None,{},-0.0])) for i,n in enumerate((64,256,1024,4096,16384,65536))]
def block(k):
    enc,dec=variant(k)
    start=time.process_time_ns()
    for _ in range(256):
        for raw in data:
            x=dec.loads(bytes(bytearray(raw)))
            need(enc(x)==raw,'codec')
            x['body'][3]['mutated']=True
    elapsed=time.process_time_ns()-start
    return elapsed,[enc.audit(),dec.audit()]
out=[block(k) for k in 'PQQPQPPQ']
need(all(r==out[0][1] for _,r in out),'delta')
print(json.dumps(dict(order='PQQPQPPQ',cpu_ns=[t for t,_ in out],audit=out[0][1],authority='FADE')))
