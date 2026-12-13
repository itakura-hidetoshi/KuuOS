"""R20: R14 observation with explicit R19 type-walk contract and original seal.

The only allowed serializer is NO_CHANGE. The installed call wrappers and their
seven-target/four-context accounting are the exact retained R8 implementation.
R10's acceptance helper is constructed before installation and audited only at
installation, reports and removal; it is never called from an application call.
Omitted acceptance counts and dispatch timings are NO_DATA, not zero. The raw
R8 report keeps its own scope and source identity in a separate report field.
No input/result cache, changed current read, HMAC bypass or Native claim is made.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""

import copy
import hashlib
import importlib.util
import os
from pathlib import Path
import sys
import threading


HERE = Path(__file__).resolve()
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
SCHEMA = "r66-r17-r20-native-cost-v1"
RETAINED_FILE = "r66_r17_r20_native_cost_inner.py"
RETAINED_BLOB = "a85a75b7848d54c5d2aef6c3cbc7c2668ba8cf3d"
ACCEPTANCE_FILE = "r66_r17_r20_acceptance_guard.py"
ACCEPTANCE_BLOB = "3ff78bf02bdf5c3fa976a5fe94809b074c82e66e"
RETAINED_SOURCE_BLOBS = {RETAINED_FILE: RETAINED_BLOB, ACCEPTANCE_FILE: ACCEPTANCE_BLOB}
HELPER_SOURCE_PINS = {
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/r22/lifecycle_common.py": "2724d61bf605936d6fed48715a5c9215791dc265",
}
OMISSION_STATUS = "NO_DATA_OMITTED"
MAX_OBSTRUCTIONS = 32
FLAGS = dict(input_or_output_retained=False, result_cache_created=False,
    original_function_results_reused=False, current_reads_skipped=False,
    qualification_results_cached=False, authority=False, execution_permission=False,
    production_activation=False, current_main_certified=False,
    independent_runner_certified=False, original_native_oracle_executed=False,
    complete_lifetime_claimed=False, performance_adoption_certified=False)


def need(value, reason):
    if not value:
        raise ValueError("r66r17r14_native_cost:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _source(path, expected=None):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "source_path:" + path.name)
    data = path.read_bytes()
    need(expected is None or blob(data) == expected, "source_blob:" + path.name)
    return data


def _fresh_module(filename, expected, name):
    path = HERE.parent / filename
    data = _source(path, expected)
    spec = importlib.util.spec_from_file_location(name, path)
    need(spec is not None and spec.loader is not None, "source_loader:" + filename)
    module = importlib.util.module_from_spec(spec)
    # Compile the checked bytes, never a cached export or a timestamp-based pyc.
    exec(compile(data, str(path), "exec", optimize=sys.flags.optimize), vars(module))
    need(Path(module.__file__) == path, "loaded_source_path:" + filename)
    return module, data


class NativeCostObserver:
    """Finite NO_CHANGE adapter. The exact inner R20 observer and its explicit type-check replacement own the hot path."""

    def __init__(self, root, serializer_choice="NO_CHANGE", context=None, measurement_keys=None):
        need(serializer_choice == "NO_CHANGE" and measurement_keys is None,
             "compact_requires_NO_CHANGE_without_measurement_keys")
        self.root = Path(root).resolve()
        self.owner_pid, self.owner_thread = os.getpid(), threading.get_ident()
        self._context = {} if context is None else copy.deepcopy(context)
        need(type(self._context) is dict, "context")
        self._adapter_source = _source(HERE)
        self._adapter_blob = blob(self._adapter_source)
        self._retained_module, retained_bytes = _fresh_module(
            RETAINED_FILE, RETAINED_BLOB, "r66_r17_r14_bound_r8_observer")
        helper_bytes = _source(HERE.parent / ACCEPTANCE_FILE, ACCEPTANCE_BLOB)
        self._helper_module = None
        self._sources = {HERE: self._adapter_source,
            HERE.parent / RETAINED_FILE: retained_bytes,
            HERE.parent / ACCEPTANCE_FILE: helper_bytes}
        self._retained = self._retained_module.NativeCostObserver(self.root)
        self._helper = self._helper_report = None
        self._obstructions = set()
        self._saturated = False
        self._installed_once = self._closed = False

    def _owner(self):
        return os.getpid() == self.owner_pid and threading.get_ident() == self.owner_thread

    def _obstruct(self, label):
        if len(self._obstructions) < MAX_OBSTRUCTIONS:
            self._obstructions.add(label)
        else:
            self._saturated = True

    def _audit(self):
        if not self._owner():
            return False
        for path, expected in self._sources.items():
            try:
                if path.is_symlink() or path.resolve() != path or path.read_bytes() != expected:
                    self._obstruct("source_drift:" + path.name)
            except OSError:
                self._obstruct("source_unavailable:" + path.name)
        if self._helper is not None:
            try:
                self._helper_report = self._helper.report()
                for reason in self._helper_report["obstructions"]:
                    self._obstruct("acceptance_helper:" + reason)
                if not self._helper_report["source_contract_ok"]:
                    self._obstruct("acceptance_helper_contract")
                if self._helper_report["fast_calls"] != 0:
                    self._obstruct("unexpected_checked_encoding")
            except Exception as error:
                self._helper_report = None
                self._obstruct("acceptance_helper_audit_failure:" + type(error).__name__)
        return not self._obstructions and not self._saturated

    def install(self):
        need(self._owner() and not self._installed_once and not self._closed,
             "install_owner_or_repeated")
        core, typed = sys.modules.get("lifecycle_common"), sys.modules.get("typed_handoff_adapter")
        if core is not None and typed is not None:
            # This must precede every mutation of the original callable slots.
            self._helper_module, _ = _fresh_module(
                ACCEPTANCE_FILE, ACCEPTANCE_BLOB, "r66_r17_r14_bound_acceptance")
            self._helper = self._helper_module.AcceptanceSerialization(self.root, core, typed)
        self._retained.install()
        self._installed_once = True
        try:
            if self._helper is not None:
                self._helper.bind_type_walk(self._retained._type_walk)
                self._helper.bind_aliases(core.seal, typed.seal, core.replay_rows)
            need(self._audit(), "installation_source_or_helper_contract")
        except BaseException:
            self._retained.uninstall()
            if self._helper is not None:
                self._helper.deactivate()
            self._closed = True
            raise
        return self

    def report(self):
        foreign = not self._owner()
        if not foreign:
            self._audit()
        retained = self._retained.report()
        helper = None if foreign else copy.deepcopy(self._helper_report)
        return dict(schema=SCHEMA, fixed_execution_root=ROOT, fixed_execution_tree=TREE,
            observer_blob=self._adapter_blob, retained_observer_blob=RETAINED_BLOB,
            serializer_helper_blob=ACCEPTANCE_BLOB,
            retained_source_blobs=dict(RETAINED_SOURCE_BLOBS),
            owner_pid=self.owner_pid, owner_thread=self.owner_thread,
            reporter_pid=os.getpid(), reporter_thread=threading.get_ident(), foreign_owner=foreign,
            installed=retained["installed"], installed_once=self._installed_once,
            source_contract_ok=(not foreign and not self._obstructions and not self._saturated
                                and retained["source_contract_ok"]),
            obstructions=[] if foreign else sorted(self._obstructions),
            counter_saturated=self._saturated,
            serializer_choice="NO_CHANGE", serializer_context=copy.deepcopy(self._context),
            serializer=None, serializer_status=OMISSION_STATUS,
            heldout_boundary=None, heldout_boundary_status=OMISSION_STATUS,
            dispatch_cpu_ns=None, dispatch_cpu_status=OMISSION_STATUS,
            dispatch_timing_scope=None, acceptance_domain_checks_performed=False,
            acceptance_caller_frame_observed=False, acceptance_dispatch_performed=False,
            diagnostic_measurement_filter=False, diagnostic_measurement_key_count=0,
            serializer_helper=helper,
            serializer_helper_availability=("NO_DATA_FOREIGN_OWNER" if foreign else
                "NO_DATA_NOT_IMPORTED" if self._helper is None else "BOUND"),
            serializer_helper_use="source and alias audits only; never application-call dispatch",
            retained_observer_report=retained,
            original_functions_always_called=retained["original_functions_always_called"],
            per_call_r14_code_executed=False, per_call_io=False,
            source_check_schedule="construction, installation, sparse report and uninstall",
            adapter_lifecycle_cpu_ns=None, adapter_lifecycle_cpu_status="NO_DATA_SEPARATE_BREAKDOWN",
            retained_cpu_excludes_adapter_lifecycle=True, external_total_cpu_measurement_required=True,
            **FLAGS)

    def uninstall(self):
        if not self._owner():
            return False
        self._audit()  # Helper still expects the actual installed aliases here.
        restored = self._retained.uninstall()
        if self._helper is not None:
            restored = self._helper.deactivate() and restored
        self._closed = True
        return restored


def validate_report(report, identity, previous=None):
    """Validate the unmodified R8 prefix, plus R14 omission/source/helper claims."""
    need(type(report) is dict and report["schema"] == SCHEMA
         and report["fixed_execution_root"] == ROOT and report["fixed_execution_tree"] == TREE
         and report["observer_blob"] == blob(_source(HERE))
         and report["retained_observer_blob"] == RETAINED_BLOB
         and report["serializer_helper_blob"] == ACCEPTANCE_BLOB
         and report["retained_source_blobs"] == RETAINED_SOURCE_BLOBS, "report_source_binding")
    need(report["owner_pid"] == report["reporter_pid"] == identity["pid"]
         and report["owner_thread"] == report["reporter_thread"] == identity["thread_id"]
         and report["foreign_owner"] is False and report["installed_once"] is True
         and report["source_contract_ok"] is True and report["obstructions"] == []
         and report["counter_saturated"] is False, "report_owner_and_contract")
    need(report["serializer_choice"] == "NO_CHANGE" and type(report["serializer_context"]) is dict
         and report["original_functions_always_called"] is True
         and report["acceptance_domain_checks_performed"] is False
         and report["acceptance_caller_frame_observed"] is False
         and report["acceptance_dispatch_performed"] is False
         and report["diagnostic_measurement_filter"] is False
         and report["diagnostic_measurement_key_count"] == 0
         and report["per_call_r14_code_executed"] is False and report["per_call_io"] is False
         and all(report[key] is value for key, value in FLAGS.items()), "compact_nonreuse_scope")
    need(report["serializer"] is None and report["serializer_status"] == OMISSION_STATUS
         and report["heldout_boundary"] is None and report["heldout_boundary_status"] == OMISSION_STATUS
         and report["dispatch_cpu_ns"] is None and report["dispatch_cpu_status"] == OMISSION_STATUS
         and report["dispatch_timing_scope"] is None, "omitted_diagnostics_are_not_zero")
    need(report["adapter_lifecycle_cpu_ns"] is None
         and report["adapter_lifecycle_cpu_status"] == "NO_DATA_SEPARATE_BREAKDOWN"
         and report["retained_cpu_excludes_adapter_lifecycle"] is True
         and report["external_total_cpu_measurement_required"] is True, "lifecycle_timing_scope")
    retained, _ = _fresh_module(RETAINED_FILE, RETAINED_BLOB, "r66_r17_r14_validate_r8")
    _source(HERE.parent / ACCEPTANCE_FILE, ACCEPTANCE_BLOB)
    nested = report["retained_observer_report"]
    need(nested["observer_blob"] == RETAINED_BLOB and report["installed"] is nested["installed"],
         "retained_source_and_lifecycle")
    result = retained.validate_report(nested, identity,
        None if previous is None else previous["retained_observer_report"])
    helper = report["serializer_helper"]
    helper_expected = all(nested["targets"][label]["availability"] == "BOUND"
                          for label in ("replay_rows", "seal"))
    if helper_expected:
        need(report["serializer_helper_availability"] == "BOUND" and type(helper) is dict
             and helper["schema"] == "r66-r17-r20-acceptance-guard-v1"
             and helper["fixed_execution_root"] == ROOT and helper["source_pins"] == HELPER_SOURCE_PINS
             and helper["helper_blob"] == ACCEPTANCE_BLOB
             and helper["owner_pid"] == identity["pid"] and helper["owner_thread"] == identity["thread_id"]
             and helper["foreign_owner"] is False and helper["bound"] is True
             and helper["closed"] is (not nested["installed"])
             and helper["source_contract_ok"] is True and helper["obstructions"] == []
             and type(helper["fast_calls"]) is int and helper["fast_calls"] == 0
             and helper["original_replay_code_unchanged"] is True
             and helper["type_walk_candidate_bound"] is True
             and helper["unsupported_inputs_original"] is True
             and helper["new_cache_created"] is False and helper["result_cache_entries"] == 0
             and helper["qualification_cached"] is False and helper["authority"] is False
             and helper["generic_seal_equivalence_claimed"] is False
             and helper["per_call_file_io"] is False and helper["inputs_or_results_retained"] is False,
             "helper_source_alias_and_nonexecution_contract")
    else:
        need(helper is None and report["serializer_helper_availability"] == "NO_DATA_NOT_IMPORTED",
             "helper_missing_is_not_zero")
    if previous is not None:
        need(previous["observer_blob"] == report["observer_blob"]
             and previous["retained_source_blobs"] == report["retained_source_blobs"]
             and previous["serializer_choice"] == report["serializer_choice"]
             and previous["serializer_context"] == report["serializer_context"]
             and previous["serializer_helper_availability"] == report["serializer_helper_availability"],
             "same_compact_observer_prefix")
    return dict(schema="r66-r17-r20-native-cost-validation-v1", status="PASS",
        retained_validation=result, acceptance_diagnostics_status=OMISSION_STATUS,
        serializer_choice="NO_CHANGE", original_native_oracle_executed=False,
        complete_lifetime_claimed=False, performance_adoption_certified=False)
