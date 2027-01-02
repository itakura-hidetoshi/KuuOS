"""Research-only target selection for a two-by-two Fin5 shadow assay.
Requires a fresh explicit raw snapshot and its coordinate mapping. Neither
the scope label nor the digest authenticates observations. No execution.
Usage: python pass2-dedication-03-target-hint.py path/to/pinned/phase_axes.py
"""
from dataclasses import dataclass
from typing import Optional
import hashlib, json, sys, importlib.util, subprocess

PIN_BLOB = "7d07676234149605b909a6c66492c538c2c8ede6"
REASON = "observe missing phase"
@dataclass(frozen=True)
class Snapshot:
    scope: str
    revision: str
    slots: tuple[str, ...]
    rows: tuple[tuple, tuple]
    basis: str
    missing: tuple[str, ...]

@dataclass(frozen=True)
class TargetHint:
    scope: str
    revision: str
    basis: str
    target: str
    reason: str = REASON
    grants_execution: bool = False

def capture(bank, left, right, *, scope, revision, slots):
    """Only known shapes, supplied raw values and typed position identities.
    'revision' and coordinate identities require independent upstream evidence.
    """
    if not scope or not revision or left is None or right is None:
        return None
    rows=(tuple(left),tuple(right))
    slots=tuple(slots)
    if len(slots)!=4 or len(set(slots))!=4 or any(not isinstance(k,str) or not k for k in slots):
        return None
    if any(len(row)!=2 for row in rows):
        return None
    values=rows[0]+rows[1]
    if any(i is not None and (type(i) is not int or not 0<=i<5) for i in values):
        return None
    reading=bank.compare(*rows)
    if reading.status!="NO_DATA" or reading.request!=REASON:
        return None
    missing=tuple(key for key,val in zip(slots,values) if val is None)
    if not missing:
        return None
    basis=hashlib.sha256(json.dumps([scope,revision,slots,rows],separators=(",",":")).encode()).hexdigest()
    return Snapshot(scope,revision,slots,rows,basis,missing)

def propose(snapshot, old: Optional[TargetHint]=None):
    """Reuse a target only as a new proposal with current basis, and only
    when it is still missing in the same independently confirmed scope.
    """
    if snapshot is None:
        return None
    if not snapshot.missing or any(x not in snapshot.slots for x in snapshot.missing):
        return None
    preserved=(old is not None and old.scope==snapshot.scope and
               old.reason==REASON and not old.grants_execution and old.target in snapshot.missing)
    target=old.target if preserved else snapshot.missing[0]
    return TargetHint(snapshot.scope,snapshot.revision,snapshot.basis,target)

def validate(snapshot, hint):
    if snapshot is None or hint is None:
        return False
    return (hint.scope==snapshot.scope and hint.revision==snapshot.revision and
            hint.basis==snapshot.basis and hint.reason==REASON and
            not hint.grants_execution and hint.target in snapshot.missing)

def verify(path):
    assert subprocess.check_output(["git","hash-object",path],text=True).strip()==PIN_BLOB
    spec=importlib.util.spec_from_file_location("phase_axes",path)
    mod=importlib.util.module_from_spec(spec);sys.modules[spec.name]=mod;spec.loader.exec_module(mod)
    phase=mod.PhaseBank()
    slots=("left:0","left:1","right:0","right:1")
    def snapshot(mask, revision="r0", scope="same", keys=slots, vary=False):
        val=tuple(None if mask>>i&1 else (i+int(vary))%5 for i in range(4))
        return capture(phase,val[:2],val[2:],scope=scope,revision=revision,slots=keys)
    snaps={m:snapshot(m) for m in range(1,16)}
    assert len({s.basis for s in snaps.values()})==15
    count=dict(first_retained=0,other_old_remains=0,disjoint=0,rejected_changed_content=0,
               accepted_identical_content=0,new_valid=0,rejected_new_revision=0,rejected_new_scope=0)
    for a,old in snaps.items():
        h=propose(old)
        assert validate(old,h)
        for b,current in snaps.items():
            if h.target in current.missing:
                count["first_retained"]+=1
            elif set(old.missing)&set(current.missing):
                count["other_old_remains"]+=1
            else:
                count["disjoint"]+=1
            if a==b:
                assert validate(current,h); count["accepted_identical_content"]+=1
            else:
                assert not validate(current,h);count["rejected_changed_content"]+=1
            fresh=propose(current,h)
            assert validate(current,fresh) and not fresh.grants_execution
            assert (fresh.target==h.target)==(h.target in current.missing)
            count["new_valid"]+=1
            rev=snapshot(b,revision="r1")
            assert not validate(rev,h);count["rejected_new_revision"]+=1
            changed=snapshot(b,scope="other",keys=tuple(reversed(slots)))
            assert not validate(changed,h); count["rejected_new_scope"]+=1
            assert validate(changed,propose(changed,h))
    old=snaps[1]
    h=propose(old)
    same_target=snapshot(1,vary=True)
    assert not validate(same_target,h)
    assert propose(same_target,h).target==h.target
    assert validate(same_target,propose(same_target,h))
    assert snapshot(0) is None
    assert capture(phase,None,[0,1],scope="same",revision="r0",slots=slots) is None
    assert capture(phase,[None],[0,1],scope="same",revision="r0",slots=slots) is None
    assert capture(phase,[None,0],[0,1],scope="",revision="r0",slots=slots) is None
    assert not validate(None,h)
    # Equal stamps supplied but wrong target: even that must fail.
    forged=TargetHint(old.scope,old.revision,old.basis,"right:1")
    assert not validate(old,forged)
    # Under reason-only information, fixed k queried slots intersect these counts.
    budget_counts=[sum(bool(b&((1<<k)-1)) for b in range(1,16)) for k in range(5)]
    assert budget_counts==[0,8,12,14,15]
    print(json.dumps(count,sort_keys=True))
    print("fixed_slot_budget",budget_counts)
    print("same target/new content, wrong stamped target, no raw, invalid scope/shape and nonmissing controls passed")
if __name__=="__main__":
    verify(sys.argv[1])
