"""R34 scoped bridge: R22 authenticated historical replay + R33 R3 archival gate.

R22's existing pure replay and SQLite journal schema are reused. The four
R22 terminal journals may be copied into disposable research databases for
read-only, locked reconciliation. This does NOT reconstruct R33 R1 or
certify R33 R2, admit old actions, establish an external monotonic authority,
or give any right to execute a successor.
"""
from contextlib import closing, contextmanager
from pathlib import Path
import json, sqlite3, sys

BASE = Path(__file__).resolve().parent.parent
for sub in ('r22_r2','r22','r3','r23','r33_r3'):
    sys.path.insert(0,str(BASE/sub))
import run_common as r22
import lifecycle_common as core
import memory_image as codec
from bound_archive import Archive, Gate, Point, Missing, need, sha, git_blob

R23_EVIDENCE='evidence/r23/independent-ci-47580801634-job-145864556067.json'
R23_PIN='603453a8fd2e7c673a9815a95665d4c85b7499a9'
R22_PIN='2724d61bf605936d6fed48715a5c9215791dc265'
OLD_LABELS={'r18-initial':'initial','r18-independent':'independent','r21':'r21'}
NEW_LABELS=('r22-first-g3','r22-first-g4','r22-independent-g3','r22-independent-g4')

def replay_record(rec):
    # Existing R22 function validates the signed receipts, accepted-at
    # authentication, transition images, exact archive bytes and terminal tip.
    result=r22.restore(rec)
    need(result['state']['phase']=='GRAVE' and
         result['state']['successor_selected'] is True and
         result['admission_allowed'] is False,'historical_read_boundary')
    return result

def archive_rows(raw):
    return [(x['seq'],x['ref'],core.seal(x['body']),x['tag'],
             x['accepted_at'],x['acceptance_tag'])
            for x in map(json.loads,raw.splitlines())]

def rows_image(rows):
    return b''.join(core.seal(dict(seq=n,ref=ref,body=json.loads(raw),
                    tag=sig,accepted_at=at,acceptance_tag=ac))+b'\n'
                    for n,ref,raw,sig,at,ac in rows)

class AuthenticatedArchive:
    def __init__(self,repo,r21_artifact,r23_artifact):
        repo=Path(repo)
        need(git_blob(Path(core.__file__).read_bytes())==R22_PIN,'r22_engine_pin')
        prior=(repo/'research/minimal_core'/R23_EVIDENCE).read_bytes()
        need(git_blob(prior)==R23_PIN,'r23_evidence_pin')
        self.archive=Archive(r23_artifact,codec,prior)
        _,historical,_=r22.inputs(repo,Path(r21_artifact))
        records={}
        for label,prior_label in OLD_LABELS.items():
            rec=historical[prior_label]
            need(self.archive.restore(label+'/journal')==rec['raw'] and
                 json.loads(self.archive.restore(label+'/basis'))==rec['basis'] and
                 json.loads(self.archive.restore(label+'/memorial'))==rec['memorial'],
                 'r21_r23_archive_binding:'+label)
            records[label]=rec
        for label in NEW_LABELS:
            b=json.loads(self.archive.restore(label+'/basis'))
            raw=self.archive.restore(label+'/journal')
            generation=int(label[-1])
            need(b['generation']==generation,'generation_binding')
            tip,successor,memorial_sha=self.archive.terminal(label)
            mraw=self.archive.restore(label+'/memorial')
            need(b['successor_head']==successor and sha(mraw)==memorial_sha,'terminal_binding')
            records[label]=dict(mode='new',basis=b,policy=core.policy_for(b),
                keyprefix='r22 fixture generation '+str(generation)+' ',
                raw=raw,tip=tip,memorial=json.loads(mraw),
                archive_sha256=self.archive.inventory()[label+'/journal']['sha256'],
                rows=len(raw.splitlines()))
        self.records=records
        self.states={}
        for label,rec in records.items():
            result=replay_record(rec)
            tip,successor,memorial=self.archive.terminal(label)
            need((result['tip'],rec['basis']['successor_head'],
                  sha(self.archive.restore(label+'/memorial')))==
                 (tip,successor,memorial),'authenticated_terminal:'+label)
            self.states[label]=core.seal(result['state'])
        need(len(self.states)==7 and sum(x['rows'] for x in records.values())==92,
             'authenticated_history_domain')

