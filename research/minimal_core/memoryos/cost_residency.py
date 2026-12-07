"""Finite, cost-aware residency preference; never read or execution authority.

Deterministic units are an explicit research model, not calibrated time or RSS.
Only cold representation configuration is modeled. All root admission is R41.
"""
from collections import Counter
from fractions import Fraction
from . import dependency_residency as dep
from .inputs import need

DEFAULT=dict(horizon=3,capacity=16384,memory=1,decode_call=256,decode_byte=1,planning=8,reconfigure=1)
FIELDS=set(DEFAULT)
def profile(value=None):
    q=dict(DEFAULT if value is None else value)
    need(set(q)==FIELDS and all(type(v) is int and v>=0 for v in q.values()),'cost_profile')
    need(1<=q['horizon']<=16 and q['capacity'] in dep.BUDGETS and all(q[k]<=1000000 for k in FIELDS-{'capacity','horizon'}),'cost_profile_bound')
    return q

def plan(index,keys,value=None):
    q=profile(value);keys=tuple(keys)
    need(len(keys)==len(set(keys)),'cost_duplicate_scope')
    # The admitted ordered keys are supplied by the unchanged R41 boundary.
    events=index.events(keys*q['horizon']);sizes=index.sizes
    counts=Counter(events);total_bytes=sum(sizes[k]*n for k,n in counts.items())
    def candidate(policy,budget,selected,stats):
        config_bytes=sum(sizes[k] for k in selected)
        config_calls=len(selected)
        m=stats['peak_resident_bytes'];d=q['decode_call']*stats['template_decodes']+q['decode_byte']*stats['decoded_template_bytes']
        r=q['reconfigure']*(config_bytes+q['decode_call']*config_calls)
        return dict(policy=policy,budget=budget,selected=[list(k) for k in selected],**stats,config_bytes=config_bytes,config_calls=config_calls,workload_cost=q['memory']*m+d+r)
    cold=candidate('static',0,(),dict(template_decodes=len(events),template_hits=0,decoded_template_bytes=total_bytes,peak_resident_bytes=0,resident_bytes=0))
    audit=[cold];best=cold
    # Named proxy units: indexed event materialization, counting and distinct
    # size summation; subsequent event simulation and greedy item visits.
    units=2*len(events)+len(counts)
    lower=q['decode_call']*len(counts)+q['decode_byte']*sum(sizes[k] for k in counts)
    skipped=[];ranked=None
    order=[(kind,budget) for kind in ('lru','static') for budget in dep.BUDGETS if 0<budget<=q['capacity']] if keys else []
    for kind,budget in order:
        # This is a lower bound for any cold policy on this fixed trace.
        # Do not spend additional modeled planning units if even a perfect
        # workload outcome cannot repay the next candidate evaluation.
        item_bound=len(counts) if kind=='static' else 0
        rank_bound=len(counts) if kind=='static' and ranked is None else 0
        next_units=len(events)+item_bound+rank_bound
        if best['workload_cost']-lower<=q['planning']*next_units:
            skipped.append(dict(policy=kind,budget=budget,reason='optimistic_gain_not_above_search_cost'))
            continue
        selected=()
        if kind=='static':
            if ranked is None:
                ranked=sorted((k for k,n in counts.items() if n>1),key=lambda k:(-Fraction((counts[k]-1)*(q['decode_call']+q['decode_byte']*sizes[k]),sizes[k]),k))
                units+=len(counts)
            chosen=[];used=0
            for k in ranked:
                if used+sizes[k]<=budget:chosen.append(k);used+=sizes[k]
            selected=tuple(sorted(chosen));units+=len(ranked)
        stats=dep.simulate(events,sizes,kind,budget,selected);units+=len(events)
        item=candidate(kind,budget,selected,stats);audit.append(item)
        best=min(audit,key=lambda a:(a['workload_cost'],a['peak_resident_bytes'],a['template_decodes'],a['budget'],a['policy'],a['selected']))
    need(best['workload_cost']<=cold['workload_cost'] and best['peak_resident_bytes']<=q['capacity'],'cost_choice')
    need(not keys or len(audit)+len(skipped)==len(order)+1,'cost_inventory')
    # Search cost is sunk after enumeration and is not charged separately to
    # each examined policy. A better predicted workload is not a guarantee
    # that total realized cost, including the search, has improved.
    receipt=dict(profile=q,planning_proxy_units=units,planning_cost=q['planning']*units,workload_cost=best['workload_cost'],total_modeled_cost=best['workload_cost']+q['planning']*units,cold_workload_cost=cold['workload_cost'],optimistic_workload_lower_bound=lower,examined=len(audit),skipped=skipped,authority=False)
    return dict(policy=best['policy'],budget=best['budget'],selected=best['selected'],training_requests=len(keys)*q['horizon'],training_events=len(events),training_decode_bytes=total_bytes,audit=audit,cost=receipt)
