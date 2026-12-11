"""R38 candidate: fresh local host clock observation bound to exact Native scope.
No external time authority, no lease, no renewal, no effect or execution grant.
BOOTTIME includes suspend. Two samples detect only observed discontinuities.
The guard margin is an explicit research policy, NOT a certified UTC error.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,time
from pathlib import Path
from runtime.kuuos_mission_contract_types_v0_20 import validate_mission_contract,contract_digest

NS=1_000_000
GUARD_NS=100*NS
MAX_BRACKET_NS=100*NS
MAX_SPAN_NS=240_000*NS
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
           production_activation=False,active_now=False,current_compute_admission=False,
           production_clock_validated=False,external_time_authority_verified=False,
           current_native_execution_eligibility="HOLD",native_promotion="HOLD",
           production_resource_policy="HOLD",observation_not_capability=True,
           requires_fresh_qualification_at_use=True)
class ClockHold(ValueError):pass
def need(ok,why):
    if not ok:raise ClockHold(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def sample():
    need(hasattr(time,"CLOCK_BOOTTIME") and hasattr(time,"CLOCK_REALTIME"),"r38_clock_unavailable")
    first=boot()
    lo=time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    wall=time.clock_gettime_ns(time.CLOCK_REALTIME)
    hi=time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    need(first==boot(),"r38_boot_changed")
    s=dict(boot_id=first,boot_before_ns=lo,wall_ns=wall,boot_after_ns=hi)
    check_sample(s);return s
def check_sample(s):
    need(type(s) is dict and set(s)=={"boot_id","boot_before_ns","wall_ns","boot_after_ns"} and
         type(s["boot_id"]) is str and bool(s["boot_id"]),"r38_sample_domain")
    lo,w,hi=(s[k] for k in ("boot_before_ns","wall_ns","boot_after_ns"))
    need(all(type(x) is int and x>=0 for x in (lo,w,hi)) and
         0<=hi-lo<=MAX_BRACKET_NS,"r38_bracket")
def contract_bytes(b,expected_sha):
    need(type(b) is bytes and type(expected_sha) is str and h(b)==expected_sha,"r38_contract_bytes")
    c=json.loads(b)
    need(type(c) is dict and raw(c)==b and not validate_mission_contract(c) and
         contract_digest(c)==c["mission_contract_digest"],"r38_contract_validation")
    start,end=c["valid_from_ms"],c["expires_at_ms"]
    need(type(start) is int and type(end) is int and 0<=start<end,"r38_contract_window")
    return c
def classify(c,s):
    """Conservative boundary margin, not a confidence interval for UTC."""
    check_sample(s)
    lo=s["wall_ns"]-GUARD_NS;hi=s["wall_ns"]+GUARD_NS
    start=c["valid_from_ms"]*NS;end=c["expires_at_ms"]*NS
    if hi<start:return "NOT_YET_VALID"
    if lo>=end:return "EXPIRED"
    if lo>=start and hi<end:return "IN_WINDOW"
    return "BOUNDARY_UNCERTAIN"
def compare(a,b):
    """Pure comparison of two supplied samples. It authenticates neither."""
    check_sample(a);check_sample(b)
    need(a["boot_id"]==b["boot_id"],"r38_boot_mismatch")
    need(b["boot_before_ns"]>=a["boot_after_ns"],"r38_boottime_regression")
    need(b["boot_after_ns"]-a["boot_before_ns"]<=MAX_SPAN_NS,"r38_observation_span")
    elapsed=b["wall_ns"]-a["wall_ns"]
    need(elapsed>=0,"r38_wall_regression")
    lower=b["boot_before_ns"]-a["boot_after_ns"]
    upper=b["boot_after_ns"]-a["boot_before_ns"]
    need(lower-GUARD_NS<=elapsed<=upper+GUARD_NS,"r38_wall_boottime_discontinuity")
    return dict(wall_elapsed_ns=elapsed,boot_elapsed_lower_ns=lower,boot_elapsed_upper_ns=upper)
def temporal_record(b,expected_sha,a,z,*,scope_pin,observation_pin,history_sha256,cycle_point,fixture):
    """A diagnostic record of already collected samples, NEVER a capability."""
    c=contract_bytes(b,expected_sha);delta=compare(a,z)
    first,last=classify(c,a),classify(c,z)
    state="OBSERVED_WINDOW_ONLY" if first==last=="IN_WINDOW" else "HOLD"
    reason=None if state=="OBSERVED_WINDOW_ONLY" else (first if first==last else "WINDOW_TRANSITION")
    return dict(schema="r38-local-clock-window-observation-v1",contract_sha256=expected_sha,
        contract_digest=c["mission_contract_digest"],mission_id=c["mission_id"],lineage_id=c["lineage_id"],
        valid_from_ms=c["valid_from_ms"],expires_at_ms=c["expires_at_ms"],scope_pin=scope_pin,
        native_observation_pin=observation_pin,owner_history_sha256=history_sha256,cycle_point=cycle_point,
        first=a,last=z,**delta,guard_margin_ns=GUARD_NS,margin_is_not_utc_error_bound=True,
        first_window=first,last_window=last,temporal_result=state,refusal=reason,
        clock_scope="local_linux_realtime_and_boottime_samples",fixture_only=fixture,
        historical_receipt_is_not_current_clock=True,absolute_utc_accuracy_unverified=True,
        intermediate_clock_steps_unexcluded=True,**FLAGS)
def fresh_fixture(b,expected_sha,scope):
    # No API accepts a previously saved clock observation as a live ticket.
    a=sample()
    z=sample()
    return temporal_record(b,expected_sha,a,z,scope_pin=scope,observation_pin=None,
                           history_sha256=None,cycle_point=None,fixture=True)
