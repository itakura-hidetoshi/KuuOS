"""R10 source-bound serializer for one historical replay acceptance call.

This module never installs wrappers or mutates JSON/module bindings.  A versioned
observer owns those bindings and supplies the actual immediate caller frame.
The historical replay function and its authentication/transition code stay
unchanged.  Generic seal replacement and generic exception equivalence are not
claimed: adding a Python wrapper can change recursion-depth failure boundaries.
"""

import ast
import builtins
import dis
import hashlib
import json
import os
from pathlib import Path
import sys
import threading
import types


SCHEMA = "r66-r17-r20-acceptance-guard-v1"
TYPE_WALK_BLOB = "d052421392bfa53ed9f4f014d249bab2a2fae0b5"
FIXED_ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
SOURCE_PINS = {
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/r22/lifecycle_common.py": "2724d61bf605936d6fed48715a5c9215791dc265",
}
TYPED_PATH, CORE_PATH = SOURCE_PINS
MAX_INTEGER = 2**63 - 1


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def blob(value):
    return hashlib.sha1(b"blob " + str(len(value)).encode() + b"\0" + value).hexdigest()


def eligible(value):
    """Pure formatting-domain test; it does not authenticate or validate hashes."""
    if type(value) is not list or len(value) != 4:
        return False
    policy, seq, ref, at = value
    return (
        type(policy) is str and len(policy) == 64
        and policy.isascii() and policy.isalnum()
        and type(ref) is str and len(ref) == 64
        and ref.isascii() and ref.isalnum()
        and type(seq) is int and 0 <= seq <= MAX_INTEGER
        and type(at) is int and 0 <= at <= MAX_INTEGER
    )


def encode_checked(value, *, original_type_check, original_seal):
    """One original type walk on either path; not a generic seal substitute.

    Production dispatch calls this only for the source-bound eligible site.
    The explicit original functions avoid import-order-dependent defaults.
    Unsupported inputs delegate once, without a preceding duplicate type walk.
    """
    if not eligible(value):
        return original_seal(value)
    original_type_check(value)
    policy, seq, ref, at = value
    return f'["{policy}",{seq},"{ref}",{at}]'.encode("ascii")


def _callable_state(function):
    return (function, function.__code__, function.__defaults__,
            function.__kwdefaults__, function.__globals__, function.__builtins__)


def _same_callable(function, state):
    try:
        return all(a is b for a, b in zip(_callable_state(function), state))
    except (AttributeError, TypeError):
        return False


def _checked_function(function, module, path, source, name):
    need(type(function) is types.FunctionType
         and function.__globals__ is vars(module)
         and function.__builtins__ is vars(builtins)
         and function.__closure__ is None
         and function.__module__ == module.__name__, "r10_callable_shape:" + name)
    expected = [code for code in compile(source, str(path), "exec", optimize=sys.flags.optimize).co_consts
                if isinstance(code, types.CodeType) and code.co_name == name]
    need(len(expected) == 1 and function.__code__ == expected[0]
         and Path(function.__code__.co_filename) == path, "r10_callable_code:" + name)


def _json_contract():
    # Only bounded identities/code objects, no workload values or key retention.
    methods = (json.dumps, json.JSONEncoder.__init__, json.JSONEncoder.encode,
               json.JSONEncoder.iterencode, json.encoder._make_iterencode)
    return (json.JSONEncoder, json.JSONEncoder.__new__,
            json.encoder.c_make_encoder, json.encoder.encode_basestring,
            json.encoder.encode_basestring_ascii,
            tuple((function, getattr(function, "__code__", None),
                   getattr(function, "__defaults__", None),
                   tuple(sorted(function.__kwdefaults__.items()))
                   if getattr(function, "__kwdefaults__", None) is not None else None)
                  for function in methods))


