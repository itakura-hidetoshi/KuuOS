"""R66 R12: bounded observation of the existing self-organizing Native path.

R10 exact restoration and R8 selected shared serialization stay unchanged.
R11 no candidate is retained as NO_CHANGE, separately from rollback.
CPU sampling and call windows are diagnostic evidence, never performance
or execution qualification. Copyright Hidetoshi Itakura / 板倉英俊.
Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
import statistics
import sys
from pathlib import Path

HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
PARENT="7b4b3ee8a18c32b52a94c162af4d08ada116d18b"
PARENT_TREE="9f2268d8b21a75b59ecc07ac4a2aa23ee98a1d3b"
R11_TESTED="7ed344617e80a77b17c72fcaf6bdeee01a4b1208"
R11_SOURCE="r66_r11_dependency_residency.py"
R11_BLOB="e9d6707c153fdf42b5de673fa92fcd8747f94277"
R10_SOURCE="r66_r10_exact_memory_restoration.py"
R10_BLOB="70f8937d069d157c716ca61b987e2ba46099f273"
R3_SOURCE="r66_canonical_root_bound_native_qualification_r3.py"
R3_BLOB="65352ccc69a8326c9bfb7294064e9cd7aa00e2b7"
REL=E+"central-core-native-r66-r11-dependency-residency-48965408930-1/"
RECEIPT="c6f5b17f6ddf5da5810841cd8196dd378514f5ef"
ZIP="97a5c3913fe75ec0e7925f97af3ba84f3468b27ec0ad7d463545bfad33993346"
BOOT="dbc14ae6-a04a-44da-bf53-64732f50756a"
RUNNER="GitHub Actions 1000449178"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)

def need(ok,why):
    if not ok:raise ValueError("r66r12:"+why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def fixed(name,oid):
    p=HERE.parent/name
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==oid,"source:"+name)
    spec=importlib.util.spec_from_file_location("r66r12_fixed_"+name[:-3],p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def r10_at():return fixed(R10_SOURCE,R10_BLOB)

def parent(repo,root,out,archive):
    m=r10_at();r=m.r9_at()
    need(r.rev(repo,"HEAD^")==PARENT and r.rev(repo,PARENT+"^{tree}")==PARENT_TREE and r.rev(repo,PARENT+"^")==R11_TESTED,"lineage")
    for name,oid in ((R11_SOURCE,R11_BLOB),(R10_SOURCE,R10_BLOB),(R3_SOURCE,R3_BLOB)):
        need(r.rev(repo,"HEAD:"+D+name)==oid,"retained_source:"+name)
    need(boot()!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"distinct_R11_runner")
    r.candidate_check(root);r.fixture_check(root,out/"reexecution")
    arc=r.load(root/D/r.R62,r.R62_BLOB,"r66r12_R11_archive")
    receipt=arc.archive(repo,archive,REL,PARENT,RECEIPT,ZIP,51)
    p=repo/REL;f=read(p/"r66-r11-frozen.json");live=read(p/"r66-r11-live-plan.json")
    need(receipt["status"]=="R66_R11_HOLD" and receipt["tested_head"]==R11_TESTED and receipt["run_id"]=="48965408930" and receipt["runner"]==RUNNER and receipt["current_base_matches"] is True and receipt["observed_main_at_publication"]==MAIN and receipt["canonical_scoped_live_reexecution_certified"] is receipt["independent_runner_certified"] is False,"R11_receipt")
    need(f["selected"] is live["provisional"] is live["selected"] is None and f["evaluated"]==[] and f["active_now"] is live["active_now"] is False and f["future_only"] is live["future_only"] is True and live["rollback_performed"] is True and live["frozen_sha256"]==h((p/"r66-r11-frozen.json").read_bytes()),"R11_no_candidate")
    ratios={k:{} for k in ("segment_50","segment_75")};observed={}
    for mode in ("normal","optimized"):
        q=p/("r66-r11-train-"+mode+".json");v=read(q)
        need(f["training_receipts"][mode]==h(q.read_bytes()) and v["boot"]==BOOT and v["runner"]==RUNNER and v["mode"]==mode and v["root"]==MAIN and v["tree"]==TREE and v["diagnosis"]["eligible_unique"]==339 and v["trace"]["full_live_workload_observed"] is False,"R11_training")
        for order,rows in v["observations"].items():
            need(order in ("observed","reversed") and set(rows)=={"lru","segment_50","segment_75"},"R11_domain")
            for name,z in rows.items():
                need(len(z["trials"])==5 and z["median_cpu_ns"]==int(statistics.median(x["cpu_ns"] for x in z["trials"])) and all(x["exact_serializations"]==1205 and x["stats"]["hits"]==866 and x["stats"]["misses"]==339 and x["stats"]["evictions"]==0 for x in z["trials"]),"R11_no_pressure")
                if name!="lru":ratios[name][mode+"-"+order]=z["median_cpu_ns"]/rows["lru"]["median_cpu_ns"]
        observed[mode]=dict(training_events=1205,unique_keys=339,cache_entries=496,evictions=0)
    need(ratios==f["ratios"] and all(x>1.0 for z in ratios.values() for x in z.values()),"R11_non_adoption_rederived")
    r8=r.r8_at();_,_,_,_,cycle,t=r8.setup(repo,root,out)
    state=t.StructureState(0,(("checks_preserved",1.0),("measured_cost",1.0)),("checks_preserved",))
    context=t.ObservationContext("no_admissible_executable_candidate",(("checks_preserved",1.0),("measured_cost",0.0)),(("checks_preserved",1.0),("measured_cost",1.0)))
    policy=t.SelfOrganizationPolicy(max_candidates=2,max_changed_coordinates=1)
    candidates=()
    need(len(candidates)<=policy.max_candidates,"finite_family")
    selected=cycle.select_internal_candidate(cycle.evaluate_finite_candidates(state,candidates,(context,),policy))
    need(selected is None,"canonical_empty_selection")
    prior=read(out/"r66-r11-parent-audit.json")
    need(prior["exact_git_bytes"] is prior["prior_independent_failure_retained"] is True and prior["failure_members"]==329,"R10_failure_retained")
    put(out/"r66-r12-parent-audit.json",dict(archive_members=51,archive_sha256=ZIP,receipt_blob=RECEIPT,exact_git_bytes=True,prior_R11_remains_failed=True,prior_R10_independent_remains_failed=True,prior_R11_record_unchanged=True,prior_R11_recorded_rollback=True,normalized_prior_self_organization_outcome="NO_CHANGE",normalization_reason="NO_PROVISIONAL_CANDIDATE",rollback_performed=False,canonical_empty_selection_rederived=True,prior_training=observed,ratios=ratios,frozen_sha256=h((p/"r66-r11-frozen.json").read_bytes()),live_plan_sha256=h((p/"r66-r11-live-plan.json").read_bytes()),new_candidate_selected=None,**FLAGS))

"""Bounded R12 observations around the unchanged R10 Native worker.

