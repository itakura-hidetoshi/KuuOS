"""R33 R3: scoped, read-only archive evidence. No production authority.
Reuses R23 codec and its certified causal overlay. The external checkpoint
must be obtained independently; this module cannot establish that trust.
"""
from dataclasses import dataclass
from pathlib import Path
import hashlib, json

EVIDENCE_BLOB = '603453a8fd2e7c673a9815a95665d4c85b7499a9'
IMAGE = '9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96'
GRAPH = '7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e'
INVENTORY = 'f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526'
CODEC_BLOB = '558ea0c5707d87ec90b36b8e6944f6f909f1cfce'
MEMBERS = {
 'cases.jsonl':'252f0c02911b05c14ec6c9e9fb97862decd548979048d1a2313fab7ae484de50',
 'identity.txt':'0660937808cf27cc715993aaa7594307ad4876d3283f27d14dae41953452005d',
 'independent-input.txt':'1d3a9a03565856f135899a4e07b5053d7099465445d1b25dbb003ce90904b531',
 'independent-reconciliation.json':'923036fc4bcb832fc1c47be04099b58e1818cef71f1e09de2f7e07126efeaedc',
 'memory-image.json':IMAGE,
 'provenance-image.json':GRAPH,
 'reconciliation.json':'fa8f476adfc7e88039f989616457d3ff1902b25affc3a17aa8c42103d90a6821',
 'response-evidence.json':'d1a44c59d0f9cf74d498e2180ea81d0e5bd4a0bbce355171054268a7fa8cc2d8',
 'root-inventory.json':INVENTORY,
 'run.log':'a1939e46b5f54190613431b508debfef92d6f5ba934a3768812a2f2e88238aa2',
 'source-sha256.txt':'269010ad48d5a202b92948c7683541574735fc5428230f5418a6a669a00a5804',
 'summary.json':'512522690b394b808a0b1de5035c0b3b1f6a49887db274826e61ec0cbebd13c5'}

class Held(ValueError): pass
class Missing(ValueError): pass
class Conflict(ValueError): pass

def need(ok, reason):
    if not ok: raise Conflict(reason)

def sha(raw): return hashlib.sha256(raw).hexdigest()
def git_blob(raw): return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def seal(value): return json.dumps(value, sort_keys=True, separators=(',', ':'), ensure_ascii=False, allow_nan=False).encode()
def digest(value): return sha(seal(value))

def read_file(path):
    if not path.is_file(): raise Missing('NO_DATA:'+str(path.name))
    return path.read_bytes()

@dataclass(frozen=True)
class Binding:
    key: str
    content_sha256: str
    origin: str
    identity: str