def provision_research_copy(path,rec):
    """Explicit disposable fixture import; no historical admission or submit."""
    path=Path(path)
    need(rec['mode']=='new' and not path.exists(),'fixture_copy_only')
    result=replay_record(rec)
    ledger=core.Ledger(path,rec['basis'],r22.keys(rec['keyprefix']),
                       lambda:0,expected_basis=core.h(core.seal(rec['basis'])))
    with ledger.tx() as c:
        need(not c.execute('SELECT 1 FROM journal').fetchall(),'fixture_not_empty')
        c.executemany('INSERT INTO journal VALUES(?,?,?,?,?,?)',archive_rows(rec['raw']))
        s,tip,_,_=ledger.replay(c)
        need(s==result['state'] and tip==rec['tip'],'fixture_import_binding')
    # The Ledger object (including its admission API) is never returned.
    return path

class TerminalReadBoundary:
    """Read only. The externally supplied point remains a trust assumption.

    For R22 durable copies, exact authenticated journal replay, archive read
    materialization and final point check all occur under one SQLite write-
    exclusion lock. No guarantee about delivery after lock release is made.
    """
    def __init__(self,auth,paths,point_provider):
        need(set(paths)==set(NEW_LABELS),'durable_copy_domain')
        paths={k:Path(v).resolve() for k,v in paths.items()}
        need(len(set(paths.values()))==len(paths),'distinct_copy_paths')
        self.auth=auth;self.paths=paths;self.provider=point_provider

    @contextmanager
    def checked(self,point,key):
        need(type(point) is Point,'point_schema')
        self.auth.archive.binding(key) # NO_DATA for synthetic comparison words
        label=point.stream
        need(key.split('/')[0]==label,'stream_binding')
        if label not in self.auth.records:raise Missing('NO_DATA:unknown_stream')
        rec=self.auth.records[label]
        gate=Gate(self.auth.archive,lambda:self.provider(label))
        if label in OLD_LABELS:
            result=replay_record(rec)
            need(core.seal(result['state'])==self.auth.states[label],'history_state_changed')
            yield gate
            return
        path=self.paths[label]
        if not path.is_file():raise Missing('NO_DATA:durable_copy_missing')
        # mode=rw must not provision an empty database after a missing read.
        with closing(sqlite3.connect(path.as_uri()+'?mode=rw',uri=True,
                                     isolation_level=None,timeout=15)) as c:
            c.execute('PRAGMA synchronous=FULL')
            c.execute('BEGIN IMMEDIATE')
            try:
                b=rec['basis'];keys=r22.keys(rec['keyprefix'])
                expected_meta=dict(policy=rec['policy'],basis=core.h(core.seal(b)),
                    keyring=core.h(core.seal(sorted([k,core.h(v)] for k,v in keys.items()))))
                need(dict(c.execute('SELECT k,v FROM meta'))==expected_meta,'durable_meta_scope')
                rows=c.execute('SELECT seq,ref,body,tag,accepted_at,acceptance_tag FROM journal ORDER BY seq').fetchall()
                s,tip,_,_=core.replay_rows(b,core.profile_for(b,'new'),
                    rec['policy'],keys,rows,rec['tip'])
                need(tip==rec['tip'] and core.seal(s)==self.auth.states[label] and
                     s['phase']=='GRAVE','durable_terminal_state')
                need(rows_image(rows)==rec['raw'],'durable_archive_image')
                yield gate
            finally:
                if c.in_transaction:c.rollback()

    def revalidate(self,point,key):
        with self.checked(point,key) as gate:
            return gate.revalidate(point,key)

    def read(self,point,key,evidence):
        with self.checked(point,key) as gate:
            return gate.read(point,key,evidence)