The observer does not select or activate a cache policy. No input values,
cache keys, pickle payloads, or qualification contents are recorded.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json
import os
import signal
import sys
import time
from pathlib import Path

_DUMPS = json.dumps
_CPU = time.process_time_ns
_INTERVAL = 0.5
_MAX_SAMPLES = 400
_STACK_BYTES = 4 * 1024 * 1024
_WINDOW_BYTES = 8 * 1024 * 1024
_WINDOW_CALLS = 1024
_MAX_WINDOWS = 1024
_COUNTERS = ("hits", "misses", "bypasses", "evictions", "rechecks", "cross_hits")
_SITES = (
    "research/minimal_core/r23/memory_image.py",
    "research/minimal_core/r3/typed_handoff_adapter.py",
    "research/minimal_core/r33_r3/bound_archive.py",
)


def _need(ok, why):
    if not ok:
        raise ValueError("r66r12_observer:" + why)


def _row_bytes(row):
    return (_DUMPS(row, sort_keys=True, separators=(",", ":"),
                   ensure_ascii=False, allow_nan=False) + "\n").encode()


class _BoundedLog:
    """Exclusive append-only file, reserving space for a terminal record."""
    def __init__(self, path, cap, header):
        self.path = Path(path)
        self.cap = cap
        self.reserve = 16384
        self.written = 0
        self.rows = 0
        self.dropped = 0
        self.byte_limit_reached = False
        self.fd = os.open(self.path, os.O_WRONLY | os.O_APPEND | os.O_CREAT |
                          os.O_EXCL | os.O_NOFOLLOW, 0o600)
        self.append(header)

    def append(self, row, terminal=False):
        data = _row_bytes(row)
        limit = self.cap if terminal else self.cap - self.reserve
        if self.written + len(data) > limit:
            self.dropped += 1
            self.byte_limit_reached = True
            if terminal:
                raise ValueError("r66r12_observer:terminal_reserve")
            return False
        view = memoryview(data)
        while view:
            count = os.write(self.fd, view)
            _need(count > 0, "short_write")
            view = view[count:]
        self.written += len(data)
        self.rows += 1
        return True

    def close(self, footer):
        if self.fd is None:
            return
        try:
            footer = dict(footer, byte_limit_reached=self.byte_limit_reached,
                          dropped_rows=self.dropped,
                          bytes_before_terminal=self.written)
            self.append(footer, terminal=True)
            os.fsync(self.fd)
        finally:
            os.close(self.fd)
            self.fd = None


