"""Second-pass #444 isolated synthetic probe. Use exact main 850bcf01544eed66829d382bfbf37ca1b71603f3.
This imports PhaseBank.compare and the v0.21 pure kernel, not the full shadow runner.
The packet adapter reproduces the relevant fields of shadow.observe; it is not a replacement runtime.
No network, external action, state-store writes or permission changes.
"""
from collections import Counter
from hashlib import sha256
import json
from research.minimal_core.kansho_release.phase_axes import PhaseBank
from runtime import kuuos_observation_belief_state_kernel_v0_21 as core
from runtime.kuuos_observation_belief_state_scenarios_v0_21 import _fixture

contract, mission = _fixture()
ctx = dict(contract=contract, mission_state=mission)
chart = "kansho-offline"
initial = core.build_initial_belief_state(**ctx, chart_id=chart, now_ms=2)

def digest(x):
    return sha256(json.dumps(x, sort_keys=True).encode()).hexdigest()

def packet(episode, left, right, budget, when=3):
    bank = PhaseBank()
    x = None if left is None else tuple(left)
    y = None if right is None else tuple(right)
    prior = bank.axes
    r = bank.compare(x, y, budget=budget)
    record = [episode, x, y, False, prior, budget, r.status, r.evidence, r.request]
    tag = sha256(json.dumps(record, separators=(",", ":")).encode()).hexdigest()
    words = [str(r.evidence[-1][0])] if r.status == "SEPARATED" else []
    readable = r.status != "NO_DATA"
    ob = core.build_observation(**ctx, chart_id=chart, observation_id=tag,
        claim_id="separator", proposition="A retained test separates this pair",
        relation="supports" if words else "unknown",
        source_id="simulator", source_kind="isolated_runtime",
        raw_artifact_digest=digest([tag, sorted(words), readable]),
        provenance_digests=[digest(tag)], observed_at_ms=when,
        valid_until_ms=when+1, confidence=float(bool(words)))
    return bank, r, ob

# Case names and intended next QUERY TYPES are stipulated before comparing policy outputs.
# The decision unit is one query-type choice, not equal physical measurement cost.
# A new context/assay family does not prove that the old rows were unequal.
cases = [
    ("row", None, [1], 5, "read_row"),
    ("phase", [None], [1], 5, "read_phase"),
    ("length", [0,1], [1], 5, "align_window"),
    ("budget", [0], [1], 0, "ask_budget"),
    ("context", [0], [0], 5, "new_context"),
    ("family", [0,1], [1,0], 5, "new_test_family"),
]
mapping = {
    "observe missing row":"read_row",
    "observe missing phase":"read_phase",
    "align window lengths":"align_window",
    "resume with additional budget":"ask_budget",
    "seek a different context":"new_context",
    "seek a different test family":"new_test_family",
}
payload=[]
request_digests=set()
state_digests=set()
observations=[]
banks=[]
for ix,(label,x,y,budget,needed) in enumerate(cases):
    bank,r,ob=packet(label,x,y,budget)
    result=core.apply_observation(**ctx, belief_state=initial, observation=ob)
    state=result["result_state"]
    assert result["status"]=="APPLIED"
    assert not core.validate_belief_state(state,contract,mission)
    assert state["claims"]["separator"]["status"]=="unknown"
    assert not any(state["non_authority"].values())
    assert len(state["observation_requests"])==1
    req=state["observation_requests"][0]
    assert req["requested_relation"]=="disambiguating_evidence"
    assert req["request_grants_execution"] is False
    assert "reason" not in req
    request_digests.add(req["observation_request_digest"])
    state_digests.add(state["observation_belief_state_digest"])
    observations.append(ob)
    banks.append(bank)
    payload.append(dict(label=label,status=r.status,reason=r.request,
                        axes=list(r.axes),needed=needed,
                        chosen=mapping[r.request],request_digest=req["observation_request_digest"],
                        state_digest=state["observation_belief_state_digest"]))
assert len(request_digests)==1 and len(state_digests)==6
# Positive control: actual separation must not create disambiguation request.
_,positive,pob=packet("positive",[0],[1],1)
pstate=core.apply_observation(**ctx,belief_state=initial,observation=pob)["result_state"]
assert positive.status=="SEPARATED"
assert pstate["claims"]["separator"]["status"]=="observed_positive"
assert pstate["observation_requests"]==[]
assert not any(pstate["non_authority"].values())
# Success is choosing the query type stipulated by the independent case setup.
# Each policy gets one choice; the generic-only policy cannot distinguish six identical requests.
actions=list(mapping.values())
generic={a:sum(p["needed"]==a for p in payload) for a in actions}
typed=sum(p["chosen"]==p["needed"] for p in payload)
wrong=sum(payload[(i+1)%len(payload)]["chosen"]==p["needed"] for i,p in enumerate(payload))
assert max(generic.values())==1 and typed==6 and wrong==0

# Equal access to raw input: re-running compare gives the same typed choice.
raw=0
for (label,x,y,budget,needed) in cases:
    r=PhaseBank().compare(x,y,budget=budget)
    raw+=mapping[r.request]==needed
assert raw==6

# Demonstrate next-query responses only with supplied synthetic new observations/authority.
# Actual cost of number of added axes differs by class; not claimed equal.
followups=[]
for i,(name,x,y,budget,needed) in enumerate(cases):
    b=banks[i]
    if name in ("row","phase","length","context"):
        # Explicit synthetic new evidence supplied by experiment, not fabricated by kernel.
        r=b.compare([0],[1],budget=1)
    elif name=="budget":
        # Simulated explicitly allowed extra budget; the original request does not authorize it.
        r=b.compare(x,y,budget=1)
    else:
        # A different ordered family, including the four earlier numeric axes.
        r=PhaseBank(ordered=True).compare(x,y,budget=5)
    assert r.status=="SEPARATED"
    followups.append(dict(label=name,added_axes=len(r.added),total_evaluated=len(r.evidence)))
# Same claim/status over time, reason changes: old request retained even with more evidence.
first=core.apply_observation(**ctx,belief_state=initial,observation=observations[0])["result_state"]
_,r2,ob2=packet("second-budget",[0],[1],0,when=5)
assert r2.request=="resume with additional budget"
second=core.apply_observation(**ctx,belief_state=first,observation=ob2)["result_state"]
assert not core.validate_belief_state(second,contract,mission)
assert second["claims"]["separator"]["status"]=="unknown"
assert len(second["observation_history"])==2
assert second["observation_requests"]==first["observation_requests"]
assert not any(second["non_authority"].values())
replay=core.apply_observation(**ctx,belief_state=second,observation=ob2)
assert replay["status"]=="REPLAYED" and replay["result_state"]==second

print(json.dumps(dict(cases=payload,unique_request_digests=len(request_digests),
    unique_state_digests=len(state_digests),generic_fixed_query_type=generic,
    typed_correct=typed,wrong_permuted_correct=wrong,raw_recompute_correct=raw,
    positive_control="observed_positive/no_request",followups=followups,
    sequential_old_request_unchanged=True,sequential_observation_count=2,
    exact_replay_preserved=True,request_grants_execution=False),sort_keys=True,indent=2))
