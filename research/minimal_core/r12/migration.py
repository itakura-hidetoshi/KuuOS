"""R12 checkpoint migration rehearsal, old R2 -> R11 scope successor.

Separate databases and distinct policy domains. A validated old snapshot is
archived exactly, including old signatures and pending receipts. Only accepted
receipts and observed late-host contradictions receive new-domain signatures.
A migration signature and independently supplied snapshot hash are required.
No production cutover, external freeze proof, host invocation or key exposure.
"""
from __future__ import annotations
from contextlib import closing
from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path
import hmac,json,sqlite3,sys

ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r11_scope'))
import durable_core_successor as new
import durable_core as old
from minimal_core import Scope,Receipt,ROLES,canonical,digest,Conflict,Missing

POLICY=digest(['r12-r2-migration-rehearsal-v1',old.POLICY_HASH,new.POLICY_HASH,
    sha256(Path(__file__).read_bytes()).hexdigest()])
TABLES={
    'meta':('k','v'),
    'scopes':('id','mission','body'),
    'receipts':('ref','scope','kind','issuer','parent','body','tag'),
    'revoked':('issuer','at_ms'),
    'accepted':('seq','scope','ref','parent','at_ms','reason'),
    'reservations':('nonce','invocation','scope','ref'),
    'attempts':('seq','scope','expected_tip','ref','observed_tip','status','reason','at_ms','prev_hash','entry_hash'),
}
ORDER=tuple(TABLES)
class MigrationError(RuntimeError):pass

def need(ok,label):
    if not ok:raise MigrationError(label)

def fingerprint(keys):
    need(set(keys)==set(ROLES.values()) and all(type(x) is bytes and len(x)>=32 for x in keys.values())
        and len(set(keys.values()))==len(keys),'role_keyring')
    return digest(sorted((r,sha256(k).hexdigest()) for r,k in keys.items()))

def check_keys(old_keys,new_keys,migration_key):
    fingerprint(old_keys);fingerprint(new_keys)
    need(type(migration_key) is bytes and len(migration_key)>=32,'migration_key_required')
    need(not(set(old_keys.values())&set(new_keys.values())) and migration_key not in set(old_keys.values())|set(new_keys.values()),'key_domains_not_distinct')

def read_rows(c,table):
    cols=TABLES[table]
    actual=tuple(x[1] for x in c.execute('PRAGMA table_info('+table+')'))
    need(actual==cols,'legacy_schema:'+table)
    rows=[]
    for row in c.execute('SELECT '+','.join(cols)+' FROM '+table+' ORDER BY '+cols[0]):
        z=list(row)
        if table=='receipts':
            need(type(z[5]) is bytes,'legacy_body_type')
            z[5]=z[5].hex()
        rows.append(z)
    return rows

def table_image(c):
    return {t:read_rows(c,t) for t in ORDER}

def decode_row(table,row):
    need(type(row) is list and len(row)==len(TABLES[table]),'archive_row_schema:'+table)
    r=list(row)
    if table=='receipts':
        try:r[5]=bytes.fromhex(r[5])
        except (ValueError,TypeError) as e:raise MigrationError('archive_receipt_body') from e
        need(r[5].hex()==row[5],'archive_receipt_body_canonical')
    return r

def insert_rows(c,table,rows):
    c.executemany('INSERT INTO '+table+'('+','.join(TABLES[table])+') VALUES ('+
        ','.join('?' for _ in TABLES[table])+')',[decode_row(table,r) for r in rows])

def old_verifier(keys):
    # Original read-only replay functions on a supplied consistent snapshot.
    # No original database is opened for mutation by this helper.
    d=object.__new__(old.DurableCore);d._keys=dict(keys)
    return d

def view_packet(v):
    return dict(tip=v.tip,history=list(v.history),debts=sorted(v.debts),
        counterevidence=sorted(v.counterevidence),terminal_no_effect=v.terminal_no_effect,
        conflicting_host_refs=list(v.conflicting_host_refs))

