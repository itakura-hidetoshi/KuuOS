"""Research-only candidate connected to pass2-dedication-01.
Hint is not proof, an authenticated receipt, or authority. The caller supplies
the actual current Reading; context and basis labels must be validated upstream.
No change to kernel, PhaseBank, C60, or runtime is made by this module.
"""
from dataclasses import dataclass
from typing import Optional

MAPPING = {
    "observe missing row": "OBSERVE_ROW",
    "observe missing phase": "OBSERVE_PHASE",
    "align window lengths": "ALIGN_LENGTH",
    "resume with additional budget": "REVIEW_BUDGET",
    "seek a different context": "PROPOSE_CONTEXT",
    "seek a different test family": "PROPOSE_TEST_FAMILY",
}

@dataclass(frozen=True)
class Hint:
    context: str
    basis: str
    reason: str
    action: str
    grants_execution: bool = False

def from_reading(reading, *, context: str, basis: str) -> Optional[Hint]:
    if not context or not basis or reading.status not in ("NO_DATA", "HOLD"):
        return None
    reason = reading.request
    if reason not in MAPPING:
        return None
    return Hint(context, basis, reason, MAPPING[reason])

def validate_hint(hint, *, current_reading, context: str, basis: str):
    """Compare to fresh source; an identical stamp alone is insufficient.
    Return a proposed next observation or HOLD. Never grant execution.
    """
    expected = from_reading(current_reading, context=context, basis=basis)
    if hint is None or expected is None or hint != expected:
        return {"status": "HOLD", "action": None, "grants_execution": False}
    return {"status": "RESEARCH_HINT", "action": expected.action, "grants_execution": False}

def verify(path):
    import importlib.util, subprocess, sys
    assert subprocess.check_output(["git", "hash-object", path], text=True).strip() == "7d07676234149605b909a6c66492c538c2c8ede6"
    spec = importlib.util.spec_from_file_location("phase_axes",path)
    phase = importlib.util.module_from_spec(spec); sys.modules[spec.name] = phase
    spec.loader.exec_module(phase)
    cases = [
        (None, [0], 5),
        ([None], [0], 5),
        ([0], [0,1], 5),
        ([0], [1], 0),
        ([0], [0], 5),
        ([0,1], [1,0], 5),
    ]
    readings = [phase.PhaseBank().compare(x,y,budget=b) for x,y,b in cases]
    # Same stamp deliberately assigned, so only actual current reason distinguishes.
    hints = [from_reading(r,context="synthetic_scope",basis="synthetic_basis") for r in readings]
    assert [h.action for h in hints] == list(MAPPING.values())
    same=wrong=stale=0
    for h in hints:
        for r in readings:
            out=validate_hint(h,current_reading=r,context="synthetic_scope",basis="synthetic_basis")
            assert not out["grants_execution"]
            if h.reason==r.request:
                assert out["status"]=="RESEARCH_HINT"; same+=1
            else:
                assert out["status"]=="HOLD"; wrong+=1
            for c,b in [("changed_context","synthetic_basis"),("synthetic_scope","changed_basis")]:
                assert validate_hint(h,current_reading=r,context=c,basis=b)["status"]=="HOLD"
                stale+=1
    r=phase.PhaseBank().compare([0],[1])
    assert from_reading(r,context="synthetic_scope",basis="synthetic_basis") is None
    assert from_reading(phase.Reading("HOLD",(),(),(),"new unknown reason"),context="x",basis="y") is None
    print(f"matched {same}, wrong reason {wrong} rejected, stale {stale} held, positive/unknown excluded, authority false")
if __name__=="__main__":
    import sys
    verify(sys.argv[1])