def _empty_site():
    return dict(calls=0, exceptions=0, encode_cpu_ns=0,
                hit_cpu_ns=0, miss_cpu_ns=0, bypass_cpu_ns=0,
                unclassified_cpu_ns=0,
                **{name: 0 for name in _COUNTERS})


class _SharedObservation:
    def __init__(self, session, memo):
        self.session = session
        self.memo = memo
        self.calls = 0
        self.windows = 0
        self.dropped_windows = 0
        self.last_report = None
        self.total = {site: _empty_site() for site in session.sites}
        self.window = {site: _empty_site() for site in session.sites}
        self.window_calls = 0
        self.log = _BoundedLog(
            session.out / ("r66-r12-shared-cost-" + session.mode + ".jsonl"),
            _WINDOW_BYTES,
            dict(session.header, type="header", schema="r66-r12-shared-cost-v1",
                 window_calls=_WINDOW_CALLS, max_windows=_MAX_WINDOWS,
                 file_byte_cap=_WINDOW_BYTES, exact_algorithm_unchanged=True,
                 raw_inputs_recorded=False, keys_recorded=False,
                 timer_scope="original_Shared_encode_call_only",
                 timer_overhead_not_subtracted=True),
        )

    def record(self, site, before, after, elapsed, failed):
        _need(site in self.total, "unobserved_site")
        _need(elapsed >= 0, "negative_cpu_interval")
        deltas = tuple(b - a for a, b in zip(before, after))
        _need(all(x >= 0 for x in deltas), "counter_regression")
        # An original failure may occur before a cache outcome is assigned.
        _need(sum(deltas[:3]) in ((0, 1) if failed else (1,)), "call_outcome")
        outcome = ("hit" if deltas[0] else "miss" if deltas[1] else
                   "bypass" if deltas[2] else "unclassified")
        self.calls += 1
        self.window_calls += 1
        for row in (self.total[site], self.window[site]):
            row["calls"] += 1
            row["exceptions"] += int(failed)
            row["encode_cpu_ns"] += elapsed
            row[outcome + "_cpu_ns"] += elapsed
            for name, value in zip(_COUNTERS, deltas):
                row[name] += value
        if self.window_calls == _WINDOW_CALLS:
            self.flush_window(partial=False)

    def flush_window(self, partial):
        if self.window_calls == 0:
            return
        row = dict(type="window", seq=self.windows + 1,
                   first_call=self.calls - self.window_calls + 1,
                   last_call=self.calls, calls=self.window_calls,
                   cpu_ns=_CPU(), partial=partial, sites=self.window)
        if self.windows < _MAX_WINDOWS and self.log.append(row):
            self.windows += 1
        else:
            self.dropped_windows += 1
        self.window = {site: _empty_site() for site in self.session.sites}
        self.window_calls = 0

    def summary(self):
        return dict(calls=self.calls, windows_written=self.windows,
                    dropped_windows=self.dropped_windows, sites=self.total,
                    max_windows=_MAX_WINDOWS,
                    algorithm_unchanged=True, raw_inputs_recorded=False,
                    cache_keys_recorded=False,
                    observation_inside_original_resource_budget=True)

    def finish(self, callback_failed):
        self.flush_window(partial=True)
        self.log.close(dict(type="terminal", cpu_ns=_CPU(),
                            callback_exception=callback_failed,
                            observation=self.summary(),
                            original_report_observed=self.last_report is not None,
                            original_report=self.last_report,
                            performance_certified=False,
                            qualification_certified=False))


