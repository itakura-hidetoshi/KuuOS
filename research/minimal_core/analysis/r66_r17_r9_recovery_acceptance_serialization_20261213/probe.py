import hashlib, json, math, statistics, sys, time, zipfile
from pathlib import Path
import memory_image

# Exact extracted function bodies from fixed typed_handoff_adapter.py.
class Conflict(Exception): pass

def _json_type(x):
    if type(x) is dict:
        if any(type(k) is not str for k in x): raise Conflict('non_string_json_key')
        for v in x.values(): _json_type(v)
    elif type(x) is list:
        for v in x: _json_type(v)
    elif type(x) not in (str,int,float,bool,type(None)):
        raise Conflict('non_json_value')

def seal(x):
    _json_type(x)
    return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode('utf-8')

def need(ok, msg):
    if not ok: raise ValueError(msg)

# No cached application values or cached qualifications. Scoped acceptance input only.
# For safe ASCII alphanumeric strings, JSON string escaping is unnecessary.
def flat(x):
    if type(x) is list and len(x)==4:
        p,n,r,t=x
        if (type(p) is str and len(p)==64 and p.isascii() and p.isalnum()
            and type(r) is str and len(r)==64 and r.isascii() and r.isalnum()
            and type(n) is int and 0<=n<=2**63-1 and type(t) is int and 0<=t<=2**63-1):
            return f'["{p}",{n},"{r}",{t}]'.encode('ascii')
    return seal(x)

encoder=json.JSONEncoder(sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)
def prebound(x):
    _json_type(x)
    return encoder.encode(x).encode('utf-8')

# Candidate retains original type walk even on fast path.
def flat_checked(x):
    _json_type(x)
    return flat(x)

fns={'NO_CHANGE':seal,'FLAT':flat,'FLAT_CHECKED':flat_checked,'PREBOUND_ENCODER':prebound}

def outcome(fn,x):
    try: return ('ok',fn(x))
    except Exception as e: return ('error',type(e).__name__,str(e))

def collect(zpath):
    b=zpath.read_bytes();need(hashlib.sha256(b).hexdigest()=='ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05','archive_sha')
    p=Path(memory_image.__file__).read_bytes();need(hashlib.sha1(b'blob '+str(len(p)).encode()+b'\0'+p).hexdigest()=='558ea0c5707d87ec90b36b8e6944f6f909f1cfce','codec_blob')
    with zipfile.ZipFile(zpath) as z:
        need(z.testzip() is None,'crc');need(len(z.namelist())==12,'members')
        pack=json.loads(z.read('memory-image.json'));inv=json.loads(z.read('root-inventory.json'))
        need(len(inv)==25,'root_count'); roots={k:memory_image.unpack(pack,k,v['sha256']) for k,v in inv.items()}
    train=[]; held=[]; counts={}
    for key,raw in roots.items():
        if not key.startswith('r22-') or not key.endswith('/journal'):continue
        rows=[json.loads(line) for line in raw.splitlines()]; counts[key]=len(rows)
        target=train if key.startswith('r22-first-') else held
        for item in rows:
            # These are reconstructed historical row arguments, not a live trace.
            p=item['body'];x=[p['policy'],item['seq'],item['ref'],item['accepted_at']]
            need(hashlib.sha256(seal(p)).hexdigest()==item['ref'],'row_ref')
            target.append(x)
    train_keys={seal(x) for x in train}; held=[x for x in held if seal(x) not in train_keys]
    need(train and held,'nonempty_disjoint')
    return train,held,counts

def negative_cases():
    p='a'*64;r='0'*64
    class IntChild(int):pass
    class StrChild(str):pass
    class ListChild(list):pass
    cases=[[],[p,1,r,2],[p,0,r,0],[p,2**63-1,r,2**63-1],[p,2**63,r,0],
      [p,-1,r,2],[p,True,r,2],[p,1.0,r,2],[p,1,r,-0.0],[p,1,r,float('nan')],
      [p,1,r,float('inf')],[p,1,r,None],[p,IntChild(1),r,2],[StrChild(p),1,r,2],
      ListChild([p,1,r,2]),(p,1,r,2),['a'*63+'"',1,r,2],['a'*63+'\\',1,r,2],
      ['a'*63+'\n',1,r,2],['a'*63+'é',1,r,2],['a'*63+'\ud800',1,r,2],
      ['a'*63+' ',1,r,2],['A'*64,1,r,2],['z'*64,1,r,2],{'x':[p,1,r,2]},
      {1:'x'},[p,1,r,{}],['a'*64,1,'0'*64,10**100],b'x',None]
    for x in cases:
        expected=outcome(seal,x)
        for name,fn in fns.items():
            need(outcome(fn,x)==expected,'negative:'+name+':'+str(type(x)))
    mutable=[p,1,r,2]
    for name,fn in fns.items():
        before=fn(mutable);mutable[1]+=1;after=fn(mutable)
        need(before!=after and after==seal(mutable),'mutable_recompute:'+name)
    return len(cases)

def measure(corpus,n=1200,rounds=5):
    times={name:[] for name in fns}; names=list(fns)
    for name,fn in fns.items():
        for x in corpus:need(fn(x)==seal(x),'byte_mismatch:'+name)
    # Same corpus size per batch, no per-call timer, rotate order between rounds.
    for i in range(rounds):
        order=names[i%len(names):]+names[:i%len(names)]
        for name in order:
            fn=fns[name];s=time.process_time_ns()
            for _ in range(n):
                for x in corpus:fn(x)
            times[name].append(time.process_time_ns()-s)
    base=statistics.median(times['NO_CHANGE'])
    return {k:{'median_ns':statistics.median(v),'ratio':round(statistics.median(v)/base,6),'rounds_ns':v} for k,v in times.items()}

if __name__=='__main__':
    train,held,counts=collect(Path(sys.argv[1]));neg=negative_cases()
    mode=sys.argv[2] if len(sys.argv)>2 else 'train'
    if mode=='train': corpus=train
    elif mode=='heldout': corpus=held
    else: raise ValueError(mode)
    print(json.dumps({'scope':'historical R22 acceptance argument bytes only, no live qualification or production activation','optimize':sys.flags.optimize,'stage':mode,'roots_verified':25,'row_counts':counts,'train_n':len(train),'heldout_n':len(held),'heldout_key_disjoint':not bool({seal(x) for x in train}&{seal(x) for x in held}),'negative_cases':neg,'mutable_recompute':True,'result_cache_bytes':0,'result_cache_entries':0,'results':measure(corpus)},sort_keys=True))
