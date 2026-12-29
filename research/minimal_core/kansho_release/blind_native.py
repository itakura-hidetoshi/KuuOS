"""Independent re-observations and native support for the follow-up seeds."""
import json
from dataclasses import asdict
from .blind import Observer
from .blind_trial import stream, targets, observe, evaluate
from .blind_session import Session


def run():
    rows = []
    for seed in range(100, 112):
        data = list(stream(10000+seed, "C60", 16, False))
        prior, _ = Observer().review(data[:128], "exact")
        trained, _ = prior.review(data[128:])
        for n, kind in enumerate(targets):
            key = 1000*n + seed
            support = list(stream(20000+key, kind, 4, False))
            reread = list(stream(20000+key, kind, 4, True))
            session = Session(trained)
            for j in range(0, 64, 16):
                def refresh(i, request):
                    if support[j+i] != reread[j+i]:
                        raise ValueError("reference changed")
                    return reread[j+i]
                session.ingest(f"source-{key}-{j}", support[j:j+16], observe, refresh)
            audit = session.revise()
            tests = list(stream(30000+key, kind, 16, False))
            score, hits = evaluate(session.model, tests, f"closed-{key}")
            control, baseline = evaluate(trained, tests, f"retained-{key}")
            rows.append(dict(seed=seed, target=kind, probes=session.probes,
                confirmed=session.confirmed, review=audit, model=asdict(session.model),
                test=score, frozen=control, wins=len(hits-baseline), losses=len(baseline-hits)))
    return dict(rows=rows, native_calls=len(rows)*(64+16+16), production=False)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("checks must be enabled")
    print(json.dumps(run(), sort_keys=True, separators=(",", ":")))