class ObservationSession:
    def __init__(self, *, out, kind, mode, root_head, root_tree, source_pins,
                 root_path=None, sites=_SITES):
        _need(kind in ("old", "fresh") and mode in ("normal", "optimized"), "scope")
        _need(bool(sys.flags.optimize) == (mode == "optimized"), "python_mode")
        self.out = Path(out)
        self.mode = mode
        self.sites = tuple(sites)
        _need(self.sites == _SITES, "site_domain")
        self.prefix = str(Path(root_path).resolve()) + "/" if root_path else None
        self.samples = 0
        self.sample_attempts = 0
        self.shared = []
        self.start_cpu = _CPU()
        self.header = dict(
            kind=kind, mode=mode, boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
            pid=os.getpid(), ppid=os.getppid(),
            start_ticks=int(Path("/proc/self/stat").read_text().split(") ",1)[1].split()[19]),
            root_head=root_head,
            root_tree=root_tree, source_pins=dict(source_pins),
            cpu_ns=self.start_cpu, authority=False, execution_permission=False,
            production_activation=False, diagnostic_only=True,
            cpu_clock_resolution_seconds=time.get_clock_info("process_time").resolution,
            canonical_scoped_live_reexecution_certified=False,
            independent_runner_certified=False,
        )
        self.profile = _BoundedLog(
            self.out / ("r66-r12-profile-" + mode + ".jsonl"),
            _STACK_BYTES,
            dict(self.header, type="header", schema="r66-r12-cpu-stack-v1",
                 interval_cpu_seconds=_INTERVAL, max_samples=_MAX_SAMPLES,
                 max_frames=16, file_byte_cap=_STACK_BYTES,
                 sampling_not_exact_function_cost=True),
        )

    def sample(self, signum, frame):
        self.sample_attempts += 1
        if self.samples >= _MAX_SAMPLES or self.profile.byte_limit_reached:
            signal.setitimer(signal.ITIMER_PROF, 0)
            return
        stack = []
        while frame is not None and len(stack) < 16:
            code = frame.f_code
            path = code.co_filename
            if self.prefix and path.startswith(self.prefix):
                path = path[len(self.prefix):]
            else:
                path = "external:" + path.rsplit("/", 1)[-1]
            stack.append([path, code.co_name, frame.f_lineno])
            frame = frame.f_back
        if self.profile.append(dict(type="sample", seq=self.samples + 1,
                                    cpu_ns=_CPU(), stack=stack)):
            self.samples += 1
        if self.samples >= _MAX_SAMPLES or self.profile.byte_limit_reached:
            signal.setitimer(signal.ITIMER_PROF, 0)

    def new_shared(self, memo):
        _need(len(self.shared) == 0, "multiple_actual_shared_instances")
        observer = _SharedObservation(self, memo)
        self.shared.append(observer)
        return observer

    def finish(self, failed, exception_type):
        try:
            for observer in self.shared:
                observer.finish(failed)
        finally:
            self.profile.close(dict(
                type="terminal", cpu_ns=_CPU(), samples=self.samples,
                sample_attempts=self.sample_attempts,
                sample_limit_reached=self.samples == _MAX_SAMPLES,
                callback_exception=failed, exception_type=exception_type,
                shared_instances=len(self.shared),
                elapsed_callback_and_observer_cpu_ns=_CPU() - self.start_cpu,
                observer_cpu_not_subtracted=True,
                performance_certified=False, qualification_certified=False,
            ))


