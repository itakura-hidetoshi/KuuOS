"""R21 R1: domain-specific scoped read evidence for the certified cycle archive.
Reuse R20 residency and restoration; do not translate cycle roots into GRAVE.
The host supplies a serialized point provider, initial checkpoint and secret.
This is a trusted-host research boundary, not production authentication.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass, asdict
from threading import RLock, get_ident
from hmac import digest, compare_digest
import json
from runtime.kuuos_minimal_core_reassembly_v9_r20 import (
    ScopedArchiveSession, Missing, Conflict, Held, need, h, seal)

CYCLE = 'R19_CYCLE'
GRAVE = 'R33_GRAVE'
ARCHIVE = 'f9191ac5fb8de233ecc5a3864c562bcb57d4ed89cae44fc61083545570e9c32c'
INVENTORY = '8ca8d91ca39778a59697b72660d4ebc344bc094082d7faa354917559f11e5958'

@dataclass(frozen=True)
class CyclePoint:
    host: str
    epoch: int
    previous: str
    active: tuple
    revoked: tuple
    plan: str
    domain: str = CYCLE
    archive: str = ARCHIVE
    inventory: str = INVENTORY

    def identity(self):
        return h(seal(asdict(self)))

@dataclass(frozen=True)
class CycleEvidence:
    point: str
    address: str
    content: str
    mac: str
    domain: str = CYCLE
    execution_permission: bool = False

class CycleReadKernel:
    """No caller-provided points and no policy-write or effect operation.

    The provider must serialize policy changes against the entire frame.
    Its initial digest must come from trusted host configuration, not the
    archive or the request. The in-process host is a trust assumption.
    """
    def __init__(self, archive, inventory, provider, initial_pin, secret):
        if provider is None or initial_pin is None or secret is None:
            raise Missing('NO_DATA:host_checkpoint')
        need(callable(provider) and type(initial_pin) is str and
             len(initial_pin) == 64 and type(secret) is bytes and
             len(secret) >= 32, 'host_configuration')
        self._session = ScopedArchiveSession(archive, ARCHIVE, inventory, INVENTORY)
        q = json.loads(inventory)
        self._roots = q['roots']
        self._parents = q['case_parents']
        self._provider = provider
        self._initial = initial_pin
        self._secret = secret
        self._point = None
        self._lock = RLock()
        self._closed = False

    def _sync(self, point, plan):
        if point is None:
            raise Missing('NO_DATA:host_checkpoint')
        need(type(point) is CyclePoint and point.domain == CYCLE and
             (point.archive, point.inventory) == (ARCHIVE, INVENTORY),
             'cycle_point_domain')
        need(type(point.host) is str and bool(point.host) and
             type(point.epoch) is int and point.epoch >= 0, 'point_schema')
        for names in (point.active, point.revoked):
            need(type(names) is tuple and all(type(n) is str for n in names)
                 and names == tuple(sorted(set(names)))
                 and set(names) <= self._parents.keys(), 'point_cases')
        need(point.plan == h(seal(plan)), 'plan_binding')
        old = self._point
        if old == point:
            return
        if old is None:
            if point.identity() != self._initial:
                raise Held('HOLD:initial_checkpoint_mismatch')
        else:
            if (point.host != old.host or point.epoch != old.epoch + 1 or
                point.previous != old.identity()):
                raise Held('HOLD:checkpoint_continuity')
            if not set(old.revoked) <= set(point.revoked):
                raise Held('HOLD:revocation_rollback')
        self._session.switch(point.active, plan)
        for name in point.revoked:
            self._session.revoke(name)
        self._point = point

    @contextmanager
    def frame(self):
        with self._lock:
            if self._closed:
                raise Held('HOLD:closed_cycle_reader')
            with self._provider() as pair:
                if pair is None:
                    raise Missing('NO_DATA:host_checkpoint')
                point, plan = pair
                self._sync(point, plan)
                view = _Frame(self, point)
                try:
                    yield view
                finally:
                    view._live = False

    def scalar_validate(self, key):
        with self.frame() as f:
            return f.validate(key)

    def scalar_read(self, key, evidence):
        with self.frame() as f:
            return f.read_evidence(key, evidence)

    def close(self):
        with self._lock:
            self._session.retire()
            self._closed = True

class _Frame:
    def __init__(self, kernel, point):
        self._kernel = kernel
        self._point = point
        self._live = True
        self._thread = get_ident()

    def _check(self, key):
        if not self._live or get_ident() != self._thread:
            raise Held('HOLD:frame_expired')
        k = self._kernel
        if key not in k._roots:
            raise Missing('NO_DATA:root')
        owner = key.split('/', 1)[0]
        # The original R23 closure is used, not content-address identity.
        from research.minimal_core.r23 import memory_image as codec
        if owner in codec.affected(k._parents, set(self._point.revoked)):
            raise Held('HOLD:revoked_dependency')
        if owner not in self._point.active:
            raise Held('HOLD:inactive_context')
        return k._roots[key]['sha256']

    def _ticket(self, key, content):
        point = self._point.identity()
        mac = digest(self._kernel._secret, seal([CYCLE, point, key, content, False]), 'sha256').hex()
        return CycleEvidence(point, key, content, mac)

    def _restore(self, key, content):
        case, address = key.split('/', 1)
        raw = self._kernel._session.read(case, address)
        need(h(raw) == content, 'content_binding')
        return raw

    def validate(self, key):
        content = self._check(key)
        self._restore(key, content)
        return self._ticket(key, content)

    def read_evidence(self, key, evidence):
        content = self._check(key)
        fresh = self._ticket(key, content)
        if (type(evidence) is not CycleEvidence or type(evidence.mac) is not str or
            not compare_digest(fresh.mac, evidence.mac) or fresh != evidence):
            raise Held('HOLD:stale_or_wrong_read_evidence')
        return self._restore(key, content)

    def read(self, case, key):
        address = case + '/' + key
        return self.read_evidence(address, self.validate(address))

    def require_route(self, source, target):
        if not self._live or get_ident() != self._thread:
            raise Held('HOLD:frame_expired')
        self._kernel._session.require_route(source, target)

@dataclass(frozen=True)
class DomainEvidence:
    domain: str
    key: str
    inner: object

class DomainReadBoundary:
    """Common scalar interface only; legacy R41 remains unchanged.
    The trusted host installs the real legacy kernel separately.
    No fallback, no domain coercion, no canonical writer.
    """
    def __init__(self, grave, cycle):
        need(type(cycle) is CycleReadKernel, 'cycle_kernel')
        self._grave = grave
        self._cycle = cycle

    def _kernel(self, domain):
        if domain == CYCLE:
            return self._cycle
        if domain == GRAVE and self._grave is not None:
            return self._grave
        raise Missing('NO_DATA:domain_provider')

    def validate(self, domain, key):
        return DomainEvidence(domain, key, self._kernel(domain).scalar_validate(key))

    def read(self, domain, key, evidence):
        if type(evidence) is not DomainEvidence or (evidence.domain, evidence.key) != (domain, key):
            raise Held('HOLD:domain_evidence_mismatch')
        return self._kernel(domain).scalar_read(key, evidence.inner)
