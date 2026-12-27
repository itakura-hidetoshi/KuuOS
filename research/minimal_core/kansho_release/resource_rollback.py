"""Offline K14 paired resource and failover study. No actuation or persistence."""
from collections import Counter
from hashlib import sha256
from pathlib import Path
from time import perf_counter_ns, process_time_ns
import json, resource, runpy, statistics, sys

s = runpy.run_path(str(Path(__file__).with_name("shadow.py")))
lib, mix, Bank = s['lib'], s['mix'], s['Bank']
native, core, ctx = s['native'], s['core'], s['ctx']
ref = sys.argv[1] == "reference"
assert sys.argv[1] in ("candidate","reference")
reason = ("revoked","stale","corrupt","over_budget","exception","no_data")
counts, trace, samples = Counter(), sha256(), []
times = {k:[] for k in ("off","dual","gate","belief")}
cpu = Counter()


def timed(kind, fn, *args):
    a, b = process_time_ns(), perf_counter_ns()
    result = fn(*args)
    times[kind].append(perf_counter_ns()-b)
    cpu[kind] += process_time_ns()-a
    return result


def batch(arm, bank, pairs, j, stats):
    answers = []
    for i,(x,y,readable) in enumerate(pairs):
        w = bank if arm == "off" else bank.words
        if not readable:
            answers.append(())
            continue
        diff = x ^ y
        hit = diff.intersection(w)
        answers.append(tuple(sorted(hit)))
        if i % 16 == 0:
            if arm == "off":
                s["baseline"](w,diff,hit,stats)
            else:
                bank.learn(diff,hit,16*j+i//16,stats,False)
    return answers


def choose(off, dual, expected, observed, current, enabled, elapsed, limit, read):
    if not enabled:
        return off, "revoked"
    if not current:
        return off, "stale"
    if not read:
        return off, "no_data"
    if elapsed > limit:
        return off, "over_budget"
    if sha256(observed).digest() != expected:
        return off, "corrupt"
    try:
        return dual(), "ok"
    except RuntimeError:
        return off, "exception"


def inject(off, dual, state, fault):
    digest = sha256(state).digest()
    damaged = bytes([state[0]^1])+state[1:] if fault=="corrupt" else state
    def get():
        if fault == "exception":
            raise RuntimeError("injected observer failure")
        return dual
    # Test a synthetic deadline boundary, not the live R65 resource limit.
    return choose(off,get,digest,damaged,fault!="stale",fault!="revoked",
                  101 if fault=="over_budget" else 100,100,fault!="no_data")


def advance(state, ident, hit):
    obs = native.build_observation(**ctx, chart_id=s["chart"], observation_id=ident,
        claim_id=ident, proposition="A retained test separates this pair",
        relation="supports" if hit else "unknown", source_id="k14-replay",
        source_kind="isolated_runtime", raw_artifact_digest=s["digest"]([ident,hit]),
        provenance_digests=[s["digest"](ident)], observed_at_ms=state["updated_at_ms"]+1,
        valid_until_ms=10000, confidence=float(bool(hit)))
    result = native.apply_observation(**ctx,belief_state=state,observation=obs)
    new = result["result_state"]
    assert result["status"]=="APPLIED" and not any(new["non_authority"].values())
    assert new["claims"][ident]["status"]==("observed_positive" if hit else "unknown")
    assert not core.validate_belief_state(new,ctx['contract'],ctx['mission_state'])
    return new


def verify(bank, pairs, results, arm):
    for i,(x,y,readable) in enumerate(pairs):
        w = bank if arm=="off" else bank.words
        hit = {q for q in w if (q in x)!=(q in y)} if readable else set()
        assert tuple(sorted(hit)) == results[i]
        if readable and i%16==0:
            if arm=="dual":
                bank.learn(x^y,hit,i//16,Counter(),True)
            else:
                if not hit and x!=y:
                    for q in w:
                        w[q] = max(w[q]-1,0)
                    if len(w)==48:
                        least = min(w.values())
                        del w[next(q for q in w if w[q]==least)]
                    w[sorted(x^y,key=lambda q:(len(q),q))[0]]=1
                else:
                    for q in hit:
                        w[q] = min(7,w[q]+2)


c60 = lib["k"]["graph"](ref)
for seed in range(2000,2012):
    order = s["base"]["orders"][seed%6]
    phases = ("return",)+order+("return",)+order[::-1]+("return",)
    banks = {"off":{},"dual":Bank("dual")}
    oracle = {"off":{},"dual":Bank("dual")}
    cost = {"off":Counter(),"dual":Counter()}
    previous = counts["dual_hits"]-counts["off_hits"]
    for k,phase in enumerate(phases):
        g = (s["old"]["new_graph"](c60,seed,phase) if phase in ("return","chords")
             else lib["skeleton"](c60,seed,phase))
        for j in range(k*64,(k+1)*64):
            if j%8==0:
                states = {key:s["initial"] for key in ("off","dual","routed")}
            groups = lib["world"](g, 2111000+seed, j, phase, ref)
            pairs = []
            for i in range(256):
                h = mix(seed+701,i,j*97)
                a = groups[h%len(groups)]
                u = (h>>4)%len(a)
                pairs.append((a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)],mix(seed+515,i,j*67)%32!=0))
            result = {}
            for key in (("off","dual") if j%2 else ("dual","off")):
                result[key] = timed(key,batch,key,banks[key],pairs,j,cost[key])
                if ref:
                    verify(oracle[key],pairs,result[key],key)
            raw = banks["dual"].pack()
            assert len(raw)==188
            if ref:
                assert oracle["dual"].pack()==raw and list(oracle["off"].items())==list(banks["off"].items())
            if j%32==31:
                recovered = Bank("dual")
                recovered.load(raw)
                assert recovered.pack()==raw
                banks["dual"]=recovered
                counts["restored"]+=1
            fault = reason[(j//2)%6] if j%2==0 else "ok"
            a,b = result["off"],result["dual"]
            routed,why = timed("gate",inject,a,b,raw,fault)
            assert why == fault and routed == (b if fault=="ok" else a)
            counts[why]+=1
            if fault!="ok":
                assert inject(a,b,raw,"ok")== (b,"ok")
                counts["recovered"]+=1
            probe = mix(seed,j,312)%256
            for key,answers in (("off",a),("dual",b),("routed",routed)):
                states[key] = timed("belief",advance,states[key],f"{seed}-{j}",answers[probe])
                if j%8==7:
                    assert states[key]["revision"]==s["initial"]["revision"]+8
                    counts[key+"_requests"]+=len(states[key]["observation_requests"])
                    trace.update(states[key]["observation_belief_state_digest"].encode())
            for i,(x,y,valid) in enumerate(pairs):
                assert (not a[i] and not b[i]) if not valid else set(a[i]+b[i]) <= (x^y)
                counts["pairs"]+=1
                counts["eligible"]+=valid and x!=y
                counts["missing"]+=not valid
                counts["off_hits"]+=bool(a[i])
                counts["dual_hits"]+=bool(b[i])
                counts["gain"]+=bool(b[i]) and not bool(a[i])
                counts["loss"]+=bool(a[i]) and not bool(b[i])
                if fault!="ok":
                    counts["fallback_pairs"]+=1
                    counts["changed_on_fallback"]+=a[i]!=b[i]
                trace.update(bytes([bool(a[i]),bool(b[i]),bool(routed[i]),valid]))
            trace.update(raw)
    samples.append([seed,counts["dual_hits"]-counts["off_hits"]-previous])
    counts["blocked"]+=cost["dual"]["blocked"]
assert counts["pairs"]==1769472 and counts["gain"]-counts["loss"]==sum(x[1] for x in samples)
data = dict(counts=counts,seed_delta=samples,digest=trace.hexdigest(),production_activation=False)
print("RESULT",json.dumps(data,sort_keys=True))
Path("result.json").write_text(json.dumps(data,sort_keys=True))
metrics = {k:dict(n=len(v),median_ns=statistics.median(v),p95_ns=sorted(v)[int(len(v)*.95)],
                  p99_ns=sorted(v)[int(len(v)*.99)],cpu_ns=cpu[k]) for k,v in times.items()}
metrics["whole_process_maxrss_KiB"]=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
print("METRICS",json.dumps(metrics,sort_keys=True))
Path("metrics.json").write_text(json.dumps(metrics,sort_keys=True))