def make_observed_shared(r8, session, expected_minimum=128):
    """Subclass unchanged Shared; R8 selftest(minimum=256) stays unobserved.

    Install only in the R10 -> R9 live load chain. The returned class calls
    super().encode exactly once and retains every original guard and recheck.
    """
    _need(expected_minimum == 128, "selected_minimum")
    original = r8.Shared

    class ObservedShared(original):
        def __init__(self, r6, minimum):
            super().__init__(r6, minimum)
            self._r12_observer = session.new_shared(self) if minimum == expected_minimum else None

        def encode(self, site, value):
            observer = self._r12_observer
            if observer is None:
                return super().encode(site, value)
            before = tuple(getattr(self, name) for name in _COUNTERS)
            start = _CPU()
            failed = False
            try:
                return super().encode(site, value)
            except BaseException:
                failed = True
                raise
            finally:
                elapsed = _CPU() - start
                after = tuple(getattr(self, name) for name in _COUNTERS)
                observer.record(site, before, after, elapsed, failed)

        def report(self):
            result = super().report()
            if self._r12_observer is not None:
                self._r12_observer.last_report = dict(result)
                result["r12_cost_observation"] = self._r12_observer.summary()
            return result

    return ObservedShared


def run_observed(callback, **scope):
    """Call callback(session) once inside the existing worker resource bounds.

    SIGKILL cannot produce a terminal record. A missing/truncated terminal is
    partial evidence and must never be interpreted as successful completion.
    """
    _need(signal.getitimer(signal.ITIMER_PROF) == (0.0, 0.0), "timer_owned")
    _need(signal.getsignal(signal.SIGPROF) == signal.SIG_DFL, "signal_owned")
    session = ObservationSession(**scope)
    handler = session.sample
    signal.signal(signal.SIGPROF, handler)
    signal.setitimer(signal.ITIMER_PROF, _INTERVAL, _INTERVAL)
    failed = False
    exception_type = None
    try:
        return callback(session)
    except BaseException as exc:
        failed = True
        exception_type = type(exc).__name__
        raise
    finally:
        signal.setitimer(signal.ITIMER_PROF, 0)
        current = signal.getsignal(signal.SIGPROF)
        signal.signal(signal.SIGPROF, signal.SIG_DFL)
        try:
            _need(current is handler, "signal_handler_changed")
        finally:
            session.finish(failed, exception_type)


def worker(kind,repo,root,out,mode,*args):
    need(kind in ("old","fresh") and mode=="normal" and repo==root and os.geteuid()>0 and not sys.flags.optimize,"worker_scope")
    m=r10_at();old_r9=m.r9_at
    source_pins={D+R10_SOURCE:R10_BLOB,D+R3_SOURCE:R3_BLOB,D+HERE.name:blob(HERE.read_bytes())}
    def run(session):
        def r9_with_observer():
            r=old_r9();original_seal=r.seal_worker
            def seal(*a):
                # R10 has already installed its shared-cap split here.
                original_r8=r.r8_at
                def r8_with_observer():
                    module=original_r8()
                    need((module.CAP,module.ENTRIES)==(m.SHARED_CAP,m.SHARED_ENTRIES),"retained_cache_partition")
                    module.Shared=make_observed_shared(module,session)
                    return module
                r.r8_at=r8_with_observer
                return original_seal(*a)
            r.seal_worker=seal
            return r
        m.r9_at=r9_with_observer
        return m.worker(kind,repo,root,out,mode,*args)
    return run_observed(run,out=out,kind=kind,mode=mode,root_head=MAIN,root_tree=TREE,source_pins=source_pins,root_path=root)

