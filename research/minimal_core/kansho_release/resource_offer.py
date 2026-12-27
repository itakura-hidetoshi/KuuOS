"""Causal K14 observation replay. No effect, admission, or mutation of the source ledger."""
import json
import sqlite3
import sys
from pathlib import Path


def offer(fresh, demand, cpu, wall, u, v):
    if type(fresh) is not bool or not fresh or any(
        type(x) is not int or x < 0 for x in (demand, cpu, wall, u, v)
    ) or not u or not v:
        return 0
    return min(demand, cpu // u, wall // v)


def exhaustive(fresh, demand, cpu, wall, u, v):
    if not fresh or min(u, v) <= 0:
        return 0
    return max(i for i in range(demand + 1) if i*u <= cpu and i*v <= wall)


def check(path):
    unique = set()
    for line in path.read_text().splitlines():
        _, f, *values = line.split()
        assert f in ("true", "false")
        *args, result = map(int, values)
        key = (f == "true", *args)
        assert offer(*key) == result == exhaustive(*key)
        unique.add(key)
    assert len(unique) == 12960
    for bad in (None, -1, True, 0.5):
        assert offer(True, 8, bad, 10, 1, 1) == 0
    print("LEAN_PYTHON", len(unique))


def replay(folder, role):
    # Same fixed experiment streams. Never convert CPU to elapsed or infer power.
    import continuity as c
    db = sqlite3.connect((folder/"continuity.db").as_uri()+"?mode=ro", uri=True)
    final, seal = c.recover(db)
    metrics = json.loads((folder/"metrics.json").read_text())
    c.need(final["index"] == c.N and seal == metrics["ledger_seal"], "scope")
    choose = offer if role == "candidate" else exhaustive
    cpu = c.CPU - c.R40["CPU_FLOOR"] - sum(c.R65[k] for k in
        ("whole_cycle_supervisor_limit_usec", "whole_cycle_service_limit_usec"))
    wall = c.WALL - c.R40["WALL_FLOOR"]
    # Block zero is measured calibration, never a prediction about itself.
    prev = None
    stats = []
    gains = losses = missing = 0
    for i in range(0, c.N, c.WINDOW):
        if prev is not None:
            u, v = prev
            demand = c.plan(gains, losses, missing, True)*8
            n = choose(True, demand, cpu, wall, u, v)
            assert n == offer(True, demand, cpu, wall, u, v)
            assert n*u <= cpu and n*v <= wall and n <= demand
            # Synthetic shortage, cancellation and restoration test using the same history.
            for a,b in [(u-1,wall),(cpu,v-1),(0,0)]:
                assert choose(True,demand,a,b,u,v) == 0
            assert choose(False,demand,cpu,wall,u,v) == 0
            assert choose(True,demand,cpu,wall,u,v) == n
        rows = [json.loads(raw) for raw, in db.execute(
            "SELECT payload FROM ledger WHERE n>? AND n<=? ORDER BY n", (i,i+c.WINDOW))]
        assert len(rows) == c.WINDOW
        costs = [(r["cpu_us"],r["wall_ns"]) for r in rows]
        assert all(min(pair) >= 0 for pair in costs)
        if prev is not None:
            actual = [sum(p[k] for p in costs[:n]) for k in range(2)]
            stats.append(dict(start=i, demand=demand, proposed=n, available=[cpu,wall],
                predicted=[n*u,n*v], observed=actual,
                over_cpu=actual[0]>n*u, over_wall=actual[1]>n*v))
        cpu -= sum(p[0] for p in costs)
        wall -= sum(p[1] for p in costs)
        assert min(cpu,wall) >= 0
        prev = tuple(max(1,max(pair[k] for pair in costs)) for k in range(2))
        events = [r["event"] for r in rows]
        gains = sum(e["dual"] and not e["off"] for e in events)
        losses = sum(e["off"] and not e["dual"] for e in events)
        missing = sum(e["eligible"] and not e["off"] for e in events)
    db.close()
    assert len(stats)==63
    out = dict(seed=c.SEED, stride=c.STRIDE, scope=c.SCOPE, seal=seal,
               authority=False, production_activation=False, windows=stats)
    (folder/"offers.json").write_text(json.dumps(out, sort_keys=True))
    print("FORECAST", c.SEED,c.STRIDE, sum(x["proposed"] for x in stats),
          sum(x["over_cpu"] for x in stats),sum(x["over_wall"] for x in stats),
          sum(x["proposed"]<x["demand"] for x in stats))


if __name__ == "__main__":
    if sys.argv[1] == "check":
        check(Path(sys.argv[2]))
    else:
        replay(Path(sys.argv[2]).resolve(),sys.argv[1])