def audit_old(c,keys):
    d=old_verifier(keys)
    need(c.execute('PRAGMA integrity_check').fetchone()[0]=='ok','legacy_integrity_check')
    need(not c.execute('PRAGMA foreign_key_check').fetchall(),'legacy_foreign_keys')
    img=table_image(c)
    need(dict(img['meta'])=={'policy':old.POLICY_HASH,'keyring':fingerprint(keys)},'legacy_policy_or_keyring')
    scopes={}
    for sid,mission,body in img['scopes']:
        s=Scope(*json.loads(body))
        need(old.DurableCore._scope_body(s)==body and digest(json.loads(body))==sid and s.mission==mission,'legacy_scope_identity')
        scopes[sid]=s
    need(len({x.mission for x in scopes.values()})==len(scopes),'legacy_scope_uniqueness')
    for row in img['receipts']:
        e=d._load(c,row[0])
        need(e is not None and e.receipt.ref==row[0],'legacy_receipt_missing')
    attempts=d._checked_attempts(c)
    for i,a in enumerate(attempts):
        need(a['scope'] in scopes and type(a['at_ms']) is int and a['at_ms']>=0
            and (i==0 or attempts[i-1]['at_ms']<=a['at_ms']),'legacy_attempt_scope_or_time')
    need(all(type(x[1]) is int and x[1]>=0 and x[0] in keys for x in img['revoked']),'legacy_revocation')
    views={}
    for sid,s in scopes.items():
        core,_,_,terminal,_=d._reconstruct(c,s,sid)
        views[sid]=view_packet(d._obstructed_view(c,sid,core,terminal))
    accepted={r[2] for r in img['accepted']}
    conflicts={r for v in views.values() for r in v['conflicting_host_refs']}
    keep=accepted|conflicts
    refs={r[0] for r in img['receipts']}
    need(keep<=refs,'legacy_retained_receipt_missing')
    return dict(tables=img,views=views,retained_refs=sorted(keep),archived_only_refs=sorted(refs-keep),
        attempt_tip=attempts[-1]['entry_hash'] if attempts else 'genesis')

def audit_archive(image,keys):
    need(type(image) is dict and set(image)=={'tables','views','retained_refs','archived_only_refs','attempt_tip'},'archive_schema')
    need(set(image['tables'])==set(ORDER),'archive_table_set')
    with closing(sqlite3.connect(':memory:')) as c:
        c.row_factory=sqlite3.Row
        c.execute('PRAGMA foreign_keys=ON')
        c.executescript(old.SCHEMA)
        for t in ORDER:insert_rows(c,t,image['tables'][t])
        result=audit_old(c,keys)
    need(canonical(result)==canonical(image),'archive_exact_replay_image')
    return result

def source_image(path,keys):
    path=Path(path).resolve(strict=True)
    need(path.is_file(),'legacy_store_not_file')
    # URI mode=ro also prevents creation of a missing legacy store.
    with closing(sqlite3.connect(path.as_uri()+'?mode=ro',uri=True,isolation_level=None,timeout=30)) as c:
        c.row_factory=sqlite3.Row;c.execute('PRAGMA query_only=ON');c.execute('BEGIN')
        return audit_old(c,keys)

@dataclass(frozen=True)
class MigrationEnvelope:
    body:bytes
    tag:str

def tag(key,raw):
    return hmac.new(key,canonical([POLICY,sha256(raw).hexdigest()]),sha256).hexdigest()

def prepare(path,old_keys,new_keys,migration_key):
    """Return a signed rehearsal packet, not a live cutover authorization."""
    check_keys(old_keys,new_keys,migration_key)
    image=source_image(path,old_keys)
    body=canonical(dict(version='r12_checkpoint_migration_v1',policy=POLICY,
        old_policy=old.POLICY_HASH,new_policy=new.POLICY_HASH,
        old_keyring=fingerprint(old_keys),new_keyring=fingerprint(new_keys),
        checkpoint=digest(image),archive=image,
        source_frozen=False,production_cutover=False,execution_permission=False,authority_granted=False))
    return MigrationEnvelope(body,tag(migration_key,body))

def authenticate(env,expected_checkpoint,old_keys,new_keys,migration_key):
    check_keys(old_keys,new_keys,migration_key)
    need(type(env) is MigrationEnvelope and type(env.body) is bytes and type(env.tag) is str,'migration_envelope')
    need(hmac.compare_digest(tag(migration_key,env.body),env.tag),'migration_signature')
    try:p=json.loads(env.body)
    except (ValueError,TypeError,UnicodeError) as e:raise MigrationError('migration_json') from e
    need(canonical(p)==env.body and set(p)=={'version','policy','old_policy','new_policy','old_keyring','new_keyring',
        'checkpoint','archive','source_frozen','production_cutover','execution_permission','authority_granted'},'migration_packet')
    need(p['version']=='r12_checkpoint_migration_v1' and p['policy']==POLICY and p['old_policy']==old.POLICY_HASH
        and p['new_policy']==new.POLICY_HASH and p['old_keyring']==fingerprint(old_keys) and p['new_keyring']==fingerprint(new_keys),'migration_domain')
    need(all(p[k] is False for k in ('source_frozen','production_cutover','execution_permission','authority_granted')),'migration_authority')
    need(type(expected_checkpoint) is str and p['checkpoint']==expected_checkpoint==digest(p['archive']),'migration_checkpoint_mismatch')
    audit_archive(p['archive'],old_keys)
    return p

def _new_receipt_rows(image,new_keys):
    scopes={r[0]:Scope(*json.loads(r[2])) for r in image['tables']['scopes']}
    keep=set(image['retained_refs']);rows=[]
    for row in image['tables']['receipts']:
        if row[0] not in keep:continue
        ref,sid,kind,issuer,parent,body,old_tag=row
        rec=Receipt(kind,issuer,scopes[sid],parent,bytes.fromhex(body))
        need(rec.ref==ref,'migration_receipt_ref')
        rows.append([ref,sid,kind,issuer,parent,body,new.sign(rec,new_keys[issuer]).tag])
    return rows

