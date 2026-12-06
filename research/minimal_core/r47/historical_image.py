"""R47 exact historical prefix images; no current authority or boot shortcut.

R23 codec stores anchor rows and auxiliary documents. R32's separation
of shared content and view lineage is applied to actual R45/R46 bytes.
Policy and term arrays are reconstructed by the existing R35/R37
semantics in the fixed-roster transcript scope. No process is launched
by an historical observation reconstruction.
"""
from pathlib import Path
from types import SimpleNamespace
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r46'))
from recovery_service import verify_log,TIP
from monotone_read import successor,validate_history
from coordinator_transfer import state_image
from terminal_read import r22
from bound_archive import Held,Missing,need,seal,sha

SOURCES={
 'r45':('research/minimal_core/evidence/r45/independent-ci-47624355287-job-146002338156.json',
        'b6d3f5dda650b17725743df539fcf936ec11dcd5','R45_INDEPENDENT_MATCH_SCOPED_ONLY',
        15976723645,('transcript.jsonl','restart-observations.json')),
 'r46':('research/minimal_core/evidence/r46/independent-ci-47625579687-job-146006198007.json',
        '95d5535df73008c3a1d7870ea84dc547595682f1','R46_INDEPENDENT_MATCH_SCOPED_ONLY',
        15977437425,('transcript.jsonl','crash-observations.json','death-observations.json','append-cuts.json'))}
VERSION='r47_exact_historical_prefix_v1'

def documents(repo,r45,r46):
    data={};pins={}
    for name,d in [('r45',r45),('r46',r46)]:
        path,blob,status,aid,names=SOURCES[name]
        ev=json.loads(r22.fixed(Path(repo)/path,blob))
        need(ev['status']==status and ev['independent']['conclusion']=='success' and
             ev['independent']['artifact']['id']==aid,'source_receipt')
        need({p.name for p in Path(d).iterdir()}==set(names),'source_inventory')
        for n in names:
            raw=(Path(d)/n).read_bytes();member='normal-replay/'+n
            h=ev['independent']['artifact']['members'][member]
            need(sha(raw)==h,'source_member:'+name+'/'+n)
            key=name+'/'+n
            data[key]=raw
            pins[key]=dict(artifact=aid,member=member,receipt_blob=blob,sha256=h)
    return data,pins

def derive(domain,profile,raw,tip):
    """Pure R35/R37 reconstruction for fixed R36 genesis roster only.

    Term construction is a deterministic derivation, NOT observation
    that a worker or its historical capabilities ever existed.
    """
    lines,expected,boots=verify_log(raw,domain,profile,tip)
    history=(domain.genesis(),)
    membership=seal(dict(domain=domain.identity,generation=0,parent=None,old=[],
                         new=['a','b','c'],configuration=sha(history[0]),retired=[]))
    def image_hash():
        g=SimpleNamespace(domain=domain,pending=None,history=history,records=[membership],
                         members={k:None for k in ('a','b','c')},retired=set())
        return sha(state_image(g))
    name='coordinator-0';retired=set()
    records=[dict(domain=domain.identity,generation=0,parent=None,old=None,new=name,
                  state=image_hash(),retired=[])]
    def transfer(new):
        nonlocal name
        retired.add(name)
        records.append(dict(domain=domain.identity,generation=len(records),
            parent=sha(seal(records[-1])),old=name,new=new,state=image_hash(),retired=sorted(retired)))
        name=new
    transfer('r43:'+sha(seal([TIP,profile,sha(seal(records[0])),records[0]['state']])))
    for line in lines[1:]:
        e=json.loads(line)
        if e['kind']=='configure':
            d=e['data'];history+=(successor(domain,history[-1],d['contexts'],d['revoked']),)
        else:transfer('r45:'+sha(line))
    need(history==expected and len(records)==boots+2,'derived_history')
    q=validate_history(domain,history)
    state=dict(term=sha(seal(records[-1])),membership=sha(membership),
               checkpoint=sha(history[-1]),contexts=q['contexts'],revoked=q['revoked'])
    return dict(policy_history=[json.loads(x) for x in history],term_records=records,
                state=state,incarnation=boots)