def read_stream(path,cap,max_rows):
    need(path.is_file() and not path.is_symlink() and 0<path.stat().st_size<=cap,"bounded_stream")
    b=path.read_bytes();parts=b.splitlines();tail=not b.endswith(b"\n")
    if tail:parts=parts[:-1]
    need(0<len(parts)<=max_rows,"stream_row_count")
    rows=[json.loads(x) for x in parts]
    need(rows[0]["type"]=="header","stream_header")
    return rows,dict(sha256=h(b),bytes=len(b),truncated_tail=tail)

def header_check(v,kind,source_pins):
    need(v["kind"]==kind and v["mode"]=="normal" and v["boot"]==boot() and v["root_head"]==MAIN and v["root_tree"]==TREE and v["source_pins"]==source_pins and v["diagnostic_only"] is True and v["canonical_scoped_live_reexecution_certified"] is v["independent_runner_certified"] is v["authority"] is v["execution_permission"] is v["production_activation"] is False,"observation_binding")

def profile_audit(path,kind,source_pins):
    from collections import Counter
    rows,meta=read_stream(path,_STACK_BYTES,_MAX_SAMPLES+2)
    head=rows[0];header_check(head,kind,source_pins)
    need(head["schema"]=="r66-r12-cpu-stack-v1" and head["interval_cpu_seconds"]==_INTERVAL and head["max_samples"]==_MAX_SAMPLES and head["max_frames"]==16 and head["file_byte_cap"]==_STACK_BYTES,"profile_contract")
    leaf=Counter();inclusive=Counter();last=head["cpu_ns"];n=0;terminal=None
    for row in rows[1:]:
        need(terminal is None and row["cpu_ns"]>=last,"profile_order");last=row["cpu_ns"]
        if row["type"]=="terminal":
            need(row["samples"]==n and row["performance_certified"] is row["qualification_certified"] is False,"profile_terminal")
            terminal=row;continue
        n+=1
        need(row["type"]=="sample" and row["seq"]==n and 0<len(row["stack"])<=16,"profile_sample")
        keys=[]
        for frame in row["stack"]:
            need(type(frame) is list and len(frame)==3 and type(frame[0]) is type(frame[1]) is str and type(frame[2]) is int,"profile_frame")
            keys.append(frame[0]+":"+frame[1])
        leaf[keys[0]]+=1;inclusive.update(set(keys))
    return dict(**meta,header=head,samples=n,terminal=terminal,partial=terminal is None or meta["truncated_tail"],top_leaf=leaf.most_common(25),top_inclusive=inclusive.most_common(25))

