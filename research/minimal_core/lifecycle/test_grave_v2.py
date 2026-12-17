import sys,copy,json,hashlib,types
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r51_grave import registry,certify
from grave_registry_v2 import check_imports,select,require
tip=sys.argv[1]
index=registry(tip)
record=json.loads(Path('research/minimal_core/lifecycle/grave-v2/00000001.json').read_bytes())
count=0
def reject(fn,*args):
    global count
    try:fn(*args)
    except ValueError:count+=1
    else:raise ValueError('tampering accepted')
for p in index['retired']:
    for scope in ['live','diagnostic']:reject(select,index,p,scope)
    sys.modules['grave_probe']=types.SimpleNamespace(__file__=p)
    try:reject(check_imports,index)
    finally:del sys.modules['grave_probe']
for p in index['active']:
    data=select(index,p,'diagnostic')
    require(data==Path(p).read_bytes(),'successor bytes')
    for name in index['retired']:
        require(Path(name).name.encode() not in data,'retired source reference')
    reject(select,index,p,'live')
for entry in record['entries']:
    reject(certify,dict(record,scope='live'),entry,tip)
    reject(certify,dict(record,tree='0'*40),entry,tip)
    for k in ('receipt_blob','path'):
        e=copy.deepcopy(entry)
        e['successor'][k]=e['former'][k]
        reject(certify,record,e,tip)
check_imports(index)
print(json.dumps(dict(index=index,rejected=count,live=False),sort_keys=True))
