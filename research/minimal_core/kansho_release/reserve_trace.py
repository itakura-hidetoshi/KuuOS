"""Shadow proposals on sealed K14 windows. No execution or authority."""
import json
import sys
from pathlib import Path
from resource_offer import offer, exhaustive


def propose(fresh, alarm, cleared, demand, room, unit, margin):
    if any(type(x) is not bool for x in (fresh, alarm, cleared)):
        return 0
    if any(type(x) is not int or x < 0 for x in (*unit, *margin)) or min(unit) == 0:
        return 0
    return offer(fresh and (not alarm or cleared), demand, *room,
                 unit[0]+margin[0], unit[1]+margin[1])


def check(path):
    seen = set()
    for line in path.read_text().splitlines():
        _, f, a, b, *numbers = line.split()
        flags = tuple({"false": False, "true": True}[k] for k in (f,a,b))
        c,w,x,y,n = map(int,numbers)
        seen.add((*flags,c,w,x,y))
        assert n == propose(*flags,4,(c,w),(1,2),(x,y))
        assert n == exhaustive(flags[0] and (not flags[1] or flags[2]),4,c,w,1+x,2+y)
    assert len(seen) == 5832
    for bad in (None,True,-1,0,0.5):
        assert not propose(True,False,True,4,(8,8),(bad,2),(1,0))
    print("TRACE_CASES",len(seen))


def replay(folder, role):
    import continuity as core
    import sqlite3
    source = json.loads((folder/"offers.json").read_text())
    db = sqlite3.connect((folder/"continuity.db").as_uri()+"?mode=ro",uri=True)
    final,seal = core.recover(db)
    assert final["index"] == core.N and seal == source["seal"] and source["scope"] == core.SCOPE
    rows = [json.loads(raw) for raw, in db.execute("SELECT payload FROM ledger ORDER BY n")]
    db.close()
    costs = [(r["cpu_us"],r["wall_ns"]) for r in rows]
    assert len(costs) == core.N and len(source["windows"]) == 63
    margin = [0,0]
    alarm = False
    trace = []
    left = None
    for j,r in enumerate(source["windows"],1):
        i = j*core.WINDOW
        assert i == r["start"]
        prev,block = costs[i-core.WINDOW:i],costs[i:i+core.WINDOW]
        unit = [max(1,max(z[k] for z in prev)) for k in range(2)]
        room,d = r["available"],r["demand"]
        if left is not None:
            assert room == left
        left = [room[k]-sum(z[k] for z in block) for k in range(2)]
        assert min(left) >= 0 and 0 < d <= len(block)
        assert offer(True,d,*room,*unit) == r["proposed"]
        # An alarm withholds one window. Only the independent original
        # stream supplies the next calibration. No self-authorized restart.
        adjusted = [unit[k]+margin[k] for k in range(2)]
        n = propose(True,alarm,False,d,room,unit,margin)
        if role == "reference":
            assert n == exhaustive(not alarm,d,*room,*adjusted)
        assert n <= r["proposed"]
        assert not propose(False,alarm,True,d,room,unit,margin)
        actual = [sum(z[k] for z in block[:n]) for k in range(2)]
        assert all(actual[k] <= room[k] for k in range(2))
        over = [actual[k] > n*adjusted[k] for k in range(2)]
        trace.append(dict(start=i,held=alarm,count=n,margin=margin.copy(),
                          over=over,actual=actual,remaining=left))
        # Peak positive one-step residual, per resource, on the external stream.
        for k in range(2):
            margin[k] = max(margin[k],max(z[k] for z in block)-unit[k])
        alarm = any(over)
    source.update(trace=trace, pending=alarm)
    (folder/"trace.json").write_text(json.dumps(source,sort_keys=True))


if __name__ == "__main__":
    if sys.argv[1] == "check":
        check(Path(sys.argv[2]))
    else:
        replay(Path(sys.argv[2]).resolve(),sys.argv[1])
