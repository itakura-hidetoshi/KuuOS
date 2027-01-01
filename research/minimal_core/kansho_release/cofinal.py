"""Versioned observation transport for the isolated Kansho induction kernel.
Copyright Hidetoshi Itakura. Apache-2.0. No executor or mission writes.
"""
from dataclasses import dataclass
from .induction import Snapshot


def shift(x):
    return x[1:] + (0,) if x else ()


def paired(x):
    """(sum, difference) retains the discarded constant of a two-sheet reading."""
    a, b = x
    return a + b, b - a


def unpair(s, d):
    if type(s) is not int or type(d) is not int or (s - d) % 2:
        raise ValueError("inconsistent integral lift")
    return (s - d) // 2, (s + d) // 2


def recover(y, limit=None):
    """Alternating expansion for the finite left shift, with a checked stop."""
    if limit is not None and (type(limit) is not int or limit < 0):
        raise ValueError("negative or nonintegral depth")
    if any(type(t) is not int for t in y):
        raise ValueError("expected exact counters")
    depth = next((i+1 for i in range(len(y)-1,-1,-1) if y[i]), 0)
    if limit is not None and depth > limit:
        return None
    # Back substitution evaluates the same finite alternating sums in O(width).
    z = [0] * len(y)
    carry = 0
    for i in range(depth-1,-1,-1):
        carry = y[i] - carry
        z[i] = carry
    return tuple(z), depth


@dataclass(frozen=True)
class Panel:
    key: str
    axes: tuple
    order: tuple
    sent: tuple


@dataclass(frozen=True)
class Transport:
    snapshot: Snapshot

    def issue(self, words, order):
        raw = self.snapshot.read(words)
        if raw is None:
            return None
        axes = self.snapshot.dictionary
        if len(set(axes)) != len(axes):
            raise ValueError("ambiguous axes")
        self.check_order(order)
        x = tuple(int(raw[axes[i]]) for i in order)
        sent = tuple(a+b for a,b in zip(x,shift(x)))
        return Panel(self.snapshot.key, axes, order, sent)

    def check_order(self, order):
        n = len(self.snapshot.dictionary)
        if type(order) is not tuple or any(type(i) is not int for i in order) or sorted(order) != list(range(n)):
            raise ValueError("not a permutation of this dictionary")

    def read(self, panel, limit=None):
        if panel is None:
            return None
        if panel.key != self.snapshot.key or panel.axes != self.snapshot.dictionary:
            raise ValueError("scope or dictionary changed")
        self.check_order(panel.order)
        if type(panel.sent) is not tuple or len(panel.sent) != len(panel.order):
            raise ValueError("incomplete packet")
        decoded = recover(panel.sent, limit)
        if decoded is None:
            return None
        x, depth = decoded
        result = [0] * len(x)
        for i, bit in zip(panel.order, x):
            if bit not in (0,1):
                raise ValueError("no binary preimage")
            result[i] = bit
        return tuple(result), depth

    def assemble(self, required, panels, limit=None):
        """Local occurrences can form cycles. Equality is tested after decoding."""
        if not required or set(panels) != set(required):
            return None
        values = {}
        for name, link in required.items():
            reading = self.read(panels[name], limit)
            if reading is None:
                return None
            bits = reading[0]
            if link in values and values[link] != bits:
                raise ValueError("overlap conflict")
            values[link] = bits
        return values
