"""Exhaustive small supplemental test of the terminal-prefix assumption."""
from itertools import permutations
import json
results={}
# Four distinct keys. Only constraints: initial application precedes its replay.
for rule in ['largest','prefix','individual']:
    schedules=late=dup=cost=0
    for seq in permutations(range(8)):
        if any(seq.index(i)>seq.index(i+4) for i in range(4)):continue
        schedules+=1
        seen=set()
        frontier=-1
        applied=set()
        for event in seq:
            i=event%4
            if i in seen or i<=frontier:
                late+=int(event<4)
            else:
                dup+=int(i in applied)
                applied.add(i)
                seen.add(i)
                if rule=='largest':frontier=max(seen)
                elif rule=='prefix':
                    while frontier+1 in seen:frontier+=1
                seen={n for n in seen if n>frontier}
            cost+=len(seen)
        if rule!='largest' and applied!=set(range(4)):raise ValueError(seq)
    results[rule]=dict(schedules=schedules,falseFirstReject=late,duplicates=dup,recordEvents=cost)
print(json.dumps(results,sort_keys=True))
