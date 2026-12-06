"""R41 one read kernel, distinct observation contracts, no new authority.

R37 fence, R36 pins, R35 projection guards, R34 terminal boundary,
R33 Gate, R39 ordered traversal and R40 immediate adapter are reused.
The scalar contract's failure precedence is deliberately NOT the batch
contract's precedence. No old source is retired by this experiment.
"""
from contextlib import contextmanager,nullcontext
from enum import Enum
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r40'))
from immediate_observation import _Traversal,_RootObservation
from stream_read import StreamRead
from shared_read import (Scope,Bundle,check_keys,check_bundle,
                         TermEvidence,GroupEvidence,EpochEvidence)
from monotone_read import ReadBoundary,validate_history
from terminal_read import TerminalReadBoundary
from bound_archive import Point,Held,need,sha

class _Mode(Enum):
    SCALAR_VALIDATE='scalar_validate'
    SCALAR_READ='scalar_read'
    BATCH_VALIDATE='batch_validate'
    BATCH_READ='batch_read'
    IMMEDIATE='immediate'

class ReadKernel:
    """One scope constructor, two explicitly distinct preflight orders.

    The fence and its owner remain trusted. This is a finite controlled
    runtime experiment, not production access control or formal refinement.
    """
    def __init__(self,auth,paths,projection,controller):
        self.auth=auth;self.paths=paths;self.projection=projection
        self._fence=controller._fence;self._token=controller._token

    @contextmanager
    def _frame(self,mode,key=None,evidence=None):
        scalar=mode in (_Mode.SCALAR_VALIDATE,_Mode.SCALAR_READ)
        f=self._fence
        with f.use(self._token) as group:
            if mode is _Mode.SCALAR_READ:
                # R37 term precedes the construction of R35's guards.
                if type(evidence) is not TermEvidence or evidence.term!=f.tip:
                    raise Held('HOLD:stale_coordinator_evidence')
            # Reuse R35's actual domain and path-alias guards once.
            ReadBoundary(self.auth,self.paths,self.projection,group.reader)
            with group.lock if scalar else nullcontext():
                if mode is _Mode.SCALAR_READ:
                    inner=evidence.inner
                    if type(inner) is not GroupEvidence or inner.membership!=group.membership_tip:
                        raise Held('HOLD:stale_membership_evidence')
                elif mode is _Mode.BATCH_READ:
                    # R38 guard order: alias/domain precede term/membership.
                    if evidence.scope.term!=f.tip:
                        raise Held('HOLD:stale_coordinator_evidence')
                    if evidence.scope.membership!=group.membership_tip:
                        raise Held('HOLD:stale_membership_evidence')
                if scalar:
                    # Preserve local NO_DATA even when a later common
                    # witness/projection check would HOLD.
                    self.auth.archive.binding(key)
                with group.pin() as rows:
                    q=validate_history(self.projection.domain,rows)
                    with self.projection.tx() as db:
                        self.projection.exact(db,rows)
                        scope=Scope(f.tip,group.membership_tip,sha(rows[-1]))
                        if mode is _Mode.BATCH_READ and evidence.scope.checkpoint!=scope.checkpoint:
                            raise Held('HOLD:stale_checkpoint_evidence')
                        yield scope,q

    def _point(self,key,q):
        # Called after the actual bound-root lookup, never from caller
        # supplied origin or a synthetic comparison object.
        label=key.split('/')[0]
        tip,succ,mem=self.auth.archive.terminal(label)
        point=Point(label,tip,'GRAVE',succ,mem,q['generation'],
                    q['contexts'][label],tuple(q['revoked']))
        boundary=TerminalReadBoundary(self.auth,self.paths,
                         lambda k:point if k==label else None)
        return point,boundary

    def _root(self,key,q):
        self.auth.archive.binding(key)
        return self._point(key,q)

    def scalar_validate(self,key):
        with self._frame(_Mode.SCALAR_VALIDATE,key) as (scope,q):
            point,boundary=self._point(key,q)
            inner=boundary.revalidate(point,key)
            return TermEvidence(scope.term,GroupEvidence(scope.membership,
                         EpochEvidence(scope.checkpoint,inner)))

    def scalar_read(self,key,evidence):
        with self._frame(_Mode.SCALAR_READ,key,evidence) as (scope,q):
            # R35 constructs the terminal boundary BEFORE its epoch guard.
            point,boundary=self._point(key,q)
            epoch=evidence.inner.inner
            if type(epoch) is not EpochEvidence or epoch.checkpoint!=scope.checkpoint:
                raise Held('HOLD:stale_checkpoint_evidence')
            return boundary.read(point,key,epoch.inner)

    def _batch(self,mode,keys=(),bundle=None):
        if mode is _Mode.BATCH_READ:
            check_bundle(bundle)
            items=bundle.entries
        else:
            check_keys(keys)
            items=tuple((k,None) for k in keys)
        with self._frame(mode,evidence=bundle) as (scope,q):
            adapter=_Traversal(self) if mode is _Mode.IMMEDIATE else self
            good,bad=StreamRead._collect(adapter,q,items,mode is _Mode.BATCH_READ)
            if mode is _Mode.BATCH_READ:return good,bad
            if mode is _Mode.BATCH_VALIDATE:return Bundle(scope,good),bad
            entries=[];reads=[];read_refusals=[]
            for k,value in good:
                need(type(value) is _RootObservation,'observation_schema')
                entries.append((k,value.evidence))
                if value.read_refusal is None:
                    need(type(value.raw) is bytes,'observation_bytes')
                    reads.append((k,value.raw))
                else:
                    need(value.raw is None,'refused_bytes')
                    read_refusals.append(value.read_refusal)
            result=Bundle(scope,tuple(entries));check_bundle(result)
            return result,bad,tuple(reads),tuple(read_refusals)

    def batch_validate(self,keys):return self._batch(_Mode.BATCH_VALIDATE,keys)
    def batch_read(self,bundle):return self._batch(_Mode.BATCH_READ,bundle=bundle)
    def immediate(self,keys):return self._batch(_Mode.IMMEDIATE,keys)
