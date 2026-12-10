"""R35 research fixture: a retained process witness and append-only projection.

Reuse R34's locked authenticated archival reads and R33 R3 Point/ReadEvidence.
Only the external process owns the monotone configuration history. Its state
is intentionally volatile: loss/rollback of that trust domain is NOT solved.
The SQLite projection is not an issuer. No production key, action, old
ingress, actual retirement or post-unlock delivery guarantee is provided.
"""
from contextlib import closing, contextmanager
from dataclasses import dataclass
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
from threading import Lock
import json, os, sqlite3, sys

BASE=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(BASE/'r34'))
from terminal_read import TerminalReadBoundary
from bound_archive import Point, ReadEvidence, Held, Missing, Conflict, need, seal, sha, digest

CONTEXTS=frozenset(('all','memorial','profile'))
VERSION='r35_retained_process_witness_v1'

@dataclass(frozen=True)
class Domain:
    identity: str
    labels: tuple
    nodes: tuple
    def genesis(self):
        return seal(dict(version=VERSION,domain=self.identity,generation=0,
            parent=None,contexts={k:'all' for k in self.labels},revoked=[]))

def domain_for(archive):
    labels=tuple(sorted({k.split('/')[0] for k in archive.inventory()}))
    nodes=tuple(sorted(archive.graph()))
    bindings={k:archive.binding(k).identity for k in sorted(archive.inventory())}
    identity=digest([VERSION,{k:archive.terminal(k) for k in labels},bindings,
                     archive.graph()])
    return Domain(identity,labels,nodes)

def decode(raw,domain):
    need(type(raw) is bytes,'checkpoint_bytes')
    q=json.loads(raw)
    need(type(q) is dict and set(q)=={'version','domain','generation','parent','contexts','revoked'}
         and seal(q)==raw,'checkpoint_schema')
    need(q['version']==VERSION and q['domain']==domain.identity,'checkpoint_domain')
    need(type(q['generation']) is int and q['generation']>=0,'checkpoint_generation')
    c=q['contexts']; rev=q['revoked']
    need(type(c) is dict and set(c)==set(domain.labels) and
         all(type(v) is str and v in CONTEXTS for v in c.values()),'checkpoint_context')
    need(type(rev) is list and all(type(v) is str for v in rev) and
         rev==sorted(set(rev)),'revocation_schema')
    if not set(rev)<=set(domain.nodes):raise Missing('NO_DATA:unknown_revocation')
    return q

def successor(domain,raw,contexts,revoked):
    prev=decode(raw,domain)
    nxt=seal(dict(version=VERSION,domain=domain.identity,
        generation=prev['generation']+1,parent=sha(raw),
        contexts=contexts,revoked=revoked))
    q=decode(nxt,domain)
    need(set(prev['revoked'])<=set(q['revoked']),'revocation_relaxation')
    need((prev['contexts'],prev['revoked'])!=(q['contexts'],q['revoked']),
         'configuration_no_change')
    return nxt

def validate_history(domain,history):
    need(type(history) is tuple and bool(history),'checkpoint_history')
    need(history[0]==domain.genesis(),'checkpoint_genesis')
    for old,new in zip(history,history[1:]):
        q=decode(new,domain)
        need(successor(domain,old,q['contexts'],q['revoked'])==new,
             'checkpoint_chain')
    return decode(history[-1],domain)

def _serve(domain,read_pipe,write_pipe):
    # Single owner of the trusted history. No filesystem rollback/reload API.
    rows=[domain.genesis()]; active=None; counter=0; running=True
    try:
        while running:
            for pipe in wait((read_pipe,write_pipe)):
                try:op,args=pipe.recv()
                except EOFError:return
                try:
                    if pipe is read_pipe:
                        if op=='pin':
                            if active is not None:raise Held('HOLD:read_pin_active')
                            counter+=1;active=counter
                            answer=(active,tuple(rows))
                        elif op=='release':
                            need(active is not None and args==(active,),'read_pin_identity')
                            active=None;answer=None
                        else:raise Conflict('read_channel_operation')
                    else:
                        if op=='advance':
                            if active is not None:raise Held('HOLD:read_pin_active')
                            expected,contexts,revoked=args
                            if expected!=sha(rows[-1]):raise Held('HOLD:stale_witness_tip')
                            rows.append(successor(domain,rows[-1],contexts,revoked))
                            answer=sha(rows[-1])
                        elif op=='stop':
                            need(not args,'stop_schema');answer=None;running=False
                        else:raise Conflict('write_channel_operation')
                    pipe.send(('ok',answer))
                except (ValueError,TypeError,KeyError) as ex:
                    code='held' if isinstance(ex,Held) else 'missing' if isinstance(ex,Missing) else 'conflict'
                    pipe.send((code,str(ex)))
                if not running:break
    finally:
        read_pipe.close();write_pipe.close()

class _RPC:
    def __init__(self,pipe):
        self.pipe=pipe;self.lock=Lock();self.closed=False
    def call(self,op,*args):
        with self.lock:
            if self.closed:raise Missing('NO_DATA:external_witness')
            try:
                self.pipe.send((op,args))
                if not self.pipe.poll(15):
                    self.pipe.close();self.closed=True
                    raise Missing('NO_DATA:external_witness_timeout')
                status,payload=self.pipe.recv()
            except (EOFError,BrokenPipeError,OSError) as ex:
                self.closed=True
                self.pipe.close()
                raise Missing('NO_DATA:external_witness') from ex
            if status=='ok':return payload
            raise {'held':Held,'missing':Missing,'conflict':Conflict}[status](payload)
    def close(self):
        with self.lock:
            self.closed=True;self.pipe.close()