class Archive:
    def __init__(self, directory, codec, evidence=None):
        need(git_blob(read_file(Path(codec.__file__))) == CODEC_BLOB, 'codec_pin')
        if evidence is not None:
            need(git_blob(evidence) == EVIDENCE_BLOB, 'evidence_pin')
            ev = json.loads(evidence)
            need(ev['status']=='INDEPENDENT_CI_SUCCESS_EXACT_ENCODING_AND_FINITE_RESPONSES_ONLY', 'prior_status')
            need(ev['artifact']['member_sha256']==MEMBERS,'evidence_members')
        members = MEMBERS
        directory = Path(directory)
        need({p.name for p in directory.iterdir() if p.is_file()} == set(members), 'member_inventory')
        for name, expected in members.items():
            need(sha(read_file(directory/name)) == expected, 'member_pin:'+name)
        self._image_bytes = read_file(directory/'memory-image.json')
        self._graph_bytes = read_file(directory/'provenance-image.json')
        self._inventory_bytes = read_file(directory/'root-inventory.json')
        need((sha(self._image_bytes),sha(self._graph_bytes),sha(self._inventory_bytes))==(IMAGE,GRAPH,INVENTORY),'archive_identity')
        self.codec = codec
        graph=self.graph(); inventory=self.inventory()
        need(len(graph)==99 and len(inventory)==25, 'domain')
        docs={k:self.restore(k) for k in inventory}
        labels=sorted({k.split('/')[0] for k in inventory})
        expected_graph={}; bindings={}; bases={}; journals={}; tips={}; successors={}; memorials={}
        for label in labels:
            b=json.loads(docs[label+'/basis']); rows=[json.loads(x) for x in docs[label+'/journal'].splitlines()]; m=json.loads(docs[label+'/memorial'])
            need(b['authority_granted'] is False and m['read_only'] is True and m['non_resurrection'] is True and m['old_authority_transferred'] is False and m['repository_deleted'] is False,'historical_boundary')
            tip=digest(b); need(m['basis_sha256']==tip,'memorial_basis')
            for i,row in enumerate(rows,1):
                need(row['seq']==i and row['body']['parent']==tip and row['ref']==digest(row['body']),'receipt_binding'); tip=row['ref']
            need(rows[-1]['body']['op']=='GRAVE','terminal_grave')
            bases[label]=b; journals[label]=rows; tips[label]=tip
            successors[label]=b['successor_head']; memorials[label]=sha(docs[label+'/memorial'])
            for kind in ('basis','journal','memorial','profile'):
                key=label+'/'+kind
                if key not in inventory: continue
                if kind=='profile':
                    profile=json.loads(docs[key]); need(profile['authority_granted'] is False and profile['execution_permission'] is False and digest(profile)==b['successor_entries'][0]['sha256'],'profile_binding')
                origin=label+':'+str(0 if kind in ('basis','profile') else len(rows))
                identity=digest([IMAGE,GRAPH,INVENTORY,key,inventory[key]['sha256'],origin])
                bindings[key]=Binding(key,inventory[key]['sha256'],origin,identity)
        for label,b in bases.items():
            parents=[]
            def terminal(k): return k+':'+str(len(journals[k]))
            if label=='r21':
                for k in ('initial','independent'):
                    target='r18-'+k; need(b['ancestor_history_branches'][k]['terminal_tip']==tips[target],'ancestor_tip'); parents.append(terminal(target))
            elif label.startswith('r22-'):
                for k in ('initial','independent','r21'):
                    target='r18-'+k if k!='r21' else k
                    need(b['historical_evidence'][k]['tip']==tips[target] and b['historical_evidence'][k]['archive_sha256']==sha(docs[target+'/journal']),'ancestor_archive'); parents.append(terminal(target))
                if label.endswith('-g4'):
                    target=label[:-2]+'g3'; need(b['ancestor_tip']==tips[target] and b['historical_evidence']['g3']['tip']==tips[target] and b['historical_evidence']['g3']['archive_sha256']==sha(docs[target+'/journal']),'g4_ancestor'); parents.append(terminal(target))
            expected_graph[label+':0']=parents
            for i in range(1,len(journals[label])+1): expected_graph[label+':'+str(i)]=[label+':'+str(i-1)]
        need(expected_graph==graph,'causal_graph_binding')
        codec.affected(graph,set())
        need(set(bindings)==set(inventory),'binding_domain')
        self._bindings=seal({k:vars(v) for k,v in bindings.items()})
        self._tips=seal(tips); self._successors=seal(successors); self._memorials=seal(memorials)

    def graph(self): return json.loads(self._graph_bytes)
    def inventory(self): return json.loads(self._inventory_bytes)
    def binding(self,key):
        b=json.loads(self._bindings)
        if key not in b: raise Missing('NO_DATA:unbound_object')
        return Binding(**b[key])
    def terminal(self,label):
        tips=json.loads(self._tips)
        if label not in tips: raise Missing('NO_DATA:unknown_stream')
        return tips[label],json.loads(self._successors)[label],json.loads(self._memorials)[label]
    def restore(self,key):
        inv=self.inventory()
        if key not in inv: raise Missing('NO_DATA:unbound_object')
        return self.codec.unpack(json.loads(self._image_bytes),key,inv[key]['sha256'])

@dataclass(frozen=True)
class Point:
    stream: str
    lifecycle_tip: str
    phase: str
    successor: str
    memorial: str
    generation: int
    context: str
    revoked: tuple
    archive: str = IMAGE
    graph: str = GRAPH
    inventory: str = INVENTORY
    def identity(self): return digest(vars(self))

@dataclass(frozen=True)
class ReadEvidence:
    point: str
    binding: str
    content: str
    authority: bool = False

class Gate:
    """Pure read evidence, not a durable issuer. Trusted point is external input.
    No historical admission API and no transition out of GRAVE are provided.
    A caller cannot supply an origin or substitute a content-equal root.
    The provider must guarantee freshness and serialization in production.
    """
    def __init__(self,archive,point_provider): self.archive=archive; self.point_provider=point_provider
    def check(self,point,key):
        trusted=self.point_provider()
        if trusted is None: raise Missing('NO_DATA:external_checkpoint')
        if point!=trusted: raise Held('HOLD:external_checkpoint_mismatch')
        need(type(point) is Point and point.phase=='GRAVE','grave_identity')
        need((point.lifecycle_tip,point.successor,point.memorial)==self.archive.terminal(point.stream),'grave_terminal_binding')
        need(type(point.generation) is int and point.generation>=0 and point.context in ('all','memorial','profile'),'context')
        need((point.archive,point.graph,point.inventory)==(IMAGE,GRAPH,INVENTORY),'source_identity')
        need(type(point.revoked) is tuple and point.revoked==tuple(sorted(set(point.revoked))),'revocation_schema')
        binding=self.archive.binding(key)
        need(key.split('/')[0]==point.stream,'stream_binding')
        need(point.context=='all' or key.endswith('/'+point.context),'read_context')
        if binding.origin in self.archive.codec.affected(self.archive.graph(),set(point.revoked)): raise Held('HOLD:revoked_dependency')
        return binding
    def revalidate(self,point,key):
        b=self.check(point,key); raw=self.archive.restore(key)
        need(sha(raw)==b.content_sha256,'content_binding')
        return ReadEvidence(point.identity(),b.identity,sha(raw))
    def read(self,point,key,evidence):
        fresh=self.revalidate(point,key)
        need(type(evidence) is ReadEvidence and evidence==fresh,'stale_or_wrong_read_evidence')
        raw=self.archive.restore(key)
        if self.point_provider()!=point: raise Held('HOLD:checkpoint_changed_during_read')
        return raw
