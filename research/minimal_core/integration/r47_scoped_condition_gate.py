"""R47: at-use non-effect research condition assessment.
A local window and research reservation are not execution authority.
R41 expected-tip contract and cooperating writers are retained.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
 production_activation=False,current_compute_admission=False,current_native_execution_eligibility="HOLD",
 active_now=False,production_clock_validated=False,external_time_authority_verified=False,
 native_promotion="HOLD",production_resource_policy="HOLD",reservation_created=False,
 compute_cost_conversion=None,universal_budget_feasibility=False,research_ledger_only=True,
 native_reservation=False,kernel_reservation=False,requires_fresh_qualification_at_use=True,
 external_witness_authority_certified=False,production_checkpoint_authority_certified=False,
 current_native_qualification_constructed=False,historical_capacity_transfer=False,
 historical_resolution_not_current_qualification=True,gate_is_not_capability=True,
 continuous_clock_correctness_proved=False,provider_admin_rollback_protection=False)
MAX_WINDOW=2000000000
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return hashlib.sha256(raw(x)).hexdigest()
def window(r,record,window_ns):
    """Diagnostic window anchored in the accepted reservation sample only."""
    active=record["state"]["active"]
    need(active is not None and record["state"]["blocked"] is False,"HOLD:r47_no_open_reservation")
    need(type(window_ns) is int and 0<window_ns<=MAX_WINDOW and window_ns<=active["demand"]["elapsed_ns"],"HOLD:r47_window_domain")
    a=active["start"]
    b=dict(schema="r47-local-research-window-v1",scope=r.domain(a),reservation_id=active["id"],
      reservation_start_sha256=pin(a),demand=active["demand"],anchor_sha256=pin(record["state"]["anchor"]),
      issued_from_tip=record["tip"],start_ns=a["boot_before_ns"],expires_ns=a["boot_before_ns"]+window_ns,window_ns=window_ns,
      fixture_only=True)
    return dict(**b,sha256=pin(b),**FLAGS)
def evaluate(r,p,j,record,requested,sample):
    """Historical replay helper. Not an authenticated current-sample API."""
    st=record["state"];active=st["active"]
    need(active is not None,"HOLD:r47_reservation_closed")
    need(st["blocked"] is False,"HOLD:r47_obstruction_latched")
    need(type(requested) is dict and type(requested.get("window_ns")) is int,"HOLD:r47_window_domain")
    # Reconstruct exact window from the original reserve event, not current tip.
    need(requested["reservation_id"]==active["id"],"HOLD:r47_reservation_identity")
    need(requested["reservation_start_sha256"]==pin(active["start"]) and requested["scope"]==st["scope"],"HOLD:r47_window_binding")
    origin=dict(state=dict(active=active,blocked=False,anchor=st["anchor"]),tip=requested["issued_from_tip"])
    need(raw(window(r,origin,requested["window_ns"]))==raw(requested),"HOLD:r47_window_binding")
    r.valid_sample(p,j,st["anchor"],sample)
    need(r.domain(sample)==st["scope"],"HOLD:r47_worker_scope")
    prev=st["last"]
    need(prev["boot_after_ns"]<=sample["boot_before_ns"] and all(prev["cpu"][k]<=sample["cpu"][k] for k in prev["cpu"]),"HOLD:r47_observation_regression")
    need(sample["boot_before_ns"]>=requested["start_ns"],"HOLD:r47_not_started")
    need(sample["boot_after_ns"]<requested["expires_ns"],"HOLD:r47_window_expired")
    use=r.accounting(active,sample)
    need(not any(use["overrun"].values()) and all(v>0 for v in use["unused"].values()),"HOLD:r47_reservation_exhausted")
    bal=r.balance(st["anchor"],sample,active)
    need(all(v>=0 for v in bal["remaining_after_floor"].values()) and all(v>=0 for v in bal["unallocated"].values()),"HOLD:r47_resource_headroom")
    return dict(status="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT",qualification="HOLD",
       condition_window_matched=True,condition_reservation_open=True,condition_live_scope_matched=True,
       window_sha256=requested["sha256"],journal_tip=record["tip"],sample_sha256=pin(sample),
       scope=st["scope"],reservation_id=active["id"],accounting=use,balance=bal,
       production_obstructions=["PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"],**FLAGS)
class Gate:
    """Re-read journal under lock and obtain a new sample for every assessment.
    The fixed harness owns sampler and window. No arbitrary operation callback.
    """
    def __init__(self,r,journal):self.r=r;self.journal=journal
    def assess(self,expected,requested):
        r=self.r;j=self.journal
        fd=j._open(readonly=True)
        try:
            b=r.load_bytes(fd);state=r.replay(j.p,j.j,b,expected)
            # The window must originate in the exact accepted reserve record.
            events=[json.loads(x) for x in b.splitlines()]
            hits=[e for e in events[1:] if e["payload"]["op"]["kind"]=="reserve" and e["payload"]["result"]["id"]==requested.get("reservation_id")]
            need(len(hits)==1 and hits[0]["sha256"]==requested.get("issued_from_tip"),"HOLD:r47_origin_not_in_journal")
            return evaluate(r,j.p,j.j,state,requested,j.sample())
        finally:
            import os
            os.close(fd)