class Reader:
    def __init__(self,pipe):
        self._rpc=_RPC(pipe)
    @contextmanager
    def pin(self):
        token,history=self._rpc.call('pin')
        try:yield history
        finally:self._rpc.call('release',token)

class Writer:
    def __init__(self,pipe):
        self._rpc=_RPC(pipe)
    def advance(self,expected,contexts,revoked):
        return self._rpc.call('advance',expected,contexts,revoked)

class ProcessWitness:
    """Explicit fixture provisioning, NOT restart recovery or real authority.

    A spawned OS process keeps state independent of the disposable SQLite
    files. Reader and configuration writer use distinct protocol channels.
    Trust in the witness process and its IPC endpoints is an assumption.
    """
    def __init__(self,domain):
        ctx=get_context('spawn')
        r,rs=ctx.Pipe();w,ws=ctx.Pipe()
        self.reader=Reader(r);self.writer=Writer(w)
        self.process=ctx.Process(target=_serve,args=(domain,rs,ws),daemon=True)
        self.process.start();rs.close();ws.close()
    def close(self):
        try:
            if self.process.is_alive():
                try:self.writer._rpc.call('stop')
                except Missing:pass
            self.process.join(5)
            if self.process.is_alive():
                self.process.terminate();self.process.join(5)
        finally:
            self.reader._rpc.close();self.writer._rpc.close()
    def __enter__(self):return self
    def __exit__(self,*args):self.close()

class Projection:
    """Untrusted durable mirror; exact prefix recovery, never reset on read."""
    def __init__(self,path,domain):
        self.path=Path(path).resolve();self.domain=domain
    @classmethod
    def provision(cls,path,domain):
        x=cls(path,domain)
        with x.path.open('xb'):pass
        with closing(sqlite3.connect(x.path)) as c:
            c.execute('PRAGMA synchronous=FULL')
            c.execute('CREATE TABLE epochs(seq INTEGER PRIMARY KEY,raw BLOB NOT NULL,tip TEXT UNIQUE NOT NULL)')
            for verb in ('UPDATE','DELETE'):
                c.execute('CREATE TRIGGER no_'+verb.lower()+'_epochs BEFORE '+verb+
                          " ON epochs BEGIN SELECT RAISE(ABORT,'append_only'); END")
            raw=domain.genesis()
            c.execute('INSERT INTO epochs VALUES(?,?,?)',(0,raw,sha(raw)));c.commit()
        return x
    @contextmanager
    def tx(self):
        if not self.path.is_file():raise Missing('NO_DATA:projection_missing')
        with closing(sqlite3.connect(self.path.as_uri()+'?mode=rw',uri=True,
                                     isolation_level=None,timeout=15)) as c:
            c.execute('PRAGMA synchronous=FULL');c.execute('BEGIN IMMEDIATE')
            try:yield c
            finally:
                if c.in_transaction:c.rollback()
    def rows(self,c):
        rows=c.execute('SELECT seq,raw,tip FROM epochs ORDER BY seq').fetchall()
        need(all(n==i and type(raw) is bytes and sha(raw)==tip
                 for i,(n,raw,tip) in enumerate(rows)),'projection_row')
        history=tuple(raw for _,raw,_ in rows)
        validate_history(self.domain,history)
        return history
    def exact(self,c,history):
        validate_history(self.domain,history)
        if self.rows(c)!=history:raise Held('HOLD:projection_witness_mismatch')
    def synchronize(self,reader):
        with reader.pin() as history:
            validate_history(self.domain,history)
            with self.tx() as c:
                local=self.rows(c)
                if len(local)>len(history) or local!=history[:len(local)]:
                    raise Held('HOLD:projection_not_witness_prefix')
                for n,raw in enumerate(history[len(local):],len(local)):
                    c.execute('INSERT INTO epochs VALUES(?,?,?)',(n,raw,sha(raw)))
                self.exact(c,history);c.commit()
                return len(history)-len(local)

@dataclass(frozen=True)
class EpochEvidence:
    checkpoint: str
    inner: ReadEvidence

class ReadBoundary:
    """Only current witness-derived Points. R34 handles the terminal ledger.

    Lock order: process read pin -> SQLite projection -> R34 terminal ledger.
    Configuration cannot advance during materialization. Returned bytes
    cannot be recalled or guaranteed delivered before later revocation.
    """
    def __init__(self,auth,paths,projection,reader):
        need(projection.domain==domain_for(auth.archive),'projection_domain')
        for path in paths.values():
            p=Path(path).resolve()
            need(p!=projection.path and not (p.is_file() and projection.path.is_file()
                 and os.path.samefile(p,projection.path)),'projection_terminal_alias')
        self.auth=auth;self.paths=paths;self.projection=projection;self.reader=reader
    @contextmanager
    def _current(self,key):
        self.auth.archive.binding(key) # no caller-supplied origin
        label=key.split('/')[0]
        with self.reader.pin() as history:
            q=validate_history(self.projection.domain,history)
            with self.projection.tx() as c:
                self.projection.exact(c,history)
                tip,successor_id,memorial=self.auth.archive.terminal(label)
                point=Point(label,tip,'GRAVE',successor_id,memorial,
                            q['generation'],q['contexts'][label],tuple(q['revoked']))
                boundary=TerminalReadBoundary(self.auth,self.paths,
                            lambda k:point if k==label else None)
                yield sha(history[-1]),point,boundary
    def revalidate(self,key):
        with self._current(key) as (epoch,point,boundary):
            return EpochEvidence(epoch,boundary.revalidate(point,key))
    def read(self,key,evidence):
        with self._current(key) as (epoch,point,boundary):
            if type(evidence) is not EpochEvidence or evidence.checkpoint!=epoch:
                raise Held('HOLD:stale_checkpoint_evidence')
            return boundary.read(point,key,evidence.inner)
