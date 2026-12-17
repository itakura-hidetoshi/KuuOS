"""Fixed-work controls outside the live interval. No admission or budget adjustment."""
import hashlib, json, os, sys, tempfile, time
from pathlib import Path

def need(ok):
    if not ok:raise ValueError('fixed work')

def run(phase):
    need(phase in ('before','after','replay'))
    begin=time.monotonic_ns()
    cpu=time.process_time_ns()
    src=Path(__file__).with_name('R51WKeys.py').read_bytes()
    need(hashlib.sha1(b'blob '+str(len(src)).encode()+b'\0'+src).hexdigest()=='9c8536c05ac30a5d07736cc7fbf38afa21b5f4a1')
    env={}
    exec(src[:src.index(b'ref=key_selftest()')],env)
    scratch=env['Scratch']()
    fast=env['fast_key']
    obj={'test':[{'n':i,'value':[True,None,-0.0,'空'*16,i**3]} for i in range(32)]}
    opts=dict(ensure_ascii=False,sort_keys=True,separators=(',',':'),allow_nan=False)
    encoder=json.JSONEncoder(**opts)
    def encode():return json.dumps(obj,**opts).encode()
    raw=encode()
    key=fast(obj)
    H=lambda s:hashlib.sha256(s).hexdigest()
    need(encoder.encode(obj).encode()==raw and scratch(obj)==key and fast(json.loads(raw))==key)
    with tempfile.TemporaryDirectory() as d:
        p=Path(d)/'fixed'
        p.write_bytes(raw)
        def opened():
            with p.open('rb'):pass
        def direct():
            with open(p,'rb') as f:return f.read()
        operations=[opened,p.read_bytes,direct,encode,lambda:encoder.encode(obj).encode(),
                    lambda:fast(obj),lambda:scratch(obj),lambda:json.loads(raw)]
        expected=[None,raw,raw,raw,raw,key,key,obj]
        rows=[]
        for i in range(16):
            order=[(i+j)%8 for j in range(8)]
            if i>=8:order.reverse()
            for k in order:
                fn=operations[k]
                need(fn()==expected[k])
                t=time.monotonic_ns()
                start=time.thread_time_ns()
                for _ in range(128):out=fn()
                elapsed=time.thread_time_ns()-start
                wall=time.monotonic_ns()-t
                need(out==expected[k] and elapsed>0 and wall>0)
                rows.append([k,elapsed,wall])
        # Synthetic file and object mutations only, never touch live inputs.
        changed=raw+b' '
        p.write_bytes(changed)
        need(p.read_bytes()==direct()==changed)
        p.unlink()
        for fn in operations[:3]:
            try:fn()
            except FileNotFoundError:pass
            else:raise ValueError('stale')
        obj['test'][0]['value'][0]=False
        need(scratch(obj)==fast(obj)!=key and encoder.encode(obj).encode()==encode()!=raw)
    return dict(phase=phase,boot=Path('/proc/sys/kernel/random/boot_id').read_text().strip(),
                optimized=sys.flags.optimize,block=128,rows=rows,input_sha256=H(raw),key_sha256=H(key),
                names=['open_close','path_read','builtin_read','dumps','encoder','fast_key','scratch','loads'],
                missing=3,mutations=2,start=begin,end=time.monotonic_ns(),cpu=time.process_time_ns()-cpu)
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),sort_keys=True))