class AcceptanceSerialization:
    """Owner-bound, source-bound decision helper; never an installer.

    Construct immediately before the observer installs its wrappers.  Then call
    bind_aliases with the three actual installed bindings.  try_encode receives
    the real caller of the observer's seal wrapper, not its own caller.
    """

    def __init__(self, root, core, typed):
        self.root = Path(root).resolve()
        self.owner_pid, self.owner_thread = os.getpid(), threading.get_ident()
        self.core, self.typed = core, typed
        self._sources = {}
        self._obstructions = set()
        self._bound = False
        self._type_walk = None
        self._closed = False
        self._fast_calls = 0
        self._helper_path = Path(__file__)
        need(not self._helper_path.is_symlink()
             and self._helper_path.resolve() == self._helper_path, "r10_helper_path")
        self._helper_source = self._helper_path.read_bytes()
        for module, name, relative in ((typed, "typed_handoff_adapter", TYPED_PATH),
                                      (core, "lifecycle_common", CORE_PATH)):
            path = self.root / relative
            need(type(module) is types.ModuleType and module.__name__ == name
                 and sys.modules.get(name) is module and Path(module.__file__) == path
                 and not path.is_symlink() and path.resolve() == path,
                 "r10_module_identity:" + name)
            source = path.read_bytes()
            need(blob(source) == SOURCE_PINS[relative], "r10_source:" + relative)
            self._sources[relative] = source
        self.original_seal = typed.seal
        self.original_type_check = typed._json_type
        self.original_replay_rows = core.replay_rows
        need(core.seal is self.original_seal and core.codec is typed
             and typed.json is json, "r10_original_aliases")
        for fn, module, relative, name in (
            (self.original_seal, typed, TYPED_PATH, "seal"),
            (self.original_type_check, typed, TYPED_PATH, "_json_type"),
            (self.original_replay_rows, core, CORE_PATH, "replay_rows"),
        ):
            _checked_function(fn, module, self.root / relative, self._sources[relative], name)
        need(self.original_seal.__defaults__ is None
             and self.original_type_check.__defaults__ is None
             and self.original_replay_rows.__defaults__ == (None,)
             and all(fn.__kwdefaults__ is None for fn in
                     (self.original_seal, self.original_type_check, self.original_replay_rows)),
             "r10_original_defaults")
        self._function_states = tuple(_callable_state(fn) for fn in
            (self.original_seal, self.original_type_check, self.original_replay_rows))
        self._semantic_functions = ((eligible, _callable_state(eligible)),
                                    (encode_checked, _callable_state(encode_checked)))
        self._semantic_globals = {name: globals().get(name, vars(builtins).get(name))
            for name in ("type", "len", "list", "str", "int", "MAX_INTEGER", "eligible")}
        self._method_states = {name: (getattr(self, name).__func__,
                                     _callable_state(getattr(self, name).__func__))
            for name in ("eligible", "encode_checked", "is_target", "try_encode")
            if hasattr(getattr(self, name), "__func__")}
        self._json_state = _json_contract()
        self._typed_names = {name: vars(typed).get(name, vars(builtins).get(name))
            for name in ("type", "dict", "any", "str", "list", "int", "float", "bool",
                         "Conflict", "_json_type", "json")}
        self._aliases = (core.seal, typed.seal, core.replay_rows)
        replay_nodes = [node for node in ast.parse(self._sources[CORE_PATH]).body
                        if isinstance(node, ast.FunctionDef) and node.name == "replay_rows"]
        need(len(replay_nodes) == 1, "r10_replay_ast")
        target = ast.dump(ast.parse("seal([policy,seq,ref,at])", mode="eval").body)
        sites = [node for node in ast.walk(replay_nodes[0])
                 if isinstance(node, ast.Call) and ast.dump(node) == target]
        need(len(sites) == 1, "r10_single_acceptance_site")
        site = sites[0]
        self.site_position = (site.lineno, site.end_lineno, site.col_offset, site.end_col_offset)
        instructions = list(dis.get_instructions(self.original_replay_rows, show_caches=True))
        calls = [index for index, instruction in enumerate(instructions)
                 if instruction.opname == "CALL"
                 and instruction.positions is not None
                 and tuple(instruction.positions) == self.site_position]
        need(len(calls) == 1, "r10_single_acceptance_bytecode")
        index = calls[0]
        offsets = [instructions[index].offset]
        for instruction in instructions[index + 1:]:
            if instruction.opname != "CACHE":
                break
            need(tuple(instruction.positions) == self.site_position, "r10_call_cache_position")
            offsets.append(instruction.offset)
        self.site_offsets = frozenset(offsets)

    def bind_type_walk(self, contract):
        need(self._owner() and not self._bound and not self._closed and self._type_walk is None
             and contract.typed is self.typed and contract.original is self.original_type_check
             and contract.own_blob == TYPE_WALK_BLOB and contract.active
             and contract.audit(), "R20_explicit_type_binding")
        self._type_walk = contract

    def bind_aliases(self, core_seal, typed_seal, core_replay_rows):
        need(self._owner() and not self._bound and not self._closed, "r10_bind_once_owner")
        need(core_seal is typed_seal and self.core.seal is core_seal
             and self.typed.seal is typed_seal and self.core.replay_rows is core_replay_rows,
             "r10_installed_aliases")
        self._aliases = (core_seal, typed_seal, core_replay_rows)
        self._bound = True

    def close(self):
        """Call after the owning observer has restored the original bindings."""
        need(self._owner(), "r10_close_owner")
        restored = (self.core.seal is self.original_seal
                    and self.typed.seal is self.original_seal
                    and self.core.replay_rows is self.original_replay_rows)
        if not restored:
            self._obstructions.add("aliases_not_restored")
        self._closed = True
        return restored

    def deactivate(self):
        return self.close()

    def _owner(self):
        return os.getpid() == self.owner_pid and threading.get_ident() == self.owner_thread

    def intact(self):
        try:
            aliases = (self.original_seal, self.original_seal, self.original_replay_rows) if self._closed else self._aliases
            return (
                sys.modules.get("typed_handoff_adapter") is self.typed
                and sys.modules.get("lifecycle_common") is self.core
                and self.core.codec is self.typed and self.typed.json is json
                and all(current is expected for current, expected in zip(
                    (self.core.seal, self.typed.seal, self.core.replay_rows), aliases))
                and (self.typed._json_type is self.original_type_check if self._type_walk is None
                     else self._type_walk.intact() and self._type_walk.original is self.original_type_check)
                and all(_same_callable(fn, state) for fn, state in zip(
                    (self.original_seal, self.original_type_check, self.original_replay_rows), self._function_states))
                and all(_same_callable(fn, state) for fn, state in self._semantic_functions)
                and globals()["eligible"] is self._semantic_functions[0][0]
                and globals()["encode_checked"] is self._semantic_functions[1][0]
                and all(globals().get(name, vars(builtins).get(name)) is expected
                        for name, expected in self._semantic_globals.items())
                and all(getattr(getattr(self, name), "__func__", None) is function
                        and _same_callable(function, state)
                        for name, (function, state) in self._method_states.items())
                and all(vars(self.typed).get(name, vars(builtins).get(name)) is
                        (self._type_walk.candidate if name == "_json_type" and self._type_walk is not None
                         and self._type_walk.active else expected)
                        for name, expected in self._typed_names.items())
                and _json_contract() == self._json_state
            )
        except (AttributeError, KeyError, TypeError):
            return False

    @staticmethod
    def eligible(value):
        return eligible(value)

    def encode_checked(self, value):
        return encode_checked(value, original_type_check=self.original_type_check,
                              original_seal=self.original_seal)

    def is_target(self, caller, args, kwargs):
        """Classify the exact source callsite independently of the input domain."""
        return (type(args) is tuple and len(args) == 1 and not kwargs
                and type(caller) is types.FrameType
                and caller.f_code is self._function_states[2][1]
                and caller.f_globals is vars(self.core)
                and caller.f_builtins is vars(builtins)
                and caller.f_lineno == self.site_position[0]
                and caller.f_lasti in self.site_offsets)

    def try_encode(self, args, kwargs, caller):
        if self._type_walk is not None or not self._owner() or self._closed or not self._bound or self._obstructions:
            return False, None
        if not self.is_target(caller, args, kwargs):
            return False, None
        if not self.intact():
            self._obstructions.add("callable_or_alias_drift")
            return False, None
        if not eligible(args[0]):
            return False, None
        result = self.encode_checked(args[0])
        self._fast_calls += 1
        return True, result

    def audit(self):
        if not self._owner():
            return False
        for module, name, relative in ((self.typed, "typed_handoff_adapter", TYPED_PATH),
                                      (self.core, "lifecycle_common", CORE_PATH)):
            try:
                if module.__name__ != name or Path(module.__file__) != self.root / relative:
                    self._obstructions.add("module_path_drift:" + relative)
            except (AttributeError, TypeError):
                self._obstructions.add("module_path_drift:" + relative)
        for relative, expected in self._sources.items():
            path = self.root / relative
            try:
                if path.is_symlink() or path.resolve() != path or path.read_bytes() != expected:
                    self._obstructions.add("source_drift:" + relative)
            except OSError:
                self._obstructions.add("source_unavailable:" + relative)
        try:
            if (Path(__file__) != self._helper_path or self._helper_path.is_symlink()
                    or self._helper_path.read_bytes() != self._helper_source):
                self._obstructions.add("helper_source_drift")
        except OSError:
            self._obstructions.add("helper_source_unavailable")
        if not self.intact():
            self._obstructions.add("callable_or_alias_drift")
        return not self._obstructions

    def report(self):
        owner = self._owner()
        intact = self.audit() if owner else False
        return dict(schema=SCHEMA, fixed_execution_root=FIXED_ROOT,
            source_pins=dict(SOURCE_PINS), helper_blob=blob(self._helper_source),
            acceptance_source_path=CORE_PATH, acceptance_position=list(self.site_position),
            acceptance_call_offsets=sorted(self.site_offsets),
            owner_pid=self.owner_pid, owner_thread=self.owner_thread,
            foreign_owner=not owner, fast_calls=self._fast_calls if owner else None,
            source_contract_ok=intact, obstructions=sorted(self._obstructions) if owner else [],
            bound=self._bound, closed=self._closed,
            original_replay_code_unchanged=True, original_type_walk_on_fast_path=True,
            type_walk_candidate_bound=self._type_walk is not None,
            unsupported_inputs_original=True, new_cache_created=False, result_cache_entries=0,
            qualification_cached=False, authority=False, generic_seal_equivalence_claimed=False,
            per_call_file_io=False, inputs_or_results_retained=False,
            source_check_schedule="construction and explicit audit/report; no per-call source reads")
