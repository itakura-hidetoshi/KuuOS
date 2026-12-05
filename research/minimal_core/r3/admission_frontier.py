"""Pure policy aggregator. Not a replacement for real validators or DurableCore.
Its maximality claim is relative to the declared finite checks only.
"""
from dataclasses import dataclass
from enum import Enum

class Check(str, Enum):
    SATISFIED='satisfied'
    VIOLATED='violated'
    UNKNOWN='unknown'

@dataclass(frozen=True)
class Admission:
    status: str
    obstructions: tuple[str,...]
    missing: tuple[str,...]

def aggregate(required: tuple[str,...] | None, checks: dict[str,Check]) -> Admission:
    if required is None:
        return Admission('NO_DATA',(),('unsupported_contract',))
    if not required or len(set(required))!=len(required) or any(type(x) is not str or not x for x in required):
        raise ValueError('invalid_trusted_contract')
    if not set(checks)<=set(required) or any(type(v) is not Check for v in checks.values()):
        raise ValueError('invalid_check_report')
    bad=tuple(k for k in required if checks.get(k) is Check.VIOLATED)
    missing=tuple(k for k in required if checks.get(k,Check.UNKNOWN) is Check.UNKNOWN)
    return Admission('BLOCKED' if bad else 'NO_DATA' if missing else 'RUNTIME_CHECK_PASSED',bad,missing)
