"""R17 R8 sparse parent Shared and auxiliary cost prefixes, within the original cycle budget.
Aggregate counters only; no function arguments, cache entries or results.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json
import os
from pathlib import Path
import sys
import tempfile
import threading
import time

KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
POLICY = dict(interval_ns=3_000_000_000, progress_every_calls=1024,
              limit_records=128, limit_bytes=2*1024*1024,
              reserved_records=2, reserved_bytes=128*1024)

def need(value, reason):
    if not value:
        raise ValueError("r66r17r10_parent_prefix:" + reason)

def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()

class ParentCostCheckpoints:
    def __init__(self, out, context, *, clock_ns=None):
        self.context = dict(context)
        self.owner = (os.getpid(), threading.get_ident())
        need(context["pid"] == self.owner[0] and context["thread_id"] == self.owner[1]
             and context["kind"] in ("old", "fresh")
             and context["mode"] in ("normal", "optimized")
             and context["trial"] in ("control", "candidate"), "owner_context")
        self.clock_ns = time.monotonic_ns if clock_ns is None else clock_ns
        self.path = Path(out) / ("r66-r17-r10-parent-cost-" + context["mode"]
                                + "-" + str(self.owner[0]) + ".jsonl")
        self.file = self.path.open("xb", buffering=0)
        self.observer = self.auxiliary = None
        self.sequence = self.bytes = self.own_cpu_ns = self.progress_polls = 0
        self.sampling_skips = self.obstruction_skips = 0
        self.last_ns = self.obstruction = None
        self.terminal = False

    def bind_aux(self, auxiliary):
        need(self.auxiliary is None and self.observer is None and self.sequence == 0,
             "single_auxiliary_before_shared")
        self.auxiliary = auxiliary

    def bind(self, observer):
        need(self.observer is None and self.auxiliary is not None and self.sequence == 0, "single_observer")
        self.observer = observer
        self.append("installed", reason="initial")

    def progress(self):
        need((os.getpid(), threading.get_ident()) == self.owner, "progress_owner")
        self.progress_polls += 1
        if self.obstruction is not None:
            self.obstruction_skips += 1
            return
        now = self.clock_ns()
        if self.last_ns is None or now-self.last_ns >= POLICY["interval_ns"]:
            self.append("interval", reason="interval", now=now)
        else:
            self.sampling_skips += 1

    def _record(self, event, reason, now, terminal, compact=False):
        report = None if compact else self.observer.report()
        auxiliary = None if compact else self.auxiliary.report()
        return dict(schema="r66-r17-r10-parent-cost-prefix-v1", sequence=self.sequence,
            event=event, reason=reason, terminal=terminal, context=self.context,
            monotonic_ns=now, process_cpu_ns=time.process_time_ns(),
            checkpoint_cpu_ns_before=self.own_cpu_ns, policy=POLICY,
            progress_polls=self.progress_polls, sampling_skips=self.sampling_skips,
            obstruction_skips=self.obstruction_skips, observation_obstruction=self.obstruction,
            snapshot_report_compact=compact, wrapper_cost=report, wrapper_aux_cost=auxiliary,
            prefix_only=True, complete_lifetime_claimed=False,
            observer_metadata_only=True, cached_results_transferred=False,
            current_reads_skipped=False, authority=False, execution_permission=False,
            current_main_certified=False, independent_runner_certified=False)

    def _write(self, row):
        data = raw(row)
        need(self.sequence < POLICY["limit_records"]
             and self.bytes + len(data) <= POLICY["limit_bytes"], "reserved_capacity")
        need(self.file.write(data) == len(data), "complete_write")
        os.fsync(self.file.fileno())
        self.sequence += 1
        self.bytes += len(data)
        self.last_ns = row["monotonic_ns"]
        self.terminal |= row["terminal"]

    def _obstruct(self, reason, now):
        if self.obstruction is None:
            self.obstruction = reason
            self._write(self._record("observation_obstruction", "obstruction", now, False, True))

    def append(self, event, *, reason, terminal=False, now=None):
        need((os.getpid(), threading.get_ident()) == self.owner, "append_owner")
        if self.terminal:
            return
        started = time.process_time_ns()
        now = self.clock_ns() if now is None else now
        try:
            if terminal:
                row = self._record(event, reason, now, True, self.obstruction is not None)
                if self.bytes + len(raw(row)) > POLICY["limit_bytes"]:
                    self._obstruct("terminal_byte_limit", now)
                    row = self._record(event, reason, now, True, True)
                self._write(row)
            elif self.obstruction is not None:
                self.obstruction_skips += 1
            elif self.sequence >= POLICY["limit_records"]-POLICY["reserved_records"]:
                self._obstruct("record_limit", now)
            else:
                row = self._record(event, reason, now, False)
                if self.bytes+len(raw(row)) > POLICY["limit_bytes"]-POLICY["reserved_bytes"]:
                    self._obstruct("byte_limit", now)
                else:
                    self._write(row)
        finally:
            self.own_cpu_ns += time.process_time_ns()-started

    def finish(self, failed):
        if self.observer is not None:
            self.append("wrapper_exception" if failed else "wrapper_returned",
                        reason="terminal", terminal=True)

    def close(self):
        self.file.close()

def validate_rows(rows, context, *, allow_obstruction=False):
    need(type(rows) is list and 1 <= len(rows) <= POLICY["limit_records"], "record_domain")
    previous = None
    for index, row in enumerate(rows):
        need(row["schema"] == "r66-r17-r10-parent-cost-prefix-v1"
             and row["sequence"] == index and row["context"] == context
             and row["policy"] == POLICY and row["prefix_only"] is True
             and row["complete_lifetime_claimed"] is False
             and all(row[k] is False for k in ("cached_results_transferred", "current_reads_skipped",
                 "authority", "execution_permission", "current_main_certified", "independent_runner_certified")),
             "identity_scope")
        for key in ("monotonic_ns", "process_cpu_ns", "checkpoint_cpu_ns_before", "progress_polls",
                    "sampling_skips", "obstruction_skips"):
            need(type(row[key]) is int and row[key] >= 0
                 and (previous is None or row[key] >= previous[key]), "monotonic:"+key)
        need(row["terminal"] is False or index == len(rows)-1, "terminal_last")
        if index == 0:
            need(row["event"] == "installed" and row["reason"] == "initial", "initial")
        elif row["event"] == "interval":
            need(row["monotonic_ns"]-previous["monotonic_ns"] >= POLICY["interval_ns"], "sparse_interval")
        if not allow_obstruction:
            need(row["observation_obstruction"] is None and row["snapshot_report_compact"] is False
                 and type(row["wrapper_cost"]) is dict and type(row["wrapper_aux_cost"]) is dict,
                 "complete_observation_record")
        previous = row
    return dict(records=len(rows), terminal_observed=rows[-1]["terminal"], prefix_only=True,
                complete_lifetime_claimed=False, authority=False, execution_permission=False)

def selftest():
    class AggregateFixture:
        def report(self):
            return dict(mechanism_fixture_only=True, calls=0, result_cached=False)
    context = dict(pid=os.getpid(), thread_id=threading.get_ident(), kind="old", mode="normal", trial="control")
    with tempfile.TemporaryDirectory() as directory:
        clock = [0]
        sink = ParentCostCheckpoints(directory, context, clock_ns=lambda: clock[0])
        sink.bind_aux(AggregateFixture())
        sink.bind(AggregateFixture())
        for _ in range(1000):
            sink.progress()
        need(sink.sequence == 1 and sink.sampling_skips == 1000, "bounded_progress_sampling")
        clock[0] = POLICY["interval_ns"]
        sink.progress()
        sink.finish(True)
        sink.close()
        rows = [json.loads(x) for x in sink.path.read_bytes().splitlines()]
        validate_rows(rows, context)
        need(len(rows) == 3 and rows[-1]["terminal"] and rows[-1]["event"] == "wrapper_exception",
             "sparse_terminal_retained")
    with tempfile.TemporaryDirectory() as directory:
        clock = [0]
        sink = ParentCostCheckpoints(directory, context, clock_ns=lambda: clock[0])
        sink.bind_aux(AggregateFixture())
        sink.bind(AggregateFixture())
        for _ in range(200):
            clock[0] += POLICY["interval_ns"]
            sink.progress()
        sink.finish(False)
        sink.close()
        rows = [json.loads(x) for x in sink.path.read_bytes().splitlines()]
        validate_rows(rows, context, allow_obstruction=True)
        need(len(rows) == 128 and sink.bytes <= POLICY["limit_bytes"]
             and rows[-1]["terminal"] and sink.obstruction == "record_limit", "reserved_terminal_on_cap")
        try:
            validate_rows(rows, context)
        except ValueError:
            pass
        else:
            need(False, "obstructed_stream_accepted")
    return dict(schema="r66-r17-r10-parent-checkpoint-mechanism-selftest-v1", status="PASS",
        sparse_progress=True, reserved_obstruction_and_terminal=True,
        bounded_records_and_bytes=True, observation_obstruction_rejected=True,
        native_executed=False, aggregate_fixture_only=True, authority=False, execution_permission=False)

if __name__ == "__main__":
    need(len(sys.argv) == 2 and sys.argv[1] == "selftest", "usage:selftest")
    print(json.dumps(selftest(), **KW))

