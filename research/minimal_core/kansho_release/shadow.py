"""Paired shadow experiment. No executor, deployment switch or mission writes."""
from collections import Counter
from pathlib import Path
from hashlib import sha256
import json
import runpy
import sys
# Native v0.22 retains flat imports across the R36 support directories.
support = json.loads(Path("docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json").read_text())
dirs = {Path(p).parent for p in support["source_members"]
        if p.startswith("research/minimal_core/") and p.endswith(".py")}
sys.path.extend(str(p.resolve()) for p in sorted(dirs, reverse=True))
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as native
from runtime import kuuos_observation_belief_state_kernel_v0_21 as core
from runtime.kuuos_observation_belief_state_scenarios_v0_21 import _fixture

D = Path(__file__).resolve().parent.parent / "integration"
memory = runpy.run_path(str(D / "kansho_k14_memory.py"))
Bank, base = memory["Bank"], memory["base"]
lib, old, mix = base["lib"], base["old"], base["mix"]
arms = ("off", "on", "single")
contract, mission = _fixture()
ctx = dict(contract=contract, mission_state=mission)
chart = "kansho-offline"
initial = core.build_initial_belief_state(**ctx, chart_id=chart, now_ms=2)


def digest(data):
    return sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()


def observe(tag, words, readable):
    # Separate local episodes, only the test bank persists between episodes.
    route = native.OBSERVATION
    assert native.next_phase(route, "plan") == "observe"
    obs = native.build_observation(**ctx, chart_id=chart, observation_id=tag,
        claim_id="separator", proposition="A retained test separates this pair",
        relation="supports" if words else "unknown",
        source_id="simulator", source_kind="isolated_runtime",
        raw_artifact_digest=digest([tag, sorted(words), readable]),
        provenance_digests=[digest(tag)], observed_at_ms=3,
        valid_until_ms=4, confidence=float(bool(words)))
    assert native.next_phase(route,"observe") == "verify"
    result = native.apply_observation(**ctx, belief_state=initial, observation=obs)
    state = result["result_state"]
    assert result["status"] == "APPLIED" and not any(state["non_authority"].values())
    assert state["claims"]["separator"]["status"] == ("observed_positive" if words else "unknown")
    assert not core.validate_belief_state(state, contract, mission)
    assert len(state["observation_requests"]) == int(not words)
    assert native.next_phase(route,"verify") == "learn"
    assert native.next_phase(route,"learn") == "replan"
    assert native.next_phase(route,"replan") == "plan"
    return state


def baseline(w, diff, hit, z):
    # One-pass frequency cache. Same candidate, training clock, score width,
    # admission and tie order. No counterexample review or witness protection.
    z["cost"] += 1 + len(w)
    if diff and not hit:
        for q in w:
            w[q] = max(0, w[q]-1)
        if len(w) == 48:
            del w[min(w, key=w.get)]
        q = min(diff, key=lambda a: (len(a), a))
        w[q] = 1
        z["insert"] += 1
    else:
        for q in hit:
            w[q] = min(7, w[q]+2)
    assert len(w) <= 48


def run(ref, seeds, width):
    for manifest in ("KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE",
                     "KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE"):
        status = json.loads((Path("docs")/(manifest+".json")).read_text())
        assert status["current_native_execution_eligibility"] == "HOLD"
        assert all(status[k] is False for k in ("execution_permission", "authority", "production_activation"))
    output = []
    trace = sha256()
    c60 = lib["k"]["graph"](ref)
    for seed in seeds:
        order = base["orders"][seed % 6]
        phases = ("return",)+order+("return",)+order[::-1]+("return",)
        banks = dict(on=Bank("dual"), single=Bank("single"))
        caches = {"off": {}}
        for k, phase in enumerate(phases):
            g = (old["new_graph"](c60,seed,phase) if phase in ("return","chords")
                 else lib["skeleton"](c60,seed,phase))
            stats = {a:Counter() for a in arms}
            counts = Counter()
            for j in range(k*width,(k+1)*width):
                groups = lib["world"](g, 1711000+seed, j, phase, ref)
                assert groups
                probe = mix(seed, j, 312) % 256
                for i in range(256):
                    h = mix(seed+701,i,j*97)
                    group = groups[h % len(groups)]
                    u = (h>>4) % len(group)
                    x, y = group[u], group[(u+1+(h>>12)%(len(group)-1)) % len(group)]
                    diff = x ^ y
                    # Predeclared 1/32 missing observations. No training on missing.
                    readable = mix(seed+515,i,j*67) % 32 != 0
                    counts["pairs"] += 1
                    counts["eligible"] += bool(diff) and readable
                    counts["missing"] += not readable
                    mask = 0
                    for b,a in enumerate(arms):
                        w = caches[a] if a=="off" else banks[a].words
                        hit = ({q for q in w if (q in x)!=(q in y)}
                               if ref else diff.intersection(w)) if readable else set()
                        z = stats[a]
                        z["hits"] += bool(hit)
                        z["tests"] += len(w) if readable else 0
                        assert hit <= diff and (readable or not hit)
                        mask |= bool(hit)<<b
                        if i == probe:
                            state = observe(f"{seed}-{j}-{i}",hit,readable)
                            z["episodes"] += 1
                            z["positive"] += bool(hit)
                            z["requests"] += len(state["observation_requests"])
                            trace.update(state["observation_belief_state_digest"].encode())
                        if readable and i % 16 == 0:
                            if a == "off":
                                baseline(w,diff,hit,z)
                            else:
                                banks[a].learn(diff,hit,j*16+i//16,z,ref)
                    trace.update(bytes([mask,bool(diff),readable]))
                    # Deterministic shadow assignment, never used for learning.
                    bucket = mix(seed+1023,i,j*491) % 100
                    for pct in (1,10,100):
                        if bucket < pct:
                            counts[f"shadow{pct}"] += 1
                            counts[f"shadow{pct}_delta"] += bool(mask & 2)-bool(mask & 1)
                    counts["gain"] += mask & 3 == 2
                    counts["loss"] += mask & 3 == 1
                for bank in banks.values():
                    assert len(bank.pack()) == 188
            assert counts["gain"]-counts["loss"] == stats["on"]["hits"]-stats["off"]["hits"]
            output.append(dict(seed=seed, phase=phase, index=k, counts=counts, arms=stats))
    return dict(rows=output,trace=trace.hexdigest(),production_activation=False)

if __name__ == "__main__":
    assert sys.argv[1] in ("candidate","reference")
    data = run(sys.argv[1]=="reference",range(1800,1812),128)
    Path("observations.json").write_text(json.dumps(data,sort_keys=True)+"\n")
    print("TRACE",data["trace"])
    for row in data["rows"]:
        print("PAIR",json.dumps(row,sort_keys=True,separators=(",",":")))
