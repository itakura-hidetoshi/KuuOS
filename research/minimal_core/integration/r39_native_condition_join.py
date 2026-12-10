"""R39 scoped joint observation of live resource, Native context and clock.
A co-observed prefix is not a reservation or an execution grant. A drained
terminal cgroup receipt is not a live resource sample. The only Native
contract tested here remains expired. No production authority is constructed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,re,time
from pathlib import Path
CPU_LIMIT=180_000_000
CONTRACT="2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
    native_mission_event=False,production_activation=False,current_compute_admission=False,
    active_now=False,production_clock_validated=False,external_time_authority_verified=False,
    native_promotion="HOLD",current_native_execution_eligibility="HOLD",
    production_resource_policy="HOLD",observation_not_capability=True,
    requires_fresh_qualification_at_use=True)
class JoinHold(ValueError):pass
def need(ok,why):
    if not ok:raise JoinHold(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def ident(pid):
    p=Path("/proc")/str(pid)
    stat=(p/"stat").read_text().rsplit(")",1)[1].split()
    return dict(pid=pid,start_ticks=int(stat[19]),cgroup=(p/"cgroup").read_text().strip())
def sample(worker_pid):
    """Read the actual dedicated R37 cgroup from inside its unprivileged root."""
    need(os.geteuid()!=0,"r39_worker_privilege")
    boot=Path("/proc/sys/kernel/random/boot_id")
    b=boot.read_text().strip();lo=time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    own=ident(os.getpid());path=own["cgroup"]
    need(re.fullmatch("0::/kuuos-r37-[0-9a-f]{32}",path) is not None,"r39_group_scope")
    group=Path("/sys/fs/cgroup")/path[4:]
    st=group.stat();procs=group/"cgroup.procs"
    need(st.st_uid==0 and not st.st_mode&0o022 and procs.stat().st_uid==0 and
         not procs.stat().st_mode&0o022,"r39_group_owner")
    child=None
    if worker_pid is not None:
        try:child=ident(worker_pid)
        except (FileNotFoundError,ProcessLookupError):pass
    members={int(x) for x in procs.read_text().split()}
    values={}
    for line in (group/"cpu.stat").read_text().splitlines():
        k,v=line.split()
        need(k not in values and v.isdecimal(),"r39_counter_domain")
        values[k]=int(v)
    hi=time.clock_gettime_ns(time.CLOCK_BOOTTIME)
    need(boot.read_text().strip()==b and ident(os.getpid())==own and
         group.stat().st_ino==st.st_ino and own["pid"] in members,"r39_sample_changed")
    if child is not None:
        try:
            if ident(worker_pid)!=child or child["pid"] not in members:child=None
        except (FileNotFoundError,ProcessLookupError):child=None
    return dict(schema="r39-live-cgroup-prefix-v1",boot_id=b,cgroup=group.name,inode=st.st_ino,
        root_identity=own,worker_identity=child,boot_before_ns=lo,boot_after_ns=hi,
        cpu={k:values[k] for k in ("usage_usec","user_usec","system_usec")},
        root_owned_group=True,terminal_receipt=False)
def check_sample(x):
    need(type(x) is dict and x.get("schema")=="r39-live-cgroup-prefix-v1" and
         x.get("terminal_receipt") is False,"r39_live_sample_required")
    need(x["root_owned_group"] is True and type(x["inode"]) is int and x["inode"]>0 and
         re.fullmatch("kuuos-r37-[0-9a-f]{32}",x["cgroup"]) is not None,"r39_group_identity")
    for k in ("root_identity","worker_identity"):
        q=x[k]
        need(type(q) is dict and type(q["pid"]) is int and q["pid"]>0 and
             type(q["start_ticks"]) is int and q["start_ticks"]>=0 and
             q["cgroup"]=="0::/"+x["cgroup"],"r39_live_worker_identity")
    need(x["root_identity"]["pid"]!=x["worker_identity"]["pid"],"r39_worker_distinct")
    need(type(x["boot_before_ns"]) is type(x["boot_after_ns"]) is int and
         0<=x["boot_before_ns"]<=x["boot_after_ns"] and
         x["boot_after_ns"]-x["boot_before_ns"]<=100_000_000,"r39_sample_bracket")
    need(set(x["cpu"])=={"usage_usec","user_usec","system_usec"} and
         all(type(v) is int and v>=0 for v in x["cpu"].values()),"r39_counter_domain")
def join(obs,measurement,clock,prefix):
    """Check a retained observation tuple, NOT a current authorization API.
    Input evidence is expected to have been collected by the fixed harness.
    No caller-supplied record can grant execution even if all checks pass.
    """
    need(clock.get("fixture_only") is False and clock.get("contract_sha256")==CONTRACT and
         clock.get("native_observation_pin")==pin(obs) and
         clock.get("source_plan_pin")==obs["source_plan_pin"] and
         clock.get("scope_pin")==obs["scope_pin"] and
         clock.get("r36_measurement_sha256")==pin(measurement) and measurement["observation_pin"]==pin(obs),
         "r39_clock_native_binding")
    need(prefix.get("schema")=="r39-native-prefix-pair-v1" and
         prefix.get("source_plan_pin")==obs["source_plan_pin"] and prefix.get("scope_pin")==obs["scope_pin"] and
         prefix.get("observation_pin")==pin(obs) and prefix.get("measurement_sha256")==pin(measurement) and
         prefix.get("owner_gate_retained") is True and prefix.get("same_confirmed_worker") is True,
         "r39_prefix_native_binding")
    need(all(clock.get(k)==v for k,v in FLAGS.items()) and
         clock["temporal_result"]=="HOLD" and clock["refusal"]=="EXPIRED" and
         clock["first_window"]==clock["last_window"]=="EXPIRED" and
         obs["current_scope_observed"] is True and obs["current_native_execution_eligibility"]=="HOLD" and
         obs["authority"] is False and obs["execution_permission"] is False,"r39_native_nonpromotion")
    a,b=prefix["first"],prefix["last"]
    check_sample(a);check_sample(b)
    need(all(a[k]==b[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")) and
         a["boot_id"]==clock["first"]["boot_id"]==clock["last"]["boot_id"],"r39_common_process_domain")
    need(clock["first"]["boot_after_ns"]<=a["boot_before_ns"]<=a["boot_after_ns"]<=
         b["boot_before_ns"]<=b["boot_after_ns"]<=clock["last"]["boot_before_ns"],
         "r39_temporal_overlap")
    need(all(a["cpu"][k]<=b["cpu"][k] for k in a["cpu"]),"r39_cpu_regression")
    # Cumulative usage from this new, initially empty cgroup. The terminal
    # supervisor later checks zero initial counters and these prefix bounds.
    need(b["cpu"]["usage_usec"]<=CPU_LIMIT,"r39_prefix_budget")
    return dict(schema="r39-joint-condition-observation-v1",source_plan_pin=obs["source_plan_pin"],
        scope_pin=obs["scope_pin"],native_observation_pin=pin(obs),r36_measurement_sha256=pin(measurement),
        clock_observation_sha256=pin(clock),live_resource_pair_sha256=pin(prefix),
        owner_history_sha256=clock["owner_history_sha256"],cycle_point=clock["cycle_point"],
        boot_id=a["boot_id"],cgroup=a["cgroup"],inode=a["inode"],
        native_worker=a["worker_identity"],root_identity=a["root_identity"],
        live_cpu_prefix_before_usec=a["cpu"]["usage_usec"],live_cpu_prefix_after_usec=b["cpu"]["usage_usec"],
        research_cpu_budget_usec=CPU_LIMIT,owner_and_resource_coobserved=True,
        local_native_contract_time_condition=False,resource_prefix_within_research_budget=True,
        terminal_resource_receipt_not_current=True,local_wall_budget_admission_not_constructed=True,
        obstruction_reasons=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED",
            "PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"],
        qualification="HOLD",**FLAGS)