def validate_observation(a,domain,profile,raw,v,derived=None):
    d=derive(domain,profile,raw,v['transcript_tip']) if derived is None else derived
    need(sha(raw.splitlines()[-1])==v['transcript_tip'],'observation_tip')
    need(v['incarnation']==d['incarnation'] and v['policy_history']==d['policy_history'] and
         v['term_records']==d['term_records'],'observation_history')
    if 'state' in v:
        need(v['state']==d['state'],'observation_state')
    else:
        need(all(v[k]==d['state'][k] for k in ('term','membership','checkpoint')),'observation_state')
    q=d['state']
    blocked=a.codec.affected(a.graph(),q['revoked'])
    keys=[k for k in a.inventory() if a.binding(k).origin not in blocked and
          q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1])]
    need(v['allowed']==len(keys) and v['held']==len(a.inventory())-len(keys),'observation_partition')
    return d

def build(a,domain,profile,data,pins):
    codec=a.codec
    rows=data['r46/transcript.jsonl'].splitlines()
    need(data['r46/transcript.jsonl']==b''.join(x+b'\n' for x in rows) and
         data['r46/transcript.jsonl'].startswith(data['r45/transcript.jsonl']),'transcript_prefix')
    verify_log(data['r46/transcript.jsonl'],domain,profile,sha(rows[-1]))
    root_docs={};anchors=[]
    for i,raw in enumerate(rows):
        key=f'anchor/{i:04d}'
        root_docs[key]=('json',raw+b'\n')
        anchors.append(dict(key=key,sha256=sha(raw+b'\n')))
    positions={sha(row):i+1 for i,row in enumerate(rows)}
    views={};sources={};by_incarnation={}
    for key,raw in sorted(data.items()):
        spec=dict(pins[key])
        if key.endswith('transcript.jsonl'):
            count=len(raw.splitlines())
            need(raw==b''.join(x+b'\n' for x in rows[:count]),'source_prefix')
            spec.update(kind='transcript',prefix=count)
        elif key.endswith(('restart-observations.json','crash-observations.json')):
            observed=json.loads(raw)
            need(seal(observed)+b'\n'==raw,'source_canonical')
            ids=[]
            for i,v in enumerate(observed):
                prefix=positions[v['transcript_tip']]
                need(json.loads(rows[prefix-1])['kind']=='boot','observation_not_boot')
                part=b''.join(x+b'\n' for x in rows[:prefix])
                validate_observation(a,domain,profile,part,v)
                digest=sha(seal(v)+b'\n')
                vid=sha(seal([key,spec['artifact'],spec['member'],spec['sha256'],i,v['incarnation'],digest]))
                inc=str(v['incarnation'])
                need(inc not in by_incarnation and vid not in views,'duplicate_observation')
                by_incarnation[inc]=vid;ids.append(vid)
                views[vid]=dict(source=key,index=i,prefix=prefix,sha256=digest,
                    policy_sha256=sha(seal(v['policy_history'])),term_sha256=sha(seal(v['term_records'])),
                    metadata={k:x for k,x in v.items() if k not in ('policy_history','term_records')})
            spec.update(kind='observations',views=ids)
        else:
            need(seal(json.loads(raw))+b'\n'==raw,'auxiliary_canonical')
            root_docs[key]=('json',raw);spec.update(kind='auxiliary')
        sources[key]=spec
    boot_ids=[json.loads(row)['data']['incarnation'] for row in rows[1:] if json.loads(row)['kind']=='boot']
    observed_ids=sorted(map(int,by_incarnation))
    reservations=sorted(set(boot_ids)-set(observed_ids))
    m=dict(version=VERSION,domain=domain.identity,grave=TIP,profile=profile,
           anchors=anchors,sources=sources,views=views,by_incarnation=by_incarnation,
           observed_incarnations=observed_ids,reservation_only=reservations,
           authority_granted=False,execution_permission=False)
    image=dict(manifest=m,codec=codec.pack(root_docs))
    return seal(image)+b'\n',sha(seal(m))

class Image:
    """A read-only view of a pinned manifest, with local object failures.

    The expected manifest hash is retained from the certified inputs.
    Reading an old view is not admission of a current policy. All original
    source documents remain recoverable; no source is overwritten.
    """
    def __init__(self,a,domain,profile,raw,expected_manifest):
        if expected_manifest is None:raise Missing('NO_DATA:historical_manifest_pin')
        x=json.loads(raw)
        need(seal(x)+b'\n'==raw and set(x)=={'manifest','codec'},'image_encoding')
        m=x['manifest']
        need(sha(seal(m))==expected_manifest,'manifest_pin')
        need(m['version']==VERSION and m['domain']==domain.identity and
             m['grave']==TIP and m['profile']==profile and
             m['authority_granted'] is False and m['execution_permission'] is False,'image_scope')
        self.a=a;self.domain=domain;self.profile=profile;self.raw=raw
        self.pin=expected_manifest

    def session(self):return Session(self)

