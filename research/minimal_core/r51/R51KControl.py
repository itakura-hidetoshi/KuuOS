"""Use only with the pinned R51G driver. Hidetoshi Itakura."""
import sys,json,threading,os,marshal,pickle,io,hashlib,types
from pathlib import Path

def need(x,msg):
    if not x:raise ValueError(msg)
def key(x):
    stream=io.BytesIO();p=pickle.Pickler(stream,protocol=4)
    p.fast=True;p.dump(x)
    return stream.getvalue()
v=types.SimpleNamespace(fast_key=key)
s=Path(sys.argv[1]).read_bytes()
need(hashlib.sha1(b'blob '+str(len(s)).encode()+b'\0'+s).hexdigest()=='31e844eef3c3340a51e92f99024445e8bd7b0cd3','driver')
exec(compile(s[s.index(b'def plan_tree'):s.index(b'def extend(undo,pinned)')],'<pinned>','exec'))
d=Decode()
for i in range(24):
    vals=[None,True,False,1,1.0,-0.0,2**130,'空','__class__','x'*2048]
    obj={'nested':[{'n':i,'v':vals},[],{}],'s':vals[-1]}
    if i%2:obj=dict(reversed(list(obj.items())))
    raw=json.dumps(obj,ensure_ascii=i%3==0).encode()
    expected=key(obj)
    for j in range(6):
        x=d.loads(raw)
        need(raw in d.plans and key(x)==expected,'value')
        x['nested'][0]['v'][0]=j
        x['nested'][1].append(x['nested'][0])
        x['nested'][2]['new']=j
        del x['s']
        need(key(d.loads(raw))==expected,'mutation')
    need(d.loads(raw,object_hook=lambda z:42)==42,'hook')
    need(key(d.loads(bytearray(raw)))==expected,'bytearray')
for bad in [b' '*100+b'{',b'['+b'x'*100,b'\xff'*256]:
    try:d.loads(bad)
    except (UnicodeError,ValueError):pass
    else:raise ValueError('bad json')
    need(bad not in d.table,'cached error')
deep=b'['*40+b'"'+b'x'*1024+b'"'+b']'*40
need(key(d.loads(deep))==key(d.loads(deep)) and deep not in d.plans,'depth fallback')
raw=b'{"a":'+b'0,"a":1,"x":"'+b'a'*2048+b'"}'
need(d.loads(raw)['a']==1 and key(d.loads(raw))==key(json.loads(raw)),'duplicate')
prior=d.hits
res=[]
t=threading.Thread(target=lambda:res.append(key(d.loads(raw))))
t.start();t.join()
need(d.hits==prior and res==[key(json.loads(raw))],'owner')
d.audit()
need(sum(d.use.values())==d.fast>0,'hits')
print(json.dumps(dict(mutations=144,invalid=3,plans=len(d.plans),fast=d.fast,thread=True,depth=True,duplicate=True),sort_keys=True))
