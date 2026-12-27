"""K14: generation of separating formulas vs greatest back-and-forth relation."""
from pathlib import Path
from collections import Counter
import sys,json,hashlib,runpy
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k10_counterfactual.py')))
mix=lib['mix']
def compare(g,read,ref):
    n=len(g)
    nodes=range(n)
    rel={(x,y) for x in nodes for y in nodes if read[x]==read[y]}
    initial=len(rel)
    layers=[]
    masks=[sum(1<<x for x in nodes if read[x]==b) for b in sorted(set(read))]
    full=(1<<n)-1
    while True:
        if ref:
            # Coinductive pruning, no formulas required.
            def sim(x,y):
                return all(any((u,v) in rel for v in g[y]) for u in g[x])
            nxt={(x,y) for x,y in rel if sim(x,y) and sim(y,x)}
        else:
            # Logical closure. Each cell is a conjunction with one literal per prior test.
            cells=set()
            for x in nodes:
                cell=full
                for m in masks:cell&=m if m>>x&1 else full^m
                cells.add(cell)
            new={sum(1<<x for x in nodes if any(cell>>y&1 for y in g[x])) for cell in cells}
            nxt={(x,y) for x,y in rel if all(((m>>x)^(m>>y))&1==0 for m in new)}
            masks.extend(sorted(new-set(masks)))
        if nxt==rel:break
        layers.append((len(rel)-len(nxt))//2)
        rel=nxt
    return [(initial-n)//2,layers,(len(rel)-n)//2,hashlib.sha256(str(sorted(rel)).encode()).hexdigest()]
def run(ref):
    # Identical finite word traces; one successor can offer both continuations, two cannot individually.
    g=[{2},{3,4},{5,6},{5},{6},set(),set()]
    read=[0,0,1,1,1,2,3]
    def words(i):return {(read[i],)}|{(read[i],)+w for j in g[i] for w in words(j)}
    assert words(0)==words(1)
    def test(i):return any(all(any(read[k]==v for k in g[j]) for v in (2,3)) for j in g[i])
    assert test(0) and not test(1)
    out={'example':compare(g,read,ref)}
    base=lib['k']['graph'](ref)
    for kind in ('return','grid','irregular'):
        stats=[]
        for t in range(48):
            skeleton=lib['skeleton'](base,t,kind)
            graph=[{j for j in z if mix(i,j,t)%5} for i,z in enumerate(skeleton)]
            stats.append(compare(graph,list(map(len,graph)),ref))
        out[kind]=stats
    return out
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
