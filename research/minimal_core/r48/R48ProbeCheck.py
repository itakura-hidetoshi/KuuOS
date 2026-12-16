"""R48 scoped evidence replay. Use with pinned helper sources and verified ZIPs.
Copyright Hidetoshi Itakura / 板倉英俊. Lengths are recorded observations, never
evidence that contents, inherited descriptors or every syscall were covered.
"""
from collections import Counter
from copy import deepcopy
import hashlib,json,zipfile,sys,re,runpy
from pathlib import Path
def need(ok,k):
    if not ok:raise ValueError(k)
def validate(row,data):
    obs=row['open_read_probe']
    snaps=set(data['terminal'])|{f[2] for g in ('origin','fresh') for f in row[g]['files']}
    domain=data['domain']
    expected=[]
    created=Counter()
    for t,p,op,i in data['events']:
        k=domain[i]
        if op in ('create','exclusive'):created[i]+=1
        if op=='open' and k in row['creators'] and str(p) not in row['creators'][k] and k not in snaps:
            expected.append((i,p,t))
    need(len(expected)==55 and len(set(i for i,p,t in expected))==13,'profile')
    need(all(created[i]==1 for i,p,t in expected),'reuse')
    actual=[]
    sizes=[]
    for i,p,stamp,counts in obs['events']:
        need(re.fullmatch(r'[0-9]+[.][0-9]{6}',stamp),'stamp')
        need(all(type(c) is int and 0<=c<=2147479552 for c in counts),'length')
        actual.append((i,p,int(stamp.replace('.',''))))
        sizes.append(sum(counts))
    need(Counter(expected)==Counter(actual),'binding')
    need(obs['paths']==13 and obs['opens']==55,'count')
    need(obs['bytes']==sum(sizes) and obs['positive']==sum(s>0 for s in sizes),'aggregate')
    return dict(positive=obs['positive'],total=obs['bytes'],positive_slots=len({i for i,p,t,c in obs['events'] if any(c)}),sizes=dict(Counter(sizes)))
def reject(row,data):
    for key,mutate in [('binding',lambda x:x['events'].pop()),('count',lambda x:x.update(paths=12)),('aggregate',lambda x:x.update(bytes=x['bytes']+1)),('length',lambda x:x['events'][0][3].append(-1)),('stamp',lambda x:x['events'][0].__setitem__(2,'X'))]:
        x=deepcopy(row['open_read_probe'])
        mutate(x)
        try:validate(dict(row,open_read_probe=x),data)
        except ValueError as err:need(str(err)==key,key)
        else:raise ValueError('accepted '+key)
    return 5
if __name__=='__main__':
    for file in sys.argv[1:]:
        with zipfile.ZipFile(file) as z:
            need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'archive')
            a=json.loads(z.read('resident.json'))
            need(a['main']=='ed5567ae9f4c3a20feb13e1f3262a9612581534e' and a['head']=='d53228a25ef8b1e208d55ae60163d3c0153c10e7','binding')
            need(a['stopped'] and not a['production'] and [x['mode'] for x in a['cycles']]==['normal','optimized'],'scope')
            for x in a['cycles']:
                b=z.read('lineage-'+x['mode']+'.json')
                need(hashlib.sha256(b).hexdigest()==x['lineage_sha256'],'lineage')
                d=json.loads(b)
                print(file,x['mode'],x['cpu'],validate(x,d),reject(x,d))