def _verify_target(c,core,p,new_keys,*,pristine=False):
    img=p['archive']
    need(c.execute('PRAGMA integrity_check').fetchone()[0]=='ok' and not c.execute('PRAGMA foreign_key_check').fetchall(),'target_integrity')
    need(dict(read_rows(c,'meta'))=={'policy':new.POLICY_HASH,'keyring':fingerprint(new_keys)},'target_policy')
    for t in ('scopes','revoked','accepted','reservations','attempts'):
        actual={r[0]:r for r in read_rows(c,t)}
        initial={r[0]:r for r in img['tables'][t]}
        need(all(actual.get(k)==v for k,v in initial.items()),'target_legacy_prefix:'+t)
        if pristine:need(actual==initial,'target_initial_rows:'+t)
    actual={r[0]:r for r in read_rows(c,'receipts')}
    retained={r[0]:r for r in _new_receipt_rows(img,new_keys)}
    need(all(actual.get(k)==v for k,v in retained.items()),'target_receipt_reissue_image')
    if pristine:need(actual==retained,'target_pending_receipt_activated')
    for r in actual:need(core._load(c,r) is not None,'target_receipt_replay')
    views={}
    for sid,mission,body in read_rows(c,'scopes'):
        s=Scope(*json.loads(body));need(core._sid(c,s)==sid and s.mission==mission,'target_scope')
        cc,_,_,term,_=core._reconstruct(c,s,sid)
        v=core._obstructed_view(c,sid,cc,term);views[sid]=view_packet(v)
    if pristine:need(views==img['views'],'target_initial_view_image')
    # A late contradiction may extend the view after migration; history prefix
    # and previous obligations remain visible. No equality of future views.
    return views

def _archive_table(c):
    c.execute('CREATE TABLE IF NOT EXISTS migration_checkpoint(id INTEGER PRIMARY KEY CHECK(id=1),checkpoint TEXT UNIQUE NOT NULL,body BLOB NOT NULL,tag TEXT NOT NULL)')
    for verb in ('UPDATE','DELETE'):
        c.execute('CREATE TRIGGER IF NOT EXISTS migration_no_'+verb.lower()+' BEFORE '+verb+' ON migration_checkpoint BEGIN SELECT RAISE(ABORT,\'append_only\'); END')

def import_checkpoint(core,env,expected_checkpoint,old_keys,new_keys,migration_key):
    """Atomic import into an empty successor-policy store. Exact replay is
    read-only. No authority to activate a separate production database."""
    p=authenticate(env,expected_checkpoint,old_keys,new_keys,migration_key)
    with core._tx() as c:
        _archive_table(c)
        row=c.execute('SELECT checkpoint,body,tag FROM migration_checkpoint WHERE id=1').fetchone()
        if row is not None:
            need(tuple(row)==(expected_checkpoint,env.body,env.tag),'different_checkpoint_already_imported')
            _verify_target(c,core,p,new_keys)
            return dict(status='REPLAYED_NO_EFFECT',checkpoint=expected_checkpoint,execution_permission=False,authority_granted=False)
        for t in ORDER[1:]+('successions','succession_attempts'):
            need(c.execute('SELECT count(*) FROM '+t).fetchone()[0]==0,'target_not_empty:'+t)
        img=p['archive']
        for t in ORDER[1:]:
            rows=_new_receipt_rows(img,new_keys) if t=='receipts' else img['tables'][t]
            insert_rows(c,t,rows)
        _verify_target(c,core,p,new_keys,pristine=True)
        c.execute('INSERT INTO migration_checkpoint VALUES(1,?,?,?)',(expected_checkpoint,env.body,env.tag))
        return dict(status='CHECKPOINT_IMPORTED_NO_DISPATCH',checkpoint=expected_checkpoint,
            scopes=len(img['views']),retained_receipts=len(img['retained_refs']),archive_only_receipts=len(img['archived_only_refs']),
            accepted=len(img['tables']['accepted']),reservations=len(img['tables']['reservations']),
            attempts=len(img['tables']['attempts']),execution_permission=False,authority_granted=False)

def audit_migration(core,expected_checkpoint,old_keys,new_keys,migration_key):
    with core._connection() as c:
        c.execute('BEGIN')
        need(c.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='migration_checkpoint'").fetchone() is not None,'migration_checkpoint_missing')
        row=c.execute('SELECT checkpoint,body,tag FROM migration_checkpoint WHERE id=1').fetchone()
        need(row is not None and row[0]==expected_checkpoint,'migration_checkpoint_missing')
        p=authenticate(MigrationEnvelope(row[1],row[2]),expected_checkpoint,old_keys,new_keys,migration_key)
        views=_verify_target(c,core,p,new_keys)
        return dict(status='RUNTIME_CHECK_PASSED',checkpoint=expected_checkpoint,archived=p['archive'],views=views,
            source_cutover_certified=False,execution_permission=False,authority_granted=False)
