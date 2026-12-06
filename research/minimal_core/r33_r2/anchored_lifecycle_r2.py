"""R33 R2 candidate: a fail-closed external checkpoint and scoped activity gate.
The old R33 reader and R22 pure transition are reused, not replaced.
The second SQLite database models a separately trusted, serialized checkpoint
service. No hardware isolation, production keys, host admission or live
MemoryOS changes are claimed. All fixture operations are read-only wrt source.
"""
from pathlib import Path
from contextlib import closing, contextmanager
from dataclasses import dataclass
import sys, sqlite3, hashlib, hmac, json
HERE = Path(__file__).resolve().parent
BASE = HERE.parent
sys.path.insert(0, str(BASE/'r33_local'))
import r33_generation_bridge as prior
seal, digest, H, need = prior.seal, prior.digest, prior.H, prior.need
ROLES = dict(prior.ROLES, CONFIGURE='context_controller')
MODES = {'both_modes': {'coarse','exact'}, 'coarse': {'coarse'}, 'exact': {'exact'}}
PIN = '712f0e8c906dea2af4ade3ae7859c5363aa47627441715d679da693a721db429'


def frozen(x):
    return json.loads(seal(x))


def connect_existing(path):
    path = Path(path)
    if not path.is_file():
        raise prior.Missing('NO_DATA:checkpoint_or_journal_missing')
    c = sqlite3.connect(path.resolve().as_uri()+'?mode=rw', uri=True, isolation_level=None, timeout=15)
    c.execute('PRAGMA synchronous=FULL')
    return c


def install_table(path, sql, table, values, insert):
    # Explicit, fixture-only provisioning. Reopen NEVER provisions or resets.
    with Path(path).open('xb'):
        pass
    with closing(sqlite3.connect(path)) as c:
        c.execute('PRAGMA synchronous=FULL')
        c.execute(sql)
        for verb in ('UPDATE','DELETE'):
            c.execute(f"CREATE TRIGGER {table}_{verb} BEFORE {verb} ON {table} BEGIN SELECT RAISE(ABORT,'append_only'); END")
        if insert is not None:
            c.execute(insert, values)
        c.commit()


@dataclass(frozen=True)
class Trust:
    """Provisioned by fixture harness; not reconstructed from local DB."""
    stream: str
    policy: str
    genesis: str
    initial_config: bytes
    basis: str
    profile: str


