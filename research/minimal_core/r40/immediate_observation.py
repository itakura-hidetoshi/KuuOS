"""R40 immediate observation within the existing R39 scope.

No new issuer, admission boundary or retained trust layer. This operation
is deliberately distinct from an externally timed two-pass evidence read.
The R39 stream traversal and the R34/R33 terminal gate remain unchanged.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
import sqlite3,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r39'))
from stream_read import StreamRead
from shared_read import Bundle,check_bundle,check_keys,refusal,need
from bound_archive import ReadEvidence

@dataclass(frozen=True)
class _RootObservation:
    evidence: ReadEvidence
    raw: object
    read_refusal: object

class _ImmediateGate:
    def __init__(self,gate):self.gate=gate
    def revalidate(self,point,key):
        evidence=self.gate.revalidate(point,key)
        # Do not replace Gate.read by a bare restore. It must revalidate
        # the exact bound evidence and perform its final point check.
        try:return _RootObservation(evidence,self.gate.read(point,key,evidence),None)
        except (ValueError,sqlite3.DatabaseError) as ex:
            return _RootObservation(evidence,None,refusal(key,ex))

class _ImmediateTerminal:
    def __init__(self,boundary):self.boundary=boundary
    @contextmanager
    def checked(self,point,key):
        with self.boundary.checked(point,key) as gate:
            yield _ImmediateGate(gate)

class _Traversal:
    """Only adapt root evaluation; reuse the exact R39 grouping and order."""
    def __init__(self,stream):self.stream=stream
    def _root(self,key,q):
        point,boundary=self.stream._root(key,q)
        return point,_ImmediateTerminal(boundary)

def observe_now(stream,keys):
    """Return (bundle, revalidation refusals, read bytes, read refusals).

    All materialization occurs under one existing shared scope, with one
    checked terminal context per encountered stream. Results are scoped
    observations, not authorization for later delivery. A returned bundle
    must still be checked by StreamRead.read if it is used subsequently.

    Equivalence to two-pass evaluation is only claimed for tested stable
    inputs. Common-scope failure or stream-transaction exit failure can
    change evaluation order/availability. No blanket route retirement.
    """
    need(type(stream) is StreamRead,'stream_type')
    check_keys(keys)
    with stream._scope() as (scope,q):
        # R39 _collect depends only on its _root interface. Retain its
        # unknown-root handling, stream-local failures and input order.
        items,admission_refusals=StreamRead._collect(
            _Traversal(stream),q,tuple((k,None) for k in keys),False)
        entries=[];reads=[];read_refusals=[]
        for k,result in items:
            need(type(result) is _RootObservation,'observation_schema')
            entries.append((k,result.evidence))
            if result.read_refusal is None:
                need(type(result.raw) is bytes,'observation_bytes')
                reads.append((k,result.raw))
            else:
                need(result.raw is None,'refused_bytes')
                read_refusals.append(result.read_refusal)
        bundle=Bundle(scope,tuple(entries));check_bundle(bundle)
    return bundle,admission_refusals,tuple(reads),tuple(read_refusals)
