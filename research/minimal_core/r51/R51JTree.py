"""R51J observed wait coverage. No inference about waits outside trace.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import json,sys,zipfile,hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51JJoin import HEAD,ROOT,need,audit
def coverage(path):
    windows=audit(path)['windows']
    out=[]
    with zipfile.ZipFile(path) as z:
        root=json.loads(z.read('resident.json'))
        need(root['head']==HEAD and root['main']==ROOT and root['stopped'] and [r['mode'] for r in root['cycles']]==['normal','optimized'],'complete inputs')
        for row in root['cycles']:
            m=row['mode']
            raw=z.read('r51i-roles-'+m+'.json')
            need(hashlib.sha256(raw).hexdigest()==row['role_digest'],'binding')
            d=json.loads(raw)['processes']
            old,=[w['roles']['spawn_main']['pid'] for w in windows if w['mode']==m and w['kind']=='old']
            parent={i:int(p) for p,r in d.items() for t,i,op in r['birth']}
            waits={};empty=0
            for p,r in d.items():
                for t,call,i,code,state,h in r['waits']:
                    if state=='empty':
                        need(i==0 and code is None,'empty');empty+=1;continue
                    need(state=='consumed' and i in parent and i not in waits,'unique consumption')
                    need(d[str(i)]['terminal'][0][1]==code,'status')
                    waits[i]=int(p)
            missing=sorted(parent.keys()-waits.keys())
            need(all(v==parent[k] for k,v in waits.items()),'other reaper')
            need(len(parent)==21 and len(missing)==3 and waits[old]>0,'coverage change')
            for i in missing:
                r=d[str(i)]
                need(parent[i]==old and len(r['exec'])==1 and r['exec'][0][1]=='spawn_main' and len(r['terminal'])==1 and r['terminal'][0][1]==-9,'unmatched')
            out.append(dict(mode=m,edges=len(parent),creator_waits=len(waits),empty=empty,old=old,unmatched=missing,outside_trace='NO_DATA',closure='HOLD'))
    return out
print(json.dumps(coverage(sys.argv[1]),sort_keys=True))
