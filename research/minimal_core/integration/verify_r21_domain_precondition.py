"""R21 finite domain/admission precondition, not a new read issuer.
Use the pinned R19 inventory and old R23 inventory. Check the entire
11-case active/revoked partition without merging content-equal addresses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from hashlib import sha256
from pathlib import Path
from collections import defaultdict
import json,sys

def need(x,k):
    if not x:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def run(repo,out):
    c=repo/'research/minimal_core'
    raw=(c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2/normal/root-inventory.json').read_bytes()
    need(h(raw)=='8ca8d91ca39778a59697b72660d4ebc344bc094082d7faa354917559f11e5958','R19_inventory_pin')
    oldraw=(c/'memoryos/data/r23/root-inventory.json').read_bytes()
    need(h(oldraw)=='f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526','R23_inventory_pin')
    q=json.loads(raw);old=json.loads(oldraw);names=sorted(q['case_parents']);n=len(names)
    need(n==11 and len(q['roots'])==228 and len(old)==25,'domains')
    flat=[k for roots in q['case_roots'].values() for k in roots]
    need(len(flat)==len(set(flat))==228 and set(flat)==set(q['roots']),'root_partition')
    need(not set(old)&set(q['roots']),'distinct_addresses')
    need(not {v['sha256'] for v in old.values()}&{v['sha256'] for v in q['roots'].values()},'distinct_content_domains')
    idx={k:i for i,k in enumerate(names)};weights=[len(q['case_roots'][k]) for k in names]
    pm=[sum(1<<idx[p] for p in q['case_parents'][k]) for k in names]
    edges=[(idx[p],idx[k]) for k in names for p in q['case_parents'][k]]
    need(len(edges)==7,'explicit_edges')
    N=1<<n;ALL=N-1
    def closed(m):return all(not m&(1<<i) or m&p==p for i,p in enumerate(pm))
    def closure(m):
        last=-1
        while last!=m:
            last=m
            for i,p in enumerate(pm):
                if m&p:m|=1<<i
        return m
    def independent_bfs(m):
        seen={i for i in range(n) if m&(1<<i)};front=list(seen)
        for a in front:
            for u,v in edges:
                if u==a and v not in seen:seen.add(v);front.append(v)
        return sum(1<<i for i in seen)
    closures=[closure(m) for m in range(N)]
    need(all(closures[m]==independent_bfs(m) and closure(closures[m])==closures[m] and m&closures[m]==m for m in range(N)),'closure_comparison')
    admissible=[m for m in range(N) if closed(m)]
    need(len(admissible)==len(set(closures))==375,'finite_domain')
    w=[0]*N
    for m in range(1,N):
        b=m&-m;w[m]=w[m^b]+weights[b.bit_length()-1]
    combinations=routes=0
    for active in admissible:
        for rev in closures:
            eligible=active&~rev;held=active&rev;inactive=ALL&~active
            need(closed(eligible) and not eligible&rev,'revoked_or_open_dependency')
            need(w[eligible]+w[held]+w[inactive]==228,'partition')
            for a,b in edges:
                permitted=bool(active&(1<<a) and active&(1<<b) and not rev&(1<<a) and not rev&(1<<b))
                need(permitted==bool(eligible&(1<<b)),'route')
                routes+=1
            combinations+=1
    aliases=defaultdict(list)
    for k,v in q['roots'].items():aliases[v['sha256']].append(k)
    groups=[sorted(v) for v in aliases.values() if len(v)>1]
    need(len(aliases)==212 and len(groups)==10 and sum(map(len,groups))==26,'alias_identity')
    need(combinations==768000 and routes==5376000,'comparison_domain')
    result=dict(status='SCOPED_R21_FINITE_PARTITION_PRECONDITION_PASS',old_roots=25,new_roots=228,distinct_content_hashes=212,content_alias_groups=groups,
        all_context_subsets=N,closed_contexts=len(admissible),nonclosed_contexts=N-len(admissible),
        revocation_seed_subsets=N,distinct_revocation_closures=len(set(closures)),closure_comparisons=N,
        active_revocation_combinations=combinations,root_partition_checks=combinations,route_checks=routes,mismatches=0,
        old_domain_transport=False,live_read_authority=False,formal_descent=False,full_integration=False,execution_permission=False)
    with out.open('xb') as f:f.write(json.dumps(result,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()+b'\n')
    print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