def cost_audit(path,kind,source_pins):
    rows,meta=read_stream(path,_WINDOW_BYTES,_MAX_WINDOWS+2)
    head=rows[0];header_check(head,kind,source_pins)
    need(head["schema"]=="r66-r12-shared-cost-v1" and head["window_calls"]==_WINDOW_CALLS and head["max_windows"]==_MAX_WINDOWS and head["file_byte_cap"]==_WINDOW_BYTES and head["exact_algorithm_unchanged"] is True and head["raw_inputs_recorded"] is head["keys_recorded"] is False,"cost_contract")
    total={s:_empty_site() for s in _SITES};last=0;n=0;terminal=None;pressure=0
    for row in rows[1:]:
        need(terminal is None,"cost_after_terminal")
        if row["type"]=="terminal":terminal=row;continue
        n+=1
        need(row["type"]=="window" and row["seq"]==n and row["first_call"]==last+1 and row["calls"]==row["last_call"]-last and 0<row["calls"]<=_WINDOW_CALLS and set(row["sites"])==set(_SITES),"window_order")
        last=row["last_call"]
        need(sum(v["calls"] for v in row["sites"].values())==row["calls"],"window_calls")
        for site,v in row["sites"].items():
            need(set(v)==set(total[site]) and all(type(x) is int and x>=0 for x in v.values()),"cost_counter_domain")
            need(v["hits"]+v["misses"]+v["bypasses"]<=v["calls"]<=v["hits"]+v["misses"]+v["bypasses"]+v["exceptions"],"cost_outcomes")
            need(v["encode_cpu_ns"]==sum(v[k+"_cpu_ns"] for k in ("hit","miss","bypass","unclassified")),"outcome_CPU_sum")
            for key,value in v.items():total[site][key]+=value
        pressure+=int(any(v["evictions"]>0 for v in row["sites"].values()))
    if terminal is not None:
        ob=terminal["observation"]
        need(ob["windows_written"]==n and ob["dropped_windows"]==0 and ob["calls"]==last and ob["sites"]==total and ob["algorithm_unchanged"] is True and terminal["performance_certified"] is terminal["qualification_certified"] is False and terminal["dropped_rows"]==0 and terminal["byte_limit_reached"] is False,"window_terminal")
        if terminal["original_report_observed"]:
            original=terminal["original_report"]
            for counter,label in (("hits","hits"),("misses","misses"),("bypasses","bypasses"),("evictions","evictions"),("rechecks","periodic_and_overlap_rechecks"),("cross_hits","cross_site_hits")):
                need(sum(v[counter] for v in total.values())==original[label],"original_counters:"+counter)
    return dict(**meta,header=head,windows=n,observed_calls=last,pressure_windows=pressure,sites=total,terminal=terminal,partial=terminal is None or meta["truncated_tail"])

