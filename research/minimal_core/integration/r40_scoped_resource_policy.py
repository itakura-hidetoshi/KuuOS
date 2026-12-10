"""R40 fixed research-only prospective resource envelope.
Integer CPU microseconds and elapsed BOOTTIME nanoseconds stay separate.
A numerical headroom observation is neither a reservation nor admission.
No conversion from historical mission cost_units; no production policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,re,time,uuid
from pathlib import Path
CPU=180_000_000
WALL=240_000_000_000
CPU_FLOOR=100_000
WALL_FLOOR=250_000_000
MARGIN=100_000_000
KEYS=("usage_usec","user_usec","system_usec")
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
    native_mission_event=False,production_activation=False,active_now=False,
    current_compute_admission=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",
    native_promotion="HOLD",current_native_execution_eligibility="HOLD",
    observation_not_capability=True,requires_fresh_qualification_at_use=True,
    reservation_created=False,compute_cost_conversion=None)
class PolicyHold(ValueError):pass
def need(ok,why):
    if not ok:raise PolicyHold(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def definition():
    return dict(schema="r40-research-resource-policy-v1",scope="dedicated_cgroup_v2_non_effect_research_only",
        cpu_unit="microseconds",elapsed_unit="boottime_nanoseconds",cpu_limit_usec=CPU,elapsed_limit_ns=WALL,
        cpu_reserve_floor_usec=CPU_FLOOR,elapsed_reserve_floor_ns=WALL_FLOOR,
        fixture_demand_is_not_native_plan_budget=True,mission_cost_unit_conversion=None,
        authorization_source="NONE_RESEARCH_POLICY_FIXTURE",production_policy_certified=False)
def policy_bytes():return raw(definition())
def stamp():
    boot=Path("/proc/sys/kernel/random/boot_id")
    b=boot.read_text().strip()
    lo=time.clock_gettime_ns(time.CLOCK_BOOTTIME);w=time.clock_gettime_ns(time.CLOCK_REALTIME);hi=time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    need(b==boot.read_text().strip(),"r40_stamp_boot")
    s=dict(boot_id=b,boot_before_ns=lo,wall_ns=w,boot_after_ns=hi)
    check_stamp(s);return s
def check_stamp(s):
    need(type(s) is dict and set(s)=={"boot_id","boot_before_ns","wall_ns","boot_after_ns"} and
        type(s["boot_id"]) is str and bool(s["boot_id"]) and
        all(type(s[k]) is int and s[k]>=0 for k in ("boot_before_ns","wall_ns","boot_after_ns")) and
        0<=s["boot_after_ns"]-s["boot_before_ns"]<=MARGIN,"r40_stamp")
def anchor():
    return dict(schema="r40-supervisor-earlier-boottime-anchor-v1",invocation_nonce=uuid.uuid4().hex,start=stamp())
def demand(cpu,wall):
    return dict(schema="r40-hypothetical-non-effect-demand-v1",cpu_unit="microseconds",
        elapsed_unit="boottime_nanoseconds",cpu_usec=cpu,elapsed_ns=wall,hypothetical_only=True,
        mission_cost_units=None)
def demands():
    return {"small":demand(1_000_000,2_000_000_000),
            "cpu_full":demand(CPU,1),"elapsed_full":demand(1,WALL),"both_full":demand(CPU,WALL)}
def evaluate(policy,a,s,request):
    """Pure diagnostic arithmetic on supplied samples; not authentication.
    The harness invokes this on a fresh sample inside the retained owner gate.
    The sampled CPU is not a promise about CPU usage after the sampling instant.
    """
    need(type(policy) is bytes and policy==policy_bytes(),"r40_policy_pin")
    need(type(a) is dict and set(a)=={"schema","invocation_nonce","start"} and
        a["schema"]=="r40-supervisor-earlier-boottime-anchor-v1" and
        type(a["invocation_nonce"]) is str and re.fullmatch("[0-9a-f]{32}",a["invocation_nonce"]) is not None,"r40_anchor")
    start=a["start"];check_stamp(start)
    need(type(s) is dict and s.get("schema")=="r39-live-cgroup-prefix-v1" and
        s.get("terminal_receipt") is False and s.get("root_owned_group") is True,"r40_live_sample")
    need(s["boot_id"]==start["boot_id"],"r40_boot_mismatch")
    need(type(s["boot_before_ns"]) is type(s["boot_after_ns"]) is int and
        start["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"] and
        s["boot_after_ns"]-s["boot_before_ns"]<=MARGIN,"r40_sample_time")
    need(set(s["cpu"])==set(KEYS) and all(type(v) is int and v>=0 for v in s["cpu"].values()),"r40_cpu_domain")
    need(type(request) is dict and set(request)==set(demand(1,1)) and
        request["schema"]=="r40-hypothetical-non-effect-demand-v1" and
        request["cpu_unit"]=="microseconds" and request["elapsed_unit"]=="boottime_nanoseconds" and
        request["hypothetical_only"] is True and request["mission_cost_units"] is None and
        type(request["cpu_usec"]) is type(request["elapsed_ns"]) is int and
        0<request["cpu_usec"]<=CPU and 0<request["elapsed_ns"]<=WALL,"r40_demand_domain")
    cpu=s["cpu"]["usage_usec"]
    # Anchor precedes R37 supervisor start, so elapsed is conservative for
    # the sampled invocation, including suspend; not UTC accuracy evidence.
    elapsed=s["boot_after_ns"]-start["boot_before_ns"]
    remain_cpu=CPU-cpu
    remain_wall=WALL-elapsed
    spare_cpu=remain_cpu-CPU_FLOOR-request["cpu_usec"]
    spare_wall=remain_wall-WALL_FLOOR-request["elapsed_ns"]
    reasons=[]
    if spare_cpu<0:reasons.append("CPU_HEADROOM")
    if spare_wall<0:reasons.append("ELAPSED_HEADROOM")
    return dict(schema="r40-resource-headroom-observation-v1",policy_sha256=h(policy),anchor_sha256=pin(a),
        sample_sha256=pin(s),demand=request,cpu_used_usec=cpu,elapsed_upper_ns=elapsed,
        cpu_remaining_usec=remain_cpu,elapsed_remaining_ns=remain_wall,
        cpu_slack_after_request_and_floor_usec=spare_cpu,elapsed_slack_after_request_and_floor_ns=spare_wall,
        numerical_headroom_observed=not reasons,capacity_observation="FITS_AT_SAMPLE" if not reasons else "INSUFFICIENT_AT_SAMPLE",
        insufficiency_reasons=reasons,fixture_demand_is_not_native_plan_budget=True,
        future_consumption_unbounded_by_this_record=True,capacity_not_reservation=True,**FLAGS)
