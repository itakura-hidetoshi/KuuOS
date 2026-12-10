"""R21 R9: actual derived cross-domain provenance views.
Do not infer historical cross-domain ancestry from equal bytes. Reuse the
R19 and R33 authenticated graphs, R8 owner/port, and R23 closure. The new
immutable manifest is not another policy log or an action authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from hashlib import sha256
from hmac import digest,compare_digest
from pathlib import Path
import json,re,secrets
from common_service import AuthenticatedArchive,domain_for,verify_log
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
from runtime.kuuos_minimal_core_reassembly_v9_r21_r8 import verify
from research.minimal_core.r23 import memory_image as codec

SCHEMA='r21-r9-cross-domain-views-v1'
ROOT_C='root/cycle'
ROOT_G='root/grave'
RECIPES=(
    ('view/cycle-local',CYCLE,(ROOT_C,)),
    ('view/grave-local',GRAVE,(ROOT_G,)),
    ('view/cycle-from-grave',CYCLE,(ROOT_G,)),
    ('view/grave-from-cycle',GRAVE,(ROOT_C,)),
    ('view/cycle-combined',CYCLE,('view/cycle-from-grave','view/grave-from-cycle')),
    ('view/grave-combined',GRAVE,('view/cycle-combined',)),
)
VIEWS=tuple(n for n,_,_ in RECIPES)

def native_node(domain,origin):
    return 'native/'+domain+'/'+origin

def native_descriptor(tag,key,inventory,archive):
    if tag==CYCLE:
        if key not in inventory['roots']:raise Missing('NO_DATA:cycle_root')
        pin=inventory['roots'][key]['sha256'];origin=key.split('/',1)[0]
        identity=sha(seal([CYCLE,ARCHIVE,INVENTORY,key,pin,origin]))
    elif tag==GRAVE:
        b=archive.binding(key);pin=b.content_sha256;origin=b.origin;identity=b.identity
    else:raise Missing('NO_DATA:bridge_domain')
    return dict(kind='native_root',domain=tag,key=key,origin=origin,sha256=pin,identity=identity)

def view_bytes(name,target,parents,descriptors):
    return seal(dict(schema=SCHEMA,view=name,target=target,
        parents=[dict(node=k,identity=descriptors[k]['identity'],sha256=descriptors[k]['sha256']) for k in parents],
        authority=False,execution_permission=False))+b'\n'

def graph_and_descriptors(inv,archive,cycle_key,grave_key):
    nodes={ROOT_C:native_descriptor(CYCLE,cycle_key,inv,archive),
           ROOT_G:native_descriptor(GRAVE,grave_key,inv,archive)}
    graph={native_node(tag,n):[native_node(tag,p) for p in ps]
           for tag,source in ((CYCLE,inv['case_parents']),(GRAVE,archive.graph()))
           for n,ps in source.items()}
    for n,d in nodes.items():graph[n]=[native_node(d['domain'],d['origin'])]
    for name,target,parents in RECIPES:
        raw=view_bytes(name,target,parents,nodes);pin=sha(raw)
        nodes[name]=dict(kind='derived_view',domain=target,parents=list(parents),
                         sha256=pin,identity=sha(seal([SCHEMA,name,target,pin])))
        graph[name]=list(parents)
    codec.affected(graph,set())
    return graph,nodes

@contextmanager
def current(owner,port):
    # The public port and transitions share R6's retained owner RLock.
    with owner._gate:
        if port._owner is not owner or owner.worker is not port._worker or not port._worker.confirmed:
            raise Held('HOLD:inactive_generation')
        if owner._live is not None:raise Held('HOLD:live_policy_frozen')
        owner._check_selected()
        raw,s=owner.authority.checked();w=owner.worker
        need(w.ready['r5']['unified_tip']==owner.authority.tip and
             w.ready['transcript_tip']==s.legacy_tip,'bridge_selected_history')
        yield raw,s,w.ready

def sources(owner):
    a=owner.authority;base=a.base
    need(sha(base.archive)==ARCHIVE and sha(base.inventory)==INVENTORY,'bridge_cycle_pins')
    inv=json.loads(base.inventory)
    repo,r21,r23,_=owner.inputs
    old=AuthenticatedArchive(repo,r21,r23).archive
    need(domain_for(old)==a.domain,'bridge_legacy_domain')
    return inv,old

def legacy_policy(owner,state):
    a=owner.authority
    _,p,_=verify_log(state.legacy,a.domain,a.profile,state.legacy_tip)
    return json.loads(p[-1])

def revoked_nodes(owner,state):
    p=legacy_policy(owner,state)
    return {native_node(CYCLE,n) for n in state.durable.revoked}|{native_node(GRAVE,n) for n in p['revoked']}

def manifest(owner,inv,archive,raw,state,cycle_key,grave_key):
    graph,nodes=graph_and_descriptors(inv,archive,cycle_key,grave_key)
    blocked=codec.affected(graph,revoked_nodes(owner,state))
    c=nodes[ROOT_C];g=nodes[ROOT_G];p=legacy_policy(owner,state)
    if ROOT_C in blocked or ROOT_G in blocked:raise Held('HOLD:bridge_revoked_dependency')
    need(c['origin'] in state.durable.active,'bridge_inactive_cycle_source')
    ctx=p['contexts'][g['key'].split('/')[0]]
    need(ctx=='all' or g['key'].endswith('/'+ctx),'bridge_inactive_legacy_source')
    return dict(schema=SCHEMA,creation_tip=sha(raw.splitlines()[-1]),creation_sha256=sha(raw),
        cycle_archive=ARCHIVE,cycle_inventory=INVENTORY,legacy_domain=owner.authority.domain.identity,
        nodes=nodes,graph=graph,authority=False,execution_permission=False)

def read_native(port,d):
    e=port.call(d['domain'],'scalar_validate',d['key'])
    raw=bytes.fromhex(port.call(d['domain'],'scalar_read',d['key'],e))
    need(sha(raw)==d['sha256'],'bridge_native_bytes')
    return raw

def manifest_bytes(store,pin):
    if pin is None:raise Missing('NO_DATA:bridge_manifest_pin')
    need(type(pin) is str and re.fullmatch('[0-9a-f]{64}',pin) is not None,'bridge_pin_schema')
    store=Path(store)
    need(store.is_dir() and not store.is_symlink(),'bridge_store')
    path=store/(pin+'.json')
    if not path.is_file():raise Missing('NO_DATA:bridge_manifest_object')
    need(not path.is_symlink(),'bridge_manifest_symlink')
    raw=path.read_bytes();need(sha(raw)==pin,'bridge_manifest_bytes')
    v=json.loads(raw);need(seal(v)+b'\n'==raw,'bridge_manifest_canonical')
    return v

def generate(owner,port,store,cycle_key,grave_key):
    with current(owner,port) as (raw,s,_):
        inv,old=sources(owner)
        v=manifest(owner,inv,old,raw,s,cycle_key,grave_key)
        # Real read of both exact sources, not an eager-archive authorization.
        for n in (ROOT_C,ROOT_G):read_native(port,v['nodes'][n])
        pin=sha(seal(v)+b'\n')
        try:need(persist(store,v)==pin,'bridge_persist_pin')
        except FileExistsError:need(manifest_bytes(store,pin)==v,'bridge_existing_bytes')
        return pin

class Bridge:
    """Explicit retained pin, no automatic adoption or restored credentials."""
    def __init__(self,owner,port,store,pin):
        with current(owner,port) as (raw,_,__):
            v=manifest_bytes(store,pin);inv,old=sources(owner)
            need(type(v) is dict and v.get('schema')==SCHEMA,'bridge_manifest_schema')
            lines=raw.splitlines();matches=[i for i,line in enumerate(lines) if sha(line)==v.get('creation_tip')]
            need(len(matches)==1,'bridge_creation_lineage')
            prefix=b'\n'.join(lines[:matches[0]+1])+b'\n'
            a=owner.authority
            s=verify(prefix,a.domain,a.profile,a.base,v['creation_tip'])
            expected=manifest(owner,inv,old,prefix,s,v['nodes'][ROOT_C]['key'],v['nodes'][ROOT_G]['key'])
            need(seal(expected)==seal(v),'bridge_manifest_exact')
            self.owner=owner;self.port=port;self.store=Path(store);self.pin=pin
            self._canonical=seal(v);self._secret=secrets.token_bytes(32)

    def _materialize(self,name,v,state):
        if name not in VIEWS:raise Missing('NO_DATA:bridge_view')
        if name in codec.affected(v['graph'],revoked_nodes(self.owner,state)):
            raise Held('HOLD:bridge_revoked_dependency')
        nodes=v['nodes'];local={}
        def visit(n):
            if n in local:return local[n]
            d=nodes[n]
            if d['kind']=='native_root':
                raw=read_native(self.port,d)
            else:
                for p in d['parents']:visit(p)
                raw=view_bytes(n,d['domain'],d['parents'],nodes)
            need(sha(raw)==d['sha256'],'bridge_derivation_bytes')
            local[n]=raw;return raw
        return visit(name)

    def _checked(self,name,state,ready):
        v=manifest_bytes(self.store,self.pin)
        need(seal(v)==self._canonical,'bridge_manifest_exact')
        raw=self._materialize(name,v,state)
        body=dict(manifest=self.pin,tip=ready['r5']['unified_tip'],term=ready['state']['term'],
                  cycle_point=ready['cycle']['point'],view=name,content=sha(raw),execution_permission=False)
        return dict(**body,mac=digest(self._secret,seal(body),'sha256').hex()),raw

    def validate(self,name):
        with current(self.owner,self.port) as (_,s,ready):
            ticket,_=self._checked(name,s,ready)
            return ticket

    def read(self,name,ticket):
        with current(self.owner,self.port) as (_,s,ready):
            fresh,raw=self._checked(name,s,ready)
            if (type(ticket) is not dict or type(ticket.get('mac')) is not str or
                not compare_digest(fresh['mac'],ticket['mac']) or fresh!=ticket):
                raise Held('HOLD:stale_or_wrong_bridge_evidence')
            return raw