class AnchoredJournal:
    def __init__(self, path, anchor_path, trust, basis, profile, reader, old_reader, observe):
        need(H((BASE/'r33_local/r33_generation_bridge.py').read_bytes())==PIN,'prior_source_pin')
        self.path, self.anchor_path = Path(path), Path(anchor_path)
        need(self.path.resolve()!=self.anchor_path.resolve(),'anchor_not_independent_path')
        self.trust=trust; self.b=frozen(basis); self.profile=frozen(profile)
        need(digest(self.b)==trust.basis and digest(self.profile)==trust.profile,'trusted_basis_profile_mismatch')
        self.reader=reader; self.old_reader=old_reader; self.observe=observe
        self.initial,self.step=prior.transitions()
        self.policy=self.policy_for(trust.stream,self.b,self.profile,trust.initial_config)
        need(self.policy==trust.policy,'trusted_policy_mismatch')
        self.keys={r:hashlib.sha256(('R33 R2 fixture ONLY / '+self.policy+'/'+r).encode()).digest() for r in set(ROLES.values())}
        self.validate_config(json.loads(trust.initial_config), initial=True)
        need(trust.genesis==digest(['R33 R2 genesis',self.policy,trust.basis,trust.profile,json.loads(trust.initial_config)]),'trusted_genesis_mismatch')
        # Verify on construction; every public operation checks again in lock.
        self.snapshot()

    @staticmethod
    def policy_for(stream,basis,profile,config):
        return digest(['R33 R2 research-only fixture',stream,basis,profile,json.loads(config),PIN,prior.PINS['r33_local/r22_transition_fragment.py'],H(Path(__file__).read_bytes())])

    @classmethod
    def provision(cls,path,anchor_path,stream,basis,profile,reader,old_reader,observe,*,context='both_modes',revoked=()):
        need(type(stream) is str and bool(stream),'stream_invalid')
        need(Path(path).resolve()!=Path(anchor_path).resolve(),'anchor_not_independent_path')
        need(not Path(path).exists() and not Path(anchor_path).exists(),'provision_existing_refused')
        need(type(context) is str and context in MODES,'context_invalid')
        need(all(type(x) is str and x in reader.anc for x in revoked),'NO_DATA:provenance')
        cfg=seal(dict(generation=0,context=context,revoked=sorted(set(revoked))))
        policy=cls.policy_for(stream,basis,profile,cfg)
        tr=Trust(stream,policy,digest(['R33 R2 genesis',policy,digest(basis),digest(profile),json.loads(cfg)]),cfg,digest(basis),digest(profile))
        first=dict(stream=stream,policy=policy,seq=0,tip=digest(basis),chain=tr.genesis,config=json.loads(cfg),last=-1)
        install_table(anchor_path,'CREATE TABLE points(seq INTEGER PRIMARY KEY, record BLOB NOT NULL)','points',(0,seal(first)),'INSERT INTO points VALUES(?,?)')
        install_table(path,'CREATE TABLE events(seq INTEGER PRIMARY KEY, ref TEXT UNIQUE NOT NULL, raw BLOB NOT NULL, sig TEXT NOT NULL, accepted INTEGER NOT NULL, acceptance TEXT NOT NULL)','events',(),None)
        return cls(path,anchor_path,tr,basis,profile,reader,old_reader,observe)

    def validate_config(self,cfg,initial=False):
        need(type(cfg) is dict and set(cfg)=={'generation','context','revoked'},'configuration_schema')
        need(type(cfg['generation']) is int and cfg['generation']>=0 and (not initial or cfg['generation']==0),'configuration_generation')
        need(type(cfg['context']) is str and cfg['context'] in MODES,'context_invalid')
        r=cfg['revoked'];need(type(r) is list and all(type(x) is str for x in r) and r==sorted(set(r)),'revocation_schema')
        if not set(r)<=set(self.reader.anc):raise prior.Missing('NO_DATA:provenance')
        return cfg

    def tag(self,role,raw):
        return hmac.new(self.keys[role],raw,hashlib.sha256).hexdigest()

    def authenticate(self,raw,sig):
        p=json.loads(raw)
        need(type(p) is dict and set(p)=={'policy','stream','parent','chain','config','op','role','data','at','expires'} and seal(p)==raw,'receipt_image')
        need(p['policy']==self.policy and p['stream']==self.trust.stream and type(p['op']) is str and p['op'] in ROLES and ROLES[p['op']]==p['role'],'receipt_scope')
        need(type(sig) is str and hmac.compare_digest(self.tag(p['role'],raw),sig),'fixture_authentication')
        need(type(p['at']) is int and type(p['expires']) is int and 0<=p['at']<p['expires'],'receipt_time')
        return p

    def init_replay(self):
        return dict(state=self.initial(self.b),point=dict(stream=self.trust.stream,policy=self.policy,seq=0,tip=digest(self.b),chain=self.trust.genesis,config=json.loads(self.trust.initial_config),last=-1),seen=set(),leases={},review=None,approval=None,observation=None)

    def step_bound(self,x,p,ref,now,live=False):
        pt=x['point'];cfg=pt['config'];epoch=digest(cfg);op=p['op'];s=x['state']
        need(p['config']==epoch,'context_or_revocation_changed')
        need(ref not in x['seen'],'receipt_already_consumed')
        need(p['parent']==pt['tip'] and p['chain']==pt['chain'],'stale_parent_or_chain')
        need(type(now) is int and pt['last']<=p['at']<=now<p['expires'],'stale_or_expired_receipt')
        if op=='CONFIGURE':
            new_cfg=self.validate_config(p['data'])
            need(new_cfg['generation']==cfg['generation']+1,'configuration_generation')
            need(set(cfg['revoked'])<=set(new_cfg['revoked']),'revocation_relaxation_forbidden')
            need((new_cfg['context'],new_cfg['revoked'])!=(cfg['context'],cfg['revoked']),'configuration_no_change')
            pt['config']=frozen(new_cfg)
            # No mutation of old R22 state; old review/approval/observation
            # cannot authorize any action under the new epoch.
        else:
            if op=='APPROVE': need(x['review']==epoch,'stale_review_epoch')
            if op=='CLOSE': need(x['review']==x['approval']==epoch,'stale_approval_epoch')
            if op=='GRAVE': need(x['observation']==epoch,'stale_observation_epoch')
            if live and op in ('HARVEST','REVIEW','APPROVE','CLOSE','GRAVE'):
                self.observe() # R33 exact finite handoff report; not an issuer
            if live and op=='OBSERVE':
                need(p['data']=={'observation':self.observation(now)},'observation_not_recomputed')
            # The unmodified R22 pure function accepts a superset envelope;
            # receipt identities use its existing h(seal(p)), now scope-bound.
            x['state']=self.step(s,p,self.b,now,profile=self.profile)
            if op=='LEASE':x['leases'][p['data']['lease']]=epoch
            if op=='RELEASE':del x['leases'][p['data']['lease']]
            if op=='REVIEW':x['review']=epoch;x['approval']=None
            if op=='APPROVE':x['approval']=epoch
            if op=='OBSERVE':x['observation']=epoch if x['state']['successor_selected'] else None
        need(set(x['leases'])==set(x['state']['leases']),'lease_tracking_mismatch')

    def apply_row(self,x,seq,ref,raw,sig,now,ac,live=False):
        pt=x['point'];need(seq==pt['seq']+1 and ref==H(raw),'journal_chain')
        p=self.authenticate(raw,sig)
        need(type(ac) is str and hmac.compare_digest(self.tag('executor',seal([self.policy,self.trust.stream,seq,ref,now,pt['chain']])),ac),'acceptance_authentication')
        self.step_bound(x,p,ref,now,live)
        pt.update(seq=seq,tip=ref,chain=digest([pt['chain'],seq,ref,sig,now,ac]),last=now)
        x['seen'].add(ref)

    def replay(self,c):
        x=self.init_replay()
        for row in c.execute('SELECT seq,ref,raw,sig,accepted,acceptance FROM events ORDER BY seq'):
            self.apply_row(x,*row)
        return x

    def anchor_point(self,a):
        row=a.execute('SELECT seq,record FROM points ORDER BY seq DESC LIMIT 1').fetchone()
        if row is None:raise prior.Missing('NO_DATA:external_checkpoint')
        seq,raw=row; p=json.loads(raw)
        need(type(p) is dict and seal(p)==raw and set(p)=={'stream','policy','seq','tip','chain','config','last'},'external_checkpoint_schema')
        need(p['stream']==self.trust.stream and p['policy']==self.policy and p['seq']==seq,'external_checkpoint_scope')
        self.validate_config(p['config'])
        return p

    @contextmanager
    def transaction(self):
        # Order: external anchor lock then local journal lock. All compliant
        # reads/configuration/lifecycle operations share this serialization.
        # On failure after anchor commit, no rollback of trusted anchor.
        with closing(connect_existing(self.anchor_path)) as a:
            a.execute('BEGIN IMMEDIATE')
            try:
                with closing(connect_existing(self.path)) as c:
                    c.execute('BEGIN IMMEDIATE')
                    try:
                        x=self.replay(c)
                        if x['point']!=self.anchor_point(a):
                            raise prior.Held('HOLD:external_checkpoint_mismatch')
                        yield a,c,x
                    finally:
                        if c.in_transaction:c.rollback()
            finally:
                if a.in_transaction:a.rollback()

    def snapshot(self):
        with self.transaction() as (_,_,x):
            return frozen(dict(state=x['state'],point=x['point']))

    def request(self,op,data,at,ttl=100):
        with self.transaction() as (_,_,x):
            pt=x['point'];need(type(op) is str and op in ROLES,'unknown_operation')
            raw=seal(dict(policy=self.policy,stream=self.trust.stream,parent=pt['tip'],chain=pt['chain'],config=digest(pt['config']),op=op,role=ROLES[op],data=data,at=at,expires=at+ttl))
            return raw,self.tag(ROLES[op],raw)

    def submit(self,raw,sig,now,*,_fixture_interrupt=False):
        with self.transaction() as (a,c,x):
            pt=x['point']; seq=pt['seq']+1;ref=H(raw)
            ac=self.tag('executor',seal([self.policy,self.trust.stream,seq,ref,now,pt['chain']]))
            self.apply_row(x,seq,ref,raw,sig,now,ac,live=True)
            c.execute('INSERT INTO events VALUES(?,?,?,?,?,?)',(seq,ref,raw,sig,now,ac))
            a.execute('INSERT INTO points VALUES(?,?)',(seq,seal(pt)))
            a.commit() # external monotonic checkpoint FIRST
            if _fixture_interrupt:raise prior.Held('HOLD:injected_interruption_after_external_commit')
            c.commit() # any interruption before this leaves HOLD on reopen
            return frozen(x['state'])

    def send(self,op,data,at,ttl=100):
        return self.submit(*self.request(op,data,at,ttl),at)

    def observation(self,at):
        # Existing R33 observation constructor; no second implementation.
        return prior.Journal.observation(self,at)

    def checked_read(self,root,mode,origin,*,lease=None):
        with self.transaction() as (_,_,x):
            s=x['state'];cfg=x['point']['config'];epoch=digest(cfg)
            if lease is not None:
                need(s['phase'] in ('ACTIVE','FADE') and lease in s['leases'],'old_activity_closed')
                need(x['leases'][lease]==epoch,'stale_lease_epoch')
                reader=self.old_reader
            else:
                need(s['phase'] in ('OBSERVED','GRAVE') and s['successor_selected'] is True,'successor_not_selected')
                reader=self.reader
            need(type(mode) is str and mode in MODES[cfg['context']],'read_context_mismatch')
            # Revocation is always from the authenticated persisted configuration.
            reader.guard(origin,tuple(cfg['revoked']))
            if lease is None:
                need(x['observation']==epoch,'HOLD:stale_observation_epoch')
            # The full view materialization occurs before either lock is released.
            if lease is not None: value=reader.read(reader.catalog[root,mode])
            else:value=reader.view(root,mode)
            return value

    def old_read(self,lease,root,mode,origin):
        need(type(lease) is str and bool(lease),'lease_identity')
        return self.checked_read(root,mode,origin,lease=lease)

    def successor_read(self,root,mode,origin):
        return self.checked_read(root,mode,origin)

    def export(self):
        with self.transaction() as (_,c,_):
            return [dict(seq=n,ref=r,body=json.loads(b),signature=s,accepted=t,acceptance=ac) for n,r,b,s,t,ac in c.execute('SELECT * FROM events ORDER BY seq')]