def analyze(repo,root,out):
    m=r10_at();r=m.r9_at();r.candidate_check(root);r.fixture_check(root,out/"reexecution")
    prior=read(out/"r66-r12-parent-audit.json")
    need(prior["exact_git_bytes"] is True and prior["normalized_prior_self_organization_outcome"]=="NO_CHANGE" and prior["rollback_performed"] is False,"prior")
    source_pins={D+R10_SOURCE:R10_BLOB,D+R3_SOURCE:R3_BLOB,D+HERE.name:blob(HERE.read_bytes())}
    profiles={};costs={};bindings={}
    for kind,sub in (("old","crash"),("fresh","fresh")):
        base=out/"reexecution/replay"/sub
        p=base/"r66-r12-profile-normal.jsonl";c=base/"r66-r12-shared-cost-normal.jsonl"
        profiles[kind]=profile_audit(p,kind,source_pins) if p.is_file() else None
        costs[kind]=cost_audit(c,kind,source_pins) if c.is_file() else None
        if profiles[kind] is not None and costs[kind] is not None:
            need(profiles[kind]["header"]["pid"]==costs[kind]["header"]["pid"],"observation_PID")
        q=base/"r66-r9-shared-normal.json";z=base/"r66-r10-restore-normal.json"
        if q.is_file() and z.is_file():
            shared=read(q);restored=read(z);co=costs[kind];pr=profiles[kind]
            need(pr is not None and co is not None and pr["header"]["pid"]==co["header"]["pid"]==shared["pid"]==restored["pid"] and shared["boot"]==restored["boot"]==boot() and shared["root_head"]==restored["root_head"]==MAIN and shared["root_tree"]==restored["root_tree"]==TREE and shared["kind"]==restored["kind"]==kind and shared["mode"]==restored["mode"]=="normal" and shared["audit_error"] is restored["audit_error"] is None,"retained_worker_binding")
            need(co["terminal"] is not None and co["terminal"]["original_report_observed"] is True and {k:v for k,v in shared["stats"].items() if k!="r12_cost_observation"}==co["terminal"]["original_report"],"shared_report_reconstruction")
            need(all(shared["calls"][s]==co["sites"][s]["calls"] for s in _SITES) and shared["stats"]["peak_accounted_cache_bytes"]<=m.SHARED_CAP and shared["stats"]["entries"]<=m.SHARED_ENTRIES and restored["stats"]["peak_accounted_cache_bytes"]<=m.RESTORE_CAP and restored["stats"]["entries"]<=m.RESTORE_ENTRIES and shared["current_read_checks_skipped"] is shared["qualification_results_cached"] is restored["current_read_checks_skipped"] is restored["qualification_results_cached"] is False,"original_budget_checks")
            meter_path=base/("r62-normal.json" if kind=="old" else "cgroup-normal.json")
            meter_binding=None
            if meter_path.is_file():
                meter_doc=read(meter_path);meter=meter_doc["cgroup"] if kind=="old" else meter_doc
                identity=meter["root_identity"]
                need(meter["boot_id"]==boot() and meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and all(identity[k]==pr["header"][k]==co["header"][k] for k in ("pid","ppid","start_ticks")),"native_meter_identity")
                meter_binding=dict(path=meter_path.relative_to(out).as_posix(),sha256=h(meter_path.read_bytes()),root_identity=identity,limits=meter["limits"])
            bindings[kind]=dict(shared_sha256=h(q.read_bytes()),restore_sha256=h(z.read_bytes()),worker_cpu_ns=restored["worker_cpu_ns"],shared_stats=shared["stats"],restore_stats=restored["stats"],pid=shared["pid"],native_meter_binding=meter_binding)
        else:bindings[kind]=None
    cp=out/"r65-cycle-normal.json";cycle=read(cp)
    need(cycle["boot"]==boot() and cycle["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and cycle["poll_interval_ms"]==20 and cycle["total_cpu_usec"]==cycle["cgroup_cpu"]["usage_usec"]+cycle["monitor_cpu_usec"],"unchanged_cycle_accounting")
    need(os.environ["PROBE_OUTCOME"] in ("success","failure"),"probe_outcome")
    # A completed diagnostic needs an actual observed old worker and pressure.
    # It does not require or imply a successful Native cycle.
    enough=profiles["old"] is not None and profiles["old"]["samples"]>=20 and costs["old"] is not None and costs["old"]["observed_calls"]>496 and costs["old"]["pressure_windows"]>0 and bindings["old"] is not None and bindings["old"]["native_meter_binding"] is not None
    result=dict(status="R66_R12_BOUNDED_NATIVE_COST_OBSERVED" if enough else "R66_R12_DIAGNOSTIC_HOLD",canonical_root=MAIN,canonical_tree=TREE,source_pins=source_pins,prior_audit_sha256=h((out/"r66-r12-parent-audit.json").read_bytes()),prior_R11_outcome="NO_CHANGE",prior_R11_record_preserved=True,prior_R10_independent_failure_preserved=True,new_candidate_selected=None,active_now=False,future_only=True,profiles=profiles,call_costs=costs,retained_worker_reports=bindings,cycle_sha256=h(cp.read_bytes()),cycle_observation=cycle,probe_step_outcome=os.environ["PROBE_OUTCOME"],diagnostic_observation_complete=enough,normal_mode_only=True,optimized_native_not_observed=True,instrumented_execution_only=True,observer_cpu_not_subtracted=True,sampling_not_exact_function_cost=True,original_cache_algorithm_unchanged=True,resource_contract_changed=False,raw_inputs_or_keys_recorded=False,full_event_trace_captured=False,optimization_speedup_certified=False,canonical_scoped_live_reexecution_certified=False,canonical_scoped_qualification_observed=False,independent_runner_certified=False,**FLAGS)
    put(out/"r66-r12-result.json",result)
    need(enough,"insufficient_actual_observation")
    print(result["status"],"Native cycle outcome:",result["probe_step_outcome"],flush=True)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("outer","inner"):
        m=r10_at();m.HERE=HERE;m.live_plan(Path(sys.argv[4]).resolve())
        m.r9_at().cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="seal-worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    elif op=="analyze":analyze(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
