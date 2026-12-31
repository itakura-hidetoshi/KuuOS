"""Kansho phase tests for paired shadow episodes. No action authority.

A row is a sequence of phase labels in Fin 5. No observation in this
module certifies a relation between actual rotation windows.
"""
from dataclasses import dataclass
import hashlib
import json


@dataclass(frozen=True)
class Reading:
    status: str
    axes: tuple
    added: tuple
    evidence: tuple
    request: str | None


class PhaseBank:
    """Retain a monotone prefix of tests within one fixed assay scope."""

    def __init__(self, *, ordered=False):
        self._ordered = ordered
        self._axes = ()

    @property
    def axes(self):
        return self._axes

    def _read(self, row, axis):
        if axis == "order":
            return row
        return sum(pow(4, axis * i, 11) for i in row) % 11

    def compare(self, left, right, *, budget=5):
        if type(budget) is not int or budget < 0:
            raise ValueError("budget must count new axes")
        if left is None or right is None:
            return Reading("NO_DATA", self.axes, (), (), "observe missing row")
        x, y = tuple(left), tuple(right)
        if any(i is None for i in x + y):
            return Reading("NO_DATA", self.axes, (), (), "observe missing phase")
        if any(type(i) is not int or not 0 <= i < 5 for i in x + y):
            raise ValueError("phase outside Fin 5")
        if len(x) != len(y):
            return Reading("HOLD", self.axes, (), (), "align window lengths")
        start = len(self.axes)
        observation = []

        def result(status, request=None):
            return Reading(status, self.axes, self.axes[start:], tuple(observation), request)

        def inspect(axis):
            a, b = self._read(x, axis), self._read(y, axis)
            observation.append((axis, a, b))
            return a != b

        for axis in self.axes:
            if inspect(axis):
                return result("SEPARATED")
        if x == y:
            return result("HOLD", "seek a different context")
        for power in range(start + 1, 5 + int(self._ordered)):
            if len(self.axes) - start >= budget:
                return result("HOLD", "resume with additional budget")
            axis = "order" if power == 5 else power
            self._axes += (axis,)
            if inspect(axis):
                return result("SEPARATED")
        return result("HOLD", "seek a different test family")

    def observe(self, episode, left, right, *, budget=5):
        """Register a single isolated native observation. Never promote a HOLD."""
        from research.minimal_core.kansho_release.shadow import observe

        x = None if left is None else tuple(left)
        y = None if right is None else tuple(right)
        prior = self.axes
        try:
            r = self.compare(x, y, budget=budget)
            record = [episode, x, y, self._ordered, prior, budget, r.status, r.evidence, r.request]
            tag = hashlib.sha256(json.dumps(record, separators=(",", ":")).encode()).hexdigest()
            hits = [str(r.evidence[-1][0])] if r.status == "SEPARATED" else []
            state = observe(tag, hits, r.status != "NO_DATA")
        except Exception:
            self._axes = prior
            raise
        return r, state
