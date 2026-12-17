"""Append-only research GRAVE records. The caller supplies a trusted Git tip.
Any generation may supply a verified evidence adapter. No production authority.
"""
from pathlib import Path,PurePosixPath
import hashlib,json,subprocess,re,sys
def require(ok,reason):
    if not ok:raise ValueError(reason)
def unique(items):
    d=dict(items);require(len(d)==len(items),'duplicate field');return d
def decode(raw):return json.loads(raw,object_pairs_hook=unique)
def git(*args):return subprocess.check_output(['git',*args])
def path(p):
    require(type(p)==str and re.fullmatch(r'[a-zA-Z0-9_/.-]+',p) and not p.startswith('/') and '..' not in PurePosixPath(p).parts and str(PurePosixPath(p))==p and p.startswith('research/'),'path')
    return p
def oid(s):
    require(type(s)==str and re.fullmatch('[0-9a-f]{40}',s),'object id');return s
def read(tip,p,blob):
    key=oid(tip)+':'+path(p)
    require(git('rev-parse',key).decode().strip()==oid(blob),'historical blob')
    data=git('cat-file','blob',key)
    require(Path(p).resolve()==Path.cwd()/p and Path(p).read_bytes()==data,'workspace blob')
    return data
def ancestor(a,b):
    require(subprocess.run(['git','merge-base','--is-ancestor',oid(a),oid(b)]).returncode==0,'ancestry')
def verify(tip,adapters,legacy=()):
    require(git('rev-parse','HEAD').decode().strip()==oid(tip),'tip')
    base='research/minimal_core/lifecycle/grave-v2/'
    history=git('log','--first-parent','--format=','--name-status','--no-renames',tip,'--',base).decode().splitlines()
    require(all(line.startswith('A\t') for line in history if line),'non-append revision')
    files=git('ls-tree','-r','--name-only',tip,'--',base).decode().splitlines()
    retired=set(legacy);active={};scopes={};previous=None
    require(files,'missing records')
    for i,p in enumerate(files,1):
        require(p==base+('%08d.json'%i),'sequence')
        blob=git('rev-parse',tip+':'+p).decode().strip()
        record=decode(read(tip,p,blob))
        require(record['previous']==previous and record['schema']==2,'record chain')
        previous=blob
        require(record['adapter'] in adapters,'unknown evidence')
        adapter=adapters[record['adapter']]
        require(record['entries'] and record['production'] is False,'scope')
        for e in record['entries']:
            old,new=e['former'],e['successor']
            a,b=path(old['path']),path(new['path'])
            require(a!=b and a not in retired and b not in retired,'reactivation or duplicate')
            require(e['events']==['FADE','SUPERSEDE','GRAVE'] and e['reason'].strip(),'order')
            require(e['delete'] is False and e['select'] is False and e['history'] is True and e['reactivation']=='explicit-authorization-and-recertification','boundary')
            ancestor(old['head'],new['head']);ancestor(new['head'],tip)
            for q in old,new:read(q['head'],q['path'],q['blob'])
            require(adapter(record,e,tip) is True,'evidence')
            if a in active:require(active.pop(a)==old['blob'],'lineage')
            if b in active:require(active[b]==new['blob'],'successor conflict')
            if b in scopes:require(scopes[b]==record['scope'],'scope conflict')
            scopes.pop(a,None)
            scopes[b]=record['scope']
            retired.add(a);active[b]=new['blob']
    require(not retired.intersection(active),'active retired')
    return dict(records=len(files),last=previous,scopes=scopes,active=active,retired=sorted(retired),production=False)
def select(index,requested,scope):
    key=path(requested)
    require(key in index['active'] and key not in index['retired'],'not active')
    require(index['scopes'][key]==scope,'scope')
    return read(git('rev-parse','HEAD').decode().strip(),key,index['active'][key])
def check_imports(index):
    retired={Path(p).resolve() for p in index['retired']}
    require(all(Path(m.__file__).resolve() not in retired for m in tuple(sys.modules.values()) if getattr(m,'__file__',None)),'retired import')