class Session:
    def __init__(self,image):
        self.image=image;self.a=image.a;self.codec=self.a.codec
        x=json.loads(image.raw);self.m=x['manifest'];self.p=x['codec']
        self.cache={};self.derived={};self.decoded=[]
    def root(self,key,h):
        if key not in self.cache:
            try:raw=self.codec.unpack(self.p,key,h)
            except self.codec.Missing as ex:raise Missing('NO_DATA:'+str(ex)) from ex
            except self.codec.Conflict as ex:need(False,'codec_conflict:'+str(ex))
            need(sha(raw)==h,'root_digest')
            self.cache[key]=raw;self.decoded.append(key)
        need(sha(self.cache[key])==h,'cached_root_digest')
        return self.cache[key]
    def prefix(self,count):
        need(type(count) is int and 0<count<=len(self.m['anchors']),'prefix_range')
        return b''.join(self.root(v['key'],v['sha256']) for v in self.m['anchors'][:count])
    def view(self,vid):
        if vid not in self.m['views']:raise Missing('NO_DATA:observation_view')
        s=self.m['views'][vid];v=dict(s['metadata'])
        source=self.m['sources'][s['source']]
        need(source['views'][s['index']]==vid and self.m['by_incarnation'][str(v['incarnation'])]==vid,
             'view_lineage')
        need(vid==sha(seal([s['source'],source['artifact'],source['member'],source['sha256'],
                            s['index'],v['incarnation'],s['sha256']])),'view_identity')
        raw=self.prefix(s['prefix'])
        if s['prefix'] not in self.derived:
            self.derived[s['prefix']]=derive(self.image.domain,self.image.profile,raw,v['transcript_tip'])
        d=self.derived[s['prefix']]
        v.update(policy_history=d['policy_history'],term_records=d['term_records'])
        need(sha(seal(v['policy_history']))==s['policy_sha256'] and
             sha(seal(v['term_records']))==s['term_sha256'] and
             sha(seal(v)+b'\n')==s['sha256'],'view_reconstruction')
        validate_observation(self.a,self.image.domain,self.image.profile,raw,v,d)
        return v
    def observation(self,incarnation):
        if type(incarnation) is not int or str(incarnation) not in self.m['by_incarnation']:
            raise Missing('NO_DATA:observed_incarnation')
        return self.view(self.m['by_incarnation'][str(incarnation)])
    def document(self,key):
        if key not in self.m['sources']:raise Missing('NO_DATA:historical_source')
        s=self.m['sources'][key]
        if s['kind']=='transcript':raw=self.prefix(s['prefix'])
        elif s['kind']=='observations':raw=seal([self.view(v) for v in s['views']])+b'\n'
        else:raw=self.root(key,s['sha256'])
        need(sha(raw)==s['sha256'],'source_reconstruction:'+key)
        return raw
    def audit_all(self):
        expected={v['key'] for v in self.m['anchors']}|{k for k,v in self.m['sources'].items() if v['kind']=='auxiliary'}
        need(set(self.p['roots'])==expected,'codec_root_inventory')
        docs={k:self.document(k) for k in sorted(self.m['sources'])}
        observed={i:self.observation(i) for i in self.m['observed_incarnations']}
        deaths=json.loads(docs['r46/death-observations.json'])
        for d in deaths:
            v=observed[d['incarnation']]
            need(d['term']==v['state']['term'] and d['reserved_tip']==v['transcript_tip'] and
                 d['ready_observed'] and d['group_nonrunning'] and d['exitcode']<0,'death_observation_binding')
        rows=docs['r46/transcript.jsonl'].splitlines()
        boot_ids=[json.loads(row)['data']['incarnation'] for row in rows[1:] if json.loads(row)['kind']=='boot']
        need(sorted(set(boot_ids)-set(observed))==self.m['reservation_only'],'reservation_inventory')
        return docs
